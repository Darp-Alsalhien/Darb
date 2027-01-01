/// Hide internal UUID identifiers on catalog detail, while keeping
/// human fields such as `nationalId`.
bool hideCatalogDetailField(String key, String value) {
  if (key == 'id') return true;
  // Shown as the "waiting" status, not as facts.
  if (key == 'selfReported' || key == 'verified') return true;
  if (key == 'nationalId') return false;
  if (key.endsWith('Id') || key.endsWith('.id')) return true;
  return RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  ).hasMatch(value);
}
