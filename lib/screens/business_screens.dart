part of 'umkm_screens.dart';

class _Supplier {
  const _Supplier({
    required this.name,
    required this.phone,
    required this.termsDays,
  });

  final String name;
  final String phone;
  final int termsDays;
}

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({
    super.key,
    this.initialTab = 0,
    this.userRole = 'Pemilik',
  });

  final int initialTab;
  final String userRole;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late int _tab;
  final Map<String, int> _stock = {
    'Susu UHT Full Cream 1L': 96,
    'Biji Kopi Arabika Gayo': 2,
    'Gula Aren Cair 1L': 17,
  };
  final List<_Supplier> _suppliers = [
    const _Supplier(
      name: 'PT Roastery Nusantara',
      phone: '0812-0000-1920',
      termsDays: 14,
    ),
    const _Supplier(
      name: 'CV Sumber Pangan',
      phone: '0813-1000-2040',
      termsDays: 7,
    ),
  ];
  int _supplierDebt = 3250000;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.userRole == 'Staff Gudang'
        ? const [(0, 'Stok & barang'), (1, 'Opname & kirim')]
        : widget.userRole == 'Staff Pembelian'
            ? const [(0, 'Stok & barang'), (2, 'Pembelian')]
            : const [
                (0, 'Stok & barang'),
                (1, 'Opname & kirim'),
                (2, 'Pembelian'),
              ];

    return _Page(
      children: [
        const _StoreHeader(title: 'Persediaan & pembelian'),
        _Panel(
          child: Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: UmkmColors.forest),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nilai persediaan',
                        style:
                            TextStyle(color: UmkmColors.muted, fontSize: 12)),
                    SizedBox(height: 3),
                    Text('Rp 14,2 jt',
                        style: TextStyle(
                            fontSize: 21, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              const _Tag('2 batch < 14 hari', color: UmkmColors.warning),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (index, label) in tabs)
                _TabChip(
                  label: label,
                  selected: _tab == index,
                  onTap: () => setState(() => _tab = index),
                ),
            ],
          ),
        ),
        if (_tab == 0) _stockContent(context),
        if (_tab == 1) _stocktakeContent(context),
        if (_tab == 2) _purchaseContent(context),
      ],
    );
  }

  Widget _stockContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Kelola barang & satuan',
            trailing: '+ Tambah barang'),
        _StockItem(
          name: 'Susu UHT Full Cream 1L',
          detail: 'BCH-2604 • Exp 21 Des 2026 • 1 dus = 12 pcs',
          stock: '${_stock['Susu UHT Full Cream 1L']} pcs (8 dus)',
          cost: 'HPP Rp 14.500 / pcs',
          tag: '7 hari lagi',
          tagColor: UmkmColors.warning,
          onTap: () => _editStock(context, 'Susu UHT Full Cream 1L'),
        ),
        const SizedBox(height: 8),
        _StockItem(
          name: 'Biji Kopi Arabika Gayo',
          detail: 'BCH-2608 • Min. stok 5 kg • FEFO',
          stock: '${_stock['Biji Kopi Arabika Gayo']} kg',
          cost: 'HPP Rp 92.000 / kg',
          tag: 'Stok kritis',
          tagColor: UmkmColors.error,
          onTap: () => _editStock(context, 'Biji Kopi Arabika Gayo'),
        ),
        const SizedBox(height: 8),
        _StockItem(
          name: 'Gula Aren Cair 1L',
          detail: 'SKU GAC-001 • Stok minimum 10 botol',
          stock: '${_stock['Gula Aren Cair 1L']} botol',
          cost: 'HPP Rp 18.500 / botol',
          onTap: () => _editStock(context, 'Gula Aren Cair 1L'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _message(context, 'Form barang baru siap dibuka.'),
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Tambah barang / satuan'),
        ),
      ],
    );
  }

  Widget _stocktakeContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Stok opname cabang pusat'),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.fact_check_outlined, color: UmkmColors.forest),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('OPN-202612-003',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  _Tag('Draft', color: UmkmColors.warning),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Selisih akan otomatis masuk ke akun Beban/Pendapatan Selisih Stok.',
                style: TextStyle(fontSize: 12, color: UmkmColors.muted),
              ),
              const Divider(height: 22),
              const Text('Gula Aren Cair 1L',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                'Stok sistem 18 botol • Hitung fisik ${_stock['Gula Aren Cair 1L']} botol',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    setState(() => _stock['Gula Aren Cair 1L'] = 17);
                    _message(
                        context, 'Opname disimpan dan jurnal selisih dibuat.');
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan opname & jurnal selisih'),
                ),
              ),
            ],
          ),
        ),
        const _SectionTitle('Transfer antarcabang'),
        _Panel(
          child: Column(
            children: [
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.swap_horiz, color: UmkmColors.forest),
                title: Text('Pusat → Cabang Selatan'),
                subtitle: Text('Bawa batch asal • 3 barang tersedia'),
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _message(context, 'Form transfer stok dibuka.'),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: const Text('Buat transfer stok'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _purchaseContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Pesanan pembelian'),
        _Panel(
          child: Column(
            children: [
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading:
                    Icon(Icons.assignment_outlined, color: UmkmColors.forest),
                title: Text('PO-202612-0008',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('CV Sumber Pangan • 10 kg kopi'),
                trailing: _Tag('Dipesan'),
              ),
              const Divider(),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.local_shipping_outlined),
                title: Text('PB-202612-0014 • PT Roastery Nusantara'),
                subtitle: Text('Tempo 16 Des 2026 • Belum lunas'),
                trailing: Text('Rp 3.250.000',
                    style: TextStyle(
                        color: UmkmColors.warning,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pesanan beli opsional: penerimaan dapat dicatat langsung tanpa PO.',
                  style: TextStyle(fontSize: 11, color: UmkmColors.muted),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _recordReceipt(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Terima barang dari supplier'),
                ),
              ),
              TextButton.icon(
                onPressed: () => _recordReceipt(context, withoutOrder: true),
                icon: const Icon(Icons.playlist_add),
                label: const Text('Terima langsung tanpa PO'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () =>
              _message(context, 'Form pesanan pembelian baru dibuka.'),
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Buat pesanan pembelian'),
        ),
        const _SectionTitle('Supplier & kewajiban'),
        _Panel(
          child: Column(
            children: [
              for (var index = 0; index < _suppliers.length; index++) ...[
                if (index > 0) const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.business_outlined),
                  title: Text(_suppliers[index].name),
                  subtitle: Text(
                    'Termin ${_suppliers[index].termsDays} hari • ${_suppliers[index].phone}',
                  ),
                ),
              ],
              const Divider(),
              _PriceRow('Sisa hutang supplier', _supplierDebt),
            ],
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _manageSupplier(context),
          icon: const Icon(Icons.person_add_alt),
          label: const Text('Kelola supplier'),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _returnPurchase(context),
                child: const Text('Retur pembelian'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: FilledButton(
                onPressed: () => _paySupplierDebt(context),
                child: const Text('Bayar hutang'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _recordReceipt(
    BuildContext context, {
    bool withoutOrder = false,
  }) async {
    final quantityController = TextEditingController(text: '1');
    final batchController = TextEditingController();
    var supplier = _suppliers.first.name;
    var product = 'Biji Kopi Arabika Gayo';
    var onCredit = false;
    final receipt = await showDialog<(String, String, int, String, bool)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(withoutOrder ? 'Penerimaan tanpa PO' : 'Terima barang'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: supplier,
                    decoration: const InputDecoration(labelText: 'Supplier'),
                    items: [
                      for (final item in _suppliers)
                        DropdownMenuItem(
                          value: item.name,
                          child: Text(item.name),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => supplier = value);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: product,
                    decoration: const InputDecoration(labelText: 'Barang'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Biji Kopi Arabika Gayo',
                        child: Text('Biji Kopi Arabika Gayo • kg'),
                      ),
                      DropdownMenuItem(
                        value: 'Susu UHT Full Cream 1L',
                        child: Text('Susu UHT Full Cream • dus'),
                      ),
                      DropdownMenuItem(
                        value: 'Gula Aren Cair 1L',
                        child: Text('Gula Aren Cair • botol'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => product = value);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah diterima',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: batchController,
                    decoration: const InputDecoration(
                      labelText: 'Nomor batch',
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: onCredit,
                    title: const Text('Pembelian tempo (catat sebagai hutang)'),
                    onChanged: (value) => setDialogState(
                      () => onCredit = value ?? false,
                    ),
                  ),
                  Text(
                    withoutOrder
                        ? 'Penerimaan langsung tanpa pesanan pembelian.'
                        : 'Penerimaan akan memperbarui stok dan status PO.',
                    style:
                        const TextStyle(fontSize: 11, color: UmkmColors.muted),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final quantity = int.tryParse(quantityController.text);
                final batch = batchController.text.trim();
                if (quantity == null || quantity <= 0 || batch.isEmpty) {
                  _message(context, 'Isi jumlah dan nomor batch yang valid.');
                  return;
                }
                Navigator.pop(
                  context,
                  (supplier, product, quantity, batch, onCredit),
                );
              },
              child: const Text('Simpan penerimaan'),
            ),
          ],
        ),
      ),
    );
    quantityController.dispose();
    batchController.dispose();
    if (receipt == null || !mounted) return;

    final (supplierName, productName, quantity, batch, credit) = receipt;
    final multiplier = productName == 'Susu UHT Full Cream 1L' ? 12 : 1;
    final costPerUnit = switch (productName) {
      'Biji Kopi Arabika Gayo' => 92000,
      'Susu UHT Full Cream 1L' => 174000,
      _ => 18500,
    };
    setState(() {
      _stock[productName] = (_stock[productName] ?? 0) + quantity * multiplier;
      if (credit) {
        _supplierDebt += quantity * costPerUnit;
      }
    });
    _message(
      this.context,
      'Penerimaan batch $batch dari $supplierName dicatat; stok dan jurnal diperbarui${credit ? ', hutang ditambahkan' : ''}.',
    );
  }

  Future<void> _manageSupplier(BuildContext context) async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    var terms = 14;
    final supplier = await showDialog<_Supplier>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah supplier'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nama supplier'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration:
                    const InputDecoration(labelText: 'No. telepon / WhatsApp'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: terms,
                decoration:
                    const InputDecoration(labelText: 'Termin pembayaran'),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Tunai')),
                  DropdownMenuItem(value: 7, child: Text('7 hari')),
                  DropdownMenuItem(value: 14, child: Text('14 hari')),
                  DropdownMenuItem(value: 30, child: Text('30 hari')),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => terms = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                if (name.isEmpty || phone.isEmpty) {
                  _message(context, 'Nama dan nomor supplier wajib diisi.');
                  return;
                }
                Navigator.pop(
                  context,
                  _Supplier(name: name, phone: phone, termsDays: terms),
                );
              },
              child: const Text('Simpan supplier'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    phoneController.dispose();
    if (supplier != null && mounted) {
      setState(() => _suppliers.add(supplier));
      _message(this.context, '${supplier.name} ditambahkan ke supplier.');
    }
  }

  Future<void> _paySupplierDebt(BuildContext context) async {
    final controller = TextEditingController(text: '3250000');
    final amount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bayar hutang supplier'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sisa tagihan ${rupiah(_supplierDebt)}'),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah pembayaran (Rp)',
                helperText: 'Dibayar dari Kas/Bank • mendukung cicilan',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value == null || value <= 0 || value > _supplierDebt) {
                _message(context,
                    'Jumlah harus di atas nol dan tidak melebihi hutang.');
                return;
              }
              Navigator.pop(context, value);
            },
            child: const Text('Simpan pembayaran'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amount != null && mounted) {
      setState(() => _supplierDebt -= amount);
      _message(
        this.context,
        'Pembayaran ${rupiah(amount)} dicatat dan jurnal hutang diperbarui.',
      );
    }
  }

  Future<void> _returnPurchase(BuildContext context) async {
    final controller = TextEditingController(text: '1');
    var product = 'Biji Kopi Arabika Gayo';
    final returned = await showDialog<(String, int)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Retur pembelian'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: product,
                decoration: const InputDecoration(labelText: 'Barang asal'),
                items: const [
                  DropdownMenuItem(
                      value: 'Biji Kopi Arabika Gayo',
                      child: Text('Biji Kopi Arabika Gayo')),
                  DropdownMenuItem(
                      value: 'Susu UHT Full Cream 1L',
                      child: Text('Susu UHT Full Cream 1L')),
                  DropdownMenuItem(
                      value: 'Gula Aren Cair 1L',
                      child: Text('Gula Aren Cair 1L')),
                ],
                onChanged: (value) {
                  if (value != null) setDialogState(() => product = value);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah retur',
                  helperText: 'Maksimal sama dengan stok/batch yang diterima.',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final amount = int.tryParse(controller.text);
                if (amount != null && amount > 0) {
                  Navigator.pop(context, (product, amount));
                }
              },
              child: const Text('Proses retur'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (returned == null || !mounted) return;
    final (productName, quantity) = returned;
    final multiplier = productName == 'Susu UHT Full Cream 1L' ? 12 : 1;
    final available = _stock[productName] ?? 0;
    if (quantity * multiplier > available) {
      _message(this.context, 'Jumlah retur melebihi stok yang tersedia.');
      return;
    }
    final unitCost = switch (productName) {
      'Biji Kopi Arabika Gayo' => 92000,
      'Susu UHT Full Cream 1L' => 174000,
      _ => 18500,
    };
    final returnValue = quantity * unitCost;
    setState(() {
      _stock[productName] = available - quantity * multiplier;
      _supplierDebt =
          _supplierDebt > returnValue ? _supplierDebt - returnValue : 0;
    });
    _message(
      this.context,
      'Retur $quantity unit $productName dicatat; stok, hutang, PPN, dan jurnal diperbarui.',
    );
  }

  Future<void> _editStock(BuildContext context, String name) async {
    final controller = TextEditingController(text: '${_stock[name]}');
    final updated = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sesuaikan stok'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: '$name • jumlah stok'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final amount = int.tryParse(controller.text);
              if (amount != null && amount >= 0) Navigator.pop(context, amount);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (updated != null && mounted) {
      setState(() => _stock[name] = updated);
      _message(this.context, 'Stok $name diperbarui.');
    }
  }
}

class _StockItem extends StatelessWidget {
  const _StockItem({
    required this.name,
    required this.detail,
    required this.stock,
    required this.cost,
    required this.onTap,
    this.tag,
    this.tagColor = UmkmColors.success,
  });

  final String name;
  final String detail;
  final String stock;
  final String cost;
  final VoidCallback onTap;
  final String? tag;
  final Color tagColor;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        title: Text(name,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(detail, style: const TextStyle(fontSize: 11)),
              const SizedBox(height: 5),
              Text('$stock • $cost',
                  style:
                      const TextStyle(fontSize: 11, color: UmkmColors.muted)),
            ],
          ),
        ),
        trailing: tag == null
            ? const Icon(Icons.chevron_right)
            : _Tag(tag!, color: tagColor),
        isThreeLine: true,
      ),
    );
  }
}

class AccountingScreen extends StatefulWidget {
  const AccountingScreen({super.key});

  @override
  State<AccountingScreen> createState() => _AccountingScreenState();
}

class _AccountingScreenState extends State<AccountingScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        const _StoreHeader(title: 'Akuntansi & laporan'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _TabChip(
                  label: 'Jurnal',
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0)),
              _TabChip(
                  label: 'Laba rugi',
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1)),
              _TabChip(
                  label: 'Neraca',
                  selected: _tab == 2,
                  onTap: () => setState(() => _tab = 2)),
              _TabChip(
                  label: 'Laporan',
                  selected: _tab == 3,
                  onTap: () => setState(() => _tab = 3)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_tab == 0) _journalPanel(),
        if (_tab == 1) _profitLossPanel(),
        if (_tab == 2) _balancePanel(),
        if (_tab == 3) _reportsPanel(context),
      ],
    );
  }

  Widget _journalPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Jurnal otomatis terbaru'),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text('JRN-202612-0118',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const _Tag('Seimbang'),
                ],
              ),
              const SizedBox(height: 5),
              const Text(
                'Penjualan POS • NT-202612-0042 • 14:20 WIB',
                style: TextStyle(fontSize: 11, color: UmkmColors.muted),
              ),
              const Divider(height: 20),
              const _JournalLine('1101 Kas', 'Debit', 200000),
              const _JournalLine('1102 Bank / QRIS', 'Debit', 177400),
              const _JournalLine('4104 Diskon penjualan', 'Debit', 15000),
              const _JournalLine('5101 Harga pokok penjualan', 'Debit', 266000),
              const _JournalLine('4101 Penjualan barang', 'Kredit', 355000),
              const _JournalLine('2102 Utang PPN keluaran', 'Kredit', 37400),
              const _JournalLine('1103 Persediaan', 'Kredit', 266000),
              const Divider(height: 20),
              const Row(
                children: [
                  Expanded(child: Text('Total debit = kredit')),
                  Text('Rp 658.400',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const _Panel(
          child: _ActivityRow(
            icon: Icons.receipt_long,
            title: 'Biaya listrik & air',
            subtitle: 'JRN-202612-0117 • 11:05 WIB',
            amount: 'Rp 650.000',
            positive: false,
          ),
        ),
      ],
    );
  }

  Widget _profitLossPanel() {
    return Column(
      children: [
        const _SectionTitle('Laba rugi • Desember 2026'),
        const _Panel(
          child: Column(
            children: [
              _PriceRow('Pendapatan bersih', 94500000),
              SizedBox(height: 12),
              _PriceRow('Harga pokok penjualan', -58200000),
              SizedBox(height: 12),
              _PriceRow('Beban operasional', -14800000),
              Divider(height: 24),
              _PriceRow('Laba bersih', 21500000, bold: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const _Panel(
          child: Row(
            children: [
              Icon(Icons.insights, color: UmkmColors.success),
              SizedBox(width: 10),
              Expanded(child: Text('Margin laba kotor bulan ini')),
              Text('34,0%', style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _balancePanel() {
    return Column(
      children: [
        const _SectionTitle('Neraca • Aset = Liabilitas + Ekuitas'),
        const _Panel(
          child: Column(
            children: [
              _PriceRow('Kas, bank, persediaan & piutang', 43850000),
              Divider(height: 22),
              _PriceRow('Utang usaha & PPN', 5100000),
              SizedBox(height: 12),
              _PriceRow('Ekuitas + laba berjalan', 38750000),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reportsPanel(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Laporan usaha'),
        for (final item in [
          ('Penjualan harian per cabang', 'Rp 4.820.000', Icons.point_of_sale),
          ('Laba kotor per barang', 'Margin 34,0%', Icons.query_stats),
          ('Stok & kedaluwarsa', '2 batch perlu perhatian', Icons.inventory),
          ('Umur utang supplier', 'Rp 3.250.000', Icons.payments_outlined),
          ('Umur piutang pelanggan', 'Rp 1.250.000', Icons.people_outline),
          ('Buku besar & jurnal umum', '20 akun', Icons.menu_book_outlined),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Panel(
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(item.$3, color: UmkmColors.forest),
                title: Text(item.$1),
                subtitle: Text(item.$2),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _message(context, '${item.$1} siap ditampilkan.'),
              ),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => _confirmClosePeriod(context),
          icon: const Icon(Icons.lock_clock_outlined),
          label: const Text('Tutup periode Desember'),
        ),
        const SizedBox(height: 6),
        const Text(
          'Penutupan periode mengunci saldo bulan ini dan membuat jurnal penutup.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: UmkmColors.muted),
        ),
      ],
    );
  }

  Future<void> _confirmClosePeriod(BuildContext context) async {
    final close = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tutup periode Desember?'),
        content: const Text(
          'Saldo periode akan dikunci dan jurnal penutup dibuat. Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Periksa lagi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Tutup periode'),
          ),
        ],
      ),
    );
    if (close == true && context.mounted) {
      _message(context, 'Periode ditutup dan jurnal penutup dibuat.');
    }
  }
}

class _JournalLine extends StatelessWidget {
  const _JournalLine(this.account, this.side, this.amount);

  final String account;
  final String side;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(account, style: const TextStyle(fontSize: 12))),
          Text(side,
              style: const TextStyle(fontSize: 11, color: UmkmColors.muted)),
          const SizedBox(width: 8),
          Text(rupiah(amount),
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  int _tab = 0;
  int _receivable = 1250000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pelanggan, piutang & retur'),
      ),
      body: _Page(
        children: [
          const Text(
            'Kelola pelanggan, pembayaran piutang, retur penjualan, dan nota.',
            style: TextStyle(color: UmkmColors.muted),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _TabChip(
                    label: 'Pelanggan',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0)),
                _TabChip(
                    label: 'Piutang',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1)),
                _TabChip(
                    label: 'Retur & nota',
                    selected: _tab == 2,
                    onTap: () => setState(() => _tab = 2)),
              ],
            ),
          ),
          if (_tab == 0) ...[
            const _SectionTitle('Pelanggan tetap'),
            _customer(
              name: 'Kafe Senja Kemang',
              code: 'PLG-008 • Plafon Rp 5.000.000',
              balance: 'Piutang Rp ${_receivable.toString()}',
              onTap: () => _receivePayment(context),
            ),
            const SizedBox(height: 8),
            _customer(
              name: 'Warung Mbak Yanti',
              code: 'PLG-012 • 0813-4411-9080',
              balance: 'Lunas',
              onTap: () =>
                  _message(context, 'Riwayat transaksi pelanggan dibuka.'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _addCustomer(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Tambah pelanggan tetap'),
            ),
          ],
          if (_tab == 1) ...[
            const _SectionTitle('Piutang berjalan'),
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kafe Senja Kemang',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text('Nota NT-202612-0031 • Sisa ${rupiah(_receivable)}'),
                  const SizedBox(height: 4),
                  const Text('Jatuh tempo 20 Des 2026',
                      style: TextStyle(fontSize: 12, color: UmkmColors.muted)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _receivable == 0
                          ? null
                          : () => _receivePayment(context),
                      icon: const Icon(Icons.payments_outlined),
                      label: const Text('Terima pembayaran piutang'),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_tab == 2) ...[
            const _SectionTitle('Retur penjualan'),
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Nota asal NT-202612-0042',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  const Text('Susu UHT Full Cream • Maksimal 1 dus'),
                  const SizedBox(height: 5),
                  const Text(
                    'Retur layak jual kembali ke batch asal; barang rusak tidak menambah stok.',
                    style: TextStyle(fontSize: 12, color: UmkmColors.muted),
                  ),
                  const SizedBox(height: 12),
                  _PriceRow('Total retur termasuk PPN', 223251),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _message(context,
                          'Retur diproses dan jurnal pembalik dicatat.'),
                      icon: const Icon(Icons.assignment_return_outlined),
                      label: const Text('Proses retur & jurnal balik'),
                    ),
                  ),
                ],
              ),
            ),
            const _SectionTitle('Nota terakhir'),
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kopi & Sembako Nusantara',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  const Text('NT-202612-0042 • 14 Des 2026 • 14:20 WIB'),
                  const Divider(height: 20),
                  const _PriceRow('Biji Kopi Arabika • 1 kg', 145000),
                  const SizedBox(height: 6),
                  const _PriceRow('Susu UHT • 1 dus', 210000),
                  const Divider(height: 18),
                  const _PriceRow('Total • Tunai + QRIS', 377400, bold: true),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () =>
                        _message(context, 'Nota siap dicetak atau dibagikan.'),
                    icon: const Icon(Icons.print_outlined),
                    label: const Text('Cetak / bagikan nota'),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _customer({
    required String name,
    required String code,
    required String balance,
    required VoidCallback onTap,
  }) {
    return _Panel(
      padding: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        leading: const CircleAvatar(
          backgroundColor: UmkmColors.successContainer,
          child: Icon(Icons.person_outline, color: UmkmColors.forest),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('$code\n$balance'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  Future<void> _receivePayment(BuildContext context) async {
    final received = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terima pembayaran'),
        content:
            Text('Catat penerimaan ${rupiah(_receivable)} dari Kafe Senja?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan pembayaran'),
          ),
        ],
      ),
    );
    if (received == true && mounted) {
      setState(() => _receivable = 0);
      _message(
        this.context,
        'Pembayaran diterima dan jurnal piutang diperbarui.',
      );
    }
  }

  Future<void> _addCustomer(BuildContext context) async {
    final nameController = TextEditingController();
    final added = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah pelanggan'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama pelanggan'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              nameController.text.trim().isNotEmpty,
            ),
            child: const Text('Simpan pelanggan'),
          ),
        ],
      ),
    );
    final name = nameController.text.trim();
    nameController.dispose();
    if (added == true && name.isNotEmpty && mounted) {
      _message(this.context, '$name ditambahkan ke daftar pelanggan.');
    }
  }
}

class _StaffMember {
  const _StaffMember({
    required this.name,
    required this.username,
    required this.branch,
    required this.roles,
  });

  final String name;
  final String username;
  final String branch;
  final List<String> roles;
}

class BusinessSettingsScreen extends StatefulWidget {
  const BusinessSettingsScreen({super.key});

  @override
  State<BusinessSettingsScreen> createState() => _BusinessSettingsScreenState();
}

class _BusinessSettingsScreenState extends State<BusinessSettingsScreen> {
  int _tab = 0;
  String _businessName = 'Kopi & Sembako Nusantara';
  bool _isPkp = true;
  final List<String> _branches = ['Cabang Pusat', 'Cabang Selatan'];
  final List<_StaffMember> _members = [
    const _StaffMember(
      name: 'Siti Aminah',
      username: 'siti.kasir',
      branch: 'Cabang Pusat',
      roles: ['Kasir'],
    ),
    const _StaffMember(
      name: 'Andi Wijaya',
      username: 'andi.gudang',
      branch: 'Semua cabang',
      roles: ['Staff Gudang', 'Staff Pembelian'],
    ),
  ];
  final TextEditingController _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kontrol usaha & audit')),
      body: _Page(
        children: [
          const Text(
            'Kelola profil usaha, akses tim, biaya, dan catatan aktivitas.',
            style: TextStyle(color: UmkmColors.muted),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _TabChip(
                    label: 'Usaha & tim',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0)),
                _TabChip(
                    label: 'Biaya',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1)),
                _TabChip(
                    label: 'Log audit',
                    selected: _tab == 2,
                    onTap: () => setState(() => _tab = 2)),
              ],
            ),
          ),
          if (_tab == 0) _businessAndTeam(context),
          if (_tab == 1) _expensePanel(context),
          if (_tab == 2) _auditPanel(),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout, color: UmkmColors.error),
            label: const Text('Keluar dari UMKM.go'),
          ),
        ],
      ),
    );
  }

  Widget _businessAndTeam(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Profil usaha'),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_businessName,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('NPWP 09.412.881.2-012.000'),
              Text(
                _isPkp
                    ? 'PKP • Tarif PPN 11% • Trial aktif'
                    : 'Non-PKP • Trial aktif',
              ),
              const SizedBox(height: 6),
              Text(
                'Cabang: ${_branches.map((branch) => branch.replaceFirst('Cabang ', '')).join(', ')}',
                style: const TextStyle(color: UmkmColors.muted),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: _editBusinessProfile,
                    child: const Text('Ubah profil & pajak'),
                  ),
                  OutlinedButton(
                    onPressed: _manageBranches,
                    child: const Text('Kelola cabang'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const _SectionTitle('Karyawan & hak akses'),
        _Panel(
          child: Column(
            children: [
              for (var index = 0; index < _members.length; index++) ...[
                if (index > 0) const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    child: Text(_members[index]
                        .name
                        .split(' ')
                        .map((word) => word[0])
                        .take(2)
                        .join()),
                  ),
                  title: Text(_members[index].name),
                  subtitle: Text(
                      '${_members[index].username} • ${_members[index].branch}'),
                  trailing: _Tag(_members[index].roles.join(' + ')),
                ),
              ],
              const Divider(),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Matriks hak akses',
                    style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 8),
              const _PermissionRow(
                  'Barang, stok & opname', 'Lihat • Tambah • Ubah'),
              const _PermissionRow('Pesanan & penerimaan', 'Lihat • Tambah'),
              const _PermissionRow(
                  'Penjualan & pelanggan', 'Lihat • Tambah • Ubah'),
              const _PermissionRow('Laporan keuangan', 'Lihat'),
              const _PermissionRow('Tutup periode akuntansi', 'Tidak diizinkan',
                  denied: true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _addStaffMember,
          icon: const Icon(Icons.person_add_alt),
          label: const Text('Tambah karyawan'),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _message(
            context,
            'Peran kustom dapat menggabungkan hak lihat, tambah, ubah, dan hapus per modul.',
          ),
          icon: const Icon(Icons.admin_panel_settings_outlined),
          label: const Text('Kelola peran & hak akses'),
        ),
      ],
    );
  }

  Future<void> _editBusinessProfile() async {
    final controller = TextEditingController(text: _businessName);
    var isPkp = _isPkp;
    final result = await showDialog<(String, bool)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Profil usaha & pajak'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(labelText: 'Nama usaha'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: isPkp,
                title: const Text('Usaha berstatus PKP'),
                subtitle: Text(isPkp ? 'PPN keluaran 11%' : 'Tanpa PPN'),
                onChanged: (value) => setDialogState(() => isPkp = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) {
                  _message(context, 'Nama usaha harus diisi.');
                  return;
                }
                Navigator.pop(context, (name, isPkp));
              },
              child: const Text('Simpan profil'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (result != null && mounted) {
      setState(() {
        _businessName = result.$1;
        _isPkp = result.$2;
      });
    }
  }

  Future<void> _manageBranches() async {
    final controller = TextEditingController();
    final branch = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cabang usaha'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final name in _branches)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.store_outlined),
                title: Text(name),
                trailing: name == 'Cabang Pusat' ? const _Tag('Utama') : null,
              ),
            TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Nama cabang baru'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
          FilledButton(
            onPressed: () {
              final name = controller.text.trim();
              if (name.isNotEmpty) Navigator.pop(context, name);
            },
            child: const Text('Tambah cabang'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (branch != null && mounted && !_branches.contains(branch)) {
      setState(() => _branches.add(branch));
    }
  }

  Future<void> _addStaffMember() async {
    final nameController = TextEditingController();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final selectedRoles = <String>{'Kasir'};
    var branch = _branches.first;
    final member = await showDialog<_StaffMember>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah karyawan'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama lengkap',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata sandi awal (min. 6 karakter)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: branch,
                    decoration: const InputDecoration(labelText: 'Cabang'),
                    items: [
                      for (final item in _branches)
                        DropdownMenuItem(value: item, child: Text(item)),
                      const DropdownMenuItem(
                        value: 'Semua cabang',
                        child: Text('Semua cabang'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => branch = value);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Hak akses (bisa memilih beberapa peran)'),
                  ),
                  for (final role in [
                    'Kasir',
                    'Staff Gudang',
                    'Staff Pembelian',
                    'Pemilik',
                  ])
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(role),
                      value: selectedRoles.contains(role),
                      onChanged: (checked) {
                        setDialogState(() {
                          if (checked == true) {
                            selectedRoles.add(role);
                          } else {
                            selectedRoles.remove(role);
                          }
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final username = usernameController.text.trim();
                if (name.isEmpty ||
                    username.isEmpty ||
                    passwordController.text.length < 6 ||
                    selectedRoles.isEmpty) {
                  _message(
                    context,
                    'Isi nama, username, kata sandi minimal 6 karakter, dan pilih minimal satu peran.',
                  );
                  return;
                }
                if (_members.any((member) => member.username == username)) {
                  _message(context, 'Username sudah digunakan pada usaha ini.');
                  return;
                }
                Navigator.pop(
                  context,
                  _StaffMember(
                    name: name,
                    username: username,
                    branch: branch,
                    roles: selectedRoles.toList(),
                  ),
                );
              },
              child: const Text('Simpan karyawan'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    if (member != null && mounted) {
      setState(() => _members.add(member));
    }
  }

  Widget _expensePanel(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Catat biaya operasional'),
        _Panel(
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: '5301 - Beban listrik dan air',
                decoration: const InputDecoration(labelText: 'Akun beban'),
                items: const [
                  DropdownMenuItem(
                    value: '5301 - Beban listrik dan air',
                    child: Text('5301 - Beban listrik dan air'),
                  ),
                  DropdownMenuItem(
                    value: '5302 - Beban gaji',
                    child: Text('5302 - Beban gaji'),
                  ),
                  DropdownMenuItem(
                    value: '5303 - Beban sewa',
                    child: Text('5303 - Beban sewa'),
                  ),
                  DropdownMenuItem(
                    value: '5304 - Beban lain-lain',
                    child: Text('5304 - Beban lain-lain'),
                  ),
                ],
                onChanged: (_) {},
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: '1101 - Kas',
                decoration: const InputDecoration(labelText: 'Dibayar dari'),
                items: const [
                  DropdownMenuItem(
                      value: '1101 - Kas', child: Text('1101 - Kas')),
                  DropdownMenuItem(
                      value: '1102 - Bank / dompet digital',
                      child: Text('1102 - Bank / dompet digital')),
                ],
                onChanged: (_) {},
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Nominal biaya (Rp)',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    final amount = int.tryParse(_amountController.text);
                    if (amount == null || amount <= 0) {
                      _message(context, 'Masukkan nominal biaya yang valid.');
                      return;
                    }
                    _amountController.clear();
                    _message(context,
                        'Biaya ${rupiah(amount)} dicatat dan jurnal otomatis dibuat.');
                  },
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Simpan biaya & jurnal otomatis'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _auditPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Log aktivitas terbaru'),
        const _AuditEntry(
          icon: Icons.add_circle_outline,
          title: 'Penjualan • 14:20 WIB',
          detail: 'siti.kasir • NT-202612-0042 • IP 103.14.22.8',
        ),
        const SizedBox(height: 8),
        const _AuditEntry(
          icon: Icons.login,
          title: 'Login berhasil • 08:02 WIB',
          detail: 'budi.santoso (Pemilik) • IP 103.14.22.8',
        ),
        const SizedBox(height: 8),
        const _AuditEntry(
          icon: Icons.warning_amber_outlined,
          title: 'Percobaan login gagal • Kemarin',
          detail: 'Percobaan ke-1 salah sandi • IP 182.2.40.11',
          warning: true,
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final logout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari sesi?'),
        content: const Text(
          'Aktivitas keluar akan dicatat di log audit usaha. Pastikan seluruh nota kasir sudah tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, keluar'),
          ),
        ],
      ),
    );
    if (logout == true && mounted) {
      Navigator.of(this.context).popUntil((route) => route.isFirst);
      _message(
          this.context, 'Sesi demo berakhir. Masuk kembali untuk melanjutkan.');
    }
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow(this.title, this.access, {this.denied = false});

  final String title;
  final String access;
  final bool denied;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 12))),
          Text(
            access,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: denied ? UmkmColors.error : UmkmColors.success,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditEntry extends StatelessWidget {
  const _AuditEntry({
    required this.icon,
    required this.title,
    required this.detail,
    this.warning = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: warning ? UmkmColors.warning : UmkmColors.forest),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(detail,
                    style:
                        const TextStyle(fontSize: 11, color: UmkmColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.onSignedIn});

  final ValueChanged<String> onSignedIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class AdminPlatformScreen extends StatefulWidget {
  const AdminPlatformScreen({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<AdminPlatformScreen> createState() => _AdminPlatformScreenState();
}

class _AdminPlatformScreenState extends State<AdminPlatformScreen> {
  int _tab = 0;
  final Map<String, bool> _activeTenants = {
    'Kopi & Sembako Nusantara': true,
    'Kafe Senja Kemang': true,
    'Batik Sore Indonesia': false,
  };
  final List<String> _businessTypes = [
    'Kuliner & kafe',
    'Toko kelontong',
    'Fashion & ritel',
    'Jasa & layanan',
    'Pertanian',
    'Kerajinan',
  ];

  @override
  Widget build(BuildContext context) {
    final activeCount = _activeTenants.values.where((active) => active).length;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('UMKM.go • Admin Platform'),
            Text(
              'Pengelolaan platform',
              style: TextStyle(fontSize: 11, color: UmkmColors.muted),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Keluar',
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _Page(
        children: [
          _Panel(
            child: Row(
              children: [
                Expanded(
                  child: _HeroMetric(
                    label: 'Usaha terdaftar',
                    value: '${_activeTenants.length}',
                    dark: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HeroMetric(
                    label: 'Aktif',
                    value: '$activeCount',
                    dark: true,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _HeroMetric(
                    label: 'Trial',
                    value: '2',
                    dark: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _TabChip(
                  label: 'Kelola usaha',
                  selected: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                _TabChip(
                  label: 'Jenis usaha & akun',
                  selected: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
              ],
            ),
          ),
          if (_tab == 0) ...[
            const _SectionTitle('Tenant terdaftar'),
            for (final tenant in _activeTenants.keys)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _Panel(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    title: Text(tenant,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      _activeTenants[tenant]!
                          ? 'Usaha aktif • Cabang Pusat'
                          : 'Usaha dinonaktifkan • akses login diblokir',
                    ),
                    trailing: Switch(
                      value: _activeTenants[tenant]!,
                      onChanged: (active) => setState(
                        () => _activeTenants[tenant] = active,
                      ),
                    ),
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => _message(
                  context, 'Pendaftaran usaha baru akan muncul pada antrean.'),
              icon: const Icon(Icons.manage_accounts_outlined),
              label: const Text('Tinjau pendaftaran usaha'),
            ),
          ],
          if (_tab == 1) ...[
            const _SectionTitle('Jenis usaha yang didukung'),
            for (final type in _businessTypes)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _Panel(
                  child: Row(
                    children: [
                      const Icon(Icons.category_outlined,
                          color: UmkmColors.forest),
                      const SizedBox(width: 10),
                      Expanded(child: Text(type)),
                      const Text('Template akun aktif',
                          style: TextStyle(
                              fontSize: 10, color: UmkmColors.success)),
                    ],
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: () => _message(
                  context, 'Editor template akun akan dibuka untuk admin.'),
              icon: const Icon(Icons.account_tree_outlined),
              label: const Text('Kelola jenis usaha & template akun'),
            ),
            const SizedBox(height: 10),
            const _Panel(
              child: Text(
                'Template baru akan disalin ke akun usaha saat registrasi. Akun tersimpan per tenant dan dikelola terpisah.',
                style: TextStyle(fontSize: 12, color: UmkmColors.muted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SignInScreenState extends State<SignInScreen> {
  bool _register = false;
  bool _obscurePassword = true;
  String _role = 'Pemilik';
  final _formKey = GlobalKey<FormState>();
  final _businessController = TextEditingController();
  final _ownerController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _businessController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Kembali',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Masuk & daftar usaha'),
      ),
      body: _Page(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: UmkmColors.forest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                  child: Image.asset(
                    'assets/branding/umkm_go_mark.png',
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('UMKM.go',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800)),
                      const Text(
                        'Satu sistem untuk usaha Anda',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Masuk')),
              ButtonSegment(value: true, label: Text('Daftar usaha')),
            ],
            selected: {_register},
            onSelectionChanged: (value) =>
                setState(() => _register = value.first),
          ),
          const SizedBox(height: 18),
          Text(
            _register ? 'Mulai kelola usaha Anda' : 'Selamat datang kembali',
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            _register
                ? 'Buat ruang kerja usaha baru untuk tim Anda.'
                : 'Masuk untuk mengakses cabang dan peran kerja Anda.',
            style: const TextStyle(color: UmkmColors.muted),
          ),
          if (!_register) ...[
            const _SectionTitle('Pilih peran akses cepat'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final role in [
                  'Pemilik',
                  'Kasir',
                  'Staff Gudang',
                  'Staff Pembelian',
                  'Admin Platform',
                ])
                  ChoiceChip(
                    label: Text(role),
                    selected: _role == role,
                    onSelected: (_) => setState(() => _role = role),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Form(
            key: _formKey,
            child: Column(
              children: [
                if (_register) ...[
                  TextFormField(
                    controller: _businessController,
                    decoration: const InputDecoration(
                      labelText: 'Nama usaha',
                      prefixIcon: Icon(Icons.store_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama usaha harus diisi.'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: 'Kuliner & kafe',
                    decoration: const InputDecoration(
                      labelText: 'Jenis usaha',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'Kuliner & kafe',
                          child: Text('Kuliner & kafe')),
                      DropdownMenuItem(
                          value: 'Toko kelontong',
                          child: Text('Toko kelontong')),
                      DropdownMenuItem(
                          value: 'Fashion & ritel',
                          child: Text('Fashion & ritel')),
                      DropdownMenuItem(
                          value: 'Jasa & layanan',
                          child: Text('Jasa & layanan')),
                      DropdownMenuItem(
                          value: 'Pertanian & kerajinan',
                          child: Text('Pertanian & kerajinan')),
                    ],
                    onChanged: (_) {},
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _ownerController,
                    decoration: const InputDecoration(
                      labelText: 'Nama pemilik',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama pemilik harus diisi.'
                        : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'No. HP usaha',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nomor HP usaha harus diisi.'
                        : null,
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _usernameController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText:
                        _register ? 'Email pemilik' : 'Username atau email',
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Username atau email harus diisi.'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(_obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined),
                    ),
                  ),
                  validator: (value) => value == null || value.length < 6
                      ? 'Kata sandi minimal 6 karakter.'
                      : null,
                ),
                if (!_register)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _message(context,
                          'Petunjuk reset kata sandi akan dikirim ke email.'),
                      child: const Text('Lupa kata sandi?'),
                    ),
                  )
                else ...[
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: 'Non-PKP',
                    decoration:
                        const InputDecoration(labelText: 'Status pajak'),
                    items: const [
                      DropdownMenuItem(
                          value: 'Non-PKP', child: Text('Non-PKP')),
                      DropdownMenuItem(
                          value: 'PKP', child: Text('PKP • PPN 11%')),
                    ],
                    onChanged: (_) {},
                  ),
                ],
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: Icon(_register ? Icons.add_business : Icons.login),
                    label: Text(_register
                        ? 'Buat usaha & lanjutkan'
                        : 'Masuk ke dashboard'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const _Panel(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.verified_user_outlined, color: UmkmColors.success),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Akun demo: autentikasi dan pendaftaran hanya simulasi lokal. Hubungkan layanan backend sebelum digunakan untuk data usaha sebenarnya.',
                    style: TextStyle(fontSize: 11, color: UmkmColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_register) {
      _message(
        context,
        'Usaha demo disiapkan dengan cabang Pusat, template akun, satuan, kategori, dan peran bawaan. Verifikasi email masih simulasi.',
      );
    }
    widget.onSignedIn(_register ? 'Pemilik' : _role);
    Navigator.of(context).pop();
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onOpenSignIn});

  final VoidCallback onOpenSignIn;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          children: [
            Center(
              child: Image.asset(
                'assets/branding/umkm_go_app_icon.png',
                width: 160,
                height: 160,
                semanticLabel: 'Logo UMKM.go Digital & Maju',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: UmkmColors.forest,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Tag('USAHA DALAM SATU GENGGAMAN',
                      color: Color(0xFFA7F3D0)),
                  const SizedBox(height: 18),
                  const Text(
                    'Kasir, stok & keuangan usaha terhubung.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 27,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Setiap transaksi penjualan, pembelian, dan stok tercatat rapi dengan jurnal otomatis.',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  _welcomeFlow(),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const _WelcomeFeature(
              icon: Icons.store_mall_directory_outlined,
              title: 'Multi-usaha & cabang',
              detail: 'Atur akses dan data cabang dalam satu ruang kerja.',
            ),
            const SizedBox(height: 10),
            const _WelcomeFeature(
              icon: Icons.event_available_outlined,
              title: 'Stok batch dengan FEFO',
              detail: 'Pantau batch, kedaluwarsa, dan stok minimum.',
            ),
            const SizedBox(height: 10),
            const _WelcomeFeature(
              icon: Icons.account_balance_outlined,
              title: 'Laporan keuangan',
              detail: 'Laba rugi, neraca, piutang, dan jurnal otomatis.',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onOpenSignIn,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Masuk ke UMKM.go'),
              ),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: onOpenSignIn,
              child: const Text('Daftarkan usaha baru • Gratis trial'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Versi demo • Data contoh hanya tersimpan selama aplikasi berjalan',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10, color: UmkmColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcomeFlow() {
    const items = [
      (Icons.point_of_sale, 'Kasir'),
      (Icons.inventory_2, 'Stok FEFO'),
      (Icons.account_balance, 'Jurnal'),
    ];
    return Row(
      children: [
        for (var index = 0; index < items.length; index++) ...[
          if (index > 0)
            const Expanded(
              child: Divider(color: Colors.white38, indent: 5, endIndent: 5),
            ),
          Column(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: Colors.white.withValues(alpha: 0.14),
                child: Icon(items[index].$1, color: Colors.white),
              ),
              const SizedBox(height: 5),
              Text(items[index].$2,
                  style: const TextStyle(color: Colors.white, fontSize: 10)),
            ],
          ),
        ],
      ],
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: UmkmColors.successContainer,
            child: Icon(icon, color: UmkmColors.forest),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(detail,
                    style:
                        const TextStyle(fontSize: 12, color: UmkmColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _message(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
