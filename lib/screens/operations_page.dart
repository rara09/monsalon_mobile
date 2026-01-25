import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/operation.dart';
import '../services/api_service.dart';
import 'new_service_page.dart';

class OperationsPage extends StatefulWidget {
  const OperationsPage({super.key});

  @override
  State<OperationsPage> createState() => _OperationsPageState();
}

class _OperationsPageState extends State<OperationsPage> {
  List<Operation> _operations = [];
  List<Operation> _filteredOperations = [];
  bool _isLoading = true;
  String _selectedPeriod = 'Aujourd\'hui';
  bool _debtsSelected = false;
  String _searchQuery = '';
  double _todayTotal = 0.0;
  double _debtsTotal = 0.0;

  @override
  void initState() {
    super.initState();
    _loadOperations();
  }

  Future<void> _loadOperations() async {
    setState(() {
      _isLoading = true;
    });

    try {
      String? period;
      bool? debtsOnly;

      if (_debtsSelected) {
        debtsOnly = true;
      } else if (_selectedPeriod == 'Aujourd\'hui') {
        period = 'today';
      } else if (_selectedPeriod == 'Cette semaine') {
        period = 'week';
      }

      final operations = await ApiService.getOperations(
        period: period,
        debtsOnly: debtsOnly,
      );

      setState(() {
        _operations = operations;
        _filteredOperations = operations;
        _calculateTotals();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _calculateTotals() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Calculate today's total from paid operations
    _todayTotal = _operations
        .where((op) {
          final opDate = DateTime(
            op.serviceDate.year,
            op.serviceDate.month,
            op.serviceDate.day,
          );
          return opDate.isAtSameMomentAs(today) && op.isPaid;
        })
        .fold(0.0, (sum, op) => sum + op.amount);

    // Calculate total debts (all operations that are debts)
    _debtsTotal = _operations
        .where((op) => op.isDebt)
        .fold(0.0, (sum, op) => sum + op.amount);
  }

  void _filterOperations() {
    if (_searchQuery.isEmpty) {
      setState(() {
        _filteredOperations = _operations;
      });
      return;
    }

    final query = _searchQuery.toLowerCase();
    setState(() {
      _filteredOperations = _operations.where((op) {
        return op.clientName.toLowerCase().contains(query) ||
            op.name.toLowerCase().contains(query) ||
            op.type.toLowerCase().contains(query);
      }).toList();
    });
  }

  Future<void> _onPeriodChanged(String periodLabel) async {
    setState(() {
      _selectedPeriod = periodLabel;
      _debtsSelected = false;
    });
    await _loadOperations();
  }

  Future<void> _toggleDebts() async {
    setState(() {
      _debtsSelected = !_debtsSelected;
    });
    await _loadOperations();
  }

  Color _getAvatarColor(String name) {
    final colors = [
      [const Color(0xFFD4A574), const Color(0xFFE8C5A0)],
      [const Color(0xFF4A5568), const Color(0xFF718096)],
      [const Color(0xFFFF8C42), const Color(0xFF87CEEB)],
      [const Color(0xFFDDA0DD), const Color(0xFFFFB6C1)],
      [const Color(0xFF90EE90), const Color(0xFF87CEFA)],
      [const Color(0xFFFFD700), const Color(0xFFFFA500)],
    ];
    final index = name.hashCode % colors.length;
    return colors[index.abs()][0];
  }

  Color _getAvatarColor2(String name) {
    final colors = [
      [const Color(0xFFD4A574), const Color(0xFFE8C5A0)],
      [const Color(0xFF4A5568), const Color(0xFF718096)],
      [const Color(0xFFFF8C42), const Color(0xFF87CEEB)],
      [const Color(0xFFDDA0DD), const Color(0xFFFFB6C1)],
      [const Color(0xFF90EE90), const Color(0xFF87CEFA)],
      [const Color(0xFFFFD700), const Color(0xFFFFA500)],
    ];
    final index = name.hashCode % colors.length;
    return colors[index.abs()][1];
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final opDate = DateTime(date.year, date.month, date.day);

    if (opDate.isAtSameMomentAs(today)) {
      return DateFormat('HH:mm').format(date);
    } else if (opDate.isAtSameMomentAs(today.subtract(const Duration(days: 1)))) {
      return 'Hier';
    } else {
      return DateFormat('dd/MM').format(date);
    }
  }

  String _formatAmount(double amount) {
    return NumberFormat('#,###').format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Custom Header
            _buildHeader(),
            // Search Bar
            _buildSearchBar(),
            // Filters
            _buildFilterButtons(),
            // Operations List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.accentPink,
                        ),
                      ),
                    )
                  : _filteredOperations.isEmpty
                      ? Center(
                          child: Text(
                            'Aucune opération trouvée',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 16,
                            ),
                          ),
                        )
                      : _buildOperationsList(),
            ),
            // Summary Section
            _buildSummarySection(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Text(
            'Coiffures',
            textAlign: TextAlign.left,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.accentPink,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HairstylePage()),
                );
                if (!mounted) return;
                await _loadOperations();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.panelColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
            _filterOperations();
          },
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Rechercher une coiffure ou un client',
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.5),
            ),
            prefixIcon: Icon(
              Icons.search,
              color: Colors.white.withValues(alpha: 0.5),
            ),
            suffixIcon: IconButton(
              icon: Icon(
                Icons.filter_list,
                color: Colors.white.withValues(alpha: 0.5),
              ),
              onPressed: () {
                // TODO: Show filter options
              },
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: _buildPeriodSelect()),
          const SizedBox(width: 10),
          _buildDebtsTab(),
        ],
      ),
    );
  }

  Widget _buildPeriodSelect() {
    const periodOptions = <String>['Aujourd\'hui', 'Cette semaine'];
    final bg = _debtsSelected ? AppTheme.panelColor : AppTheme.accentPink;
    final fg = _debtsSelected
        ? Colors.white.withValues(alpha: 0.85)
        : Colors.white;

    return GestureDetector(
      onTap: () async {
        final selected = await showModalBottomSheet<String>(
          context: context,
          backgroundColor: AppTheme.panelColor,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          builder: (_) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                ...periodOptions.map(
                  (p) => ListTile(
                    title: Text(
                      p,
                      style: const TextStyle(color: Colors.white),
                    ),
                    trailing: p == _selectedPeriod
                        ? const Icon(
                            Icons.check,
                            color: AppTheme.accentPink,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(p),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );

        if (selected == null || !mounted) return;
        await _onPeriodChanged(selected);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _selectedPeriod,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.keyboard_arrow_down,
              color: fg,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDebtsTab() {
    final bg = _debtsSelected ? AppTheme.accentPink : AppTheme.panelColor;
    return GestureDetector(
      onTap: _toggleDebts,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          'Dettes',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildOperationsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _filteredOperations.length,
      itemBuilder: (context, index) {
        final operation = _filteredOperations[index];
        return _buildOperationItem(operation);
      },
    );
  }

  Widget _buildOperationItem(Operation operation) {
    final isPaid = operation.isPaid;
    final statusColor = isPaid ? AppTheme.accentPink : Colors.red;
    final statusText = isPaid ? 'PAYÉ' : 'DETTE';
    final avatarColor1 = _getAvatarColor(operation.clientName);
    final avatarColor2 = _getAvatarColor2(operation.clientName);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Avatar
          Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [avatarColor1, avatarColor2],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.accentPink,
                    width: 2,
                  ),
                ),
                child: operation.clientName == 'Client Inconnu'
                    ? const Icon(Icons.person, color: Colors.white, size: 28)
                    : Center(
                        child: Text(
                          operation.clientName[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: isPaid ? Colors.green : Colors.red,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.cardColor,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          // Client Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  operation.clientName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${operation.name} • ${_formatTime(operation.serviceDate)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Amount
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatAmount(operation.amount),
                style: TextStyle(
                  color: statusColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'CFA',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.accentPink,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL AUJOURD\'HUI',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatAmount(_todayTotal)} CFA',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withValues(alpha: 0.3),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'DETTES',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatAmount(_debtsTotal)} CFA',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
