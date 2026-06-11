class ExpenseTransaction {
  const ExpenseTransaction(this.raw);

  final Map<String, dynamic> raw;

  String text(String key) => '${raw[key] ?? ''}';
  double amount(String key) =>
      (raw[key] as num?)?.toDouble() ?? double.tryParse(text(key)) ?? 0;
  bool flag(String key) =>
      raw[key] == true || text(key).toLowerCase() == 'true';

  String get txnRef => text('txn_ref');
  String get entryDate => text('entry_date');
  String get submissionDate => text('submission_date');
  String get vendorName => text('vendor_name');
  String get category => text('category');
  String get department => text('department_name');
  String get costCenter => text('cost_center');
  String get submitter => text('submitted_by_name');
  String get description => text('description');
  String get status => text('approval_status');
  String get flagReason => text('flag_reason');
}
