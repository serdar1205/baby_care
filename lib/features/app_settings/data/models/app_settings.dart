import 'package:equatable/equatable.dart';

/// Holiday decoration selected in the admin panel (`theme` field).
enum SeasonalTheme {
  none('default'),
  newYear('new_year'),
  march8('mart_8');

  const SeasonalTheme(this.apiValue);

  final String apiValue;

  /// Unknown or missing values fall back to [none], so a new theme added on
  /// the backend never breaks older app versions.
  static SeasonalTheme fromApi(Object? value) {
    final raw = value?.toString().trim().toLowerCase();
    for (final theme in values) {
      if (theme.apiValue == raw) return theme;
    }
    return none;
  }
}

class AppSettings extends Equatable {
  const AppSettings({this.showSubs = false, this.theme = SeasonalTheme.none});

  final bool showSubs;
  final SeasonalTheme theme;

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final map = data is Map<String, dynamic> ? data : json;
    return AppSettings(
      showSubs: _asBool(map['show_subs']),
      theme: SeasonalTheme.fromApi(map['theme']),
    );
  }

  static bool _asBool(Object? value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.toLowerCase();
      return lower == 'true' || lower == '1';
    }
    return false;
  }

  @override
  List<Object?> get props => [showSubs, theme];
}
