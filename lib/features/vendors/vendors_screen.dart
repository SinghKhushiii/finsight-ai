import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/page_header.dart';
import '../../providers/insights_provider.dart';
import 'widgets/vendor_alias_card.dart';
import 'widgets/vendor_spend_table.dart';

class VendorsScreen extends ConsumerWidget {
  const VendorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(insightsProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) =>
                EmptyState(title: 'Vendors unavailable', body: '$error'),
            data: (data) {
              if (data == null) {
                return const EmptyState(
                    title: 'No vendor data',
                    body: 'Process transactions first.');
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PageHeader(
                    title: 'Vendor Intelligence',
                    subtitle:
                        'Canonical vendors, uploaded aliases, risk counts, and spend.',
                  ),
                  const SizedBox(height: 14),
                  VendorSpendTable(rows: data.vendorSpend),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final split = constraints.maxWidth > 880;
                      final tileWidth = split
                          ? (constraints.maxWidth - 10) / 2
                          : constraints.maxWidth;
                      return GridView.count(
                        crossAxisCount: split ? 2 : 1,
                        childAspectRatio: tileWidth / (split ? 180 : 206),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        children: data.vendorSpend
                            .map((vendor) => VendorAliasCard(vendor: vendor))
                            .toList(),
                      );
                    },
                  ),
                ],
              );
            },
          );
}
