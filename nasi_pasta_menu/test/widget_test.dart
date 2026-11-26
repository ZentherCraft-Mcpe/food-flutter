// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nasi_pasta_menu/main.dart';

void main() {
  testWidgets('Menampilkan halaman utama', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('Nasi & Pasta'), findsOneWidget);
    expect(find.text('Temukan Menu Favoritmu'), findsOneWidget);
    expect(find.text('Cari makanan...'), findsOneWidget);
  });
}
