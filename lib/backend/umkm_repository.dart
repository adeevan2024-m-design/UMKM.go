import 'package:supabase_flutter/supabase_flutter.dart';

import 'tenant_context.dart';

class ProductRecord {
  const ProductRecord({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.unit,
    required this.sellPrice,
    required this.costPrice,
    required this.stock,
    required this.tracksInventory,
  });

  final String id;
  final String sku;
  final String name;
  final String category;
  final String unit;
  final int sellPrice;
  final int costPrice;
  final double stock;
  final bool tracksInventory;
}

class CustomerRecord {
  const CustomerRecord({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
}

class DashboardSummary {
  const DashboardSummary({
    required this.todayRevenue,
    required this.todaySaleCount,
    required this.stockValue,
    required this.receivables,
    required this.lowStockProducts,
    required this.expiringBatches,
    required this.recentSales,
  });

  final int todayRevenue;
  final int todaySaleCount;
  final int stockValue;
  final int receivables;
  final List<String> lowStockProducts;
  final List<String> expiringBatches;
  final List<Map<String, dynamic>> recentSales;
}

class PaymentAllocation {
  const PaymentAllocation({
    required this.method,
    required this.amount,
    this.reference = '',
    this.manuallyVerified = false,
  });

  final String method;
  final int amount;
  final String reference;
  final bool manuallyVerified;

  Map<String, Object> toJson() => {
        'method': method,
        'amount': amount,
        'reference': reference,
        'manually_verified': manuallyVerified,
      };
}

class UmkmRepository {
  UmkmRepository(this._client);

  final SupabaseClient _client;

  Future<List<ProductRecord>> loadProducts(TenantContext tenant) async {
    final rows = await _client
        .from('products')
        .select(
          'id, sku, name, category, unit, sell_price, cost_price, '
          'tracks_inventory',
        )
        .eq('business_id', tenant.businessId)
        .eq('is_active', true)
        .order('name');

    final stockByProduct = <String, double>{};
    if (tenant.branchId != null) {
      final batches = await _client
          .from('inventory_batches')
          .select('product_id, quantity')
          .eq('business_id', tenant.businessId)
          .eq('branch_id', tenant.branchId!);
      for (final batch in batches) {
        final productId = batch['product_id'] as String;
        stockByProduct.update(
          productId,
          (quantity) => quantity + (batch['quantity'] as num).toDouble(),
          ifAbsent: () => (batch['quantity'] as num).toDouble(),
        );
      }
    }

    return rows
        .map(
          (row) => ProductRecord(
            id: row['id'] as String,
            sku: row['sku'] as String,
            name: row['name'] as String,
            category: row['category'] as String,
            unit: row['unit'] as String,
            sellPrice: (row['sell_price'] as num).round(),
            costPrice: (row['cost_price'] as num).round(),
            stock: stockByProduct[row['id']] ?? 0,
            tracksInventory: row['tracks_inventory'] as bool,
          ),
        )
        .toList(growable: false);
  }

  Future<List<CustomerRecord>> loadCustomers(TenantContext tenant) async {
    final rows = await _client
        .from('customers')
        .select('id, name, phone, email')
        .eq('business_id', tenant.businessId)
        .eq('is_active', true)
        .order('name');

    return rows
        .map(
          (row) => CustomerRecord(
            id: row['id'] as String,
            name: row['name'] as String,
            phone: row['phone'] as String,
            email: row['email'] as String,
          ),
        )
        .toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> loadReceivables(
    TenantContext tenant,
  ) async {
    var query = _client
        .from('sales')
        .select(
          'id, customer_id, invoice_number, outstanding_amount, created_at',
        )
        .eq('business_id', tenant.businessId)
        .eq('status', 'posted')
        .gt('outstanding_amount', 0);
    if (tenant.branchId != null) {
      query = query.eq('branch_id', tenant.branchId!);
    }
    return query.order('created_at', ascending: true);
  }

  Future<String> createProduct({
    required TenantContext tenant,
    required String sku,
    required String name,
    required String category,
    required String unit,
    required int costPrice,
    required int sellPrice,
    required double minimumStock,
    required bool tracksInventory,
    required double openingQuantity,
    required String batchCode,
    DateTime? expiryDate,
  }) async {
    final result = await _client.rpc(
      'create_product_with_stock',
      params: {
        'p_business_id': tenant.businessId,
        'p_branch_id': tenant.branchId,
        'p_sku': sku.trim(),
        'p_name': name.trim(),
        'p_category': category.trim(),
        'p_unit': unit.trim(),
        'p_cost_price': costPrice,
        'p_sell_price': sellPrice,
        'p_minimum_stock': minimumStock,
        'p_tracks_inventory': tracksInventory,
        'p_initial_quantity': openingQuantity,
        'p_batch_code': batchCode.trim(),
        'p_expiry_date': expiryDate?.toIso8601String().substring(0, 10),
      },
    );
    if (result is! String || result.isEmpty) {
      throw const FormatException('The server did not return a product ID.');
    }
    return result;
  }

  Future<String> receiveStock({
    required TenantContext tenant,
    required String productId,
    required String batchCode,
    required double quantity,
    required int unitCost,
    DateTime? expiryDate,
  }) async {
    final branchId = tenant.branchId;
    if (branchId == null) {
      throw StateError('A branch must be selected before receiving stock.');
    }
    final result = await _client.rpc(
      'receive_stock',
      params: {
        'p_business_id': tenant.businessId,
        'p_branch_id': branchId,
        'p_product_id': productId,
        'p_batch_code': batchCode.trim(),
        'p_expiry_date': expiryDate?.toIso8601String().substring(0, 10),
        'p_quantity': quantity,
        'p_unit_cost': unitCost,
      },
    );
    if (result is! String || result.isEmpty) {
      throw const FormatException('The server did not return a batch ID.');
    }
    return result;
  }

  Future<String> createCustomer({
    required TenantContext tenant,
    required String name,
    required String phone,
    required String email,
    required String address,
  }) async {
    final row = await _client
        .from('customers')
        .insert({
          'business_id': tenant.businessId,
          'name': name.trim(),
          'phone': phone.trim(),
          'email': email.trim(),
          'address': address.trim(),
        })
        .select('id')
        .single();
    return row['id'] as String;
  }

  Future<void> recordCustomerPayment({
    required TenantContext tenant,
    required String saleId,
    required String method,
    required int amount,
    required String reference,
    required bool manuallyVerified,
  }) async {
    await _client.rpc(
      'record_customer_payment',
      params: {
        'p_business_id': tenant.businessId,
        'p_sale_id': saleId,
        'p_method': method,
        'p_amount': amount,
        'p_reference': reference.trim(),
        'p_manually_verified': manuallyVerified,
      },
    );
  }

  Future<DashboardSummary> loadDashboardSummary(
    TenantContext tenant, {
    required bool canViewSales,
  }) async {
    final products = await _client
        .from('products')
        .select('id, name, minimum_stock, cost_price, tracks_inventory')
        .eq('business_id', tenant.businessId)
        .eq('is_active', true);
    final batches = tenant.branchId == null
        ? <Map<String, dynamic>>[]
        : await _client
            .from('inventory_batches')
            .select('product_id, quantity, unit_cost, expiry_date')
            .eq('business_id', tenant.businessId)
            .eq('branch_id', tenant.branchId!);

    final productNames = <String, String>{};
    final minimumStocks = <String, double>{};
    final stockByProduct = <String, double>{};
    for (final product in products) {
      final id = product['id'] as String;
      productNames[id] = product['name'] as String;
      minimumStocks[id] = (product['minimum_stock'] as num).toDouble();
    }

    var stockValue = 0.0;
    final expiryLimit = DateTime.now().add(const Duration(days: 30));
    final expiring = <String>[];
    for (final batch in batches) {
      final id = batch['product_id'] as String;
      final quantity = (batch['quantity'] as num).toDouble();
      stockByProduct.update(
        id,
        (current) => current + quantity,
        ifAbsent: () => quantity,
      );
      stockValue += quantity * (batch['unit_cost'] as num).toDouble();
      final rawExpiry = batch['expiry_date'] as String?;
      if (rawExpiry != null) {
        final expiry = DateTime.tryParse(rawExpiry);
        if (expiry != null &&
            !expiry.isBefore(DateTime.now()) &&
            expiry.isBefore(expiryLimit)) {
          final name = productNames[id];
          if (name != null && !expiring.contains(name)) expiring.add(name);
        }
      }
    }

    final lowStock = <String>[];
    for (final entry in minimumStocks.entries) {
      if (entry.value > 0 && (stockByProduct[entry.key] ?? 0) < entry.value) {
        final name = productNames[entry.key];
        if (name != null) lowStock.add(name);
      }
    }

    var todayRevenue = 0;
    var todaySaleCount = 0;
    var receivables = 0;
    var recentSales = <Map<String, dynamic>>[];
    if (canViewSales) {
      final start = DateTime.now();
      final dayStart = DateTime(start.year, start.month, start.day);
      final dayEnd = dayStart.add(const Duration(days: 1));
      var salesQuery = _client
          .from('sales')
          .select(
              'id, invoice_number, total_amount, outstanding_amount, created_at')
          .eq('business_id', tenant.businessId)
          .eq('status', 'posted');
      if (tenant.branchId != null) {
        salesQuery = salesQuery.eq('branch_id', tenant.branchId!);
      }
      final sales = await salesQuery
          .gte('created_at', dayStart.toUtc().toIso8601String())
          .lt('created_at', dayEnd.toUtc().toIso8601String())
          .order('created_at', ascending: false);
      todaySaleCount = sales.length;
      for (final sale in sales) {
        todayRevenue += (sale['total_amount'] as num).round();
      }

      var receivableQuery = _client
          .from('sales')
          .select('outstanding_amount')
          .eq('business_id', tenant.businessId)
          .eq('status', 'posted')
          .gt('outstanding_amount', 0);
      if (tenant.branchId != null) {
        receivableQuery = receivableQuery.eq('branch_id', tenant.branchId!);
      }
      final outstandingSales = await receivableQuery;
      for (final sale in outstandingSales) {
        receivables += (sale['outstanding_amount'] as num).round();
      }

      var recentQuery = _client
          .from('sales')
          .select('invoice_number, total_amount, created_at')
          .eq('business_id', tenant.businessId)
          .eq('status', 'posted');
      if (tenant.branchId != null) {
        recentQuery = recentQuery.eq('branch_id', tenant.branchId!);
      }
      recentSales =
          await recentQuery.order('created_at', ascending: false).limit(5);
    }

    return DashboardSummary(
      todayRevenue: todayRevenue,
      todaySaleCount: todaySaleCount,
      stockValue: stockValue.round(),
      receivables: receivables,
      lowStockProducts: lowStock,
      expiringBatches: expiring,
      recentSales: recentSales,
    );
  }

  Future<String> postSale({
    required TenantContext tenant,
    required String? customerId,
    required int discountAmount,
    required Map<String, int> quantities,
    required List<PaymentAllocation> payments,
  }) async {
    final branchId = tenant.branchId;
    if (branchId == null) {
      throw StateError('A branch must be selected before recording a sale.');
    }
    final result = await _client.rpc(
      'record_sale',
      params: {
        'p_business_id': tenant.businessId,
        'p_branch_id': branchId,
        'p_customer_id': customerId,
        'p_discount_amount': discountAmount,
        'p_items': [
          for (final entry in quantities.entries)
            {'product_id': entry.key, 'quantity': entry.value},
        ],
        'p_payments': [for (final payment in payments) payment.toJson()],
      },
    );
    if (result is! String || result.isEmpty) {
      throw const FormatException('The server did not return a sale ID.');
    }
    return result;
  }

  Future<void> createBusiness({
    required String name,
    required String businessType,
    required String phone,
    required String taxStatus,
  }) async {
    await _client.rpc(
      'create_business',
      params: {
        'p_name': name.trim(),
        'p_business_type': businessType,
        'p_phone': phone.trim(),
        'p_tax_status': taxStatus,
      },
    );
  }
}
