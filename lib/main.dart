import 'package:flutter/material.dart';
import 'providers/repair_provider.dart';
import 'screens/customers_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/ticket_form_screen.dart';
import 'screens/tickets_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final provider = RepairProvider();
  await provider.initialize();
  runApp(RepairServiceManagerApp(provider: provider));
}

class RepairServiceManagerApp extends StatelessWidget {
  final RepairProvider provider;

  const RepairServiceManagerApp({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        return MaterialApp(
          title: 'DIZZZY Repair Service Manager',
          debugShowCheckedModeBanner: false,
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF0284C7),
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: const Color(0xFF38BDF8),
            brightness: Brightness.dark,
          ),
          home: MainShell(provider: provider),
        );
      },
    );
  }
}

class MainShell extends StatefulWidget {
  final RepairProvider provider;

  const MainShell({super.key, required this.provider});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(provider: widget.provider),
      TicketsScreen(provider: widget.provider),
      CustomersScreen(provider: widget.provider),
    ];

    const titles = [
      'DIZZZY Tech Repair',
      'Repair Tickets',
      'Customer Directory',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
        actions: [
          TextButton(
            onPressed: () {
              final next = widget.provider.currencySymbol == '₦' ? '\$' : '₦';
              widget.provider.setCurrencySymbol(next);
            },
            child: Text(
              widget.provider.currencySymbol,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: Icon(
              widget.provider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () =>
                widget.provider.toggleDarkMode(!widget.provider.isDarkMode),
          ),
        ],
      ),
      body: screens[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TicketFormScreen(provider: widget.provider),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('New Ticket'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.handyman_outlined),
            selectedIcon: Icon(Icons.handyman),
            label: 'Tickets',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Customers',
          ),
        ],
      ),
    );
  }
}