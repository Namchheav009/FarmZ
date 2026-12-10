import 'package:flutter/foundation.dart';

enum DemoRole { farmer, buyer, admin }

enum DemoOrderStatus {
  requested,
  accepted,
  delivered,
  reported,
  completed,
  declined,
}

class DemoProduct {
  DemoProduct({
    required this.id,
    required this.title,
    required this.farmer,
    required this.price,
    required this.unit,
    required this.stock,
    required this.location,
    this.photo,
  });
  final String id;
  String title;
  String farmer;
  double price;
  String unit;
  double stock;
  String location;
  final String? photo;
}

class DemoOrder {
  DemoOrder({
    required this.id,
    required this.product,
    required this.quantity,
    this.status = DemoOrderStatus.requested,
  });
  final String id;
  final DemoProduct product;
  final double quantity;
  DemoOrderStatus status;
  bool farmerConfirmed = false;
  bool buyerConfirmed = false;
  double deliveredQuantity = 0;
  String? paymentReference;
  double get total =>
      product.price * (deliveredQuantity == 0 ? quantity : deliveredQuantity);
}

class DemoStore extends ChangeNotifier {
  DemoStore() {
    reset();
  }
  List<DemoProduct> products = [];
  List<DemoOrder> orders = [];
  DemoRole activeRole = DemoRole.buyer;

  void reset() {
    products = [
      DemoProduct(
        id: 'p1',
        photo: 'assets/demo/vegetables.jpg',
        title: 'បន្លែសរីរាង្គ',
        farmer: 'កសិដ្ឋានសុខា',
        price: 2.40,
        unit: 'kg',
        stock: 120,
        location: 'កណ្ដាល',
      ),
      DemoProduct(
        id: 'p2',
        photo: 'assets/demo/tomatoes.jpg',
        title: 'ប៉េងប៉ោះស្រស់',
        farmer: 'កសិដ្ឋានដារ៉ា',
        price: 1.80,
        unit: 'kg',
        stock: 80,
        location: 'កំពង់ចាម',
      ),
      DemoProduct(
        id: 'p3',
        photo: 'assets/demo/rice.jpg',
        title: 'អង្ករផ្កាម្លិះ',
        farmer: 'សហគមន៍ស្រែ',
        price: 18,
        unit: 'bag',
        stock: 35,
        location: 'បាត់ដំបង',
      ),
    ];
    orders = [
      DemoOrder(
        id: 'AG-2026-0008',
        product: products[2],
        quantity: 2,
        status: DemoOrderStatus.completed,
      )..deliveredQuantity = 2,
    ];
    notifyListeners();
  }

  void switchRole(DemoRole role) {
    activeRole = role;
    notifyListeners();
  }

  List<DemoProduct> search(String query, {String Function(String)? display}) {
    final term = query.toLowerCase();
    return products.where((product) {
      final fields = [product.title, product.farmer, product.location];
      return fields.join(' ').toLowerCase().contains(term) ||
          (display != null &&
              fields.map(display).join(' ').toLowerCase().contains(term));
    }).toList();
  }

  DemoOrder? request(DemoProduct product, double quantity) {
    if (quantity <= 0 || product.stock < quantity) return null;
    final order = DemoOrder(
      id: 'AG-2026-${(orders.length + 12).toString().padLeft(4, '0')}',
      product: product,
      quantity: quantity,
    );
    orders.add(order);
    notifyListeners();
    return order;
  }

  void accept(DemoOrder order) {
    if (order.status == DemoOrderStatus.requested) {
      order.status = DemoOrderStatus.accepted;
      order.product.stock -= order.quantity;
      notifyListeners();
    }
  }

  void decline(DemoOrder order) {
    if (order.status == DemoOrderStatus.requested) {
      order.status = DemoOrderStatus.declined;
      notifyListeners();
    }
  }

  void confirmDelivery(DemoOrder order, DemoRole role, double quantity) {
    if (order.status != DemoOrderStatus.accepted ||
        quantity <= 0 ||
        quantity > order.quantity) {
      return;
    }
    order.deliveredQuantity = quantity;
    if (role == DemoRole.farmer) order.farmerConfirmed = true;
    if (role == DemoRole.buyer) order.buyerConfirmed = true;
    if (order.farmerConfirmed && order.buyerConfirmed) {
      order.status = DemoOrderStatus.delivered;
    }
    notifyListeners();
  }

  void reportPayment(DemoOrder order, String reference) {
    if (order.status == DemoOrderStatus.delivered &&
        reference.trim().isNotEmpty) {
      order.paymentReference = reference.trim();
      order.status = DemoOrderStatus.reported;
      notifyListeners();
    }
  }

  void verifyPayment(DemoOrder order) {
    if (order.status == DemoOrderStatus.reported) {
      order.status = DemoOrderStatus.completed;
      notifyListeners();
    }
  }

  double get verifiedSales => orders
      .where((o) => o.status == DemoOrderStatus.completed)
      .fold(0, (sum, o) => sum + o.total);
}
