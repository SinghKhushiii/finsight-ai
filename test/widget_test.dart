import 'package:finsight_ai/app/app.dart';
import 'package:finsight_ai/core/constants/app_strings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the FinSight demo login', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: FinSightApp()));
    await tester.pump();
    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text('Continue as Demo'), findsOneWidget);
  });
}
