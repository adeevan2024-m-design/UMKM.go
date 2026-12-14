part of 'umkm_screens.dart';

class LiveDashboardScreen extends StatefulWidget {
  const LiveDashboardScreen({
    super.key,
    required this.tenant,
    required this.userRole,
    required this.onOpenTab,
    required this.onOpenCustomers,
    required this.onOpenSettings,
  });

  final TenantContext tenant;
  final String userRole;
  final ValueChanged<int> onOpenTab;
  final VoidCallback? onOpenCustomers;
  final VoidCallback? onOpenSettings;

  @override
  State<LiveDashboardScreen> createState() => _LiveDashboardScreenState();
}

class _LiveDashboardScreenState extends State<LiveDashboardScreen> {
  late Future<DashboardSummary> _summary;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant LiveDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tenant.businessId != widget.tenant.businessId ||
        oldWidget.tenant.branchId != widget.tenant.branchId) {
      _reload();
    }
  }

  void _reload() {
    _summary = UmkmRepository(Supabase.instance.client).loadDashboardSummary(
      widget.tenant,
      canViewSales: widget.userRole == 'Pemilik' || widget.userRole == 'Kasir',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tenant = widget.tenant;
    return _Page(
      children: [
        _StoreHeader(
          title: tenant.businessName,
          subtitle: tenant.branchName ?? 'Cabang belum ditetapkan',
          onAccountTap: widget.onOpenSettings,
        ),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Ringkasan usaha',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              tooltip: 'Muat ulang data',
              onPressed: () => setState(_reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        FutureBuilder<DashboardSummary>(
          future: _summary,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _CloudLoading();
            }
            if (snapshot.hasError) {
              return _CloudError(
                message: _errorMessage(snapshot.error!),
                onRetry: () => setState(_reload),
              );
            }
            final summary = snapshot.requireData;
            return _dashboardContent(summary);
          },
        ),
      ],
    );
  }

  Widget _dashboardContent(DashboardSummary summary) {
    final owner = widget.userRole == 'Pemilik';
    final salesRole = owner || widget.userRole == 'Kasir';
    final inventoryRole = owner ||
        widget.userRole == 'Staff Gudang' ||
        widget.userRole == 'Staff Pembelian';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Panel(
          color: UmkmColors.forest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.tenant.businessName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.tenant.branchName ?? 'Tidak ada cabang terpilih',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              if (salesRole) ...[
                const Text(
                  'Penjualan hari ini',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  rupiah(summary.todayRevenue),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${summary.todaySaleCount} transaksi tersimpan hari ini',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _LiveMetric(
                      label: 'Nilai stok', value: rupiah(summary.stockValue)),
                  if (salesRole)
                    _LiveMetric(
                      label: 'Piutang',
                      value: rupiah(summary.receivables),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (owner ||
            widget.userRole == 'Staff Gudang' ||
            widget.userRole == 'Staff Pembelian') ...[
          const _SectionTitle('Perlu perhatian'),
          if (summary.lowStockProducts.isEmpty &&
              summary.expiringBatches.isEmpty)
            const _EmptyCloudState(
              icon: Icons.check_circle_outline,
              title: 'Tidak ada peringatan stok',
              detail: 'Peringatan dihitung dari produk dan batch tersimpan.',
            )
          else ...[
            for (final name in summary.lowStockProducts)
              _AlertTile(
                icon: Icons.inventory_2_outlined,
                color: UmkmColors.error,
                title: '$name di bawah stok minimum',
                subtitle: 'Periksa jumlah stok dan rencanakan penerimaan.',
                onTap: () => widget.onOpenTab(2),
              ),
            for (final name in summary.expiringBatches)
              _AlertTile(
                icon: Icons.event_busy_outlined,
                color: UmkmColors.warning,
                title: 'Batch $name mendekati kedaluwarsa',
                subtitle: 'Periksa batch dalam 30 hari ke depan.',
                onTap: () => widget.onOpenTab(2),
              ),
          ],
        ],
        if (salesRole) ...[
          const _SectionTitle('Transaksi terbaru'),
          if (summary.recentSales.isEmpty)
            const _EmptyCloudState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada transaksi',
              detail: 'Transaksi penjualan yang diposting akan muncul di sini.',
            )
          else
            for (final sale in summary.recentSales)
              _Panel(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.point_of_sale_outlined,
                    color: UmkmColors.forest,
                  ),
                  title: Text(sale['invoice_number'] as String),
                  subtitle: Text(_formatDateTime(sale['created_at'] as String)),
                  trailing: Text(
                    rupiah((sale['total_amount'] as num).round()),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
        ],
        const _SectionTitle('Akses cepat'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (salesRole)
              _QuickAction(
                icon: Icons.point_of_sale_rounded,
                label: 'Kasir',
                caption: 'Catat penjualan',
                onTap: () => widget.onOpenTab(1),
              ),
            if (inventoryRole)
              _QuickAction(
                icon: Icons.inventory_2_outlined,
                label: 'Persediaan',
                caption: 'Lihat data stok',
                onTap: () => widget.onOpenTab(2),
              ),
            if (widget.onOpenCustomers != null)
              _QuickAction(
                icon: Icons.people_alt_outlined,
                label: 'Pelanggan',
                caption: 'Data usaha',
                onTap: widget.onOpenCustomers!,
              ),
            if (owner)
              _QuickAction(
                icon: Icons.account_balance_outlined,
                label: 'Akuntansi',
                caption: 'Jurnal tersimpan',
                onTap: () => widget.onOpenTab(3),
              ),
          ],
        ),
      ],
    );
  }
}

class LivePosScreen extends StatefulWidget {
  const LivePosScreen({
    super.key,
    required this.tenant,
    this.onOpenInventory,
  });

  final TenantContext tenant;
  final VoidCallback? onOpenInventory;

  @override
  State<LivePosScreen> createState() => _LivePosScreenState();
}

class _LivePosScreenState extends State<LivePosScreen> {
  late Future<List<ProductRecord>> _productsFuture;
  late Future<List<CustomerRecord>> _customersFuture;
  final _searchController = TextEditingController();
  final Map<String, int> _cart = {};
  String _search = '';
  String? _customerId;
  String _customerName = 'Pelanggan umum';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant LivePosScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tenant.businessId != widget.tenant.businessId ||
        oldWidget.tenant.branchId != widget.tenant.branchId) {
      _cart.clear();
      _customerId = null;
      _customerName = 'Pelanggan umum';
      _reload();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    final repository = UmkmRepository(Supabase.instance.client);
    _productsFuture = repository.loadProducts(widget.tenant);
    _customersFuture = repository.loadCustomers(widget.tenant);
  }

  int _subtotal(List<ProductRecord> products) {
    final byId = {for (final product in products) product.id: product};
    return _cart.entries.fold(0, (total, entry) {
      final product = byId[entry.key];
      return total + (product == null ? 0 : product.sellPrice * entry.value);
    });
  }

  int _tax(int subtotal) {
    if (widget.tenant.taxStatus != 'pkp') return 0;
    return (subtotal * widget.tenant.taxRate / 100).round();
  }

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        _StoreHeader(
          title: 'Kasir',
          subtitle: widget.tenant.branchName ?? widget.tenant.businessName,
        ),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _search = value),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Cari produk berdasarkan nama atau SKU',
          ),
        ),
        const SizedBox(height: 12),
        FutureBuilder<List<ProductRecord>>(
          future: _productsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _CloudLoading();
            }
            if (snapshot.hasError) {
              return _CloudError(
                message: _errorMessage(snapshot.error!),
                onRetry: () => setState(_reload),
              );
            }
            final products = snapshot.requireData;
            final filtered = products.where((product) {
              final query = _search.trim().toLowerCase();
              return query.isEmpty ||
                  product.name.toLowerCase().contains(query) ||
                  product.sku.toLowerCase().contains(query);
            }).toList();
            if (products.isEmpty) {
              return _EmptyCloudState(
                icon: Icons.inventory_2_outlined,
                title: 'Belum ada produk',
                detail: 'Tambahkan produk dan stok awal sebelum mencatat '
                    'penjualan.',
                actionLabel: 'Buka persediaan',
                onAction: widget.onOpenInventory,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _SectionTitle('Produk aktif'),
                if (filtered.isEmpty)
                  const _EmptyCloudState(
                    icon: Icons.search_off,
                    title: 'Produk tidak ditemukan',
                    detail: 'Coba kata kunci atau SKU lain.',
                  )
                else
                  for (final product in filtered)
                    _ProductRecordTile(
                      product: product,
                      quantity: _cart[product.id] ?? 0,
                      onAdd: () => _changeQuantity(product, 1),
                      onRemove: () => _changeQuantity(product, -1),
                    ),
                const SizedBox(height: 14),
                _saleSummary(products),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _saleSummary(List<ProductRecord> products) {
    final subtotal = _subtotal(products);
    final tax = _tax(subtotal);
    final total = subtotal + tax;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Nota berjalan',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              TextButton.icon(
                onPressed: _chooseCustomer,
                icon: const Icon(Icons.person_outline, size: 18),
                label: Text(_customerName),
              ),
            ],
          ),
          const Divider(),
          _PriceRow('Jumlah barang', _cart.values.fold(0, (a, b) => a + b)),
          const SizedBox(height: 8),
          _PriceRow('Subtotal', subtotal),
          if (widget.tenant.taxStatus == 'pkp') ...[
            const SizedBox(height: 8),
            _PriceRow('PPN ${widget.tenant.taxRate}%', tax),
          ],
          const Divider(height: 22),
          _PriceRow('Total', total, bold: true),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed:
                _cart.isEmpty || _saving ? null : () => _checkout(products),
            icon: _saving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.lock_outline),
            label: Text(
              _saving ? 'Menyimpan transaksi...' : 'Bayar ${rupiah(total)}',
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Transaksi tersimpan ke database dan stok diperbarui dalam satu '
            'operasi.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: UmkmColors.muted),
          ),
        ],
      ),
    );
  }

  void _changeQuantity(ProductRecord product, int amount) {
    final next = (_cart[product.id] ?? 0) + amount;
    if (next < 0) return;
    if (product.tracksInventory && next > product.stock) {
      _showMessage(context, 'Stok ${product.name} tidak mencukupi.');
      return;
    }
    setState(() {
      if (next == 0) {
        _cart.remove(product.id);
      } else {
        _cart[product.id] = next;
      }
    });
  }

  Future<void> _chooseCustomer() async {
    final customers = await _customersFuture;
    if (!mounted) return;
    final selected = await showModalBottomSheet<CustomerRecord?>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text('Pilih pelanggan'),
              subtitle: Text('Pelanggan umum tidak menyimpan piutang.'),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Pelanggan umum'),
              onTap: () => Navigator.pop(context),
            ),
            for (final customer in customers)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(customer.name),
                subtitle: Text(customer.phone),
                onTap: () => Navigator.pop(context, customer),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _customerId = selected?.id;
      _customerName = selected?.name ?? 'Pelanggan umum';
    });
  }

  Future<void> _checkout(List<ProductRecord> products) async {
    final subtotal = _subtotal(products);
    final tax = _tax(subtotal);
    final total = subtotal + tax;
    final payments = await showModalBottomSheet<List<PaymentAllocation>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _LivePaymentSheet(
        total: total,
        hasCustomer: _customerId != null,
      ),
    );
    if (payments == null || !mounted) return;

    setState(() => _saving = true);
    try {
      final saleId = await UmkmRepository(Supabase.instance.client).postSale(
        tenant: widget.tenant,
        customerId: _customerId,
        discountAmount: 0,
        quantities: Map.of(_cart),
        payments: payments,
      );
      if (!mounted) return;
      setState(() {
        _cart.clear();
        _saving = false;
        _reload();
      });
      _showMessage(context, 'Transaksi tersimpan. ID: $saleId');
    } on PostgrestException catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        _showMessage(context, error.message, isError: true);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _saving = false);
        _showMessage(
          context,
          'Transaksi gagal disimpan (${error.runtimeType}). Keranjang tetap '
          'tersedia untuk dicoba kembali.',
          isError: true,
        );
      }
    }
  }
}

class LiveInventoryScreen extends StatefulWidget {
  const LiveInventoryScreen({
    super.key,
    required this.tenant,
    required this.userRole,
  });

  final TenantContext tenant;
  final String userRole;

  @override
  State<LiveInventoryScreen> createState() => _LiveInventoryScreenState();
}

class _LiveInventoryScreenState extends State<LiveInventoryScreen> {
  late Future<List<ProductRecord>> _products;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant LiveInventoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tenant.businessId != widget.tenant.businessId ||
        oldWidget.tenant.branchId != widget.tenant.branchId) {
      _reload();
    }
  }

  void _reload() {
    _products =
        UmkmRepository(Supabase.instance.client).loadProducts(widget.tenant);
  }

  @override
  Widget build(BuildContext context) {
    final mayManage = widget.userRole != 'Kasir';
    return _Page(
      children: [
        _StoreHeader(
          title: 'Persediaan',
          subtitle: widget.tenant.branchName ?? widget.tenant.businessName,
        ),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Produk dan stok',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              tooltip: 'Muat ulang',
              onPressed: () => setState(_reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (mayManage)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                onPressed: _addProduct,
                icon: const Icon(Icons.add),
                label: const Text('Tambah produk dan stok awal'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _receiveStock,
                icon: const Icon(Icons.move_to_inbox_outlined),
                label: const Text('Catat penerimaan stok'),
              ),
            ],
          ),
        const SizedBox(height: 12),
        FutureBuilder<List<ProductRecord>>(
          future: _products,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _CloudLoading();
            }
            if (snapshot.hasError) {
              return _CloudError(
                message: _errorMessage(snapshot.error!),
                onRetry: () => setState(_reload),
              );
            }
            final products = snapshot.requireData;
            if (products.isEmpty) {
              return const _EmptyCloudState(
                icon: Icons.inventory_2_outlined,
                title: 'Katalog masih kosong',
                detail: 'Tambahkan produk untuk mulai mengelola persediaan.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Panel(
                  child: Text(
                    '${products.length} produk aktif • diperbarui dari database',
                    style: const TextStyle(color: UmkmColors.muted),
                  ),
                ),
                const SizedBox(height: 10),
                for (final product in products)
                  _ProductRecordTile(
                    product: product,
                    quantity: 0,
                    showActions: false,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _addProduct() async {
    if (widget.tenant.branchId == null) {
      _showMessage(context, 'Akun ini belum memiliki cabang.', isError: true);
      return;
    }
    final result = await showDialog<_NewProductData>(
      context: context,
      builder: (_) => const _NewProductDialog(),
    );
    if (result == null || !mounted) return;
    try {
      await UmkmRepository(Supabase.instance.client).createProduct(
        tenant: widget.tenant,
        sku: result.sku,
        name: result.name,
        category: result.category,
        unit: result.unit,
        costPrice: result.costPrice,
        sellPrice: result.sellPrice,
        minimumStock: result.minimumStock,
        tracksInventory: result.tracksInventory,
        openingQuantity: result.openingQuantity,
        batchCode: result.batchCode,
        expiryDate: result.expiryDate,
      );
      if (mounted) {
        setState(_reload);
        _showMessage(context, 'Produk berhasil disimpan.');
      }
    } on PostgrestException catch (error) {
      if (mounted) _showMessage(context, error.message, isError: true);
    } catch (error) {
      if (mounted) {
        _showMessage(
          context,
          'Produk belum dapat disimpan (${error.runtimeType}).',
          isError: true,
        );
      }
    }
  }

  Future<void> _receiveStock() async {
    if (widget.tenant.branchId == null) {
      _showMessage(context, 'Akun ini belum memiliki cabang.', isError: true);
      return;
    }
    try {
      final products = await _products;
      if (!mounted) return;
      final trackedProducts =
          products.where((product) => product.tracksInventory).toList();
      if (trackedProducts.isEmpty) {
        _showMessage(
          context,
          'Tambahkan produk dengan pelacakan stok terlebih dahulu.',
        );
        return;
      }
      final receipt = await showDialog<_StockReceiptData>(
        context: context,
        builder: (_) => _StockReceiptDialog(products: trackedProducts),
      );
      if (receipt == null || !mounted) return;
      await UmkmRepository(Supabase.instance.client).receiveStock(
        tenant: widget.tenant,
        productId: receipt.productId,
        batchCode: receipt.batchCode,
        quantity: receipt.quantity,
        unitCost: receipt.unitCost,
        expiryDate: receipt.expiryDate,
      );
      if (mounted) {
        setState(_reload);
        _showMessage(context, 'Penerimaan stok berhasil disimpan.');
      }
    } on PostgrestException catch (error) {
      if (mounted) _showMessage(context, error.message, isError: true);
    } catch (error) {
      if (mounted) {
        _showMessage(
          context,
          'Penerimaan stok gagal disimpan (${error.runtimeType}).',
          isError: true,
        );
      }
    }
  }
}

class LiveCustomersScreen extends StatefulWidget {
  const LiveCustomersScreen({super.key, required this.tenant});

  final TenantContext tenant;

  @override
  State<LiveCustomersScreen> createState() => _LiveCustomersScreenState();
}

class _LiveCustomersScreenState extends State<LiveCustomersScreen> {
  int _tab = 0;
  late Future<List<CustomerRecord>> _customers;
  late Future<List<Map<String, dynamic>>> _receivables;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant LiveCustomersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tenant.businessId != widget.tenant.businessId ||
        oldWidget.tenant.branchId != widget.tenant.branchId) {
      _reload();
    }
  }

  void _reload() {
    final repository = UmkmRepository(Supabase.instance.client);
    _customers = repository.loadCustomers(widget.tenant);
    _receivables = repository.loadReceivables(widget.tenant);
  }

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        _StoreHeader(
          title: 'Pelanggan & piutang',
          subtitle: widget.tenant.businessName,
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _TabChip(
                label: 'Pelanggan',
                selected: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              _TabChip(
                label: 'Piutang',
                selected: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
            ],
          ),
        ),
        if (_tab == 0) _customerList(),
        if (_tab == 1) _receivableList(),
      ],
    );
  }

  Widget _customerList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Data pelanggan'),
        FilledButton.icon(
          onPressed: _addCustomer,
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Tambah pelanggan'),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<CustomerRecord>>(
          future: _customers,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _CloudLoading();
            }
            if (snapshot.hasError) {
              return _CloudError(
                message: _errorMessage(snapshot.error!),
                onRetry: () => setState(_reload),
              );
            }
            final customers = snapshot.requireData;
            if (customers.isEmpty) {
              return const _EmptyCloudState(
                icon: Icons.people_outline,
                title: 'Belum ada pelanggan',
                detail: 'Tambahkan data pelanggan yang benar untuk transaksi '
                    'kredit dan riwayat usaha.',
              );
            }
            return Column(
              children: [
                for (final customer in customers)
                  _Panel(
                    padding: EdgeInsets.zero,
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: UmkmColors.successContainer,
                        child: Icon(Icons.person_outline,
                            color: UmkmColors.forest),
                      ),
                      title: Text(customer.name),
                      subtitle: Text(
                        [
                          if (customer.phone.isNotEmpty) customer.phone,
                          if (customer.email.isNotEmpty) customer.email,
                        ].join(' • ').isEmpty
                            ? 'Belum ada kontak'
                            : [
                                if (customer.phone.isNotEmpty) customer.phone,
                                if (customer.email.isNotEmpty) customer.email,
                              ].join(' • '),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _receivableList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionTitle('Tagihan belum lunas'),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _receivables,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _CloudLoading();
            }
            if (snapshot.hasError) {
              return _CloudError(
                message: _errorMessage(snapshot.error!),
                onRetry: () => setState(_reload),
              );
            }
            final rows = snapshot.requireData;
            if (rows.isEmpty) {
              return const _EmptyCloudState(
                icon: Icons.check_circle_outline,
                title: 'Tidak ada piutang',
                detail: 'Tagihan akan tampil setelah transaksi kredit dicatat.',
              );
            }
            return FutureBuilder<List<CustomerRecord>>(
              future: _customers,
              builder: (context, customerSnapshot) {
                if (customerSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const _CloudLoading();
                }
                if (customerSnapshot.hasError) {
                  return _CloudError(
                    message: _errorMessage(customerSnapshot.error!),
                    onRetry: () => setState(_reload),
                  );
                }
                final names = {
                  for (final customer in customerSnapshot.requireData)
                    customer.id: customer.name,
                };
                return Column(
                  children: [
                    for (final receivable in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _Panel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                receivable['invoice_number'] as String,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                names[receivable['customer_id']] ??
                                    'Pelanggan tidak ditemukan',
                                style: const TextStyle(color: UmkmColors.muted),
                              ),
                              const SizedBox(height: 8),
                              _PriceRow(
                                'Sisa tagihan',
                                (receivable['outstanding_amount'] as num)
                                    .round(),
                                bold: true,
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: names
                                        .containsKey(receivable['customer_id'])
                                    ? () => _receivePayment(
                                          saleId: receivable['id'] as String,
                                          invoiceNumber:
                                              receivable['invoice_number']
                                                  as String,
                                          remaining:
                                              (receivable['outstanding_amount']
                                                      as num)
                                                  .round(),
                                        )
                                    : null,
                                icon: const Icon(Icons.payments_outlined),
                                label: const Text('Catat pembayaran diterima'),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  Future<void> _addCustomer() async {
    final data = await showDialog<_NewCustomerData>(
      context: context,
      builder: (_) => const _NewCustomerDialog(),
    );
    if (data == null || !mounted) return;
    try {
      await UmkmRepository(Supabase.instance.client).createCustomer(
        tenant: widget.tenant,
        name: data.name,
        phone: data.phone,
        email: data.email,
        address: data.address,
      );
      if (mounted) {
        setState(_reload);
        _showMessage(context, 'Pelanggan berhasil disimpan.');
      }
    } on PostgrestException catch (error) {
      if (mounted) _showMessage(context, error.message, isError: true);
    } catch (error) {
      if (mounted) {
        _showMessage(
          context,
          'Pelanggan belum dapat disimpan (${error.runtimeType}).',
          isError: true,
        );
      }
    }
  }

  Future<void> _receivePayment({
    required String saleId,
    required String invoiceNumber,
    required int remaining,
  }) async {
    final payment = await showDialog<_ReceivablePaymentData>(
      context: context,
      builder: (_) => _ReceivablePaymentDialog(
        invoiceNumber: invoiceNumber,
        amount: remaining,
      ),
    );
    if (payment == null || !mounted) return;
    try {
      await UmkmRepository(Supabase.instance.client).recordCustomerPayment(
        tenant: widget.tenant,
        saleId: saleId,
        method: payment.method,
        amount: payment.amount,
        reference: payment.reference,
        manuallyVerified: payment.verified,
      );
      if (mounted) {
        setState(_reload);
        _showMessage(context, 'Pembayaran dan jurnal berhasil disimpan.');
      }
    } on PostgrestException catch (error) {
      if (mounted) _showMessage(context, error.message, isError: true);
    } catch (error) {
      if (mounted) {
        _showMessage(
          context,
          'Pembayaran belum dapat disimpan (${error.runtimeType}).',
          isError: true,
        );
      }
    }
  }
}

class LiveAccountingScreen extends StatefulWidget {
  const LiveAccountingScreen({super.key, required this.tenant});

  final TenantContext tenant;

  @override
  State<LiveAccountingScreen> createState() => _LiveAccountingScreenState();
}

class _LiveAccountingScreenState extends State<LiveAccountingScreen> {
  int _tab = 0;
  late Future<_LedgerSnapshot> _ledger;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(covariant LiveAccountingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tenant.businessId != widget.tenant.businessId) _reload();
  }

  void _reload() {
    _ledger = _loadLedger();
  }

  Future<_LedgerSnapshot> _loadLedger() async {
    final client = Supabase.instance.client;
    final accounts = await client
        .from('chart_of_accounts')
        .select('id, code, name, account_type')
        .eq('business_id', widget.tenant.businessId)
        .eq('is_active', true)
        .order('code');
    final entries = await client
        .from('journal_entries')
        .select('id, entry_number, source_type, memo, entry_date, created_at')
        .eq('business_id', widget.tenant.businessId)
        .order('created_at', ascending: false)
        .limit(50);
    final entryIds = entries.map((entry) => entry['id'] as String).toList();
    final lines = entryIds.isEmpty
        ? <Map<String, dynamic>>[]
        : await client
            .from('journal_lines')
            .select('journal_entry_id, account_id, debit, credit')
            .eq('business_id', widget.tenant.businessId)
            .inFilter('journal_entry_id', entryIds);
    return _LedgerSnapshot(accounts: accounts, entries: entries, lines: lines);
  }

  @override
  Widget build(BuildContext context) {
    return _Page(
      children: [
        _StoreHeader(
          title: 'Akuntansi',
          subtitle: widget.tenant.businessName,
        ),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Buku usaha',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
              tooltip: 'Muat ulang jurnal',
              onPressed: () => setState(_reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _TabChip(
                label: 'Jurnal',
                selected: _tab == 0,
                onTap: () => setState(() => _tab = 0),
              ),
              _TabChip(
                label: 'Laba rugi',
                selected: _tab == 1,
                onTap: () => setState(() => _tab = 1),
              ),
              _TabChip(
                label: 'Neraca',
                selected: _tab == 2,
                onTap: () => setState(() => _tab = 2),
              ),
            ],
          ),
        ),
        FutureBuilder<_LedgerSnapshot>(
          future: _ledger,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _CloudLoading();
            }
            if (snapshot.hasError) {
              return _CloudError(
                message: _errorMessage(snapshot.error!),
                onRetry: () => setState(_reload),
              );
            }
            final ledger = snapshot.requireData;
            if (ledger.entries.isEmpty) {
              return const _EmptyCloudState(
                icon: Icons.menu_book_outlined,
                title: 'Belum ada jurnal',
                detail: 'Jurnal akan muncul setelah transaksi disimpan.',
              );
            }
            return switch (_tab) {
              0 => _journalContent(ledger),
              1 => _profitLossContent(ledger),
              _ => _balanceContent(ledger),
            };
          },
        ),
      ],
    );
  }

  Widget _journalContent(_LedgerSnapshot ledger) {
    final accounts = {
      for (final account in ledger.accounts)
        account['id'] as String: account['name'] as String,
    };
    final linesByEntry = <String, List<Map<String, dynamic>>>{};
    for (final line in ledger.lines) {
      final id = line['journal_entry_id'] as String;
      linesByEntry.putIfAbsent(id, () => []).add(line);
    }
    return Column(
      children: [
        const _SectionTitle('Jurnal tersimpan'),
        for (final entry in ledger.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    entry['entry_number'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${entry['memo']} • ${entry['source_type']} • '
                    '${entry['entry_date']}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: UmkmColors.muted,
                    ),
                  ),
                  const Divider(height: 18),
                  for (final line in linesByEntry[entry['id']] ?? const [])
                    _JournalLine(
                      accounts[line['account_id']] ?? 'Akun',
                      (line['debit'] as num) > 0 ? 'Debit' : 'Kredit',
                      ((line['debit'] as num) > 0
                              ? line['debit']
                              : line['credit'] as num)
                          .round(),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _profitLossContent(_LedgerSnapshot ledger) {
    final accounts = {for (final row in ledger.accounts) row['id']: row};
    var revenue = 0.0;
    var expenses = 0.0;
    for (final line in ledger.lines) {
      final account = accounts[line['account_id']];
      if (account == null) continue;
      final debit = (line['debit'] as num).toDouble();
      final credit = (line['credit'] as num).toDouble();
      switch (account['account_type']) {
        case 'revenue':
          revenue += credit - debit;
        case 'expense':
          expenses += debit - credit;
      }
    }
    return Column(
      children: [
        const _SectionTitle('Akumulasi dari jurnal yang tersedia'),
        _Panel(
          child: Column(
            children: [
              _PriceRow('Pendapatan', revenue.round()),
              const SizedBox(height: 10),
              _PriceRow('Beban', -expenses.round()),
              const Divider(height: 24),
              _PriceRow('Laba / (rugi)', (revenue - expenses).round(),
                  bold: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _balanceContent(_LedgerSnapshot ledger) {
    final accounts = {for (final row in ledger.accounts) row['id']: row};
    final balances = <String, double>{};
    for (final line in ledger.lines) {
      final id = line['account_id'] as String;
      final account = accounts[id];
      if (account == null) continue;
      final debit = (line['debit'] as num).toDouble();
      final credit = (line['credit'] as num).toDouble();
      final normalCredit = account['account_type'] == 'liability' ||
          account['account_type'] == 'equity' ||
          account['account_type'] == 'revenue';
      balances.update(
        id,
        (current) => current + (normalCredit ? credit - debit : debit - credit),
        ifAbsent: () => normalCredit ? credit - debit : debit - credit,
      );
    }
    return Column(
      children: [
        const _SectionTitle('Saldo akun berdasarkan jurnal tersimpan'),
        for (final account in ledger.accounts)
          if ((balances[account['id']] ?? 0) != 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: _Panel(
                child: _PriceRow(
                  '${account['code']} • ${account['name']}',
                  balances[account['id']]!.round(),
                ),
              ),
            ),
      ],
    );
  }
}

class _LedgerSnapshot {
  const _LedgerSnapshot({
    required this.accounts,
    required this.entries,
    required this.lines,
  });

  final List<Map<String, dynamic>> accounts;
  final List<Map<String, dynamic>> entries;
  final List<Map<String, dynamic>> lines;
}

class LiveBusinessSettingsScreen extends StatelessWidget {
  const LiveBusinessSettingsScreen({
    super.key,
    required this.tenant,
    required this.userRole,
    required this.userEmail,
    required this.onLogout,
  });

  final TenantContext tenant;
  final String userRole;
  final String userEmail;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Akun & usaha')),
      body: _Page(
        children: [
          _Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Ruang kerja aktif',
                  style: TextStyle(color: UmkmColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 5),
                Text(
                  tenant.businessName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Divider(height: 24),
                _SettingLine(label: 'Email akun', value: userEmail),
                _SettingLine(label: 'Peran', value: userRole),
                _SettingLine(
                  label: 'Cabang',
                  value: tenant.branchName ?? 'Belum ditetapkan',
                ),
                _SettingLine(
                  label: 'Status pajak',
                  value: tenant.taxStatus == 'pkp'
                      ? 'PKP • PPN ${tenant.taxRate}%'
                      : 'Non-PKP',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Panel(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.security_outlined, color: UmkmColors.forest),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Akses mengikuti keanggotaan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Peran akun diambil dari keanggotaan usaha di '
                        'database. Perubahan izin dibatasi oleh Row Level '
                        'Security.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari akun'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Sesi Supabase pada perangkat ini akan diakhiri.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed == true) onLogout();
  }
}

class _SettingLine extends StatelessWidget {
  const _SettingLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: UmkmColors.muted)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _NewCustomerData {
  const _NewCustomerData(this.name, this.phone, this.email, this.address);

  final String name;
  final String phone;
  final String email;
  final String address;
}

class _NewCustomerDialog extends StatefulWidget {
  const _NewCustomerDialog();

  @override
  State<_NewCustomerDialog> createState() => _NewCustomerDialogState();
}

class _NewCustomerDialogState extends State<_NewCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah pelanggan'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nama pelanggan'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Nama pelanggan harus diisi.'
                    : null,
              ),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                    labelText: 'Nomor telepon (opsional)'),
              ),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration:
                    const InputDecoration(labelText: 'Email (opsional)'),
              ),
              TextFormField(
                controller: _address,
                maxLines: 2,
                decoration:
                    const InputDecoration(labelText: 'Alamat (opsional)'),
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
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _NewCustomerData(
                _name.text.trim(),
                _phone.text.trim(),
                _email.text.trim(),
                _address.text.trim(),
              ),
            );
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _ReceivablePaymentData {
  const _ReceivablePaymentData({
    required this.method,
    required this.amount,
    required this.reference,
    required this.verified,
  });

  final String method;
  final int amount;
  final String reference;
  final bool verified;
}

class _ReceivablePaymentDialog extends StatefulWidget {
  const _ReceivablePaymentDialog({
    required this.invoiceNumber,
    required this.amount,
  });

  final String invoiceNumber;
  final int amount;

  @override
  State<_ReceivablePaymentDialog> createState() =>
      _ReceivablePaymentDialogState();
}

class _ReceivablePaymentDialogState extends State<_ReceivablePaymentDialog> {
  late final TextEditingController _amount;
  final _reference = TextEditingController();
  String _method = 'cash';
  bool _verified = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(text: '${widget.amount}');
  }

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amount = int.tryParse(_amount.text) ?? 0;
    final valid = amount > 0 &&
        amount <= widget.amount &&
        (_method == 'cash' || _verified);
    return AlertDialog(
      title: const Text('Catat pembayaran diterima'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${widget.invoiceNumber} • Sisa ${rupiah(widget.amount)}'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _method,
              decoration: const InputDecoration(labelText: 'Metode'),
              items: const [
                DropdownMenuItem(value: 'cash', child: Text('Tunai')),
                DropdownMenuItem(value: 'qris', child: Text('QRIS')),
                DropdownMenuItem(
                  value: 'bank_transfer',
                  child: Text('Transfer bank'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _method = value;
                    _verified = false;
                  });
                }
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(labelText: 'Jumlah diterima'),
            ),
            if (_method != 'cash') ...[
              const SizedBox(height: 10),
              TextField(
                controller: _reference,
                decoration: const InputDecoration(
                  labelText: 'Referensi transaksi',
                ),
              ),
              CheckboxListTile(
                value: _verified,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Saya telah memverifikasi pembayaran',
                  style: TextStyle(fontSize: 13),
                ),
                onChanged: (value) =>
                    setState(() => _verified = value ?? false),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(
                    context,
                    _ReceivablePaymentData(
                      method: _method,
                      amount: amount,
                      reference: _reference.text,
                      verified: _verified,
                    ),
                  )
              : null,
          child: const Text('Simpan pembayaran'),
        ),
      ],
    );
  }
}

class _LiveMetric extends StatelessWidget {
  const _LiveMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 130),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRecordTile extends StatelessWidget {
  const _ProductRecordTile({
    required this.product,
    required this.quantity,
    this.onAdd,
    this.onRemove,
    this.showActions = true,
  });

  final ProductRecord product;
  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Panel(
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
              child: const Icon(
                Icons.inventory_2_outlined,
                color: UmkmColors.forest,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${product.sku} • ${product.category} • '
                    '${rupiah(product.sellPrice)} / ${product.unit}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: UmkmColors.muted,
                    ),
                  ),
                  if (product.tracksInventory)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        'Stok ${product.stock} ${product.unit}',
                        style: TextStyle(
                          fontSize: 11,
                          color: product.stock <= 0
                              ? UmkmColors.error
                              : UmkmColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Text(
                        'Produk tanpa pelacakan stok',
                        style: TextStyle(
                          fontSize: 11,
                          color: UmkmColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (showActions)
              quantity == 0
                  ? IconButton.filledTonal(
                      tooltip: 'Tambah ${product.name}',
                      onPressed: product.tracksInventory && product.stock <= 0
                          ? null
                          : onAdd,
                      icon: const Icon(Icons.add),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Kurangi ${product.name}',
                          onPressed: onRemove,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '$quantity',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Tambah ${product.name}',
                          onPressed: onAdd,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
          ],
        ),
      ),
    );
  }
}

class _LivePaymentSheet extends StatefulWidget {
  const _LivePaymentSheet({
    required this.total,
    required this.hasCustomer,
  });

  final int total;
  final bool hasCustomer;

  @override
  State<_LivePaymentSheet> createState() => _LivePaymentSheetState();
}

class _LivePaymentSheetState extends State<_LivePaymentSheet> {
  final _cash = TextEditingController();
  final _digital = TextEditingController(text: '0');
  final _credit = TextEditingController(text: '0');
  final _reference = TextEditingController();
  String _method = 'cash';
  bool _verified = false;

  @override
  void initState() {
    super.initState();
    _cash.text = '${widget.total}';
  }

  @override
  void dispose() {
    _cash.dispose();
    _digital.dispose();
    _credit.dispose();
    _reference.dispose();
    super.dispose();
  }

  int get _cashAmount => int.tryParse(_cash.text) ?? 0;
  int get _digitalAmount => int.tryParse(_digital.text) ?? 0;
  int get _creditAmount => int.tryParse(_credit.text) ?? 0;

  bool get _requiresVerification =>
      (_method == 'qris' || _method == 'bank_transfer')
          ? _digitalAmount > 0
          : _method == 'mixed' && _digitalAmount > 0;

  bool get _valid {
    final sum = switch (_method) {
      'cash' => _cashAmount,
      'qris' || 'bank_transfer' => _digitalAmount,
      'credit' => widget.total,
      _ => _cashAmount + _digitalAmount + _creditAmount,
    };
    return sum == widget.total &&
        (_creditAmount == 0 || _method == 'credit' || widget.hasCustomer) &&
        (!_requiresVerification || _verified);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Konfirmasi pembayaran',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Total ${rupiah(widget.total)}',
                style: const TextStyle(color: UmkmColors.muted),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  _methodChip('cash', 'Tunai'),
                  _methodChip('qris', 'QRIS'),
                  _methodChip('bank_transfer', 'Transfer'),
                  _methodChip('mixed', 'Campuran'),
                  _methodChip('credit', 'Piutang'),
                ],
              ),
              if (_method == 'cash' || _method == 'mixed') ...[
                const SizedBox(height: 12),
                _amountField(
                  controller: _cash,
                  label: 'Tunai diterima (Rp)',
                ),
              ],
              if (_method == 'qris' ||
                  _method == 'bank_transfer' ||
                  _method == 'mixed') ...[
                const SizedBox(height: 10),
                _amountField(
                  controller: _digital,
                  label: _method == 'bank_transfer'
                      ? 'Transfer diterima (Rp)'
                      : 'Pembayaran QRIS (Rp)',
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _reference,
                  decoration: const InputDecoration(
                    labelText: 'Referensi transaksi (opsional)',
                    prefixIcon: Icon(Icons.confirmation_number_outlined),
                  ),
                ),
                CheckboxListTile(
                  value: _verified,
                  onChanged: (value) =>
                      setState(() => _verified = value ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    'Saya sudah memeriksa dan menerima pembayaran ini',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
              if (_method == 'mixed') ...[
                const SizedBox(height: 8),
                _amountField(
                  controller: _credit,
                  label: 'Piutang pelanggan (Rp)',
                ),
              ],
              if (_method == 'credit')
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    widget.hasCustomer
                        ? 'Seluruh tagihan dicatat sebagai piutang pelanggan.'
                        : 'Pilih pelanggan pada nota untuk mencatat piutang.',
                    style: const TextStyle(color: UmkmColors.muted),
                  ),
                ),
              if (!_valid)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Jumlah pembayaran harus sama dengan total. Piutang '
                    'memerlukan pelanggan dan pembayaran digital harus '
                    'dikonfirmasi.',
                    style: TextStyle(color: UmkmColors.error),
                  ),
                ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: _valid ? _submit : null,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Simpan transaksi'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _methodChip(String value, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _method == value,
      onSelected: (_) => _selectMethod(value),
    );
  }

  Widget _amountField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.payments_outlined),
      ),
    );
  }

  void _selectMethod(String method) {
    setState(() {
      _method = method;
      _verified = false;
      _reference.clear();
      _credit.text = '0';
      switch (method) {
        case 'cash':
          _cash.text = '${widget.total}';
          _digital.text = '0';
        case 'qris':
        case 'bank_transfer':
          _cash.text = '0';
          _digital.text = '${widget.total}';
        case 'credit':
          _cash.text = '0';
          _digital.text = '0';
          _credit.text = '${widget.total}';
        case 'mixed':
          _cash.text = '${widget.total ~/ 2}';
          _digital.text = '${widget.total - widget.total ~/ 2}';
      }
    });
  }

  void _submit() {
    final allocations = <PaymentAllocation>[];
    if (_method == 'cash' || _method == 'mixed') {
      if (_cashAmount > 0) {
        allocations.add(
          PaymentAllocation(method: 'cash', amount: _cashAmount),
        );
      }
    }
    if (_method == 'qris' || _method == 'bank_transfer' || _method == 'mixed') {
      if (_digitalAmount > 0) {
        allocations.add(
          PaymentAllocation(
            method: _method == 'mixed' ? 'qris' : _method,
            amount: _digitalAmount,
            reference: _reference.text,
            manuallyVerified: _verified,
          ),
        );
      }
    }
    Navigator.of(context).pop(allocations);
  }
}

class _StockReceiptData {
  const _StockReceiptData({
    required this.productId,
    required this.batchCode,
    required this.quantity,
    required this.unitCost,
    required this.expiryDate,
  });

  final String productId;
  final String batchCode;
  final double quantity;
  final int unitCost;
  final DateTime? expiryDate;
}

class _StockReceiptDialog extends StatefulWidget {
  const _StockReceiptDialog({required this.products});

  final List<ProductRecord> products;

  @override
  State<_StockReceiptDialog> createState() => _StockReceiptDialogState();
}

class _StockReceiptDialogState extends State<_StockReceiptDialog> {
  final _formKey = GlobalKey<FormState>();
  final _batchCode = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _unitCost = TextEditingController(text: '0');
  late String _productId;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    _productId = widget.products.first.id;
  }

  @override
  void dispose() {
    _batchCode.dispose();
    _quantity.dispose();
    _unitCost.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catat penerimaan stok'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _productId,
                  decoration: const InputDecoration(labelText: 'Produk'),
                  items: [
                    for (final product in widget.products)
                      DropdownMenuItem(
                        value: product.id,
                        child: Text(product.name),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _productId = value);
                  },
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    controller: _batchCode,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Kode batch'),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Kode batch harus diisi.'
                        : null,
                  ),
                ),
                _field(_quantity, 'Jumlah diterima', positive: true),
                _field(_unitCost, 'Harga modal per unit (Rp)'),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    _expiryDate == null
                        ? 'Tanggal kedaluwarsa (opsional)'
                        : 'Kedaluwarsa ${_formatDate(_expiryDate!)}',
                  ),
                  trailing: const Icon(Icons.calendar_today_outlined),
                  onTap: _pickExpiryDate,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Simpan penerimaan'),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool positive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final parsed = double.tryParse(value?.trim() ?? '');
          if (parsed == null ||
              parsed < 0 ||
              (positive && parsed == 0) ||
              !parsed.isFinite) {
            return positive
                ? '$label harus lebih besar dari nol.'
                : '$label harus nol atau lebih.';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _pickExpiryDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (selected != null && mounted) {
      setState(() => _expiryDate = selected);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final unitCost = double.parse(_unitCost.text).round();
    Navigator.pop(
      context,
      _StockReceiptData(
        productId: _productId,
        batchCode: _batchCode.text.trim(),
        quantity: double.parse(_quantity.text),
        unitCost: unitCost,
        expiryDate: _expiryDate,
      ),
    );
  }
}

class _NewProductData {
  const _NewProductData({
    required this.sku,
    required this.name,
    required this.category,
    required this.unit,
    required this.costPrice,
    required this.sellPrice,
    required this.minimumStock,
    required this.tracksInventory,
    required this.openingQuantity,
    required this.batchCode,
    required this.expiryDate,
  });

  final String sku;
  final String name;
  final String category;
  final String unit;
  final int costPrice;
  final int sellPrice;
  final double minimumStock;
  final bool tracksInventory;
  final double openingQuantity;
  final String batchCode;
  final DateTime? expiryDate;
}

class _NewProductDialog extends StatefulWidget {
  const _NewProductDialog();

  @override
  State<_NewProductDialog> createState() => _NewProductDialogState();
}

class _NewProductDialogState extends State<_NewProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _sku = TextEditingController();
  final _name = TextEditingController();
  final _category = TextEditingController(text: 'Umum');
  final _unit = TextEditingController(text: 'pcs');
  final _cost = TextEditingController(text: '0');
  final _sell = TextEditingController(text: '0');
  final _minimum = TextEditingController(text: '0');
  final _opening = TextEditingController(text: '0');
  final _batch = TextEditingController(text: 'OPENING');
  bool _tracksInventory = true;
  DateTime? _expiryDate;

  @override
  void dispose() {
    _sku.dispose();
    _name.dispose();
    _category.dispose();
    _unit.dispose();
    _cost.dispose();
    _sell.dispose();
    _minimum.dispose();
    _opening.dispose();
    _batch.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah produk'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _textField(_sku, 'SKU / kode produk'),
                _textField(_name, 'Nama produk'),
                _textField(_category, 'Kategori'),
                _textField(_unit, 'Satuan'),
                _textField(_cost, 'Harga modal (Rp)', numeric: true),
                _textField(_sell, 'Harga jual (Rp)', numeric: true),
                _textField(_minimum, 'Stok minimum', numeric: true),
                SwitchListTile(
                  value: _tracksInventory,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Lacak persediaan'),
                  onChanged: (value) =>
                      setState(() => _tracksInventory = value),
                ),
                if (_tracksInventory) ...[
                  _textField(
                    _opening,
                    'Jumlah stok awal',
                    numeric: true,
                  ),
                  _textField(_batch, 'Kode batch stok awal'),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _expiryDate == null
                          ? 'Tanggal kedaluwarsa (opsional)'
                          : 'Kedaluwarsa ${_formatDate(_expiryDate!)}',
                    ),
                    trailing: const Icon(Icons.calendar_today_outlined),
                    onTap: _pickExpiryDate,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Simpan produk'),
        ),
      ],
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(labelText: label),
        validator: (value) {
          final text = value?.trim() ?? '';
          if (!numeric && text.isEmpty) return '$label harus diisi.';
          if (numeric &&
              (double.tryParse(text) == null || double.parse(text) < 0)) {
            return '$label harus berupa angka nol atau lebih.';
          }
          return null;
        },
      ),
    );
  }

  Future<void> _pickExpiryDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (selected != null && mounted) {
      setState(() => _expiryDate = selected);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cost = double.parse(_cost.text).round();
    final sell = double.parse(_sell.text).round();
    final opening = _tracksInventory ? double.parse(_opening.text) : 0.0;
    Navigator.of(context).pop(
      _NewProductData(
        sku: _sku.text,
        name: _name.text,
        category: _category.text,
        unit: _unit.text,
        costPrice: cost,
        sellPrice: sell,
        minimumStock: double.parse(_minimum.text),
        tracksInventory: _tracksInventory,
        openingQuantity: opening,
        batchCode: _batch.text,
        expiryDate: _expiryDate,
      ),
    );
  }
}

class _CloudLoading extends StatelessWidget {
  const _CloudLoading();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: CircularProgressIndicator()),
      );
}

class _CloudError extends StatelessWidget {
  const _CloudError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        children: [
          const Icon(Icons.cloud_off_outlined, color: UmkmColors.error),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }
}

class _EmptyCloudState extends StatelessWidget {
  const _EmptyCloudState({
    required this.icon,
    required this.title,
    required this.detail,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String detail;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        children: [
          Icon(icon, size: 32, color: UmkmColors.forest),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: const TextStyle(color: UmkmColors.muted, fontSize: 12),
          ),
          if (onAction != null && actionLabel != null) ...[
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

String _errorMessage(Object error) {
  if (error is PostgrestException) return error.message;
  if (error is AuthException) return error.message;
  return 'Terjadi kesalahan saat menghubungi layanan (${error.runtimeType}).';
}

void _showMessage(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? UmkmColors.error : UmkmColors.ink,
    ),
  );
}

String _formatDateTime(String value) {
  final date = DateTime.parse(value).toLocal();
  String twoDigits(int number) => number.toString().padLeft(2, '0');
  return '${twoDigits(date.day)}/${twoDigits(date.month)}/${date.year} '
      '${twoDigits(date.hour)}:${twoDigits(date.minute)}';
}

String _formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';
