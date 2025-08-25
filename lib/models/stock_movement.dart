enum MovementType { entry, exit }

class StockMovement {
  final int? id;
  final int productId;
  final MovementType type;
  final int quantity;
  final String description;
  final DateTime createdAt;

  StockMovement({
    this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.description,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'type': type.toString(),
      'quantity': quantity,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StockMovement.fromMap(Map<String, dynamic> map) {
    return StockMovement(
      id: map['id']?.toInt(),
      productId: map['productId']?.toInt() ?? 0,
      type: MovementType.values.firstWhere(
        (e) => e.toString() == map['type'],
        orElse: () => MovementType.entry,
      ),
      quantity: map['quantity']?.toInt() ?? 0,
      description: map['description'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
