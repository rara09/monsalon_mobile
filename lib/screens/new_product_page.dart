import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class NewProductPage extends StatefulWidget {
  const NewProductPage({super.key});

  @override
  State<NewProductPage> createState() => _NewProductPageState();
}

class _NewProductPageState extends State<NewProductPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _costController = TextEditingController();
  final _sellingController = TextEditingController();
  final _thresholdController = TextEditingController(text: '5');
  final _stockController = TextEditingController(text: '0');

  String _category = 'Hair';
  bool _lowStockAlert = true;
  XFile? _imageFile;

  bool _isSaving = false;

  // Used by the image picker bottom sheet
  static const String _imageActionRemove = '__remove__';

  static const _categories = <_CategoryOption>[
    _CategoryOption(value: 'Hair', label: 'Cheveux', icon: Icons.content_cut),
    _CategoryOption(value: 'Nails', label: 'Ongles', icon: Icons.spa),
    _CategoryOption(value: 'Aesthetics', label: 'Soins', icon: Icons.face),
    _CategoryOption(value: 'Accessories', label: 'Accessoires', icon: Icons.shopping_bag),
  ];

  String _money(double v) => NumberFormat('#,##0.##').format(v);

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _costController.dispose();
    _sellingController.dispose();
    _thresholdController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final action = await showModalBottomSheet<Object>(
      context: context,
      backgroundColor: AppTheme.panelColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppTheme.accentPink),
              title: const Text('Choisir depuis la galerie', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera, color: AppTheme.accentPink),
              title: const Text('Prendre une photo', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            if (_imageFile != null)
              ListTile(
                leading: Icon(Icons.delete, color: Colors.white.withValues(alpha: 0.75)),
                title: const Text('Supprimer la photo', style: TextStyle(color: Colors.white)),
                onTap: () => Navigator.of(context).pop(_imageActionRemove),
              ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );

    if (!mounted) return;
    if (action == null) {
      // dismissed
      return;
    }

    if (action == _imageActionRemove) {
      setState(() => _imageFile = null);
      return;
    }

    if (action is! ImageSource) return;

    XFile? file;
    try {
      file = await picker.pickImage(
        source: action,
        imageQuality: 85,
        maxWidth: 2000,
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(
            'Impossible d’ouvrir le sélecteur d’image (${e.code}). '
            'Fais un arrêt complet de l’app puis relance (pas hot-reload).',
          ),
        ),
      );
      return;
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Erreur image: $e'),
        ),
      );
      return;
    }

    if (!mounted || file == null) return;
    setState(() => _imageFile = file);
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final cost = double.tryParse(_costController.text.trim()) ?? 0.0;
    final selling = double.tryParse(_sellingController.text.trim()) ?? 0.0;
    final threshold = int.tryParse(_thresholdController.text.trim()) ?? 0;
    final stockLevel = int.tryParse(_stockController.text.trim()) ?? -1;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez renseigner le nom du produit.')),
      );
      return;
    }
    if (cost < 0 || selling < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prix invalide.')),
      );
      return;
    }
    if (_lowStockAlert && threshold <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seuil de stock invalide.')),
      );
      return;
    }
    if (stockLevel < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Niveau de stock invalide.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final payload = Product(
        id: 0,
        name: name,
        category: _category,
        costPrice: cost,
        sellingPrice: selling,
        stockLevel: stockLevel,
        image: null,
        description: description.isEmpty ? null : description,
        lowStockAlert: _lowStockAlert,
        lowStockThreshold: _lowStockAlert ? threshold : 0,
        createdAt: null,
        updatedAt: null,
      );

      if (_imageFile != null) {
        await ApiService.createProductWithImage(
          product: payload,
          imageFile: File(_imageFile!.path),
        );
      } else {
        await ApiService.createProduct(payload);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau produit')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppTheme.cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: _imageFile == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_a_photo,
                                color: AppTheme.accentPink,
                                size: 34,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Ajouter une photo',
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              File(_imageFile!.path),
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              const Text(
                'Nom du produit',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              _InputBox(
                child: TextField(
                  controller: _nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Ex: Shampoing kératine 500ml',
                  ),
                ),
              ),

              const SizedBox(height: 18),
              const Text(
                'Catégorie',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final c = _categories[i];
                    final selected = _category == c.value;
                    return ChoiceChip(
                      selected: selected,
                      onSelected: (_) => setState(() => _category = c.value),
                      backgroundColor: AppTheme.cardColor,
                      selectedColor: AppTheme.accentPink,
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(c.icon, size: 16, color: Colors.white),
                          const SizedBox(width: 6),
                          Text(c.label, style: const TextStyle(color: Colors.white)),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),
              const Text(
                'Tarification',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _LabeledField(
                      label: 'Prix d\'achat',
                      child: _InputBox(
                        child: TextField(
                          controller: _costController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(border: InputBorder.none, hintText: '0.00'),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _LabeledField(
                      label: 'Prix de vente',
                      child: _InputBox(
                        child: TextField(
                          controller: _sellingController,
                          keyboardType: TextInputType.number,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(border: InputBorder.none, hintText: '0.00'),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Builder(
                builder: (_) {
                  final cost = double.tryParse(_costController.text.trim()) ?? 0.0;
                  final selling = double.tryParse(_sellingController.text.trim()) ?? 0.0;
                  final profit = selling - cost;
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'Profit estimé: ${_money(profit)}',
                      style: TextStyle(
                        color: profit >= 0 ? AppTheme.accentGreen : Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 18),
              const Text(
                'Niveau de stock',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              _InputBox(
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Quantité actuelle',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: '0',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),
              _InputBox(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3A251B),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.notifications, color: Colors.orangeAccent),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Alerte stock bas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                              SizedBox(height: 2),
                              Text('Recevoir une alerte en cas de stock bas', style: TextStyle(color: Colors.white60)),
                            ],
                          ),
                        ),
                        Switch(
                          value: _lowStockAlert,
                          activeColor: AppTheme.accentPink,
                          onChanged: (v) => setState(() => _lowStockAlert = v),
                        ),
                      ],
                    ),
                    if (_lowStockAlert) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text('Alerter en dessous de :', style: TextStyle(color: Colors.white.withValues(alpha: 0.75))),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 70,
                            child: _InputBox(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              child: TextField(
                                controller: _thresholdController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(border: InputBorder.none),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('unités', style: TextStyle(color: Colors.white.withValues(alpha: 0.75))),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),
              const Text(
                'Description',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              _InputBox(
                child: TextField(
                  controller: _descriptionController,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(border: InputBorder.none, hintText: 'Optionnel'),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(_isSaving ? 'Enregistrement…' : 'Enregistrer'),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryOption {
  final String value;
  final String label;
  final IconData icon;
  const _CategoryOption({required this.value, required this.label, required this.icon});
}

class _InputBox extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const _InputBox({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool accent;
  const _SquareIconButton({required this.icon, required this.onTap, this.accent = false});

  @override
  Widget build(BuildContext context) {
    final bg = accent ? AppTheme.accentPink : AppTheme.panelColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

