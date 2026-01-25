import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:monsalon/models/service.dart';
import '../theme/app_theme.dart';
import '../models/client.dart';
import '../services/api_service.dart';

class HairstylePage extends StatefulWidget {
  const HairstylePage({super.key});

  @override
  State<HairstylePage> createState() => _HairstylePageState();
}

class _HairstylePageState extends State<HairstylePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  DateTime _serviceDate = DateTime.now();

  String _type = 'Coupe';
  String _paymentMethod = 'Espèces';

  List<Client> _clients = [];
  bool _isLoadingClients = false;

  Client? _selectedClient;
  String? _guestName;

  bool _isSaving = false;

  static const List<String> _typeOptions = [
    'Coupe',
    'Tresses',
    'Tissage',
    'Chignon',
    'Autre',
  ];

  static const List<String> _paymentOptions = [
    'Espèces',
    'Mobile Money',
    'Carte',
    'Crédit',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    setState(() => _isLoadingClients = true);
    try {
      final clients = await ApiService.getClients();
      if (!mounted) return;
      setState(() {
        _clients = clients;
        _isLoadingClients = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingClients = false);
    }
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(dt.year, dt.month, dt.day);
    if (d.isAtSameMomentAs(today)) {
      return "Aujourd'hui, ${DateFormat('HH:mm').format(dt)}";
    }
    if (d.isAtSameMomentAs(today.subtract(const Duration(days: 1)))) {
      return "Hier, ${DateFormat('HH:mm').format(dt)}";
    }
    return DateFormat('dd/MM, HH:mm').format(dt);
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _serviceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppTheme.accentPink,
            surface: AppTheme.panelColor,
          ),
        ),
        child: child!,
      ),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_serviceDate),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppTheme.accentPink,
            surface: AppTheme.panelColor,
          ),
        ),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;

    setState(() {
      _serviceDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _pickClient() async {
    if (_isLoadingClients) return;

    final selected = await showModalBottomSheet<_ClientSelection>(
      context: context,
      backgroundColor: AppTheme.panelColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        String query = '';

        List<Client> filtered() {
          final q = query.trim().toLowerCase();
          if (q.isEmpty) return _clients;
          return _clients
              .where((c) => c.fullName.toLowerCase().contains(q))
              .toList();
        }

        return StatefulBuilder(
          builder: (context, setModalState) => SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      autofocus: true,
                      onChanged: (v) => setModalState(() => query = v),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un client…',
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                        filled: true,
                        fillColor: AppTheme.cardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        if (query.trim().isNotEmpty)
                          ListTile(
                            leading: const Icon(
                              Icons.person_add_alt_1,
                              color: AppTheme.accentPink,
                            ),
                            title: Text(
                              "Utiliser \"${query.trim()}\"",
                              style: const TextStyle(color: Colors.white),
                            ),
                            subtitle: Text(
                              'Client non enregistré (invité)',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                            onTap: () => Navigator.of(context).pop(
                              _ClientSelection.guest(query.trim()),
                            ),
                          ),
                        ...filtered().map(
                          (c) => ListTile(
                            leading: const Icon(Icons.person, color: Colors.white70),
                            title: Text(
                              c.fullName,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onTap: () =>
                                Navigator.of(context).pop(_ClientSelection.client(c)),
                          ),
                        ),
                        if (!_isLoadingClients && filtered().isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              'Aucun client trouvé',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (selected == null || !mounted) return;
    setState(() {
      if (selected.client != null) {
        _selectedClient = selected.client;
        _guestName = null;
      } else {
        _selectedClient = null;
        _guestName = selected.guestName;
      }
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;

    final name = _nameController.text.trim();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez renseigner le nom du service.')),
      );
      return;
    }
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez renseigner un montant valide.')),
      );
      return;
    }
    if (_selectedClient == null && (_guestName == null || _guestName!.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sélectionnez un client ou renseignez un nom (invité).',
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      // Si "Crédit", on envoie un paymentMethod vide pour représenter une dette.
      final paymentMethod = _paymentMethod == 'Crédit' ? '' : _paymentMethod;

      final payload = Service(
        id: 0,
        name: name,
        type: _type,
        amount: amount,
        paymentMethod: paymentMethod,
        serviceDate: _serviceDate,
        clientId: _selectedClient?.id,
        guestName: _selectedClient == null ? _guestName?.trim() : null,
        client: null,
        clientName: _selectedClient?.fullName,
      );

      await ApiService.createService(payload);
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
      appBar: AppBar(title: const Text('Nouvelle Coiffure')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            const Text('Date & Heure', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDateTime,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_formatDateTime(_serviceDate))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Type',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            _SelectBox(
              icon: Icons.category,
              value: _type,
              options: _typeOptions,
              onChanged: (v) => setState(() => _type = v),
            ),
            const SizedBox(height: 12),
            const Text(
              'Nom du service',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.content_cut),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Ex: Coupe Homme',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Client (optionnel)',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickClient,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedClient?.fullName ??
                            (_guestName?.trim().isNotEmpty == true
                                ? _guestName!.trim()
                                : 'Sélectionner / rechercher un client'),
                        style: TextStyle(
                          color: (_selectedClient != null ||
                                  (_guestName?.trim().isNotEmpty == true))
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                    if (_isLoadingClients)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppTheme.accentPink,
                          ),
                        ),
                      )
                    else if (_selectedClient != null ||
                        (_guestName?.trim().isNotEmpty == true))
                      IconButton(
                        onPressed: () => setState(() {
                          _selectedClient = null;
                          _guestName = null;
                        }),
                        icon: Icon(
                          Icons.close,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      )
                    else
                      Icon(
                        Icons.arrow_drop_down,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Montant à payer',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: '0',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text('FCFA', style: TextStyle(color: Colors.white54)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Mode de paiement',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            _SelectBox(
              icon: Icons.payments,
              value: _paymentMethod,
              options: _paymentOptions,
              onChanged: (v) => setState(() => _paymentMethod = v),
            ),
            const SizedBox(height: 16),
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
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    )
                  : const Icon(Icons.check),
              label: Text(_isSaving ? 'Enregistrement…' : 'Enregistrer'),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClientSelection {
  final Client? client;
  final String? guestName;

  const _ClientSelection._({this.client, this.guestName});

  factory _ClientSelection.client(Client c) =>
      _ClientSelection._(client: c, guestName: null);

  factory _ClientSelection.guest(String name) =>
      _ClientSelection._(client: null, guestName: name);
}

class _SelectBox extends StatelessWidget {
  final IconData icon;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _SelectBox({
    required this.icon,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                dropdownColor: AppTheme.panelColor,
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
                items: options
                    .map(
                      (o) => DropdownMenuItem<String>(
                        value: o,
                        child: Text(
                          o,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  onChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
