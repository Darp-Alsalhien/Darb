package com.darb.controllers.v1;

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

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** SEC-03: TEACHER/STUDENT denied on findAll; create PreAuthorize unchanged. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ParentStudentAuthzIntegrationTest extends PostgresIntegrationTestBase {

    private static final String PASSWORD = "P@ssw0rd1!";

    @Autowired
    private MockMvc mockMvc;

    @Test
    void teacher_getParentStudents_returns403() throws Exception {
        String token = registerAndLogin("teacher");

        mockMvc.perform(get("/api/v1/parent-students")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isForbidden());
    }

    @Test
    void student_getParentStudents_returns403() throws Exception {
        String token = registerAndLogin("student");

        mockMvc.perform(get("/api/v1/parent-students")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isForbidden());
    }

    @Test
    void teacher_postParentStudentInvite_notForbiddenByRole() throws Exception {
        String token = registerAndLogin("teacher");
        UUID parentUserId = UUID.randomUUID();
        UUID studentId = UUID.randomUUID();

        MvcResult result = mockMvc.perform(post("/api/v1/parent-students")
                        .header("Authorization", "Bearer " + token)
                        .header("X-Audit-Reason", "teacher invite probe")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "parentUserId": "%s",
                                  "studentId": "%s",
                                  "relationship": "FATHER"
                                }
                                """.formatted(parentUserId, studentId)))
                .andReturn();

        int status = result.getResponse().getStatus();
        // create still allows TEACHER; business/validation may 4xx, but not role-strip 403
        assertThat(status).as("TEACHER create must not be role-forbidden").isNotEqualTo(403);
    }

    private String registerAndLogin(String role) throws Exception {
        String email = role + "-ps-authz-" + UUID.randomUUID() + "@test.darb";
        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "fullName": "PS Authz %s",
                                  "email": "%s",
                                  "password": "%s",
                                  "role": "%s"
                                }
                                """.formatted(role, email, PASSWORD, role)))
                .andExpect(status().isCreated());

        MvcResult login = mockMvc.perform(post("/api/v1/auth/login")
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
                login.getResponse().getContentAsString(), "$.data.accessToken");
    }
}
