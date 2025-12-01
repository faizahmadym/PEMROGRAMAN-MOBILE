import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'screens/catalog_screen.dart';
import 'screens/cart_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp( // Gunakan GetMaterialApp
      title: 'State Management GetX',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: CatalogScreen(), // Hapus const karena kita akan inject controller
      getPages: [
        GetPage(name: '/cart', page: () => const CartScreen()),
      ],
    );
  }
}