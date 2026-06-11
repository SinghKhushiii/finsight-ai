import 'package:flutter/material.dart';

import '../../../models/vendor_spend.dart';

class VendorAliasCard extends StatelessWidget {
  const VendorAliasCard({super.key, required this.vendor});
  final VendorSpend vendor;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(vendor.vendorName,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(vendor.vendorType),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: (vendor.rawAliases.isEmpty
                        ? ['Inferred / canonical']
                        : vendor.rawAliases)
                    .map((alias) => Chip(label: Text(alias)))
                    .toList(),
              ),
            ],
          ),
        ),
      );
}
