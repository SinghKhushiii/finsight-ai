import 'json_values.dart';

class VendorSpend {
  const VendorSpend({
    required this.vendorName,
    required this.vendorType,
    required this.rawAliases,
    required this.totalSpendInr,
    required this.transactionCount,
    required this.flaggedCount,
    required this.duplicateCount,
    required this.personalCount,
  });

  final String vendorName;
  final String vendorType;
  final List<String> rawAliases;
  final double totalSpendInr;
  final int transactionCount;
  final int flaggedCount;
  final int duplicateCount;
  final int personalCount;

  factory VendorSpend.fromJson(Map<String, dynamic> json) => VendorSpend(
        vendorName: '${json['vendor_name'] ?? ''}',
        vendorType: '${json['vendor_type'] ?? 'Unmapped'}',
        rawAliases: (json['raw_aliases'] as List? ?? const [])
            .where((value) => value != null && '$value'.isNotEmpty)
            .map((value) => '$value')
            .toList(),
        totalSpendInr: jsonDouble(json['total_spend_inr']),
        transactionCount: jsonInt(json['transaction_count']),
        flaggedCount: jsonInt(json['flagged_count']),
        duplicateCount: jsonInt(json['duplicate_count']),
        personalCount: jsonInt(json['personal_count']),
      );
}
