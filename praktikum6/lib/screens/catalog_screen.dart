import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/item.dart';
import '../providers/cart_provider.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Item> catalog = [
      Item(name: 'Laptop', price: 10000000),
      Item(name: 'Mouse', price: 200000),
      Item(name: 'Keyboard', price: 500000),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Barang'),
        actions: [
          // --- TUGAS 2: Badge Indikator Jumlah ---
          // Kita bungkus dengan Consumer agar icon terupdate saat cart berubah
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Badge(
                // Menampilkan jumlah item jika lebih dari 0
                isLabelVisible: cart.items.isNotEmpty,
                label: Text(cart.items.length.toString()),
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  onPressed: () => Navigator.pushNamed(context, '/cart'),
                ),
              );
            },
          ),
          // ---------------------------------------
          const SizedBox(width: 20), // Memberi sedikit jarak ke kanan
        ],
      ),
      body: ListView.builder(
        itemCount: catalog.length,
        itemBuilder: (context, index) {
          final item = catalog[index];
          return ListTile(
            title: Text(item.name),
            subtitle: Text('Rp ${item.price}'),
            trailing: IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                context.read<CartProvider>().addItem(item);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.name} ditambahkan!'),
                    duration: const Duration(milliseconds: 500),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}