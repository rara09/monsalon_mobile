import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/sale.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class VentesPage extends StatefulWidget {
  const VentesPage({super.key});

  @override
  State<VentesPage> createState() => _VentesPageState();
}

class _VentesPageState extends State<VentesPage> {
  bool _isLoading = true;
  String _searchQuery = '';

  String _selectedPeriod = 'Aujourd\'hui';
  String _selectedType = 'Produits';
  String _selectedStatus = 'Tous';

  List<Sale> _sales = [];
  List<_SaleLine> _lines = [];

  static const List<String> _periodOptions = [
    'Aujourd\'hui',
    'Cette semaine',
    'Ce mois',
  ];

  static const List<String> _typeOptions = [
    'Produits',
    // 'Services' (à brancher plus tard si besoin)
  ];

  static const List<String> _statusOptions = [
    'Tous',
    'Dettes',
  ];

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    setState(() => _isLoading = true);
    try {
      final sales = await ApiService.getSales();
      if (!mounted) return;
      setState(() {
        _sales = sales;
        _recomputeLines();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _recomputeLines() {
    final now = DateTime.now();

    DateTime start;
    DateTime end;
    if (_selectedPeriod == 'Aujourd\'hui') {
      start = DateTime(now.year, now.month, now.day);
      end = start.add(const Duration(days: 1));
    } else if (_selectedPeriod == 'Cette semaine') {
      // Week starts Monday
      final monday = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: (now.weekday - DateTime.monday)));
      start = DateTime(monday.year, monday.month, monday.day);
      end = start.add(const Duration(days: 7));
    } else {
      // Ce mois
      start = DateTime(now.year, now.month, 1);
      end = DateTime(now.year, now.month + 1, 1);
    }

    final q = _searchQuery.trim().toLowerCase();
    final statusDebtOnly = _selectedStatus == 'Dettes';

    final filteredSales = _sales.where((s) {
      final created = s.createdAt ?? now;
      final inRange = created.isAfter(start) && created.isBefore(end);
      final statusOk = !statusDebtOnly || s.isDebt;
      return inRange && statusOk;
    }).toList();

    final lines = <_SaleLine>[];
    for (final sale in filteredSales) {
      for (final item in sale.items) {
        final product = item.product;
        final name = product?.name ?? 'Produit';
        if (q.isNotEmpty && !name.toLowerCase().contains(q)) continue;
        lines.add(_SaleLine(sale: sale, item: item));
      }
    }

    // Sort newest first
    lines.sort((a, b) {
      final ad = a.sale.createdAt ?? now;
      final bd = b.sale.createdAt ?? now;
      return bd.compareTo(ad);
    });

    _lines = lines;
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);

    if (d.isAtSameMomentAs(today)) {
      return DateFormat('HH:mm').format(date);
    }
    if (d.isAtSameMomentAs(today.subtract(const Duration(days: 1)))) {
      return 'Hier';
    }
    return DateFormat('dd/MM').format(date);
  }

  String _money(double v) => NumberFormat('#,###').format(v);

  double get _totalSales => _lines
      .where((l) => l.sale.isPaid)
      .fold(0.0, (sum, l) => sum + l.amount);

  double get _totalDebts => _lines
      .where((l) => l.sale.isDebt)
      .fold(0.0, (sum, l) => sum + l.amount);

  Future<void> _selectFromSheet({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onSelected,
  }) async {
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            ...options.map(
              (o) => ListTile(
                title: Text(o, style: const TextStyle(color: Colors.white)),
                trailing: o == current
                    ? const Icon(Icons.check, color: AppTheme.accentPink)
                    : null,
                onTap: () => Navigator.of(context).pop(o),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (!mounted || selected == null) return;
    onSelected(selected);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearch(),
            _buildFilters(),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.accentPink,
                        ),
                      ),
                    )
                  : _lines.isEmpty
                      ? Center(
                          child: Text(
                            'Aucune vente',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                          itemCount: _lines.length,
                          itemBuilder: (_, i) => _buildLine(_lines[i]),
                        ),
            ),
            _buildSummary(),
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
            'Ventes produits',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppTheme.accentPink,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ajout de vente: à implémenter'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: AppTheme.panelColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: TextField(
          onChanged: (v) {
            setState(() {
              _searchQuery = v;
              _recomputeLines();
            });
          },
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Rechercher un produit…',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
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
                // TODO: filtres avancés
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

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _FilterPill(
              label: _selectedPeriod,
              selected: true,
              onTap: () => _selectFromSheet(
                title: 'Période',
                options: _periodOptions,
                current: _selectedPeriod,
                onSelected: (v) {
                  setState(() {
                    _selectedPeriod = v;
                    _recomputeLines();
                  });
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _FilterPill(
              label: _selectedType,
              selected: false,
              onTap: () => _selectFromSheet(
                title: 'Type',
                options: _typeOptions,
                current: _selectedType,
                onSelected: (v) {
                  setState(() {
                    _selectedType = v;
                    _recomputeLines();
                  });
                },
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _FilterPill(
              label: _selectedStatus == 'Tous' ? 'Dettes' : _selectedStatus,
              selected: _selectedStatus != 'Tous',
              onTap: () => _selectFromSheet(
                title: 'Filtre',
                options: _statusOptions,
                current: _selectedStatus,
                onSelected: (v) {
                  setState(() {
                    _selectedStatus = v;
                    _recomputeLines();
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLine(_SaleLine line) {
    final sale = line.sale;
    final item = line.item;
    final product = item.product;
    final name = product?.name ?? 'Produit';
    final isPaid = sale.isPaid;

    final statusText = isPaid ? 'PAYÉ' : 'DETTE';
    final statusColor = isPaid ? AppTheme.accentGreen : Colors.redAccent;
    final amountColor = isPaid ? AppTheme.accentPink : Colors.white54;

    final createdAt = sale.createdAt ?? DateTime.now();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _ProductThumb(product: product, seed: name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Qté: x${item.quantity} • ${_formatTime(createdAt)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(line.amount),
                style: TextStyle(
                  color: amountColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  decoration: isPaid ? null : TextDecoration.lineThrough,
                  decorationColor: Colors.white54,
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

  Widget _buildSummary() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.accentPink,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL VENTES',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_money(_totalSales)} CFA',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.white.withValues(alpha: 0.25),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'DETTES PRODUITS',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_money(_totalDebts)} CFA',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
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

class _SaleLine {
  final Sale sale;
  final SaleItem item;
  const _SaleLine({required this.sale, required this.item});

  double get amount {
    if (item.totalPrice > 0) return item.totalPrice;
    return item.quantity * item.unitPrice;
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.accentPink : AppTheme.panelColor,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}

class _ProductThumb extends StatelessWidget {
  final Product? product;
  final String seed;
  const _ProductThumb({required this.product, required this.seed});

  List<Color> _colors() {
    final palettes = <List<Color>>[
      [const Color(0xFFD4A574), const Color(0xFFE8C5A0)],
      [const Color(0xFF87CEEB), const Color(0xFFFF8C42)],
      [const Color(0xFF90EE90), const Color(0xFF87CEFA)],
      [const Color(0xFFDDA0DD), const Color(0xFFFFB6C1)],
      [const Color(0xFF4A5568), const Color(0xFF718096)],
    ];
    final idx = seed.hashCode.abs() % palettes.length;
    return palettes[idx];
  }

  @override
  Widget build(BuildContext context) {
    final img = product?.image?.trim();
    final colors = _colors();

    Widget child;
    if (img != null && (img.startsWith('http://') || img.startsWith('https://'))) {
      child = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          img,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(colors),
        ),
      );
    } else {
      child = _fallback(colors);
    }

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }

  Widget _fallback(List<Color> colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
    );
  }
}

