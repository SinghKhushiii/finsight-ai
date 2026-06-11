import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../models/vendor_spend.dart';

class VendorSpendTable extends StatelessWidget {
  const VendorSpendTable({super.key, required this.rows});
  final List<VendorSpend> rows;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 640) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: rows
                      .map((row) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                    color: Theme.of(context).dividerColor),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              title: Text(row.vendorName),
                              subtitle: Text(
                                '${row.vendorType} | ${row.transactionCount} transactions | '
                                '${row.flaggedCount} flagged | ${row.duplicateCount} duplicates',
                              ),
                              trailing: Text(
                                CurrencyFormatter.compactInr(row.totalSpendInr),
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
            );
          }
          return Card(
            child: SizedBox(
              height: 420,
              child: DataTable2(
                minWidth: 760,
                columns: const [
                  DataColumn(label: Text('Canonical Vendor')),
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Total Spend INR')),
                  DataColumn(label: Text('Transactions')),
                  DataColumn(label: Text('Flagged')),
                  DataColumn(label: Text('Duplicates')),
                ],
                rows: rows
                    .map(
                      (row) => DataRow(
                        cells: [
                          DataCell(Text(row.vendorName)),
                          DataCell(Text(row.vendorType)),
                          DataCell(
                              Text(CurrencyFormatter.inr(row.totalSpendInr))),
                          DataCell(Text('${row.transactionCount}')),
                          DataCell(Text('${row.flaggedCount}')),
                          DataCell(Text('${row.duplicateCount}')),
                        ],
                      ),
                    )
                    .toList(),
              ),
            ),
          );
        },
      );
}
