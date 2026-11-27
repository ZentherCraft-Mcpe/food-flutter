
import 'package:flutter/material.dart';

import '../utils/price_formatter.dart';
import 'order_history_page.dart';

class OrderSuccessPage extends StatelessWidget {
  final Map<String, dynamic> order;

  const OrderSuccessPage({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final orderNumber =
        order['order_number']?.toString() ?? 'PESANAN-BARU';
    final total =
        double.tryParse('${order['total'] ?? 0}') ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Pesanan Berhasil'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 75,
            ),
            const SizedBox(height: 12),
            const Text(
              'Pesanan berhasil dibuat!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text('Terima kasih sudah memesan di Nasi & Pasta.'),
            const SizedBox(height: 25),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'KODE PESANAN',
                      style: TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      orderNumber,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 25),
                    CustomPaint(
                      size: const Size(double.infinity, 90),
                      painter: DummyBarcodePainter(orderNumber),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Barcode identitas pesanan (dummy)',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const Divider(height: 30),
                    _row('Total pembayaran', formatRupiah(total)),
                    _row('Metode pembayaran', 'COD'),
                    _row(
                      'Status pembayaran',
                      order['payment_status']?.toString() ?? 'unpaid',
                    ),
                    _row(
                      'Status pesanan',
                      order['order_status']?.toString() ?? 'pending',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrderHistoryPage(),
                    ),
                  );
                },
                child: const Text('Lihat Riwayat Pesanan'),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Kembali ke Beranda'),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _row(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class DummyBarcodePainter extends CustomPainter {
  final String value;

  DummyBarcodePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final data = value.codeUnits;
    double x = 4;

    for (final code in data) {
      for (int bit = 0; bit < 8; bit++) {
        final isWide = ((code >> bit) & 1) == 1;
        final width = isWide ? 3.0 : 1.5;

        canvas.drawRect(
          Rect.fromLTWH(x, 0, width, size.height),
          paint,
        );

        x += width + 1.5;

        if (x >= size.width - 5) return;
      }
      x += 2;
    }
  }

  @override
  bool shouldRepaint(covariant DummyBarcodePainter oldDelegate) {
    return oldDelegate.value != value;
  }
}
