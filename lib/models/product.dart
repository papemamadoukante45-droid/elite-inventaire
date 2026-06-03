class Product {
  final int? id;
  final String name;
  final int price;
  final int quantity;
  final String category;
  final String? image;

  Product(
      {this.id,
      required this.name,
      required this.price,
      required this.quantity,
      required this.category,
      this.image});

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'],
        name: json['name'],
        price: json['price'],
        quantity: json['quantity'],
        category: json['category'] ?? 'Alimentation',
        image: json['image'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'quantity': quantity,
        'category': category,
        'image': image,
      };
}
