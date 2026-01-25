class ApiConfig {
  static const String baseUrl = 'https://monsalon.webocean.cloud/api';

  // Authentication endpoints
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';

  // Clients endpoints
  static const String clients = '/clients';
  static String clientById(int id) => '$clients/$id';

  // Services endpoints
  static const String services = '/services';
  static String serviceById(int id) => '$services/$id';

  // Products endpoints
  static const String products = '/products';
  static const String productsLowStock = '$products/low-stock';
  static String productById(int id) => '$products/$id';
  static String productStock(int id) => '$products/$id/stock';

  // Sales endpoints
  static const String sales = '/sales';
  static String saleById(int id) => '$sales/$id';

  // Expenses endpoints
  static const String expenses = '/expenses';
  static const String expensesTodayTotal = '$expenses/today-total';
  static String expenseById(int id) => '$expenses/$id';

  // Debts endpoints
  static const String debts = '/debts';
  static const String debtsTotal = '$debts/total';
  static const String debtsClientsCount = '$debts/clients-count';
  static String debtById(int id) => '$debts/$id';
  static String debtPay(int id) => '$debts/$id/pay';

  // Dashboard endpoints
  static const String dashboardStats = '/dashboard/stats';
  static const String dashboardHistory = '/dashboard/history';

  // Operations endpoints
  static const String operations = '/services';
  static String operationById(int id) => '$operations/$id';
}
