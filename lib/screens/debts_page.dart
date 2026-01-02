import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DebtsPage extends StatelessWidget {
  const DebtsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestion des dettes')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Total à recevoir',
                    style: TextStyle(color: AppTheme.accentPink),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '1 250 000 FCFA',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '12 clients avec dettes en cours',
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                FilterChip(
                  label: const Text('Tout'),
                  selected: true,
                  onSelected: (_) {},
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Impayé'),
                  selected: false,
                  onSelected: (_) {},
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Partiel'),
                  selected: false,
                  onSelected: (_) {},
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                children: const [
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.person)),
                    title: Text('Marie Kouassi'),
                    subtitle: Text('24 Oct • Coiffure'),
                    trailing: Text(
                      '-15 000 F',
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.person)),
                    title: Text('Awa Diop'),
                    subtitle: Text('22 Oct • Tissage'),
                    trailing: Text(
                      '-45 000 F',
                      style: TextStyle(color: AppTheme.accentPink),
                    ),
                  ),
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.person)),
                    title: Text('Jean Marc'),
                    subtitle: Text('20 Oct • Produits'),
                    trailing: Text(
                      '-120 000 F',
                      style: TextStyle(color: AppTheme.accentPink),
                    ),
                  ),
                  ListTile(
                    leading: CircleAvatar(child: Icon(Icons.person)),
                    title: Text('Sophie Traoré'),
                    subtitle: Text('18 Oct • Onglerie'),
                    trailing: Text(
                      '25 000 F',
                      style: TextStyle(color: AppTheme.accentGreen),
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
