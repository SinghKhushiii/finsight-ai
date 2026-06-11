import 'json_values.dart';

class CategorySpend {
  const CategorySpend({required this.category, required this.amountInr});

  final String category;
  final double amountInr;

  factory CategorySpend.fromJson(Map<String, dynamic> json) => CategorySpend(
        category: '${json['category'] ?? ''}',
        amountInr: jsonDouble(json['amount_inr']),
      );
}
