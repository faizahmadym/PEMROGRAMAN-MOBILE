import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/item_model.dart';

class DBHelper {
  // Simpan data ke LocalStorage (Chrome) atau Disk (Android)
  Future<void> insertItem(Item item) async {
    final prefs = await SharedPreferences.getInstance();
    List<Item> items = await getItems();
    
    // Tambahkan item baru
    final newItem = Item(
      id: DateTime.now().millisecondsSinceEpoch, // Gunakan waktu sebagai ID unik
      name: item.name, 
      stock: item.stock, 
      price: item.price, 
      code: item.code
    );
    
    items.add(newItem);
    
    // Simpan kembali list ke shared_preferences dalam bentuk String
    List<String> stringList = items.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList('inventory_data', stringList);
  }

  // Ambil data
  Future<List<Item>> getItems() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? stringList = prefs.getStringList('inventory_data');
    if (stringList == null) return [];
    
    return stringList.map((e) => Item.fromMap(jsonDecode(e))).toList();
  }

  // Hapus data
  Future<void> deleteItem(int id) async {
    final prefs = await SharedPreferences.getInstance();
    List<Item> items = await getItems();
    items.removeWhere((element) => element.id == id);
    
    List<String> stringList = items.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList('inventory_data', stringList);
  }
}