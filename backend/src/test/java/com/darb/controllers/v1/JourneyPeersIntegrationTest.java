package com.darb.controllers.v1;

import com.darb.repositories.ParentStudentRepository;
import com.darb.repositories.StudentRepository;
import com.darb.repositories.TeacherRepository;
import com.darb.repositories.UserRepository;
import com.darb.support.MembershipFixtures;
import com.darb.support.PostgresIntegrationTestBase;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class JourneyPeersIntegrationTest extends PostgresIntegrationTestBase {

    private static final String PASSWORD = "P@ssw0rd1!";
    private static final String PEERS_URL = "/api/v1/memorization/journey-peers";
    private static final List<String> FORBIDDEN_JSON_FRAGMENTS =
            List.of("grade", "notes", "stamp", "tajweed", "hifz", "assessor", "progressPercent");

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private StudentRepository studentRepository;

    @Autowired
    private TeacherRepository teacherRepository;

    @Autowired
    private ParentStudentRepository parentStudentRepository;

    @Test
    void journeyPeers_listsWholeMosque_withSelfFlag_circles_andNoLeakAcrossMosques() throws Exception {
        Fixture fx = seedFixture();

        MvcResult result = mockMvc.perform(get(PEERS_URL)
                        .header("Authorization", "Bearer " + fx.studentAToken())
                        .param("viewerStudentId", fx.studentAId()))
                .andExpect(status().isOk())
                .andReturn();

        String body = result.getResponse().getContentAsString();
        List<Map<String, Object>> markers = JsonPath.read(body, "$.data.markers");
        assertThat(markers).extracting(m -> m.get("studentId"))
                .containsExactlyInAnyOrder(fx.studentAId(), fx.studentBId(), fx.studentDId())
                .doesNotContain(fx.otherMosqueStudentId());

        Map<String, Object> self = markerOf(markers, fx.studentAId());
        assertThat(self.get("isSelf")).isEqualTo(true);
        assertThat(self).containsOnlyKeys("studentId", "displayName", "landmarkKey", "isSelf", "circles");
        assertThat(self.get("landmarkKey")).isEqualTo("1");
        assertThat(circleIds(self)).containsExactly(fx.circle1Id());

        assertThat(markerOf(markers, fx.studentBId()).get("isSelf")).isEqualTo(false);
        assertThat(markers.stream().filter(m -> Boolean.TRUE.equals(m.get("isSelf")))).hasSize(1);
        assertThat(circleIds(markerOf(markers, fx.studentBId())))
                .containsExactlyInAnyOrder(fx.circle1Id(), fx.circle2Id());

        Map<String, Object> noCircle = markerOf(markers, fx.studentDId());
        assertThat(noCircle.get("landmarkKey")).isEqualTo("0");
        assertThat((List<?>) noCircle.get("circles")).isEmpty();

        assertNoForbiddenFragments(body);
    }

    @Test
    void journeyPeers_positionIsUnionOfAttemptsAcrossCircles() throws Exception {
        Fixture fx = seedFixture();

        MvcResult result = mockMvc.perform(get(PEERS_URL)
                        .header("Authorization", "Bearer " + fx.studentAToken())
                        .param("viewerStudentId", fx.studentAId()))
                .andExpect(status().isOk())
                .andReturn();

        List<Map<String, Object>> markers = JsonPath.read(result.getResponse().getContentAsString(), "$.data.markers");
        // B: page 1 (both halves) in circle 1, page 2 (both halves) in circle 2, page 3 half A only.
        assertThat(markerOf(markers, fx.studentBId()).get("landmarkKey")).isEqualTo("2");
    }

    @Test
    void journeyPeers_parentOfViewerStudent_canListWholeMosque() throws Exception {
        Fixture fx = seedFixture();

        mockMvc.perform(get(PEERS_URL)
                        .header("Authorization", "Bearer " + fx.parentToken())
                        .param("viewerStudentId", fx.studentAId()))
                .andExpect(status().isOk());
    }

    @Test
    void journeyPeers_viewerFromAnotherMosque_isForbidden() throws Exception {
        Fixture fx = seedFixture();

        mockMvc.perform(get(PEERS_URL)
                        .header("Authorization", "Bearer " + fx.studentAToken())
                        .param("viewerStudentId", fx.otherMosqueStudentId()))
                .andExpect(status().isForbidden());
    }

    @Test
    void journeyProfile_sameMosque_returnsProgress_achievements_andRecent() throws Exception {
        Fixture fx = seedFixture();

        MvcResult result = mockMvc.perform(get(profileUrl(fx.studentBId()))
                        .header("Authorization", "Bearer " + fx.studentAToken())
                        .param("viewerStudentId", fx.studentAId()))
                .andExpect(status().isOk())
                .andReturn();

        String body = result.getResponse().getContentAsString();
        Map<String, Object> data = JsonPath.read(body, "$.data");
        assertThat(data).containsOnlyKeys("studentId", "displayName", "circles", "furthestPage", "pagesComplete",
                "halvesAssessed", "lastSessionDate", "achievements", "recent");
        assertThat(data.get("studentId")).isEqualTo(fx.studentBId());
        assertThat(data.get("furthestPage")).isEqualTo(2);
        assertThat(data.get("pagesComplete")).isEqualTo(2);
        assertThat(data.get("halvesAssessed")).isEqualTo(5);
        assertThat(data.get("lastSessionDate")).isEqualTo("2026-08-27");

        List<Map<String, Object>> achievements = JsonPath.read(body, "$.data.achievements");
        assertThat(achievements).hasSize(1);
        assertThat(achievements.getFirst()).containsOnlyKeys("id", "type", "title", "description", "awardedDate");
        assertThat(achievements.getFirst().get("title")).isEqualTo("Completed Juz Amma");

        List<Map<String, Object>> recent = JsonPath.read(body, "$.data.recent");
        assertThat(recent).hasSize(5);
        assertThat(recent.getFirst()).containsOnlyKeys("sessionDate", "page", "half");
        assertThat(recent.getFirst().get("sessionDate")).isEqualTo("2026-08-27");
        assertThat(recent.getFirst().get("page")).isEqualTo(3);
        assertThat(recent.getFirst().get("half")).isEqualTo("A");

        assertThat(circleIds(Map.of("circles", JsonPath.read(body, "$.data.circles"))))
                .containsExactlyInAnyOrder(fx.circle1Id(), fx.circle2Id());
        assertNoForbiddenFragments(body);
    }

    @Test
    void journeyProfile_studentWithoutAttempts_hasNullLastSessionDate() throws Exception {
        Fixture fx = seedFixture();

        MvcResult result = mockMvc.perform(get(profileUrl(fx.studentDId()))
                        .header("Authorization", "Bearer " + fx.studentAToken())
                        .param("viewerStudentId", fx.studentAId()))
                .andExpect(status().isOk())
                .andReturn();

        Map<String, Object> data = JsonPath.read(result.getResponse().getContentAsString(), "$.data");
        assertThat(data).containsKey("lastSessionDate");
        assertThat(data.get("lastSessionDate")).isNull();
        assertThat(data.get("furthestPage")).isEqualTo(0);
        assertThat((List<?>) data.get("recent")).isEmpty();
    }

    @Test
    void journeyProfile_studentOfAnotherMosque_isNotFound() throws Exception {
        Fixture fx = seedFixture();

        mockMvc.perform(get(profileUrl(fx.otherMosqueStudentId()))
                        .header("Authorization", "Bearer " + fx.studentAToken())
                        .param("viewerStudentId", fx.studentAId()))
                .andExpect(status().isNotFound());
    }

    @Test
    void journeyProfile_parentViaViewerStudentId_isAllowed() throws Exception {
        Fixture fx = seedFixture();

        mockMvc.perform(get(profileUrl(fx.studentBId()))
                        .header("Authorization", "Bearer " + fx.parentToken())
                        .param("viewerStudentId", fx.studentAId()))
                .andExpect(status().isOk());
    }

    @Test
    void journeyProfile_callerWithoutAccessToViewer_isForbidden() throws Exception {
        Fixture fx = seedFixture();

        mockMvc.perform(get(profileUrl(fx.studentBId()))
                        .header("Authorization", "Bearer " + fx.studentAToken())
                        .param("viewerStudentId", fx.studentBId()))
                .andExpect(status().isForbidden());
    }

    private static String profileUrl(String studentId) {
        return "/api/v1/memorization/students/" + studentId + "/journey-profile";
    }

    private static Map<String, Object> markerOf(List<Map<String, Object>> markers, String studentId) {
        return markers.stream()
                .filter(m -> studentId.equals(String.valueOf(m.get("studentId"))))
                .findFirst()
                .orElseThrow();
    }

    @SuppressWarnings("unchecked")
    private static List<String> circleIds(Map<String, Object> holder) {
        return ((List<Map<String, Object>>) holder.get("circles")).stream()
                .map(c -> String.valueOf(c.get("id")))
                .toList();
    }

    private static void assertNoForbiddenFragments(String body) {
        String lowerBody = body.toLowerCase();
        for (String fragment : FORBIDDEN_JSON_FRAGMENTS) {
            assertThat(lowerBody).doesNotContain(fragment.toLowerCase());
        }
    }

    /**
     * Mosque 1: studentA (circle 1), studentB (circles 1 and 2), studentD (no circle).
     * Mosque 2: one student who must never be visible from mosque 1.
     */
    private Fixture seedFixture() throws Exception {
        String token = UUID.randomUUID().toString();
        MosqueSeed mosque = seedMosque("jp1-" + token);
        MosqueSeed otherMosque = seedMosque("jp2-" + token);

        String circle1Id = createCircle(mosque.adminToken(), mosque.mosqueId(), mosque.teacherId(), "JP Circle 1");
        String circle2Id = createCircle(mosque.adminToken(), mosque.mosqueId(), mosque.teacherId(), "JP Circle 2");

        StudentSeed studentA = seedStudent("jp-a-" + token, mosque);
        StudentSeed studentB = seedStudent("jp-b-" + token, mosque);
        StudentSeed studentD = seedStudent("jp-d-" + token, mosque);
        StudentSeed otherStudent = seedStudent("jp-x-" + token, otherMosque);

        createEnrollment(mosque.adminToken(), studentA.studentId(), circle1Id, mosque.adminUserId());
        createEnrollment(mosque.adminToken(), studentB.studentId(), circle1Id, mosque.adminUserId());
        createEnrollment(mosque.adminToken(), studentB.studentId(), circle2Id, mosque.adminUserId());

        String teacherToken = mosque.teacherToken();
        postAttempt(teacherToken, studentA.studentId(), circle1Id, 1, "A", "2026-08-25");
        postAttempt(teacherToken, studentA.studentId(), circle1Id, 1, "B", "2026-08-25");
        postAttempt(teacherToken, studentB.studentId(), circle1Id, 1, "A", "2026-08-25");
        postAttempt(teacherToken, studentB.studentId(), circle1Id, 1, "B", "2026-08-25");
        postAttempt(teacherToken, studentB.studentId(), circle2Id, 2, "A", "2026-08-26");
        postAttempt(teacherToken, studentB.studentId(), circle2Id, 2, "B", "2026-08-26");
        postAttempt(teacherToken, studentB.studentId(), circle2Id, 3, "A", "2026-08-27");

        createAchievement(mosque.adminToken(), studentB.studentId(), mosque.mosqueId());

        String parentEmail = "parent-jp-" + token + "@test.darb";
        registerRole(parentEmail, "parent");
        linkParent(mosque.adminToken(), parentEmail, studentA.studentId());

        return new Fixture(
                studentA.token(), login(parentEmail),
                studentA.studentId(), studentB.studentId(), studentD.studentId(), otherStudent.studentId(),
                circle1Id, circle2Id);
    }

    private MosqueSeed seedMosque(String label) throws Exception {
        String adminEmail = "admin-" + label + "@test.darb";
        String teacherEmail = "teacher-" + label + "@test.darb";
        registerRole(adminEmail, "mosque_admin");
        registerRole(teacherEmail, "teacher");
        String adminToken = login(adminEmail);
        String teacherToken = login(teacherEmail);
        String adminUserId = userRepository.findByEmail(adminEmail).orElseThrow().getId().toString();
        String mosqueId = onboardMosque(adminToken, "JP Mosque " + label);
        String teacherUserId = userRepository.findByEmail(teacherEmail).orElseThrow().getId().toString();
        String teacherId = MembershipFixtures.seatTeacher(
                mockMvc, userRepository, teacherRepository, adminToken, teacherUserId, mosqueId, PASSWORD);
        return new MosqueSeed(adminToken, adminUserId, mosqueId, teacherToken, teacherId);
    }

    private StudentSeed seedStudent(String label, MosqueSeed mosque) throws Exception {
        String email = "student-" + label + "@test.darb";
        registerRole(email, "student");
        String studentUserId = userRepository.findByEmail(email).orElseThrow().getId().toString();
        String studentId = MembershipFixtures.seatStudent(
                mockMvc, userRepository, studentRepository, mosque.adminToken(), studentUserId,
                mosque.mosqueId(), PASSWORD);
        return new StudentSeed(login(email), studentId);
    }

    private record Fixture(
            String studentAToken,
            String parentToken,
            String studentAId,
            String studentBId,
            String studentDId,
            String otherMosqueStudentId,
            String circle1Id,
            String circle2Id) {
    }

    private record MosqueSeed(
            String adminToken, String adminUserId, String mosqueId, String teacherToken, String teacherId) {
    }

    private record StudentSeed(String token, String studentId) {
    }

    private void postAttempt(String teacherToken, String studentId, String circleId, int page, String half,
            String sessionDate) throws Exception {
        mockMvc.perform(post("/api/v1/memorization/students/" + studentId + "/attempts")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "circleId": "%s",
                                  "page": %d,
                                  "half": "%s",
                                  "sessionDate": "%s",
                                  "grade": "GOOD",
                                  "stamps": []
                                }
                                """.formatted(circleId, page, half, sessionDate)))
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

    private void linkParent(String adminToken, String parentEmail, String studentId) throws Exception {
        String parentUserId = userRepository.findByEmail(parentEmail).orElseThrow().getId().toString();
        MvcResult result = mockMvc.perform(post("/api/v1/parent-students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "parentUserId": "%s",
                                  "studentId": "%s",
                                  "relationship": "parent"
                                }
                                """.formatted(parentUserId, studentId)))
                .andExpect(status().isCreated())
                .andReturn();
        String requestId = JsonPath.read(result.getResponse().getContentAsString(), "$.data.id");
        MembershipFixtures.acceptParentInvite(mockMvc, parentEmail, PASSWORD, requestId);
        assertThat(parentStudentRepository.findByParentId(UUID.fromString(parentUserId))).isNotEmpty();
    }

    private void registerRole(String email, String role) throws Exception {
        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "fullName": "JP Test User",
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
        return JsonPath.read(result.getResponse().getContentAsString(), "$.data.accessToken");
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
        return JsonPath.read(result.getResponse().getContentAsString(), "$.data.mosque.id");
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
        return JsonPath.read(result.getResponse().getContentAsString(), "$.data.id");
    }

    private void createEnrollment(String adminToken, String studentId, String circleId, String approvedByUserId)
            throws Exception {
        mockMvc.perform(post("/api/v1/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "studentId": "%s",
                                  "circleId": "%s",
                                  "status": "ACTIVE",
                                  "approvedBy": "%s"
                                }
                                """.formatted(studentId, circleId, approvedByUserId)))
                .andExpect(status().isCreated());
    }
}
