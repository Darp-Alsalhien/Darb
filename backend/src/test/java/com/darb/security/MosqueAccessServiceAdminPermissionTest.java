package com.darb.security;

import com.darb.entities.MosqueAdmin;
import com.darb.entities.User;
import com.darb.entities.enums.AdminPermission;
import com.darb.entities.enums.UserRole;
import com.darb.exceptions.ForbiddenException;
import com.darb.repositories.MosqueAdminRepository;
import com.darb.repositories.ParentStudentRepository;
import com.darb.repositories.StudentRepository;
import com.darb.repositories.TeacherRepository;
import com.darb.repositories.UserRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.when;

/**
 * AdminPermission gate: limited MA cannot mutate out-of-scope; FULL_ACCESS / SUPER_ADMIN can.
 */
@ExtendWith(MockitoExtension.class)
class MosqueAccessServiceAdminPermissionTest {

    @Mock
    private UserRepository userRepository;
    @Mock
    private MosqueAdminRepository mosqueAdminRepository;
    @Mock
    private TeacherRepository teacherRepository;
    @Mock
    private StudentRepository studentRepository;
    @Mock
    private ParentStudentRepository parentStudentRepository;

    private MosqueAccessService service;

    private final UUID callerId = UUID.randomUUID();
    private final UUID mosqueId = UUID.randomUUID();

    @BeforeEach
    void setUp() {
        service = new MosqueAccessService(
                userRepository,
                mosqueAdminRepository,
                teacherRepository,
                studentRepository,
                parentStudentRepository);
    }

    @Test
    void superAdmin_bypassesAnyRequiredPermission() {
        stubUser(UserRole.SUPER_ADMIN);

        assertThatCode(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_STUDENTS))
                .doesNotThrowAnyException();
    }

    @Test
    void fullAccess_satisfiesAnyRequiredPermission() {
        stubUser(UserRole.MOSQUE_ADMIN);
        stubActiveAdmin(AdminPermission.FULL_ACCESS);

        assertThatCode(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_PAYMENTS))
                .doesNotThrowAnyException();
    }

    @Test
    void manageTeachers_allowsTeacherMutations() {
        stubUser(UserRole.MOSQUE_ADMIN);
        stubActiveAdmin(AdminPermission.MANAGE_TEACHERS);

        assertThatCode(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_TEACHERS))
                .doesNotThrowAnyException();
    }

    @Test
    void manageTeachers_cannotMutateStudents() {
        stubUser(UserRole.MOSQUE_ADMIN);
        stubActiveAdmin(AdminPermission.MANAGE_TEACHERS);

        assertThatThrownBy(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_STUDENTS))
                .isInstanceOf(ForbiddenException.class)
                .hasMessageContaining("Access denied");
    }

    @Test
    void manageTeachers_cannotMutateCirclesOrPayments() {
        stubUser(UserRole.MOSQUE_ADMIN);
        stubActiveAdmin(AdminPermission.MANAGE_TEACHERS);

        assertThatThrownBy(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_CIRCLES))
                .isInstanceOf(ForbiddenException.class);
        assertThatThrownBy(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_PAYMENTS))
                .isInstanceOf(ForbiddenException.class);
    }

    @Test
    void inactiveAdmin_isDeniedEvenWithMatchingPermission() {
        stubUser(UserRole.MOSQUE_ADMIN);
        MosqueAdmin admin = MosqueAdmin.builder()
                .permission(AdminPermission.MANAGE_STUDENTS)
                .isActive(false)
                .build();
        when(mosqueAdminRepository.findByUserIdAndMosqueId(callerId, mosqueId))
                .thenReturn(Optional.of(admin));

        assertThatThrownBy(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_STUDENTS))
                .isInstanceOf(ForbiddenException.class);
    }

    @Test
    void nullPermission_failsClosed() {
        stubUser(UserRole.MOSQUE_ADMIN);
        MosqueAdmin admin = MosqueAdmin.builder()
                .permission(null)
                .isActive(true)
                .build();
        when(mosqueAdminRepository.findByUserIdAndMosqueId(callerId, mosqueId))
                .thenReturn(Optional.of(admin));

        assertThatThrownBy(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_TEACHERS))
                .isInstanceOf(ForbiddenException.class);
    }

    @Test
    void nonMosqueAdmin_isDenied() {
        stubUser(UserRole.TEACHER);

        assertThatThrownBy(() -> service.requireMosqueAdminPermission(
                callerId, mosqueId, AdminPermission.MANAGE_TEACHERS))
                .isInstanceOf(ForbiddenException.class);
    }

    private void stubUser(UserRole role) {
        User user = User.builder().id(callerId).role(role).build();
        when(userRepository.findById(callerId)).thenReturn(Optional.of(user));
    }

    private void stubActiveAdmin(AdminPermission permission) {
        MosqueAdmin admin = MosqueAdmin.builder()
                .permission(permission)
                .isActive(true)
                .build();
        when(mosqueAdminRepository.findByUserIdAndMosqueId(callerId, mosqueId))
                .thenReturn(Optional.of(admin));
    }
}
