import 'package:shared_preferences/shared_preferences.dart';

import 'package:jade/core/storage/login_credential_store.dart';

/// 双写 [SecureValueStore]：优先走 Keychain（原始实现），同时把值镜像进
/// SharedPreferences。
///
/// 背景：在越狱/自签（TrollStore 安装）环境下 Keychain 写入可能“成功返回但不落地”，
/// 而会话迁移逻辑在写入后就会删掉 prefs 里的明文回退键，导致重启后登录态丢失。
/// 这里让读取在 Keychain 为空时回落到 prefs 镜像，写入两边同时进行，删除两边一起删。
final class MirrorSecureStore implements SecureValueStore {
  MirrorSecureStore(this._primary, this._prefs);

  final SecureValueStore _primary;
  final SharedPreferences _prefs;

  static const String _prefix = 'mirror.';

  String _mirrorKey(String key) => '$_prefix$key';

  @override
  Future<String?> read(String key) async {
    try {
      final value = await _primary.read(key);
      if (value != null && value.isNotEmpty) {
        // Keychain 有值则以它为准，同时补写镜像，避免镜像过期。
        await _prefs.setString(_mirrorKey(key), value);
        return value;
      }
    } catch (_) {
      // Keychain 不可用时静默回落。
    }
    return _prefs.getString(_mirrorKey(key));
  }

  @override
  Future<void> write(String key, String value) async {
    try {
      await _primary.write(key, value);
    } catch (_) {
      // 忽略 Keychain 写入失败，镜像仍然有效。
    }
    await _prefs.setString(_mirrorKey(key), value);
  }

  @override
  Future<void> delete(String key) async {
    try {
      await _primary.delete(key);
    } catch (_) {
      // 忽略。
    }
    await _prefs.remove(_mirrorKey(key));
  }
}
