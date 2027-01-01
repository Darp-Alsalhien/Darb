import 'package:equatable/equatable.dart';

import 'entities/journey.dart';

/// What the student had reached the last time they looked.
final class SeenProgress extends Equatable {
  const SeenProgress({
    required this.juz,
    required this.level,
    required this.badges,
  });

  factory SeenProgress.of(Journey journey) => SeenProgress(
    juz: journey.memorizedJuz,
    level: journey.level.number,
    badges: {
      for (final badge in journey.badges)
        if (badge.earned) badge.code,
    },
  );

  final int juz;
  final int level;
  final Set<String> badges;

  @override
  List<Object?> get props => [juz, level, badges];
}

/// Something to celebrate. Only increases appear here.
final class Celebration extends Equatable {
  const Celebration({this.juz, this.level, this.badges = const []});

  final int? juz;
  final int? level;
  final List<String> badges;

  /// Null on the first visit ([seen] is null) and when nothing went up.
  static Celebration? between(SeenProgress? seen, SeenProgress now) {
    if (seen == null) return null;
    final juz = now.juz > seen.juz ? now.juz : null;
    final level = now.level > seen.level ? now.level : null;
    final badges = now.badges.difference(seen.badges).toList();
    if (juz == null && level == null && badges.isEmpty) return null;
    return Celebration(juz: juz, level: level, badges: badges);
  }

  @override
  List<Object?> get props => [juz, level, badges];
}
