package com.darb.controllers.v1;

import com.darb.repositories.UserRepository;
import com.darb.support.PostgresIntegrationTestBase;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class IdorObjectAuthzIntegrationTest extends PostgresIntegrationTestBase {

    private static final String PASSWORD = "P@ssw0rd1!";

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserRepository userRepository;

    @Test
    void mosqueAdmin_cannotCreateEnrollmentForOtherMosque() throws Exception {
        Fixture fx = seedTwoMosques("enroll");

        mockMvc.perform(post("/api/v1/enrollments")
                        .header("Authorization", "Bearer " + fx.tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "studentId": "%s",
                                  "circleId": "%s",
                                  "status": "ACTIVE"
                                }
                                """.formatted(fx.studentBId, fx.circleBId)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void mosqueAdmin_cannotCreateAttendanceForOtherMosque() throws Exception {
        Fixture fx = seedTwoMosques("attend");
        String enrollmentBId = createEnrollment(fx.tokenB, fx.studentBId, fx.circleBId);

        mockMvc.perform(post("/api/v1/attendance")
                        .header("Authorization", "Bearer " + fx.tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "enrollmentId": "%s",
                                  "circleId": "%s",
                                  "sessionDate": "2026-07-25",
                                  "status": "PRESENT",
                                  "scheduledStart": "16:00"
                                }
                                """.formatted(enrollmentBId, fx.circleBId)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void student_cannotUseRemovedOnboardEndpoint() throws Exception {
        Fixture fx = seedTwoMosques("onboard-gone");
        String studentEmail = "student-idor-onboard@test.darb";
        registerUser(studentEmail, "Student User", "student");
        String studentToken = login(studentEmail);

        mockMvc.perform(post("/api/v1/students/onboard")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "mosqueId": "%s"
                                }
                                """.formatted(fx.mosqueBId)))
                .andExpect(status().isMethodNotAllowed());
    }

    @Test
    void mosqueAdmin_cannotCreateParentStudentLinkForOtherMosque() throws Exception {
        Fixture fx = seedTwoMosques("parent-link");
        String parentEmail = "parent-idor@link.darb";
        registerUser(parentEmail, "Parent User", "parent");
        String parentUserId = userRepository.findByEmail(parentEmail).orElseThrow().getId().toString();

        mockMvc.perform(post("/api/v1/parent-students")
                        .header("Authorization", "Bearer " + fx.tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "parentUserId": "%s",
                                  "studentId": "%s",
                                  "relationship": "parent"
                                }
                                """.formatted(parentUserId, fx.studentBId)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void mosqueAdmin_cannotListGoalsOrAchievementsForOtherMosqueStudent() throws Exception {
        Fixture fx = seedTwoMosques("goals-ach");
        createGoal(fx.tokenB, fx.studentBId, fx.circleBId);
        createAchievement(fx.tokenB, fx.studentBId, fx.mosqueBId);

        mockMvc.perform(get("/api/v1/goals/student/" + fx.studentBId)
                        .header("Authorization", "Bearer " + fx.tokenA))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.success").value(false));

        mockMvc.perform(get("/api/v1/achievements/student/" + fx.studentBId)
                        .header("Authorization", "Bearer " + fx.tokenA))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void user_cannotMarkAnotherUsersNotificationAsRead() throws Exception {
        Fixture fx = seedTwoMosques("notif-read");
        String recipientEmail = "recipient-notif@test.darb";
        registerUser(recipientEmail, "Recipient User", "student");
        String recipientUserId = userRepository.findByEmail(recipientEmail).orElseThrow().getId().toString();
        createStudent(fx.tokenA, recipientUserId, fx.mosqueAId);

        String outsiderEmail = "outsider-notif@test.darb";
        registerUser(outsiderEmail, "Outsider User", "student");
        String outsiderToken = login(outsiderEmail);

        MvcResult createResult = mockMvc.perform(post("/api/v1/notifications")
                        .header("Authorization", "Bearer " + fx.tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "mosqueId": "%s",
                                  "recipientUserId": "%s",
                                  "senderUserId": "00000000-0000-0000-0000-000000000000",
                                  "title": "Reminder",
                                  "body": "Please attend",
                                  "channel": "IN_APP",
                                  "status": "PENDING"
                                }
                                """.formatted(fx.mosqueAId, recipientUserId)))
                .andExpect(status().isCreated())
                .andReturn();

        String notificationId = com.jayway.jsonpath.JsonPath.read(
                createResult.getResponse().getContentAsString(),
                "$.data.id");

        mockMvc.perform(put("/api/v1/notifications/" + notificationId + "/read")
                        .header("Authorization", "Bearer " + outsiderToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void user_cannotMarkAnotherUsersMessageAsRead() throws Exception {
        Fixture fx = seedTwoMosques("msg-read");

        String senderEmail = "sender-idor@test.darb";
        String receiverEmail = "receiver-idor@test.darb";
        registerUser(senderEmail, "Sender User", "student");
        registerUser(receiverEmail, "Receiver User", "student");
        String senderUserId = userRepository.findByEmail(senderEmail).orElseThrow().getId().toString();
        String receiverUserId = userRepository.findByEmail(receiverEmail).orElseThrow().getId().toString();
        createStudent(fx.tokenA, senderUserId, fx.mosqueAId);
        createStudent(fx.tokenA, receiverUserId, fx.mosqueAId);

        String senderToken = login(senderEmail);
        MvcResult sendResult = mockMvc.perform(post("/api/v1/messages")
                        .header("Authorization", "Bearer " + senderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "senderId": "00000000-0000-0000-0000-000000000000",
                                  "receiverId": "%s",
                                  "circleId": "%s",
                                  "content": "Private note"
                                }
                                """.formatted(receiverUserId, fx.circleAId)))
                .andExpect(status().isCreated())
                .andReturn();

        String messageId = com.jayway.jsonpath.JsonPath.read(
                sendResult.getResponse().getContentAsString(),
                "$.data.id");

        mockMvc.perform(put("/api/v1/messages/" + messageId + "/read")
                        .header("Authorization", "Bearer " + senderToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void circleCreate_withForeignTeacher_isRejected() throws Exception {
        Fixture fx = seedTwoMosques("circle-teacher");

        mockMvc.perform(post("/api/v1/circles")
                        .header("Authorization", "Bearer " + fx.tokenA)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "mosqueId": "%s",
                                  "teacherId": "%s",
                                  "name": "Cross Tenant Circle",
                                  "level": "BEGINNER",
                                  "type": "IN_PERSON",
                                  "capacity": 20,
                                  "startTime": "16:00",
                                  "endTime": "18:00"
                                }
                                """.formatted(fx.mosqueAId, fx.teacherBId)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));
    }

    private Fixture seedTwoMosques(String suffix) throws Exception {
        String adminAEmail = "admin-a-" + suffix + "@test.darb";
        String adminBEmail = "admin-b-" + suffix + "@test.darb";
        registerUser(adminAEmail, "Mosque Admin A", "mosque_admin");
        registerUser(adminBEmail, "Mosque Admin B", "mosque_admin");
        String tokenA = login(adminAEmail);
        String tokenB = login(adminBEmail);
        String mosqueAId = onboardMosque(tokenA, "Mosque A " + suffix);
        String mosqueBId = onboardMosque(tokenB, "Mosque B " + suffix);

        String teacherAEmail = "teacher-a-" + suffix + "@test.darb";
        String teacherBEmail = "teacher-b-" + suffix + "@test.darb";
        registerUser(teacherAEmail, "Teacher A", "teacher");
        registerUser(teacherBEmail, "Teacher B", "teacher");
        String teacherAUserId = userRepository.findByEmail(teacherAEmail).orElseThrow().getId().toString();
        String teacherBUserId = userRepository.findByEmail(teacherBEmail).orElseThrow().getId().toString();
        String teacherAId = createTeacher(tokenA, teacherAUserId, mosqueAId);
        String teacherBId = createTeacher(tokenB, teacherBUserId, mosqueBId);

        String studentAEmail = "student-a-" + suffix + "@test.darb";
        String studentBEmail = "student-b-" + suffix + "@test.darb";
        registerUser(studentAEmail, "Student User", "student");
        registerUser(studentBEmail, "Student User", "student");
        String studentAUserId = userRepository.findByEmail(studentAEmail).orElseThrow().getId().toString();
        String studentBUserId = userRepository.findByEmail(studentBEmail).orElseThrow().getId().toString();
        String studentAId = createStudent(tokenA, studentAUserId, mosqueAId);
        String studentBId = createStudent(tokenB, studentBUserId, mosqueBId);

        String circleAId = createCircle(tokenA, mosqueAId, teacherAId, "Circle A " + suffix);
        String circleBId = createCircle(tokenB, mosqueBId, teacherBId, "Circle B " + suffix);

        return new Fixture(tokenA, tokenB, mosqueAId, mosqueBId, teacherAId, teacherBId,
                studentAId, studentBId, circleAId, circleBId);
    }

    private void registerUser(String email, String fullName, String role) throws Exception {
        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "fullName": "%s",
                                  "email": "%s",
                                  "password": "%s",
                                  "role": "%s"
                                }
                                """.formatted(fullName, email, PASSWORD, role)))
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

        return com.jayway.jsonpath.JsonPath.read(
                result.getResponse().getContentAsString(),
                "$.data.accessToken");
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

        return com.jayway.jsonpath.JsonPath.read(
                result.getResponse().getContentAsString(),
                "$.data.mosque.id");
    }

    private String createStudent(String adminToken, String userId, String mosqueId) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "userId": "%s",
                                  "mosqueId": "%s"
                                }
                                """.formatted(userId, mosqueId)))
                .andExpect(status().isCreated())
                .andReturn();

        return com.jayway.jsonpath.JsonPath.read(
                result.getResponse().getContentAsString(),
                "$.data.id");
    }

    private String createTeacher(String adminToken, String userId, String mosqueId) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "userId": "%s",
                                  "mosqueId": "%s"
                                }
                                """.formatted(userId, mosqueId)))
                .andExpect(status().isCreated())
                .andReturn();

        return com.jayway.jsonpath.JsonPath.read(
                result.getResponse().getContentAsString(),
                "$.data.id");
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

        return com.jayway.jsonpath.JsonPath.read(
                result.getResponse().getContentAsString(),
                "$.data.id");
    }

    private String createEnrollment(String adminToken, String studentId, String circleId) throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "studentId": "%s",
                                  "circleId": "%s",
                                  "status": "ACTIVE"
                                }
                                """.formatted(studentId, circleId)))
                .andExpect(status().isCreated())
                .andReturn();

        return com.jayway.jsonpath.JsonPath.read(
                result.getResponse().getContentAsString(),
                "$.data.id");
    }

    private void createGoal(String adminToken, String studentId, String circleId) throws Exception {
        mockMvc.perform(post("/api/v1/goals")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "studentId": "%s",
                                  "circleId": "%s",
                                  "title": "Memorize Surah Al-Mulk",
                                  "status": "IN_PROGRESS"
                                }
                                """.formatted(studentId, circleId)))
                .andExpect(status().isCreated());
    }

    private void createAchievement(String adminToken, String studentId, String mosqueId) throws Exception {
        mockMvc.perform(post("/api/v1/achievements")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "studentId": "%s",
                                  "mosqueId": "%s",
                                  "type": "MEMORIZATION",
                                  "title": "Completed Juz Amma"
                                }
                                """.formatted(studentId, mosqueId)))
                .andExpect(status().isCreated());
    }

    private record Fixture(
            String tokenA,
            String tokenB,
            String mosqueAId,
            String mosqueBId,
            String teacherAId,
            String teacherBId,
            String studentAId,
            String studentBId,
            String circleAId,
            String circleBId
    ) {
    }
}
