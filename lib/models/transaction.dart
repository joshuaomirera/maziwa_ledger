class Transaction {
  final int? id;
  final DateTime timestamp;
  final double amount; // KES — negative for milk cost, positive for payment
  final String type; // 'consumption' or 'payment'
  final String? method; // 'cash', 'mpesa', or null
  final String? reference; // M-Pesa Transaction ID or freeform notes
  final double? quantity; // Litres — only for consumption entries
  final String? notes; // Optional free-text
  final double balanceAfter; // Running balance snapshot after this transaction
  final DateTime createdAt;
  final DateTime updatedAt;

  Transaction({
    this.id,
    required this.timestamp,
    required this.amount,
    required this.type,
    this.method,
    this.reference,
    this.quantity,
    this.notes,
    required this.balanceAfter,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'amount': amount,
      'type': type,
      'method': method,
      'reference': reference,
      'quantity': quantity,
      'notes': notes,
      'balanceAfter': balanceAfter,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      timestamp: DateTime.parse(map['timestamp']),
      amount: map['amount'],
      type: map['type'],
      method: map['method'],
      reference: map['reference'],
      quantity: map['quantity'],
      notes: map['notes'],
      balanceAfter: map['balanceAfter'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }
}