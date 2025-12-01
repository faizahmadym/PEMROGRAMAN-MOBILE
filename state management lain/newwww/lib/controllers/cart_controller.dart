import 'package:get/get.dart';
import '../models/item.dart';

class CartController extends GetxController {
  // .obs membuat list ini reaktif (otomatis update UI jika berubah)
  var items = <Item>[].obs;

  // Getter total harga
  int get totalPrice => items.fold(0, (sum, item) => sum + item.price);

  void addItem(Item item) {
    items.add(item);
    // Tidak perlu notifyListeners(), .obs sudah otomatis
  }

  void removeItem(Item item) {
    items.remove(item);
  }

  void clearCart() {
    items.clear();
  }
}