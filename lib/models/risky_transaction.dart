import 'json_values.dart';

class RiskyTransaction {
  const RiskyTransaction({
    required this.txnRef,
    required this.vendorName,
    required this.amountInr,
    required this.flagReason,
    required this.approvalStatus,
  });

  final String txnRef;
  final String vendorName;
  final double amountInr;
  final String flagReason;
  final String approvalStatus;

  factory RiskyTransaction.fromJson(Map<String, dynamic> json) =>
      RiskyTransaction(
        txnRef: '${json['txn_ref']}',
        vendorName: '${json['vendor_name']}',
        amountInr: jsonDouble(json['amount_inr']),
        flagReason: '${json['flag_reason'] ?? ''}',
        approvalStatus: '${json['approval_status'] ?? ''}',
      );
}
