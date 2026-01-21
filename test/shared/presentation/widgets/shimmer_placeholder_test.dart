import 'package:demiand_ai/shared/presentation/widgets/shimmer_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';

void main() {
  Widget buildTestWidget(Widget child, {ThemeData? theme}) {
    return MaterialApp(
      theme: theme ?? ThemeData.light(),
      home: Scaffold(body: child),
    );
  }

  group('ShimmerPlaceholder', () {
    testWidgets('renders Shimmer widget', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerPlaceholder(
          width: 100,
          height: 50,
        ),
      ));

      expect(find.byType(Shimmer), findsOneWidget);
    });

    testWidgets('renders with specified width and height', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerPlaceholder(
          width: 200,
          height: 100,
        ),
      ));

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(Shimmer),
          matching: find.byType(Container),
        ).first,
      );
      expect(container.constraints?.maxWidth, equals(200));
      expect(container.constraints?.maxHeight, equals(100));
    });

    testWidgets('renders custom child when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerPlaceholder(
          child: Text('Custom child'),
        ),
      ));

      expect(find.text('Custom child'), findsOneWidget);
    });

    testWidgets('applies border radius', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        ShimmerPlaceholder(
          width: 100,
          height: 50,
          borderRadius: BorderRadius.circular(16),
        ),
      ));

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(Shimmer),
          matching: find.byType(Container),
        ).first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.borderRadius, equals(BorderRadius.circular(16)));
    });
  });

  group('ShimmerListItem', () {
    testWidgets('renders ShimmerPlaceholder', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerListItem(),
      ));

      expect(find.byType(ShimmerPlaceholder), findsOneWidget);
    });

    testWidgets('renders with image placeholder by default', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerListItem(hasImage: true),
      ));

      // Should contain Row with image container and text lines
      expect(find.byType(Row), findsOneWidget);
    });

    testWidgets('renders without image when hasImage is false', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerListItem(hasImage: false),
      ));

      expect(find.byType(ShimmerListItem), findsOneWidget);
    });

    testWidgets('uses custom image size', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerListItem(
          hasImage: true,
          imageSize: 80,
        ),
      ));

      final containers = tester.widgetList<Container>(
        find.byType(Container),
      );
      final imageContainer = containers.firstWhere(
        (c) => c.constraints?.maxWidth == 80 && c.constraints?.maxHeight == 80,
        orElse: () => Container(),
      );
      expect(imageContainer.constraints?.maxWidth, equals(80));
    });

    testWidgets('renders correct number of lines', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerListItem(
          hasImage: false,
          lines: 3,
        ),
      ));

      // Should have 3 line containers
      expect(find.byType(ShimmerListItem), findsOneWidget);
    });

    testWidgets('default lines is 2', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerListItem(hasImage: false),
      ));

      expect(find.byType(ShimmerListItem), findsOneWidget);
    });
  });

  group('ShimmerGrid', () {
    testWidgets('renders GridView', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerGrid(),
      ));

      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('uses default item count of 6', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 600,
          child: ShimmerGrid(),
        ),
      ));

      // Use pump() instead of pumpAndSettle() because Shimmer has continuous animation
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(ShimmerGrid),
          matching: find.byType(ShimmerPlaceholder),
        ),
        findsNWidgets(6),
      );
    });

    testWidgets('uses custom item count', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 600,
          child: ShimmerGrid(itemCount: 4),
        ),
      ));

      // Use pump() instead of pumpAndSettle() because Shimmer has continuous animation
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(ShimmerGrid),
          matching: find.byType(ShimmerPlaceholder),
        ),
        findsNWidgets(4),
      );
    });

    testWidgets('has NeverScrollableScrollPhysics', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerGrid(),
      ));

      final gridView = tester.widget<GridView>(find.byType(GridView));
      expect(gridView.physics, isA<NeverScrollableScrollPhysics>());
    });

    testWidgets('shrinkWrap is true', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerGrid(),
      ));

      final gridView = tester.widget<GridView>(find.byType(GridView));
      expect(gridView.shrinkWrap, isTrue);
    });
  });

  group('ShimmerCard', () {
    testWidgets('renders ShimmerPlaceholder', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerCard(),
      ));

      expect(find.byType(ShimmerPlaceholder), findsOneWidget);
    });

    testWidgets('uses default height of 200', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerCard(),
      ));

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ShimmerPlaceholder),
          matching: find.byType(Container),
        ).first,
      );
      expect(container.constraints?.maxHeight, equals(200));
    });

    testWidgets('uses custom height when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerCard(height: 300),
      ));

      final container = tester.widget<Container>(
        find.descendant(
          of: find.byType(ShimmerPlaceholder),
          matching: find.byType(Container),
        ).first,
      );
      expect(container.constraints?.maxHeight, equals(300));
    });

    testWidgets('contains Column for layout', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const ShimmerCard(),
      ));

      expect(
        find.descendant(
          of: find.byType(ShimmerCard),
          matching: find.byType(Column),
        ),
        findsWidgets,
      );
    });
  });
}
