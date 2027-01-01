/// The scenery a student chose for their path. Every world has 30 stations.
enum PathWorld {
  valley('VALLEY'),
  stars('STARS'),
  garden('GARDEN'),
  sea('SEA'),
  summit('SUMMIT');

  const PathWorld(this.apiValue);

  final String apiValue;

  /// Missing and unknown values are [valley].
  static PathWorld parse(Object? raw) {
    for (final value in values) {
      if (value.apiValue == raw) return value;
    }
    return valley;
  }
}
