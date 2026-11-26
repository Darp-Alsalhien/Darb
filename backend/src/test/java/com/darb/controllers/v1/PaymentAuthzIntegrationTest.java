package com.darb.controllers.v1;

import com.darb.repositories.StudentRepository;
import com.darb.repositories.TeacherRepository;
import com.darb.repositories.UserRepository;
import com.darb.support.MembershipFixtures;
import com.darb.support.PostgresIntegrationTestBase;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** Task 5: foreign student/circle bind must not create a payment. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class PaymentAuthzIntegrationTest extends PostgresIntegrationTestBase {

    private static final String PASSWORD = "P@ssw0rd1!";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private StudentRepository studentRepository;

    @Autowired
    private TeacherRepository teacherRepository;

    @Test
    void mosqueAdmin_createPayment_foreignStudentAndCircle_returns403() throws Exception {
        String tag = UUID.randomUUID().toString();
        String adminAEmail = "admin-a-pay-" + tag + "@test.darb";
        String adminBEmail = "admin-b-pay-" + tag + "@test.darb";
        registerRole(adminAEmail, "mosque_admin");
        registerRole(adminBEmail, "mosque_admin");
        String tokenA = login(adminAEmail);
        String tokenB = login(adminBEmail);

        String mosqueAId = onboardMosque(tokenA, "Mosque A Pay " + tag);
        String mosqueBId = onboardMosque(tokenB, "Mosque B Pay " + tag);

        String studentEmail = "student-b-pay-" + tag + "@test.darb";
        String teacherEmail = "teacher-b-pay-" + tag + "@test.darb";
        registerRole(studentEmail, "student");
        registerRole(teacherEmail, "teacher");
        String studentUserId = userRepository.findByEmail(studentEmail).orElseThrow().getId().toString();
        String teacherUserId = userRepository.findByEmail(teacherEmail).orElseThrow().getId().toString();
        String studentBId = seatStudent(tokenB, studentUserId, mosqueBId);
        String teacherBId = seatTeacher(tokenB, teacherUserId, mosqueBId);
        String circleBId = createCircle(tokenB, mosqueBId, teacherBId, "Circle B Pay");

        mockMvc.perform(post("/api/v1/payments")
                        .header("Authorization", "Bearer " + tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "studentId": "%s",
                                  "circleId": "%s",
                                  "mosqueId": "%s",
                                  "amount": 150.00,
                                  "status": "PENDING",
                                  "method": "CASH",
                                  "cycle": "MONTHLY",
                                  "dueDate": "2026-08-01"
                                }
                                """.formatted(studentBId, circleBId, mosqueAId)))
                .andExpect(status().isForbidden());
    }

    private void registerRole(String email, String role) throws Exception {
        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "fullName": "Pay Test User",
                                  "email": "%s",
                                  "password": "%s",
                                  "role": "%s"
                                }
                                """.formatted(email, PASSWORD, role)))
                .andExpect(status().isCreated());
    }

    private String login(String email) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "email": "%s",
                                  "password": "%s"
                                }
                                """.formatted(email, PASSWORD)))
                .andExpect(status().isOk())
                .andReturn();
        return com.jayway.jsonpath.JsonPath.read(result.getResponse().getContentAsString(), "$.data.accessToken");
    }

    private String onboardMosque(String token, String name) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/mosques/onboard")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "name": "%s",
                                  "city": "Riyadh",
                                  "addressState": "Riyadh Province"
                                }
                                """.formatted(name)))
                .andExpect(status().isCreated())
                .andReturn();
        return com.jayway.jsonpath.JsonPath.read(result.getResponse().getContentAsString(), "$.data.mosque.id");
    }

    private String seatStudent(String adminToken, String userId, String mosqueId) throws Exception {
        return MembershipFixtures.seatStudent(
                mockMvc, userRepository, studentRepository, adminToken, userId, mosqueId, PASSWORD);
    }

    private String seatTeacher(String adminToken, String userId, String mosqueId) throws Exception {
        return MembershipFixtures.seatTeacher(
                mockMvc, userRepository, teacherRepository, adminToken, userId, mosqueId, PASSWORD);
    }

    private String createCircle(String adminToken, String mosqueId, String teacherId, String name) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/circles")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "mosqueId": "%s",
                                  "teacherId": "%s",
                                  "name": "%s",
                                  "level": "BEGINNER",
                                  "type": "IN_PERSON",
                                  "capacity": 20,
                                  "startTime": "16:00",
                                  "endTime": "18:00"
                                }
                                """.formatted(mosqueId, teacherId, name)))
                .andExpect(status().isCreated())
                .andReturn();
        return com.jayway.jsonpath.JsonPath.read(result.getResponse().getContentAsString(), "$.data.id");
    }
}
