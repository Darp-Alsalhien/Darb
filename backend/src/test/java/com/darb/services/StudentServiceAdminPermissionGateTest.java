package com.darb.services;

import com.darb.dtos.student.StudentUpdateRequest;
import com.darb.entities.Mosque;
import com.darb.entities.Student;
import com.darb.entities.User;
import com.darb.entities.enums.AdminPermission;
import com.darb.exceptions.ForbiddenException;
import com.darb.repositories.MosqueMemberJoinRequestRepository;
import com.darb.repositories.MosqueRepository;
import com.darb.repositories.StudentRepository;
import com.darb.repositories.UserRepository;
import com.darb.security.MosqueAccessService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.beans.factory.ObjectProvider;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * Limited MA (e.g. MANAGE_TEACHERS only) cannot mutate students; gate is wired on update.
 */
@ExtendWith(MockitoExtension.class)
class StudentServiceAdminPermissionGateTest {

    @Mock
    private StudentRepository studentRepository;
    @Mock
    private UserRepository userRepository;
    @Mock
    private MosqueRepository mosqueRepository;
    @Mock
    private MosqueMemberJoinRequestRepository joinRequestRepository;
    @Mock
    private MosqueAccessService mosqueAccessService;
    @Mock
    private UserService userService;
    @Mock
    private ObjectProvider<MosqueMemberJoinRequestService> joinRequestService;

    private StudentService service;

    private final UUID callerId = UUID.randomUUID();
    private final UUID studentId = UUID.randomUUID();
    private final UUID mosqueId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        service = new StudentService(
                studentRepository,
                userRepository,
                mosqueRepository,
                joinRequestRepository,
                mosqueAccessService,
                userService,
                joinRequestService);
    }

    @Test
    void update_requiresManageStudents_andPropagatesForbiddenWhenOutOfScope() {
        Mosque mosque = Mosque.builder().id(mosqueId).build();
        User studentUser = User.builder().id(UUID.randomUUID()).fullName("S").build();
        Student student = Student.builder().id(studentId).user(studentUser).mosque(mosque).build();
        when(studentRepository.findById(studentId)).thenReturn(Optional.of(student));
        doNothing().when(mosqueAccessService).assertCanAccessStudent(callerId, student);
        doThrow(new ForbiddenException("Access denied to this mosque"))
                .when(mosqueAccessService)
                .requireMosqueAdminPermission(callerId, mosqueId, AdminPermission.MANAGE_STUDENTS);

        StudentUpdateRequest request = new StudentUpdateRequest();
        request.setMedicalNotes("n/a");

        assertThatThrownBy(() -> service.update(callerId, studentId, request))
                .isInstanceOf(ForbiddenException.class);

        verify(mosqueAccessService).requireMosqueAdminPermission(
                eq(callerId), eq(mosqueId), eq(AdminPermission.MANAGE_STUDENTS));
    }
}
