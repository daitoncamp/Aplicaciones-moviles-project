import 'package:shared_preferences/shared_preferences.dart';

/// Preferencias locales y no sensibles del usuario.
///
/// No es una sesión autenticada: solo recuerda el nombre mostrado. Nunca se
/// guardan contraseñas ni tokens en preferencias simples.
class UserPreferences {
  UserPreferences(this._preferences);

  final SharedPreferencesAsync _preferences;

  static const _nameKey = 'user_name';
  static const defaultName = 'Estudiante';

  Future<String> readName() async =>
      await _preferences.getString(_nameKey) ?? defaultName;

  Future<void> saveName(String name) async {
    await _preferences.setString(_nameKey, name.trim());
  }
}
