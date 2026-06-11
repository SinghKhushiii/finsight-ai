import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../providers/transactions_provider.dart';
import 'widgets/transaction_filters.dart';
import 'widgets/transaction_table.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  TransactionFilterState filters = const TransactionFilterState();

  @override
  Widget build(BuildContext context) => ref.watch(transactionsProvider).when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) =>
            EmptyState(title: 'Transactions unavailable', body: '$error'),
        data: (page) {
          if (page == null) {
            return const EmptyState(
                title: 'No transactions yet',
                body: 'Process a source file first.');
          }
          final filtered = page.rows.where(filters.matches).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeader(
                title: 'Transaction Explorer',
                subtitle:
                    '${filtered.length} visible rows from ${page.total} cleaned transactions.',
              ),
              const SizedBox(height: 16),
              TransactionFilters(
                rows: page.rows,
                value: filters,
                onChanged: (next) => setState(() => filters = next),
              ),
              const SizedBox(height: 12),
              TransactionTable(rows: filtered),
            ],
          );
        },
      );
}
