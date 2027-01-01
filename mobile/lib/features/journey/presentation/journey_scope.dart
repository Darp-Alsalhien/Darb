import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../treasury/presentation/unlock_ceremony.dart';
import '../data/journey_seen_store.dart';
import '../domain/repositories/journey_repository.dart';
import 'journey_cubit.dart';
import 'widgets/celebration_dialog.dart';
import 'widgets/ceremony.dart';

/// Loads the journey of [studentId] and shows a due celebration over [builder].
class JourneyScope extends StatelessWidget {
  const JourneyScope({
    required this.studentId,
    required this.builder,
    super.key,
  });

  final String studentId;
  final Widget Function(BuildContext context, JourneyState state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(studentId),
      create: (_) => JourneyCubit(
        repository: getIt<JourneyRepository>(),
        seenStore: getIt<JourneySeenStore>(),
        studentId: studentId,
      )..load(),
      child: BlocConsumer<JourneyCubit, JourneyState>(
        listenWhen: (before, after) =>
            after is JourneyReady && after.celebration != null,
        listener: (context, state) async {
          final ready = state as JourneyReady;
          final celebration = ready.celebration!;
          if (celebration.juz != null) {
            await showLightingCeremony(
              context,
              juz: celebration.juz!,
              world: ready.journey.pathWorld,
              streak: ready.journey.currentStreak,
            );
          }
          // Then each new treasure assembles, one after the other.
          for (final code in celebration.badges) {
            if (!context.mounted) return;
            await showUnlockCeremony(context, code);
          }
          if (context.mounted) await showCelebration(context, celebration);
        },
        builder: builder,
      ),
    );
  }
}
