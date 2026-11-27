import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nasi_pasta_menu/models/product_model.dart';
import 'package:nasi_pasta_menu/widgets/product_card.dart';

void main() {
  testWidgets('shows one database price and the product stock', (tester) async {
    final product = Product(
      id: 1,
      name: 'Nasi Goreng Ayam',
      category: 'Nasi',
      description: '',
      image: '',
      price: 12345.5,
      stock: 7,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ProductCard(product: product)),
      ),
    );

    expect(find.text('Rp 12.345,50'), findsOneWidget);
    expect(find.text('Stok: 7'), findsOneWidget);
  });
}
