import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../backend/tenant_context.dart';
import '../backend/umkm_repository.dart';
import '../umkm_theme.dart';

part 'business_screens.dart';
part 'business_cloud_screens.dart';

String rupiah(int amount) {
  final digits = amount.abs().toString();
  final grouped = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (match) => '${match[1]}.',
  );
  return '${amount < 0 ? '-' : ''}Rp $grouped';
}

class _Page extends StatelessWidget {
  const _Page({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({
    required this.title,
    this.onAccountTap,
    this.subtitle = 'Kopi & Sembako • Cabang Pusat',
  });

  final String title;
  final String subtitle;
  final VoidCallback? onAccountTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Image.asset(
              'assets/branding/umkm_go_mark.png',
              width: 42,
              height: 42,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: UmkmColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: UmkmColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (onAccountTap != null)
            IconButton(
              tooltip: 'Profil dan pengaturan usaha',
              onPressed: onAccountTap,
              icon: const Icon(Icons.manage_accounts_outlined),
              color: UmkmColors.forest,
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing, this.onTrailingTap});

  final String title;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: UmkmColors.ink,
              ),
            ),
          ),
          if (trailing != null)
            TextButton(
              onPressed: onTrailingTap,
              child: Text(trailing!),
            ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color = UmkmColors.surface,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: UmkmColors.outline),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {this.color = UmkmColors.success});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.userRole,
    required this.onOpenTab,
    required this.onOpenCustomers,
    required this.onOpenSettings,
  });

  final String userRole;
  final ValueChanged<int> onOpenTab;
  final VoidCallback? onOpenCustomers;
  final VoidCallback? onOpenSettings;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _branch = 'Cabang Pusat';

  String get userRole => widget.userRole;
  ValueChanged<int> get onOpenTab => widget.onOpenTab;
  VoidCallback? get onOpenCustomers => widget.onOpenCustomers;
  VoidCallback? get onOpenSettings => widget.onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        _StoreHeader(
          title: 'UMKM.go',
          subtitle: 'Kopi & Sembako • $_branch',
          onAccountTap: onOpenSettings,
        ),
        _Panel(
          color: UmkmColors.forest,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.storefront, size: 18, color: Colors.white),
                  const SizedBox(width: 7),
                  const Expanded(
                    child: Text(
                      'Kopi & Sembako Nusantara',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (userRole == 'Pemilik')
                    IconButton(
                      tooltip: 'Pilih cabang',
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        final branch = await _showBranchPicker(context);
                        if (branch != null && mounted) {
                          setState(() => _branch = branch);
                        }
                      },
                      color: Colors.white,
                      icon: const Icon(Icons.expand_more),
                    ),
                ],
              ),
              if (userRole == 'Pemilik') ...[
                const Text(
                  'Omzet penjualan hari ini',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Rp 4.820.000',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(Icons.trending_up, size: 16, color: Color(0xFFA7F3D0)),
                    SizedBox(width: 4),
                    Text(
                      '+14,2% dibanding kemarin',
                      style: TextStyle(color: Color(0xFFA7F3D0), fontSize: 12),
                    ),
                    Spacer(),
                    Text('Des 2026', style: TextStyle(color: Colors.white70)),
                  ],
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(
                      child:
                          _HeroMetric(label: 'Laba kotor', value: 'Rp 1,64 jt'),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child:
                          _HeroMetric(label: 'Kas & bank', value: 'Rp 28,4 jt'),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _HeroMetric(label: 'Nota POS', value: '42'),
                    ),
                  ],
                ),
              ] else ...[
                Text(
                  'Ruang kerja • $userRole',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Data dan menu mengikuti peran akses Anda.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (userRole == 'Pemilik')
          _Panel(
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: UmkmColors.successContainer,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.auto_mode, color: UmkmColors.forest),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Jurnal otomatis aktif',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      SizedBox(height: 3),
                      Text('42 nota & 3 penerimaan tercatat seimbang',
                          style:
                              TextStyle(fontSize: 12, color: UmkmColors.muted)),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: UmkmColors.success),
              ],
            ),
          ),
        if (userRole == 'Pemilik' ||
            userRole == 'Staff Gudang' ||
            userRole == 'Staff Pembelian') ...[
          const _SectionTitle('Perlu perhatian segera'),
          _AlertTile(
            icon: Icons.event_busy_outlined,
            color: UmkmColors.warning,
            title: '2 batch mendekati kedaluwarsa',
            subtitle: 'Susu UHT 1L • batch BCH-2604 • 7 hari lagi',
            onTap: () => onOpenTab(2),
          ),
          const SizedBox(height: 8),
          _AlertTile(
            icon: Icons.inventory_2_outlined,
            color: UmkmColors.error,
            title: '3 barang di bawah stok minimum',
            subtitle: 'Biji Kopi Arabika (2 kg), Cup 16oz',
            onTap: () => onOpenTab(2),
          ),
          if (userRole == 'Pemilik' || userRole == 'Staff Pembelian') ...[
            const SizedBox(height: 8),
            _AlertTile(
              icon: Icons.receipt_long_outlined,
              color: UmkmColors.warning,
              title: 'Tagihan supplier jatuh tempo',
              subtitle: 'PT Roastery Nusantara • Rp 3.250.000',
              onTap: () => onOpenTab(2),
            ),
          ],
        ],
        const _SectionTitle('Akses cepat'),
        if (userRole == 'Pemilik' || userRole == 'Kasir')
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.point_of_sale_rounded,
                  label: 'Kasir POS',
                  caption: 'Jual & bayar',
                  onTap: () => onOpenTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  icon: Icons.fact_check_outlined,
                  label: 'Stok opname',
                  caption: 'Hitung stok',
                  onTap: () => onOpenTab(2),
                ),
              ),
            ],
          ),
        if (userRole == 'Pemilik' || userRole == 'Kasir')
          const SizedBox(height: 10),
        if (userRole == 'Pemilik' || userRole == 'Kasir')
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: Icons.people_alt_outlined,
                  label: 'Pelanggan',
                  caption: 'Kelola piutang',
                  onTap: onOpenCustomers ?? () {},
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  icon: Icons.account_balance_outlined,
                  label: 'Laporan',
                  caption: 'Laba & neraca',
                  onTap: () => onOpenTab(3),
                ),
              ),
            ],
          ),
        if (userRole == 'Staff Gudang' || userRole == 'Staff Pembelian')
          Row(
            children: [
              Expanded(
                child: _QuickAction(
                  icon: userRole == 'Staff Gudang'
                      ? Icons.fact_check_outlined
                      : Icons.local_shipping_outlined,
                  label: userRole == 'Staff Gudang'
                      ? 'Stok opname'
                      : 'Terima barang',
                  caption: userRole == 'Staff Gudang'
                      ? 'Hitung stok cabang'
                      : 'Faktur & pembayaran',
                  onTap: () => onOpenTab(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickAction(
                  icon: Icons.inventory_2_outlined,
                  label:
                      userRole == 'Staff Gudang' ? 'Pantau batch' : 'Supplier',
                  caption: userRole == 'Staff Gudang'
                      ? 'Stok & kedaluwarsa'
                      : 'Pesanan & utang',
                  onTap: () => onOpenTab(2),
                ),
              ),
            ],
          ),
        if (userRole == 'Pemilik')
          _SectionTitle(
            'Aktivitas terjurnal terbaru',
            trailing: 'Semua jurnal',
            onTrailingTap: () => onOpenTab(3),
          ),
        if (userRole == 'Pemilik')
          _ActivityRow(
            icon: Icons.point_of_sale,
            title: 'Penjualan POS • Tunai + QRIS',
            subtitle: 'NT-202612-0042 • 14:20 WIB • JRN-0118',
            amount: '+Rp 377.400',
            positive: true,
          ),
        if (userRole == 'Pemilik') const Divider(height: 18),
        if (userRole == 'Pemilik')
          _ActivityRow(
            icon: Icons.receipt_long_outlined,
            title: 'Biaya listrik & air cabang',
            subtitle: 'BY-202612-0009 • 11:05 WIB • JRN-0117',
            amount: '-Rp 650.000',
            positive: false,
          ),
        const SizedBox(height: 12),
        if (onOpenSettings != null)
          OutlinedButton.icon(
            onPressed: onOpenSettings,
            icon: const Icon(Icons.tune),
            label: const Text('Pengaturan usaha & tim'),
          ),
      ],
    );
  }

  Future<String?> _showBranchPicker(BuildContext context) {
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pilih cabang aktif',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.check_circle, color: UmkmColors.success),
                title: Text('Cabang Pusat'),
                subtitle: Text('Jl. Merdeka No. 18 • Aktif'),
                onTap: () => Navigator.pop(context, 'Cabang Pusat'),
              ),
              ListTile(
                leading: Icon(Icons.store_outlined),
                title: Text('Cabang Selatan'),
                subtitle: Text('Jl. Kemang Raya No. 4 • Aktif'),
                onTap: () => Navigator.pop(context, 'Cabang Selatan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    this.dark = false,
  });

  final String label;
  final String value;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color:
            dark ? UmkmColors.surfaceLow : Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: dark ? UmkmColors.muted : Colors.white70,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: dark ? UmkmColors.ink : Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        dense: true,
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: UmkmColors.forest, size: 22),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w700)),
                    Text(caption,
                        style: const TextStyle(
                            fontSize: 11, color: UmkmColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.positive,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 19,
          backgroundColor: UmkmColors.surfaceLow,
          child: Icon(icon, size: 19, color: UmkmColors.forest),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(subtitle,
                  style:
                      const TextStyle(fontSize: 10, color: UmkmColors.muted)),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          amount,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: positive ? UmkmColors.success : UmkmColors.ink,
          ),
        ),
      ],
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _Product {
  const _Product({
    required this.name,
    required this.category,
    required this.price,
    required this.unit,
    required this.stock,
    this.note = '',
    this.stockCount,
  });

  final String name;
  final String category;
  final int price;
  final String unit;
  final String stock;
  final String note;
  final int? stockCount;
}

const _products = [
  _Product(
    name: 'Biji Kopi Arabika Gayo',
    category: 'Kopi',
    price: 145000,
    unit: 'kg',
    stock: '14 kg',
    note: 'FEFO • BCH-2608 • exp 28 Des',
    stockCount: 14,
  ),
  _Product(
    name: 'Susu UHT Full Cream',
    category: 'Sembako',
    price: 210000,
    unit: 'dus',
    stock: '8 dus',
    note: '1 dus = 12 pcs • Exp 7 hari',
    stockCount: 8,
  ),
  _Product(
    name: 'Jasa Giling & Kemas Kopi',
    category: 'Jasa',
    price: 25000,
    unit: 'paket',
    stock: 'Jasa',
    note: 'Tanpa pengurangan stok',
  ),
  _Product(
    name: 'Gula Aren Cair 1L',
    category: 'Sembako',
    price: 38000,
    unit: 'botol',
    stock: '17 botol',
    note: 'Stok minimum 10 botol',
    stockCount: 17,
  ),
];

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final Map<String, int> _cart = {};
  final TextEditingController _searchController = TextEditingController();
  String _category = 'Semua';
  String _search = '';
  String _selectedCustomer = 'Umum';

  int get _itemCount => _cart.values.fold(0, (sum, quantity) => sum + quantity);

  int get _subtotal => _cart.entries.fold(0, (sum, entry) {
        final product = _products.firstWhere((item) => item.name == entry.key);
        return sum + product.price * entry.value;
      });

  int get _discount => _itemCount > 1 ? 15000 : 0;
  int get _tax => ((_subtotal - _discount) * 11 / 100).round();
  int get _total => _subtotal - _discount + _tax;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _products.where((product) {
      final matchesCategory =
          _category == 'Semua' || product.category == _category;
      final matchesSearch =
          product.name.toLowerCase().contains(_search.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return _Page(
      children: [
        const _StoreHeader(title: 'Kasir penjualan'),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _search = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Cari nama barang atau barcode',
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final category in ['Semua', 'Kopi', 'Sembako', 'Jasa'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
            ],
          ),
        ),
        const _SectionTitle('Pilih barang'),
        if (visible.isEmpty)
          const _Panel(child: Text('Barang tidak ditemukan.'))
        else
          for (final product in visible) ...[
            _ProductTile(
              product: product,
              quantity: _cart[product.name] ?? 0,
              onAdd: () => _changeQuantity(product, 1),
              onRemove: () => _changeQuantity(product, -1),
            ),
            const SizedBox(height: 8),
          ],
        const _SectionTitle('Ringkasan nota'),
        _Panel(
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Pelanggan')),
                  TextButton.icon(
                    onPressed: () => _chooseCustomer(context),
                    icon: const Icon(Icons.person_outline, size: 18),
                    label: Text(_selectedCustomer),
                  ),
                ],
              ),
              const Divider(),
              _PriceRow('Subtotal ($_itemCount item)', _subtotal),
              const SizedBox(height: 8),
              _PriceRow('Diskon nota', -_discount),
              const SizedBox(height: 8),
              _PriceRow('PPN keluaran (11%)', _tax),
              const Divider(height: 22),
              _PriceRow('Total tagihan', _total, bold: true),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _cart.isEmpty ? null : _checkout,
                  icon: const Icon(Icons.receipt_long),
                  label: Text(_cart.isEmpty
                      ? 'Tambahkan barang ke nota'
                      : 'Bayar ${rupiah(_total)}'),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pembayaran campuran tersedia • Stok FEFO & jurnal otomatis',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: UmkmColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _changeQuantity(_Product product, int amount) {
    final next = (_cart[product.name] ?? 0) + amount;
    if (next > 0 && product.stockCount != null && next > product.stockCount!) {
      _message(context, 'Stok ${product.name} di cabang tidak mencukupi.');
      return;
    }
    setState(() {
      if (next <= 0) {
        _cart.remove(product.name);
      } else {
        _cart[product.name] = next;
      }
    });
  }

  Future<void> _chooseCustomer(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text('Pilih pelanggan'),
              subtitle: Text('Pelanggan umum'),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text('Kafe Senja Kemang'),
              subtitle: Text('Piutang aktif • PLG-008'),
              onTap: () => Navigator.pop(context, 'Kafe Senja Kemang'),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text('Warung Mbak Yanti'),
              subtitle: Text('PLG-012 • 0813-4411-9080'),
              onTap: () => Navigator.pop(context, 'Warung Mbak Yanti'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() => _selectedCustomer = selected);
    }
  }

  Future<void> _checkout() async {
    final paymentMethod = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _PaymentSheet(
        total: _total,
        customerName: _selectedCustomer,
      ),
    );
    if (paymentMethod == null || !mounted) return;
    setState(_cart.clear);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          paymentMethod == 'Piutang'
              ? 'Nota tersimpan, piutang $_selectedCustomer dicatat, dan jurnal dibuat.'
              : 'Nota tersimpan • pembayaran $paymentMethod • jurnal penjualan dibuat.',
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.product,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  final _Product product;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: UmkmColors.surfaceLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              product.category == 'Kopi'
                  ? Icons.coffee_outlined
                  : product.category == 'Jasa'
                      ? Icons.handyman_outlined
                      : Icons.local_grocery_store_outlined,
              color: UmkmColors.forest,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(product.note,
                    style:
                        const TextStyle(fontSize: 10, color: UmkmColors.muted)),
                const SizedBox(height: 5),
                Text('${rupiah(product.price)} / ${product.unit}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          if (quantity == 0)
            IconButton.filledTonal(
              tooltip: 'Tambah ${product.name}',
              onPressed: onAdd,
              icon: const Icon(Icons.add),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onRemove,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$quantity',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.amount, {this.bold = false});

  final String label;
  final int amount;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
      fontSize: bold ? 16 : 13,
      color: amount < 0 ? UmkmColors.success : UmkmColors.ink,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(rupiah(amount), style: style),
      ],
    );
  }
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({required this.total, required this.customerName});

  final int total;
  final String customerName;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  String _method = 'Tunai';
  late final TextEditingController _cashController;
  late final TextEditingController _digitalController;
  late final TextEditingController _creditController;

  @override
  void initState() {
    super.initState();
    _cashController = TextEditingController(text: '${widget.total}');
    _digitalController = TextEditingController(text: '0');
    _creditController = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    _cashController.dispose();
    _digitalController.dispose();
    _creditController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cash = int.tryParse(_cashController.text) ?? 0;
    final digital = int.tryParse(_digitalController.text) ?? 0;
    final credit = int.tryParse(_creditController.text) ?? 0;
    final valid = switch (_method) {
      'Campuran' => cash + digital + credit == widget.total &&
          (credit == 0 || widget.customerName != 'Umum'),
      'Piutang' => widget.customerName != 'Umum',
      _ => true,
    };

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pembayaran nota',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('Total ${rupiah(widget.total)}',
                style: const TextStyle(color: UmkmColors.muted)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              children: [
                for (final method in ['Tunai', 'QRIS', 'Campuran', 'Piutang'])
                  ChoiceChip(
                    label: Text(method),
                    selected: _method == method,
                    onSelected: (_) => _selectMethod(method),
                  ),
              ],
            ),
            if (_method == 'Campuran') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _cashController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Tunai (Rp)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _digitalController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'QRIS / bank (Rp)',
                  prefixIcon: Icon(Icons.qr_code_2),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _creditController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Piutang pelanggan (Rp)',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              if (!valid)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    credit > 0 && widget.customerName == 'Umum'
                        ? 'Pilih pelanggan untuk mencatat porsi piutang.'
                        : 'Jumlah pembayaran harus sama dengan ${rupiah(widget.total)}.',
                    style: const TextStyle(color: UmkmColors.error),
                  ),
                ),
            ],
            if (_method == 'Piutang') ...[
              const SizedBox(height: 10),
              _Panel(
                child: Row(
                  children: [
                    const Icon(Icons.person_outline, color: UmkmColors.forest),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.customerName == 'Umum'
                            ? 'Pilih pelanggan dari ringkasan nota terlebih dahulu.'
                            : 'Piutang untuk ${widget.customerName}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed:
                    valid ? () => Navigator.of(context).pop(_method) : null,
                icon: const Icon(Icons.check),
                label: const Text('Simpan & posting jurnal'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _selectMethod(String method) {
    setState(() {
      _method = method;
      if (method == 'Tunai') {
        _cashController.text = '${widget.total}';
        _digitalController.text = '0';
      } else if (method == 'QRIS') {
        _cashController.text = '0';
        _digitalController.text = '${widget.total}';
      } else if (method == 'Piutang') {
        _cashController.text = '0';
        _digitalController.text = '0';
        _creditController.text = '${widget.total}';
      } else {
        final half = widget.total ~/ 2;
        _cashController.text = '$half';
        _digitalController.text = '${widget.total - half}';
        _creditController.text = '0';
      }
      if (method != 'Piutang' && method != 'Campuran') {
        _creditController.text = '0';
      }
    });
  }
}
