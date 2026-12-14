class TenantContext {
  const TenantContext({
    required this.businessId,
    required this.businessName,
    required this.role,
    this.branchId,
    this.branchName,
    this.taxStatus = 'non_pkp',
    this.taxRate = 11,
  });

  final String businessId;
  final String businessName;
  final String role;
  final String? branchId;
  final String? branchName;
  final String taxStatus;
  final double taxRate;
}
