class Item {
  int? id;
  String name;
  int stock;
  double price;
  String code;

  Item({this.id, required this.name, required this.stock, required this.price, required this.code});

  // Mengubah ke Map untuk disimpan di database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'stock': stock,
      'price': price,
      'code': code,
    };
  }

  // Mengubah dari Map ke Object Item
  factory Item.fromMap(Map<String, dynamic> map) {
    return Item(
      id: map['id'],
      name: map['name'],
      stock: map['stock'],
      price: map['price'],
      code: map['code'],
    );
  }
}