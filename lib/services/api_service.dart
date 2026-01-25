import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/client.dart';
import '../models/service.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/expense.dart';
import '../models/debt.dart';
import '../models/dashboard.dart';
import '../models/operation.dart';
import '../config/api_config.dart';

class ApiService {
  static const String baseUrl = ApiConfig.baseUrl;

  static String? _token;

  static void setToken(String? token) {
    _token = token;
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // Authentication endpoints
  static Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.authLogin}'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final user = User.fromJson(data);
      _token = user.token;
      return user;
    } else {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Erreur de connexion');
    }
  }

  static Future<User> register(
    String email,
    String password,
    String firstName,
    String lastName,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.authRegister}'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final user = User.fromJson(data);
      _token = user.token;
      return user;
    } else {
      final errorBody = jsonDecode(response.body);
      throw Exception(errorBody['message'] ?? 'Erreur d\'inscription');
    }
  }

  // Clients endpoints
  static Future<List<Client>> getClients() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.clients}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Client.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des clients');
    }
  }

  static Future<Client> getClientById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.clientById(id)}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Client.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération du client');
    }
  }

  static Future<Client> createClient(Client client) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.clients}'),
      headers: _headers,
      body: jsonEncode(client.toCreateJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Client.fromJson(data);
    } else {
      throw Exception('Erreur lors de la création du client');
    }
  }

  static Future<Client> updateClient(Client client) async {
    final response = await http.patch(
      Uri.parse('$baseUrl${ApiConfig.clientById(client.id)}'),
      headers: _headers,
      body: jsonEncode(client.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Client.fromJson(data);
    } else {
      throw Exception('Erreur lors de la mise à jour du client');
    }
  }

  static Future<void> deleteClient(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConfig.clientById(id)}'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression du client');
    }
  }

  // Services endpoints
  static Future<List<Service>> getServices() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.services}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Service.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des services');
    }
  }

  static Future<Service> getServiceById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.serviceById(id)}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Service.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération du service');
    }
  }

  static Future<Service> createService(Service service) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.services}'),
      headers: _headers,
      body: jsonEncode(service.toCreateJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Service.fromJson(data);
    } else {
      throw Exception('Erreur lors de la création du service');
    }
  }

  static Future<Service> updateService(Service service) async {
    final response = await http.patch(
      Uri.parse('$baseUrl${ApiConfig.serviceById(service.id)}'),
      headers: _headers,
      body: jsonEncode(service.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Service.fromJson(data);
    } else {
      throw Exception('Erreur lors de la mise à jour du service');
    }
  }

  static Future<void> deleteService(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConfig.serviceById(id)}'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression du service');
    }
  }

  // Products endpoints
  static Future<List<Product>> getProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.products}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des produits');
    }
  }

  static Future<List<Product>> getLowStockProducts() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.productsLowStock}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Product.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des produits en rupture');
    }
  }

  static Future<Product> getProductById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.productById(id)}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Product.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération du produit');
    }
  }

  static Future<Product> createProduct(Product product) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.products}'),
      headers: _headers,
      body: jsonEncode(product.toCreateJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Product.fromJson(data);
    } else {
      throw Exception('Erreur lors de la création du produit');
    }
  }

  // Create product with image upload (multipart/form-data).
  // The backend is expected to accept a file field named "image".
  static Future<Product> createProductWithImage({
    required Product product,
    required File imageFile,
  }) async {
    final uri = Uri.parse('$baseUrl${ApiConfig.products}');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    });

    void addField(String key, Object? value) {
      if (value == null) return;
      request.fields[key] = value.toString();
    }

    addField('name', product.name);
    addField('category', product.category);
    addField('costPrice', product.costPrice);
    addField('sellingPrice', product.sellingPrice);
    addField('stockLevel', product.stockLevel);
    addField('description', product.description ?? '');
    addField('lowStockAlert', product.lowStockAlert);
    addField('lowStockThreshold', product.lowStockThreshold);

    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );

    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode == 200 || streamed.statusCode == 201) {
      final data = jsonDecode(body);
      return Product.fromJson(data);
    }

    try {
      final errorBody = jsonDecode(body);
      throw Exception(errorBody['message'] ?? 'Erreur lors de la création du produit');
    } catch (_) {
      throw Exception('Erreur lors de la création du produit');
    }
  }

  static Future<Product> updateProduct(Product product) async {
    final response = await http.patch(
      Uri.parse('$baseUrl${ApiConfig.productById(product.id)}'),
      headers: _headers,
      body: jsonEncode(product.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Product.fromJson(data);
    } else {
      throw Exception('Erreur lors de la mise à jour du produit');
    }
  }

  static Future<Product> updateProductStock(int id, int stock) async {
    final response = await http.put(
      Uri.parse('$baseUrl${ApiConfig.productStock(id)}'),
      headers: _headers,
      // Some backends use `stock`, others `stockLevel` – send both for compatibility.
      body: jsonEncode({'stock': stock, 'stockLevel': stock}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Product.fromJson(data);
    } else {
      throw Exception('Erreur lors de la mise à jour du stock');
    }
  }

  static Future<void> deleteProduct(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConfig.productById(id)}'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression du produit');
    }
  }

  // Sales endpoints
  static Future<List<Sale>> getSales() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.sales}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Sale.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des ventes');
    }
  }

  static Future<Sale> getSaleById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.saleById(id)}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Sale.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération de la vente');
    }
  }

  static Future<Sale> createSale(Sale sale) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.sales}'),
      headers: _headers,
      body: jsonEncode(sale.toCreateJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Sale.fromJson(data);
    } else {
      throw Exception('Erreur lors de la création de la vente');
    }
  }

  static Future<void> deleteSale(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConfig.saleById(id)}'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression de la vente');
    }
  }

  // Expenses endpoints
  static Future<List<Expense>> getExpenses() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.expenses}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Expense.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des dépenses');
    }
  }

  static Future<double> getTodayTotalExpenses() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.expensesTodayTotal}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['total'] ?? 0).toDouble();
    } else {
      throw Exception('Erreur lors de la récupération du total des dépenses');
    }
  }

  static Future<Expense> getExpenseById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.expenseById(id)}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Expense.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération de la dépense');
    }
  }

  static Future<Expense> createExpense(Expense expense) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.expenses}'),
      headers: _headers,
      body: jsonEncode(expense.toCreateJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Expense.fromJson(data);
    } else {
      throw Exception('Erreur lors de la création de la dépense');
    }
  }

  static Future<Expense> updateExpense(Expense expense) async {
    final response = await http.patch(
      Uri.parse('$baseUrl${ApiConfig.expenseById(expense.id)}'),
      headers: _headers,
      body: jsonEncode(expense.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Expense.fromJson(data);
    } else {
      throw Exception('Erreur lors de la mise à jour de la dépense');
    }
  }

  static Future<void> deleteExpense(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConfig.expenseById(id)}'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression de la dépense');
    }
  }

  // Debts endpoints
  static Future<List<Debt>> getDebts({String? status}) async {
    final uri = status != null
        ? Uri.parse('$baseUrl${ApiConfig.debts}?status=$status')
        : Uri.parse('$baseUrl${ApiConfig.debts}');
    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Debt.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des dettes');
    }
  }

  static Future<double> getDebtsTotal() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.debtsTotal}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['total'] ?? 0).toDouble();
    } else {
      throw Exception('Erreur lors de la récupération du total des dettes');
    }
  }

  static Future<int> getDebtsClientsCount() async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.debtsClientsCount}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['count'] ?? 0;
    } else {
      throw Exception(
        'Erreur lors de la récupération du nombre de clients avec dettes',
      );
    }
  }

  static Future<Debt> getDebtById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.debtById(id)}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Debt.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération de la dette');
    }
  }

  static Future<Debt> createDebt(Debt debt) async {
    final response = await http.post(
      Uri.parse('$baseUrl${ApiConfig.debts}'),
      headers: _headers,
      body: jsonEncode(debt.toCreateJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Debt.fromJson(data);
    } else {
      throw Exception('Erreur lors de la création de la dette');
    }
  }

  static Future<Debt> updateDebt(Debt debt) async {
    final response = await http.patch(
      Uri.parse('$baseUrl${ApiConfig.debtById(debt.id)}'),
      headers: _headers,
      body: jsonEncode(debt.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Debt.fromJson(data);
    } else {
      throw Exception('Erreur lors de la mise à jour de la dette');
    }
  }

  static Future<Debt> payDebt(int id, double amount) async {
    final response = await http.put(
      Uri.parse('$baseUrl${ApiConfig.debtPay(id)}'),
      headers: _headers,
      body: jsonEncode({'amount': amount}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Debt.fromJson(data);
    } else {
      throw Exception('Erreur lors du paiement de la dette');
    }
  }

  static Future<void> deleteDebt(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl${ApiConfig.debtById(id)}'),
      headers: _headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de la suppression de la dette');
    }
  }

  // Dashboard endpoints
  static Future<DashboardStats> getDashboardStats(String period) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.dashboardStats}?period=$period'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return DashboardStats.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération des statistiques');
    }
  }

  static Future<List<DashboardHistoryItem>> getDashboardHistory(
    String period,
  ) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.dashboardHistory}?period=$period'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => DashboardHistoryItem.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération de l\'historique');
    }
  }

  // Operations endpoints
  static Future<List<Operation>> getOperations({
    String? period,
    bool? debtsOnly,
  }) async {
    final queryParams = <String, String>{};
    if (period != null) queryParams['period'] = period;
    if (debtsOnly == true) queryParams['debts'] = 'true';

    final uri = queryParams.isEmpty
        ? Uri.parse('$baseUrl${ApiConfig.operations}')
        : Uri.parse('$baseUrl${ApiConfig.operations}')
            .replace(queryParameters: queryParams);

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Operation.fromJson(json)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des opérations');
    }
  }

  static Future<Operation> getOperationById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl${ApiConfig.operationById(id)}'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Operation.fromJson(data);
    } else {
      throw Exception('Erreur lors de la récupération de l\'opération');
    }
  }
}
