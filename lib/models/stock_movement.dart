class StockMovement {
  int? id;
  int productId;
  String type; // 'in' or 'out'
  int quantity;
  DateTime date;

  StockMovement(
      {this.id,
      required this.productId,
      required this.type,
      required this.quantity,
      required this.date});

  Map<String, dynamic> toMap() => {
        'id': id,
        'productId': productId,
        'type': type,
        'quantity': quantity,
        'date': date.toIso8601String(),
      };
  factory StockMovement.fromMap(Map<String, dynamic> map) => StockMovement(
        id: map['id'],
        productId: map['productId'],
        type: map['type'],
        quantity: map['quantity'],
        date: DateTime.parse(map['date']),
      );
}
