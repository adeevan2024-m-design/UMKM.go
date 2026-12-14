import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'backend/app_config.dart';
import 'backend/auth_screens.dart';
import 'backend/tenant_context.dart';
import 'screens/umkm_screens.dart';
import 'umkm_theme.dart';

class UmkmApp extends StatefulWidget {
  const UmkmApp({super.key, this.backendStartupError});

  final String? backendStartupError;

  @override
  State<UmkmApp> createState() => _UmkmAppState();
}

class _UmkmAppState extends State<UmkmApp> {
  StreamSubscription<AuthState>? _authSubscription;
  User? _user;
  List<TenantContext> _memberships = const [];
  TenantContext? _tenant;
  bool _loading = true;
  bool _passwordRecoveryPending = false;
  String? _sessionError;
  int _selectedIndex = 0;
  int _inventoryTab = 0;

  @override
  void initState() {
    super.initState();
    if (!AppConfig.hasSupabaseConfig || widget.backendStartupError != null) {
      _loading = false;
      return;
    }

    final client = Supabase.instance.client;
    _user = client.auth.currentUser;
    _authSubscription = client.auth.onAuthStateChange.listen(
      (state) {
        if (state.event == AuthChangeEvent.passwordRecovery) {
          if (mounted) {
            setState(() {
              _passwordRecoveryPending = true;
              _user = state.session?.user;
              _loading = false;
              _sessionError = null;
            });
          }
          return;
        }
        final user = state.session?.user;
        if (user == null) {
          if (mounted) {
            setState(() {
              _user = null;
              _memberships = const [];
              _tenant = null;
              _loading = false;
              _passwordRecoveryPending = false;
              _sessionError = null;
              _selectedIndex = 0;
            });
          }
        } else {
          unawaited(_loadMemberships(user));
        }
      },
      onError: (Object error) {
        if (mounted) {
          setState(() {
            _loading = false;
            _sessionError =
                'Sesi akun tidak dapat dibaca (${error.runtimeType}).';
          });
        }
      },
    );

    final currentUser = _user;
    if (currentUser == null) {
      _loading = false;
    } else {
      unawaited(_loadMemberships(currentUser));
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadMemberships(User user) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _sessionError = null;
      _user = user;
    });

    try {
      final client = Supabase.instance.client;
      final membershipRows = await client
          .from('business_memberships')
          .select('business_id, branch_id, role')
          .eq('user_id', user.id)
          .eq('is_active', true);

      final businessIds = membershipRows
          .map((row) => row['business_id'] as String)
          .toSet()
          .toList();
      final businessNames = <String, String>{};
      final businessDetails = <String, Map<String, dynamic>>{};
      if (businessIds.isNotEmpty) {
        final businessRows = await client
            .from('businesses')
            .select('id, name, tax_status, tax_rate')
            .inFilter('id', businessIds);
        for (final row in businessRows) {
          final id = row['id'] as String;
          businessNames[id] = row['name'] as String;
          businessDetails[id] = row;
        }
      }
      final branchNames = <String, String>{};
      for (final row in membershipRows) {
        final branchId = row['branch_id'] as String?;
        final businessId = row['business_id'] as String;
        if (branchId == null || branchNames.containsKey(branchId)) continue;
        final branch = await client
            .from('branches')
            .select('name')
            .eq('business_id', businessId)
            .eq('id', branchId)
            .maybeSingle();
        if (branch != null) branchNames[branchId] = branch['name'] as String;
      }

      final memberships = membershipRows
          .where((row) => businessDetails.containsKey(row['business_id']))
          .map(
        (row) {
          final businessId = row['business_id'] as String;
          final business = businessDetails[businessId]!;
          final branchId = row['branch_id'] as String?;
          return TenantContext(
            businessId: businessId,
            branchId: branchId,
            businessName: businessNames[businessId]!,
            role: row['role'] as String,
            branchName: branchId == null ? null : branchNames[branchId],
            taxStatus: business['tax_status'] as String,
            taxRate: (business['tax_rate'] as num).toDouble(),
          );
        },
      ).toList(growable: false);

      if (!mounted) return;
      setState(() {
        _memberships = memberships;
        _tenant = memberships.length == 1 ? memberships.single : null;
        _loading = false;
        _sessionError = null;
      });
    } on PostgrestException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _sessionError = error.message;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _sessionError =
              'Data usaha tidak dapat dimuat (${error.runtimeType}).';
        });
      }
    }
  }

  void _refreshCurrentUser() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) unawaited(_loadMemberships(user));
  }

  void _signOut() {
    unawaited(_signOutCurrentUser());
  }

  void _cancelPasswordRecovery() {
    setState(() => _passwordRecoveryPending = false);
    _signOut();
  }

  Future<void> _signOutCurrentUser() async {
    try {
      await Supabase.instance.client.auth.signOut();
    } on AuthException catch (error) {
      if (mounted) {
        setState(() => _sessionError = error.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.backendStartupError != null || !AppConfig.hasSupabaseConfig) {
      return BackendSetupScreen(error: widget.backendStartupError);
    }
    if (_passwordRecoveryPending) {
      return PasswordRecoveryScreen(
        onCompleted: () {
          setState(() => _passwordRecoveryPending = false);
          _refreshCurrentUser();
        },
        onCancel: _cancelPasswordRecovery,
      );
    }
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    if (_sessionError != null) {
      return _SessionErrorScreen(
        message: _sessionError!,
        onRetry: _user == null ? null : _refreshCurrentUser,
        onSignOut: _user == null ? null : _signOut,
      );
    }
    if (_user == null) {
      return WelcomeScreen(
        onOpenSignIn: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => CloudAuthScreen(
              onAuthenticated: _refreshCurrentUser,
            ),
          ),
        ),
      );
    }
    if (_memberships.isEmpty) {
      return BusinessSetupScreen(
        user: _user!,
        onBusinessCreated: _refreshCurrentUser,
      );
    }
    if (_tenant == null) {
      return BusinessPickerScreen(
        memberships: _memberships,
        onSelect: (tenant) => setState(() {
          _tenant = tenant;
          _selectedIndex = 0;
        }),
        onSignOut: _signOut,
      );
    }

    return _businessWorkspace(_tenant!);
  }

  Widget _businessWorkspace(TenantContext tenant) {
    final role = _roleLabel(tenant.role);
    final isOwner = tenant.role == 'owner';
    final isCashier = tenant.role == 'cashier';
    final isWarehouse = tenant.role == 'warehouse';
    final isPurchasing = tenant.role == 'purchasing';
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

    final dashboard = LiveDashboardScreen(
      userRole: role,
      tenant: tenant,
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
                  builder: (_) => LiveCustomersScreen(tenant: tenant),
                ),
              )
          : isCashier
              ? () => _selectTab(2)
              : null,
      onOpenSettings: isOwner
          ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => LiveBusinessSettingsScreen(
                    tenant: tenant,
                    userRole: role,
                    userEmail: _user!.email ?? '',
                    onLogout: _signOut,
                  ),
                ),
              )
          : null,
    );

    final pages = isOwner
        ? [
            dashboard,
            LivePosScreen(
              tenant: tenant,
              onOpenInventory: () => _selectTab(2),
            ),
            LiveInventoryScreen(
              key: ValueKey(_inventoryTab),
              userRole: role,
              tenant: tenant,
            ),
            LiveAccountingScreen(tenant: tenant),
          ]
        : isCashier
            ? [
                dashboard,
                LivePosScreen(tenant: tenant, onOpenInventory: null),
                LiveCustomersScreen(tenant: tenant),
              ]
            : [
                dashboard,
                LiveInventoryScreen(
                  key: ValueKey(_inventoryTab),
                  userRole: role,
                  tenant: tenant,
                ),
              ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex.clamp(0, destinations.length - 1),
          children: pages,
        ),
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

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  String _roleLabel(String role) => switch (role) {
        'owner' => 'Pemilik',
        'cashier' => 'Kasir',
        'warehouse' => 'Staff Gudang',
        'purchasing' => 'Staff Pembelian',
        _ => 'Anggota',
      };
}

class _SessionErrorScreen extends StatelessWidget {
  const _SessionErrorScreen({
    required this.message,
    this.onRetry,
    this.onSignOut,
  });

  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined,
                    size: 44, color: UmkmColors.warning),
                const SizedBox(height: 12),
                const Text(
                  'Data usaha belum dapat dimuat',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                SelectableText(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                if (onRetry != null)
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                if (onSignOut != null)
                  TextButton(
                    onPressed: onSignOut,
                    child: const Text('Keluar dari akun'),
                  ),
              ],
            ),
          ),
        ),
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
