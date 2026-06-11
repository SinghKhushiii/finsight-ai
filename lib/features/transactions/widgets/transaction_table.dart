import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/expense_transaction.dart';

class TransactionTable extends StatelessWidget {
  const TransactionTable({super.key, required this.rows});
  final List<ExpenseTransaction> rows;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 720) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final row in rows.take(30))
                      _MobileTransactionRow(row: row),
                    if (rows.length > 30)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 8, 4, 2),
                        child: Text(
                          '${rows.length - 30} more filtered rows are available on a wider table view.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            );
          }
          return Card(
            child: SizedBox(
              height: 690,
              child: PaginatedDataTable2(
                minWidth: 1980,
                rowsPerPage: 10,
                availableRowsPerPage: const [10, 25, 50],
                columns: const [
                  DataColumn(label: Text('txn_ref')),
                  DataColumn(label: Text('entry_date')),
                  DataColumn(label: Text('submission_date')),
                  DataColumn(label: Text('vendor_name')),
                  DataColumn(label: Text('category')),
                  DataColumn(label: Text('department_name')),
                  DataColumn(label: Text('cost_center')),
                  DataColumn(label: Text('submitted_by')),
                  DataColumn(label: Text('amount_raw_value')),
                  DataColumn(label: Text('currency')),
                  DataColumn(label: Text('rate')),
                  DataColumn(label: Text('amount_inr')),
                  DataColumn(label: Text('approval_status')),
                  DataColumn(label: Text('flagged')),
                  DataColumn(label: Text('duplicate')),
                  DataColumn(label: Text('duplicate_of')),
                  DataColumn(label: Text('personal')),
                  DataColumn(label: Text('flag_reason')),
                  DataColumn(label: Text('receipt')),
                ],
                source: _TransactionSource(rows),
              ),
            ),
          );
        },
      );
}

class _MobileTransactionRow extends StatelessWidget {
  const _MobileTransactionRow({required this.row});

  final ExpenseTransaction row;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(row.txnRef,
                              style: Theme.of(context).textTheme.titleSmall),
                          Text(row.vendorName,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(CurrencyFormatter.inr(row.amount('amount_inr')),
                        style: Theme.of(context).textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    StatusBadge(label: row.status),
                    if (row.flag('is_flagged'))
                      const StatusBadge(label: 'Flagged'),
                    if (row.flag('is_duplicate'))
                      const StatusBadge(label: 'Duplicate'),
                    if (row.flag('is_personal'))
                      const StatusBadge(label: 'Personal Expense'),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${row.department} | ${row.category} | ${row.costCenter}',
                    style: Theme.of(context).textTheme.bodySmall),
                Text(
                  '${DateFormatter.friendly(row.entryDate)} | ${row.submitter}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (row.flagReason.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(row.flagReason,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
      );
}

class _TransactionSource extends DataTableSource {
  _TransactionSource(this.rows);
  final List<ExpenseTransaction> rows;

  @override
  DataRow? getRow(int index) {
    if (index >= rows.length) return null;
    final row = rows[index];
    DataCell text(String key) =>
        DataCell(Text(row.text(key), overflow: TextOverflow.ellipsis));
    return DataRow2(
      cells: [
        text('txn_ref'),
        DataCell(Text(DateFormatter.friendly(row.entryDate))),
        DataCell(Text(DateFormatter.friendly(row.submissionDate))),
        text('vendor_name'),
        text('category'),
        text('department_name'),
        text('cost_center'),
        text('submitted_by_name'),
        text('amount_raw_value'),
        text('original_currency'),
        text('exchange_rate_used'),
        DataCell(Text(CurrencyFormatter.inr(row.amount('amount_inr')))),
        DataCell(StatusBadge(label: row.status)),
        DataCell(row.flag('is_flagged')
            ? const StatusBadge(label: 'Flagged')
            : const Text('-')),
        DataCell(row.flag('is_duplicate')
            ? const StatusBadge(label: 'Duplicate')
            : const Text('-')),
        text('duplicate_of'),
        DataCell(row.flag('is_personal')
            ? const StatusBadge(label: 'Personal Expense')
            : const Text('-')),
        text('flag_reason'),
        DataCell(Text(row.flag('receipt_attached') ? 'Attached' : 'Missing')),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => rows.length;

  @override
  int get selectedRowCount => 0;
}
