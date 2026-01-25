import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/expenses_page.dart';
import 'screens/debts_page.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/operations_page.dart';
import 'screens/ventes_page.dart';
import 'screens/stock_page.dart';
import 'models/operation.dart';
import 'providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(OperationAdapter());
  // NOTE: We changed the Hive binary schema for Operation.
  // If an old box exists on device, Hive may throw RangeError while decoding.
  // In that case we delete the box and recreate it.
  try {
    final box = await Hive.openBox<Operation>('operations');
    // Force a decode pass to detect old/corrupt entries early.
    // If it fails, we recreate the box below.
    box.values.toList(growable: false);
  } catch (_) {
    await Hive.deleteBoxFromDisk('operations');
    await Hive.openBox<Operation>('operations');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider()..init(),
      child: MaterialApp(
        title: 'Salon Manager',
        theme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        routes: {
          '/': (context) => const AuthWrapper(),
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const HomePage(),
        },
        initialRoute: '/',
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.accentPink),
              ),
            ),
          );
        }

        if (authProvider.isAuthenticated) {
          return const HomePage();
        }

        return const LoginScreen();
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0; // Tableau par défaut

  final List<Widget> _pages = [
    const HomeScreen(), // Tableau
    const OperationsPage(), // Opérations
    const VentesPage(), // Ventes
    const DebtsPage(), // Dettes
    const StockPage(), // Stock
    const ExpensesPage(), // Dépenses
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppTheme.accentPink,
          unselectedItemColor: Colors.white70,
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
            height: 1.2,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.normal,
            letterSpacing: 0.1,
            height: 1.2,
          ),
          showSelectedLabels: true,
          showUnselectedLabels: true,
          iconSize: 24,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_view),
              label: 'Tableau',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.content_cut),
              label: 'Services',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.point_of_sale),
              label: 'Ventes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.attach_money),
              label: 'Dettes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2),
              label: 'Stock',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet),
              label: 'Dépenses',
            ),
          ],
        ),
      ),
    );
  }
}
