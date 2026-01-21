import 'package:demiand_ai/core/theme/app_spacing.dart';
import 'package:demiand_ai/shared/presentation/widgets/app_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      theme: ThemeData.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('AppAvatar', () {
    testWidgets('renders with default size', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(name: 'John Doe'),
      ));

      final container = tester.widget<Container>(
        find.byType(Container).first,
      );
      expect(container.constraints?.maxWidth, equals(AppSpacing.avatarMd));
    });

    testWidgets('generates initials from full name', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(name: 'John Doe'),
      ));

      expect(find.text('JD'), findsOneWidget);
    });

    testWidgets('generates initials from single name', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(name: 'John'),
      ));

      expect(find.text('JO'), findsOneWidget);
    });

    testWidgets('shows ? for empty name', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(name: ''),
      ));

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('shows ? for null name', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(),
      ));

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var tapped = false;
      await tester.pumpWidget(buildTestWidget(
        AppAvatar(
          name: 'John Doe',
          onTap: () => tapped = true,
        ),
      ));

      await tester.tap(find.byType(AppAvatar));
      await tester.pumpAndSettle();

      expect(tapped, isTrue);
    });

    testWidgets('renders with GestureDetector when onTap provided', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppAvatar(
          name: 'John Doe',
          onTap: () {},
        ),
      ));

      expect(find.byType(GestureDetector), findsOneWidget);
    });

    testWidgets('renders without GestureDetector when no onTap', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(name: 'John Doe'),
      ));

      expect(
        find.descendant(
          of: find.byType(AppAvatar),
          matching: find.byType(GestureDetector),
        ),
        findsNothing,
      );
    });

    group('named constructors', () {
      testWidgets('AppAvatar.xs has correct size', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          const AppAvatar.xs(name: 'Test'),
        ));

        final container = tester.widget<Container>(
          find.byType(Container).first,
        );
        expect(container.constraints?.maxWidth, equals(AppSpacing.avatarXs));
      });

      testWidgets('AppAvatar.sm has correct size', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          const AppAvatar.sm(name: 'Test'),
        ));

        final container = tester.widget<Container>(
          find.byType(Container).first,
        );
        expect(container.constraints?.maxWidth, equals(AppSpacing.avatarSm));
      });

      testWidgets('AppAvatar.md has correct size', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          const AppAvatar.md(name: 'Test'),
        ));

        final container = tester.widget<Container>(
          find.byType(Container).first,
        );
        expect(container.constraints?.maxWidth, equals(AppSpacing.avatarMd));
      });

      testWidgets('AppAvatar.lg has correct size', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          const AppAvatar.lg(name: 'Test'),
        ));

        final container = tester.widget<Container>(
          find.byType(Container).first,
        );
        expect(container.constraints?.maxWidth, equals(AppSpacing.avatarLg));
      });

      testWidgets('AppAvatar.xl has correct size', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          const AppAvatar.xl(name: 'Test'),
        ));

        final container = tester.widget<Container>(
          find.byType(Container).first,
        );
        expect(container.constraints?.maxWidth, equals(AppSpacing.avatarXl));
      });
    });

    testWidgets('renders with border when borderWidth is set', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(
          name: 'John',
          borderWidth: 2,
          borderColor: Colors.red,
        ),
      ));

      final container = tester.widget<Container>(
        find.byType(Container).first,
      );
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
    });

    testWidgets('generates uppercase initials', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(name: 'john doe'),
      ));

      expect(find.text('JD'), findsOneWidget);
    });

    testWidgets('handles names with multiple spaces', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        const AppAvatar(name: 'John  Middle  Doe'),
      ));

      // Should get first and last parts
      expect(find.text('JD'), findsOneWidget);
    });
  });
}
