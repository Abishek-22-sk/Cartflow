import 'package:flutter_test/flutter_test.dart';

import 'package:cartflow_mobile/models/shop_data.dart';

void main() {
  test('round trips the Drive store data contract', () {
    final data = ShopData(
      products: const [
        ShopProduct(
          id: 'product-1',
          name: 'Milk',
          barcode: 'CF-123',
          category: 'Dairy',
          price: 42.5,
          stock: 8,
        ),
      ],
      sales: [
        ShopSale(
          id: 'sale-1',
          customerName: 'Asha',
          customerPhone: '9876543210',
          items: const [
            ShopSaleLine(
              productId: 'product-1',
              productName: 'Milk',
              barcode: 'CF-123',
              unitPrice: 42.5,
              quantity: 2,
            ),
          ],
          total: 85,
          createdAt: DateTime.utc(2026, 12, 2),
          paymentMethod: 'Cash',
        ),
      ],
    );

    final restored = ShopData.fromJson(data.toJson());

    expect(restored.products.single.barcode, 'CF-123');
    expect(restored.products.single.price, 42.5);
    expect(restored.sales.single.customerName, 'Asha');
    expect(restored.sales.single.customerPhone, '9876543210');
    expect(restored.sales.single.items.single.quantity, 2);
    expect(restored.sales.single.paymentMethod, 'Cash');
  });
}
