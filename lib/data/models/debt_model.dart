class DebtModel {
  final String id;
  final String personName;
  final String type; // 'lent' (فلوس ليا) or 'borrowed' (فلوس عليا)
  final double amount;
  final double paidAmount;
  final DateTime? dueDate;
  final String? notes;
  final bool isSettled;
  final DateTime createdAt;

  DebtModel({
    required this.id,
    required this.personName,
    required this.type,
    required this.amount,
    this.paidAmount = 0.0,
    this.dueDate,
    this.notes,
    this.isSettled = false,
    required this.createdAt,
  });

  double get remainingAmount => (amount - paidAmount).clamp(0.0, double.infinity);

  DebtModel copyWith({
    String? id,
    String? personName,
    String? type,
    double? amount,
    double? paidAmount,
    DateTime? dueDate,
    String? notes,
    bool? isSettled,
    DateTime? createdAt,
  }) {
    return DebtModel(
      id: id ?? this.id,
      personName: personName ?? this.personName,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      isSettled: isSettled ?? this.isSettled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'personName': personName,
      'type': type,
      'amount': amount,
      'paidAmount': paidAmount,
      'dueDate': dueDate?.toIso8601String(),
      'notes': notes,
      'isSettled': isSettled ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory DebtModel.fromMap(Map<String, dynamic> map) {
    return DebtModel(
      id: map['id'] as String,
      personName: map['personName'] as String,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      paidAmount: (map['paidAmount'] as num?)?.toDouble() ?? 0.0,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate'] as String) : null,
      notes: map['notes'] as String?,
      isSettled: (map['isSettled'] as int?) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}

