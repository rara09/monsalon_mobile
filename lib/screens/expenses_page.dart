import 'package:flutter/material.dart';
import '../widgets/common_widgets.dart';
import '../theme/app_theme.dart';

class ExpensesPage extends StatelessWidget {
  const ExpensesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Dépenses")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StatusCard(
              title: "Total aujourd'hui",
              value: '0 FCFA',
              icon: Icons.monetization_on,
            ),
            const SizedBox(height: 12),
            Text('Montant', style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: const [
                  Text('FCFA', style: TextStyle(color: Colors.white54)),
                  SizedBox(width: 12),
                  Text('0', style: TextStyle(fontSize: 24)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text(
                  'Catégorie',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text('Modifier', style: TextStyle(color: AppTheme.accentPink)),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: const [
                CategoryTile(
                  icon: Icons.shopping_bag,
                  label: 'Produits',
                  selected: true,
                ),
                CategoryTile(icon: Icons.water_drop, label: 'Eau'),
                CategoryTile(icon: Icons.flash_on, label: 'Électricité'),
                CategoryTile(icon: Icons.payments, label: 'Salaires'),
                CategoryTile(icon: Icons.home, label: 'Loyer'),
                CategoryTile(icon: Icons.more_horiz, label: 'Autre'),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: const [
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.water_drop)),
                    title: Text('Facture Eau'),
                    subtitle: Text('Hier, 14:30'),
                    trailing: Text('2,500 F'),
                  ),
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.flash_on)),
                    title: Text('Recharge Électricité'),
                    subtitle: Text('10 Oct, 09:15'),
                    trailing: Text('10,000 F'),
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
