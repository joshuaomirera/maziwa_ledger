class AppSettings {
  final int id;
  final double milkPricePerLitre; // default: 70.0
  final double creditLimit; // default: 1000.0
  final double lowBalanceThreshold; // default: 500.0
  final double creditWarningThreshold; // default: 200.0
  final DateTime? lastSync;

  AppSettings({
    this.id = 1,
    required this.milkPricePerLitre,
    required this.creditLimit,
    required this.lowBalanceThreshold,
    required this.creditWarningThreshold,
    this.lastSync,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'milkPricePerLitre': milkPricePerLitre,
      'creditLimit': creditLimit,
      'lowBalanceThreshold': lowBalanceThreshold,
      'creditWarningThreshold': creditWarningThreshold,
      'lastSync': lastSync?.toIso8601String(),
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      id: map['id'],
      milkPricePerLitre: map['milkPricePerLitre'],
      creditLimit: map['creditLimit'],
      lowBalanceThreshold: map['lowBalanceThreshold'],
      creditWarningThreshold: map['creditWarningThreshold'],
      lastSync: map['lastSync'] != null ? DateTime.parse(map['lastSync']) : null,
    );
  }
}