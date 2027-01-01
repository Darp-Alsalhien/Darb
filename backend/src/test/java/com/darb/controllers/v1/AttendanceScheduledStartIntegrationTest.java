package com.darb.controllers.v1;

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
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.nio.charset.StandardCharsets;
import java.time.LocalTime;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;

/**
 * Attendance posted without scheduledStart takes the circle's start time.
 * The circle starts at 17:30, so a value copied from the circle is distinguishable from any default.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class AttendanceScheduledStartIntegrationTest extends PostgresIntegrationTestBase {

    private static final String PASSWORD = "SecurePass123!";

    @Autowired
    private MockMvc mockMvc;
    @Autowired
    private UserRepository userRepository;

    private String admin;
    private String teacher;
    private String mosqueId;
    private String teacherId;
    private String teacherUserId;
    private String circleId;
    private String enrollmentId;

    @BeforeAll
    void setUp() throws Exception {
        admin = register("as-admin@test.darb", "Admin User", "mosque_admin");
        teacher = register("as-teacher@test.darb", "Teacher User", "teacher");
        register("as-student@test.darb", "Student User", "student");

        mosqueId = read(create(admin, "/api/v1/mosques/onboard", """
                {"name": "Scheduled Start Mosque", "city": "Riyadh", "addressState": "Riyadh Province"}"""),
                "$.data.mosque.id");
        teacherUserId = userRepository.findByEmail("as-teacher@test.darb").orElseThrow().getId().toString();
        teacherId = read(create(admin, "/api/v1/teachers",
                "{\"userId\": \"%s\", \"mosqueId\": \"%s\"}".formatted(teacherUserId, mosqueId)), "$.data.id");
        circleId = read(create(admin, "/api/v1/circles", """
                {"mosqueId": "%s", "teacherId": "%s", "name": "Evening Circle", "level": "BEGINNER",
                 "type": "IN_PERSON", "capacity": 20, "startTime": "17:30", "endTime": "18:30"}"""
                .formatted(mosqueId, teacherId)), "$.data.id");
        String studentId = read(create(admin, "/api/v1/students",
                "{\"userId\": \"%s\", \"mosqueId\": \"%s\"}"
                        .formatted(userRepository.findByEmail("as-student@test.darb").orElseThrow().getId(), mosqueId)),
                "$.data.id");
        enrollmentId = read(create(admin, "/api/v1/enrollments",
                "{\"studentId\": \"%s\", \"circleId\": \"%s\", \"status\": \"ACTIVE\"}"
                        .formatted(studentId, circleId)), "$.data.id");
    }

    @Test
    void create_withoutScheduledStart_usesCircleStartTime() throws Exception {
        String json = create(teacher, "/api/v1/attendance", """
                {"enrollmentId": "%s", "circleId": "%s", "sessionDate": "2027-01-04", "status": "PRESENT",
                 "recordedBy": "%s"}"""
                .formatted(enrollmentId, circleId, teacherUserId));

        assertEquals(LocalTime.of(17, 30), LocalTime.parse(read(json, "$.data.scheduledStart")));
    }

    @Test
    void create_withScheduledStart_keepsTheRequestedTime() throws Exception {
        String json = create(teacher, "/api/v1/attendance", """
                {"enrollmentId": "%s", "circleId": "%s", "sessionDate": "2027-01-05", "status": "PRESENT",
                 "scheduledStart": "06:45", "recordedBy": "%s"}"""
                .formatted(enrollmentId, circleId, teacherUserId));

        assertEquals(LocalTime.of(6, 45), LocalTime.parse(read(json, "$.data.scheduledStart")));
    }

    private String register(String email, String fullName, String role) throws Exception {
        create(null, "/api/v1/auth/register", """
                {"fullName": "%s", "email": "%s", "password": "%s", "role": "%s"}"""
                .formatted(fullName, email, PASSWORD, role));
        return read(ok(null, json(post("/api/v1/auth/login"),
                "{\"email\": \"%s\", \"password\": \"%s\"}".formatted(email, PASSWORD))), "$.data.accessToken");
    }

    private String create(String token, String path, String body) throws Exception {
        return expect(201, token, json(post(path), body));
    }

    private String ok(String token, MockHttpServletRequestBuilder request) throws Exception {
        return expect(200, token, request);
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

    private static MockHttpServletRequestBuilder json(MockHttpServletRequestBuilder request, String body) {
        return request.contentType(MediaType.APPLICATION_JSON).content(body);
    }

    private static String read(String json, String path) {
        return JsonPath.read(json, path);
    }
}
