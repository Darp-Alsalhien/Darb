// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'درب';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لمتابعة طريقك';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get logoutButton => 'تسجيل الخروج';

  @override
  String homeGreeting(String name) {
    return 'السلام عليكم، $name';
  }

  @override
  String get homeStub => 'يبدأ طريقك المسائي من هنا.';

  @override
  String get homePathHint => 'يبدأ طريقك من هنا.';

  @override
  String get homeShortcuts => 'مساحة عملك';

  @override
  String get loginFailed => 'تعذّر تسجيل الدخول. تحقق من البريد وكلمة المرور.';

  @override
  String get fieldRequired => 'مطلوب';

  @override
  String get invalidEmail => 'أدخل بريدًا صالحًا';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMore => 'المزيد';

  @override
  String get navAdmin => 'الإدارة';

  @override
  String get navMosques => 'المساجد';

  @override
  String get navMosqueAdmins => 'مديرو المساجد';

  @override
  String get navTeachers => 'المعلمون';

  @override
  String get navStudents => 'الطلاب';

  @override
  String get navParentStudents => 'روابط الأولياء';

  @override
  String get navCircles => 'الحلقات';

  @override
  String get navEnrollments => 'التسجيلات';

  @override
  String get navAttendance => 'الحضور';

  @override
  String get navAchievements => 'الإنجازات';

  @override
  String get navMessages => 'الرسائل';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navPayments => 'المدفوعات';

  @override
  String get navReports => 'التقارير';

  @override
  String get navProgress => 'التقدم';

  @override
  String get navProfile => 'الملف';

  @override
  String get forbiddenTitle => 'غير مسموح';

  @override
  String get forbiddenBody => 'دورك لا يسمح بفتح هذه المنطقة.';

  @override
  String get backHome => 'العودة للرئيسية';

  @override
  String get refresh => 'تحديث';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get loadFailed => 'تعذّر التحميل';

  @override
  String get emptyList => 'لا يوجد شيء بعد';

  @override
  String get emptyListHint => 'عند توفر بيانات لمسجدك ستظهر هنا.';

  @override
  String get detailsTitle => 'التفاصيل';

  @override
  String get fabCreateTooltip => 'إنشاء جديد';

  @override
  String get createMemorizationTitle => 'جلسة حفظ جديدة';

  @override
  String get createMemorizationSubmit => 'حفظ الجلسة';

  @override
  String get createMemorizationSuccess => 'تم تسجيل الجلسة';

  @override
  String get createAttendanceTitle => 'تسجيل الحضور';

  @override
  String get createAttendanceSubmit => 'حفظ الحضور';

  @override
  String get createAttendanceSuccess => 'تم تسجيل الحضور';

  @override
  String get submitExcuseTitle => 'تقديم عذر';

  @override
  String get submitExcuseSubmit => 'تقديم العذر';

  @override
  String get submitExcuseSuccess => 'تم تقديم العذر';

  @override
  String get submitExcuseLink => 'تقديم عذر';

  @override
  String get createCircleTitle => 'حلقة جديدة';

  @override
  String get createCircleSubmit => 'إنشاء الحلقة';

  @override
  String get createCircleSuccess => 'تم إنشاء الحلقة';

  @override
  String get joinMosqueTitle => 'الانضمام لمسجد';

  @override
  String get joinMosqueSubtitle => 'أدخل رمز الدعوة';

  @override
  String get joinMosqueHint => 'اختر دورك وانضم بالرمز من مسجدك.';

  @override
  String get joinMosqueInviteCode => 'رمز الدعوة';

  @override
  String get joinMosqueInviteRequired => 'رمز الدعوة مطلوب';

  @override
  String get joinMosqueSubmit => 'انضمام';

  @override
  String get joinMosquePreview => 'تحقق من الدعوة';

  @override
  String get joinMosqueSuccess => 'تم الانضمام بنجاح';

  @override
  String get editMemorizationTitle => 'تعديل الجلسة';

  @override
  String get editMemorizationSubmit => 'حفظ التغييرات';

  @override
  String get editMemorizationSuccess => 'تم تحديث الجلسة';

  @override
  String get editAttendanceTitle => 'تعديل الحضور';

  @override
  String get editAttendanceSubmit => 'حفظ التغييرات';

  @override
  String get editAttendanceSuccess => 'تم تحديث الحضور';

  @override
  String get editLink => 'تعديل';

  @override
  String get joinMosqueCta => 'انضم إلى مسجد';

  @override
  String get joinMosqueCtaHint =>
      'لست منسوبًا إلى مسجد بعد. أدخل رمز دعوة للانضمام.';

  @override
  String get joinRoleStudent => 'طالب';

  @override
  String get joinRoleTeacher => 'معلم';

  @override
  String get joinRoleParent => 'ولي أمر';

  @override
  String get fieldMosqueId => 'معرّف المسجد';

  @override
  String get fieldTeacherId => 'المعلم';

  @override
  String get fieldTeacher => 'المعلم';

  @override
  String get fieldStudentId => 'معرّف الطالب';

  @override
  String get fieldCircleId => 'معرّف الحلقة';

  @override
  String get fieldEnrollmentId => 'التسجيل';

  @override
  String get fieldEnrollment => 'التسجيل';

  @override
  String get fieldSessionDate => 'تاريخ الجلسة';

  @override
  String get fieldSessionDateInvalid => 'استخدم YYYY-MM-DD';

  @override
  String get fieldSurahNumber => 'رقم السورة';

  @override
  String get fieldAyahFrom => 'من الآية';

  @override
  String get fieldAyahTo => 'إلى الآية';

  @override
  String get fieldGradeOptional => 'التقدير (اختياري)';

  @override
  String get fieldTajweedOptional => 'درجة التجويد (اختياري)';

  @override
  String get fieldTeacherNotesOptional => 'ملاحظات المعلم (اختياري)';

  @override
  String get fieldStatus => 'الحالة';

  @override
  String get fieldScheduledStartOptional => 'البدء المجدول (اختياري)';

  @override
  String get fieldActualCheckInOptional => 'وقت الحضور الفعلي (اختياري)';

  @override
  String get fieldMinutesLateOptional => 'دقائق التأخر (اختياري)';

  @override
  String get fieldAbsenceReasonOptional => 'سبب الغياب (اختياري)';

  @override
  String get createAttendanceSubtitle => 'حالة جلسة الحلقة لتسجيل طالب';

  @override
  String get fieldCircleName => 'اسم الحلقة';

  @override
  String get fieldCircleLevel => 'المستوى';

  @override
  String get fieldCircleType => 'النوع';

  @override
  String get fieldCircleStatusOptional => 'الحالة (اختياري)';

  @override
  String get fieldCapacityOptional => 'السعة (اختياري)';

  @override
  String get fieldStartTimeOptional => 'وقت البدء (اختياري)';

  @override
  String get fieldEndTimeOptional => 'وقت الانتهاء (اختياري)';

  @override
  String get fieldDaysOfWeekOptional => 'أيام الأسبوع (اختياري)';

  @override
  String get fieldRoomOrLinkOptional => 'القاعة أو الرابط (اختياري)';

  @override
  String get fieldLateThresholdOptional => 'حد التأخر بالدقائق (اختياري)';

  @override
  String get fieldMonthlyFeeOptional => 'الرسوم الشهرية (اختياري)';

  @override
  String get fieldNone => 'بدون';

  @override
  String get pickerHint => 'اختر';

  @override
  String get fieldChild => 'الابن';

  @override
  String get fieldMosque => 'المسجد';

  @override
  String get fieldStudent => 'الطالب';

  @override
  String get fieldCircle => 'الحلقة';

  @override
  String get fieldReceiver => 'المستلم';

  @override
  String get fieldMessage => 'الرسالة';

  @override
  String get fieldFullName => 'الاسم الكامل';

  @override
  String get fieldPhoneOptional => 'الهاتف (اختياري)';

  @override
  String get fieldRole => 'الدور';

  @override
  String get fieldSearch => 'بحث';

  @override
  String get fieldSearchUsers => 'بحث المستخدمين';

  @override
  String get fieldUser => 'المستخدم';

  @override
  String get fieldMosqueName => 'اسم المسجد';

  @override
  String get fieldCity => 'المدينة';

  @override
  String get fieldState => 'المنطقة';

  @override
  String get fieldAmount => 'المبلغ';

  @override
  String get fieldDueDate => 'تاريخ الاستحقاق';

  @override
  String get fieldAmountPaid => 'المبلغ المدفوع';

  @override
  String get fieldNotesOptional => 'ملاحظات (اختياري)';

  @override
  String get fieldTitle => 'العنوان';

  @override
  String get fieldDescriptionOptional => 'الوصف (اختياري)';

  @override
  String get fieldGoalTitle => 'عنوان الهدف';

  @override
  String get fieldNationalIdOptional => 'رقم الهوية (اختياري)';

  @override
  String get fieldSpecializationOptional => 'التخصص (اختياري)';

  @override
  String get fieldCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get fieldNewPassword => 'كلمة المرور الجديدة';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerSubmit => 'تسجيل';

  @override
  String get registerSuccess => 'تم إنشاء الحساب. سجّل الدخول للمتابعة.';

  @override
  String get registerCta => 'إنشاء حساب';

  @override
  String get onboardingTitle => 'الانضمام لمسجد';

  @override
  String get onboardingSuccess => 'تم حفظ الطلب';

  @override
  String get onboardingPending => 'طلب الانضمام بانتظار موافقة المسجد.';

  @override
  String get onboardingCancelRequest => 'إلغاء الطلب';

  @override
  String get onboardingCreateMosque => 'إنشاء مسجد';

  @override
  String get onboardingJoinExisting => 'الانضمام لمسجد قائم';

  @override
  String get onboardingSearchMosque => 'البحث عن مساجد';

  @override
  String get onboardingRequestJoin => 'طلب الانضمام';

  @override
  String get inviteCodesTitle => 'رموز الدعوة';

  @override
  String get approve => 'موافقة';

  @override
  String get reject => 'رفض';

  @override
  String get circleChatTitle => 'محادثة الحلقة';

  @override
  String get sendMessage => 'إرسال';

  @override
  String get markRead => 'تعليم كمقروء';

  @override
  String get createPaymentTitle => 'دفعة جديدة';

  @override
  String get editPaymentTitle => 'تعديل الدفعة';

  @override
  String get createEnrollmentTitle => 'تسجيل جديد';

  @override
  String get createEnrollmentSubmit => 'تسجيل الطالب';

  @override
  String get awardAchievementTitle => 'منح إنجاز';

  @override
  String get awardAchievementSubmit => 'منح';

  @override
  String get generateReportTitle => 'إنشاء تقرير';

  @override
  String get generateReportSubmit => 'إنشاء';

  @override
  String get goalsTitle => 'الأهداف';

  @override
  String get createGoal => 'إضافة هدف';

  @override
  String get markComplete => 'تعليم كمكتمل';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get changePasswordSubmit => 'تحديث كلمة المرور';

  @override
  String get changePasswordSuccess => 'تم تحديث كلمة المرور';

  @override
  String get profileSaved => 'تم حفظ الملف';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get circleRosterTitle => 'حضور الحلقة';

  @override
  String get createStudentTitle => 'إضافة طالب';

  @override
  String get createTeacherTitle => 'إضافة معلم';

  @override
  String get createParentLinkTitle => 'ربط ولي أمر';

  @override
  String get createMosqueAdminTitle => 'تعيين مدير مسجد';

  @override
  String get searchAction => 'بحث';

  @override
  String get editCircleTitle => 'تعديل الحلقة';

  @override
  String get deleteAction => 'حذف';

  @override
  String get showInviteCodes => 'عرض رموز الدعوة';

  @override
  String get rotateInviteCodes => 'تدوير رموز الدعوة';

  @override
  String get copyAction => 'نسخ';

  @override
  String get roleMosqueAdmin => 'مدير المسجد';

  @override
  String get roleSuperAdmin => 'المشرف العام';

  @override
  String get openCircleChat => 'فتح المحادثة';

  @override
  String get viewGoals => 'الأهداف';

  @override
  String get linkAnotherChild => 'ربط ابن آخر';

  @override
  String get recordOneAttendance => 'تسجيل حضور واحد';

  @override
  String get sendNotificationTitle => 'إرسال إشعار';

  @override
  String get notificationTitleLabel => 'عنوان الإشعار';

  @override
  String get notificationBodyLabel => 'نص الإشعار';

  @override
  String get fieldPaymentMethod => 'طريقة الدفع';

  @override
  String get fieldPaymentCycle => 'دورة الفوترة';

  @override
  String get editMosque => 'تعديل المسجد';

  @override
  String get mosqueSaved => 'تم حفظ المسجد';

  @override
  String get deleteConfirm => 'هل تريد حذف هذا السجل؟';

  @override
  String get auditReasonTitle => 'سبب التدقيق';

  @override
  String get auditReasonHint => 'لماذا تجري هذا التغيير؟';

  @override
  String get auditReasonSubmit => 'متابعة';

  @override
  String get auditReasonRequired => 'أدخل سبب تدقيق لا يقل عن 8 أحرف.';

  @override
  String get inviteCodeAdmin => 'دعوة المشرف';

  @override
  String get inviteCodeTeacher => 'دعوة المعلم';

  @override
  String get inviteCodeStudent => 'دعوة الطالب';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get createMosqueTitle => 'مسجد جديد';

  @override
  String get createMosqueSubmit => 'إنشاء مسجد';

  @override
  String get reactivateMosque => 'إعادة تفعيل المسجد';

  @override
  String get deactivateMosque => 'إيقاف المسجد';

  @override
  String get mosqueReactivated => 'تم إعادة تفعيل المسجد';

  @override
  String get fieldMedicalNotesOptional => 'ملاحظات طبية (اختياري)';

  @override
  String get fieldMemorizedJuzOptional => 'الأجزاء المحفوظة (اختياري)';

  @override
  String get fieldTimezoneOptional => 'المنطقة الزمنية (اختياري)';

  @override
  String get editStudentTitle => 'تعديل الطالب';

  @override
  String get editTeacherTitle => 'تعديل المعلم';

  @override
  String get editParentLinkTitle => 'تعديل ربط ولي الأمر';

  @override
  String get editMosqueAdminTitle => 'تعديل مشرف المسجد';

  @override
  String get fieldPermission => 'الصلاحية';

  @override
  String get fieldRelationship => 'صلة القرابة';

  @override
  String get fieldBioOptional => 'نبذة (اختياري)';

  @override
  String get fieldAvailable => 'متاح';

  @override
  String get fieldPrimary => 'أساسي';

  @override
  String get regenerateParentInvite => 'إعادة إنشاء دعوة ولي الأمر';

  @override
  String get parentInviteCode => 'رمز دعوة ولي الأمر';

  @override
  String get passwordMinLength => 'استخدم 8 أحرف على الأقل';

  @override
  String get fieldAudioUrlOptional => 'رابط الصوت (اختياري)';

  @override
  String get fieldExcuseDocumentUrlOptional => 'رابط مستند العذر (اختياري)';

  @override
  String get memorizationNumbersInvalid =>
      'يجب أن تكون حقول السورة والآيات أرقاماً';

  @override
  String get fieldAbsenceReason => 'سبب الغياب';

  @override
  String get viewProgress => 'التقدم';

  @override
  String get viewAttendance => 'الحضور';

  @override
  String get viewAchievements => 'الإنجازات';

  @override
  String get takeCircleRoster => 'تسجيل الحضور';

  @override
  String get statusPresent => 'حاضر';

  @override
  String get statusLate => 'متأخر';

  @override
  String get statusAbsent => 'غائب';

  @override
  String get statusExcused => 'معذور';

  @override
  String get statusHoliday => 'إجازة';

  @override
  String get reasonSick => 'مرض';

  @override
  String get reasonFamily => 'عائلي';

  @override
  String get reasonTravel => 'سفر';

  @override
  String get reasonPersonal => 'شخصي';

  @override
  String get reasonOther => 'أخرى';

  @override
  String get fieldAllChildren => 'كل الأبناء';

  @override
  String get travelerName => 'مسافر';

  @override
  String get couldNotRegister => 'تعذر إنشاء الحساب';

  @override
  String get couldNotChangePassword => 'تعذر تغيير كلمة المرور';

  @override
  String get couldNotPreviewInvite => 'تعذر التحقق من الدعوة';

  @override
  String get couldNotJoin => 'تعذر الانضمام';

  @override
  String get couldNotCreateCircle => 'تعذر إنشاء الحلقة';

  @override
  String get couldNotCreateMemorization => 'تعذر تسجيل جلسة الحفظ';

  @override
  String get couldNotUpdate => 'تعذر التحديث';

  @override
  String get couldNotRecordAttendance => 'تعذر تسجيل الحضور';

  @override
  String get couldNotSubmitExcuse => 'تعذر إرسال العذر';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusRejected => 'مرفوض';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusPlanning => 'تخطيط';

  @override
  String get statusPaused => 'متوقف';

  @override
  String get statusEnded => 'منتهية';

  @override
  String get statusArchived => 'مؤرشف';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get statusPaid => 'مدفوع';

  @override
  String get statusPartial => 'جزئي';

  @override
  String get statusOverdue => 'متأخر';

  @override
  String get statusWaived => 'معفى';

  @override
  String get statusRefunded => 'مسترد';

  @override
  String get statusSent => 'مرسل';

  @override
  String get levelBeginner => 'مبتدئ';

  @override
  String get levelIntermediate => 'متوسط';

  @override
  String get levelAdvanced => 'متقدم';

  @override
  String get levelMemorization => 'حفظ';

  @override
  String get levelIjazah => 'إجازة';

  @override
  String get typeInPerson => 'حضوري';

  @override
  String get typeOnline => 'عن بعد';

  @override
  String get typeHybrid => 'هجين';

  @override
  String get gradeExcellent => 'ممتاز';

  @override
  String get gradeVeryGood => 'جيد جداً';

  @override
  String get gradeGood => 'جيد';

  @override
  String get gradeAcceptable => 'مقبول';

  @override
  String get gradeFair => 'متوسط';

  @override
  String get gradePoor => 'ضعيف';

  @override
  String get methodCash => 'نقداً';

  @override
  String get methodBankTransfer => 'تحويل بنكي';

  @override
  String get methodCard => 'بطاقة';

  @override
  String get methodOnline => 'دفع إلكتروني';

  @override
  String get methodOther => 'طريقة دفع أخرى';

  @override
  String get cycleMonthly => 'شهري';

  @override
  String get cycleQuarterly => 'ربع سنوي';

  @override
  String get cycleSemester => 'فصلي';

  @override
  String get cycleAnnual => 'سنوي';

  @override
  String get cycleOneTime => 'مرة واحدة';

  @override
  String get permissionFullAccess => 'صلاحية كاملة';

  @override
  String get permissionManageTeachers => 'إدارة المعلمين';

  @override
  String get permissionManageStudents => 'إدارة الطلاب';

  @override
  String get permissionManageCircles => 'إدارة الحلقات';

  @override
  String get permissionManagePayments => 'إدارة المدفوعات';

  @override
  String get permissionViewReports => 'عرض التقارير';

  @override
  String get reportAttendanceSummary => 'ملخص الحضور';

  @override
  String get reportFinancial => 'مالي';

  @override
  String get reportStudentProgress => 'تقدم الطالب';

  @override
  String get reportTeacherPerformance => 'أداء المعلم';

  @override
  String get reportEnrollment => 'التسجيل';

  @override
  String get achievementAttendance => 'الحضور';

  @override
  String get achievementMemorization => 'إنجاز حفظ';

  @override
  String get achievementRecitation => 'التلاوة';

  @override
  String get achievementCompetition => 'المسابقة';

  @override
  String get achievementMilestone => 'إنجاز مرحلي';

  @override
  String get channelInApp => 'داخل التطبيق';

  @override
  String get channelEmail => 'البريد';

  @override
  String get channelSms => 'رسالة نصية';

  @override
  String get channelPush => 'إشعار';

  @override
  String get fieldFilters => 'عوامل التصفية';

  @override
  String get fieldFiltersHint => 'عوامل تصفية JSON اختيارية';

  @override
  String get fieldTargetSurah => 'السورة المستهدفة (اختياري)';

  @override
  String get fieldTargetJuz => 'الجزء المستهدف (اختياري)';

  @override
  String get invalidDate => 'أدخل التاريخ بصيغة YYYY-MM-DD';

  @override
  String get invalidTime => 'أدخل الوقت بصيغة HH:mm';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get passwordsDoNotMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get fieldGenderOptional => 'الجنس (اختياري)';

  @override
  String get genderMale => 'ذكر';

  @override
  String get genderFemale => 'أنثى';

  @override
  String get fieldDateOfBirthOptional => 'تاريخ الميلاد (اختياري)';

  @override
  String get couldNotMarkRead => 'تعذر التعليم كمقروء';

  @override
  String onboardingPendingMosque(String mosque) {
    return 'بانتظار موافقة $mosque';
  }

  @override
  String juzTitle(String number) {
    return 'الجزء $number';
  }

  @override
  String get fieldCountry => 'الدولة';

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'AD': 'أندورا',
      'AE': 'الإمارات العربية المتحدة',
      'AF': 'أفغانستان',
      'AG': 'أنتيغوا وبربودا',
      'AI': 'أنغويلا',
      'AL': 'ألبانيا',
      'AM': 'أرمينيا',
      'AO': 'أنغولا',
      'AQ': 'أنتاركتيكا',
      'AR': 'الأرجنتين',
      'AS': 'ساموا الأمريكية',
      'AT': 'النمسا',
      'AU': 'أستراليا',
      'AW': 'أروبا',
      'AX': 'جزر آلاند',
      'AZ': 'أذربيجان',
      'BA': 'البوسنة والهرسك',
      'BB': 'بربادوس',
      'BD': 'بنغلاديش',
      'BE': 'بلجيكا',
      'BF': 'بوركينا فاسو',
      'BG': 'بلغاريا',
      'BH': 'البحرين',
      'BI': 'بوروندي',
      'BJ': 'بنين',
      'BL': 'سان بارتليمي',
      'BM': 'برمودا',
      'BN': 'بروناي',
      'BO': 'بوليفيا',
      'BQ': 'هولندا الكاريبية',
      'BR': 'البرازيل',
      'BS': 'جزر البهاما',
      'BT': 'بوتان',
      'BV': 'جزيرة بوفيه',
      'BW': 'بوتسوانا',
      'BY': 'بيلاروس',
      'BZ': 'بليز',
      'CA': 'كندا',
      'CC': 'جزر كوكوس (كيلينغ)',
      'CD': 'الكونغو - كينشاسا',
      'CF': 'جمهورية أفريقيا الوسطى',
      'CG': 'الكونغو - برازافيل',
      'CH': 'سويسرا',
      'CI': 'ساحل العاج',
      'CK': 'جزر كوك',
      'CL': 'تشيلي',
      'CM': 'الكاميرون',
      'CN': 'الصين',
      'CO': 'كولومبيا',
      'CR': 'كوستاريكا',
      'CU': 'كوبا',
      'CV': 'الرأس الأخضر',
      'CW': 'كوراساو',
      'CX': 'جزيرة كريسماس',
      'CY': 'قبرص',
      'CZ': 'التشيك',
      'DE': 'ألمانيا',
      'DJ': 'جيبوتي',
      'DK': 'الدانمرك',
      'DM': 'دومينيكا',
      'DO': 'جمهورية الدومينيكان',
      'DZ': 'الجزائر',
      'EC': 'الإكوادور',
      'EE': 'إستونيا',
      'EG': 'مصر',
      'EH': 'الصحراء الغربية',
      'ER': 'إريتريا',
      'ES': 'إسبانيا',
      'ET': 'إثيوبيا',
      'FI': 'فنلندا',
      'FJ': 'فيجي',
      'FK': 'جزر فوكلاند',
      'FM': 'ميكرونيزيا',
      'FO': 'جزر فارو',
      'FR': 'فرنسا',
      'GA': 'الغابون',
      'GB': 'المملكة المتحدة',
      'GD': 'غرينادا',
      'GE': 'جورجيا',
      'GF': 'غويانا الفرنسية',
      'GG': 'غيرنزي',
      'GH': 'غانا',
      'GI': 'جبل طارق',
      'GL': 'غرينلاند',
      'GM': 'غامبيا',
      'GN': 'غينيا',
      'GP': 'غوادلوب',
      'GQ': 'غينيا الاستوائية',
      'GR': 'اليونان',
      'GS': 'جورجيا الجنوبية وجزر ساندويتش الجنوبية',
      'GT': 'غواتيمالا',
      'GU': 'غوام',
      'GW': 'غينيا بيساو',
      'GY': 'غيانا',
      'HK': 'هونغ كونغ الصينية (منطقة إدارية خاصة)',
      'HM': 'جزيرة هيرد وجزر ماكدونالد',
      'HN': 'هندوراس',
      'HR': 'كرواتيا',
      'HT': 'هايتي',
      'HU': 'هنغاريا',
      'ID': 'إندونيسيا',
      'IE': 'أيرلندا',
      'IL': 'إسرائيل',
      'IM': 'جزيرة مان',
      'IN': 'الهند',
      'IO': 'الإقليم البريطاني في المحيط الهندي',
      'IQ': 'العراق',
      'IR': 'إيران',
      'IS': 'آيسلندا',
      'IT': 'إيطاليا',
      'JE': 'جيرسي',
      'JM': 'جامايكا',
      'JO': 'الأردن',
      'JP': 'اليابان',
      'KE': 'كينيا',
      'KG': 'قيرغيزستان',
      'KH': 'كمبوديا',
      'KI': 'كيريباتي',
      'KM': 'جزر القمر',
      'KN': 'سانت كيتس ونيفيس',
      'KP': 'كوريا الشمالية',
      'KR': 'كوريا الجنوبية',
      'KW': 'الكويت',
      'KY': 'جزر كايمان',
      'KZ': 'كازاخستان',
      'LA': 'لاوس',
      'LB': 'لبنان',
      'LC': 'سانت لوسيا',
      'LI': 'ليختنشتاين',
      'LK': 'سريلانكا',
      'LR': 'ليبيريا',
      'LS': 'ليسوتو',
      'LT': 'ليتوانيا',
      'LU': 'لوكسمبورغ',
      'LV': 'لاتفيا',
      'LY': 'ليبيا',
      'MA': 'المغرب',
      'MC': 'موناكو',
      'MD': 'مولدوفا',
      'ME': 'الجبل الأسود',
      'MF': 'سان مارتن',
      'MG': 'مدغشقر',
      'MH': 'جزر مارشال',
      'MK': 'مقدونيا الشمالية',
      'ML': 'مالي',
      'MM': 'ميانمار (بورما)',
      'MN': 'منغوليا',
      'MO': 'منطقة ماكاو الإدارية الخاصة',
      'MP': 'جزر ماريانا الشمالية',
      'MQ': 'جزر المارتينيك',
      'MR': 'موريتانيا',
      'MS': 'مونتسرات',
      'MT': 'مالطا',
      'MU': 'موريشيوس',
      'MV': 'جزر المالديف',
      'MW': 'ملاوي',
      'MX': 'المكسيك',
      'MY': 'ماليزيا',
      'MZ': 'موزمبيق',
      'NA': 'ناميبيا',
      'NC': 'كاليدونيا الجديدة',
      'NE': 'النيجر',
      'NF': 'جزيرة نورفولك',
      'NG': 'نيجيريا',
      'NI': 'نيكاراغوا',
      'NL': 'هولندا',
      'NO': 'النرويج',
      'NP': 'نيبال',
      'NR': 'ناورو',
      'NU': 'نيوي',
      'NZ': 'نيوزيلندا',
      'OM': 'عُمان',
      'PA': 'بنما',
      'PE': 'بيرو',
      'PF': 'بولينيزيا الفرنسية',
      'PG': 'بابوا غينيا الجديدة',
      'PH': 'الفلبين',
      'PK': 'باكستان',
      'PL': 'بولندا',
      'PM': 'سان بيير ومكويلون',
      'PN': 'جزر بيتكيرن',
      'PR': 'بورتوريكو',
      'PS': 'الأراضي الفلسطينية',
      'PT': 'البرتغال',
      'PW': 'بالاو',
      'PY': 'باراغواي',
      'QA': 'قطر',
      'RE': 'روينيون',
      'RO': 'رومانيا',
      'RS': 'صربيا',
      'RU': 'روسيا',
      'RW': 'رواندا',
      'SA': 'المملكة العربية السعودية',
      'SB': 'جزر سليمان',
      'SC': 'سيشل',
      'SD': 'السودان',
      'SE': 'السويد',
      'SG': 'سنغافورة',
      'SH': 'سانت هيلينا',
      'SI': 'سلوفينيا',
      'SJ': 'سفالبارد وجان ماين',
      'SK': 'سلوفاكيا',
      'SL': 'سيراليون',
      'SM': 'سان مارينو',
      'SN': 'السنغال',
      'SO': 'الصومال',
      'SR': 'سورينام',
      'SS': 'جنوب السودان',
      'ST': 'ساو تومي وبرينسيبي',
      'SV': 'السلفادور',
      'SX': 'سانت مارتن',
      'SY': 'سوريا',
      'SZ': 'إسواتيني',
      'TC': 'جزر توركس وكايكوس',
      'TD': 'تشاد',
      'TF': 'الأقاليم الجنوبية الفرنسية',
      'TG': 'توغو',
      'TH': 'تايلاند',
      'TJ': 'طاجيكستان',
      'TK': 'توكيلاو',
      'TL': 'تيمور - ليشتي',
      'TM': 'تركمانستان',
      'TN': 'تونس',
      'TO': 'تونغا',
      'TR': 'تركيا',
      'TT': 'ترينيداد وتوباغو',
      'TV': 'توفالو',
      'TW': 'تايوان',
      'TZ': 'تنزانيا',
      'UA': 'أوكرانيا',
      'UG': 'أوغندا',
      'UM': 'جزر الولايات المتحدة النائية',
      'US': 'الولايات المتحدة',
      'UY': 'أورغواي',
      'UZ': 'أوزبكستان',
      'VA': 'الفاتيكان',
      'VC': 'سانت فنسنت وجزر غرينادين',
      'VE': 'فنزويلا',
      'VG': 'جزر فيرجن البريطانية',
      'VI': 'جزر فيرجن الأمريكية',
      'VN': 'فيتنام',
      'VU': 'فانواتو',
      'WF': 'جزر والس وفوتونا',
      'WS': 'ساموا',
      'YE': 'اليمن',
      'YT': 'مايوت',
      'ZA': 'جنوب أفريقيا',
      'ZM': 'زامبيا',
      'ZW': 'زيمبابوي',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get onboardingInvitePrefill => 'رمز الدعوة من الرابط';

  @override
  String get adminStatStudents => 'الطلاب';

  @override
  String get adminStatCircles => 'الحلقات';

  @override
  String get adminStatPendingEnrollments => 'تسجيلات قيد الانتظار';

  @override
  String get adminStatOverduePayments => 'مدفوعات متأخرة';

  @override
  String surahTitle(String surah) {
    return 'سورة $surah';
  }

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get registerSubtitle => 'ابدأ طريقك مع درب';

  @override
  String get pasteInviteCode => 'لصق الرمز';

  @override
  String get changePasswordLead => 'اختر كلمة مرور جديدة لهذا الحساب.';

  @override
  String get onboardingHaveCode => 'لدي رمز';

  @override
  String get onboardingFindMosque => 'البحث عن مسجد';

  @override
  String get onboardingPendingNext =>
      'سيراجع مسؤول المسجد طلبك. يمكنك إلغاؤه أثناء الانتظار.';

  @override
  String get onboardingPendingStatus => 'قيد الانتظار';

  @override
  String get onboardingSearchEmpty => 'جرّب اسمًا أو مدينة أو دولة أخرى.';

  @override
  String get haveAccountCta => 'لديك حساب؟ سجّل الدخول';

  @override
  String get clearAction => 'مسح';

  @override
  String get chooseDate => 'اختر تاريخًا';

  @override
  String get chooseTime => 'اختر وقتًا';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get loadingLabel => 'جارٍ التحميل';

  @override
  String get codeCopied => 'تم نسخ الرمز';

  @override
  String get sectionDetails => 'التفاصيل';

  @override
  String get sectionSchedule => 'الجدول';

  @override
  String get sectionOptional => 'تفاصيل اختيارية';

  @override
  String get sectionActions => 'الإجراءات';

  @override
  String get sectionIdentity => 'الهوية';

  @override
  String get sectionPlace => 'المكان والحدود';

  @override
  String get sectionLocation => 'المكان';

  @override
  String get sectionWhen => 'الموعد';

  @override
  String get sectionHow => 'الطريقة';

  @override
  String get sectionMessage => 'الرسالة';

  @override
  String get sectionReportKind => 'نوع التقرير';

  @override
  String get searchUsersEmpty => 'لا مستخدمين مطابقين';

  @override
  String get daySunShort => 'ح';

  @override
  String get dayMonShort => 'ن';

  @override
  String get dayTueShort => 'ث';

  @override
  String get dayWedShort => 'ر';

  @override
  String get dayThuShort => 'خ';

  @override
  String get dayFriShort => 'ج';

  @override
  String get daySatShort => 'س';

  @override
  String get moreGroupLearning => 'التعلّم';

  @override
  String get moreGroupPeople => 'الأشخاص';

  @override
  String get moreGroupManagement => 'الإدارة';

  @override
  String get moreGroupAccount => 'الحساب';

  @override
  String get homeAllAreas => 'كل الأقسام الأخرى';

  @override
  String get homeGreetingLead => 'السلام عليكم';

  @override
  String get homeOpenProfile => 'فتح الملف';

  @override
  String get homeTakeAttendance => 'تسجيل الحضور';

  @override
  String homeGoalsFor(String name) {
    return 'أهداف $name';
  }

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameArabic => 'العربية';

  @override
  String get languageNameGerman => 'Deutsch';

  @override
  String get languageSelected => 'محدد';

  @override
  String get adminEmptyJoinRequests => 'لا طلبات انضمام معلّقة';

  @override
  String get adminStuckPendingEnrollment => 'تسجيل بانتظار المراجعة';

  @override
  String get chatEmpty => 'لا رسائل بعد';

  @override
  String get chatEmptyHint => 'اكتب أول ملاحظة لهذه الحلقة.';

  @override
  String get chatComposerHint => 'اكتب رسالة';

  @override
  String get chatYou => 'أنت';

  @override
  String get statusRead => 'مقروء';

  @override
  String get statusDelivered => 'تم التسليم';

  @override
  String get statusFailed => 'فشل الإرسال';

  @override
  String get statusWithdrawn => 'منسحب';

  @override
  String get statusApproved => 'مقبول';

  @override
  String get statusUnknown => 'حالة غير معروفة';

  @override
  String get fieldOther => 'أخرى';

  @override
  String ayahRange(String range) {
    return 'الآيات $range';
  }

  @override
  String get fieldName => 'الاسم';

  @override
  String get fieldGrade => 'التقدير';

  @override
  String get fieldTajweedScore => 'درجة التجويد';

  @override
  String get fieldTeacherNotes => 'ملاحظات المعلم';

  @override
  String get fieldScheduledStart => 'البدء المجدول';

  @override
  String get fieldActualCheckIn => 'وقت الحضور الفعلي';

  @override
  String get fieldMinutesLate => 'دقائق التأخر';

  @override
  String get fieldCapacity => 'السعة';

  @override
  String get fieldStartTime => 'وقت البدء';

  @override
  String get fieldEndTime => 'وقت الانتهاء';

  @override
  String get fieldDaysOfWeek => 'أيام الأسبوع';

  @override
  String get fieldRoomOrLink => 'القاعة أو الرابط';

  @override
  String get fieldPhone => 'الهاتف';

  @override
  String get fieldNationalId => 'رقم الهوية';

  @override
  String get fieldSpecialization => 'التخصص';

  @override
  String get fieldMedicalNotes => 'ملاحظات طبية';

  @override
  String get fieldMemorizedJuz => 'الأجزاء المحفوظة';

  @override
  String get fieldTimezone => 'المنطقة الزمنية';

  @override
  String get fieldBio => 'نبذة';

  @override
  String get fieldDescription => 'الوصف';

  @override
  String get fieldNotes => 'ملاحظات';

  @override
  String get fieldAudioUrl => 'رابط الصوت';

  @override
  String get fieldGender => 'الجنس';

  @override
  String get fieldDateOfBirth => 'تاريخ الميلاد';

  @override
  String get fieldChannel => 'القناة';

  @override
  String get fieldContent => 'الرسالة';

  @override
  String get fieldCreatedAt => 'تاريخ الإنشاء';

  @override
  String get fieldUpdatedAt => 'آخر تحديث';

  @override
  String get fieldUserName => 'اسم المستخدم';

  @override
  String get fieldParentName => 'ولي الأمر';

  @override
  String get fieldBody => 'الرسالة';

  @override
  String get fieldSenderName => 'من';

  @override
  String get fieldReceiverName => 'إلى';

  @override
  String get fieldActive => 'نشط';

  @override
  String get fieldLastLogin => 'آخر دخول';

  @override
  String get fieldYearsExperience => 'سنوات الخبرة';

  @override
  String get fieldIjazahChain => 'سلسلة الإجازة';

  @override
  String get fieldJoinedAt => 'تاريخ الانضمام';

  @override
  String get fieldTotalAbsences => 'مجموع الغياب';

  @override
  String get fieldTotalLateArrivals => 'مجموع التأخر';

  @override
  String get fieldEnrolledAt => 'تاريخ التسجيل';

  @override
  String get fieldDiscount => 'الخصم';

  @override
  String get fieldPaidDate => 'تاريخ الدفع';

  @override
  String get fieldReceiptUrl => 'الإيصال';

  @override
  String get fieldGeneratedAt => 'تاريخ الإنشاء';

  @override
  String get fieldFileUrl => 'الملف';

  @override
  String get fieldReceivesNotifications => 'يستلم الإشعارات';

  @override
  String get fieldSentAt => 'تاريخ الإرسال';

  @override
  String get fieldDeliveredAt => 'تاريخ التسليم';

  @override
  String get fieldMetadata => 'تفاصيل إضافية';

  @override
  String get fieldPrimaryAdmin => 'المسؤول الرئيسي';

  @override
  String get fieldAssignedAt => 'تاريخ التعيين';

  @override
  String get fieldPostalCode => 'الرمز البريدي';

  @override
  String get fieldStreet => 'الشارع';

  @override
  String get fieldHouseNumber => 'رقم المنزل';

  @override
  String get fieldLogoUrl => 'الشعار';

  @override
  String get fieldSettings => 'الإعدادات';

  @override
  String get fieldReviewedAt => 'تاريخ المراجعة';

  @override
  String get fieldLateThreshold => 'حد التأخر (دقائق)';

  @override
  String get fieldMonthlyFee => 'الرسوم الشهرية';

  @override
  String get fieldParentNotified => 'أُبلغ ولي الأمر';

  @override
  String get fieldExcuseDocumentUrl => 'مستند العذر';

  @override
  String get fieldBadgeUrl => 'الشارة';

  @override
  String get fieldAwardedDate => 'تاريخ المنح';

  @override
  String get fieldCompletedDate => 'تاريخ الإكمال';

  @override
  String get fieldEnrolledDate => 'تاريخ التسجيل';

  @override
  String get fieldWithdrawnDate => 'تاريخ الانسحاب';

  @override
  String get fieldTargetSurahDetail => 'السورة المستهدفة';

  @override
  String get fieldTargetJuzDetail => 'الجزء المستهدف';

  @override
  String get fieldAvatarUrl => 'الصورة';

  @override
  String get fieldSummary => 'الملخص';

  @override
  String get fieldKind => 'النوع';

  @override
  String get fieldReadAt => 'وقت القراءة';

  @override
  String get fieldDensityScore => 'درجة الكثافة';

  @override
  String get fieldRecordedBy => 'سجّله';

  @override
  String get fieldAwardedBy => 'منحه';

  @override
  String get fieldAssignedBy => 'عيّنه';

  @override
  String get fieldApprovedBy => 'وافق عليه';

  @override
  String get fieldGeneratedBy => 'أصدره';

  @override
  String get fieldSetBy => 'حدّده';

  @override
  String get valueYes => 'نعم';

  @override
  String get valueNo => 'لا';

  @override
  String get relationshipFather => 'الأب';

  @override
  String get relationshipMother => 'الأم';

  @override
  String get relationshipGuardian => 'ولي الأمر';

  @override
  String get relationshipOther => 'آخر';

  @override
  String get chatToday => 'اليوم';

  @override
  String get chatYesterday => 'أمس';

  @override
  String get chatChooseReceiver => 'اختر من يستلم هذه الرسالة';

  @override
  String get notificationUnread => 'غير مقروء';

  @override
  String juzPathLabel(int count) {
    return '$count من 30 جزءاً';
  }

  @override
  String get deleteConfirmTitle => 'حذف هذا السجل؟';

  @override
  String get deactivateMosqueTitle => 'إلغاء تفعيل هذا المسجد؟';

  @override
  String get goalsEmpty => 'لا أهداف بعد';

  @override
  String get goalsEmptyHint => 'ستظهر هنا الأهداف التي تضعها لهذا الطالب.';

  @override
  String get adminOverview => 'نظرة عامة';

  @override
  String get adminJoinRequests => 'طلبات الانضمام';

  @override
  String get adminNeedsAttention => 'يحتاج إلى متابعة';

  @override
  String rosterPresentCount(int present, int total) {
    return '$present من $total حاضرون';
  }

  @override
  String get rosterEmptyTitle => 'لا طلاب في هذه الحلقة';

  @override
  String get rosterEmptyHint =>
      'عندما يُسجَّل الطلاب في الحلقة، يمكنك تعليم الحضور هنا.';

  @override
  String get rosterNoCircleTitle => 'لا حلقة لتسجيل الحضور';

  @override
  String get rosterNoCircleHint => 'أنشئ حلقة أولًا أو اختر مسجدًا آخر.';

  @override
  String rosterStatusSemantics(String name, String status) {
    return '$name، $status';
  }

  @override
  String get sectionWho => 'المعنيون';

  @override
  String get sectionPassage => 'المقطع';

  @override
  String get excuseSubtitle => 'أخبرنا بسبب غياب هذه الجلسة.';

  @override
  String stepOf(int current, int total) {
    return '$current من $total';
  }

  @override
  String get navMyPath => 'مساري';

  @override
  String journeyJuzCount(int count, int total) {
    return '$count من $total جزءًا';
  }

  @override
  String get journeyNextStep => 'خطوتك التالية';

  @override
  String get journeyNoCircleTitle => 'لست في حلقة بعد';

  @override
  String get journeyNoCircleBody =>
      'انضم إلى حلقة المسجد برمز الدعوة، فمنها يبدأ مسارك ونقاطك وترتيبك.';

  @override
  String get journeyNoCircleAction => 'انضم إلى حلقة';

  @override
  String get journeyGoalNoDate => 'أقرب أهدافك';

  @override
  String journeyGoalDue(String date) {
    return 'أقرب أهدافك، وموعده $date';
  }

  @override
  String get journeyLogTitle => 'سجّل تلاوتك التالية';

  @override
  String get journeyLogBody =>
      'سيراها معلمك ويقيّمها، وعندئذ تُحتسب لك النقاط.';

  @override
  String get journeyLogAction => 'سجّل تلاوة';

  @override
  String get journeyStreakLabel => 'حصص متتالية';

  @override
  String get journeyLevelLabel => 'المستوى';

  @override
  String get journeyWeekPointsLabel => 'نقاط هذا الأسبوع';

  @override
  String journeyLevel(int number) {
    return 'المستوى $number';
  }

  @override
  String journeyTotalPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points نقطة في المجموع',
      many: '$points نقطةً في المجموع',
      few: '$points نقاط في المجموع',
      two: 'نقطتان في المجموع',
      one: 'نقطة واحدة في المجموع',
      zero: 'لا نقاط بعد',
    );
    return '$_temp0';
  }

  @override
  String journeyLevelProgress(int done, int target, int next) {
    return '$done من $target نقطة نحو المستوى $next';
  }

  @override
  String journeyPoints(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points نقطة',
      many: '$points نقطةً',
      few: '$points نقاط',
      two: 'نقطتان',
      one: 'نقطة واحدة',
      zero: '0 نقطة',
    );
    return '$_temp0';
  }

  @override
  String get journeyRanking => 'هذا الأسبوع في حلقتك';

  @override
  String get journeyRankingEmpty =>
      'لا نقاط في هذه الحلقة هذا الأسبوع بعد. كن أول من يبدأ.';

  @override
  String get journeyRankingUnranked =>
      'اجمع أولى نقاطك هذا الأسبوع لتنضم إلى الترتيب.';

  @override
  String journeyYou(String name) {
    return '$name (أنت)';
  }

  @override
  String get journeyYourPlace => 'ترتيبك';

  @override
  String get journeyChallenge => 'تحدي الحلقة لهذا الأسبوع';

  @override
  String journeyChallengeProgress(int current, int target) {
    return '$current من $target نقطة معًا';
  }

  @override
  String get journeyChallengeDone => 'اكتمل التحدي. أحسنتم جميعًا!';

  @override
  String get journeyEncouragement => 'رسالة لك';

  @override
  String journeyEncouragementFrom(String name) {
    return 'من $name';
  }

  @override
  String get encouragementMashallah => 'ما شاء الله';

  @override
  String get encouragementProud => 'أنت مصدر فخر لي';

  @override
  String get encouragementKeepGoing => 'إلى الأمام دائمًا';

  @override
  String get encouragementWellDone => 'أحسنت';

  @override
  String get encouragementDua => 'دعواتي معك';

  @override
  String get journeyFirstBadge => 'وسامك الأول';

  @override
  String get journeyYourBadges => 'أوسمتك';

  @override
  String get journeyBadgeEarned => 'حصلت عليه';

  @override
  String get journeyChartTitle => 'نقاط الأسابيع الثمانية الأخيرة';

  @override
  String journeyWeekSemantics(String date, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points نقطة',
      many: '$points نقطةً',
      few: '$points نقاط',
      two: 'نقطتان',
      one: 'نقطة واحدة',
      zero: '0 نقطة',
    );
    return 'أسبوع $date: $_temp0';
  }

  @override
  String get pointsHowTitle => 'كيف تُحتسب النقاط';

  @override
  String get pointsRuleAttendance =>
      'الحضور: 10 نقاط للحاضر، و6 للمتأخر، ولا شيء لغير ذلك.';

  @override
  String get pointsRuleRecitation =>
      'التلاوة: 10 نقاط زائد 2 × درجة التقدير (ممتاز 5، جيد جدًا 4، جيد 3، مقبول 2، ضعيف 1).';

  @override
  String get pointsRuleBestPerDay =>
      'تُحتسب أفضل تلاوة لك فقط في كل حلقة كل يوم.';

  @override
  String get pointsRuleSelfLogged =>
      'التلاوة التي تسجلها بنفسك لا تمنحك نقاطًا حتى يقيّمها معلمك.';

  @override
  String get pointsRuleGoal =>
      'الهدف المكتمل: 30 نقطة إن أُنجز في موعده، وإلا 20.';

  @override
  String get pointsRuleLevel => 'يكتمل المستوى ن بجمع 100 × ن نقطة.';

  @override
  String get pointsRuleStreak =>
      'سلسلتك هي الحصص المتتالية التي حضرتها ولو متأخرًا. لا تقطعها العطل ولا العذر الذي يعتمده المعلم أو الإدارة. يقطعها الغياب، وكذلك العذر الذي ترسله بنفسك إلى أن يُعتمد.';

  @override
  String get pointsRuleWeek =>
      'يبدأ الأسبوع يوم الاثنين وينتهي يوم الأحد بتوقيت مسجدك. المتساوون في النقاط يتشاركون المرتبة، ومن لا نقاط له لا يظهر في الترتيب.';

  @override
  String get pointsRuleChallenge =>
      'هدف تحدي الحلقة: عدد الطلاب النشطين × 40 نقطة.';

  @override
  String get celebrationTitle => 'أحسنت!';

  @override
  String celebrationJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جزء',
      many: '$count جزءًا',
      few: '$count أجزاء',
      two: 'جزأين',
      one: 'جزءًا واحدًا',
    );
    return 'بلغ حفظك $_temp0';
  }

  @override
  String celebrationLevel(int level) {
    return 'وصلت إلى المستوى $level';
  }

  @override
  String celebrationBadge(String name) {
    return 'وسام جديد: $name';
  }

  @override
  String get celebrationContinue => 'متابعة';

  @override
  String get ceremonySkip => 'المس للمتابعة';

  @override
  String get waitingForTeacher => 'بانتظار معلمك';

  @override
  String get waitingForGrade => 'بانتظار التقييم';

  @override
  String get recitationTeacherGrades => 'سجّل ما تلوته، ومعلمك يضيف التقدير.';

  @override
  String get recitationSaved => 'تم الحفظ. بانتظار معلمك.';

  @override
  String get recitationNoTeacher => 'لا يوجد معلم لهذه الحلقة بعد.';

  @override
  String get worldPickerTitle => 'اختر مسارك';

  @override
  String get worldPickerHint =>
      'العوالم الخمسة كلها متاحة لك، وتقدمك يبقى كما هو.';

  @override
  String get worldValley => 'وادي الفوانيس';

  @override
  String get worldValleyAbout => 'فوانيس ويراعات وفجر يطلع على مهل';

  @override
  String get worldStars => 'سماء النجوم';

  @override
  String get worldStarsAbout => 'نجوم تتصل في زخارف هندسية';

  @override
  String get worldGarden => 'الحديقة النامية';

  @override
  String get worldGardenAbout => 'ماء يجري وأشجار تنمو مع حفظك';

  @override
  String get worldSea => 'بحر النور';

  @override
  String get worldSeaAbout => 'أبحر من منارة إلى منارة';

  @override
  String get worldSummit => 'جبل النور';

  @override
  String get worldSummitAbout => 'اصعد فوق الغيوم إلى شروق الشمس';

  @override
  String get badgeFirstRecitation => 'صدى النور';

  @override
  String get badgeFirstRecitationHow => 'أول تلاوة يسجّلها المعلم أو يقيّمها';

  @override
  String get badgeRecitations25 => 'صدفة الصدى';

  @override
  String get badgeRecitations25How => '25 تلاوة يسجّلها المعلم أو يقيّمها';

  @override
  String get badgeRecitations100 => 'رنين البلور';

  @override
  String get badgeRecitations100How => '100 تلاوة يسجّلها المعلم أو يقيّمها';

  @override
  String get badgeStreak7 => 'الجمرة الدافئة';

  @override
  String get badgeStreak7How => '7 حصص متتالية';

  @override
  String get badgeStreak30 => 'الفانوس الثابت';

  @override
  String get badgeStreak30How => '30 حصة متتالية';

  @override
  String get badgeStreak100 => 'الشمس الصغيرة';

  @override
  String get badgeStreak100How => '100 حصة متتالية';

  @override
  String get badgeExcellent10 => 'الجوهرة اللامعة';

  @override
  String get badgeExcellent10How => '10 تلاوات بتقدير ممتاز';

  @override
  String get badgeExcellent50 => 'جوهرة النجمة';

  @override
  String get badgeExcellent50How => '50 تلاوة بتقدير ممتاز';

  @override
  String get badgeGoals5 => 'البوصلة';

  @override
  String get badgeGoals5How => 'إكمال 5 أهداف';

  @override
  String get badgeGoals20 => 'الأسطرلاب';

  @override
  String get badgeGoals20How => 'إكمال 20 هدفًا';

  @override
  String get badgeGoalsOnTime5 => 'الساعة الرملية الذهبية';

  @override
  String get badgeGoalsOnTime5How => 'إكمال 5 أهداف في موعدها';

  @override
  String get badgeJuz1 => 'بذرة النور';

  @override
  String get badgeJuz1How => 'حفظ جزء واحد';

  @override
  String get badgeJuz5 => 'البرعم';

  @override
  String get badgeJuz5How => 'حفظ 5 أجزاء';

  @override
  String get badgeJuz10 => 'البوابة الصغيرة';

  @override
  String get badgeJuz10How => 'حفظ 10 أجزاء';

  @override
  String get badgeJuz15 => 'الجسر';

  @override
  String get badgeJuz15How => 'حفظ 15 جزءًا';

  @override
  String get badgeJuz20 => 'القبة';

  @override
  String get badgeJuz20How => 'حفظ 20 جزءًا';

  @override
  String get badgeJuz25 => 'المئذنة';

  @override
  String get badgeJuz25How => 'حفظ 25 جزءًا';

  @override
  String get badgeJuz30 => 'مدينة النور';

  @override
  String get badgeJuz30How => 'حفظ الأجزاء الثلاثين';

  @override
  String get badgePerfectWeek => 'طوق اللؤلؤ';

  @override
  String get badgePerfectWeekHow =>
      'أسبوع كامل فيه حصتان على الأقل مع حضورها كلها';

  @override
  String get badgeComeback => 'اللهب الصاعد';

  @override
  String get badgeComebackHow => 'حضور 3 حصص متتالية بعد غياب';

  @override
  String get badgeActiveWeeks8 => 'العقدة المنسوجة';

  @override
  String get badgeActiveWeeks8How => 'جمع نقاط في 8 أسابيع مختلفة';

  @override
  String get badgeUnknown => 'وسام';

  @override
  String get treasuryTitle => 'الخزانة';

  @override
  String get treasuryFamilyVoice => 'الصوت';

  @override
  String get treasuryFamilyFlame => 'الشعلة';

  @override
  String get treasuryFamilyCraft => 'الإتقان';

  @override
  String get treasuryFamilyAim => 'الهدف';

  @override
  String get treasuryFamilyPath => 'المسار';

  @override
  String get treasuryFamilyHeart => 'القلب';

  @override
  String get treasuryFamilyOther => 'المزيد';

  @override
  String treasureSemanticsEarned(String name) {
    return '$name، تم الحصول عليه';
  }

  @override
  String treasureSemanticsLocked(String name, int done, int target) {
    return '$name، لم يُفتح بعد، $done من $target';
  }

  @override
  String get treasureNotYet => 'لم يُضئ بعد';

  @override
  String treasureNextRecitations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يضيء بعد $count تلاوة',
      many: 'يضيء بعد $count تلاوة',
      few: 'يضيء بعد $count تلاوات',
      two: 'يضيء بعد تلاوتين',
      one: 'يضيء بعد تلاوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String treasureNextStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يضيء بعد $count حصة متتالية',
      many: 'يضيء بعد $count حصة متتالية',
      few: 'يضيء بعد $count حصص متتالية',
      two: 'يضيء بعد حصتين متتاليتين',
      one: 'يضيء بعد حصة متتالية واحدة',
    );
    return '$_temp0';
  }

  @override
  String treasureNextExcellent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يضيء بعد $count تلاوة ممتازة',
      many: 'يضيء بعد $count تلاوة ممتازة',
      few: 'يضيء بعد $count تلاوات ممتازة',
      two: 'يضيء بعد تلاوتين ممتازتين',
      one: 'يضيء بعد تلاوة ممتازة واحدة',
    );
    return '$_temp0';
  }

  @override
  String treasureNextGoals(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يضيء بعد إنجاز $count هدف',
      many: 'يضيء بعد إنجاز $count هدفًا',
      few: 'يضيء بعد إنجاز $count أهداف',
      two: 'يضيء بعد إنجاز هدفين',
      one: 'يضيء بعد إنجاز هدف واحد',
    );
    return '$_temp0';
  }

  @override
  String treasureNextGoalsOnTime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يضيء بعد إنجاز $count هدف في موعده',
      many: 'يضيء بعد إنجاز $count هدفًا في موعدها',
      few: 'يضيء بعد إنجاز $count أهداف في موعدها',
      two: 'يضيء بعد إنجاز هدفين في موعدهما',
      one: 'يضيء بعد إنجاز هدف واحد في موعده',
    );
    return '$_temp0';
  }

  @override
  String treasureNextJuz(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يضيء بعد حفظ $count جزء',
      many: 'يضيء بعد حفظ $count جزءًا',
      few: 'يضيء بعد حفظ $count أجزاء',
      two: 'يضيء بعد حفظ جزأين',
      one: 'يضيء بعد حفظ جزء واحد',
    );
    return '$_temp0';
  }

  @override
  String treasureNextWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يضيء بعد $count أسبوع فيه نقاط',
      many: 'يضيء بعد $count أسبوعًا فيها نقاط',
      few: 'يضيء بعد $count أسابيع فيها نقاط',
      two: 'يضيء بعد أسبوعين فيهما نقاط',
      one: 'يضيء بعد أسبوع واحد فيه نقاط',
    );
    return '$_temp0';
  }

  @override
  String get treasureNextPerfectWeek => 'يضيء بعد أسبوع تُحضر فيه كل الحصص';

  @override
  String get treasureNextComeback => 'يضيء بعد 3 حصص متتالية تلي الغياب';

  @override
  String get treasureNextUnknown => 'يضيء مع استمرار المسيرة';

  @override
  String get treasureTurnHint => 'اسحب لتدويره';

  @override
  String get treasureUnlockTitle => 'كنز جديد';

  @override
  String get treasureUnlockSkip => 'اضغط للمتابعة';

  @override
  String get treasureAwarded => 'منحه المعلم';

  @override
  String get familyWeekTitle => 'هذا الأسبوع';

  @override
  String get familyChildrenFailed => 'تعذّر تحميل بيانات أبنائك.';

  @override
  String familyWeekFailed(String name) {
    return 'تعذّر تحميل أسبوع $name.';
  }

  @override
  String get familyAttendedLabel => 'الحصص المحضورة';

  @override
  String familyAttendedValue(int attended, int scheduled) {
    return '$attended من $scheduled';
  }

  @override
  String get familyAttentionTitle => 'يستحق انتباهك';

  @override
  String familyAttentionAbsence(String name, String date) {
    return 'غياب $name يوم $date بلا عذر بعد. ذكر السبب يساعد المعلم.';
  }

  @override
  String familyAttentionNoneAttended(String name) {
    return 'لم يحضر $name أي حصة هذا الأسبوع بعد. قد ينفع تذكير لطيف.';
  }

  @override
  String get familyAttentionViewWeek => 'عرض الأسبوع';

  @override
  String familyAttentionGoalSoon(String name, String title, String date) {
    return '$name: موعد الهدف «$title» يوم $date. قليل من التشجيع يصنع الكثير.';
  }

  @override
  String familyAttentionGoalPast(String name, String title, String date) {
    return '$name: كان موعد الهدف «$title» يوم $date. يمكنك السؤال بلطف عن سيره.';
  }

  @override
  String familyAttentionGoalOpen(String name, String title) {
    return '$name: تجاوز الهدف «$title» موعده. يمكنك السؤال بلطف عن سيره.';
  }

  @override
  String familyCheckFailed(String name) {
    return 'تعذّر التحقق من كل ما يخص $name.';
  }

  @override
  String get familyKindWordTitle => 'أرسل كلمة طيبة';

  @override
  String get familyKindWordHint => 'كلمات دافئة قليلة قد تعني الكثير.';

  @override
  String familyEncourage(String name) {
    return 'شجّع $name';
  }

  @override
  String familySheetTitle(String name) {
    return 'كلمة طيبة إلى $name';
  }

  @override
  String get familySend => 'إرسال';

  @override
  String familySentTitle(String name) {
    return 'أُرسلت إلى $name';
  }

  @override
  String familySentBody(String message) {
    return '«$message» في طريقها.';
  }

  @override
  String get familyDone => 'تم';

  @override
  String get familyLimitTitle => 'هذا يكفي لليوم';

  @override
  String get familyLimitBody =>
      'يمكنك إرسال 5 كلمات طيبة لكل ابن في اليوم. يمكنك إرسال المزيد غدًا.';

  @override
  String get familySendFailed => 'لم تُرسل. اختيارك محفوظ، فحاول مرة أخرى.';

  @override
  String get familyExcuseTitle => 'أرسل سبب الغياب';

  @override
  String get familyExcuseFailed => 'لم يُرسل السبب. حاول مرة أخرى.';

  @override
  String get familyNoChildTitle => 'لم يُربط أي ابن بعد';

  @override
  String get familyNoChildBody =>
      'اطلب رمز دعوة ولي الأمر من معلم ابنك أو من المسجد. ثم أدخله هنا لترى أسبوعه.';

  @override
  String get familyNoChildAction => 'أدخل رمز الدعوة';

  @override
  String get familyUnavailableTitle => 'هذه الصفحة غير متاحة';

  @override
  String get familyUnavailableBody => 'يمكنك رؤية أبنائك فقط.';

  @override
  String get familyBackHome => 'إلى أبنائي';

  @override
  String familyBadgesTitle(String name) {
    return 'أوسمة $name';
  }

  @override
  String familyBadgesCount(int earned, int total) {
    return 'حصل على $earned من $total';
  }

  @override
  String get familyAwardsTitle => 'جوائز من المعلم';

  @override
  String get familyNoGoals => 'لم تُحدد أهداف بعد.';

  @override
  String familyGoalDue(String date) {
    return 'الموعد $date';
  }

  @override
  String familyGoalDone(String date) {
    return 'أُنجز $date';
  }

  @override
  String get familyRecitationsTitle => 'آخر التلاوات';

  @override
  String get familyNoRecitations => 'لا تلاوات مسجلة بعد.';

  @override
  String familySurahAyat(String surah, int from, int to) {
    return 'سورة $surah، الآيات $from–$to';
  }

  @override
  String ayahAboveSurah(String surah, int max) {
    return 'سورة $surah فيها $max آية، فأدخل رقمًا حتى $max.';
  }

  @override
  String get noSurah => 'بدون سورة';

  @override
  String get familyWaiting => 'بانتظار المعلم';

  @override
  String familyLoggedBy(String name) {
    return 'سجّلها $name';
  }

  @override
  String familyTeacherNote(String note) {
    return 'ملاحظة المعلم: $note';
  }

  @override
  String get familyAttendanceTitle => 'الحضور في آخر 4 أسابيع';

  @override
  String get familyNoAttendance => 'لا حضور مسجل في هذه الفترة.';

  @override
  String familyReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get familyExcusedByFamily => 'أرسلت الأسرة السبب';

  @override
  String familyExcuseWaiting(String name, String date) {
    return '$name، $date: أُرسل العذر وهو بانتظار تأكيد المعلم.';
  }

  @override
  String get familyExcuseStreakNote =>
      'لا تُحفظ السلسلة إلا بعد أن يؤكد المعلم العذر.';

  @override
  String get familySentListTitle => 'الكلمات المرسلة';

  @override
  String get familyNoEncouragements =>
      'لم تُرسل شيئًا بعد. كلمة قصيرة قد تعني الكثير.';

  @override
  String familyNoCircle(String name) {
    return '$name ليس في حلقة بعد، لذا لا يوجد ترتيب.';
  }

  @override
  String familyRankPlace(String name) {
    return 'ترتيب $name';
  }

  @override
  String familyRankNone(String name) {
    return 'لا نقاط لدى $name هذا الأسبوع بعد، لذا لا ترتيب لعرضه.';
  }

  @override
  String get familyRankEmpty => 'لا نقاط في هذه الحلقة هذا الأسبوع بعد.';

  @override
  String get familyChallengeDone => 'أكملت الحلقة تحدي هذا الأسبوع.';

  @override
  String get familyRankTitle => 'هذا الأسبوع في الحلقة';

  @override
  String get auditReasonWhy => 'يُحفظ هذا السبب في سجلات المنصة.';

  @override
  String auditReasonTooShort(int min) {
    return 'اكتب $min أحرف على الأقل.';
  }

  @override
  String auditReasonTooLong(int max) {
    return 'الحد الأقصى $max حرف.';
  }

  @override
  String get staffToday => 'اليوم';

  @override
  String get staffOtherCircles => 'الحلقات الأخرى';

  @override
  String get staffNoneToday => 'لا توجد حلقة اليوم.';

  @override
  String get staffNoCircles => 'لم تُسند إليك حلقة بعد.';

  @override
  String staffStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طالب',
      many: '$count طالبًا',
      few: '$count طلاب',
      two: 'طالبان',
      one: 'طالب واحد',
      zero: 'لا طلاب',
    );
    return '$_temp0';
  }

  @override
  String get staffAttendanceOpen => 'لم يُسجَّل الحضور بعد';

  @override
  String staffAttendanceSome(int done) {
    return 'المسجَّل: $done';
  }

  @override
  String staffAttendanceTaken(int done, int total) {
    return 'المسجَّل: $done من $total';
  }

  @override
  String get staffWaitingTitle => 'في انتظارك';

  @override
  String get staffWaitingSubtitle =>
      'تلاوات سجّلها الطلاب بأنفسهم. لمسة واحدة لتقييمها.';

  @override
  String get staffWaitingNone => 'لا شيء ينتظر التقييم.';

  @override
  String staffWaitingMore(int count) {
    return 'بعد هذه في الانتظار: $count';
  }

  @override
  String staffGradeFor(String name) {
    return 'تقييم $name';
  }

  @override
  String staffGraded(String grade) {
    return 'التقييم: $grade';
  }

  @override
  String staffGradeSaving(String grade) {
    return 'جارٍ الحفظ: $grade';
  }

  @override
  String get staffGradeChange => 'تغيير التقييم';

  @override
  String get staffGradeFailed => 'لم يُحفظ التقييم. حاول مرة أخرى.';

  @override
  String get staffThisWeek => 'هذا الأسبوع';

  @override
  String get staffChallengeDone => 'حققت الحلقة هدفها الأسبوعي.';

  @override
  String get staffNoPoints => 'لا نقاط بعد هذا الأسبوع.';

  @override
  String get staffCareTitle => 'كلمة طيبة';

  @override
  String get staffCareSubtitle =>
      'طلاب تغيبوا أكثر من مرة خلال آخر ١٤ يومًا. رسالة قصيرة قد تعينهم.';

  @override
  String get staffCareNone => 'لم يتغيب أحد أكثر من مرة.';

  @override
  String staffAbsences(int count) {
    return 'مرات الغياب: $count';
  }

  @override
  String get staffCirclesWeek => 'أداء الحلقات هذا الأسبوع';

  @override
  String get staffNothingToDecide => 'لا يوجد ما ينتظر قرارًا الآن.';

  @override
  String get staffJoinRequest => 'يطلب الانضمام مشرفًا للمسجد';

  @override
  String staffEnrollmentRequest(String circle) {
    return 'يطلب الانضمام إلى $circle';
  }

  @override
  String get staffAllPresent => 'الجميع حاضرون';

  @override
  String get staffUndo => 'تراجع';

  @override
  String get staffRowSaved => 'محفوظ';

  @override
  String get staffRowUnsaved => 'لم يُحفظ بعد';

  @override
  String get staffRowUnmarked => 'لم يُحدَّد';

  @override
  String get staffRowSaving => 'جارٍ الحفظ';

  @override
  String get staffRowFailed => 'لم يُحفظ. اضغط حفظ للمحاولة مجددًا.';

  @override
  String staffSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count تغيير',
      many: 'حفظ $count تغييرًا',
      few: 'حفظ $count تغييرات',
      two: 'حفظ تغييرين',
      one: 'حفظ تغيير واحد',
      zero: 'لا تغييرات للحفظ',
    );
    return '$_temp0';
  }

  @override
  String staffSavedCount(int count) {
    return 'تم الحفظ: $count';
  }

  @override
  String staffFailedCount(int count) {
    return 'لم يُحفظ: $count. يمكن إعادة المحاولة للأسطر المعلَّمة.';
  }

  @override
  String get staffLeaveTitle => 'المغادرة دون حفظ؟';

  @override
  String staffLeaveBody(int count) {
    return 'تغييرات لم تُحفظ: $count';
  }

  @override
  String get staffStay => 'البقاء';

  @override
  String get staffDiscard => 'تجاهل';

  @override
  String get staffNoSessionDay =>
      'لا تنعقد هذه الحلقة عادةً في هذا اليوم. يمكنك تسجيل الحضور مع ذلك.';

  @override
  String get staffExcuseSent => 'أرسلت الأسرة عذرًا';

  @override
  String get staffExcuseConfirm => 'قبول العذر';

  @override
  String get staffExcuseConfirmed => 'تم قبول العذر.';

  @override
  String staffRosterMarked(int marked, int total) {
    return 'حُدِّد $marked من $total';
  }

  @override
  String get staffGiveAward => 'منح وسام';

  @override
  String get staffNoAwards => 'لا أوسمة بعد.';

  @override
  String get staffPathTitle => 'المسار والحضور';

  @override
  String get staffSearch => 'ابحث بالاسم';

  @override
  String get staffClearSearch => 'مسح البحث';

  @override
  String get staffFilterAll => 'الكل';

  @override
  String get staffNoMatch => 'لا توجد نتائج مطابقة.';

  @override
  String staffAttendancePartial(int done, int total) {
    return 'سُجِّل $done من $total';
  }

  @override
  String get staffFinishAttendance => 'إكمال الحضور';

  @override
  String get staffViewAttendance => 'عرض أو تعديل';
}
