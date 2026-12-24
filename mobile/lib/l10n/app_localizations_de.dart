// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Darb';

  @override
  String get loginTitle => 'Willkommen zurück';

  @override
  String get loginSubtitle => 'Melde dich an, um deinen Weg fortzusetzen';

  @override
  String get emailLabel => 'E-Mail';

  @override
  String get passwordLabel => 'Passwort';

  @override
  String get loginButton => 'Anmelden';

  @override
  String get logoutButton => 'Abmelden';

  @override
  String homeGreeting(String name) {
    return 'Assalamu alaikum, $name';
  }

  @override
  String get homeStub => 'Dein Abendweg beginnt hier.';

  @override
  String get homePathHint => 'Dein Weg beginnt hier.';

  @override
  String get homeShortcuts => 'Dein Arbeitsbereich';

  @override
  String get loginFailed =>
      'Anmeldung fehlgeschlagen. E-Mail und Passwort prüfen.';

  @override
  String get fieldRequired => 'Pflichtfeld';

  @override
  String get invalidEmail => 'Gültige E-Mail eingeben';

  @override
  String get navHome => 'Start';

  @override
  String get navMore => 'Mehr';

  @override
  String get navAdmin => 'Admin';

  @override
  String get navMosques => 'Moscheen';

  @override
  String get navMosqueAdmins => 'Moschee-Admins';

  @override
  String get navTeachers => 'Lehrer';

  @override
  String get navStudents => 'Schüler';

  @override
  String get navParentStudents => 'Eltern-Links';

  @override
  String get navCircles => 'Kreise';

  @override
  String get navEnrollments => 'Einschreibungen';

  @override
  String get navAttendance => 'Anwesenheit';

  @override
  String get navAchievements => 'Erfolge';

  @override
  String get navMessages => 'Nachrichten';

  @override
  String get navNotifications => 'Benachrichtigungen';

  @override
  String get navPayments => 'Zahlungen';

  @override
  String get navReports => 'Berichte';

  @override
  String get navProgress => 'Fortschritt';

  @override
  String get navProfile => 'Profil';

  @override
  String get forbiddenTitle => 'Zugriff verweigert';

  @override
  String get forbiddenBody => 'Deine Rolle darf diesen Bereich nicht öffnen.';

  @override
  String get backHome => 'Zurück zur Startseite';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get retry => 'Erneut';

  @override
  String get loadFailed => 'Laden fehlgeschlagen';

  @override
  String get emptyList => 'Noch nichts hier';

  @override
  String get emptyListHint =>
      'Sobald Daten für deine Moschee verfügbar sind, erscheinen sie hier.';

  @override
  String get detailsTitle => 'Details';

  @override
  String get fabCreateTooltip => 'Neu erstellen';

  @override
  String get createMemorizationTitle => 'Neue Memorisierungssitzung';

  @override
  String get createMemorizationSubmit => 'Sitzung speichern';

  @override
  String get createMemorizationSuccess => 'Sitzung gespeichert';

  @override
  String get createAttendanceTitle => 'Anwesenheit erfassen';

  @override
  String get createAttendanceSubmit => 'Anwesenheit speichern';

  @override
  String get createAttendanceSuccess => 'Anwesenheit gespeichert';

  @override
  String get submitExcuseTitle => 'Entschuldigung einreichen';

  @override
  String get submitExcuseSubmit => 'Entschuldigung senden';

  @override
  String get submitExcuseSuccess => 'Entschuldigung eingereicht';

  @override
  String get submitExcuseLink => 'Entschuldigung einreichen';

  @override
  String get createCircleTitle => 'Neuer Kreis';

  @override
  String get createCircleSubmit => 'Kreis erstellen';

  @override
  String get createCircleSuccess => 'Kreis erstellt';

  @override
  String get joinMosqueTitle => 'Moschee beitreten';

  @override
  String get joinMosqueSubtitle => 'Einladungscode eingeben';

  @override
  String get joinMosqueHint =>
      'Wähle deine Rolle und tritt mit dem Code deiner Moschee bei.';

  @override
  String get joinMosqueInviteCode => 'Einladungscode';

  @override
  String get joinMosqueInviteRequired => 'Einladungscode ist erforderlich';

  @override
  String get joinMosqueSubmit => 'Beitreten';

  @override
  String get joinMosquePreview => 'Einladung prüfen';

  @override
  String get joinMosqueSuccess => 'Erfolgreich beigetreten';

  @override
  String get editMemorizationTitle => 'Sitzung bearbeiten';

  @override
  String get editMemorizationSubmit => 'Änderungen speichern';

  @override
  String get editMemorizationSuccess => 'Sitzung aktualisiert';

  @override
  String get editAttendanceTitle => 'Anwesenheit bearbeiten';

  @override
  String get editAttendanceSubmit => 'Änderungen speichern';

  @override
  String get editAttendanceSuccess => 'Anwesenheit aktualisiert';

  @override
  String get editLink => 'Bearbeiten';

  @override
  String get joinMosqueCta => 'Einer Moschee beitreten';

  @override
  String get joinMosqueCtaHint =>
      'Du bist noch keiner Moschee zugeordnet. Gib einen Einladungscode ein.';

  @override
  String get joinRoleStudent => 'Schüler';

  @override
  String get joinRoleTeacher => 'Lehrer';

  @override
  String get joinRoleParent => 'Elternteil';

  @override
  String get fieldMosqueId => 'Moschee-ID';

  @override
  String get fieldTeacherId => 'Lehrer';

  @override
  String get fieldTeacher => 'Lehrer';

  @override
  String get fieldStudentId => 'Schüler-ID';

  @override
  String get fieldCircleId => 'Kreis-ID';

  @override
  String get fieldEnrollmentId => 'Einschreibung';

  @override
  String get fieldEnrollment => 'Einschreibung';

  @override
  String get fieldSessionDate => 'Sitzungsdatum';

  @override
  String get fieldSessionDateInvalid => 'Format YYYY-MM-DD verwenden';

  @override
  String get fieldSurahNumber => 'Surah-Nummer';

  @override
  String get fieldAyahFrom => 'Ayah von';

  @override
  String get fieldAyahTo => 'Ayah bis';

  @override
  String get fieldGradeOptional => 'Note (optional)';

  @override
  String get fieldTajweedOptional => 'Tajweed-Punktzahl (optional)';

  @override
  String get fieldTeacherNotesOptional => 'Lehrernotizen (optional)';

  @override
  String get fieldStatus => 'Status';

  @override
  String get fieldScheduledStartOptional => 'Geplanter Start (optional)';

  @override
  String get fieldActualCheckInOptional => 'Tatsächlicher Check-in (optional)';

  @override
  String get fieldMinutesLateOptional => 'Verspätung Minuten (optional)';

  @override
  String get fieldAbsenceReasonOptional => 'Abwesenheitsgrund (optional)';

  @override
  String get createAttendanceSubtitle =>
      'Sitzungsstatus für eine Einschreibung';

  @override
  String get fieldCircleName => 'Kreisname';

  @override
  String get fieldCircleLevel => 'Niveau';

  @override
  String get fieldCircleType => 'Typ';

  @override
  String get fieldCircleStatusOptional => 'Status (optional)';

  @override
  String get fieldCapacityOptional => 'Kapazität (optional)';

  @override
  String get fieldStartTimeOptional => 'Startzeit (optional)';

  @override
  String get fieldEndTimeOptional => 'Endzeit (optional)';

  @override
  String get fieldDaysOfWeekOptional => 'Wochentage (optional)';

  @override
  String get fieldRoomOrLinkOptional => 'Raum oder Link (optional)';

  @override
  String get fieldLateThresholdOptional =>
      'Verspätungsschwelle Minuten (optional)';

  @override
  String get fieldMonthlyFeeOptional => 'Monatsgebühr (optional)';

  @override
  String get fieldNone => 'Keine';

  @override
  String get pickerHint => 'Auswählen';

  @override
  String get fieldChild => 'Kind';

  @override
  String get fieldMosque => 'Moschee';

  @override
  String get fieldStudent => 'Schüler';

  @override
  String get fieldCircle => 'Kreis';

  @override
  String get fieldReceiver => 'Empfänger';

  @override
  String get fieldMessage => 'Nachricht';

  @override
  String get fieldFullName => 'Vollständiger Name';

  @override
  String get fieldPhoneOptional => 'Telefon (optional)';

  @override
  String get fieldRole => 'Rolle';

  @override
  String get fieldSearch => 'Suche';

  @override
  String get fieldSearchUsers => 'Benutzer suchen';

  @override
  String get fieldUser => 'Benutzer';

  @override
  String get fieldMosqueName => 'Moscheename';

  @override
  String get fieldCity => 'Stadt';

  @override
  String get fieldState => 'Bundesland / Region';

  @override
  String get fieldAmount => 'Betrag';

  @override
  String get fieldDueDate => 'Fälligkeitsdatum';

  @override
  String get fieldAmountPaid => 'Gezahlter Betrag';

  @override
  String get fieldNotesOptional => 'Notizen (optional)';

  @override
  String get fieldTitle => 'Titel';

  @override
  String get fieldDescriptionOptional => 'Beschreibung (optional)';

  @override
  String get fieldGoalTitle => 'Zieltitel';

  @override
  String get fieldNationalIdOptional => 'Ausweisnummer (optional)';

  @override
  String get fieldSpecializationOptional => 'Spezialisierung (optional)';

  @override
  String get fieldCurrentPassword => 'Aktuelles Passwort';

  @override
  String get fieldNewPassword => 'Neues Passwort';

  @override
  String get registerTitle => 'Konto erstellen';

  @override
  String get registerSubmit => 'Registrieren';

  @override
  String get registerSuccess =>
      'Konto erstellt. Melde dich an, um fortzufahren.';

  @override
  String get registerCta => 'Konto erstellen';

  @override
  String get onboardingTitle => 'Einer Moschee beitreten';

  @override
  String get onboardingSuccess => 'Anfrage gespeichert';

  @override
  String get onboardingPending =>
      'Deine Beitrittsanfrage wartet auf die Freigabe der Moschee.';

  @override
  String get onboardingCancelRequest => 'Anfrage abbrechen';

  @override
  String get onboardingCreateMosque => 'Moschee erstellen';

  @override
  String get onboardingJoinExisting => 'Bestehender Moschee beitreten';

  @override
  String get onboardingSearchMosque => 'Moscheen suchen';

  @override
  String get onboardingRequestJoin => 'Beitritt anfragen';

  @override
  String get inviteCodesTitle => 'Einladungscodes';

  @override
  String get approve => 'Freigeben';

  @override
  String get reject => 'Ablehnen';

  @override
  String get circleChatTitle => 'Kreis-Chat';

  @override
  String get sendMessage => 'Senden';

  @override
  String get markRead => 'Als gelesen markieren';

  @override
  String get createPaymentTitle => 'Neue Zahlung';

  @override
  String get editPaymentTitle => 'Zahlung bearbeiten';

  @override
  String get createEnrollmentTitle => 'Neue Einschreibung';

  @override
  String get createEnrollmentSubmit => 'Schüler einschreiben';

  @override
  String get awardAchievementTitle => 'Erfolg vergeben';

  @override
  String get awardAchievementSubmit => 'Vergeben';

  @override
  String get generateReportTitle => 'Bericht erzeugen';

  @override
  String get generateReportSubmit => 'Erzeugen';

  @override
  String get goalsTitle => 'Ziele';

  @override
  String get createGoal => 'Ziel hinzufügen';

  @override
  String get markComplete => 'Als erledigt markieren';

  @override
  String get changePasswordTitle => 'Passwort ändern';

  @override
  String get changePasswordSubmit => 'Passwort aktualisieren';

  @override
  String get changePasswordSuccess => 'Passwort aktualisiert';

  @override
  String get profileSaved => 'Profil gespeichert';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get languageTitle => 'Sprache';

  @override
  String get circleRosterTitle => 'Kreisanwesenheit';

  @override
  String get createStudentTitle => 'Schüler hinzufügen';

  @override
  String get createTeacherTitle => 'Lehrer hinzufügen';

  @override
  String get createParentLinkTitle => 'Elternteil verknüpfen';

  @override
  String get createMosqueAdminTitle => 'Moschee-Admin zuweisen';

  @override
  String get searchAction => 'Suchen';

  @override
  String get editCircleTitle => 'Kreis bearbeiten';

  @override
  String get deleteAction => 'Löschen';

  @override
  String get showInviteCodes => 'Einladungscodes anzeigen';

  @override
  String get rotateInviteCodes => 'Einladungscodes rotieren';

  @override
  String get copyAction => 'Kopieren';

  @override
  String get roleMosqueAdmin => 'Moschee-Admin';

  @override
  String get roleSuperAdmin => 'Super-Admin';

  @override
  String get openCircleChat => 'Chat öffnen';

  @override
  String get viewGoals => 'Ziele';

  @override
  String get linkAnotherChild => 'Weiteres Kind verknüpfen';

  @override
  String get recordOneAttendance => 'Einzelne Anwesenheit erfassen';

  @override
  String get sendNotificationTitle => 'Benachrichtigung senden';

  @override
  String get notificationTitleLabel => 'Titel der Benachrichtigung';

  @override
  String get notificationBodyLabel => 'Text der Benachrichtigung';

  @override
  String get fieldPaymentMethod => 'Zahlungsmethode';

  @override
  String get fieldPaymentCycle => 'Abrechnungszyklus';

  @override
  String get editMosque => 'Moschee bearbeiten';

  @override
  String get mosqueSaved => 'Moschee gespeichert';

  @override
  String get deleteConfirm => 'Diesen Datensatz löschen?';

  @override
  String get auditReasonTitle => 'Prüfgrund';

  @override
  String get auditReasonHint => 'Begründen Sie diese Super-Admin-Änderung';

  @override
  String get auditReasonSubmit => 'Weiter';

  @override
  String get auditReasonRequired =>
      'Geben Sie einen Prüfgrund mit mindestens 8 Zeichen ein.';

  @override
  String get inviteCodeAdmin => 'Admin-Einladung';

  @override
  String get inviteCodeTeacher => 'Lehrer-Einladung';

  @override
  String get inviteCodeStudent => 'Schüler-Einladung';

  @override
  String get onboardingContinue => 'Weiter';

  @override
  String get createMosqueTitle => 'Neue Moschee';

  @override
  String get createMosqueSubmit => 'Moschee erstellen';

  @override
  String get reactivateMosque => 'Moschee reaktivieren';

  @override
  String get deactivateMosque => 'Moschee deaktivieren';

  @override
  String get mosqueReactivated => 'Moschee reaktiviert';

  @override
  String get fieldMedicalNotesOptional => 'Medizinische Notizen (optional)';

  @override
  String get fieldMemorizedJuzOptional => 'Auswendig gelernte Juz (optional)';

  @override
  String get fieldTimezoneOptional => 'Zeitzone (optional)';

  @override
  String get editStudentTitle => 'Schüler bearbeiten';

  @override
  String get editTeacherTitle => 'Lehrer bearbeiten';

  @override
  String get editParentLinkTitle => 'Elternverknüpfung bearbeiten';

  @override
  String get editMosqueAdminTitle => 'Moschee-Admin bearbeiten';

  @override
  String get fieldPermission => 'Berechtigung';

  @override
  String get fieldRelationship => 'Beziehung';

  @override
  String get fieldBioOptional => 'Bio (optional)';

  @override
  String get fieldAvailable => 'Verfügbar';

  @override
  String get fieldPrimary => 'Primär';

  @override
  String get regenerateParentInvite => 'Elterneinladung neu erzeugen';

  @override
  String get parentInviteCode => 'Elterneinladungscode';

  @override
  String get passwordMinLength => 'Mindestens 8 Zeichen verwenden';

  @override
  String get fieldAudioUrlOptional => 'Audio-URL (optional)';

  @override
  String get fieldExcuseDocumentUrlOptional =>
      'URL des Entschuldigungsdokuments (optional)';

  @override
  String get memorizationNumbersInvalid => 'Sure und Ayat müssen Zahlen sein';

  @override
  String get fieldAbsenceReason => 'Abwesenheitsgrund';

  @override
  String get viewProgress => 'Fortschritt';

  @override
  String get viewAttendance => 'Anwesenheit';

  @override
  String get viewAchievements => 'Erfolge';

  @override
  String get takeCircleRoster => 'Anwesenheit erfassen';

  @override
  String get statusPresent => 'Anwesend';

  @override
  String get statusLate => 'Verspätet';

  @override
  String get statusAbsent => 'Abwesend';

  @override
  String get statusExcused => 'Entschuldigt';

  @override
  String get statusHoliday => 'Feiertag';

  @override
  String get reasonSick => 'Krank';

  @override
  String get reasonFamily => 'Familie';

  @override
  String get reasonTravel => 'Reise';

  @override
  String get reasonPersonal => 'Persönlich';

  @override
  String get reasonOther => 'Sonstiges';

  @override
  String get fieldAllChildren => 'Alle Kinder';

  @override
  String get travelerName => 'Reisender';

  @override
  String get couldNotRegister => 'Registrierung fehlgeschlagen';

  @override
  String get couldNotChangePassword => 'Passwort konnte nicht geändert werden';

  @override
  String get couldNotPreviewInvite => 'Einladung konnte nicht geprüft werden';

  @override
  String get couldNotJoin => 'Beitritt fehlgeschlagen';

  @override
  String get couldNotCreateCircle => 'Kreis konnte nicht erstellt werden';

  @override
  String get couldNotCreateMemorization =>
      'Auswendiglernsitzung konnte nicht erstellt werden';

  @override
  String get couldNotUpdate => 'Aktualisierung fehlgeschlagen';

  @override
  String get couldNotRecordAttendance =>
      'Anwesenheit konnte nicht erfasst werden';

  @override
  String get couldNotSubmitExcuse =>
      'Entschuldigung konnte nicht gesendet werden';

  @override
  String get statusActive => 'Aktiv';

  @override
  String get statusPending => 'Ausstehend';

  @override
  String get statusRejected => 'Abgelehnt';

  @override
  String get statusCompleted => 'Abgeschlossen';

  @override
  String get statusInProgress => 'In Bearbeitung';

  @override
  String get statusPlanning => 'Planung';

  @override
  String get statusPaused => 'Pausiert';

  @override
  String get statusEnded => 'Beendet';

  @override
  String get statusArchived => 'Archiviert';

  @override
  String get statusCancelled => 'Abgebrochen';

  @override
  String get statusPaid => 'Bezahlt';

  @override
  String get statusPartial => 'Teilweise';

  @override
  String get statusOverdue => 'Überfällig';

  @override
  String get statusWaived => 'Erlassen';

  @override
  String get statusRefunded => 'Erstattet';

  @override
  String get statusSent => 'Gesendet';

  @override
  String get levelBeginner => 'Anfänger';

  @override
  String get levelIntermediate => 'Mittelstufe';

  @override
  String get levelAdvanced => 'Fortgeschritten';

  @override
  String get levelMemorization => 'Auswendiglernen';

  @override
  String get levelIjazah => 'Ijazah';

  @override
  String get typeInPerson => 'Präsenz';

  @override
  String get typeOnline => 'Online';

  @override
  String get typeHybrid => 'Hybrid';

  @override
  String get gradeExcellent => 'Ausgezeichnet';

  @override
  String get gradeVeryGood => 'Sehr gut';

  @override
  String get gradeGood => 'Gut';

  @override
  String get gradeAcceptable => 'Akzeptabel';

  @override
  String get gradeFair => 'Ausreichend';

  @override
  String get gradePoor => 'Schwach';

  @override
  String get methodCash => 'Bar';

  @override
  String get methodBankTransfer => 'Überweisung';

  @override
  String get methodCard => 'Karte';

  @override
  String get methodOnline => 'Online-Zahlung';

  @override
  String get methodOther => 'Andere Zahlungsart';

  @override
  String get cycleMonthly => 'Monatlich';

  @override
  String get cycleQuarterly => 'Vierteljährlich';

  @override
  String get cycleSemester => 'Semester';

  @override
  String get cycleAnnual => 'Jährlich';

  @override
  String get cycleOneTime => 'Einmalig';

  @override
  String get permissionFullAccess => 'Voller Zugriff';

  @override
  String get permissionManageTeachers => 'Lehrer verwalten';

  @override
  String get permissionManageStudents => 'Schüler verwalten';

  @override
  String get permissionManageCircles => 'Kreise verwalten';

  @override
  String get permissionManagePayments => 'Zahlungen verwalten';

  @override
  String get permissionViewReports => 'Berichte ansehen';

  @override
  String get reportAttendanceSummary => 'Anwesenheitsübersicht';

  @override
  String get reportFinancial => 'Finanzen';

  @override
  String get reportStudentProgress => 'Schülerfortschritt';

  @override
  String get reportTeacherPerformance => 'Lehrerleistung';

  @override
  String get reportEnrollment => 'Einschreibung';

  @override
  String get achievementAttendance => 'Anwesenheit';

  @override
  String get achievementMemorization => 'Auswendiglern-Meilenstein';

  @override
  String get achievementRecitation => 'Rezitation';

  @override
  String get achievementCompetition => 'Wettbewerb';

  @override
  String get achievementMilestone => 'Meilenstein';

  @override
  String get channelInApp => 'In der App';

  @override
  String get channelEmail => 'E-Mail';

  @override
  String get channelSms => 'SMS';

  @override
  String get channelPush => 'Push';

  @override
  String get fieldFilters => 'Filter';

  @override
  String get fieldFiltersHint => 'Optionale JSON-Filter';

  @override
  String get fieldTargetSurah => 'Ziel-Sure (optional)';

  @override
  String get fieldTargetJuz => 'Ziel-Dschuz (optional)';

  @override
  String get invalidDate => 'Datum im Format JJJJ-MM-TT eingeben';

  @override
  String get invalidTime => 'Uhrzeit im Format HH:mm eingeben';

  @override
  String get confirmPasswordLabel => 'Passwort bestätigen';

  @override
  String get passwordsDoNotMatch => 'Passwörter stimmen nicht überein';

  @override
  String get fieldGenderOptional => 'Geschlecht (optional)';

  @override
  String get genderMale => 'Männlich';

  @override
  String get genderFemale => 'Weiblich';

  @override
  String get fieldDateOfBirthOptional => 'Geburtsdatum (optional)';

  @override
  String get couldNotMarkRead => 'Konnte nicht als gelesen markiert werden';

  @override
  String onboardingPendingMosque(String mosque) {
    return 'Warten auf Freigabe von $mosque';
  }

  @override
  String juzTitle(String number) {
    return 'Dschuz $number';
  }

  @override
  String get fieldCountry => 'Land';

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'AD': 'Andorra',
      'AE': 'Vereinigte Arabische Emirate',
      'AF': 'Afghanistan',
      'AG': 'Antigua und Barbuda',
      'AI': 'Anguilla',
      'AL': 'Albanien',
      'AM': 'Armenien',
      'AO': 'Angola',
      'AQ': 'Antarktis',
      'AR': 'Argentinien',
      'AS': 'Amerikanisch-Samoa',
      'AT': 'Österreich',
      'AU': 'Australien',
      'AW': 'Aruba',
      'AX': 'Ålandinseln',
      'AZ': 'Aserbaidschan',
      'BA': 'Bosnien und Herzegowina',
      'BB': 'Barbados',
      'BD': 'Bangladesch',
      'BE': 'Belgien',
      'BF': 'Burkina Faso',
      'BG': 'Bulgarien',
      'BH': 'Bahrain',
      'BI': 'Burundi',
      'BJ': 'Benin',
      'BL': 'St. Barthélemy',
      'BM': 'Bermuda',
      'BN': 'Brunei Darussalam',
      'BO': 'Bolivien',
      'BQ': 'Karibische Niederlande',
      'BR': 'Brasilien',
      'BS': 'Bahamas',
      'BT': 'Bhutan',
      'BV': 'Bouvetinsel',
      'BW': 'Botsuana',
      'BY': 'Belarus',
      'BZ': 'Belize',
      'CA': 'Kanada',
      'CC': 'Kokosinseln',
      'CD': 'Kongo-Kinshasa',
      'CF': 'Zentralafrikanische Republik',
      'CG': 'Kongo-Brazzaville',
      'CH': 'Schweiz',
      'CI': 'Côte d’Ivoire',
      'CK': 'Cookinseln',
      'CL': 'Chile',
      'CM': 'Kamerun',
      'CN': 'China',
      'CO': 'Kolumbien',
      'CR': 'Costa Rica',
      'CU': 'Kuba',
      'CV': 'Cabo Verde',
      'CW': 'Curaçao',
      'CX': 'Weihnachtsinsel',
      'CY': 'Zypern',
      'CZ': 'Tschechien',
      'DE': 'Deutschland',
      'DJ': 'Dschibuti',
      'DK': 'Dänemark',
      'DM': 'Dominica',
      'DO': 'Dominikanische Republik',
      'DZ': 'Algerien',
      'EC': 'Ecuador',
      'EE': 'Estland',
      'EG': 'Ägypten',
      'EH': 'Westsahara',
      'ER': 'Eritrea',
      'ES': 'Spanien',
      'ET': 'Äthiopien',
      'FI': 'Finnland',
      'FJ': 'Fidschi',
      'FK': 'Falklandinseln',
      'FM': 'Mikronesien',
      'FO': 'Färöer',
      'FR': 'Frankreich',
      'GA': 'Gabun',
      'GB': 'Vereinigtes Königreich',
      'GD': 'Grenada',
      'GE': 'Georgien',
      'GF': 'Französisch-Guayana',
      'GG': 'Guernsey',
      'GH': 'Ghana',
      'GI': 'Gibraltar',
      'GL': 'Grönland',
      'GM': 'Gambia',
      'GN': 'Guinea',
      'GP': 'Guadeloupe',
      'GQ': 'Äquatorialguinea',
      'GR': 'Griechenland',
      'GS': 'Südgeorgien und die Südlichen Sandwichinseln',
      'GT': 'Guatemala',
      'GU': 'Guam',
      'GW': 'Guinea-Bissau',
      'GY': 'Guyana',
      'HK': 'Sonderverwaltungsregion Hongkong',
      'HM': 'Heard und McDonaldinseln',
      'HN': 'Honduras',
      'HR': 'Kroatien',
      'HT': 'Haiti',
      'HU': 'Ungarn',
      'ID': 'Indonesien',
      'IE': 'Irland',
      'IL': 'Israel',
      'IM': 'Isle of Man',
      'IN': 'Indien',
      'IO': 'Britisches Territorium im Indischen Ozean',
      'IQ': 'Irak',
      'IR': 'Iran',
      'IS': 'Island',
      'IT': 'Italien',
      'JE': 'Jersey',
      'JM': 'Jamaika',
      'JO': 'Jordanien',
      'JP': 'Japan',
      'KE': 'Kenia',
      'KG': 'Kirgisistan',
      'KH': 'Kambodscha',
      'KI': 'Kiribati',
      'KM': 'Komoren',
      'KN': 'St. Kitts und Nevis',
      'KP': 'Nordkorea',
      'KR': 'Südkorea',
      'KW': 'Kuwait',
      'KY': 'Kaimaninseln',
      'KZ': 'Kasachstan',
      'LA': 'Laos',
      'LB': 'Libanon',
      'LC': 'St. Lucia',
      'LI': 'Liechtenstein',
      'LK': 'Sri Lanka',
      'LR': 'Liberia',
      'LS': 'Lesotho',
      'LT': 'Litauen',
      'LU': 'Luxemburg',
      'LV': 'Lettland',
      'LY': 'Libyen',
      'MA': 'Marokko',
      'MC': 'Monaco',
      'MD': 'Republik Moldau',
      'ME': 'Montenegro',
      'MF': 'St. Martin',
      'MG': 'Madagaskar',
      'MH': 'Marshallinseln',
      'MK': 'Nordmazedonien',
      'ML': 'Mali',
      'MM': 'Myanmar',
      'MN': 'Mongolei',
      'MO': 'Sonderverwaltungsregion Macau',
      'MP': 'Nördliche Marianen',
      'MQ': 'Martinique',
      'MR': 'Mauretanien',
      'MS': 'Montserrat',
      'MT': 'Malta',
      'MU': 'Mauritius',
      'MV': 'Malediven',
      'MW': 'Malawi',
      'MX': 'Mexiko',
      'MY': 'Malaysia',
      'MZ': 'Mosambik',
      'NA': 'Namibia',
      'NC': 'Neukaledonien',
      'NE': 'Niger',
      'NF': 'Norfolkinsel',
      'NG': 'Nigeria',
      'NI': 'Nicaragua',
      'NL': 'Niederlande',
      'NO': 'Norwegen',
      'NP': 'Nepal',
      'NR': 'Nauru',
      'NU': 'Niue',
      'NZ': 'Neuseeland',
      'OM': 'Oman',
      'PA': 'Panama',
      'PE': 'Peru',
      'PF': 'Französisch-Polynesien',
      'PG': 'Papua-Neuguinea',
      'PH': 'Philippinen',
      'PK': 'Pakistan',
      'PL': 'Polen',
      'PM': 'St. Pierre und Miquelon',
      'PN': 'Pitcairninseln',
      'PR': 'Puerto Rico',
      'PS': 'Palästinensische Autonomiegebiete',
      'PT': 'Portugal',
      'PW': 'Palau',
      'PY': 'Paraguay',
      'QA': 'Katar',
      'RE': 'Réunion',
      'RO': 'Rumänien',
      'RS': 'Serbien',
      'RU': 'Russland',
      'RW': 'Ruanda',
      'SA': 'Saudi-Arabien',
      'SB': 'Salomonen',
      'SC': 'Seychellen',
      'SD': 'Sudan',
      'SE': 'Schweden',
      'SG': 'Singapur',
      'SH': 'St. Helena',
      'SI': 'Slowenien',
      'SJ': 'Spitzbergen und Jan Mayen',
      'SK': 'Slowakei',
      'SL': 'Sierra Leone',
      'SM': 'San Marino',
      'SN': 'Senegal',
      'SO': 'Somalia',
      'SR': 'Suriname',
      'SS': 'Südsudan',
      'ST': 'São Tomé und Príncipe',
      'SV': 'El Salvador',
      'SX': 'Sint Maarten',
      'SY': 'Syrien',
      'SZ': 'Eswatini',
      'TC': 'Turks- und Caicosinseln',
      'TD': 'Tschad',
      'TF': 'Französische Süd- und Antarktisgebiete',
      'TG': 'Togo',
      'TH': 'Thailand',
      'TJ': 'Tadschikistan',
      'TK': 'Tokelau',
      'TL': 'Timor-Leste',
      'TM': 'Turkmenistan',
      'TN': 'Tunesien',
      'TO': 'Tonga',
      'TR': 'Türkei',
      'TT': 'Trinidad und Tobago',
      'TV': 'Tuvalu',
      'TW': 'Taiwan',
      'TZ': 'Tansania',
      'UA': 'Ukraine',
      'UG': 'Uganda',
      'UM': 'Amerikanische Überseeinseln',
      'US': 'Vereinigte Staaten',
      'UY': 'Uruguay',
      'UZ': 'Usbekistan',
      'VA': 'Vatikanstadt',
      'VC': 'St. Vincent und die Grenadinen',
      'VE': 'Venezuela',
      'VG': 'Britische Jungferninseln',
      'VI': 'Amerikanische Jungferninseln',
      'VN': 'Vietnam',
      'VU': 'Vanuatu',
      'WF': 'Wallis und Futuna',
      'WS': 'Samoa',
      'YE': 'Jemen',
      'YT': 'Mayotte',
      'ZA': 'Südafrika',
      'ZM': 'Sambia',
      'ZW': 'Simbabwe',
      'other': '$code',
    });
    return '$_temp0';
  }

  @override
  String get onboardingInvitePrefill => 'Einladungscode aus deinem Link';

  @override
  String get adminStatStudents => 'Schüler';

  @override
  String get adminStatCircles => 'Kreise';

  @override
  String get adminStatPendingEnrollments => 'Ausstehende Einschreibungen';

  @override
  String get adminStatOverduePayments => 'Überfällige Zahlungen';

  @override
  String surahTitle(String number) {
    return 'Sure $number';
  }

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get hidePassword => 'Passwort verbergen';

  @override
  String get registerSubtitle => 'Beginne deinen Weg mit Darb';

  @override
  String get pasteInviteCode => 'Code einfügen';

  @override
  String get changePasswordLead => 'Wähle ein neues Passwort für dieses Konto.';

  @override
  String get onboardingHaveCode => 'Ich habe einen Code';

  @override
  String get onboardingFindMosque => 'Moschee finden';

  @override
  String get onboardingPendingNext =>
      'Eine Moscheeleitung prüft deine Anfrage. Du kannst sie währenddessen abbrechen.';

  @override
  String get onboardingPendingStatus => 'Wartend';

  @override
  String get onboardingSearchEmpty =>
      'Versuche einen anderen Namen, eine andere Stadt oder ein anderes Land.';

  @override
  String get haveAccountCta => 'Schon ein Konto? Anmelden';

  @override
  String get clearAction => 'Leeren';

  @override
  String get chooseDate => 'Datum wählen';

  @override
  String get chooseTime => 'Uhrzeit wählen';

  @override
  String get noResults => 'Keine Treffer';

  @override
  String get loadingLabel => 'Wird geladen';

  @override
  String get codeCopied => 'Code kopiert';

  @override
  String get sectionDetails => 'Details';

  @override
  String get sectionSchedule => 'Zeitplan';

  @override
  String get sectionOptional => 'Optionale Angaben';

  @override
  String get sectionActions => 'Aktionen';

  @override
  String get sectionIdentity => 'Angaben';

  @override
  String get sectionPlace => 'Ort und Grenzen';

  @override
  String get sectionLocation => 'Ort';

  @override
  String get sectionWhen => 'Zeitpunkt';

  @override
  String get sectionHow => 'Zahlungsweise';

  @override
  String get sectionMessage => 'Nachricht';

  @override
  String get sectionReportKind => 'Berichtsart';

  @override
  String get searchUsersEmpty => 'Keine passenden Nutzer';

  @override
  String get daySunShort => 'So';

  @override
  String get dayMonShort => 'Mo';

  @override
  String get dayTueShort => 'Di';

  @override
  String get dayWedShort => 'Mi';

  @override
  String get dayThuShort => 'Do';

  @override
  String get dayFriShort => 'Fr';

  @override
  String get daySatShort => 'Sa';

  @override
  String get moreGroupLearning => 'Lernen';

  @override
  String get moreGroupPeople => 'Personen';

  @override
  String get moreGroupManagement => 'Verwaltung';

  @override
  String get moreGroupAccount => 'Konto';

  @override
  String get homeAllAreas => 'Alles Weitere';

  @override
  String get homeGreetingLead => 'Assalamu alaikum';

  @override
  String get homeOpenProfile => 'Profil öffnen';

  @override
  String get homeTakeAttendance => 'Anwesenheit aufnehmen';

  @override
  String homeGoalsFor(String name) {
    return 'Ziele von $name';
  }

  @override
  String get languageNameEnglish => 'English';

  @override
  String get languageNameArabic => 'العربية';

  @override
  String get languageNameGerman => 'Deutsch';

  @override
  String get languageSelected => 'Ausgewählt';

  @override
  String get adminEmptyJoinRequests => 'Keine offenen Beitrittsanfragen';

  @override
  String get adminStuckPendingEnrollment => 'Einschreibung wartet';

  @override
  String get chatEmpty => 'Noch keine Nachrichten';

  @override
  String get chatEmptyHint => 'Schreib die erste Nachricht für diesen Kreis.';

  @override
  String get chatComposerHint => 'Nachricht schreiben';

  @override
  String get chatYou => 'Du';

  @override
  String get statusRead => 'Gelesen';

  @override
  String get statusDelivered => 'Zugestellt';

  @override
  String get statusFailed => 'Fehlgeschlagen';

  @override
  String get statusWithdrawn => 'Ausgetreten';

  @override
  String get statusApproved => 'Genehmigt';

  @override
  String get statusUnknown => 'Unbekannter Status';

  @override
  String get fieldOther => 'Sonstiges';

  @override
  String ayahRange(String range) {
    return 'Aya $range';
  }

  @override
  String get fieldName => 'Name';

  @override
  String get fieldGrade => 'Note';

  @override
  String get fieldTajweedScore => 'Tajweed-Punktzahl';

  @override
  String get fieldTeacherNotes => 'Lehrernotizen';

  @override
  String get fieldScheduledStart => 'Geplanter Start';

  @override
  String get fieldActualCheckIn => 'Tatsächlicher Check-in';

  @override
  String get fieldMinutesLate => 'Verspätung in Minuten';

  @override
  String get fieldCapacity => 'Kapazität';

  @override
  String get fieldStartTime => 'Startzeit';

  @override
  String get fieldEndTime => 'Endzeit';

  @override
  String get fieldDaysOfWeek => 'Wochentage';

  @override
  String get fieldRoomOrLink => 'Raum oder Link';

  @override
  String get fieldPhone => 'Telefon';

  @override
  String get fieldNationalId => 'Ausweisnummer';

  @override
  String get fieldSpecialization => 'Spezialisierung';

  @override
  String get fieldMedicalNotes => 'Medizinische Notizen';

  @override
  String get fieldMemorizedJuz => 'Auswendig gelernte Juz';

  @override
  String get fieldTimezone => 'Zeitzone';

  @override
  String get fieldBio => 'Bio';

  @override
  String get fieldDescription => 'Beschreibung';

  @override
  String get fieldNotes => 'Notizen';

  @override
  String get fieldAudioUrl => 'Audio-URL';

  @override
  String get fieldGender => 'Geschlecht';

  @override
  String get fieldDateOfBirth => 'Geburtsdatum';

  @override
  String get fieldChannel => 'Kanal';

  @override
  String get fieldContent => 'Nachricht';

  @override
  String get fieldCreatedAt => 'Erstellt';

  @override
  String get fieldUpdatedAt => 'Aktualisiert';

  @override
  String get fieldUserName => 'Benutzername';

  @override
  String get fieldParentName => 'Elternteil';

  @override
  String get fieldBody => 'Nachricht';

  @override
  String get fieldSenderName => 'Von';

  @override
  String get fieldReceiverName => 'An';

  @override
  String get fieldActive => 'Aktiv';

  @override
  String get fieldLastLogin => 'Letzte Anmeldung';

  @override
  String get fieldYearsExperience => 'Jahre Erfahrung';

  @override
  String get fieldIjazahChain => 'Ijazah-Kette';

  @override
  String get fieldJoinedAt => 'Beigetreten';

  @override
  String get fieldTotalAbsences => 'Fehlzeiten insgesamt';

  @override
  String get fieldTotalLateArrivals => 'Verspätungen insgesamt';

  @override
  String get fieldEnrolledAt => 'Eingeschrieben';

  @override
  String get fieldDiscount => 'Rabatt';

  @override
  String get fieldPaidDate => 'Bezahlt am';

  @override
  String get fieldReceiptUrl => 'Beleg';

  @override
  String get fieldGeneratedAt => 'Erstellt';

  @override
  String get fieldFileUrl => 'Datei';

  @override
  String get fieldReceivesNotifications => 'Erhält Mitteilungen';

  @override
  String get fieldSentAt => 'Gesendet';

  @override
  String get fieldDeliveredAt => 'Zugestellt';

  @override
  String get fieldMetadata => 'Weitere Angaben';

  @override
  String get fieldPrimaryAdmin => 'Hauptverwaltung';

  @override
  String get fieldAssignedAt => 'Zugewiesen';

  @override
  String get fieldPostalCode => 'Postleitzahl';

  @override
  String get fieldStreet => 'Straße';

  @override
  String get fieldHouseNumber => 'Hausnummer';

  @override
  String get fieldLogoUrl => 'Logo';

  @override
  String get fieldSettings => 'Einstellungen';

  @override
  String get fieldReviewedAt => 'Geprüft';

  @override
  String get fieldLateThreshold => 'Verspätungsschwelle (Minuten)';

  @override
  String get fieldMonthlyFee => 'Monatsgebühr';

  @override
  String get fieldParentNotified => 'Eltern benachrichtigt';

  @override
  String get fieldExcuseDocumentUrl => 'Entschuldigungsdokument';

  @override
  String get fieldBadgeUrl => 'Abzeichen';

  @override
  String get fieldAwardedDate => 'Verliehen';

  @override
  String get fieldCompletedDate => 'Abgeschlossen';

  @override
  String get fieldEnrolledDate => 'Eingeschrieben';

  @override
  String get fieldWithdrawnDate => 'Ausgetreten';

  @override
  String get fieldTargetSurahDetail => 'Ziel-Sure';

  @override
  String get fieldTargetJuzDetail => 'Ziel-Dschuz';

  @override
  String get fieldAvatarUrl => 'Foto';

  @override
  String get fieldSummary => 'Zusammenfassung';

  @override
  String get fieldKind => 'Art';

  @override
  String get fieldReadAt => 'Gelesen';

  @override
  String get fieldDensityScore => 'Dichtewert';

  @override
  String get fieldRecordedBy => 'Erfasst von';

  @override
  String get fieldAwardedBy => 'Verliehen von';

  @override
  String get fieldAssignedBy => 'Zugewiesen von';

  @override
  String get fieldApprovedBy => 'Freigegeben von';

  @override
  String get fieldGeneratedBy => 'Erstellt von';

  @override
  String get fieldSetBy => 'Gesetzt von';

  @override
  String get valueYes => 'Ja';

  @override
  String get valueNo => 'Nein';

  @override
  String get relationshipFather => 'Vater';

  @override
  String get relationshipMother => 'Mutter';

  @override
  String get relationshipGuardian => 'Erziehungsberechtigte Person';

  @override
  String get relationshipOther => 'Andere';

  @override
  String get chatToday => 'Heute';

  @override
  String get chatYesterday => 'Gestern';

  @override
  String get chatChooseReceiver => 'Wähle, wer diese Nachricht erhält';

  @override
  String get notificationUnread => 'Ungelesen';

  @override
  String juzPathLabel(int count) {
    return '$count von 30 Dschuz';
  }

  @override
  String get deleteConfirmTitle => 'Diesen Eintrag löschen?';

  @override
  String get deactivateMosqueTitle => 'Diese Moschee deaktivieren?';

  @override
  String get goalsEmpty => 'Noch keine Ziele';

  @override
  String get goalsEmptyHint => 'Ziele für diesen Schüler erscheinen hier.';

  @override
  String get adminOverview => 'Überblick';

  @override
  String get adminJoinRequests => 'Beitrittsanfragen';

  @override
  String get adminNeedsAttention => 'Handlungsbedarf';

  @override
  String rosterPresentCount(int present, int total) {
    return '$present von $total anwesend';
  }

  @override
  String get rosterEmptyTitle => 'Keine Schüler in diesem Kreis';

  @override
  String get rosterEmptyHint =>
      'Sobald Schüler eingeschrieben sind, kannst du hier die Anwesenheit setzen.';

  @override
  String get rosterNoCircleTitle => 'Kein Kreis für die Anwesenheit';

  @override
  String get rosterNoCircleHint =>
      'Lege zuerst einen Kreis an oder wähle eine andere Moschee.';

  @override
  String rosterStatusSemantics(String name, String status) {
    return '$name, $status';
  }

  @override
  String get sectionWho => 'Personen';

  @override
  String get sectionPassage => 'Abschnitt';

  @override
  String get excuseSubtitle => 'Sag uns, warum dieser Termin gefehlt hat.';

  @override
  String stepOf(int current, int total) {
    return '$current von $total';
  }
}
