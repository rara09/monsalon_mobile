import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../theme/app_theme.dart';
import '../models/operation.dart';

class NewServicePage extends StatefulWidget {
  const NewServicePage({super.key});

  @override
  State<NewServicePage> createState() => _NewServicePageState();
}

class _NewServicePageState extends State<NewServicePage> {
  final TextEditingController _clientController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  String _service = 'Coiffure';
  String _paymentMode = 'Espèces';

  @override
  void dispose() {
    _clientController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final client = _clientController.text.trim();
    final amount = int.tryParse(_amountController.text.trim()) ?? 0;
    final op = Operation(
      id: DateTime.now().millisecondsSinceEpoch,
      service: _service,
      client: client.isEmpty ? 'Client anonyme' : client,
      amount: amount,
      date: DateTime.now(),
      paymentMode: _paymentMode,
    );
    final box = Hive.box<Operation>('operations');
    await box.add(op);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle Coiffure')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Date & Heure', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.calendar_today),
                  SizedBox(width: 12),
                  Text("Aujourd'hui, 14:30"),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Type de coiffure',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.content_cut),
                  const SizedBox(width: 12),
                  Expanded(child: Text(_service)),
                  IconButton(
                    icon: const Icon(Icons.arrow_drop_down),
                    onPressed: () async {
                      final v = await showModalBottomSheet<String>(
                        context: context,
                        builder: (_) => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text('Tresses'),
                              onTap: () => Navigator.pop(context, 'Tresses'),
                            ),
                            ListTile(
                              title: const Text('Tissage'),
                              onTap: () => Navigator.pop(context, 'Tissage'),
                            ),
                            ListTile(
                              title: const Text('Coupe'),
                              onTap: () => Navigator.pop(context, 'Coupe'),
                            ),
                          ],
                        ),
                      );
                      if (v != null) setState(() => _service = v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Client (Optionnel)',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Container(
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
                    child: TextField(
                      controller: _clientController,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Nom du client',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      '+ Nouveau',
                      style: TextStyle(color: AppTheme.accentPink),
                    ),
                  ),
                ],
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
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Espèces'),
                  selected: _paymentMode == 'Espèces',
                  onSelected: (_) => setState(() => _paymentMode = 'Espèces'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Mobile Money'),
                  selected: _paymentMode == 'Mobile Money',
                  onSelected: (_) =>
                      setState(() => _paymentMode = 'Mobile Money'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Crédit'),
                  selected: _paymentMode == 'Crédit',
                  onSelected: (_) => setState(() => _paymentMode = 'Crédit'),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: const Text('Enregistrer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
