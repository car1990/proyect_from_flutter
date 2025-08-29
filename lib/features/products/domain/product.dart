class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final bool onOffer;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.onOffer,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'],
    name: j['name'],
    description: j['description'],
    price: (j['price'] as num).toDouble(),
    onOffer: (j['onOffer'] as bool?) ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'price': price,
    'onOffer': onOffer,
  };
}

