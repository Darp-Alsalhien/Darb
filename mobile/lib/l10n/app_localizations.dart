import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Darb'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your path'**
  String get loginSubtitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutButton;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeStub.
  ///
  /// In en, this message translates to:
  /// **'Your evening path starts here.'**
  String get homeStub;

  /// No description provided for @homePathHint.
  ///
  /// In en, this message translates to:
  /// **'Your path starts here.'**
  String get homePathHint;

  /// No description provided for @homeShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Your workspace'**
  String get homeShortcuts;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign in. Check your email and password.'**
  String get loginFailed;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get navAdmin;

  /// No description provided for @navMosques.
  ///
  /// In en, this message translates to:
  /// **'Mosques'**
  String get navMosques;

  /// No description provided for @navMosqueAdmins.
  ///
  /// In en, this message translates to:
  /// **'Mosque admins'**
  String get navMosqueAdmins;

  /// No description provided for @navTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get navTeachers;

  /// No description provided for @navStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get navStudents;

  /// No description provided for @navParentStudents.
  ///
  /// In en, this message translates to:
  /// **'Parent links'**
  String get navParentStudents;

  /// No description provided for @navCircles.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get navCircles;

  /// No description provided for @navEnrollments.
  ///
  /// In en, this message translates to:
  /// **'Enrollments'**
  String get navEnrollments;

  /// No description provided for @navAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get navAttendance;

  /// No description provided for @navAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get navAchievements;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get navPayments;

  /// No description provided for @navReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get navReports;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @forbiddenTitle.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get forbiddenTitle;

  /// No description provided for @forbiddenBody.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot open this area.'**
  String get forbiddenBody;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back home'**
  String get backHome;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get loadFailed;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyList;

  /// No description provided for @emptyListHint.
  ///
  /// In en, this message translates to:
  /// **'When data is available for your mosque, it will show up here.'**
  String get emptyListHint;

  /// No description provided for @detailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsTitle;

  /// No description provided for @fabCreateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Create new'**
  String get fabCreateTooltip;

  /// No description provided for @createMemorizationTitle.
  ///
  /// In en, this message translates to:
  /// **'New memorization session'**
  String get createMemorizationTitle;

  /// No description provided for @createMemorizationSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save session'**
  String get createMemorizationSubmit;

  /// No description provided for @createMemorizationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Session recorded'**
  String get createMemorizationSuccess;

  /// No description provided for @createAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Record attendance'**
  String get createAttendanceTitle;

  /// No description provided for @createAttendanceSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save attendance'**
  String get createAttendanceSubmit;

  /// No description provided for @createAttendanceSuccess.
  ///
  /// In en, this message translates to:
  /// **'Attendance recorded'**
  String get createAttendanceSuccess;

  /// No description provided for @submitExcuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit excuse'**
  String get submitExcuseTitle;

  /// No description provided for @submitExcuseSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit excuse'**
  String get submitExcuseSubmit;

  /// No description provided for @submitExcuseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Excuse submitted'**
  String get submitExcuseSuccess;

  /// No description provided for @submitExcuseLink.
  ///
  /// In en, this message translates to:
  /// **'Submit excuse'**
  String get submitExcuseLink;

  /// No description provided for @createCircleTitle.
  ///
  /// In en, this message translates to:
  /// **'New circle'**
  String get createCircleTitle;

  /// No description provided for @createCircleSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create circle'**
  String get createCircleSubmit;

  /// No description provided for @createCircleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Circle created'**
  String get createCircleSuccess;

  /// No description provided for @joinMosqueTitle.
  ///
  /// In en, this message translates to:
  /// **'Join mosque'**
  String get joinMosqueTitle;

  /// No description provided for @joinMosqueSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your invite code'**
  String get joinMosqueSubtitle;

  /// No description provided for @joinMosqueHint.
  ///
  /// In en, this message translates to:
  /// **'Choose your role and join with the code from your mosque.'**
  String get joinMosqueHint;

  /// No description provided for @joinMosqueInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get joinMosqueInviteCode;

  /// No description provided for @joinMosqueInviteRequired.
  ///
  /// In en, this message translates to:
  /// **'Invite code is required'**
  String get joinMosqueInviteRequired;

  /// No description provided for @joinMosqueSubmit.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinMosqueSubmit;

  /// No description provided for @joinMosquePreview.
  ///
  /// In en, this message translates to:
  /// **'Check invite'**
  String get joinMosquePreview;

  /// No description provided for @joinMosqueSuccess.
  ///
  /// In en, this message translates to:
  /// **'Joined successfully'**
  String get joinMosqueSuccess;

  /// No description provided for @editMemorizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit session'**
  String get editMemorizationTitle;

  /// No description provided for @editMemorizationSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editMemorizationSubmit;

  /// No description provided for @editMemorizationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Session updated'**
  String get editMemorizationSuccess;

  /// No description provided for @editAttendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit attendance'**
  String get editAttendanceTitle;

  /// No description provided for @editAttendanceSubmit.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editAttendanceSubmit;

  /// No description provided for @editAttendanceSuccess.
  ///
  /// In en, this message translates to:
  /// **'Attendance updated'**
  String get editAttendanceSuccess;

  /// No description provided for @editLink.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLink;

  /// No description provided for @joinMosqueCta.
  ///
  /// In en, this message translates to:
  /// **'Join a mosque'**
  String get joinMosqueCta;

  /// No description provided for @joinMosqueCtaHint.
  ///
  /// In en, this message translates to:
  /// **'You are not assigned to a mosque yet. Enter an invite code to join.'**
  String get joinMosqueCtaHint;

  /// No description provided for @joinRoleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get joinRoleStudent;

  /// No description provided for @joinRoleTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get joinRoleTeacher;

  /// No description provided for @joinRoleParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get joinRoleParent;

  /// No description provided for @fieldMosqueId.
  ///
  /// In en, this message translates to:
  /// **'Mosque ID'**
  String get fieldMosqueId;

  /// No description provided for @fieldTeacherId.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get fieldTeacherId;

  /// No description provided for @fieldTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get fieldTeacher;

  /// No description provided for @fieldStudentId.
  ///
  /// In en, this message translates to:
  /// **'Student ID'**
  String get fieldStudentId;

  /// No description provided for @fieldCircleId.
  ///
  /// In en, this message translates to:
  /// **'Circle ID'**
  String get fieldCircleId;

  /// No description provided for @fieldEnrollmentId.
  ///
  /// In en, this message translates to:
  /// **'Enrollment'**
  String get fieldEnrollmentId;

  /// No description provided for @fieldEnrollment.
  ///
  /// In en, this message translates to:
  /// **'Enrollment'**
  String get fieldEnrollment;

  /// No description provided for @fieldSessionDate.
  ///
  /// In en, this message translates to:
  /// **'Session date'**
  String get fieldSessionDate;

  /// No description provided for @fieldSessionDateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use YYYY-MM-DD'**
  String get fieldSessionDateInvalid;

  /// No description provided for @fieldSurahNumber.
  ///
  /// In en, this message translates to:
  /// **'Surah number'**
  String get fieldSurahNumber;

  /// No description provided for @fieldAyahFrom.
  ///
  /// In en, this message translates to:
  /// **'Ayah from'**
  String get fieldAyahFrom;

  /// No description provided for @fieldAyahTo.
  ///
  /// In en, this message translates to:
  /// **'Ayah to'**
  String get fieldAyahTo;

  /// No description provided for @fieldGradeOptional.
  ///
  /// In en, this message translates to:
  /// **'Grade (optional)'**
  String get fieldGradeOptional;

  /// No description provided for @fieldTajweedOptional.
  ///
  /// In en, this message translates to:
  /// **'Tajweed score (optional)'**
  String get fieldTajweedOptional;

  /// No description provided for @fieldTeacherNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Teacher notes (optional)'**
  String get fieldTeacherNotesOptional;

  /// No description provided for @fieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get fieldStatus;

  /// No description provided for @fieldScheduledStartOptional.
  ///
  /// In en, this message translates to:
  /// **'Scheduled start (optional)'**
  String get fieldScheduledStartOptional;

  /// No description provided for @fieldActualCheckInOptional.
  ///
  /// In en, this message translates to:
  /// **'Actual check-in (optional)'**
  String get fieldActualCheckInOptional;

  /// No description provided for @fieldMinutesLateOptional.
  ///
  /// In en, this message translates to:
  /// **'Minutes late (optional)'**
  String get fieldMinutesLateOptional;

  /// No description provided for @fieldAbsenceReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Absence reason (optional)'**
  String get fieldAbsenceReasonOptional;

  /// No description provided for @createAttendanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Circle session status for an enrollment'**
  String get createAttendanceSubtitle;

  /// No description provided for @fieldCircleName.
  ///
  /// In en, this message translates to:
  /// **'Circle name'**
  String get fieldCircleName;

  /// No description provided for @fieldCircleLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get fieldCircleLevel;

  /// No description provided for @fieldCircleType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get fieldCircleType;

  /// No description provided for @fieldCircleStatusOptional.
  ///
  /// In en, this message translates to:
  /// **'Status (optional)'**
  String get fieldCircleStatusOptional;

  /// No description provided for @fieldCapacityOptional.
  ///
  /// In en, this message translates to:
  /// **'Capacity (optional)'**
  String get fieldCapacityOptional;

  /// No description provided for @fieldStartTimeOptional.
  ///
  /// In en, this message translates to:
  /// **'Start time (optional)'**
  String get fieldStartTimeOptional;

  /// No description provided for @fieldEndTimeOptional.
  ///
  /// In en, this message translates to:
  /// **'End time (optional)'**
  String get fieldEndTimeOptional;

  /// No description provided for @fieldDaysOfWeekOptional.
  ///
  /// In en, this message translates to:
  /// **'Days of week (optional)'**
  String get fieldDaysOfWeekOptional;

  /// No description provided for @fieldRoomOrLinkOptional.
  ///
  /// In en, this message translates to:
  /// **'Room or link (optional)'**
  String get fieldRoomOrLinkOptional;

  /// No description provided for @fieldLateThresholdOptional.
  ///
  /// In en, this message translates to:
  /// **'Late threshold minutes (optional)'**
  String get fieldLateThresholdOptional;

  /// No description provided for @fieldMonthlyFeeOptional.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee (optional)'**
  String get fieldMonthlyFeeOptional;

  /// No description provided for @fieldNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get fieldNone;

  /// No description provided for @pickerHint.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get pickerHint;

  /// No description provided for @fieldChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get fieldChild;

  /// No description provided for @fieldMosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get fieldMosque;

  /// No description provided for @fieldStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get fieldStudent;

  /// No description provided for @fieldCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get fieldCircle;

  /// No description provided for @fieldReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get fieldReceiver;

  /// No description provided for @fieldMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get fieldMessage;

  /// No description provided for @fieldFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fieldFullName;

  /// No description provided for @fieldPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get fieldPhoneOptional;

  /// No description provided for @fieldRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get fieldRole;

  /// No description provided for @fieldSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get fieldSearch;

  /// No description provided for @fieldSearchUsers.
  ///
  /// In en, this message translates to:
  /// **'Search users'**
  String get fieldSearchUsers;

  /// No description provided for @fieldUser.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get fieldUser;

  /// No description provided for @fieldMosqueName.
  ///
  /// In en, this message translates to:
  /// **'Mosque name'**
  String get fieldMosqueName;

  /// No description provided for @fieldCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get fieldCity;

  /// No description provided for @fieldState.
  ///
  /// In en, this message translates to:
  /// **'State / region'**
  String get fieldState;

  /// No description provided for @fieldAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get fieldAmount;

  /// No description provided for @fieldDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get fieldDueDate;

  /// No description provided for @fieldAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid'**
  String get fieldAmountPaid;

  /// No description provided for @fieldNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get fieldNotesOptional;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @fieldDescriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get fieldDescriptionOptional;

  /// No description provided for @fieldGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal title'**
  String get fieldGoalTitle;

  /// No description provided for @fieldNationalIdOptional.
  ///
  /// In en, this message translates to:
  /// **'National ID (optional)'**
  String get fieldNationalIdOptional;

  /// No description provided for @fieldSpecializationOptional.
  ///
  /// In en, this message translates to:
  /// **'Specialization (optional)'**
  String get fieldSpecializationOptional;

  /// No description provided for @fieldCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get fieldCurrentPassword;

  /// No description provided for @fieldNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get fieldNewPassword;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get registerTitle;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerSubmit;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created. Sign in to continue.'**
  String get registerSuccess;

  /// No description provided for @registerCta.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get registerCta;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a mosque'**
  String get onboardingTitle;

  /// No description provided for @onboardingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Request saved'**
  String get onboardingSuccess;

  /// No description provided for @onboardingPending.
  ///
  /// In en, this message translates to:
  /// **'Your join request is waiting for mosque approval.'**
  String get onboardingPending;

  /// No description provided for @onboardingCancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get onboardingCancelRequest;

  /// No description provided for @onboardingCreateMosque.
  ///
  /// In en, this message translates to:
  /// **'Create mosque'**
  String get onboardingCreateMosque;

  /// No description provided for @onboardingJoinExisting.
  ///
  /// In en, this message translates to:
  /// **'Join an existing mosque'**
  String get onboardingJoinExisting;

  /// No description provided for @onboardingSearchMosque.
  ///
  /// In en, this message translates to:
  /// **'Search mosques'**
  String get onboardingSearchMosque;

  /// No description provided for @onboardingRequestJoin.
  ///
  /// In en, this message translates to:
  /// **'Request join'**
  String get onboardingRequestJoin;

  /// No description provided for @inviteCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite codes'**
  String get inviteCodesTitle;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @circleChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Circle chat'**
  String get circleChatTitle;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendMessage;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark read'**
  String get markRead;

  /// No description provided for @createPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'New payment'**
  String get createPaymentTitle;

  /// No description provided for @editPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit payment'**
  String get editPaymentTitle;

  /// No description provided for @createEnrollmentTitle.
  ///
  /// In en, this message translates to:
  /// **'New enrollment'**
  String get createEnrollmentTitle;

  /// No description provided for @createEnrollmentSubmit.
  ///
  /// In en, this message translates to:
  /// **'Enroll student'**
  String get createEnrollmentSubmit;

  /// No description provided for @awardAchievementTitle.
  ///
  /// In en, this message translates to:
  /// **'Award achievement'**
  String get awardAchievementTitle;

  /// No description provided for @awardAchievementSubmit.
  ///
  /// In en, this message translates to:
  /// **'Award'**
  String get awardAchievementSubmit;

  /// No description provided for @generateReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Generate report'**
  String get generateReportTitle;

  /// No description provided for @generateReportSubmit.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generateReportSubmit;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsTitle;

  /// No description provided for @createGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get createGoal;

  /// No description provided for @markComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark complete'**
  String get markComplete;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordSubmit.
  ///
  /// In en, this message translates to:
  /// **'Update password'**
  String get changePasswordSubmit;

  /// No description provided for @changePasswordSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated'**
  String get changePasswordSuccess;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @circleRosterTitle.
  ///
  /// In en, this message translates to:
  /// **'Circle attendance'**
  String get circleRosterTitle;

  /// No description provided for @createStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add student'**
  String get createStudentTitle;

  /// No description provided for @createTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Add teacher'**
  String get createTeacherTitle;

  /// No description provided for @createParentLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link parent'**
  String get createParentLinkTitle;

  /// No description provided for @createMosqueAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign mosque admin'**
  String get createMosqueAdminTitle;

  /// No description provided for @searchAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchAction;

  /// No description provided for @editCircleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit circle'**
  String get editCircleTitle;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @showInviteCodes.
  ///
  /// In en, this message translates to:
  /// **'Show invite codes'**
  String get showInviteCodes;

  /// No description provided for @rotateInviteCodes.
  ///
  /// In en, this message translates to:
  /// **'Rotate invite codes'**
  String get rotateInviteCodes;

  /// No description provided for @copyAction.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyAction;

  /// No description provided for @roleMosqueAdmin.
  ///
  /// In en, this message translates to:
  /// **'Mosque admin'**
  String get roleMosqueAdmin;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get roleSuperAdmin;

  /// No description provided for @openCircleChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get openCircleChat;

  /// No description provided for @viewGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get viewGoals;

  /// No description provided for @linkAnotherChild.
  ///
  /// In en, this message translates to:
  /// **'Link another child'**
  String get linkAnotherChild;

  /// No description provided for @recordOneAttendance.
  ///
  /// In en, this message translates to:
  /// **'Record one attendance'**
  String get recordOneAttendance;

  /// No description provided for @sendNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Send notification'**
  String get sendNotificationTitle;

  /// No description provided for @notificationTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification title'**
  String get notificationTitleLabel;

  /// No description provided for @notificationBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Notification body'**
  String get notificationBodyLabel;

  /// No description provided for @fieldPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get fieldPaymentMethod;

  /// No description provided for @fieldPaymentCycle.
  ///
  /// In en, this message translates to:
  /// **'Billing cycle'**
  String get fieldPaymentCycle;

  /// No description provided for @editMosque.
  ///
  /// In en, this message translates to:
  /// **'Edit mosque'**
  String get editMosque;

  /// No description provided for @mosqueSaved.
  ///
  /// In en, this message translates to:
  /// **'Mosque saved'**
  String get mosqueSaved;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this record?'**
  String get deleteConfirm;

  /// No description provided for @auditReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit reason'**
  String get auditReasonTitle;

  /// No description provided for @auditReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Explain this super admin override'**
  String get auditReasonHint;

  /// No description provided for @auditReasonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get auditReasonSubmit;

  /// No description provided for @auditReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an audit reason of at least 8 characters.'**
  String get auditReasonRequired;

  /// No description provided for @inviteCodeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin invite'**
  String get inviteCodeAdmin;

  /// No description provided for @inviteCodeTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher invite'**
  String get inviteCodeTeacher;

  /// No description provided for @inviteCodeStudent.
  ///
  /// In en, this message translates to:
  /// **'Student invite'**
  String get inviteCodeStudent;

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// No description provided for @createMosqueTitle.
  ///
  /// In en, this message translates to:
  /// **'New mosque'**
  String get createMosqueTitle;

  /// No description provided for @createMosqueSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create mosque'**
  String get createMosqueSubmit;

  /// No description provided for @reactivateMosque.
  ///
  /// In en, this message translates to:
  /// **'Reactivate mosque'**
  String get reactivateMosque;

  /// No description provided for @deactivateMosque.
  ///
  /// In en, this message translates to:
  /// **'Deactivate mosque'**
  String get deactivateMosque;

  /// No description provided for @mosqueReactivated.
  ///
  /// In en, this message translates to:
  /// **'Mosque reactivated'**
  String get mosqueReactivated;

  /// No description provided for @fieldMedicalNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Medical notes (optional)'**
  String get fieldMedicalNotesOptional;

  /// No description provided for @fieldMemorizedJuzOptional.
  ///
  /// In en, this message translates to:
  /// **'Memorized juz (optional)'**
  String get fieldMemorizedJuzOptional;

  /// No description provided for @fieldTimezoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Timezone (optional)'**
  String get fieldTimezoneOptional;

  /// No description provided for @editStudentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit student'**
  String get editStudentTitle;

  /// No description provided for @editTeacherTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit teacher'**
  String get editTeacherTitle;

  /// No description provided for @editParentLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit parent link'**
  String get editParentLinkTitle;

  /// No description provided for @editMosqueAdminTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit mosque admin'**
  String get editMosqueAdminTitle;

  /// No description provided for @fieldPermission.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get fieldPermission;

  /// No description provided for @fieldRelationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get fieldRelationship;

  /// No description provided for @fieldBioOptional.
  ///
  /// In en, this message translates to:
  /// **'Bio (optional)'**
  String get fieldBioOptional;

  /// No description provided for @fieldAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get fieldAvailable;

  /// No description provided for @fieldPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get fieldPrimary;

  /// No description provided for @regenerateParentInvite.
  ///
  /// In en, this message translates to:
  /// **'Regenerate parent invite'**
  String get regenerateParentInvite;

  /// No description provided for @parentInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Parent invite code'**
  String get parentInviteCode;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @fieldAudioUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Audio URL (optional)'**
  String get fieldAudioUrlOptional;

  /// No description provided for @fieldExcuseDocumentUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Excuse document URL (optional)'**
  String get fieldExcuseDocumentUrlOptional;

  /// No description provided for @memorizationNumbersInvalid.
  ///
  /// In en, this message translates to:
  /// **'Surah and ayah fields must be numbers'**
  String get memorizationNumbersInvalid;

  /// No description provided for @fieldAbsenceReason.
  ///
  /// In en, this message translates to:
  /// **'Absence reason'**
  String get fieldAbsenceReason;

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get viewProgress;

  /// No description provided for @viewAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get viewAttendance;

  /// No description provided for @viewAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get viewAchievements;

  /// No description provided for @takeCircleRoster.
  ///
  /// In en, this message translates to:
  /// **'Take attendance'**
  String get takeCircleRoster;

  /// No description provided for @statusPresent.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get statusPresent;

  /// No description provided for @statusLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get statusLate;

  /// No description provided for @statusAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get statusAbsent;

  /// No description provided for @statusExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get statusExcused;

  /// No description provided for @statusHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get statusHoliday;

  /// No description provided for @reasonSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get reasonSick;

  /// No description provided for @reasonFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get reasonFamily;

  /// No description provided for @reasonTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get reasonTravel;

  /// No description provided for @reasonPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get reasonPersonal;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @fieldAllChildren.
  ///
  /// In en, this message translates to:
  /// **'All children'**
  String get fieldAllChildren;

  /// No description provided for @travelerName.
  ///
  /// In en, this message translates to:
  /// **'traveler'**
  String get travelerName;

  /// No description provided for @couldNotRegister.
  ///
  /// In en, this message translates to:
  /// **'Could not register'**
  String get couldNotRegister;

  /// No description provided for @couldNotChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Could not change password'**
  String get couldNotChangePassword;

  /// No description provided for @couldNotPreviewInvite.
  ///
  /// In en, this message translates to:
  /// **'Could not preview invite'**
  String get couldNotPreviewInvite;

  /// No description provided for @couldNotJoin.
  ///
  /// In en, this message translates to:
  /// **'Could not join'**
  String get couldNotJoin;

  /// No description provided for @couldNotCreateCircle.
  ///
  /// In en, this message translates to:
  /// **'Could not create circle'**
  String get couldNotCreateCircle;

  /// No description provided for @couldNotCreateMemorization.
  ///
  /// In en, this message translates to:
  /// **'Could not create memorization session'**
  String get couldNotCreateMemorization;

  /// No description provided for @couldNotUpdate.
  ///
  /// In en, this message translates to:
  /// **'Could not update'**
  String get couldNotUpdate;

  /// No description provided for @couldNotRecordAttendance.
  ///
  /// In en, this message translates to:
  /// **'Could not record attendance'**
  String get couldNotRecordAttendance;

  /// No description provided for @couldNotSubmitExcuse.
  ///
  /// In en, this message translates to:
  /// **'Could not submit excuse'**
  String get couldNotSubmitExcuse;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusPlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get statusPlanning;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get statusPaused;

  /// No description provided for @statusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get statusEnded;

  /// No description provided for @statusArchived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get statusArchived;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get statusPartial;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusWaived.
  ///
  /// In en, this message translates to:
  /// **'Waived'**
  String get statusWaived;

  /// No description provided for @statusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get statusRefunded;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get statusSent;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @levelMemorization.
  ///
  /// In en, this message translates to:
  /// **'Memorization'**
  String get levelMemorization;

  /// No description provided for @levelIjazah.
  ///
  /// In en, this message translates to:
  /// **'Ijazah'**
  String get levelIjazah;

  /// No description provided for @typeInPerson.
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get typeInPerson;

  /// No description provided for @typeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get typeOnline;

  /// No description provided for @typeHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get typeHybrid;

  /// No description provided for @gradeExcellent.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get gradeExcellent;

  /// No description provided for @gradeVeryGood.
  ///
  /// In en, this message translates to:
  /// **'Very good'**
  String get gradeVeryGood;

  /// No description provided for @gradeGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get gradeGood;

  /// No description provided for @gradeAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Acceptable'**
  String get gradeAcceptable;

  /// No description provided for @gradeFair.
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get gradeFair;

  /// No description provided for @gradePoor.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get gradePoor;

  /// No description provided for @methodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// No description provided for @methodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get methodBankTransfer;

  /// No description provided for @methodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get methodCard;

  /// No description provided for @methodOnline.
  ///
  /// In en, this message translates to:
  /// **'Online payment'**
  String get methodOnline;

  /// No description provided for @methodOther.
  ///
  /// In en, this message translates to:
  /// **'Other payment'**
  String get methodOther;

  /// No description provided for @cycleMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get cycleMonthly;

  /// No description provided for @cycleQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get cycleQuarterly;

  /// No description provided for @cycleSemester.
  ///
  /// In en, this message translates to:
  /// **'Semester'**
  String get cycleSemester;

  /// No description provided for @cycleAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get cycleAnnual;

  /// No description provided for @cycleOneTime.
  ///
  /// In en, this message translates to:
  /// **'One time'**
  String get cycleOneTime;

  /// No description provided for @permissionFullAccess.
  ///
  /// In en, this message translates to:
  /// **'Full access'**
  String get permissionFullAccess;

  /// No description provided for @permissionManageTeachers.
  ///
  /// In en, this message translates to:
  /// **'Manage teachers'**
  String get permissionManageTeachers;

  /// No description provided for @permissionManageStudents.
  ///
  /// In en, this message translates to:
  /// **'Manage students'**
  String get permissionManageStudents;

  /// No description provided for @permissionManageCircles.
  ///
  /// In en, this message translates to:
  /// **'Manage circles'**
  String get permissionManageCircles;

  /// No description provided for @permissionManagePayments.
  ///
  /// In en, this message translates to:
  /// **'Manage payments'**
  String get permissionManagePayments;

  /// No description provided for @permissionViewReports.
  ///
  /// In en, this message translates to:
  /// **'View reports'**
  String get permissionViewReports;

  /// No description provided for @reportAttendanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Attendance summary'**
  String get reportAttendanceSummary;

  /// No description provided for @reportFinancial.
  ///
  /// In en, this message translates to:
  /// **'Financial'**
  String get reportFinancial;

  /// No description provided for @reportStudentProgress.
  ///
  /// In en, this message translates to:
  /// **'Student progress'**
  String get reportStudentProgress;

  /// No description provided for @reportTeacherPerformance.
  ///
  /// In en, this message translates to:
  /// **'Teacher performance'**
  String get reportTeacherPerformance;

  /// No description provided for @reportEnrollment.
  ///
  /// In en, this message translates to:
  /// **'Enrollment'**
  String get reportEnrollment;

  /// No description provided for @achievementAttendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get achievementAttendance;

  /// No description provided for @achievementMemorization.
  ///
  /// In en, this message translates to:
  /// **'Memorization milestone'**
  String get achievementMemorization;

  /// No description provided for @achievementRecitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get achievementRecitation;

  /// No description provided for @achievementCompetition.
  ///
  /// In en, this message translates to:
  /// **'Competition'**
  String get achievementCompetition;

  /// No description provided for @achievementMilestone.
  ///
  /// In en, this message translates to:
  /// **'Milestone'**
  String get achievementMilestone;

  /// No description provided for @channelInApp.
  ///
  /// In en, this message translates to:
  /// **'In app'**
  String get channelInApp;

  /// No description provided for @channelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get channelEmail;

  /// No description provided for @channelSms.
  ///
  /// In en, this message translates to:
  /// **'SMS'**
  String get channelSms;

  /// No description provided for @channelPush.
  ///
  /// In en, this message translates to:
  /// **'Push'**
  String get channelPush;

  /// No description provided for @fieldFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get fieldFilters;

  /// No description provided for @fieldFiltersHint.
  ///
  /// In en, this message translates to:
  /// **'Optional JSON filters'**
  String get fieldFiltersHint;

  /// No description provided for @fieldTargetSurah.
  ///
  /// In en, this message translates to:
  /// **'Target surah (optional)'**
  String get fieldTargetSurah;

  /// No description provided for @fieldTargetJuz.
  ///
  /// In en, this message translates to:
  /// **'Target juz (optional)'**
  String get fieldTargetJuz;

  /// No description provided for @invalidDate.
  ///
  /// In en, this message translates to:
  /// **'Enter a date as YYYY-MM-DD'**
  String get invalidDate;

  /// No description provided for @invalidTime.
  ///
  /// In en, this message translates to:
  /// **'Enter a time as HH:mm'**
  String get invalidTime;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @fieldGenderOptional.
  ///
  /// In en, this message translates to:
  /// **'Gender (optional)'**
  String get fieldGenderOptional;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @fieldDateOfBirthOptional.
  ///
  /// In en, this message translates to:
  /// **'Date of birth (optional)'**
  String get fieldDateOfBirthOptional;

  /// No description provided for @couldNotMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Could not mark as read'**
  String get couldNotMarkRead;

  /// No description provided for @onboardingPendingMosque.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval from {mosque}'**
  String onboardingPendingMosque(String mosque);

  /// No description provided for @juzTitle.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}'**
  String juzTitle(String number);

  /// No description provided for @fieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get fieldCountry;

  /// No description provided for @countryName.
  ///
  /// In en, this message translates to:
  /// **'{code, select, AD{Andorra} AE{United Arab Emirates} AF{Afghanistan} AG{Antigua & Barbuda} AI{Anguilla} AL{Albania} AM{Armenia} AO{Angola} AQ{Antarctica} AR{Argentina} AS{American Samoa} AT{Austria} AU{Australia} AW{Aruba} AX{Åland Islands} AZ{Azerbaijan} BA{Bosnia & Herzegovina} BB{Barbados} BD{Bangladesh} BE{Belgium} BF{Burkina Faso} BG{Bulgaria} BH{Bahrain} BI{Burundi} BJ{Benin} BL{St. Barthélemy} BM{Bermuda} BN{Brunei} BO{Bolivia} BQ{Caribbean Netherlands} BR{Brazil} BS{Bahamas} BT{Bhutan} BV{Bouvet Island} BW{Botswana} BY{Belarus} BZ{Belize} CA{Canada} CC{Cocos (Keeling) Islands} CD{Congo - Kinshasa} CF{Central African Republic} CG{Congo - Brazzaville} CH{Switzerland} CI{Côte d’Ivoire} CK{Cook Islands} CL{Chile} CM{Cameroon} CN{China} CO{Colombia} CR{Costa Rica} CU{Cuba} CV{Cape Verde} CW{Curaçao} CX{Christmas Island} CY{Cyprus} CZ{Czechia} DE{Germany} DJ{Djibouti} DK{Denmark} DM{Dominica} DO{Dominican Republic} DZ{Algeria} EC{Ecuador} EE{Estonia} EG{Egypt} EH{Western Sahara} ER{Eritrea} ES{Spain} ET{Ethiopia} FI{Finland} FJ{Fiji} FK{Falkland Islands} FM{Micronesia} FO{Faroe Islands} FR{France} GA{Gabon} GB{United Kingdom} GD{Grenada} GE{Georgia} GF{French Guiana} GG{Guernsey} GH{Ghana} GI{Gibraltar} GL{Greenland} GM{Gambia} GN{Guinea} GP{Guadeloupe} GQ{Equatorial Guinea} GR{Greece} GS{South Georgia & South Sandwich Islands} GT{Guatemala} GU{Guam} GW{Guinea-Bissau} GY{Guyana} HK{Hong Kong SAR China} HM{Heard & McDonald Islands} HN{Honduras} HR{Croatia} HT{Haiti} HU{Hungary} ID{Indonesia} IE{Ireland} IL{Israel} IM{Isle of Man} IN{India} IO{British Indian Ocean Territory} IQ{Iraq} IR{Iran} IS{Iceland} IT{Italy} JE{Jersey} JM{Jamaica} JO{Jordan} JP{Japan} KE{Kenya} KG{Kyrgyzstan} KH{Cambodia} KI{Kiribati} KM{Comoros} KN{St. Kitts & Nevis} KP{North Korea} KR{South Korea} KW{Kuwait} KY{Cayman Islands} KZ{Kazakhstan} LA{Laos} LB{Lebanon} LC{St. Lucia} LI{Liechtenstein} LK{Sri Lanka} LR{Liberia} LS{Lesotho} LT{Lithuania} LU{Luxembourg} LV{Latvia} LY{Libya} MA{Morocco} MC{Monaco} MD{Moldova} ME{Montenegro} MF{St. Martin} MG{Madagascar} MH{Marshall Islands} MK{North Macedonia} ML{Mali} MM{Myanmar (Burma)} MN{Mongolia} MO{Macao SAR China} MP{Northern Mariana Islands} MQ{Martinique} MR{Mauritania} MS{Montserrat} MT{Malta} MU{Mauritius} MV{Maldives} MW{Malawi} MX{Mexico} MY{Malaysia} MZ{Mozambique} NA{Namibia} NC{New Caledonia} NE{Niger} NF{Norfolk Island} NG{Nigeria} NI{Nicaragua} NL{Netherlands} NO{Norway} NP{Nepal} NR{Nauru} NU{Niue} NZ{New Zealand} OM{Oman} PA{Panama} PE{Peru} PF{French Polynesia} PG{Papua New Guinea} PH{Philippines} PK{Pakistan} PL{Poland} PM{St. Pierre & Miquelon} PN{Pitcairn Islands} PR{Puerto Rico} PS{Palestinian Territories} PT{Portugal} PW{Palau} PY{Paraguay} QA{Qatar} RE{Réunion} RO{Romania} RS{Serbia} RU{Russia} RW{Rwanda} SA{Saudi Arabia} SB{Solomon Islands} SC{Seychelles} SD{Sudan} SE{Sweden} SG{Singapore} SH{St. Helena} SI{Slovenia} SJ{Svalbard & Jan Mayen} SK{Slovakia} SL{Sierra Leone} SM{San Marino} SN{Senegal} SO{Somalia} SR{Suriname} SS{South Sudan} ST{São Tomé & Príncipe} SV{El Salvador} SX{Sint Maarten} SY{Syria} SZ{Eswatini} TC{Turks & Caicos Islands} TD{Chad} TF{French Southern Territories} TG{Togo} TH{Thailand} TJ{Tajikistan} TK{Tokelau} TL{Timor-Leste} TM{Turkmenistan} TN{Tunisia} TO{Tonga} TR{Türkiye} TT{Trinidad & Tobago} TV{Tuvalu} TW{Taiwan} TZ{Tanzania} UA{Ukraine} UG{Uganda} UM{U.S. Outlying Islands} US{United States} UY{Uruguay} UZ{Uzbekistan} VA{Vatican City} VC{St. Vincent & Grenadines} VE{Venezuela} VG{British Virgin Islands} VI{U.S. Virgin Islands} VN{Vietnam} VU{Vanuatu} WF{Wallis & Futuna} WS{Samoa} YE{Yemen} YT{Mayotte} ZA{South Africa} ZM{Zambia} ZW{Zimbabwe} other{{code}}}'**
  String countryName(String code);

  /// No description provided for @onboardingInvitePrefill.
  ///
  /// In en, this message translates to:
  /// **'Invite code from your link'**
  String get onboardingInvitePrefill;

  /// No description provided for @adminStatStudents.
  ///
  /// In en, this message translates to:
  /// **'Students'**
  String get adminStatStudents;

  /// No description provided for @adminStatCircles.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get adminStatCircles;

  /// No description provided for @adminStatPendingEnrollments.
  ///
  /// In en, this message translates to:
  /// **'Pending enrollments'**
  String get adminStatPendingEnrollments;

  /// No description provided for @adminStatOverduePayments.
  ///
  /// In en, this message translates to:
  /// **'Overdue payments'**
  String get adminStatOverduePayments;

  /// No description provided for @surahTitle.
  ///
  /// In en, this message translates to:
  /// **'Surah {number}'**
  String surahTitle(String number);

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start your path with Darb'**
  String get registerSubtitle;

  /// No description provided for @pasteInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Paste code'**
  String get pasteInviteCode;

  /// No description provided for @changePasswordLead.
  ///
  /// In en, this message translates to:
  /// **'Choose a new password for this account.'**
  String get changePasswordLead;

  /// No description provided for @onboardingHaveCode.
  ///
  /// In en, this message translates to:
  /// **'I have a code'**
  String get onboardingHaveCode;

  /// No description provided for @onboardingFindMosque.
  ///
  /// In en, this message translates to:
  /// **'Find a mosque'**
  String get onboardingFindMosque;

  /// No description provided for @onboardingPendingNext.
  ///
  /// In en, this message translates to:
  /// **'A mosque admin will review your request. You can cancel it while you wait.'**
  String get onboardingPendingNext;

  /// No description provided for @onboardingPendingStatus.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get onboardingPendingStatus;

  /// No description provided for @onboardingSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Try another name, city, or country.'**
  String get onboardingSearchEmpty;

  /// No description provided for @haveAccountCta.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get haveAccountCta;

  /// No description provided for @clearAction.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearAction;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get chooseTime;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noResults;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get codeCopied;

  /// No description provided for @sectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get sectionDetails;

  /// No description provided for @sectionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get sectionSchedule;

  /// No description provided for @sectionOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional details'**
  String get sectionOptional;

  /// No description provided for @sectionActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get sectionActions;

  /// No description provided for @sectionIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get sectionIdentity;

  /// No description provided for @sectionPlace.
  ///
  /// In en, this message translates to:
  /// **'Place and limits'**
  String get sectionPlace;

  /// No description provided for @sectionLocation.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get sectionLocation;

  /// No description provided for @sectionWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get sectionWhen;

  /// No description provided for @sectionHow.
  ///
  /// In en, this message translates to:
  /// **'How'**
  String get sectionHow;

  /// No description provided for @sectionMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get sectionMessage;

  /// No description provided for @sectionReportKind.
  ///
  /// In en, this message translates to:
  /// **'Report type'**
  String get sectionReportKind;

  /// No description provided for @searchUsersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching users'**
  String get searchUsersEmpty;

  /// No description provided for @daySunShort.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySunShort;

  /// No description provided for @dayMonShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMonShort;

  /// No description provided for @dayTueShort.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTueShort;

  /// No description provided for @dayWedShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWedShort;

  /// No description provided for @dayThuShort.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThuShort;

  /// No description provided for @dayFriShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFriShort;

  /// No description provided for @daySatShort.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySatShort;

  /// No description provided for @moreGroupLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get moreGroupLearning;

  /// No description provided for @moreGroupPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get moreGroupPeople;

  /// No description provided for @moreGroupManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get moreGroupManagement;

  /// No description provided for @moreGroupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get moreGroupAccount;

  /// No description provided for @homeAllAreas.
  ///
  /// In en, this message translates to:
  /// **'Everything else'**
  String get homeAllAreas;

  /// No description provided for @homeGreetingLead.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum'**
  String get homeGreetingLead;

  /// No description provided for @homeOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get homeOpenProfile;

  /// No description provided for @homeTakeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Take attendance'**
  String get homeTakeAttendance;

  /// No description provided for @homeGoalsFor.
  ///
  /// In en, this message translates to:
  /// **'Goals for {name}'**
  String homeGoalsFor(String name);

  /// No description provided for @languageNameEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageNameEnglish;

  /// No description provided for @languageNameArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageNameArabic;

  /// No description provided for @languageNameGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageNameGerman;

  /// No description provided for @languageSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get languageSelected;

  /// No description provided for @adminEmptyJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'No join requests waiting'**
  String get adminEmptyJoinRequests;

  /// No description provided for @adminStuckPendingEnrollment.
  ///
  /// In en, this message translates to:
  /// **'Enrollment waiting'**
  String get adminStuckPendingEnrollment;

  /// No description provided for @chatEmpty.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get chatEmpty;

  /// No description provided for @chatEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Write the first note for this circle.'**
  String get chatEmptyHint;

  /// No description provided for @chatComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get chatComposerHint;

  /// No description provided for @chatYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get chatYou;

  /// No description provided for @statusRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get statusRead;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// No description provided for @statusWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get statusWithdrawn;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown status'**
  String get statusUnknown;

  /// No description provided for @fieldOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get fieldOther;

  /// No description provided for @ayahRange.
  ///
  /// In en, this message translates to:
  /// **'Ayah {range}'**
  String ayahRange(String range);

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get fieldGrade;

  /// No description provided for @fieldTajweedScore.
  ///
  /// In en, this message translates to:
  /// **'Tajweed score'**
  String get fieldTajweedScore;

  /// No description provided for @fieldTeacherNotes.
  ///
  /// In en, this message translates to:
  /// **'Teacher notes'**
  String get fieldTeacherNotes;

  /// No description provided for @fieldScheduledStart.
  ///
  /// In en, this message translates to:
  /// **'Scheduled start'**
  String get fieldScheduledStart;

  /// No description provided for @fieldActualCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Actual check-in'**
  String get fieldActualCheckIn;

  /// No description provided for @fieldMinutesLate.
  ///
  /// In en, this message translates to:
  /// **'Minutes late'**
  String get fieldMinutesLate;

  /// No description provided for @fieldCapacity.
  ///
  /// In en, this message translates to:
  /// **'Capacity'**
  String get fieldCapacity;

  /// No description provided for @fieldStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get fieldStartTime;

  /// No description provided for @fieldEndTime.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get fieldEndTime;

  /// No description provided for @fieldDaysOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Days of week'**
  String get fieldDaysOfWeek;

  /// No description provided for @fieldRoomOrLink.
  ///
  /// In en, this message translates to:
  /// **'Room or link'**
  String get fieldRoomOrLink;

  /// No description provided for @fieldPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get fieldPhone;

  /// No description provided for @fieldNationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get fieldNationalId;

  /// No description provided for @fieldSpecialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get fieldSpecialization;

  /// No description provided for @fieldMedicalNotes.
  ///
  /// In en, this message translates to:
  /// **'Medical notes'**
  String get fieldMedicalNotes;

  /// No description provided for @fieldMemorizedJuz.
  ///
  /// In en, this message translates to:
  /// **'Memorized juz'**
  String get fieldMemorizedJuz;

  /// No description provided for @fieldTimezone.
  ///
  /// In en, this message translates to:
  /// **'Timezone'**
  String get fieldTimezone;

  /// No description provided for @fieldBio.
  ///
  /// In en, this message translates to:
  /// **'Bio'**
  String get fieldBio;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// No description provided for @fieldAudioUrl.
  ///
  /// In en, this message translates to:
  /// **'Audio URL'**
  String get fieldAudioUrl;

  /// No description provided for @fieldGender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get fieldGender;

  /// No description provided for @fieldDateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get fieldDateOfBirth;

  /// No description provided for @fieldChannel.
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get fieldChannel;

  /// No description provided for @fieldContent.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get fieldContent;

  /// No description provided for @fieldCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get fieldCreatedAt;

  /// No description provided for @fieldUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get fieldUpdatedAt;

  /// No description provided for @fieldUserName.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get fieldUserName;

  /// No description provided for @fieldParentName.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get fieldParentName;

  /// No description provided for @fieldBody.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get fieldBody;

  /// No description provided for @fieldSenderName.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fieldSenderName;

  /// No description provided for @fieldReceiverName.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get fieldReceiverName;

  /// No description provided for @fieldActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get fieldActive;

  /// No description provided for @fieldLastLogin.
  ///
  /// In en, this message translates to:
  /// **'Last login'**
  String get fieldLastLogin;

  /// No description provided for @fieldYearsExperience.
  ///
  /// In en, this message translates to:
  /// **'Years of experience'**
  String get fieldYearsExperience;

  /// No description provided for @fieldIjazahChain.
  ///
  /// In en, this message translates to:
  /// **'Ijazah chain'**
  String get fieldIjazahChain;

  /// No description provided for @fieldJoinedAt.
  ///
  /// In en, this message translates to:
  /// **'Joined'**
  String get fieldJoinedAt;

  /// No description provided for @fieldTotalAbsences.
  ///
  /// In en, this message translates to:
  /// **'Total absences'**
  String get fieldTotalAbsences;

  /// No description provided for @fieldTotalLateArrivals.
  ///
  /// In en, this message translates to:
  /// **'Total late arrivals'**
  String get fieldTotalLateArrivals;

  /// No description provided for @fieldEnrolledAt.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get fieldEnrolledAt;

  /// No description provided for @fieldDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get fieldDiscount;

  /// No description provided for @fieldPaidDate.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get fieldPaidDate;

  /// No description provided for @fieldReceiptUrl.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get fieldReceiptUrl;

  /// No description provided for @fieldGeneratedAt.
  ///
  /// In en, this message translates to:
  /// **'Generated'**
  String get fieldGeneratedAt;

  /// No description provided for @fieldFileUrl.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fieldFileUrl;

  /// No description provided for @fieldReceivesNotifications.
  ///
  /// In en, this message translates to:
  /// **'Receives notifications'**
  String get fieldReceivesNotifications;

  /// No description provided for @fieldSentAt.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get fieldSentAt;

  /// No description provided for @fieldDeliveredAt.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get fieldDeliveredAt;

  /// No description provided for @fieldMetadata.
  ///
  /// In en, this message translates to:
  /// **'Extra details'**
  String get fieldMetadata;

  /// No description provided for @fieldPrimaryAdmin.
  ///
  /// In en, this message translates to:
  /// **'Primary admin'**
  String get fieldPrimaryAdmin;

  /// No description provided for @fieldAssignedAt.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get fieldAssignedAt;

  /// No description provided for @fieldPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get fieldPostalCode;

  /// No description provided for @fieldStreet.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get fieldStreet;

  /// No description provided for @fieldHouseNumber.
  ///
  /// In en, this message translates to:
  /// **'House number'**
  String get fieldHouseNumber;

  /// No description provided for @fieldLogoUrl.
  ///
  /// In en, this message translates to:
  /// **'Logo'**
  String get fieldLogoUrl;

  /// No description provided for @fieldSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get fieldSettings;

  /// No description provided for @fieldReviewedAt.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get fieldReviewedAt;

  /// No description provided for @fieldLateThreshold.
  ///
  /// In en, this message translates to:
  /// **'Late threshold (minutes)'**
  String get fieldLateThreshold;

  /// No description provided for @fieldMonthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Monthly fee'**
  String get fieldMonthlyFee;

  /// No description provided for @fieldParentNotified.
  ///
  /// In en, this message translates to:
  /// **'Parent notified'**
  String get fieldParentNotified;

  /// No description provided for @fieldExcuseDocumentUrl.
  ///
  /// In en, this message translates to:
  /// **'Excuse document'**
  String get fieldExcuseDocumentUrl;

  /// No description provided for @fieldBadgeUrl.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get fieldBadgeUrl;

  /// No description provided for @fieldAwardedDate.
  ///
  /// In en, this message translates to:
  /// **'Awarded'**
  String get fieldAwardedDate;

  /// No description provided for @fieldCompletedDate.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get fieldCompletedDate;

  /// No description provided for @fieldEnrolledDate.
  ///
  /// In en, this message translates to:
  /// **'Enrolled'**
  String get fieldEnrolledDate;

  /// No description provided for @fieldWithdrawnDate.
  ///
  /// In en, this message translates to:
  /// **'Withdrawn'**
  String get fieldWithdrawnDate;

  /// No description provided for @fieldTargetSurahDetail.
  ///
  /// In en, this message translates to:
  /// **'Target surah'**
  String get fieldTargetSurahDetail;

  /// No description provided for @fieldTargetJuzDetail.
  ///
  /// In en, this message translates to:
  /// **'Target juz'**
  String get fieldTargetJuzDetail;

  /// No description provided for @fieldAvatarUrl.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get fieldAvatarUrl;

  /// No description provided for @fieldSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get fieldSummary;

  /// No description provided for @fieldKind.
  ///
  /// In en, this message translates to:
  /// **'Kind'**
  String get fieldKind;

  /// No description provided for @fieldReadAt.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get fieldReadAt;

  /// No description provided for @fieldDensityScore.
  ///
  /// In en, this message translates to:
  /// **'Density score'**
  String get fieldDensityScore;

  /// No description provided for @fieldRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get fieldRecordedBy;

  /// No description provided for @fieldAwardedBy.
  ///
  /// In en, this message translates to:
  /// **'Awarded by'**
  String get fieldAwardedBy;

  /// No description provided for @fieldAssignedBy.
  ///
  /// In en, this message translates to:
  /// **'Assigned by'**
  String get fieldAssignedBy;

  /// No description provided for @fieldApprovedBy.
  ///
  /// In en, this message translates to:
  /// **'Approved by'**
  String get fieldApprovedBy;

  /// No description provided for @fieldGeneratedBy.
  ///
  /// In en, this message translates to:
  /// **'Generated by'**
  String get fieldGeneratedBy;

  /// No description provided for @fieldSetBy.
  ///
  /// In en, this message translates to:
  /// **'Set by'**
  String get fieldSetBy;

  /// No description provided for @valueYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get valueYes;

  /// No description provided for @valueNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get valueNo;

  /// No description provided for @relationshipFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationshipFather;

  /// No description provided for @relationshipMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationshipMother;

  /// No description provided for @relationshipGuardian.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get relationshipGuardian;

  /// No description provided for @relationshipOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relationshipOther;

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @chatChooseReceiver.
  ///
  /// In en, this message translates to:
  /// **'Choose who receives this message'**
  String get chatChooseReceiver;

  /// No description provided for @notificationUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notificationUnread;

  /// No description provided for @juzPathLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} of 30 juz'**
  String juzPathLabel(int count);

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this record?'**
  String get deleteConfirmTitle;

  /// No description provided for @deactivateMosqueTitle.
  ///
  /// In en, this message translates to:
  /// **'Deactivate this mosque?'**
  String get deactivateMosqueTitle;

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No goals yet'**
  String get goalsEmpty;

  /// No description provided for @goalsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Goals you set for this student will appear here.'**
  String get goalsEmptyHint;

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverview;

  /// No description provided for @adminJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get adminJoinRequests;

  /// No description provided for @adminNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get adminNeedsAttention;

  /// No description provided for @rosterPresentCount.
  ///
  /// In en, this message translates to:
  /// **'{present} of {total} present'**
  String rosterPresentCount(int present, int total);

  /// No description provided for @rosterEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No students in this circle'**
  String get rosterEmptyTitle;

  /// No description provided for @rosterEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'When students are enrolled, you can mark attendance here.'**
  String get rosterEmptyHint;

  /// No description provided for @rosterNoCircleTitle.
  ///
  /// In en, this message translates to:
  /// **'No circle to take attendance'**
  String get rosterNoCircleTitle;

  /// No description provided for @rosterNoCircleHint.
  ///
  /// In en, this message translates to:
  /// **'Create a circle first, or choose another mosque.'**
  String get rosterNoCircleHint;

  /// No description provided for @rosterStatusSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, {status}'**
  String rosterStatusSemantics(String name, String status);

  /// No description provided for @sectionWho.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get sectionWho;

  /// No description provided for @sectionPassage.
  ///
  /// In en, this message translates to:
  /// **'Passage'**
  String get sectionPassage;

  /// No description provided for @excuseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us why this session was missed.'**
  String get excuseSubtitle;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String stepOf(int current, int total);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
