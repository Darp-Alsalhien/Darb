import 'package:darb_mobile/app/theme/app_theme.dart';
import 'package:darb_mobile/app/theme/app_theme_id.dart';
import 'package:darb_mobile/core/ui/darb_avatar.dart';
import 'package:darb_mobile/core/ui/darb_card.dart';
import 'package:darb_mobile/core/ui/darb_chrome.dart';
import 'package:darb_mobile/core/ui/darb_feedback.dart';
import 'package:darb_mobile/core/ui/darb_fields.dart';
import 'package:darb_mobile/core/ui/darb_list.dart';
import 'package:darb_mobile/core/ui/darb_mark.dart';
import 'package:darb_mobile/core/ui/darb_status.dart';
import 'package:darb_mobile/core/ui/entity_picker_field.dart';
import 'package:darb_mobile/core/ui/invite_codes_card.dart';
import 'package:darb_mobile/core/ui/lantern_form.dart';
import 'package:darb_mobile/features/auth/presentation/widgets/lantern_sky_background.dart';
import 'package:darb_mobile/features/lookups/domain/entities/lookup_option.dart';
import 'package:darb_mobile/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const locales = [Locale('en'), Locale('de'), Locale('ar')];
  const themes = [AppThemeId.sanctuaryDay, AppThemeId.sanctuaryNight];

  for (final locale in locales) {
    for (final themeId in themes) {
      testWidgets(
        'shared components fit 320x568 at 1.3 ${locale.languageCode} $themeId',
        (tester) async {
          tester.view.physicalSize = const Size(320, 568);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final date = TextEditingController(text: '2026-12-24');
          final time = TextEditingController(text: '08:30');
          final field = TextEditingController(text: 'Darb');
          addTearDown(date.dispose);
          addTearDown(time.dispose);
          addTearDown(field.dispose);

          await tester.pumpWidget(
            MaterialApp(
                locale: locale,
                theme: AppTheme.build(themeId, locale: locale),
                localizationsDelegates:
                    AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) {
                  return MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      textScaler: const TextScaler.linear(1.3),
                    ),
                    child: child ?? const SizedBox.shrink(),
                  );
                },
                home: LanternSkyBackground(
                  child: LanternPage(
                    title: 'Darb',
                    bottomBar: LanternSubmitButton(
                      label: 'Save',
                      onPressed: () {},
                    ),
                    child: ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const DarbMark(size: 48),
                        const LanternGlow(
                          radius: 72,
                          child: DarbMark(size: 40, onDark: true),
                        ),
                        const Nuqta(),
                        const NuqtaLoader(),
                        const NuqtaPath(total: 12, filled: 4),
                        const DarbCard(child: Text('Surface card')),
                        const DarbCard(
                          tone: DarbCardTone.sunken,
                          child: Text('Sunken card'),
                        ),
                        const DarbCard(
                          tone: DarbCardTone.hero,
                          child: Text('Hero card'),
                        ),
                        DarbGroup(
                          title: 'Details',
                          children: [
                            DarbTile(
                              leading: const DarbIconBadge(
                                icon: Icons.menu_book_outlined,
                              ),
                              title: 'A very long title that should wrap',
                              subtitle:
                                  'A long subtitle that also wraps instead of truncating',
                              chevron: true,
                              onTap: () {},
                            ),
                          ],
                        ),
                        const DarbSectionHeader(
                          title: 'Schedule',
                          caption: 'This week',
                        ),
                        const StatusPill(
                          label: 'Present',
                          tone: StatusTone.success,
                          icon: Icons.check,
                        ),
                        const DarbAvatar(name: 'Amina Yusuf'),
                        const DarbMessagePane(
                          icon: Icons.inbox_outlined,
                          title: 'Nothing here yet',
                          body: 'When data is available it will show up here.',
                          actionLabel: 'Retry',
                        ),
                        const DarbSkeletonList(rows: 2),
                        LanternField(controller: field, label: 'Name'),
                        DarbDateField(controller: date, label: 'Date'),
                        DarbTimeField(controller: time, label: 'Time'),
                        DarbChoiceField<String>(
                          label: 'Status',
                          values: const ['PRESENT', 'LATE'],
                          labelOf: (value) => value,
                          selected: 'PRESENT',
                          onChanged: (_) {},
                        ),
                        EntityPickerField(
                          label: 'Student',
                          options: const [
                            LookupOption(id: '1', label: 'Amina'),
                          ],
                          value: '1',
                          onChanged: (_) {},
                        ),
                        const InviteCodesCard(
                          codes: {
                            'adminInviteCode': 'ADM-100',
                            'teacherInviteCode': 'TEA-100',
                            'studentInviteCode': 'STU-100',
                          },
                        ),
                        const DarbEntrance(
                          index: 1,
                          child: Text('Entrance'),
                        ),
                      ],
                    ),
                  ),
                ),
            ),
          );

          await tester.pump();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
