import 'package:flutter/material.dart';
import 'package:monsalon/screens/new_service_page.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/dashboard.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedPeriod = 'day'; // day, week, month, year
  DashboardStats? _stats;
  List<DashboardHistoryItem> _history = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final stats = await ApiService.getDashboardStats(_selectedPeriod);
      // final history = await ApiService.getDashboardHistory(_selectedPeriod);
      final history = stats.recentActivities != null
          ? stats.recentActivities!
                .map((item) => DashboardHistoryItem.fromJson(item))
                .toList()
                .cast<DashboardHistoryItem>()
          : [];

      setState(() {
        _stats = stats;
        _history = history.cast<DashboardHistoryItem>();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onPeriodChanged(String period) {
    setState(() {
      _selectedPeriod = period;
    });
    _loadDashboardData();
  }

  void _openAdd(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const HairstylePage()));
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]} ')} F';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.accentPink,
                  ),
                ),
              )
            : _error != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Erreur: $_error',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadDashboardData,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadDashboardData,
                color: AppTheme.accentPink,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top header with greeting and profile
                      _buildHeader(),
                      const SizedBox(height: 24),

                      // Period filter tabs
                      _buildPeriodTabs(),
                      const SizedBox(height: 24),

                      // Total Revenue Card with chart
                      if (_stats != null) _buildRevenueCard(_stats!),
                      const SizedBox(height: 20),

                      // Metric cards grid
                      if (_stats != null) _buildMetricsGrid(_stats!),
                      const SizedBox(height: 24),

                      // Recent Activity section
                      _buildRecentActivitySection(),
                    ],
                  ),
                ),
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAdd(context),
        backgroundColor: AppTheme.accentPink,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final firstName = authProvider.user?.firstName ?? 'Utilisateur';

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bonjour, $firstName',
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tableau de bord',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.accentPink.withValues(alpha: 0.2),
              child: const Icon(
                Icons.person,
                color: AppTheme.accentPink,
                size: 28,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPeriodTabs() {
    final periods = [
      {'key': 'day', 'label': 'Jour'},
      {'key': 'week', 'label': 'Semaine'},
      {'key': 'month', 'label': 'Mois'},
    ];

    return Row(
      children: periods.map((period) {
        final isSelected = _selectedPeriod == period['key'];
        return Expanded(
          child: GestureDetector(
            onTap: () => _onPeriodChanged(period['key']!),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.accentPink : AppTheme.cardColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  period['label']!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRevenueCard(DashboardStats stats) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Chiffre d\'affaires Total',
            style: TextStyle(color: AppTheme.accentPink, fontSize: 14),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _formatCurrency(stats.totalRevenue),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              /* Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentGreen,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.arrow_upward, size: 16, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      '+12%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ), */
            ],
          ),
          // const SizedBox(height: 20),
          // Simple bar chart representation
          /* SizedBox(
            height: 60,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(7, (index) {
                final height = (30 + (index % 5) * 8).toDouble();
                return Container(
                  width: 20,
                  height: height,
                  decoration: BoxDecoration(
                    color: AppTheme.accentPink,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ), */
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(DashboardStats stats) {
    // Note: Pour "Ventes Produits", on utilise salesCount pour le nombre
    // Si l'API retourne un montant spécifique pour les ventes de produits,
    // il faudra l'ajouter au modèle DashboardStats et l'utiliser ici
    final productSalesAmount =
        0.0; // TODO: Remplacer par la valeur réelle de l'API si disponible

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                icon: Icons.content_cut,
                iconColor: Colors.blue,
                title: 'Coiffures',
                value: '${stats.servicesCount}',
                isAmount: false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                icon: Icons.local_offer,
                iconColor: Colors.purple,
                title: 'Ventes Produits',
                value: productSalesAmount > 0
                    ? _formatCurrency(productSalesAmount)
                    : '${stats.salesCount}',
                isAmount: productSalesAmount > 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                icon: Icons.warning_amber_rounded,
                iconColor: Colors.orange,
                title: 'Dettes Clients',
                value: _formatCurrency(stats.totalDebts),
                isAmount: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildMetricCard(
                icon: Icons.account_balance_wallet,
                iconColor: AppTheme.accentPink,
                title: 'Dépenses',
                value: _formatCurrency(stats.totalExpenses),
                isAmount: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required bool isAmount,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: icon == Icons.warning_amber_rounded
                  ? Colors.orange
                  : Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Activité Récente',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            GestureDetector(
              onTap: () {
                // Navigate to full history page if needed
              },
              child: const Text(
                'Voir tout',
                style: TextStyle(color: AppTheme.accentPink, fontSize: 14),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_history.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(
              child: Text(
                'Aucune activité récente',
                style: TextStyle(color: Colors.white54),
              ),
            ),
          )
        else
          ..._history.take(10).map((item) => _buildActivityItem(item)),
      ],
    );
  }

  Widget _buildActivityItem(DashboardHistoryItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formatTime(item.date),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (item.type.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item.type,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            _formatCurrency(item.amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
