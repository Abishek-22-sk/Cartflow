class ShopData {
  const ShopData({
    this.schemaVersion = 1,
    this.products = const [],
    this.sales = const [],
  });

  final int schemaVersion;
  final List<ShopProduct> products;
  final List<ShopSale> sales;

  factory ShopData.fromJson(Map<String, dynamic> json) => ShopData(
    schemaVersion: json['schemaVersion'] as int? ?? 1,
    products: (json['products'] as List<dynamic>? ?? [])
        .map((item) => ShopProduct.fromJson(item as Map<String, dynamic>))
        .toList(),
    sales: (json['sales'] as List<dynamic>? ?? [])
        .map((item) => ShopSale.fromJson(item as Map<String, dynamic>))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'products': products.map((product) => product.toJson()).toList(),
    'sales': sales.map((sale) => sale.toJson()).toList(),
  };

  ShopData copyWith({List<ShopProduct>? products, List<ShopSale>? sales}) =>
      ShopData(
        schemaVersion: schemaVersion,
        products: products ?? this.products,
        sales: sales ?? this.sales,
      );
}

class ShopProduct {
  const ShopProduct({
    required this.id,
    required this.name,
    required this.barcode,
    required this.category,
    required this.price,
    required this.stock,
  });

  final String id;
  final String name;
  final String barcode;
  final String category;
  final double price;
  final int stock;

  factory ShopProduct.fromJson(Map<String, dynamic> json) => ShopProduct(
    id: json['id'] as String,
    name: json['name'] as String,
    barcode: json['barcode'] as String,
    category: json['category'] as String? ?? '',
    price: (json['price'] as num).toDouble(),
    stock: json['stock'] as int,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'barcode': barcode,
    'category': category,
    'price': price,
    'stock': stock,
  };
}

class ShopSale {
  const ShopSale({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.total,
    required this.createdAt,
    required this.paymentMethod,
  });

  final String id;
  final String customerName;
  final String customerPhone;
  final List<ShopSaleLine> items;
  final double total;
  final DateTime createdAt;
  final String paymentMethod;

  factory ShopSale.fromJson(Map<String, dynamic> json) => ShopSale(
    id: json['id'] as String,
    customerName: json['customerName'] as String,
    customerPhone: json['customerPhone'] as String,
    items: (json['items'] as List<dynamic>? ?? [])
        .map((item) => ShopSaleLine.fromJson(item as Map<String, dynamic>))
        .toList(),
    total: (json['total'] as num).toDouble(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    paymentMethod: json['paymentMethod'] as String? ?? 'Cash',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'items': items.map((item) => item.toJson()).toList(),
    'total': total,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'paymentMethod': paymentMethod,
  };
}

class ShopSaleLine {
  const ShopSaleLine({
    required this.productId,
    required this.productName,
    required this.barcode,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final String barcode;
  final double unitPrice;
  final int quantity;

  factory ShopSaleLine.fromJson(Map<String, dynamic> json) => ShopSaleLine(
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    barcode: json['barcode'] as String,
    unitPrice: (json['unitPrice'] as num).toDouble(),
    quantity: json['quantity'] as int,
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'barcode': barcode,
    'unitPrice': unitPrice,
    'quantity': quantity,
  };
}
