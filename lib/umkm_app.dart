import 'package:flutter/material.dart';

import 'screens/umkm_screens.dart';
import 'umkm_theme.dart';

class UmkmApp extends StatefulWidget {
  const UmkmApp({super.key});

  @override
  State<UmkmApp> createState() => _UmkmAppState();
}

class _UmkmAppState extends State<UmkmApp> {
  int _selectedIndex = 0;
  int _inventoryTab = 0;
  bool _isSignedIn = false;
  String _activeRole = 'Pemilik';

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSignedIn) {
      return WelcomeScreen(
        onOpenSignIn: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SignInScreen(
              onSignedIn: (role) => setState(() {
                _activeRole = role;
                _isSignedIn = true;
                _selectedIndex = 0;
                _inventoryTab = role == 'Staff Pembelian' ? 2 : 0;
              }),
            ),
          ),
        ),
      );
    }

    if (_activeRole == 'Admin Platform') {
      return AdminPlatformScreen(
        onLogout: () => setState(() {
          _isSignedIn = false;
          _activeRole = 'Pemilik';
        }),
      );
    }

    final isOwner = _activeRole == 'Pemilik';
    final isCashier = _activeRole == 'Kasir';
    final isWarehouse = _activeRole == 'Staff Gudang';
    final isPurchasing = _activeRole == 'Staff Pembelian';
    final destinations = isOwner
        ? const [
            _AppDestination(Icons.home_outlined, Icons.home, 'Beranda'),
            _AppDestination(
                Icons.point_of_sale_outlined, Icons.point_of_sale, 'Kasir'),
            _AppDestination(
                Icons.inventory_2_outlined, Icons.inventory_2, 'Stok & Beli'),
            _AppDestination(Icons.account_balance_outlined,
                Icons.account_balance, 'Akuntansi'),
          ]
        : isCashier
            ? const [
                _AppDestination(Icons.home_outlined, Icons.home, 'Beranda'),
                _AppDestination(
                    Icons.point_of_sale_outlined, Icons.point_of_sale, 'Kasir'),
                _AppDestination(
                    Icons.people_outline, Icons.people, 'Pelanggan'),
              ]
            : [
                const _AppDestination(
                    Icons.home_outlined, Icons.home, 'Beranda'),
                _AppDestination(
                  Icons.inventory_2_outlined,
                  Icons.inventory_2,
                  isPurchasing ? 'Pembelian' : 'Stok',
                ),
              ];

    final dashboard = DashboardScreen(
      userRole: _activeRole,
      onOpenTab: (tab) {
        if (isOwner || (isCashier && tab == 1)) {
          _selectTab(tab);
        } else if (isWarehouse || isPurchasing) {
          setState(() {
            _selectedIndex = 1;
            _inventoryTab = isWarehouse ? 1 : 2;
          });
        }
      },
      onOpenCustomers: isOwner
          ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CustomersScreen(),
                ),
              )
          : isCashier
              ? () => _selectTab(2)
              : null,
      onOpenSettings: isOwner
          ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BusinessSettingsScreen(),
                ),
              )
          : null,
    );
    final pages = isOwner
        ? [
            dashboard,
            const PosScreen(),
            const InventoryScreen(),
            const AccountingScreen(),
          ]
        : isCashier
            ? [
                dashboard,
                const PosScreen(),
                const CustomersScreen(),
              ]
            : [
                dashboard,
                InventoryScreen(
                  key: ValueKey(_inventoryTab),
                  initialTab: _inventoryTab,
                  userRole: _activeRole,
                ),
              ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex.clamp(0, destinations.length - 1),
        onDestinationSelected: _selectTab,
        backgroundColor: UmkmColors.surface,
        indicatorColor: UmkmColors.successContainer,
        destinations: [
          for (final destination in destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}

class _AppDestination {
  const _AppDestination(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
