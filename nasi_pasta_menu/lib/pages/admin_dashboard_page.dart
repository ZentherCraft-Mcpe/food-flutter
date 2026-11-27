import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/admin_service.dart';
import '../utils/price_formatter.dart';
import 'login_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int selectedMenu = 0;
  bool loading = true;

  Map<String, dynamic> dashboard = {};
  List<dynamic> products = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => loading = true);

    try {
      final results = await Future.wait([
        AdminService.getDashboard(),
        AdminService.getProducts(),
      ]);

      if (!mounted) return;

      setState(() {
        dashboard = Map<String, dynamic>.from(results[0] as Map);

        products = results[1] as List<dynamic>;

        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu login kembali untuk melanjutkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await AuthService.logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> showProductForm({Map<String, dynamic>? product}) async {
    final formKey = GlobalKey<FormState>();

    final isEditing = product != null;
    final name = TextEditingController(text: product?['name']?.toString());
    final category = TextEditingController(
      text: product?['category']?.toString(),
    );
    final description = TextEditingController(
      text: product?['description']?.toString(),
    );
    final image = TextEditingController(text: product?['image']?.toString());
    final price = TextEditingController(text: product?['price']?.toString());
    final stock = TextEditingController(text: product?['stock']?.toString());

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool saving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Produk' : 'Tambah Produk'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _field(name, 'Nama Produk'),
                        _field(category, 'Kategori'),
                        _field(description, 'Deskripsi'),
                        _field(image, 'URL Gambar (Opsional)', required: false),
                        _field(price, 'Harga', number: true),
                        _field(stock, 'Stok', number: true, integer: true),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() => saving = true);

                          try {
                            final productData = <String, dynamic>{
                              'name': name.text.trim(),
                              'category': category.text.trim(),
                              'description': description.text.trim(),
                              'image': image.text.trim().isEmpty
                                  ? null
                                  : image.text.trim(),
                              'price': double.parse(price.text.trim()),
                              'stock': int.parse(stock.text.trim()),
                              'is_available': int.parse(stock.text.trim()) > 0,
                            };

                            if (isEditing) {
                              final id = int.tryParse(product['id'].toString());
                              if (id == null) {
                                throw const FormatException(
                                  'ID produk tidak valid',
                                );
                              }
                              await AdminService.updateProduct(id, productData);
                            } else {
                              await AdminService.addProduct(
                                name: productData['name'] as String,
                                category: productData['category'] as String,
                                description:
                                    productData['description'] as String,
                                image: image.text.trim(),
                                price: productData['price'] as double,
                                stock: productData['stock'] as int,
                              );
                            }

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, true);
                            }
                          } catch (e) {
                            setDialogState(() => saving = false);

                            if (dialogContext.mounted) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                SnackBar(content: Text(e.toString())),
                              );
                            }
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Simpan Perubahan' : 'Simpan Produk'),
                ),
              ],
            );
          },
        );
      },
    );

    name.dispose();
    category.dispose();
    description.dispose();
    image.dispose();
    price.dispose();
    stock.dispose();

    if (result == true) {
      await loadData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produk berhasil disimpan')),
        );
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = true,
    bool number = false,
    bool integer = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: number
            ? TextInputType.numberWithOptions(decimal: !integer)
            : TextInputType.text,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            if (!required) return null;
            return '$label wajib diisi';
          }

          if (number) {
            final input = value.trim();
            final parsed = integer
                ? int.tryParse(input)
                : double.tryParse(input);
            if (parsed == null || parsed < 0) {
              return integer
                  ? 'Masukkan bilangan bulat yang valid'
                  : 'Masukkan angka yang valid';
            }
            if (!integer &&
                input.contains('.') &&
                input.split('.').last.length > 2) {
              return 'Harga maksimal memiliki 2 angka desimal';
            }
          }

          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget statCard(String title, dynamic value, IconData icon) {
    return Card(
      elevation: 0,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.green.shade50,
              child: Icon(icon, color: Colors.green),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '$value',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardContent() {
    return GridView.count(
      padding: const EdgeInsets.all(20),
      crossAxisCount: MediaQuery.of(context).size.width > 850 ? 4 : 2,
      childAspectRatio: 1.7,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        statCard(
          'Total Produk',
          dashboard['total_products'] ?? 0,
          Icons.restaurant_menu,
        ),
        statCard(
          'Stok Tersedia',
          dashboard['available_products'] ?? 0,
          Icons.inventory_2,
        ),
        statCard(
          'Total Pesanan',
          dashboard['total_orders'] ?? 0,
          Icons.shopping_bag,
        ),
        statCard(
          'Pesanan Menunggu',
          dashboard['pending_orders'] ?? 0,
          Icons.pending_actions,
        ),
        statCard(
          'Pesanan Diproses',
          dashboard['processing_orders'] ?? 0,
          Icons.local_shipping,
        ),
        statCard(
          'Pesanan Selesai',
          dashboard['completed_orders'] ?? 0,
          Icons.check_circle,
        ),
        statCard(
          'Pendapatan',
          formatRupiah(
            num.tryParse(dashboard['total_revenue'].toString()) ?? 0,
          ),
          Icons.payments,
        ),
      ],
    );
  }

  Widget productContent() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Produk',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton.icon(
                onPressed: showProductForm,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Produk'),
              ),
            ],
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? const Center(child: Text('Belum ada produk'))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return Card(
                      color: Colors.white,
                      elevation: 0,
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.restaurant),
                        ),
                        title: Text(
                          product['name'] ?? '-',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${formatRupiah(num.parse(product['price'].toString()))} • Stok: ${product['stock']}',
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              tooltip: 'Edit produk',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () => showProductForm(
                                product: Map<String, dynamic>.from(product),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Hapus produk',
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus Produk?'),
                                    content: Text('Hapus ${product['name']}?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text('Batal'),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  try {
                                    await AdminService.deleteProduct(
                                      product['id'],
                                    );
                                    await loadData();
                                  } catch (e) {
                                    if (!mounted) return;
                                    messenger.showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F4),
      appBar: AppBar(
        title: const Text(
          'Admin Nasi & Pasta',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: loadData, icon: const Icon(Icons.refresh)),
          IconButton(
            tooltip: 'Logout',
            onPressed: logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: isDesktop ? null : Drawer(child: _menu()),
      body: Row(
        children: [
          if (isDesktop) SizedBox(width: 230, child: _menu()),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : selectedMenu == 0
                ? dashboardContent()
                : productContent(),
          ),
        ],
      ),
    );
  }

  Widget _menu() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 25),
          const Icon(Icons.admin_panel_settings, size: 55, color: Colors.green),
          const SizedBox(height: 8),
          const Text(
            'ADMIN PANEL',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const Divider(height: 35),
          ListTile(
            selected: selectedMenu == 0,
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () {
              setState(() => selectedMenu = 0);
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
          ListTile(
            selected: selectedMenu == 1,
            leading: const Icon(Icons.inventory),
            title: const Text('Kelola Produk'),
            onTap: () {
              setState(() => selectedMenu = 1);
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
