import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Cari controller yang sudah ada
    final CartController cartController = Get.find();

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang (GetX)')),
      body: Obx(() => Column( // Bungkus Column dengan Obx
            children: [
              Expanded(
                child: cartController.items.isEmpty
                    ? const Center(child: Text('Keranjang kosong'))
                    : ListView.builder(
                        itemCount: cartController.items.length,
                        itemBuilder: (context, index) {
                          final item = cartController.items[index];
                          return ListTile(
                            title: Text(item.name),
                            subtitle: Text('Rp ${item.price}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => cartController.removeItem(item),
                            ),
                          );
                        },
                      ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey[200],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total: Rp ${cartController.totalPrice}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => cartController.clearCart(),
                      child: const Text('Checkout'),
                    ),
                  ],
                ),
              ),
            ],
          )),
    );
  }
}