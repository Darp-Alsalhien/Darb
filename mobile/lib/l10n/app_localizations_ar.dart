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
  String get auditReasonHint => 'اشرح تجاوز المشرف العام';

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
  String surahTitle(String number) {
    return 'سورة $number';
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
}
