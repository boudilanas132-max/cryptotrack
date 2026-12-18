class TransactionModel {
  final int id;
  final int portfolioId;
  final String portfolioName;
  final int cryptoId;
  final String cryptoSymbol;
  final String cryptoName;
  final String? cryptoImageUrl;
  final String type; // BUY or SELL
  final double quantity;
  final double unitPrice;
  final double totalAmount;
  final DateTime executedAt;
  final String? note;

  const TransactionModel({
    required this.id,
    required this.portfolioId,
    required this.portfolioName,
    required this.cryptoId,
    required this.cryptoSymbol,
    required this.cryptoName,
    this.cryptoImageUrl,
    required this.type,
    required this.quantity,
    required this.unitPrice,
    required this.totalAmount,
    required this.executedAt,
    this.note,
  });

  bool get isBuy => type.toUpperCase() == 'BUY';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: (json['id'] as num).toInt(),
      portfolioId: (json['portfolioId'] as num).toInt(),
      portfolioName: json['portfolioName'] as String? ?? '',
      cryptoId: (json['cryptoId'] as num).toInt(),
      cryptoSymbol: json['cryptoSymbol'] as String? ?? '',
      cryptoName: json['cryptoName'] as String? ?? '',
      cryptoImageUrl: json['cryptoImageUrl'] as String?,
      type: json['type'] as String? ?? 'BUY',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      executedAt: DateTime.tryParse(json['executedAt']?.toString() ?? '') ?? DateTime.now(),
      note: json['note'] as String?,
    );
  }
}
