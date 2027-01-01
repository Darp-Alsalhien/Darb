package com.darb.controllers.v1;

import com.darb.repositories.UserRepository;
import com.darb.support.PostgresIntegrationTestBase;
import com.jayway.jsonpath.JsonPath;
import jakarta.persistence.EntityManagerFactory;
import org.hibernate.SessionFactory;
import org.hibernate.stat.Statistics;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;

/**
 * Circle 1 of mosque A holds Alice (child of parentA), Bilal (child of parentB) and Zed (no activity).
 * Circle 2 of mosque A holds Omar. Mosque B has its own teacher.
 */
@SpringBootTest(properties = "spring.jpa.properties.hibernate.generate_statistics=true")
@AutoConfigureMockMvc
@ActiveProfiles("test")
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class LivingPathIntegrationTest extends PostgresIntegrationTestBase {

    private static final String PASSWORD = "SecurePass123!";
    private static final String MY_WORLD = "/api/v1/journey/me/world";

    @Autowired
    private MockMvc mockMvc;
    @Autowired
    private UserRepository userRepository;
    @Autowired
    private EntityManagerFactory entityManagerFactory;

    private String admin;
    private String teacher;
    private String otherTeacher;
    private String parentA;
    private String parentB;
    private String unlinkedParent;
    private String alice;
    private String omar;
    private String mosqueId;
    private String teacherId;
    private String otherTeacherId;
    private String teacherUserId;
    private String circle1;
    private String circle2;
    private String aliceId;
    private String bilalId;
    private String zedId;
    private String omarId;
    private String bilal;
    private String aliceEnrollment;
    private String bilalEnrollment;
    private LocalDate monday;

    @BeforeAll
    void setUp() throws Exception {
        admin = register("lp-admin@test.darb", "Admin User", "mosque_admin");
        String otherAdmin = register("lp-admin-b@test.darb", "Admin Other", "mosque_admin");
        teacher = register("lp-teacher@test.darb", "Teacher User", "teacher");
        otherTeacher = register("lp-teacher-b@test.darb", "Teacher Other", "teacher");
        parentA = register("lp-parent-a@test.darb", "Parent Alpha", "parent");
        parentB = register("lp-parent-b@test.darb", "Parent Beta", "parent");
        unlinkedParent = register("lp-parent-c@test.darb", "Parent Gamma", "parent");
        alice = register("lp-alice@test.darb", "Alice Anderson", "student");
        bilal = register("lp-bilal@test.darb", "Bilal Barakat", "student");
        register("lp-zed@test.darb", "Zed Zimmer", "student");
        omar = register("lp-omar@test.darb", "Omar Osman", "student");

        mosqueId = read(create(admin, "/api/v1/mosques/onboard", """
                {"name": "Living Path A", "city": "Riyadh", "addressState": "Riyadh Province"}"""), "$.data.mosque.id");
        String otherMosqueId = read(create(otherAdmin, "/api/v1/mosques/onboard", """
                {"name": "Living Path B", "city": "Riyadh", "addressState": "Riyadh Province"}"""), "$.data.mosque.id");

        teacherUserId = userId("lp-teacher@test.darb");
        teacherId = createTeacher(admin, "lp-teacher@test.darb", mosqueId);
        otherTeacherId = createTeacher(otherAdmin, "lp-teacher-b@test.darb", otherMosqueId);

        circle1 = createCircle("Circle One");
        circle2 = createCircle("Circle Two");
        aliceId = createStudent("lp-alice@test.darb");
        bilalId = createStudent("lp-bilal@test.darb");
        zedId = createStudent("lp-zed@test.darb");
        omarId = createStudent("lp-omar@test.darb");
        aliceEnrollment = enroll(aliceId, circle1);
        bilalEnrollment = enroll(bilalId, circle1);
        enroll(zedId, circle1);
        enroll(omarId, circle2);
        link("lp-parent-a@test.darb", aliceId);
        link("lp-parent-b@test.darb", bilalId);

        monday = LocalDate.parse(read(ok(teacher, get(leaderboard(circle1))), "$.data.weekStart"));

        // Alice: present 10 + late 6 + excellent 20 = 36. Bilal: present 10.
        attend(aliceEnrollment, 0, "PRESENT");
        attend(aliceEnrollment, 1, "LATE");
        recite(aliceId, 0, "EXCELLENT");
        recite(aliceId, 0, "POOR");
        attend(bilalEnrollment, 0, "PRESENT");
    }

    @Test
    void journey_happyPath() throws Exception {
        String json = ok(alice, get(journey(aliceId)));

        assertEquals("Alice Anderson", read(json, "$.data.fullName"));
        assertEquals(36, num(json, "$.data.totalPoints"));
        assertEquals(30, num(json, "$.data.totalJuz"));
        assertEquals(1, num(json, "$.data.level.number"));
        assertEquals(100, num(json, "$.data.level.pointsForNext"));
        assertEquals(2, num(json, "$.data.currentStreak"));
        assertEquals(36, num(json, "$.data.week.points"));
        assertEquals(2, num(json, "$.data.week.sessionsAttended"));
        assertEquals(2, num(json, "$.data.week.sessionsScheduled"));
        assertEquals(2, num(json, "$.data.week.recitations"));
        assertEquals(8, num(json, "$.data.history.length()"));
        assertEquals(36, num(json, "$.data.history[7].points"));
        assertEquals(21, num(json, "$.data.badges.length()"));
        assertEquals(circle1, read(json, "$.data.circles[0].id"));
        ok(parentA, get(journey(aliceId)));
        ok(teacher, get(journey(aliceId)));
    }

    @Test
    void leaderboard_happyPath_forStudentParentAndStaff() throws Exception {
        String asStudent = ok(alice, get(leaderboard(circle1)));
        assertEquals(3, num(asStudent, "$.data.participants"));
        assertEquals("Alice A.", read(asStudent, "$.data.top[0].displayName"));
        assertEquals(1, num(asStudent, "$.data.me.rank"));
        assertEquals(36, num(asStudent, "$.data.me.points"));
        assertEquals(2, num(asStudent, "$.data.top.length()"));
        assertEquals(120, num(asStudent, "$.data.challenge.targetPoints"));
        assertEquals(46, num(asStudent, "$.data.challenge.currentPoints"));

        String asParent = ok(parentB, get(leaderboard(circle1) + "?studentId=" + bilalId));
        assertEquals(2, num(asParent, "$.data.me.rank"));
        assertTrue(JsonPath.<Boolean>read(asParent, "$.data.top[1].isMe"));

        String asStaff = ok(teacher, get(leaderboard(circle1)));
        assertEquals(2, num(asStaff, "$.data.all.length()"));
        assertEquals("Alice Anderson", read(asStaff, "$.data.all[0].fullName"));
        assertTrue(asStaff.contains("\"me\":null"));
    }

    @Test
    void leaderboard_studentAndParentNeverSeeOtherStudentsIdOrFullName() throws Exception {
        for (String json : new String[] {
                ok(alice, get(leaderboard(circle1))),
                ok(parentA, get(leaderboard(circle1) + "?studentId=" + aliceId))}) {
            assertFalse(json.contains(bilalId) || json.contains(zedId) || json.contains(aliceId), json);
            assertFalse(json.contains("Barakat") || json.contains("Zimmer") || json.contains("Anderson"), json);
            assertFalse(json.contains("\"all\""), json);
        }
    }

    @Test
    void leaderboard_usesAFixedNumberOfQueries() throws Exception {
        Statistics statistics = entityManagerFactory.unwrap(SessionFactory.class).getStatistics();
        statistics.clear();
        ok(teacher, get(leaderboard(circle1)));
        long threeStudents = statistics.getPrepareStatementCount();
        statistics.clear();
        ok(teacher, get(leaderboard(circle2)));

        assertEquals(statistics.getPrepareStatementCount(), threeStudents);
    }

    @Test
    void pathWorld_defaultsToValleyAndAStudentChangeIsSeenByTheirParent() throws Exception {
        String studentId = register2("lp-rayan@test.darb", "Rayan Rahman");
        register("lp-parent-d@test.darb", "Parent Delta", "parent");
        link("lp-parent-d@test.darb", studentId);
        String rayan = login("lp-rayan@test.darb");
        String parent = login("lp-parent-d@test.darb");
        assertEquals("VALLEY", read(ok(rayan, get(journey(studentId))), "$.data.pathWorld"));

        String changed = ok(rayan, json(put(MY_WORLD), "{\"world\": \"SEA\"}"));
        assertEquals(studentId, read(changed, "$.data.studentId"));
        assertEquals("SEA", read(changed, "$.data.pathWorld"));
        assertEquals("SEA", read(ok(rayan, get(journey(studentId))), "$.data.pathWorld"));
        assertEquals("SEA", read(ok(parent, get(journey(studentId))), "$.data.pathWorld"));
        // Another student's record is untouched.
        assertEquals("VALLEY", read(ok(alice, get(journey(aliceId))), "$.data.pathWorld"));
    }

    @Test
    void pathWorld_unknownOrMissingValueIsRejected() throws Exception {
        for (String body : new String[] {"{\"world\": \"MOON\"}", "{\"world\": \"sea\"}", "{\"world\": null}", "{}"}) {
            String rejected = expect(400, omar, json(put(MY_WORLD), body));
            assertEquals("world must be one of [VALLEY, STARS, GARDEN, SEA, SUMMIT]", read(rejected, "$.message"));
        }
        assertEquals("VALLEY", read(ok(omar, get(journey(omarId))), "$.data.pathWorld"));
    }

    @Test
    void pathWorld_onlyStudentsMayChooseAndATokenIsRequired() throws Exception {
        for (String token : new String[] {parentA, teacher, admin}) {
            expect(403, token, json(put(MY_WORLD), "{\"world\": \"SEA\"}"));
        }
        expect(401, null, json(put(MY_WORLD), "{\"world\": \"SEA\"}"));
    }

    @Test
    void teacherCheck_selfReportIgnoresTheClientTeacherAndUsesTheCircles() throws Exception {
        String studentId = register2("lp-tala@test.darb", "Tala Tamimi");
        String circle = createCircle("Circle Teacher Self");
        enroll(studentId, circle);
        String tala = login("lp-tala@test.darb");

        for (String claimed : new String[] {otherTeacherId, UUID.randomUUID().toString()}) {
            String created = expect(201, tala, json(post("/api/v1/memorization/me"),
                    recitation(studentId, circle, "").replace(teacherId, claimed)));
            assertEquals(teacherId, read(created, "$.data.teacherId"));
            assertEquals("Tala Tamimi", read(created, "$.data.studentName"));
        }
    }

    @Test
    void teacherCheck_staffMayNameOnlyATeacherOfTheCirclesMosque() throws Exception {
        String studentId = register2("lp-wael@test.darb", "Wael Wahab");
        String circle = createCircle("Circle Teacher Staff");
        enroll(studentId, circle);
        register("lp-teacher-sub@test.darb", "Teacher Substitute", "teacher");
        String substituteId = createTeacher(admin, "lp-teacher-sub@test.darb", mosqueId);
        String body = recitation(studentId, circle, ", \"grade\": \"GOOD\"");

        String rejected = expect(400, admin,
                json(post("/api/v1/memorization"), body.replace(teacherId, otherTeacherId)));
        assertEquals("teacherId must belong to a teacher of the circle's mosque", read(rejected, "$.message"));
        expect(404, admin, json(post("/api/v1/memorization"), body.replace(teacherId, UUID.randomUUID().toString())));

        String stoodIn = expect(201, teacher, json(post("/api/v1/memorization"), body.replace(teacherId, substituteId)));
        assertEquals(substituteId, read(stoodIn, "$.data.teacherId"));
    }

    @Test
    void studentName_isReturnedWithoutAQueryPerRow() throws Exception {
        String one = createCircle("Circle One Name");
        String three = createCircle("Circle Three Names");
        int n = 0;
        for (String circle : new String[] {one, three, three, three}) {
            String studentId = register2("lp-name-" + n + "@test.darb", "Named Student" + n++);
            enroll(studentId, circle);
            expect(201, teacher, json(post("/api/v1/memorization"),
                    recitation(studentId, circle, ", \"grade\": \"GOOD\"")));
        }
        Statistics statistics = entityManagerFactory.unwrap(SessionFactory.class).getStatistics();
        statistics.clear();
        String single = ok(teacher, get("/api/v1/memorization/circle/" + one));
        long singleRow = statistics.getPrepareStatementCount();
        statistics.clear();
        String several = ok(teacher, get("/api/v1/memorization/circle/" + three));

        assertEquals(singleRow, statistics.getPrepareStatementCount());
        assertEquals("Named Student0", read(single, "$.data.content[0].studentName"));
        assertEquals(3, num(several, "$.data.content.length()"));
        assertTrue(several.contains("Named Student3"), several);
    }

    @Test
    void mosqueAchievements_areListedForTeachersOfThatMosqueOnly() throws Exception {
        String path = "/api/v1/achievements/mosque/" + mosqueId;
        ok(teacher, get(path));
        ok(admin, get(path));
        for (String token : new String[] {otherTeacher, alice, parentA}) {
            expect(403, token, get(path));
        }
    }

    @Test
    void achievements_carryTheStudentNameWithoutAQueryPerRow() throws Exception {
        String list = "/api/v1/achievements/mosque/" + mosqueId;
        String firstId = register2("lp-award-0@test.darb", "Awarded Student0");
        String created = award(teacher, firstId);
        assertEquals("Awarded Student0", read(created, "$.data.studentName"));

        Statistics statistics = entityManagerFactory.unwrap(SessionFactory.class).getStatistics();
        statistics.clear();
        String one = ok(teacher, get(list));
        long oneRow = statistics.getPrepareStatementCount();
        assertEquals("Awarded Student0", read(one, "$.data.content[0].studentName"));

        // Further students, and a second awarder, so no association is shared by every row.
        award(admin, register2("lp-award-1@test.darb", "Awarded Student1"));
        award(teacher, register2("lp-award-2@test.darb", "Awarded Student2"));
        statistics.clear();
        String three = ok(teacher, get(list));

        assertEquals(oneRow, statistics.getPrepareStatementCount());
        assertEquals(3, num(three, "$.data.content.length()"));
        assertTrue(three.contains("Awarded Student1") && three.contains("Awarded Student2"), three);

        String id = read(created, "$.data.id");
        assertEquals("Awarded Student0", read(ok(teacher, get("/api/v1/achievements/" + id)), "$.data.studentName"));
        assertEquals("Awarded Student0",
                read(ok(teacher, get("/api/v1/achievements/student/" + firstId)), "$.data.content[0].studentName"));
    }

    private String award(String token, String studentId) throws Exception {
        return create(token, "/api/v1/achievements", """
                {"studentId": "%s", "mosqueId": "%s", "type": "MEMORIZATION", "title": "Juz Amma"}"""
                .formatted(studentId, mosqueId));
    }

    @Test
    void unknownPath_is404InTheStandardErrorFormat() throws Exception {
        String body = expect(404, teacher, get("/api/v1/no-such-thing"));
        assertEquals("Resource not found", read(body, "$.message"));
        assertFalse(JsonPath.<Boolean>read(body, "$.success"));
        assertFalse(body.contains("no-such-thing"), body);
        expect(401, null, get("/api/v1/no-such-thing"));
    }

    @Test
    void excuseReason_isClearedOnlyWhenStaffMoveAwayFromExcused() throws Exception {
        String circle = createCircle("Circle Excuse Reason");
        String enrollment = enroll(register2("lp-basma@test.darb", "Basma Badr"), circle);
        String basma = login("lp-basma@test.darb");
        String first = "/api/v1/attendance/" + read(attend(circle, enrollment, 0, "ABSENT"), "$.data.id");
        String second = "/api/v1/attendance/" + read(attend(circle, enrollment, 1, "ABSENT"), "$.data.id");

        ok(basma, json(post(first + "/excuse"), "{\"absenceReason\": \"SICK\"}"));
        String confirmed = ok(teacher, json(put(first), "{\"status\": \"EXCUSED\"}"));
        assertEquals("SICK", read(confirmed, "$.data.absenceReason"));
        String reverted = ok(teacher, json(put(first), "{\"status\": \"ABSENT\"}"));
        assertTrue(reverted.contains("\"absenceReason\":null"), reverted);
        assertFalse(JsonPath.<Boolean>read(reverted, "$.data.excuseSelfSubmitted"));

        // A reason on a session that was never excused stays.
        ok(teacher, json(put(second), "{\"absenceReason\": \"TRAVEL\"}"));
        String late = ok(teacher, json(put(second), "{\"status\": \"LATE\"}"));
        assertEquals("TRAVEL", read(late, "$.data.absenceReason"));
    }

    @Test
    void updateJuz_happyPath_andRangeIsValidated() throws Exception {
        String json = ok(teacher, json(put(journey(omarId) + "/juz"), "{\"memorizedJuz\": 12}"));
        assertEquals(12, num(json, "$.data.memorizedJuz"));
        assertTrue(JsonPath.<Boolean>read(json, "$.data.badges[13].earned"));

        expect(400, teacher, json(put(journey(omarId) + "/juz"), "{\"memorizedJuz\": 31}"));
        expect(403, omar, json(put(journey(omarId) + "/juz"), "{\"memorizedJuz\": 30}"));
    }

    @Test
    void encouragement_happyPath() throws Exception {
        String created = expect(201, parentA, json(post("/api/v1/encouragements"), encouragement(aliceId)));
        assertEquals("MASHALLAH", read(created, "$.data.code"));

        String list = ok(alice, get(encouragements(aliceId)));
        assertEquals("Parent Alpha", read(list, "$.data[0].parentName"));
    }

    @Test
    void encouragement_sixthInADayIsRejected() throws Exception {
        for (int i = 0; i < 5; i++) {
            expect(201, parentB, json(post("/api/v1/encouragements"), encouragement(bilalId)));
        }
        expect(400, parentB, json(post("/api/v1/encouragements"), encouragement(bilalId)));
        assertEquals(5, num(ok(parentB, get(encouragements(bilalId))), "$.data.length()"));
    }

    @Test
    void forbidden_studentOfAnotherCircle() throws Exception {
        expect(403, omar, get(leaderboard(circle1)));
        expect(403, omar, get(journey(aliceId)));
        expect(403, omar, get(encouragements(aliceId)));
    }

    @Test
    void forbidden_studentRequestingAnotherStudent() throws Exception {
        expect(403, bilal, get(journey(aliceId)));
        expect(403, bilal, get(encouragements(aliceId)));
        expect(403, bilal, get(leaderboard(circle1) + "?studentId=" + aliceId));
    }

    @Test
    void forbidden_unlinkedParent() throws Exception {
        expect(403, unlinkedParent, get(journey(aliceId)));
        expect(403, unlinkedParent, get(leaderboard(circle1) + "?studentId=" + aliceId));
        expect(403, unlinkedParent, get(leaderboard(circle1)));
        expect(403, unlinkedParent, get(encouragements(aliceId)));
        expect(403, unlinkedParent, json(post("/api/v1/encouragements"), encouragement(aliceId)));
        // A linked parent whose child is not in that circle.
        expect(403, parentA, get(leaderboard(circle2) + "?studentId=" + aliceId));
    }

    @Test
    void forbidden_teacherOfAnotherMosque() throws Exception {
        expect(403, otherTeacher, get(journey(aliceId)));
        expect(403, otherTeacher, get(leaderboard(circle1)));
        expect(403, otherTeacher, get(encouragements(aliceId)));
        expect(403, otherTeacher, json(put(journey(aliceId) + "/juz"), "{\"memorizedJuz\": 1}"));
        expect(403, otherTeacher, get("/api/v1/memorization/circle/" + circle1));
        expect(403, otherTeacher, get("/api/v1/attendance/circle/" + circle1));
    }

    @Test
    void forbidden_studentAndParentOnRestrictedCircleEndpoints() throws Exception {
        for (String path : new String[] {"/api/v1/memorization/circle/", "/api/v1/attendance/circle/"}) {
            expect(403, alice, get(path + circle1));
            expect(403, parentA, get(path + circle1));
            ok(teacher, get(path + circle1));
            ok(admin, get(path + circle1));
        }
    }

    @Test
    void forbidden_nonParentPostingEncouragement() throws Exception {
        for (String token : new String[] {alice, teacher, admin}) {
            expect(403, token, json(post("/api/v1/encouragements"), encouragement(aliceId)));
        }
    }

    @Test
    void selfReport_isFlaggedByTheServerAndScoresOnlyAfterStaffGrade() throws Exception {
        String created = expect(201, omar, json(post("/api/v1/memorization/me"), """
                {"studentId": "%s", "circleId": "%s", "teacherId": "%s", "surahNumber": 1, "ayahFrom": 1,
                 "ayahTo": 7, "grade": "EXCELLENT", "sessionDate": "%s",
                 "selfReported": false, "verified": true}"""
                .formatted(omarId, circle2, teacherId, monday)));
        assertTrue(JsonPath.<Boolean>read(created, "$.data.selfReported"));
        assertFalse(JsonPath.<Boolean>read(created, "$.data.verified"));
        assertEquals(0, num(ok(omar, get(journey(omarId))), "$.data.totalPoints"));

        String updated = ok(teacher, json(put("/api/v1/memorization/" + read(created, "$.data.id")),
                "{\"grade\": \"GOOD\"}"));
        assertTrue(JsonPath.<Boolean>read(updated, "$.data.verified"));
        assertEquals(16, num(ok(omar, get(journey(omarId))), "$.data.totalPoints"));
    }

    @Test
    void selfReport_withoutGradeIsAcceptedAndScoresOnlyAfterStaffGrade() throws Exception {
        String studentId = register2("lp-huda@test.darb", "Huda Haddad");
        String circle = createCircle("Circle Ungraded");
        enroll(studentId, circle);
        String huda = login("lp-huda@test.darb");

        String created = expect(201, huda, json(post("/api/v1/memorization/me"), recitation(studentId, circle, "")));
        assertTrue(created.contains("\"grade\":null"), created);
        assertTrue(JsonPath.<Boolean>read(created, "$.data.selfReported"));
        assertFalse(JsonPath.<Boolean>read(created, "$.data.verified"));

        String journey = ok(huda, get(journey(studentId)));
        assertEquals(0, num(journey, "$.data.totalPoints"));
        assertEquals(0, num(journey, "$.data.week.recitations"));
        assertEquals(0, num(journey, "$.data.badges[0].progress"));
        assertEquals(0, num(ok(teacher, get(leaderboard(circle))), "$.data.challenge.currentPoints"));
        ok(huda, get("/api/v1/memorization/student/" + studentId));

        String updated = ok(teacher, json(put("/api/v1/memorization/" + read(created, "$.data.id")),
                "{\"grade\": \"VERY_GOOD\"}"));
        assertEquals("VERY_GOOD", read(updated, "$.data.grade"));
        assertTrue(JsonPath.<Boolean>read(updated, "$.data.verified"));
        journey = ok(huda, get(journey(studentId)));
        assertEquals(18, num(journey, "$.data.totalPoints"));
        assertEquals(1, num(journey, "$.data.week.recitations"));
    }

    @Test
    void selfReport_gradeScoreAndNotesSentByTheStudentAreStoredAsNull() throws Exception {
        String studentId = register2("lp-sami@test.darb", "Sami Saleh");
        String circle = createCircle("Circle Self Grade");
        enroll(studentId, circle);
        String sami = login("lp-sami@test.darb");

        String created = expect(201, sami, json(post("/api/v1/memorization/me"), recitation(studentId, circle,
                ", \"grade\": \"EXCELLENT\", \"tajweedScore\": 100, \"teacherNotes\": \"perfect\"")));
        String stored = ok(sami, get("/api/v1/memorization/" + read(created, "$.data.id")));
        for (String json : new String[] {created, stored}) {
            assertTrue(json.contains("\"grade\":null"), json);
            assertTrue(json.contains("\"tajweedScore\":null"), json);
            assertTrue(json.contains("\"teacherNotes\":null"), json);
        }
    }

    @Test
    void staffRecitation_withoutGradeIsRejected() throws Exception {
        String rejected = expect(400, teacher,
                json(post("/api/v1/memorization"), recitation(aliceId, circle1, "")));
        assertEquals("grade is required", read(rejected, "$.message"));
    }

    private String recitation(String studentId, String circleId, String extraFields) {
        return """
                {"studentId": "%s", "circleId": "%s", "teacherId": "%s", "surahNumber": 1, "ayahFrom": 1,
                 "ayahTo": 7, "sessionDate": "%s"%s}"""
                .formatted(studentId, circleId, teacherId, monday, extraFields);
    }

    @Test
    void excuse_selfSubmittedFlagIsSetByParentAndClearedByStaffStatusUpdate() throws Exception {
        String enrollment = enroll(register2("lp-yara@test.darb", "Yara Yildiz"), circle2);
        String attendanceId = read(attend(circle2, enrollment, 2, "ABSENT"), "$.data.id");
        String yara = login("lp-yara@test.darb");

        String excused = ok(yara, json(post("/api/v1/attendance/" + attendanceId + "/excuse"),
                "{\"absenceReason\": \"SICK\", \"excuseSelfSubmitted\": false}"));
        assertTrue(JsonPath.<Boolean>read(excused, "$.data.excuseSelfSubmitted"));

        String confirmed = ok(teacher, json(put("/api/v1/attendance/" + attendanceId),
                "{\"status\": \"EXCUSED\", \"excuseSelfSubmitted\": true}"));
        assertFalse(JsonPath.<Boolean>read(confirmed, "$.data.excuseSelfSubmitted"));
    }

    @Test
    void goal_completedWithoutDateGetsTodayAndScores() throws Exception {
        String studentId = register2("lp-nur@test.darb", "Nur Nasser");
        String circle = createCircle("Circle Goals");
        enroll(studentId, circle);
        String goal = """
                {"studentId": "%s", "circleId": "%s", "title": "Juz Amma", "status": "IN_PROGRESS",
                 "dueDate": "%s", "setBy": "%s"}""".formatted(studentId, circle, monday.plusDays(30), teacherUserId);
        String goalId = read(expect(201, teacher, json(post("/api/v1/goals"), goal)), "$.data.id");
        assertEquals("Juz Amma", read(ok(teacher, get(journey(studentId))), "$.data.nextGoal.title"));

        String completed = ok(teacher, json(put("/api/v1/goals/" + goalId), "{\"status\": \"COMPLETED\"}"));
        assertFalse(read(completed, "$.data.completedDate").isEmpty());

        String json = ok(teacher, get(journey(studentId)));
        assertEquals(30, num(json, "$.data.totalPoints"));
        assertTrue(json.contains("\"nextGoal\":null"));
        assertEquals(30, num(ok(teacher, get(leaderboard(circle))), "$.data.challenge.currentPoints"));
    }

    private static String journey(String studentId) {
        return "/api/v1/journey/student/" + studentId;
    }

    private static String leaderboard(String circleId) {
        return "/api/v1/journey/circle/" + circleId + "/leaderboard";
    }

    private static String encouragements(String studentId) {
        return "/api/v1/encouragements/student/" + studentId;
    }

    private static String encouragement(String studentId) {
        return "{\"studentId\": \"%s\", \"code\": \"MASHALLAH\"}".formatted(studentId);
    }

    private static MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String body) {
        return request.contentType(MediaType.APPLICATION_JSON).content(body);
    }

    private String expect(int status, String token, MockHttpServletRequestBuilder request) throws Exception {
        if (token != null) {
            request.header("Authorization", "Bearer " + token);
        }
        var response = mockMvc.perform(request).andReturn().getResponse();
        String body = response.getContentAsString(StandardCharsets.UTF_8);
        assertEquals(status, response.getStatus(), body);
        return body;
    }

    private String ok(String token, MockHttpServletRequestBuilder request) throws Exception {
        return expect(200, token, request);
    }

    private String create(String token, String path, String body) throws Exception {
        return expect(201, token, json(post(path), body));
    }

    private static String read(String json, String path) {
        return JsonPath.read(json, path);
    }

    private static int num(String json, String path) {
        return JsonPath.<Integer>read(json, path);
    }

    private String register(String email, String fullName, String role) throws Exception {
        create(null, "/api/v1/auth/register", """
                {"fullName": "%s", "email": "%s", "password": "%s", "role": "%s"}"""
                .formatted(fullName, email, PASSWORD, role));
        return login(email);
    }

    /** Registers a further student and returns the student id. */
    private String register2(String email, String fullName) throws Exception {
        register(email, fullName, "student");
        return createStudent(email);
    }

    private String login(String email) throws Exception {
        return read(ok(null, json(post("/api/v1/auth/login"),
                "{\"email\": \"%s\", \"password\": \"%s\"}".formatted(email, PASSWORD))), "$.data.accessToken");
    }

    private String userId(String email) {
        return userRepository.findByEmail(email).orElseThrow().getId().toString();
    }

    private String createTeacher(String adminToken, String email, String mosque) throws Exception {
        return read(create(adminToken, "/api/v1/teachers",
                "{\"userId\": \"%s\", \"mosqueId\": \"%s\"}".formatted(userId(email), mosque)), "$.data.id");
    }

    private String createStudent(String email) throws Exception {
        return read(create(admin, "/api/v1/students",
                "{\"userId\": \"%s\", \"mosqueId\": \"%s\"}".formatted(userId(email), mosqueId)), "$.data.id");
    }

    private String createCircle(String name) throws Exception {
        return read(create(admin, "/api/v1/circles", """
                {"mosqueId": "%s", "teacherId": "%s", "name": "%s", "level": "BEGINNER", "type": "IN_PERSON",
                 "capacity": 20, "startTime": "16:00", "endTime": "18:00"}"""
                .formatted(mosqueId, teacherId, name)), "$.data.id");
    }

    private String enroll(String studentId, String circleId) throws Exception {
        return read(create(admin, "/api/v1/enrollments",
                "{\"studentId\": \"%s\", \"circleId\": \"%s\", \"status\": \"ACTIVE\"}"
                        .formatted(studentId, circleId)), "$.data.id");
    }

    private void link(String parentEmail, String studentId) throws Exception {
        create(admin, "/api/v1/parent-students",
                "{\"parentUserId\": \"%s\", \"studentId\": \"%s\"}".formatted(userId(parentEmail), studentId));
    }

    private void attend(String enrollmentId, int day, String status) throws Exception {
        attend(circle1, enrollmentId, day, status);
    }

    private String attend(String circleId, String enrollmentId, int day, String status) throws Exception {
        return create(admin, "/api/v1/attendance", """
                {"enrollmentId": "%s", "circleId": "%s", "sessionDate": "%s", "status": "%s",
                 "scheduledStart": "16:00", "recordedBy": "%s"}"""
                .formatted(enrollmentId, circleId, monday.plusDays(day), status, teacherUserId));
    }

    private void recite(String studentId, int day, String grade) throws Exception {
        create(teacher, "/api/v1/memorization", """
                {"studentId": "%s", "circleId": "%s", "teacherId": "%s", "surahNumber": 1, "ayahFrom": 1,
                 "ayahTo": 7, "grade": "%s", "sessionDate": "%s"}"""
                .formatted(studentId, circle1, teacherId, grade, monday.plusDays(day)));
    }
}
