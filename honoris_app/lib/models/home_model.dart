class Dashboard {
  final int totalProducts;
  final int lowStockCount;
  final int todayTransactionsCount;
  final double todayTransactionsTotal;
  final List<LowStockProduct> lowStockProducts;

  Dashboard({
    required this.totalProducts,
    required this.lowStockCount,
    required this.todayTransactionsCount,
    required this.todayTransactionsTotal,
    this.lowStockProducts = const [],
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0;
      return 0;
    }

    return Dashboard(
      totalProducts: json['total_produk'] ?? 0,
      lowStockCount: json['stok_rendah'] ?? 0,
      todayTransactionsCount: json['transaksi_tanggal'] ?? 0,
      todayTransactionsTotal: parseDouble(json['total_transaksi_tanggal']),
      lowStockProducts: [], // backend tidak kirim, default kosong
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_produk': totalProducts,
      'stok_rendah': lowStockCount,
      'transaksi_tanggal': todayTransactionsCount,
      'total_transaksi_tanggal': todayTransactionsTotal,
      'low_stock_products': lowStockProducts.map((e) => e.toJson()).toList(),
    };
  }
}

class LowStockProduct {
  final int id;
  final String name;
  final int stock;
  final int minStock;

  LowStockProduct({
    required this.id,
    required this.name,
    required this.stock,
    required this.minStock,
  });

  factory LowStockProduct.fromJson(Map<String, dynamic> json) {
    return LowStockProduct(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      stock: json['stock'] ?? 0,
      minStock: json['min_stock'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'stock': stock,
      'min_stock': minStock,
    };
  }
}
  //   return LowStockProduct(
  //     id: json['id'] ?? 0,
  //     name: json['name'] ?? '',
  //     stock: json['stock'] ?? 0,
  //     minStock: json['min_stock'] ?? 0,
  //   );
  // }

  // Map<String, dynamic> toJson() {
  //   return {
  //     'id': id,
  //     'name': name,
  //     'stock': stock,
  //     'min_stock': minStock,
  //   };
  // }

