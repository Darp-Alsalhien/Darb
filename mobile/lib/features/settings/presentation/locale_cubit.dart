import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

final class LocaleCubit extends Cubit<Locale?> {
  LocaleCubit({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        super(null);

  static const _key = 'darb.locale';
  final FlutterSecureStorage _storage;

  Future<void> restore() async {
    final code = await _storage.read(key: _key);
    if (code == null || code.isEmpty) return;
    emit(Locale(code));
  }

  Future<void> setLocale(Locale? locale) async {
    emit(locale);
    if (locale == null) {
      await _storage.delete(key: _key);
    } else {
      await _storage.write(key: _key, value: locale.languageCode);
    }
  }
}
