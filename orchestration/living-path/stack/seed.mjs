#!/usr/bin/env node
// Fills the livingpath-test stack with fictional data through the public API.
// Node 22, built-in modules only.
import { execFileSync } from "node:child_process";
import { writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

// Fixed on purpose: the live site listens on the neighbouring ports.
const BASE = "http://localhost:18089";
for (const given of [process.argv[2], process.env.API_URL].filter(Boolean)) {
  if (new URL(given).port !== "18089") {
    console.error(`Refusing to seed ${given}: this script only writes to ${BASE}.`);
    process.exit(1);
  }
}

const HERE = dirname(fileURLToPath(import.meta.url));
const PASSWORD = "P@ssw0rd1!";
const SUPER_EMAIL = "superadmin@livingpath.test"; // also the "already seeded" marker
const AUDIT = "Living Path test data seed";

async function call(method, path, { token, body } = {}) {
  const response = await fetch(`${BASE}/api/v1${path}`, {
    method,
    headers: {
      "Content-Type": "application/json",
      ...(token && { Authorization: `Bearer ${token}` }),
    },
    body: body && JSON.stringify(body),
  });
  const text = await response.text();
  if (!response.ok) throw new Error(`${method} ${path} -> ${response.status} ${text}`);
  return text ? JSON.parse(text).data : undefined;
}
const post = (path, token, body) => call("POST", path, { token, body });
const put = (path, token, body) => call("PUT", path, { token, body });

function psql(sql) {
  return execFileSync("docker", [
    "compose", "-p", "livingpath-test",
    "-f", join(HERE, "compose.yml"), "--env-file", join(HERE, ".env"),
    "exec", "-T", "postgres",
    "psql", "-U", "darb", "-d", "darb", "-v", "ON_ERROR_STOP=1", "-Atc", sql,
  ], { encoding: "utf8" });
}

const login = (email) => post("/auth/login", null, { email, password: PASSWORD });

async function account(key, fullName, role, gender) {
  const email = `${key}@livingpath.test`;
  await post("/auth/register", null, { fullName, email, password: PASSWORD, role, gender });
  const session = await login(email);
  return { key, fullName, email, role, id: session.userId, token: session.accessToken };
}

// Calendar helpers: dates are plain YYYY-MM-DD strings in the mosque's timezone.
const todayIn = (zone) => new Intl.DateTimeFormat("en-CA", { timeZone: zone }).format(new Date());
const addDays = (date, n) =>
  new Date(Date.parse(`${date}T00:00:00Z`) + n * 86_400_000).toISOString().slice(0, 10);
const mondayOf = (date) => addDays(date, -((new Date(`${date}T00:00:00Z`).getUTCDay() + 6) % 7));

const WEEKS = 6; // the current week and the five before it
const SESSION_DAYS = [0, 1, 3]; // Monday, Tuesday, Thursday

/** Session dates up to today, oldest first; `week` 0 is the current week. */
function sessions(zone) {
  const today = todayIn(zone);
  const list = [];
  for (let week = WEEKS - 1; week >= 0; week--) {
    SESSION_DAYS.forEach((offset, day) => {
      const date = addDays(mondayOf(today), offset - 7 * week);
      if (date <= today) list.push({ date, week, day });
    });
  }
  return list;
}

const GRADES = ["EXCELLENT", "VERY_GOOD", "GOOD", "ACCEPTABLE", "POOR"];
const STATUSES = ["PRESENT", "PRESENT", "LATE", "PRESENT", "ABSENT", "PRESENT", "EXCUSED", "PRESENT", "LATE", "PRESENT", "PRESENT"];
const ABSENCE = ["SICK", "FAMILY", "TRAVEL", "PERSONAL", "OTHER"];

/**
 * This week is scripted so that the A1 ranking is stable on any weekday: rich leads, three peers
 * outscore mid, so mid can never be in the top three. Earlier weeks vary by student.
 */
function plan(student, session, index) {
  const { week, day } = session;
  if (week === 3 && day === 2) return { status: "HOLIDAY" };
  if (week === 0) {
    if (student.key === "student.rich") return { status: "PRESENT", grade: "EXCELLENT" };
    if (student.key === "student.mid") return { status: "LATE", grade: day === 0 ? "POOR" : null };
    const rank = student.peer ?? 0;
    return { status: rank < 3 ? "PRESENT" : "LATE", grade: GRADES[Math.min(rank + 1, 4)] };
  }
  let status;
  if (student.key === "student.rich") {
    status = week === 4 && day === 1 ? "ABSENT" : day === 2 && week % 2 ? "LATE" : "PRESENT";
  } else {
    status = STATUSES[(index * 3 + week * 5 + day) % STATUSES.length];
  }
  const attended = status === "PRESENT" || status === "LATE";
  const grade = attended && (day + index + week) % 3 !== 2
    ? GRADES[student.key === "student.rich" ? (week + day) % 2 : (index + week * 2 + day) % 5]
    : null;
  return { status, grade };
}

async function main() {
  await call("GET", "/health");
  // Read the marker from the database: logging in to test for it would itself add a session row.
  const seeded = psql(`SELECT count(*) FROM users WHERE email = '${SUPER_EMAIL}'`).trim() !== "0";
  if (seeded) {
    console.log(`Already seeded (${SUPER_EMAIL} exists); nothing changed. ` +
      "If an earlier run failed part-way, or the data is from a past week, run reset.sh first.");
    return;
  }

  // --- super admin -------------------------------------------------------------------------
  // Self-registration rejects SUPER_ADMIN and no endpoint can promote the first one, so this
  // is the one place that writes to the database directly.
  await post("/auth/register", null, { fullName: "Sam Superadmin", email: SUPER_EMAIL, password: PASSWORD, role: "student" });
  psql(`UPDATE users SET role = 'SUPER_ADMIN' WHERE email = '${SUPER_EMAIL}'`);
  const root = await login(SUPER_EMAIL);
  const superToken = root.accessToken;

  // --- mosques, admins, teachers, circles ----------------------------------------------------
  const mosqueA = await post("/mosques", superToken, {
    name: "مسجد النور — Al-Noor Test Mosque", city: "Riyadh", addressCountry: "SA",
    addressState: "Riyadh Province", timezone: "Asia/Riyadh",
  });
  const mosqueB = await post("/mosques", superToken, {
    name: "Lichtweg Testmoschee Berlin", city: "Berlin", addressCountry: "DE",
    addressState: "Berlin", timezone: "Europe/Berlin",
  });

  async function admin(key, name, mosque) {
    const user = await account(key, name, "mosque_admin");
    await post("/mosque-admins", superToken, {
      userId: user.id, mosqueId: mosque.id, permission: "FULL_ACCESS",
      isPrimaryAdmin: true, assignedBy: root.userId, auditReason: AUDIT,
    });
    return user;
  }
  const adminA = await admin("admin.a", "Huda Al-Farsi", mosqueA);
  const adminB = await admin("admin.b", "Jonas Weidenfeld", mosqueB);

  async function teacher(key, name, mosque, by) {
    const user = await account(key, name, "teacher");
    const profile = await post("/teachers", by.token, { userId: user.id, mosqueId: mosque.id });
    return { ...user, teacherId: profile.id };
  }
  const teacherA1 = await teacher("teacher.a1", "الأستاذ ياسر المنصور", mosqueA, adminA);
  const teacherA2 = await teacher("teacher.a2", "Emily Carter", mosqueA, adminA);
  const teacherB = await teacher("teacher.b", "Friederike Sommerfeld", mosqueB, adminB);

  async function circle(name, mosque, by, teach, zone) {
    const created = await post("/circles", by.token, {
      mosqueId: mosque.id, teacherId: teach.teacherId, name, level: "MEMORIZATION",
      type: "IN_PERSON", status: "ACTIVE", capacity: 15, daysOfWeek: "MONDAY,TUESDAY,THURSDAY",
      startTime: "17:00", endTime: "18:30",
    });
    return { id: created.id, mosque, by, teach, zone, students: [] };
  }
  const a1 = await circle("حلقة الفجر · A1", mosqueA, adminA, teacherA1, "Asia/Riyadh");
  const a2 = await circle("A2 Evening Circle", mosqueA, adminA, teacherA2, "Asia/Riyadh");
  const b1 = await circle("B1 Abendkreis", mosqueB, adminB, teacherB, "Europe/Berlin");

  // --- students ------------------------------------------------------------------------------
  const students = {};
  async function student(key, name, juz, mosque, by, circleRef, peer) {
    const user = await account(key, name, "student");
    const profile = await post("/students", by.token, { userId: user.id, mosqueId: mosque.id, memorizedJuz: juz });
    const record = { ...user, studentId: profile.id, circleId: circleRef?.id ?? null, peer };
    if (circleRef) {
      const enrollment = await post("/enrollments", by.token, {
        studentId: profile.id, circleId: circleRef.id, status: "ACTIVE", approvedBy: by.id,
        enrolledDate: addDays(todayIn(circleRef.zone), -7 * (WEEKS + 1)),
      });
      record.enrollmentId = enrollment.id;
      circleRef.students.push(record);
    }
    students[key] = record;
  }
  await student("student.rich", "Maryam Al-Hashimi", 12, mosqueA, adminA, a1);
  await student("student.mid", "Lukas Bergmann", 5, mosqueA, adminA, a1);
  await student("student.new", "Noah Fletcher", 0, mosqueA, adminA, a1);
  await student("peer.1", "عبدالرحمن بن يوسف القحطاني", 9, mosqueA, adminA, a1, 0);
  await student("peer.2", "Maximiliane-Theodora Khadijah Abdurrahman Al-Mustafawi Oberhausen-Lindenschmidt", 7, mosqueA, adminA, a1, 1);
  await student("peer.3", "Sophie Whitaker", 4, mosqueA, adminA, a1, 2);
  await student("peer.4", "فاطمة الزهراني", 3, mosqueA, adminA, a1, 3);
  await student("peer.5", "Jürgen Öztürk-Weiß", 2, mosqueA, adminA, a1, 4);
  await student("student.done", "خديجة العتيبي", 30, mosqueA, adminA, a2, 0);
  await student("peer.6", "Oliver Hayes", 6, mosqueA, adminA, a2, 2);
  await student("peer.7", "Annika Vogel", 1, mosqueA, adminA, a2, 3);
  await student("student.nocircle", "Ibrahim Walker", 2, mosqueA, adminA, null);
  await student("peer.8", "Leonie Brandt", 8, mosqueB, adminB, b1, 0);
  await student("peer.9", "Tariq Schönfelder", 3, mosqueB, adminB, b1, 2);

  // --- attendance and recitations ------------------------------------------------------------
  const recite = (circleRef, s, date, n, grade) => ({
    studentId: s.studentId, circleId: circleRef.id, teacherId: circleRef.teach.teacherId,
    surahNumber: 78 + (n % 37), ayahFrom: 1, ayahTo: 8 + (n % 10), grade,
    tajweedScore: grade ? 95 - GRADES.indexOf(grade) * 10 : null, sessionDate: date,
  });
  let n = 0;
  for (const circleRef of [a1, a2, b1]) {
    const token = circleRef.teach.token;
    for (const [index, s] of circleRef.students.entries()) {
      if (s.key === "student.new") continue;
      for (const session of sessions(circleRef.zone)) {
        const { status, grade } = plan(s, session, index);
        await post("/attendance", token, {
          enrollmentId: s.enrollmentId, circleId: circleRef.id, sessionDate: session.date, status,
          scheduledStart: "17:00", actualCheckIn: status === "PRESENT" ? "16:55" : status === "LATE" ? "17:14" : null,
          minutesLate: status === "LATE" ? 14 : null,
          absenceReason: status === "ABSENT" || status === "EXCUSED" ? ABSENCE[n % ABSENCE.length] : null,
          recordedBy: circleRef.teach.id,
        });
        if (grade) await post("/memorization", token, recite(circleRef, s, session.date, n, grade));
        n++;
      }
    }
  }

  // Self-reports: two stay unverified, one is graded by the teacher afterwards. A grade is
  // required (the database column is NOT NULL); unverified self-reports earn no points.
  for (const [key, verifyWith] of [["student.rich", null], ["student.mid", null], ["peer.3", "GOOD"]]) {
    const s = students[key];
    const own = (await login(s.email)).accessToken;
    const entry = await post("/memorization/me", own, recite(a1, s, todayIn(a1.zone), 3, "EXCELLENT"));
    if (verifyWith) await put(`/memorization/${entry.id}`, a1.teach.token, { grade: verifyWith });
  }

  // --- goals ---------------------------------------------------------------------------------
  // completed: days ago the goal was finished (null = still open).
  async function goal(key, circleRef, title, status, dueIn, completed, targetJuz) {
    const today = todayIn(circleRef.zone);
    const created = await post("/goals", circleRef.teach.token, {
      studentId: students[key].studentId, circleId: circleRef.id, title, targetJuz, status,
      dueDate: addDays(today, dueIn), setBy: circleRef.teach.id,
    });
    if (completed !== null) {
      await put(`/goals/${created.id}`, circleRef.teach.token, { completedDate: addDays(today, -completed) });
    }
  }
  await goal("student.rich", a1, "إتمام الجزء الثالث عشر", "IN_PROGRESS", 21, null, 13);
  await goal("student.rich", a1, "Revise Juz 30 without mistakes", "COMPLETED", 3, 0, 30); // on time, this week
  await goal("student.rich", a1, "Juz 29 wiederholen", "COMPLETED", -20, 22, 29); // on time
  await goal("student.mid", a1, "Juz 26 auswendig lernen", "IN_PROGRESS", 14, null, 26);
  await goal("student.mid", a1, "Memorise Surah Al-Mulk", "OVERDUE", -10, null, 29);
  await goal("student.mid", a1, "مراجعة جزء عمّ", "COMPLETED", -21, 14, 30); // late
  await goal("peer.1", a1, "Review the last five surahs", "COMPLETED", -12, 15, 30);
  await goal("student.done", a2, "المراجعة الشهرية للقرآن كاملًا", "IN_PROGRESS", 30, null, 30);
  await goal("student.nocircle", a2, "Find a study circle and keep revising", "OVERDUE", -5, null, 30);
  await goal("peer.8", b1, "Sure Yasin sicher vortragen", "IN_PROGRESS", 10, null, 23);

  // --- achievements --------------------------------------------------------------------------
  for (const [key, circleRef, type, title, ago] of [
    ["student.rich", a1, "MEMORIZATION", "١٢ جزءًا محفوظًا", 9],
    ["student.rich", a1, "ATTENDANCE", "Three weeks without missing a session", 4],
    ["student.rich", a1, "RECITATION", "Ausgezeichnete Rezitation", 16],
    ["student.rich", a1, "COMPETITION", "Winter recitation competition — 2nd place", 30],
    ["student.mid", a1, "MILESTONE", "Erster Monat im Kreis", 12],
    ["student.done", a2, "MILESTONE", "ختم القرآن الكريم", 25],
    ["peer.8", b1, "RECITATION", "Schöne Stimme", 6],
  ]) {
    await post("/achievements", circleRef.teach.token, {
      studentId: students[key].studentId, mosqueId: circleRef.mosque.id, type, title,
      description: "Fictional test achievement.", awardedBy: circleRef.teach.id,
      awardedDate: addDays(todayIn(circleRef.zone), -ago),
    });
  }

  // --- parents, encouragement ----------------------------------------------------------------
  const parentTwo = await account("parent.two", "Amina Al-Hashimi-Bergmann", "parent");
  const parentNone = await account("parent.none", "Daniel Okafor", "parent");
  for (const key of ["student.rich", "student.mid"]) {
    await post("/parent-students", adminA.token, {
      parentUserId: parentTwo.id, studentId: students[key].studentId, relationship: "Parent",
      isPrimary: true, receivesNotifications: true,
    });
  }
  await post("/encouragements", parentTwo.token, { studentId: students["student.rich"].studentId, code: "MASHALLAH" });

  // --- messages and notifications ------------------------------------------------------------
  const tokenOf = async (key) => (await login(students[key].email)).accessToken;
  const rich = { ...students["student.rich"], token: await tokenOf("student.rich") };
  const mid = { ...students["student.mid"], token: await tokenOf("student.mid") };
  for (const [from, to, content, read] of [
    [teacherA1, rich, "أحسنتِ في تسميع اليوم، استمري.", true],
    [rich, teacherA1, "جزاكم الله خيرًا يا أستاذ.", false],
    [teacherA1, mid, "Bitte wiederhole Sure Al-Mulk bis Donnerstag.", false],
    [mid, teacherA1, "Could we revise together before the next session?", false],
    [teacherA1, parentTwo, "Both of your children were in the circle this week.", false],
  ]) {
    const message = await post("/messages", from.token, {
      senderId: from.id, receiverId: to.id, circleId: a1.id, content,
    });
    if (read) await put(`/messages/${message.id}/read`, to.token);
  }
  for (const [to, title, body, status] of [
    [rich, "New goal", "Your teacher set a new goal for you.", "SENT"],
    [mid, "Ziel überfällig", "Ein Ziel ist überfällig. Sprich mit deiner Lehrkraft.", "SENT"],
    [parentTwo, "تذكير بالحلقة", "موعد الحلقة القادمة يوم الإثنين الساعة الخامسة مساءً.", "SENT"],
    [teacherA1, "Room change", "The next session is in the library.", "READ"],
  ]) {
    await post("/notifications", adminA.token, {
      mosqueId: mosqueA.id, recipientUserId: to.id, senderUserId: adminA.id,
      title, body, channel: "IN_APP", status,
    });
  }

  // --- accounts.json -------------------------------------------------------------------------
  const special = [
    { email: SUPER_EMAIL, role: "super_admin", id: root.userId },
    adminA, adminB, teacherA1, teacherA2, teacherB,
    ...["student.rich", "student.mid", "student.new", "student.done", "student.nocircle"].map((k) => students[k]),
    parentTwo, parentNone,
  ].map((a) => ({
    email: a.email, password: PASSWORD, role: a.role.toLowerCase(), id: a.id,
    studentId: a.studentId ?? null, circleId: a.circleId ?? null,
  }));
  writeFileSync(join(HERE, "accounts.json"), `${JSON.stringify(special, null, 2)}\n`, { mode: 0o600 });
  console.log(`Seeded. Special accounts are in ${join(HERE, "accounts.json")}`);
}

main().catch((error) => {
  console.error(error.message);
  console.error("Seeding failed part-way; run reset.sh before trying again.");
  process.exit(1);
});
