class DashboardStats {
  final double totalRevenue;
  final double totalExpenses;
  final double totalDebts;
  final int servicesCount;
  final int clientsCount;
  final int salesCount;
  final String period;
  final List<Map<String, dynamic>>? recentActivities;

  DashboardStats({
    required this.totalRevenue,
    required this.totalExpenses,
    required this.totalDebts,
    required this.servicesCount,
    required this.clientsCount,
    required this.salesCount,
    required this.period,
    this.recentActivities,
  });

  double get netProfit => totalRevenue - totalExpenses;

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalRevenue: (json['totalRevenue'] ?? 0).toDouble(),
      totalExpenses: (json['totalExpenses'] ?? 0).toDouble(),
      totalDebts: (json['totalDebts'] ?? 0).toDouble(),
      servicesCount: json['servicesCount'] ?? 0,
      clientsCount: json['clientsCount'] ?? 0,
      salesCount: json['salesCount'] ?? 0,
      period: json['period'] ?? 'day',
      recentActivities: json['recentActivities'] != null
          ? List<Map<String, dynamic>>.from(json['recentActivities'])
          : null,
    );
  }
}

class DashboardHistoryItem {
  final int id;
  final String type; // 'service', 'sale', 'expense'
  final String name;
  final String client;
  final String description;
  final double amount;
  final DateTime date;

  DashboardHistoryItem({
    required this.id,
    required this.type,
    required this.name,
    required this.client,
    required this.description,
    required this.amount,
    required this.date,
  });

  factory DashboardHistoryItem.fromJson(Map<String, dynamic> json) {
    return DashboardHistoryItem(
      id: json['id'],
      type: json['type'] ?? '',
      client: json['client'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      amount: json['amount'] is String
          ? double.tryParse(json['amount']) ?? 0
          : (json['amount'] ?? 0).toDouble(),
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
    );
  }
}
