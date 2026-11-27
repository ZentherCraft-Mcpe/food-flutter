import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../utils/price_formatter.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController messageController = TextEditingController();

  final ScrollController scrollController = ScrollController();

  final List<Map<String, dynamic>> messages = [
    {
      'message': 'Halo! Selamat datang di Nasi & Pasta.',
      'isAdmin': true,
      'time': '09:00',
    },
    {'message': 'Ada yang bisa kami bantu?', 'isAdmin': true, 'time': '09:00'},
  ];

  void sendMessage() {
    final text = messageController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add({
        'message': text,
        'isAdmin': false,
        'time': TimeOfDay.now().format(context),
      });
    });

    messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xFFE8F5E9),
              child: Icon(Icons.store, color: Colors.green),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin Nasi & Pasta',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Layanan Pelanggan',
                    style: TextStyle(fontSize: 11, color: Colors.green),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final isAdmin = message['isAdmin'] as bool;

                return Align(
                  alignment: isAdmin
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isAdmin ? Colors.white : Colors.green,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            message['message'].toString(),
                            style: TextStyle(
                              color: isAdmin ? Colors.black87 : Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          message['time'].toString(),
                          style: TextStyle(
                            fontSize: 10,
                            color: isAdmin ? Colors.grey : Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // INPUT PESAN
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      minLines: 1,
                      maxLines: 4,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Ketik pesan...',
                        filled: true,
                        fillColor: const Color(0xFFF3F4F3),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.green,
                    child: IconButton(
                      onPressed: sendMessage,
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                        size: 19,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<Map<String, dynamic>> items = [];
  bool loading = true;
  bool updating = false;
  String? error;

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await CartService.getCart();
      _validateItems(result);
      if (!mounted) return;
      setState(() {
        items = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  void _validateItems(List<Map<String, dynamic>> cartItems) {
    for (final item in cartItems) {
      if (item['product'] is! Map ||
          int.tryParse(item['id']?.toString() ?? '') == null ||
          int.tryParse(item['quantity']?.toString() ?? '') == null) {
        throw const FormatException('Format data keranjang tidak valid');
      }

      final product = Map<String, dynamic>.from(item['product'] as Map);
      final price = double.tryParse(product['price']?.toString() ?? '');
      if (price == null || !price.isFinite) {
        throw const FormatException('Harga produk di keranjang tidak valid');
      }
    }
  }

  Map<String, dynamic> _product(Map<String, dynamic> item) {
    return Map<String, dynamic>.from(item['product'] as Map);
  }

  int _quantity(Map<String, dynamic> item) {
    return int.parse(item['quantity'].toString());
  }

  int _itemId(Map<String, dynamic> item) {
    return int.parse(item['id'].toString());
  }

  double _price(Map<String, dynamic> item) {
    return double.parse(_product(item)['price'].toString());
  }

  double get _total => items.fold<double>(
    0,
    (total, item) => total + _price(item) * _quantity(item),
  );

  Future<void> _setQuantity(Map<String, dynamic> item, int quantity) async {
    setState(() => updating = true);
    try {
      await CartService.updateQuantity(
        cartItemId: _itemId(item),
        quantity: quantity,
      );
      final result = await CartService.getCart();
      _validateItems(result);
      if (!mounted) return;
      setState(() {
        items = result;
        updating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => updating = false);
      _showMessage(e.toString());
    }
  }

  Future<void> _removeItem(Map<String, dynamic> item) async {
    setState(() => updating = true);
    try {
      await CartService.removeItem(_itemId(item));
      final result = await CartService.getCart();
      _validateItems(result);
      if (!mounted) return;
      setState(() {
        items = result;
        updating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => updating = false);
      _showMessage(e.toString());
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message.replaceFirst('Exception: ', ''))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F5),
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            tooltip: 'Muat ulang keranjang',
            onPressed: loading || updating ? null : loadCart,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: loadCart,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          : items.isEmpty
          ? const Center(child: Text('Keranjang masih kosong'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final product = _product(item);
                final image = product['image']?.toString() ?? '';

                return Card(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 76,
                          height: 76,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: image.isEmpty
                                ? const ColoredBox(
                                    color: Color(0xFFF1F5F1),
                                    child: Icon(
                                      Icons.restaurant,
                                      color: Colors.green,
                                    ),
                                  )
                                : Image.network(
                                    image,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const ColoredBox(
                                              color: Color(0xFFF1F5F1),
                                              child: Icon(
                                                Icons.restaurant,
                                                color: Colors.green,
                                              ),
                                            ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name']?.toString() ?? '',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(formatRupiah(_price(item))),
                              Row(
                                children: [
                                  IconButton(
                                    tooltip: 'Kurangi jumlah',
                                    onPressed: updating || _quantity(item) <= 1
                                        ? null
                                        : () => _setQuantity(
                                            item,
                                            _quantity(item) - 1,
                                          ),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                    ),
                                  ),
                                  Text('${_quantity(item)}'),
                                  IconButton(
                                    tooltip: 'Tambah jumlah',
                                    onPressed: updating
                                        ? null
                                        : () => _setQuantity(
                                            item,
                                            _quantity(item) + 1,
                                          ),
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),
                                  IconButton(
                                    tooltip: 'Hapus produk',
                                    onPressed: updating
                                        ? null
                                        : () => _removeItem(item),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(_price(item) * _quantity(item)),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: !loading && error == null && items.isNotEmpty
          ? Container(
              padding: const EdgeInsets.all(18),
              color: Colors.white,
              child: SafeArea(
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      formatRupiah(_total),
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
