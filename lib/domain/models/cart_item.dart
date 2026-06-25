import 'product.dart';

class CartItem {
  CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  int quantity;

  int get lineTotal => product.price * quantity;
}
