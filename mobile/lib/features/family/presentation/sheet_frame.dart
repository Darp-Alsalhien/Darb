import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme_tokens.dart';
import '../../../core/ui/darb_metrics.dart';

/// A bottom sheet above the tab bar that scrolls on short screens.
Future<T?> showFamilySheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppThemeTokens.of(context).surface,
      showDragHandle: true,
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          DarbSpace.pageGutter,
          0,
          DarbSpace.pageGutter,
          DarbSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: builder(context),
      ),
    );
