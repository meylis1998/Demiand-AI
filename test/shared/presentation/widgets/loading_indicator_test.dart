import 'package:demiand_ai/shared/presentation/widgets/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      theme: ThemeData.light(),
      home: Scaffold(body: child),
    );
  }

  group('LoadingIndicator', () {
    testWidgets('renders CircularProgressIndicator', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(),
      ));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('uses default size of 40', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(),
      ));

      final sizedBox = tester.widget<SizedBox>(
        find.ancestor(
          of: find.byType(CircularProgressIndicator),
          matching: find.byType(SizedBox),
        ).first,
      );
      expect(sizedBox.width, equals(40));
      expect(sizedBox.height, equals(40));
    });

    testWidgets('uses custom size when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(size: 60),
      ));

      final sizedBox = tester.widget<SizedBox>(
        find.ancestor(
          of: find.byType(CircularProgressIndicator),
          matching: find.byType(SizedBox),
        ).first,
      );
      expect(sizedBox.width, equals(60));
      expect(sizedBox.height, equals(60));
    });

    testWidgets('uses default stroke width of 3', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(),
      ));

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.strokeWidth, equals(3));
    });

    testWidgets('uses custom stroke width when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(strokeWidth: 5),
      ));

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      expect(indicator.strokeWidth, equals(5));
    });

    testWidgets('shows message when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(message: 'Loading...'),
      ));

      expect(find.text('Loading...'), findsOneWidget);
    });

    testWidgets('does not show message when not provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(),
      ));

      expect(
        find.descendant(
          of: find.byType(LoadingIndicator),
          matching: find.byType(Text),
        ),
        findsNothing,
      );
    });

    testWidgets('is centered', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(),
      ));

      expect(find.byType(Center), findsOneWidget);
    });

    testWidgets('uses custom color when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const LoadingIndicator(color: Colors.red),
      ));

      final indicator = tester.widget<CircularProgressIndicator>(
        find.byType(CircularProgressIndicator),
      );
      final animation = indicator.valueColor as AlwaysStoppedAnimation<Color>;
      expect(animation.value, equals(Colors.red));
    });
  });

  group('LoadingOverlay', () {
    testWidgets('shows child when not loading', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 400,
          child: LoadingOverlay(
            isLoading: false,
            child: Text('Content'),
          ),
        ),
      ));

      expect(find.text('Content'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('shows overlay and child when loading', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 400,
          child: LoadingOverlay(
            isLoading: true,
            child: Text('Content'),
          ),
        ),
      ));

      expect(find.text('Content'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows message when loading with message', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 400,
          child: LoadingOverlay(
            isLoading: true,
            message: 'Please wait...',
            child: Text('Content'),
          ),
        ),
      ));

      expect(find.text('Please wait...'), findsOneWidget);
    });

    testWidgets('uses Stack layout', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 400,
          child: LoadingOverlay(
            isLoading: true,
            child: Text('Content'),
          ),
        ),
      ));

      expect(
        find.descendant(
          of: find.byType(LoadingOverlay),
          matching: find.byType(Stack),
        ),
        findsOneWidget,
      );
    });

    testWidgets('overlay covers full area', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 400,
          child: LoadingOverlay(
            isLoading: true,
            child: Text('Content'),
          ),
        ),
      ));

      expect(find.byType(Positioned), findsOneWidget);
    });

    testWidgets('uses ColoredBox for overlay background', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 400,
          child: LoadingOverlay(
            isLoading: true,
            child: Text('Content'),
          ),
        ),
      ));

      expect(
        find.descendant(
          of: find.byType(LoadingOverlay),
          matching: find.byType(ColoredBox),
        ),
        findsOneWidget,
      );
    });

    testWidgets('uses custom opacity when provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const SizedBox(
          width: 400,
          height: 400,
          child: LoadingOverlay(
            isLoading: true,
            opacity: 0.8,
            child: Text('Content'),
          ),
        ),
      ));

      final coloredBox = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(LoadingOverlay),
          matching: find.byType(ColoredBox),
        ),
      );
      // The opacity should be reflected in the color
      expect(coloredBox.color.a, closeTo(0.8, 0.01));
    });
  });
}
