// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Darb';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in to continue your path';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get loginButton => 'Sign in';

  @override
  String get logoutButton => 'Sign out';

  @override
  String homeGreeting(String name) {
    return 'Assalamu alaikum, $name';
  }

  @override
  String get homeStub => 'Your evening path starts here.';

  @override
  String get homePathHint => 'Your path starts here.';

  @override
  String get homeShortcuts => 'Your workspace';

  @override
  String get loginFailed => 'Could not sign in. Check your email and password.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get navHome => 'Home';

  @override
  String get navMore => 'More';

  @override
  String get navAdmin => 'Admin';

  @override
  String get navMosques => 'Mosques';

  @override
  String get navMosqueAdmins => 'Mosque admins';

  @override
  String get navTeachers => 'Teachers';

  @override
  String get navStudents => 'Students';

  @override
  String get navParentStudents => 'Parent links';

  @override
  String get navCircles => 'Circles';

  @override
  String get navEnrollments => 'Enrollments';

  @override
  String get navAttendance => 'Attendance';

  @override
  String get navAchievements => 'Achievements';

  @override
  String get navMessages => 'Messages';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navPayments => 'Payments';

  @override
  String get navReports => 'Reports';

  @override
  String get navProgress => 'Progress';

  @override
  String get navProfile => 'Profile';

  @override
  String get forbiddenTitle => 'Access denied';

  @override
  String get forbiddenBody => 'Your role cannot open this area.';

  @override
  String get backHome => 'Back home';

  @override
  String get refresh => 'Refresh';

  @override
  String get retry => 'Retry';

  @override
  String get loadFailed => 'Could not load';

  @override
  String get emptyList => 'Nothing here yet';

  @override
  String get emptyListHint =>
      'When data is available for your mosque, it will show up here.';

  @override
  String get detailsTitle => 'Details';

  @override
  String get fabCreateTooltip => 'Create new';

  @override
  String get createMemorizationTitle => 'New memorization session';

  @override
  String get createMemorizationSubmit => 'Save session';

  @override
  String get createMemorizationSuccess => 'Session recorded';

  @override
  String get createAttendanceTitle => 'Record attendance';

  @override
  String get createAttendanceSubmit => 'Save attendance';

  @override
  String get createAttendanceSuccess => 'Attendance recorded';

  @override
  String get submitExcuseTitle => 'Submit excuse';

  @override
  String get submitExcuseSubmit => 'Submit excuse';

  @override
  String get submitExcuseSuccess => 'Excuse submitted';

  @override
  String get submitExcuseLink => 'Submit excuse';

  @override
  String get createCircleTitle => 'New circle';

  @override
  String get createCircleSubmit => 'Create circle';

  @override
  String get createCircleSuccess => 'Circle created';

  @override
  String get joinMosqueTitle => 'Join mosque';

  @override
  String get joinMosqueSubtitle => 'Enter your invite code';

  @override
  String get joinMosqueHint =>
      'Choose your role and join with the code from your mosque.';

  @override
  String get joinMosqueInviteCode => 'Invite code';

  @override
  String get joinMosqueInviteRequired => 'Invite code is required';

  @override
  String get joinMosqueSubmit => 'Join';

  @override
  String get joinMosquePreview => 'Check invite';

  @override
  String get joinMosqueSuccess => 'Joined successfully';

  @override
  String get editMemorizationTitle => 'Edit session';

  @override
  String get editMemorizationSubmit => 'Save changes';

  @override
  String get editMemorizationSuccess => 'Session updated';

  @override
  String get editAttendanceTitle => 'Edit attendance';

  @override
  String get editAttendanceSubmit => 'Save changes';

  @override
  String get editAttendanceSuccess => 'Attendance updated';

  @override
  String get editLink => 'Edit';

  @override
  String get joinMosqueCta => 'Join a mosque';

  @override
  String get joinMosqueCtaHint =>
      'You are not assigned to a mosque yet. Enter an invite code to join.';

  @override
  String get joinRoleStudent => 'Student';

  @override
  String get joinRoleTeacher => 'Teacher';

  @override
  String get joinRoleParent => 'Parent';

  @override
  String get fieldMosqueId => 'Mosque ID';

  @override
  String get fieldTeacherId => 'Teacher';

  @override
  String get fieldTeacher => 'Teacher';

  @override
  String get fieldStudentId => 'Student ID';

  @override
  String get fieldCircleId => 'Circle ID';

  @override
  String get fieldEnrollmentId => 'Enrollment';

  @override
  String get fieldEnrollment => 'Enrollment';

  @override
  String get fieldSessionDate => 'Session date';

  @override
  String get fieldSessionDateInvalid => 'Use YYYY-MM-DD';

  @override
  String get fieldSurahNumber => 'Surah number';

  @override
  String get fieldAyahFrom => 'Ayah from';

  @override
  String get fieldAyahTo => 'Ayah to';

  @override
  String get fieldGradeOptional => 'Grade (optional)';

  @override
  String get fieldTajweedOptional => 'Tajweed score (optional)';

  @override
  String get fieldTeacherNotesOptional => 'Teacher notes (optional)';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldScheduledStartOptional => 'Scheduled start (optional)';

  @override
  String get fieldActualCheckInOptional => 'Actual check-in (optional)';

  @override
  String get fieldMinutesLateOptional => 'Minutes late (optional)';

  @override
  String get fieldAbsenceReasonOptional => 'Absence reason (optional)';

  @override
  String get createAttendanceSubtitle =>
      'Circle session status for an enrollment';

  @override
  String get fieldCircleName => 'Circle name';

  @override
  String get fieldCircleLevel => 'Level';

  @override
  String get fieldCircleType => 'Type';

  @override
  String get fieldCircleStatusOptional => 'Status (optional)';

  @override
  String get fieldCapacityOptional => 'Capacity (optional)';

  @override
  String get fieldStartTimeOptional => 'Start time (optional)';

  @override
  String get fieldEndTimeOptional => 'End time (optional)';

  @override
  String get fieldDaysOfWeekOptional => 'Days of week (optional)';

  @override
  String get fieldRoomOrLinkOptional => 'Room or link (optional)';

  @override
  String get fieldLateThresholdOptional => 'Late threshold minutes (optional)';

  @override
  String get fieldMonthlyFeeOptional => 'Monthly fee (optional)';

  @override
  String get fieldNone => 'None';

  @override
  String get pickerHint => 'Select';

  @override
  String get fieldChild => 'Child';

  @override
  String get fieldMosque => 'Mosque';

  @override
  String get fieldStudent => 'Student';

  @override
  String get fieldCircle => 'Circle';

  @override
  String get fieldReceiver => 'Receiver';

  @override
  String get fieldMessage => 'Message';

  @override
  String get fieldFullName => 'Full name';

  @override
  String get fieldPhoneOptional => 'Phone (optional)';

  @override
  String get fieldRole => 'Role';

  @override
  String get fieldSearch => 'Search';

  @override
  String get fieldSearchUsers => 'Search users';

  @override
  String get fieldUser => 'User';

  @override
  String get fieldMosqueName => 'Mosque name';

  @override
  String get fieldCity => 'City';

  @override
  String get fieldState => 'State / region';

  @override
  String get fieldAmount => 'Amount';

  @override
  String get fieldDueDate => 'Due date';

  @override
  String get fieldAmountPaid => 'Amount paid';

  @override
  String get fieldNotesOptional => 'Notes (optional)';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldDescriptionOptional => 'Description (optional)';

  @override
  String get fieldGoalTitle => 'Goal title';

  @override
  String get fieldNationalIdOptional => 'National ID (optional)';

  @override
  String get fieldSpecializationOptional => 'Specialization (optional)';

  @override
  String get fieldCurrentPassword => 'Current password';

  @override
  String get fieldNewPassword => 'New password';

  @override
  String get registerTitle => 'Create an account';

  @override
  String get registerSubmit => 'Register';

  @override
  String get registerSuccess => 'Account created. Sign in to continue.';

  @override
  String get registerCta => 'Create an account';

  @override
  String get onboardingTitle => 'Join a mosque';

  @override
  String get onboardingSuccess => 'Request saved';

  @override
  String get onboardingPending =>
      'Your join request is waiting for mosque approval.';

  @override
  String get onboardingCancelRequest => 'Cancel request';

  @override
  String get onboardingCreateMosque => 'Create mosque';

  @override
  String get onboardingJoinExisting => 'Join an existing mosque';

  @override
  String get onboardingSearchMosque => 'Search mosques';

  @override
  String get onboardingRequestJoin => 'Request join';

  @override
  String get inviteCodesTitle => 'Invite codes';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get circleChatTitle => 'Circle chat';

  @override
  String get sendMessage => 'Send';

  @override
  String get markRead => 'Mark read';

  @override
  String get createPaymentTitle => 'New payment';

  @override
  String get editPaymentTitle => 'Edit payment';

  @override
  String get createEnrollmentTitle => 'New enrollment';

  @override
  String get createEnrollmentSubmit => 'Enroll student';

  @override
  String get awardAchievementTitle => 'Award achievement';

  @override
  String get awardAchievementSubmit => 'Award';

  @override
  String get generateReportTitle => 'Generate report';

  @override
  String get generateReportSubmit => 'Generate';

  @override
  String get goalsTitle => 'Goals';

  @override
  String get createGoal => 'Add goal';

  @override
  String get markComplete => 'Mark complete';

  @override
  String get changePasswordTitle => 'Change password';

  @override
  String get changePasswordSubmit => 'Update password';

  @override
  String get changePasswordSuccess => 'Password updated';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get languageTitle => 'Language';

  @override
  String get circleRosterTitle => 'Circle attendance';

  @override
  String get createStudentTitle => 'Add student';

  @override
  String get createTeacherTitle => 'Add teacher';

  @override
  String get createParentLinkTitle => 'Link parent';

  @override
  String get createMosqueAdminTitle => 'Assign mosque admin';

  @override
  String get searchAction => 'Search';

  @override
  String get editCircleTitle => 'Edit circle';

  @override
  String get deleteAction => 'Delete';

  @override
  String get showInviteCodes => 'Show invite codes';

  @override
  String get rotateInviteCodes => 'Rotate invite codes';

  @override
  String get copyAction => 'Copy';

  @override
  String get roleMosqueAdmin => 'Mosque admin';

  @override
  String get roleSuperAdmin => 'Super admin';

  @override
  String get openCircleChat => 'Open chat';

  @override
  String get viewGoals => 'Goals';

  @override
  String get linkAnotherChild => 'Link another child';

  @override
  String get recordOneAttendance => 'Record one attendance';

  @override
  String get sendNotificationTitle => 'Send notification';

  @override
  String get notificationTitleLabel => 'Notification title';

  @override
  String get notificationBodyLabel => 'Notification body';

  @override
  String get fieldPaymentMethod => 'Payment method';

  @override
  String get fieldPaymentCycle => 'Billing cycle';

  @override
  String get editMosque => 'Edit mosque';

  @override
  String get mosqueSaved => 'Mosque saved';

  @override
  String get deleteConfirm => 'Delete this record?';

  @override
  String get auditReasonTitle => 'Audit reason';

  @override
  String get auditReasonHint => 'Explain this super admin override';

  @override
  String get auditReasonSubmit => 'Continue';

  @override
  String get auditReasonRequired =>
      'Enter an audit reason of at least 8 characters.';

  @override
  String get inviteCodeAdmin => 'Admin invite';

  @override
  String get inviteCodeTeacher => 'Teacher invite';

  @override
  String get inviteCodeStudent => 'Student invite';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get createMosqueTitle => 'New mosque';

  @override
  String get createMosqueSubmit => 'Create mosque';

  @override
  String get reactivateMosque => 'Reactivate mosque';

  @override
  String get deactivateMosque => 'Deactivate mosque';

  @override
  String get mosqueReactivated => 'Mosque reactivated';

  @override
  String get fieldMedicalNotesOptional => 'Medical notes (optional)';

  @override
  String get fieldMemorizedJuzOptional => 'Memorized juz (optional)';

  @override
  String get fieldTimezoneOptional => 'Timezone (optional)';

  @override
  String get editStudentTitle => 'Edit student';

  @override
  String get editTeacherTitle => 'Edit teacher';

  @override
  String get editParentLinkTitle => 'Edit parent link';

  @override
  String get editMosqueAdminTitle => 'Edit mosque admin';

  @override
  String get fieldPermission => 'Permission';

  @override
  String get fieldRelationship => 'Relationship';

  @override
  String get fieldBioOptional => 'Bio (optional)';

  @override
  String get fieldAvailable => 'Available';

  @override
  String get fieldPrimary => 'Primary';

  @override
  String get regenerateParentInvite => 'Regenerate parent invite';

  @override
  String get parentInviteCode => 'Parent invite code';

  @override
  String get passwordMinLength => 'Use at least 8 characters';

  @override
  String get fieldAudioUrlOptional => 'Audio URL (optional)';

  @override
  String get fieldExcuseDocumentUrlOptional => 'Excuse document URL (optional)';

  @override
  String get memorizationNumbersInvalid =>
      'Surah and ayah fields must be numbers';

  @override
  String get fieldAbsenceReason => 'Absence reason';

  @override
  String get viewProgress => 'Progress';

  @override
  String get viewAttendance => 'Attendance';

  @override
  String get viewAchievements => 'Achievements';

  @override
  String get takeCircleRoster => 'Take attendance';

  @override
  String get statusPresent => 'Present';

  @override
  String get statusLate => 'Late';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusExcused => 'Excused';

  @override
  String get statusHoliday => 'Holiday';

  @override
  String get reasonSick => 'Sick';

  @override
  String get reasonFamily => 'Family';

  @override
  String get reasonTravel => 'Travel';

  @override
  String get reasonPersonal => 'Personal';

  @override
  String get reasonOther => 'Other';

  @override
  String get fieldAllChildren => 'All children';

  @override
  String get travelerName => 'traveler';

  @override
  String get couldNotRegister => 'Could not register';

  @override
  String get couldNotChangePassword => 'Could not change password';

  @override
  String get couldNotPreviewInvite => 'Could not preview invite';

  @override
  String get couldNotJoin => 'Could not join';

  @override
  String get couldNotCreateCircle => 'Could not create circle';

  @override
  String get couldNotCreateMemorization =>
      'Could not create memorization session';

  @override
  String get couldNotUpdate => 'Could not update';

  @override
  String get couldNotRecordAttendance => 'Could not record attendance';

  @override
  String get couldNotSubmitExcuse => 'Could not submit excuse';

  @override
  String get statusActive => 'Active';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusPlanning => 'Planning';

  @override
  String get statusPaused => 'Paused';

  @override
  String get statusEnded => 'Ended';

  @override
  String get statusArchived => 'Archived';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusPartial => 'Partial';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusWaived => 'Waived';

  @override
  String get statusRefunded => 'Refunded';

  @override
  String get statusSent => 'Sent';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get levelMemorization => 'Memorization';

  @override
  String get levelIjazah => 'Ijazah';

  @override
  String get typeInPerson => 'In person';

  @override
  String get typeOnline => 'Online';

  @override
  String get typeHybrid => 'Hybrid';

  @override
  String get gradeExcellent => 'Excellent';

  @override
  String get gradeVeryGood => 'Very good';

  @override
  String get gradeGood => 'Good';

  @override
  String get gradeAcceptable => 'Acceptable';

  @override
  String get gradeFair => 'Fair';

  @override
  String get gradePoor => 'Poor';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodBankTransfer => 'Bank transfer';

  @override
  String get methodCard => 'Card';

  @override
  String get methodOnline => 'Online payment';

  @override
  String get methodOther => 'Other payment';

  @override
  String get cycleMonthly => 'Monthly';

  @override
  String get cycleQuarterly => 'Quarterly';

  @override
  String get cycleSemester => 'Semester';

  @override
  String get cycleAnnual => 'Annual';

  @override
  String get cycleOneTime => 'One time';

  @override
  String get permissionFullAccess => 'Full access';

  @override
  String get permissionManageTeachers => 'Manage teachers';

  @override
  String get permissionManageStudents => 'Manage students';

  @override
  String get permissionManageCircles => 'Manage circles';

  @override
  String get permissionManagePayments => 'Manage payments';

  @override
  String get permissionViewReports => 'View reports';

  @override
  String get reportAttendanceSummary => 'Attendance summary';

  @override
  String get reportFinancial => 'Financial';

  @override
  String get reportStudentProgress => 'Student progress';

  @override
  String get reportTeacherPerformance => 'Teacher performance';

  @override
  String get reportEnrollment => 'Enrollment';

  @override
  String get achievementAttendance => 'Attendance';

  @override
  String get achievementMemorization => 'Memorization milestone';

  @override
  String get achievementRecitation => 'Recitation';

  @override
  String get achievementCompetition => 'Competition';

  @override
  String get achievementMilestone => 'Milestone';

  @override
  String get channelInApp => 'In app';

  @override
  String get channelEmail => 'Email';

  @override
  String get channelSms => 'SMS';

  @override
  String get channelPush => 'Push';

  @override
  String get fieldFilters => 'Filters';

  @override
  String get fieldFiltersHint => 'Optional JSON filters';

  @override
  String get fieldTargetSurah => 'Target surah (optional)';

  @override
  String get fieldTargetJuz => 'Target juz (optional)';

  @override
  String get invalidDate => 'Enter a date as YYYY-MM-DD';

  @override
  String get invalidTime => 'Enter a time as HH:mm';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get fieldGenderOptional => 'Gender (optional)';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get fieldDateOfBirthOptional => 'Date of birth (optional)';

  @override
  String get couldNotMarkRead => 'Could not mark as read';

  @override
  String onboardingPendingMosque(String mosque) {
    return 'Waiting for approval from $mosque';
  }

  @override
  String juzTitle(String number) {
    return 'Juz $number';
  }

  @override
  String get fieldCountry => 'Country';

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'AD': 'Andorra',
      'AE': 'United Arab Emirates',
      'AF': 'Afghanistan',
      'AG': 'Antigua & Barbuda',
      'AI': 'Anguilla',
      'AL': 'Albania',
      'AM': 'Armenia',
      'AO': 'Angola',
      'AQ': 'Antarctica',
      'AR': 'Argentina',
      'AS': 'American Samoa',
      'AT': 'Austria',
      'AU': 'Australia',
      'AW': 'Aruba',
      'AX': 'Åland Islands',
      'AZ': 'Azerbaijan',
      'BA': 'Bosnia & Herzegovina',
      'BB': 'Barbados',
      'BD': 'Bangladesh',
      'BE': 'Belgium',
      'BF': 'Burkina Faso',
      'BG': 'Bulgaria',
      'BH': 'Bahrain',
      'BI': 'Burundi',
      'BJ': 'Benin',
      'BL': 'St. Barthélemy',
      'BM': 'Bermuda',
      'BN': 'Brunei',
      'BO': 'Bolivia',
      'BQ': 'Caribbean Netherlands',
      'BR': 'Brazil',
      'BS': 'Bahamas',
      'BT': 'Bhutan',
      'BV': 'Bouvet Island',
      'BW': 'Botswana',
      'BY': 'Belarus',
      'BZ': 'Belize',
      'CA': 'Canada',
      'CC': 'Cocos (Keeling) Islands',
      'CD': 'Congo - Kinshasa',
      'CF': 'Central African Republic',
      'CG': 'Congo - Brazzaville',
      'CH': 'Switzerland',
      'CI': 'Côte d’Ivoire',
      'CK': 'Cook Islands',
      'CL': 'Chile',
      'CM': 'Cameroon',
      'CN': 'China',
      'CO': 'Colombia',
      'CR': 'Costa Rica',
      'CU': 'Cuba',
      'CV': 'Cape Verde',
      'CW': 'Curaçao',
      'CX': 'Christmas Island',
      'CY': 'Cyprus',
      'CZ': 'Czechia',
      'DE': 'Germany',
      'DJ': 'Djibouti',
      'DK': 'Denmark',
      'DM': 'Dominica',
      'DO': 'Dominican Republic',
      'DZ': 'Algeria',
      'EC': 'Ecuador',
      'EE': 'Estonia',
      'EG': 'Egypt',
      'EH': 'Western Sahara',
      'ER': 'Eritrea',
      'ES': 'Spain',
      'ET': 'Ethiopia',
      'FI': 'Finland',
      'FJ': 'Fiji',
      'FK': 'Falkland Islands',
      'FM': 'Micronesia',
      'FO': 'Faroe Islands',
      'FR': 'France',
      'GA': 'Gabon',
      'GB': 'United Kingdom',
      'GD': 'Grenada',
      'GE': 'Georgia',
      'GF': 'French Guiana',
      'GG': 'Guernsey',
      'GH': 'Ghana',
      'GI': 'Gibraltar',
      'GL': 'Greenland',
      'GM': 'Gambia',
      'GN': 'Guinea',
      'GP': 'Guadeloupe',
      'GQ': 'Equatorial Guinea',
      'GR': 'Greece',
      'GS': 'South Georgia & South Sandwich Islands',
      'GT': 'Guatemala',
      'GU': 'Guam',
      'GW': 'Guinea-Bissau',
      'GY': 'Guyana',
      'HK': 'Hong Kong SAR China',
      'HM': 'Heard & McDonald Islands',
      'HN': 'Honduras',
      'HR': 'Croatia',
      'HT': 'Haiti',
      'HU': 'Hungary',
      'ID': 'Indonesia',
      'IE': 'Ireland',
      'IL': 'Israel',
      'IM': 'Isle of Man',
      'IN': 'India',
      'IO': 'British Indian Ocean Territory',
      'IQ': 'Iraq',
      'IR': 'Iran',
      'IS': 'Iceland',
      'IT': 'Italy',
      'JE': 'Jersey',
      'JM': 'Jamaica',
      'JO': 'Jordan',
      'JP': 'Japan',
      'KE': 'Kenya',
      'KG': 'Kyrgyzstan',
      'KH': 'Cambodia',
      'KI': 'Kiribati',
      'KM': 'Comoros',
      'KN': 'St. Kitts & Nevis',
      'KP': 'North Korea',
      'KR': 'South Korea',
      'KW': 'Kuwait',
      'KY': 'Cayman Islands',
      'KZ': 'Kazakhstan',
      'LA': 'Laos',
      'LB': 'Lebanon',
      'LC': 'St. Lucia',
      'LI': 'Liechtenstein',
      'LK': 'Sri Lanka',
      'LR': 'Liberia',
      'LS': 'Lesotho',
      'LT': 'Lithuania',
      'LU': 'Luxembourg',
      'LV': 'Latvia',
      'LY': 'Libya',
      'MA': 'Morocco',
      'MC': 'Monaco',
      'MD': 'Moldova',
      'ME': 'Montenegro',
      'MF': 'St. Martin',
      'MG': 'Madagascar',
      'MH': 'Marshall Islands',
      'MK': 'North Macedonia',
      'ML': 'Mali',
      'MM': 'Myanmar (Burma)',
      'MN': 'Mongolia',
      'MO': 'Macao SAR China',
      'MP': 'Northern Mariana Islands',
      'MQ': 'Martinique',
      'MR': 'Mauritania',
      'MS': 'Montserrat',
      'MT': 'Malta',
      'MU': 'Mauritius',
      'MV': 'Maldives',
      'MW': 'Malawi',
      'MX': 'Mexico',
      'MY': 'Malaysia',
      'MZ': 'Mozambique',
      'NA': 'Namibia',
      'NC': 'New Caledonia',
      'NE': 'Niger',
      'NF': 'Norfolk Island',
      'NG': 'Nigeria',
      'NI': 'Nicaragua',
      'NL': 'Netherlands',
      'NO': 'Norway',
      'NP': 'Nepal',
      'NR': 'Nauru',
      'NU': 'Niue',
      'NZ': 'New Zealand',
      'OM': 'Oman',
      'PA': 'Panama',
      'PE': 'Peru',
      'PF': 'French Polynesia',
      'PG': 'Papua New Guinea',
      'PH': 'Philippines',
      'PK': 'Pakistan',
      'PL': 'Poland',
      'PM': 'St. Pierre & Miquelon',
      'PN': 'Pitcairn Islands',
      'PR': 'Puerto Rico',
      'PS': 'Palestinian Territories',
      'PT': 'Portugal',
      'PW': 'Palau',
      'PY': 'Paraguay',
      'QA': 'Qatar',
      'RE': 'Réunion',
      'RO': 'Romania',
      'RS': 'Serbia',
      'RU': 'Russia',
      'RW': 'Rwanda',
      'SA': 'Saudi Arabia',
      'SB': 'Solomon Islands',
      'SC': 'Seychelles',
      'SD': 'Sudan',
      'SE': 'Sweden',
      'SG': 'Singapore',
      'SH': 'St. Helena',
      'SI': 'Slovenia',
      'SJ': 'Svalbard & Jan Mayen',
      'SK': 'Slovakia',
      'SL': 'Sierra Leone',
      'SM': 'San Marino',
      'SN': 'Senegal',
      'SO': 'Somalia',
      'SR': 'Suriname',
      'SS': 'South Sudan',
      'ST': 'São Tomé & Príncipe',
      'SV': 'El Salvador',
      'SX': 'Sint Maarten',
      'SY': 'Syria',
      'SZ': 'Eswatini',
      'TC': 'Turks & Caicos Islands',
      'TD': 'Chad',
      'TF': 'French Southern Territories',
      'TG': 'Togo',
      'TH': 'Thailand',
      'TJ': 'Tajikistan',
      'TK': 'Tokelau',
      'TL': 'Timor-Leste',
      'TM': 'Turkmenistan',
      'TN': 'Tunisia',
      'TO': 'Tonga',
      'TR': 'Türkiye',
      'TT': 'Trinidad & Tobago',
      'TV': 'Tuvalu',
      'TW': 'Taiwan',
      'TZ': 'Tanzania',
      'UA': 'Ukraine',
      'UG': 'Uganda',
      'UM': 'U.S. Outlying Islands',
      'US': 'United States',
      'UY': 'Uruguay',
      'UZ': 'Uzbekistan',
      'VA': 'Vatican City',
      'VC': 'St. Vincent & Grenadines',
      'VE': 'Venezuela',
      'VG': 'British Virgin Islands',
      'VI': 'U.S. Virgin Islands',
      'VN': 'Vietnam',
      'VU': 'Vanuatu',
      'WF': 'Wallis & Futuna',
      'WS': 'Samoa',
      'YE': 'Yemen',
      'YT': 'Mayotte',
      'ZA': 'South Africa',
      'ZM': 'Zambia',
      'ZW': 'Zimbabwe',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get onboardingInvitePrefill => 'Invite code from your link';

  @override
  String get adminStatStudents => 'Students';

  @override
  String get adminStatCircles => 'Circles';

  @override
  String get adminStatPendingEnrollments => 'Pending enrollments';

  @override
  String get adminStatOverduePayments => 'Overdue payments';

  @override
  String surahTitle(String number) {
    return 'Surah $number';
  }

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get registerSubtitle => 'Start your path with Darb';

  @override
  String get pasteInviteCode => 'Paste code';

  @override
  String get changePasswordLead => 'Choose a new password for this account.';

  @override
  String get onboardingHaveCode => 'I have a code';

  @override
  String get onboardingFindMosque => 'Find a mosque';

  @override
  String get onboardingPendingNext =>
      'A mosque admin will review your request. You can cancel it while you wait.';

  @override
  String get onboardingPendingStatus => 'Waiting';

  @override
  String get onboardingSearchEmpty => 'Try another name, city, or country.';

  @override
  String get haveAccountCta => 'Already have an account? Sign in';

  @override
  String get clearAction => 'Clear';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String get noResults => 'No matches';

  @override
  String get loadingLabel => 'Loading';

  @override
  String get codeCopied => 'Code copied';

  @override
  String get sectionDetails => 'Details';

  @override
  String get sectionSchedule => 'Schedule';

  @override
  String get sectionOptional => 'Optional details';

  @override
  String get sectionActions => 'Actions';

  @override
  String get sectionIdentity => 'Identity';

  @override
  String get sectionPlace => 'Place and limits';

  @override
  String get sectionLocation => 'Place';

  @override
  String get sectionWhen => 'When';

  @override
  String get sectionHow => 'How';

  @override
  String get sectionMessage => 'Message';

  @override
  String get sectionReportKind => 'Report type';

  @override
  String get searchUsersEmpty => 'No matching users';

  @override
  String get daySunShort => 'Sun';

  @override
  String get dayMonShort => 'Mon';

  @override
  String get dayTueShort => 'Tue';

  @override
  String get dayWedShort => 'Wed';

  @override
  String get dayThuShort => 'Thu';

  @override
  String get dayFriShort => 'Fri';

  @override
  String get daySatShort => 'Sat';

  @override
  String get moreGroupLearning => 'Learning';

  @override
  String get moreGroupPeople => 'People';

  @override
  String get moreGroupManagement => 'Management';

  @override
  String get moreGroupAccount => 'Account';

  @override
  String get homeAllAreas => 'Everything else';

  @override
  String get homeGreetingLead => 'Assalamu alaikum';

  @override
  String get homeOpenProfile => 'Open profile';

  @override
  String get homeTakeAttendance => 'Take attendance';

  @override
  String homeGoalsFor(String name) {
    return 'Goals for $name';
  }

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameArabic => 'العربية';

  @override
  String get languageNameGerman => 'Deutsch';

  @override
  String get languageSelected => 'Selected';

  @override
  String get adminEmptyJoinRequests => 'No join requests waiting';

  @override
  String get adminStuckPendingEnrollment => 'Enrollment waiting';

  @override
  String get chatEmpty => 'No messages yet';

  @override
  String get chatEmptyHint => 'Write the first note for this circle.';

  @override
  String get chatComposerHint => 'Write a message';

  @override
  String get chatYou => 'You';

  @override
  String get statusRead => 'Read';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusWithdrawn => 'Withdrawn';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusUnknown => 'Unknown status';

  @override
  String get fieldOther => 'Other';

  @override
  String ayahRange(String range) {
    return 'Ayah $range';
  }

  @override
  String get fieldName => 'Name';

  @override
  String get fieldGrade => 'Grade';

  @override
  String get fieldTajweedScore => 'Tajweed score';

  @override
  String get fieldTeacherNotes => 'Teacher notes';

  @override
  String get fieldScheduledStart => 'Scheduled start';

  @override
  String get fieldActualCheckIn => 'Actual check-in';

  @override
  String get fieldMinutesLate => 'Minutes late';

  @override
  String get fieldCapacity => 'Capacity';

  @override
  String get fieldStartTime => 'Start time';

  @override
  String get fieldEndTime => 'End time';

  @override
  String get fieldDaysOfWeek => 'Days of week';

  @override
  String get fieldRoomOrLink => 'Room or link';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldNationalId => 'National ID';

  @override
  String get fieldSpecialization => 'Specialization';

  @override
  String get fieldMedicalNotes => 'Medical notes';

  @override
  String get fieldMemorizedJuz => 'Memorized juz';

  @override
  String get fieldTimezone => 'Timezone';

  @override
  String get fieldBio => 'Bio';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get fieldAudioUrl => 'Audio URL';

  @override
  String get fieldGender => 'Gender';

  @override
  String get fieldDateOfBirth => 'Date of birth';

  @override
  String get fieldChannel => 'Channel';

  @override
  String get fieldContent => 'Message';

  @override
  String get fieldCreatedAt => 'Created';

  @override
  String get fieldUpdatedAt => 'Updated';

  @override
  String get fieldUserName => 'Username';

  @override
  String get fieldParentName => 'Parent';

  @override
  String get fieldBody => 'Message';

  @override
  String get fieldSenderName => 'From';

  @override
  String get fieldReceiverName => 'To';

  @override
  String get fieldActive => 'Active';

  @override
  String get fieldLastLogin => 'Last login';

  @override
  String get fieldYearsExperience => 'Years of experience';

  @override
  String get fieldIjazahChain => 'Ijazah chain';

  @override
  String get fieldJoinedAt => 'Joined';

  @override
  String get fieldTotalAbsences => 'Total absences';

  @override
  String get fieldTotalLateArrivals => 'Total late arrivals';

  @override
  String get fieldEnrolledAt => 'Enrolled';

  @override
  String get fieldDiscount => 'Discount';

  @override
  String get fieldPaidDate => 'Paid on';

  @override
  String get fieldReceiptUrl => 'Receipt';

  @override
  String get fieldGeneratedAt => 'Generated';

  @override
  String get fieldFileUrl => 'File';

  @override
  String get fieldReceivesNotifications => 'Receives notifications';

  @override
  String get fieldSentAt => 'Sent';

  @override
  String get fieldDeliveredAt => 'Delivered';

  @override
  String get fieldMetadata => 'Extra details';

  @override
  String get fieldPrimaryAdmin => 'Primary admin';

  @override
  String get fieldAssignedAt => 'Assigned';

  @override
  String get fieldPostalCode => 'Postal code';

  @override
  String get fieldStreet => 'Street';

  @override
  String get fieldHouseNumber => 'House number';

  @override
  String get fieldLogoUrl => 'Logo';

  @override
  String get fieldSettings => 'Settings';

  @override
  String get fieldReviewedAt => 'Reviewed';

  @override
  String get fieldLateThreshold => 'Late threshold (minutes)';

  @override
  String get fieldMonthlyFee => 'Monthly fee';

  @override
  String get fieldParentNotified => 'Parent notified';

  @override
  String get fieldExcuseDocumentUrl => 'Excuse document';

  @override
  String get fieldBadgeUrl => 'Badge';

  @override
  String get fieldAwardedDate => 'Awarded';

  @override
  String get fieldCompletedDate => 'Completed';

  @override
  String get fieldEnrolledDate => 'Enrolled';

  @override
  String get fieldWithdrawnDate => 'Withdrawn';

  @override
  String get fieldTargetSurahDetail => 'Target surah';

  @override
  String get fieldTargetJuzDetail => 'Target juz';

  @override
  String get fieldAvatarUrl => 'Photo';

  @override
  String get fieldSummary => 'Summary';

  @override
  String get fieldKind => 'Kind';

  @override
  String get fieldReadAt => 'Read';

  @override
  String get fieldDensityScore => 'Density score';

  @override
  String get fieldRecordedBy => 'Recorded by';

  @override
  String get fieldAwardedBy => 'Awarded by';

  @override
  String get fieldAssignedBy => 'Assigned by';

  @override
  String get fieldApprovedBy => 'Approved by';

  @override
  String get fieldGeneratedBy => 'Generated by';

  @override
  String get fieldSetBy => 'Set by';

  @override
  String get valueYes => 'Yes';

  @override
  String get valueNo => 'No';

  @override
  String get relationshipFather => 'Father';

  @override
  String get relationshipMother => 'Mother';

  @override
  String get relationshipGuardian => 'Guardian';

  @override
  String get relationshipOther => 'Other';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatChooseReceiver => 'Choose who receives this message';

  @override
  String get notificationUnread => 'Unread';

  @override
  String juzPathLabel(int count) {
    return '$count of 30 juz';
  }

  @override
  String get deleteConfirmTitle => 'Delete this record?';

  @override
  String get deactivateMosqueTitle => 'Deactivate this mosque?';

  @override
  String get goalsEmpty => 'No goals yet';

  @override
  String get goalsEmptyHint =>
      'Goals you set for this student will appear here.';

  @override
  String get adminOverview => 'Overview';

  @override
  String get adminJoinRequests => 'Join requests';

  @override
  String get adminNeedsAttention => 'Needs attention';

  @override
  String rosterPresentCount(int present, int total) {
    return '$present of $total present';
  }

  @override
  String get rosterEmptyTitle => 'No students in this circle';

  @override
  String get rosterEmptyHint =>
      'When students are enrolled, you can mark attendance here.';

  @override
  String get rosterNoCircleTitle => 'No circle to take attendance';

  @override
  String get rosterNoCircleHint =>
      'Create a circle first, or choose another mosque.';

  @override
  String rosterStatusSemantics(String name, String status) {
    return '$name, $status';
  }

  @override
  String get sectionWho => 'Who';

  @override
  String get sectionPassage => 'Passage';

  @override
  String get excuseSubtitle => 'Tell us why this session was missed.';

  @override
  String stepOf(int current, int total) {
    return '$current of $total';
  }
}
