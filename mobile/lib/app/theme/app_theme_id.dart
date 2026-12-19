/// Named visual systems. Swap [AppThemeId] at the composition root —
/// feature widgets read [Theme.of] / [AppThemeTokens.of], never hard-code brand colors.
enum AppThemeId {
  /// Style B — Lantern Night (default).
  lanternNight,

  /// Style A — Pulse Grove (token stub; flesh out when product switches).
  pulseGrove,

  /// Style C — Living Zellij (token stub; flesh out when product switches).
  livingZellij,
}
