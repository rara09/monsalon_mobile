import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';
import '../theme/app_theme.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StatusCard(
              title: 'Recettes',
              value: '2 450 €',
              icon: Icons.account_balance_wallet,
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                Expanded(
                  child: StatusCard(
                    title: 'Dépenses',
                    value: '450 €',
                    icon: Icons.shopping_bag,
                    color: AppTheme.cardColor,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: StatusCard(
                    title: 'Bénéfice',
                    value: '2 000 €',
                    icon: Icons.show_chart,
                    color: AppTheme.accentGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Évolution des ventes',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'Graph placeholder',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Dernières opérations',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: const [
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.content_cut)),
                    title: Text('Coupe & Coiffage'),
                    subtitle: Text("Aujourd'hui, 14:00"),
                    trailing: Text(
                      '+45 €',
                      style: TextStyle(color: AppTheme.accentPink),
                    ),
                  ),
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.inventory_2)),
                    title: Text('Stock Shampoing'),
                    subtitle: Text("Aujourd'hui, 12:30"),
                    trailing: Text(
                      '-120 €',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
