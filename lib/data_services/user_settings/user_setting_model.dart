import 'package:equatable/equatable.dart';

class UserSettings extends Equatable {
  final String userId;
  final String? defaultLocationId;
  final double lowStockThreshold;
  final bool autoPrintReceipts;
  final String tableDensity;
  final String themeMode;
  final String printerType;

  const UserSettings({
    required this.userId,
    this.defaultLocationId,
    this.lowStockThreshold = 5,
    this.autoPrintReceipts = false,
    this.tableDensity = 'SPACIOUS',
    this.themeMode = 'SYSTEM',
    this.printerType = 'A4', //thermal_80mm,
  });

  // This is the "magic" that makes != work correctly
    @override
    List<Object?> get props => [
          lowStockThreshold,
          autoPrintReceipts,
          themeMode,
          printerType,
          tableDensity,
        ];

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      userId: json['user_id'],
      defaultLocationId: json['default_location_id'],
      lowStockThreshold: json['low_stock_threshold'] ?? 5.0,
      autoPrintReceipts: json['auto_print_receipts'] ?? false,
      tableDensity: json['table_density'] ?? 'SPACIOUS',
      themeMode: json['theme_mode'] ?? 'SYSTEM',
      printerType: json['printer_type'] ?? 'A4',
    );
  }

  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'default_location_id': defaultLocationId,
    'low_stock_threshold': lowStockThreshold,
    'auto_print_receipts': autoPrintReceipts,
    'table_density': tableDensity,
    'theme_mode': themeMode,
    'printer_type': printerType,
  };

  UserSettings copyWith({
    String? defaultLocationId,
    double? lowStockThreshold,
    bool? autoPrintReceipts,
    String? tableDensity,
    String? themeMode,
    String? printerType,
  }) {
    return UserSettings(
      userId: userId,
      defaultLocationId: defaultLocationId ?? this.defaultLocationId,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      autoPrintReceipts: autoPrintReceipts ?? this.autoPrintReceipts,
      tableDensity: tableDensity ?? this.tableDensity,
      themeMode: themeMode ?? this.themeMode,
      printerType: printerType ?? this.printerType,
    );
  }
}


enum PrinterType {
  a4("A4"),
  thermal_80mm("Thermal 80mm"),
  thermal_58mm("Thermal 58mm");

  final String label;

  const PrinterType(this.label);

  String get value => label;
}

enum ThemeSetting {
  system("SYSTEM"),
  light("LIGHT"),
  dark("DARK");

  final String label;

  const ThemeSetting(this.label);

  String get value => label;
}

enum TableDensity {
  compact("COMPACT"),
  spacious("SPACIOUS");

  final String label;

  const TableDensity(this.label);

  String get value => label;
}
