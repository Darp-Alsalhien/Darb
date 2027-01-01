package com.darb.controllers.v1;

import com.darb.entities.enums.AttendanceStatus;
import com.darb.repositories.UserRepository;
import com.darb.support.PostgresIntegrationTestBase;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;

/**
 * POST /api/v1/attendance/{id}/excuse only works on an absence.
 * An absence may be excused by the student or a linked parent.
 * An excuse the student sent, not yet confirmed by staff, may be changed only by a parent. A student who tries again
 * is refused with 400 and the record stays unchanged, so a student cannot replace the reason or document a parent sent.
 * An excuse confirmed by staff, and every other status, is refused with 400 and the record stays unchanged.
 * Callers without access get 403 before the status rule is checked.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class AttendanceExcuseStatusIntegrationTest extends PostgresIntegrationTestBase {

    private static final String PASSWORD = "SecurePass123!";
    private static final LocalDate FIRST_SESSION = LocalDate.of(2027, 2, 1);
    private static final String PARENT_NOTE_URL = "https://files.test.darb/parent-note";
    private static final String CHILD_REPLACEMENT_URL = "https://files.test.darb/child-replaced";

    @Autowired
    private MockMvc mockMvc;
    @Autowired
    private UserRepository userRepository;

    private String admin;
    private String teacher;
    private String teacherUserId;
    private String studentToken;
    private String parentToken;
    private String classmateToken;
    private String circleId;
    private String enrollmentId;
    private final AtomicInteger sessionCounter = new AtomicInteger();

    @BeforeAll
    void setUp() throws Exception {
        admin = register("ex-admin@test.darb", "Excuse Admin", "mosque_admin");
        teacher = register("ex-teacher@test.darb", "Excuse Teacher", "teacher");
        studentToken = register("ex-student@test.darb", "Excuse Student", "student");
        classmateToken = register("ex-classmate@test.darb", "Excuse Classmate", "student");
        parentToken = register("ex-parent@test.darb", "Excuse Parent", "parent");

        String mosqueId = read(create(admin, "/api/v1/mosques/onboard", """
                {"name": "Excuse Status Mosque", "city": "Riyadh", "addressState": "Riyadh Province"}"""),
                "$.data.mosque.id");
        teacherUserId = userId("ex-teacher@test.darb");
        String teacherId = read(create(admin, "/api/v1/teachers",
                "{\"userId\": \"%s\", \"mosqueId\": \"%s\"}".formatted(teacherUserId, mosqueId)), "$.data.id");
        circleId = read(create(admin, "/api/v1/circles", """
                {"mosqueId": "%s", "teacherId": "%s", "name": "Excuse Circle", "level": "BEGINNER",
                 "type": "IN_PERSON", "capacity": 20, "startTime": "17:30", "endTime": "18:30"}"""
                .formatted(mosqueId, teacherId)), "$.data.id");

        String studentId = createStudent(admin, "ex-student@test.darb", mosqueId);
        enrollmentId = enroll(admin, studentId);
        enroll(admin, createStudent(admin, "ex-classmate@test.darb", mosqueId));

        create(admin, "/api/v1/parent-students", """
                {"parentUserId": "%s", "studentId": "%s", "relationship": "parent"}"""
                .formatted(userId("ex-parent@test.darb"), studentId));
    }

    @Test
    void studentExcusesOwnAbsence() throws Exception {
        String id = newRecord(AttendanceStatus.ABSENT);

        MvcResult result = excuse(studentToken, id, "sick");

        assertEquals(200, result.getResponse().getStatus(), body(result));
        assertEquals("EXCUSED", JsonPath.read(body(result), "$.data.status"));
        assertEquals(true, JsonPath.read(body(result), "$.data.excuseSelfSubmitted"));
    }

    @Test
    void linkedParentExcusesAbsence() throws Exception {
        String id = newRecord(AttendanceStatus.ABSENT);

        MvcResult result = excuse(parentToken, id, "family");

        assertEquals(200, result.getResponse().getStatus(), body(result));
        assertEquals("EXCUSED", JsonPath.read(body(result), "$.data.status"));
        assertEquals(true, JsonPath.read(body(result), "$.data.excuseSelfSubmitted"));
    }

    @Test
    void studentCannotExcusePresentRecord() throws Exception {
        assertRefusedAndUnchanged(newRecord(AttendanceStatus.PRESENT), studentToken);
    }

    @Test
    void studentCannotExcuseLateRecord() throws Exception {
        assertRefusedAndUnchanged(newRecord(AttendanceStatus.LATE), studentToken);
    }

    @Test
    void studentCannotExcuseHolidayRecord() throws Exception {
        assertRefusedAndUnchanged(newRecord(AttendanceStatus.HOLIDAY), studentToken);
    }

    @Test
    void parentCannotChangeExcuseConfirmedByTeacher() throws Exception {
        String id = newRecord(AttendanceStatus.ABSENT);
        expect(200, teacher, json(put("/api/v1/attendance/" + id),
                "{\"status\": \"EXCUSED\", \"absenceReason\": \"FAMILY\"}"));

        String confirmed = record(id);
        assertEquals("EXCUSED", JsonPath.read(confirmed, "$.data.status"));
        assertEquals(false, JsonPath.read(confirmed, "$.data.excuseSelfSubmitted"));

        assertRefusedAndUnchanged(id, parentToken);
    }

    @Test
    void parentUpdatesUnconfirmedExcuse() throws Exception {
        String id = newRecord(AttendanceStatus.ABSENT);
        assertEquals(200, excuse(studentToken, id, "sick").getResponse().getStatus());

        MvcResult result = excuse(parentToken, id, "family");

        assertEquals(200, result.getResponse().getStatus(), body(result));
        assertEquals("EXCUSED", JsonPath.read(body(result), "$.data.status"));
        assertEquals("FAMILY", JsonPath.read(body(result), "$.data.absenceReason"));
        assertEquals(true, JsonPath.read(body(result), "$.data.excuseSelfSubmitted"));
    }

    @Test
    void studentCannotReplaceExcuseParentSentWithDocument() throws Exception {
        String id = newRecord(AttendanceStatus.ABSENT);
        MvcResult parentResult = excuseWithDocument(parentToken, id, "sick", PARENT_NOTE_URL);
        assertEquals(200, parentResult.getResponse().getStatus(), body(parentResult));
        String before = record(id);

        MvcResult result = excuseWithDocument(studentToken, id, "travel", CHILD_REPLACEMENT_URL);

        assertEquals(400, result.getResponse().getStatus(), body(result));
        assertEquals("An excuse was already sent", JsonPath.read(body(result), "$.message"));
        String after = record(id);
        assertEquals("SICK", JsonPath.read(after, "$.data.absenceReason"));
        assertEquals(PARENT_NOTE_URL, JsonPath.read(after, "$.data.excuseDocumentUrl"));
        for (String path : List.of("$.data.status", "$.data.absenceReason", "$.data.excuseDocumentUrl",
                "$.data.excuseSelfSubmitted")) {
            assertEquals(field(before, path), field(after, path), path);
        }
    }

    @Test
    void parentChangesExcuseStudentSent() throws Exception {
        String id = newRecord(AttendanceStatus.ABSENT);
        assertEquals(200, excuse(studentToken, id, "sick").getResponse().getStatus());

        MvcResult result = excuseWithDocument(parentToken, id, "family", PARENT_NOTE_URL);

        assertEquals(200, result.getResponse().getStatus(), body(result));
        assertEquals("FAMILY", JsonPath.read(body(result), "$.data.absenceReason"));
        assertEquals(PARENT_NOTE_URL, JsonPath.read(body(result), "$.data.excuseDocumentUrl"));
        assertEquals(true, JsonPath.read(body(result), "$.data.excuseSelfSubmitted"));
    }

    @Test
    void studentCannotSendExcuseTwice() throws Exception {
        String id = newRecord(AttendanceStatus.ABSENT);
        assertEquals(200, excuse(studentToken, id, "sick").getResponse().getStatus());
        String before = record(id);

        MvcResult result = excuse(studentToken, id, "travel");

        assertEquals(400, result.getResponse().getStatus(), body(result));
        assertEquals("An excuse was already sent", JsonPath.read(body(result), "$.message"));
        String after = record(id);
        for (String path : List.of("$.data.status", "$.data.absenceReason", "$.data.excuseSelfSubmitted")) {
            assertEquals(field(before, path), field(after, path), path);
        }
    }

    @Test
    void unrelatedStudentGets403BeforeStatusIsChecked() throws Exception {
        String absent = newRecord(AttendanceStatus.ABSENT);
        assertEquals(403, excuse(classmateToken, absent, "sick").getResponse().getStatus());
        assertEquals("ABSENT", JsonPath.read(record(absent), "$.data.status"));

        String present = newRecord(AttendanceStatus.PRESENT);
        assertEquals(403, excuse(classmateToken, present, "sick").getResponse().getStatus());
        assertEquals("PRESENT", JsonPath.read(record(present), "$.data.status"));
    }

    private void assertRefusedAndUnchanged(String id, String token) throws Exception {
        String before = record(id);

        MvcResult result = excuse(token, id, "travel");

        assertEquals(400, result.getResponse().getStatus(), body(result));
        assertEquals("Only an absence can be excused", JsonPath.read(body(result), "$.message"));
        String after = record(id);
        for (String path : List.of("$.data.status", "$.data.absenceReason", "$.data.excuseSelfSubmitted")) {
            assertEquals(field(before, path), field(after, path), path);
        }
    }

    private String newRecord(AttendanceStatus status) throws Exception {
        String date = FIRST_SESSION.plusDays(sessionCounter.getAndIncrement()).toString();
        return read(create(teacher, "/api/v1/attendance", """
                {"enrollmentId": "%s", "circleId": "%s", "sessionDate": "%s", "status": "%s",
                 "recordedBy": "%s"}"""
                .formatted(enrollmentId, circleId, date, status.name(), teacherUserId)), "$.data.id");
    }

    private MvcResult excuse(String token, String id, String reason) throws Exception {
        return mockMvc.perform(json(post("/api/v1/attendance/" + id + "/excuse")
                        .header("Authorization", "Bearer " + token),
                "{\"absenceReason\": \"%s\"}".formatted(reason)))
                .andReturn();
    }

    private MvcResult excuseWithDocument(String token, String id, String reason, String documentUrl) throws Exception {
        return mockMvc.perform(json(post("/api/v1/attendance/" + id + "/excuse")
                        .header("Authorization", "Bearer " + token),
                "{\"absenceReason\": \"%s\", \"excuseDocumentUrl\": \"%s\"}".formatted(reason, documentUrl)))
                .andReturn();
    }

    private String record(String id) throws Exception {
        return expect(200, teacher, get("/api/v1/attendance/" + id));
    }

    private String createStudent(String token, String email, String mosqueId) throws Exception {
        return read(create(token, "/api/v1/students",
                "{\"userId\": \"%s\", \"mosqueId\": \"%s\"}".formatted(userId(email), mosqueId)), "$.data.id");
    }

    private String enroll(String token, String studentId) throws Exception {
        return read(create(token, "/api/v1/enrollments",
                "{\"studentId\": \"%s\", \"circleId\": \"%s\", \"status\": \"ACTIVE\"}"
                        .formatted(studentId, circleId)), "$.data.id");
    }

    private String register(String email, String fullName, String role) throws Exception {
        create(null, "/api/v1/auth/register", """
                {"fullName": "%s", "email": "%s", "password": "%s", "role": "%s"}"""
                .formatted(fullName, email, PASSWORD, role));
        return read(expect(200, null, json(post("/api/v1/auth/login"),
                "{\"email\": \"%s\", \"password\": \"%s\"}".formatted(email, PASSWORD))), "$.data.accessToken");
    }

    private String userId(String email) {
        return userRepository.findByEmail(email).orElseThrow().getId().toString();
    }

    private String create(String token, String path, String body) throws Exception {
        return expect(201, token, json(post(path), body));
    }

    private String expect(int status, String token, MockHttpServletRequestBuilder request) throws Exception {
        if (token != null) {
            request.header("Authorization", "Bearer " + token);
        }
        MvcResult result = mockMvc.perform(request).andReturn();
        assertEquals(status, result.getResponse().getStatus(), body(result));
        return body(result);
    }

    private static String body(MvcResult result) throws Exception {
        return result.getResponse().getContentAsString(StandardCharsets.UTF_8);
    }

    private static MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String body) {
        return request.contentType(MediaType.APPLICATION_JSON).content(body);
    }

    private static String read(String json, String path) {
        return JsonPath.read(json, path);
    }

    private static String field(String json, String path) {
        Object value = JsonPath.read(json, path);
        return String.valueOf(value);
    }
}
