import 'package:flutter/material.dart';
import '../models/item.dart';

class CartProvider extends ChangeNotifier {
  final List<Item> _items = [];

  List<Item> get items => _items;

  int get totalPrice {
    return _items.fold(0, (sum, item) => sum + item.price);
  }

  void addItem(Item item) {
    _items.add(item);
    notifyListeners();
  }

  // --- TUGAS 1: Menambahkan fitur Hapus Per Item ---
  void removeItem(Item item) {
    _items.remove(item);
    notifyListeners();
  }
  // -----------------------------------------------

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}