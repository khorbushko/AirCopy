enum DevicePlatform {
  macos,
  windows,
  android,
  ios,
  unknown;

  static DevicePlatform fromName(String? name) =>
      DevicePlatform.values.asNameMap()[name] ?? DevicePlatform.unknown;
}
