import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/item.dart';
import '../controllers/cart_controller.dart';

class CatalogScreen extends StatelessWidget {
  CatalogScreen({super.key});

  // Inisialisasi Controller (Dependency Injection)
  final CartController cartController = Get.put(CartController());

  @override
  Widget build(BuildContext context) {
    final List<Item> catalog = [
      Item(name: 'Laptop', price: 10000000),
      Item(name: 'Mouse', price: 200000),
      Item(name: 'Keyboard', price: 500000),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog (GetX)'),
        actions: [
          // Obx mendengarkan perubahan pada variabel .obs
          Obx(() => Badge(
                isLabelVisible: cartController.items.isNotEmpty,
                label: Text(cartController.items.length.toString()),
                child: IconButton(
                  icon: const Icon(Icons.shopping_cart),
                  // Navigasi gaya GetX
                  onPressed: () => Get.toNamed('/cart'),
                ),
              )),
          const SizedBox(width: 20),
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
                cartController.addItem(item);
                Get.snackbar('Berhasil', '${item.name} ditambahkan!',
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(milliseconds: 800));
              },
            ),
          );
        },
      ),
    );
  }
}