import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_avatar.dart';
import '../../../core/ui/darb_list.dart';
import '../../../core/ui/darb_mark.dart';
import '../../../core/ui/darb_metrics.dart';
import '../../../core/ui/lantern_form.dart';
import '../../../l10n/app_localizations.dart';
import '../../lookups/domain/entities/lookup_option.dart';

/// Search row plus result tiles with a clear chosen state.
class UserSearchBlock extends StatelessWidget {
  const UserSearchBlock({
    required this.query,
    required this.users,
    required this.selectedId,
    required this.onSearch,
    required this.onSelected,
    this.searched = false,
    super.key,
  });

  final TextEditingController query;
  final List<LookupOption> users;
  final String? selectedId;
  final VoidCallback onSearch;
  final ValueChanged<LookupOption> onSelected;
  final bool searched;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = AppThemeTokens.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final stacked = constraints.maxWidth < 340 || scale > 1.15;
            final field = LanternField(
              controller: query,
              label: l10n.fieldSearchUsers,
              requiredField: false,
              textInputAction: TextInputAction.search,
              prefixIcon: const Icon(Icons.search),
            );
            final button = SizedBox(
              height: 52,
              width: stacked ? double.infinity : null,
              child: OutlinedButton(
                onPressed: onSearch,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(52, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                child: Text(l10n.searchAction),
              ),
            );
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  field,
                  const SizedBox(height: DarbSpace.xs),
                  button,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: field),
                const SizedBox(width: DarbSpace.xs),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: button,
                ),
              ],
            );
          },
        ),
        if (searched && users.isEmpty) ...[
          const SizedBox(height: DarbSpace.sm),
          Text(
            l10n.searchUsersEmpty,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: tokens.muted),
          ),
        ],
        if (users.isNotEmpty) ...[
          const SizedBox(height: DarbSpace.sm),
          DarbGroup(
            title: l10n.fieldUser,
            children: [
              for (final user in users)
                DarbTile(
                  leading: DarbAvatar(name: user.label),
                  title: user.label,
                  subtitle: user.subtitle,
                  trailing: user.id == selectedId
                      ? Nuqta(size: 8, color: tokens.gold)
                      : null,
                  onTap: () => onSelected(user),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
