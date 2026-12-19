enum JoinRole {
  student,
  teacher,
  parent;

  /// Maps an auth session role string to the invite-join role, if any.
  static JoinRole? tryFromAuthRole(String role) {
    switch (role.toUpperCase().replaceAll('-', '_')) {
      case 'STUDENT':
        return JoinRole.student;
      case 'TEACHER':
        return JoinRole.teacher;
      case 'PARENT':
        return JoinRole.parent;
      default:
        return null;
    }
  }
}
