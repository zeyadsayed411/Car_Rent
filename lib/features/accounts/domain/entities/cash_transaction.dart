class CashTransaction {
  const CashTransaction({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.paymentMethod,
    required this.occurredAt,
    this.partyName,
    this.note,
    this.carName,
    this.carPlate,
  });

  final String id;
  final String type;
  final String category;
  final num amount;
  final String paymentMethod;
  final DateTime occurredAt;
  final String? partyName;
  final String? note;
  final String? carName;
  final String? carPlate;
}
