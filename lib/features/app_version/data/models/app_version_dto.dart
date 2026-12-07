class AppVersionInfo {
  const AppVersionInfo({
    required this.platform,
    required this.currentVersion,
    required this.requiredVersion,
    required this.updateAvailable,
    required this.forceUpdate,
  });

  final String platform;
  final String currentVersion;
  final String requiredVersion;
  final bool updateAvailable;
  final bool forceUpdate;

  factory AppVersionInfo.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : json;
    return AppVersionInfo(
      platform: map['platform']?.toString() ?? '',
      currentVersion: map['current_version']?.toString() ?? '',
      requiredVersion: map['required_version']?.toString() ?? '',
      updateAvailable: _asBool(map['update_available']),
      forceUpdate: _asBool(map['force_update']),
    );
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.toLowerCase();
      return lower == 'true' || lower == '1';
    }
    return false;
  }
}
