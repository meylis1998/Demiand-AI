import 'package:demiand_ai/shared/presentation/widgets/empty_state_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      theme: ThemeData.light(),
      home: Scaffold(body: child),
    );
  }

  group('EmptyStateWidget', () {
    testWidgets('renders message', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(message: 'No items found'),
      ));

      expect(find.text('No items found'), findsOneWidget);
    });

    testWidgets('renders default inbox icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(message: 'Empty'),
      ));

      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    });

    testWidgets('renders custom icon when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(
          message: 'No favorites',
          icon: Icons.favorite_border,
        ),
      ));

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsNothing);
    });

    testWidgets('renders title when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(
          message: 'Start adding items',
          title: 'Nothing here yet',
        ),
      ));

      expect(find.text('Nothing here yet'), findsOneWidget);
      expect(find.text('Start adding items'), findsOneWidget);
    });

    testWidgets('does not render title when not provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(message: 'Only message'),
      ));

      // Check there's only one text widget that's bold (the icon container has different styling)
      final boldTextFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.style?.fontWeight == FontWeight.bold,
      );
      expect(boldTextFinder, findsNothing);
    });

    testWidgets('shows action button when actionLabel and onAction provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        EmptyStateWidget(
          message: 'Empty',
          actionLabel: 'Add Item',
          onAction: () {},
        ),
      ));

      expect(find.text('Add Item'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('does not show action button when only actionLabel provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(
          message: 'Empty',
          actionLabel: 'Add Item',
        ),
      ));

      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('does not show action button when only onAction provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        EmptyStateWidget(
          message: 'Empty',
          onAction: () {},
        ),
      ));

      expect(find.byType(ElevatedButton), findsNothing);
    });

    testWidgets('calls onAction when action button tapped', (tester) async {
      var actionCalled = false;
      await tester.pumpWidget(buildTestWidget(
        EmptyStateWidget(
          message: 'Empty',
          actionLabel: 'Add Item',
          onAction: () => actionCalled = true,
        ),
      ));

      await tester.tap(find.text('Add Item'));
      await tester.pumpAndSettle();

      expect(actionCalled, isTrue);
    });

    testWidgets('is centered', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(message: 'Empty'),
      ));

      // EmptyStateWidget wraps content in Center
      expect(
        find.descendant(
          of: find.byType(EmptyStateWidget),
          matching: find.byType(Center),
        ),
        findsAtLeastNWidgets(1),
      );
    });

    testWidgets('uses Column layout', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(message: 'Empty'),
      ));

      expect(find.byType(Column), findsOneWidget);
    });

    testWidgets('renders icon container with correct size', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const EmptyStateWidget(message: 'Empty'),
      ));

      final container = tester.widget<Container>(
        find.byType(Container).first,
      );
      expect(container.constraints?.maxWidth, equals(100));
      expect(container.constraints?.maxHeight, equals(100));
    });
  });
}
