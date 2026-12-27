import 'dart:io' show Platform;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:jade/core/storage/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

const _invalidAndroidId = '9774d56d682e549c';
const _deviceUuidNamespace = '6ba7b812-9dad-11d1-80b4-00c04fd430c8';

final class AndroidDeviceSnapshot {
  const AndroidDeviceSnapshot({
    required this.id,
    required this.manufacturer,
    required this.model,
    required this.board,
    required this.systemVersion,
  });

  final String id;
  final String manufacturer;
  final String model;
  final String board;
  final String systemVersion;
}

final class LoginDeviceParameters {
  const LoginDeviceParameters({
    required this.deviceUuid,
    required this.deviceName,
    required this.deviceModel,
    required this.systemVersion,
  });

  final String deviceUuid;
  final String deviceName;
  final String deviceModel;
  final String systemVersion;

  Map<String, String> toMap() => {
    'device_uuid': deviceUuid,
    'device_name': deviceName,
    'device_model': deviceModel,
    'platform': 'android',
    'system_version': systemVersion,
    'app_channel': 'official',
    'app_version': 'official',
    'app_version_number': '1.9.35',
  };
}

abstract interface class LoginDeviceParametersProvider {
  Future<LoginDeviceParameters> load();
}

abstract interface class AndroidDeviceSnapshotSource {
  Future<AndroidDeviceSnapshot> read();
}

abstract interface class DeviceUuidStore {
  String? read();
  Future<void> write(String value);
}

abstract interface class DeviceUuidGenerator {
  String v4();
  String v5(String namespace, String name);
}

final class DeviceInfoPlusAndroidSource implements AndroidDeviceSnapshotSource {
  DeviceInfoPlusAndroidSource({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  @override
  Future<AndroidDeviceSnapshot> read() async {
    final info = await _plugin.androidInfo;
    return AndroidDeviceSnapshot(
      id: info.id,
      manufacturer: info.manufacturer,
      model: info.model,
      board: info.board,
      systemVersion: info.version.release,
    );
  }
}

/// iOS 上的设备信息读取。
///
/// 官方客户端只有 Android 版，登录接口的 `device_*` 字段需要由客户端自己拼；
/// 在 iOS 上读 `androidInfo` 会直接抛错（且发生在发请求之前），因此这里用
/// `iosInfo` 组装等价快照。`platform` 仍沿用既有契约里的 `android` 值。
final class DeviceInfoPlusIosSource implements AndroidDeviceSnapshotSource {
  DeviceInfoPlusIosSource({DeviceInfoPlugin? plugin})
    : _plugin = plugin ?? DeviceInfoPlugin();

  final DeviceInfoPlugin _plugin;

  @override
  Future<AndroidDeviceSnapshot> read() async {
    final info = await _plugin.iosInfo;
    final machine = info.utsname.machine.trim();
    final modelName = info.model.trim();
    return AndroidDeviceSnapshot(
      id: (info.identifierForVendor ?? '').trim(),
      manufacturer: 'Apple',
      model: machine.isEmpty ? 'iPhone' : machine,
      board: modelName.isEmpty ? 'iPhone' : modelName,
      systemVersion: info.systemVersion.trim().isEmpty
          ? 'iOS'
          : info.systemVersion.trim(),
    );
  }
}

/// 任何平台信息读取失败时的兜底快照：宁可送一份粗略设备信息，也不能让
/// 登录请求因为取设备信息失败而彻底发不出去。
final class FallbackDeviceSnapshotSource implements AndroidDeviceSnapshotSource {
  const FallbackDeviceSnapshotSource();

  @override
  Future<AndroidDeviceSnapshot> read() async => const AndroidDeviceSnapshot(
    id: '',
    manufacturer: 'Apple',
    model: 'iPhone',
    board: 'iPhone',
    systemVersion: 'iOS',
  );
}

final class SharedPreferencesDeviceUuidStore implements DeviceUuidStore {
  const SharedPreferencesDeviceUuidStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? read() => _preferences.getString(StorageKeys.deviceUuid);

  @override
  Future<void> write(String value) async {
    final persisted = await _preferences.setString(
      StorageKeys.deviceUuid,
      value,
    );
    if (!persisted) {
      throw StateError('设备 UUID 持久化失败');
    }
  }
}

final class PackageDeviceUuidGenerator implements DeviceUuidGenerator {
  const PackageDeviceUuidGenerator();

  static const _uuid = Uuid();

  @override
  String v4() => _uuid.v4();

  @override
  String v5(String namespace, String name) => _uuid.v5(namespace, name);
}

final class LoginDeviceInfoService implements LoginDeviceParametersProvider {
  const LoginDeviceInfoService({
    required AndroidDeviceSnapshotSource source,
    required DeviceUuidStore store,
    required DeviceUuidGenerator generator,
  }) : _source = source,
       _store = store,
       _generator = generator;

  final AndroidDeviceSnapshotSource _source;
  final DeviceUuidStore _store;
  final DeviceUuidGenerator _generator;

  static Future<LoginDeviceInfoService> createDefault() async {
    final preferences = await SharedPreferences.getInstance();
    return LoginDeviceInfoService(
      source: _defaultSource(),
      store: SharedPreferencesDeviceUuidStore(preferences),
      generator: const PackageDeviceUuidGenerator(),
    );
  }

  static AndroidDeviceSnapshotSource _defaultSource() {
    try {
      if (Platform.isIOS) return DeviceInfoPlusIosSource();
      if (Platform.isAndroid) return DeviceInfoPlusAndroidSource();
    } catch (_) {
      // 平台判断失败时走兜底快照。
    }
    return const FallbackDeviceSnapshotSource();
  }

  @override
  Future<LoginDeviceParameters> load() async {
    var device = const AndroidDeviceSnapshot(
      id: '',
      manufacturer: 'Apple',
      model: 'iPhone',
      board: 'iPhone',
      systemVersion: 'iOS',
    );
    try {
      device = await _source.read();
    } catch (_) {
      // 取不到设备信息也要继续登录：退回兜底快照。
    }

    var deviceUuid = _store.read();
    if (deviceUuid == null || deviceUuid.isEmpty) {
      try {
        deviceUuid = device.id.isEmpty || device.id == _invalidAndroidId
            ? _generator.v4()
            : _generator.v5(_deviceUuidNamespace, device.id);
        await _store.write(deviceUuid);
      } catch (_) {
        deviceUuid = deviceUuid == null || deviceUuid.isEmpty
            ? _generator.v4()
            : deviceUuid;
      }
    }

    return LoginDeviceParameters(
      deviceUuid: deviceUuid,
      deviceName: device.manufacturer,
      deviceModel: '${device.model}/${device.board}',
      systemVersion: device.systemVersion,
    );
  }
}
