import 'package:demiand_ai/shared/presentation/widgets/app_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      theme: ThemeData.light(),
      home: Scaffold(body: child),
    );
  }

  group('AppErrorWidget', () {
    testWidgets('renders error message', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppErrorWidget(message: 'Something went wrong'),
      ));

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('renders default error icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppErrorWidget(message: 'Error'),
      ));

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('renders custom icon when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppErrorWidget(
          message: 'Error',
          icon: Icons.wifi_off,
        ),
      ));

      expect(find.byIcon(Icons.wifi_off), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });

    testWidgets('renders title when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppErrorWidget(
          message: 'Error description',
          title: 'Error Title',
        ),
      ));

      expect(find.text('Error Title'), findsOneWidget);
      expect(find.text('Error description'), findsOneWidget);
    });

    testWidgets('does not render title when not provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppErrorWidget(message: 'Only message'),
      ));

      final titleFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.style?.fontWeight == FontWeight.bold &&
            widget.data != 'Try Again',
      );
      expect(titleFinder, findsNothing);
    });

    testWidgets('shows retry button when onRetry provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppErrorWidget(
          message: 'Error',
          onRetry: () {},
        ),
      ));

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('does not show retry button when onRetry is null', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppErrorWidget(message: 'Error'),
      ));

      expect(find.text('Try Again'), findsNothing);
    });

    testWidgets('calls onRetry when retry button tapped', (tester) async {
      var retried = false;
      await tester.pumpWidget(buildTestWidget(
        AppErrorWidget(
          message: 'Error',
          onRetry: () => retried = true,
        ),
      ));

      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      expect(retried, isTrue);
    });

    testWidgets('is centered', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppErrorWidget(message: 'Error'),
      ));

      // AppErrorWidget wraps content in Center
      expect(
        find.descendant(
          of: find.byType(AppErrorWidget),
          matching: find.byType(Center),
        ),
        findsAtLeastNWidgets(1),
      );
    });
  });

  group('CompactErrorWidget', () {
    testWidgets('renders error message', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const CompactErrorWidget(message: 'Compact error'),
      ));

      expect(find.text('Compact error'), findsOneWidget);
    });

    testWidgets('renders error icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const CompactErrorWidget(message: 'Error'),
      ));

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('shows refresh button when onRetry provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        CompactErrorWidget(
          message: 'Error',
          onRetry: () {},
        ),
      ));

      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('does not show refresh button when onRetry is null', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const CompactErrorWidget(message: 'Error'),
      ));

      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('calls onRetry when refresh button tapped', (tester) async {
      var retried = false;
      await tester.pumpWidget(buildTestWidget(
        CompactErrorWidget(
          message: 'Error',
          onRetry: () => retried = true,
        ),
      ));

      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      expect(retried, isTrue);
    });

    testWidgets('renders as a Row', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const CompactErrorWidget(message: 'Error'),
      ));

      expect(find.byType(Row), findsOneWidget);
    });
  });
}
