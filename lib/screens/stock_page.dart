import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'new_product_page.dart';

class StockPage extends StatefulWidget {
  const StockPage({super.key});

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'Tous';

  List<Product> _products = [];
  List<Product> _filtered = [];

  static const _categories = <_CatFilter>[
    _CatFilter(api: null, label: 'Tous'),
    _CatFilter(api: 'Hair', label: 'Cheveux'),
    _CatFilter(api: 'Nails', label: 'Ongles'),
    _CatFilter(api: 'Aesthetics', label: 'Soins'),
    _CatFilter(api: 'Accessories', label: 'Accessoires'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final products = await ApiService.getProducts();
      if (!mounted) return;
      setState(() {
        _products = products;
        _applyFilters();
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

  void _applyFilters() {
    final q = _searchQuery.trim().toLowerCase();
    final selectedApi = _categories
        .firstWhere((c) => c.label == _selectedCategory, orElse: () => _categories[0])
        .api;

    _filtered = _products.where((p) {
      final matchesCategory = selectedApi == null || p.category == selectedApi;
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          (p.description ?? '').toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  int get _criticalCount =>
      _products.where((p) => p.isLowStock || p.isOutOfStock).length;

  String _categoryLabel(String api) {
    return _categories.firstWhere((c) => c.api == api, orElse: () => const _CatFilter(api: null, label: 'Autre')).label;
  }

  String _money(double v) => NumberFormat('#,##0.##').format(v);

  Future<void> _openNewProduct() async {
    final created = await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NewProductPage()),
    );
    if (!mounted) return;
    if (created == true) await _load();
  }

  Future<void> _addStock(Product p) async {
    final controller = TextEditingController(text: '1');
    final add = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppTheme.panelColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ajouter du stock',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                p.name,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(border: InputBorder.none, hintText: 'Quantité à ajouter'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final v = int.tryParse(controller.text.trim()) ?? 0;
                    Navigator.of(context).pop(v);
                  },
                  child: const Text('Valider'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (add == null || add <= 0 || !mounted) return;

    try {
      final newStock = (p.stockLevel + add).clamp(0, 1000000000);
      final updated = await ApiService.updateProductStock(p.id, newStock);
      if (!mounted) return;
      setState(() {
        _products = _products.map((x) => x.id == p.id ? updated : x).toList();
        _applyFilters();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    }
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
            _buildCategories(),
            if (_criticalCount > 0) _buildCriticalBanner(_criticalCount),
            const SizedBox(height: 6),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentPink),
                      ),
                    )
                  : _filtered.isEmpty
                      ? Center(
                          child: Text(
                            'Aucun produit',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => _buildProductCard(_filtered[i]),
                        ),
            ),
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
            'Gestion du stock',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const Spacer(),
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(color: AppTheme.accentPink, shape: BoxShape.circle),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: _openNewProduct,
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
              _applyFilters();
            });
          },
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Rechercher un produit…',
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
            prefixIcon: Icon(Icons.search, color: Colors.white.withValues(alpha: 0.5)),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final c = _categories[i];
          final selected = _selectedCategory == c.label;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = c.label;
                _applyFilters();
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selected ? AppTheme.accentPink : AppTheme.panelColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                c.label,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCriticalBanner(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2B0E17),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.45)),
        ),
        child: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$count produits sont en rupture de stock critique',
                style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(Product p) {
    final isCritical = p.isLowStock || p.isOutOfStock;
    final badgeText = p.isOutOfStock ? 'ÉPUISÉ' : (p.isCriticalLowStock ? 'CRITIQUE' : null);
    final badgeColor = p.isOutOfStock ? Colors.white24 : Colors.redAccent.withValues(alpha: 0.25);
    final badgeTextColor = p.isOutOfStock ? Colors.white70 : Colors.redAccent;
    final barColor = p.isOutOfStock
        ? Colors.white24
        : (p.isLowStock ? Colors.redAccent : AppTheme.accentGreen);

    final denom = (p.lowStockThreshold <= 0 ? 10 : p.lowStockThreshold) * 6;
    final progress = (p.stockLevel / denom).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  color: AppTheme.panelColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: _ProductImage(image: p.image),
                ),
              ),
              if (isCritical)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                  ),
                ),
              if (p.isOutOfStock)
                Positioned.fill(
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'ÉPUISÉ',
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badgeText != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(color: badgeTextColor, fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.panelColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.edit, color: Colors.white70, size: 18),
                        onPressed: () {
                          // TODO: edit product
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${_money(p.sellingPrice)} CFA • Catégorie: ${_categoryLabel(p.category)}',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                          backgroundColor: AppTheme.panelColor,
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${p.stockLevel} ${p.stockLevel <= 1 ? 'unité' : 'unités'}',
                      style: TextStyle(
                        color: p.isLowStock ? Colors.redAccent : Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 44,
            child: OutlinedButton(
              onPressed: () => _addStock(p),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: AppTheme.panelColor,
                side: BorderSide(color: AppTheme.accentPink.withValues(alpha: 0.7)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('+ Stock'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CatFilter {
  final String? api;
  final String label;
  const _CatFilter({required this.api, required this.label});
}

class _ProductImage extends StatelessWidget {
  final String? image;
  const _ProductImage({required this.image});

  @override
  Widget build(BuildContext context) {
    final img = image?.trim();
    if (img == null || img.isEmpty) {
      return Container(
        color: AppTheme.panelColor,
        child: const Icon(Icons.inventory_2, color: Colors.white54),
      );
    }
    if (img.startsWith('http://') || img.startsWith('https://')) {
      return Image.network(
        img,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          color: AppTheme.panelColor,
          child: const Icon(Icons.inventory_2, color: Colors.white54),
        ),
      );
    }
    // Unknown base URL for relative images: show placeholder
    return Container(
      color: AppTheme.panelColor,
      child: const Icon(Icons.image, color: Colors.white54),
    );
  }
}

