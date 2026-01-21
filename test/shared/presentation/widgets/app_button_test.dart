import 'package:demiand_ai/shared/presentation/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildTestWidget(Widget child) {
    return MaterialApp(
      theme: ThemeData.light(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('AppButton', () {
    testWidgets('renders with label', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Test Button',
          onPressed: () {},
        ),
      ));

      expect(find.text('Test Button'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var pressed = false;
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Test Button',
          onPressed: () => pressed = true,
        ),
      ));

      await tester.tap(find.text('Test Button'));
      await tester.pumpAndSettle();

      expect(pressed, isTrue);
    });

    testWidgets('does not call onPressed when disabled', (tester) async {
      var pressed = false;
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Test Button',
          onPressed: () => pressed = true,
          isDisabled: true,
        ),
      ));

      await tester.tap(find.text('Test Button'));
      await tester.pumpAndSettle();

      expect(pressed, isFalse);
    });

    testWidgets('does not call onPressed when loading', (tester) async {
      var pressed = false;
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Test Button',
          onPressed: () => pressed = true,
          isLoading: true,
        ),
      ));

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(pressed, isFalse);
    });

    testWidgets('shows CircularProgressIndicator when loading', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Test Button',
          onPressed: () {},
          isLoading: true,
        ),
      ));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Test Button'), findsNothing);
    });

    testWidgets('renders primary variant as ElevatedButton', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Primary',
          onPressed: () {},
          variant: AppButtonVariant.primary,
        ),
      ));

      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('renders secondary variant as OutlinedButton', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Secondary',
          onPressed: () {},
          variant: AppButtonVariant.secondary,
        ),
      ));

      expect(find.byType(OutlinedButton), findsOneWidget);
    });

    testWidgets('renders text variant as TextButton', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Text',
          onPressed: () {},
          variant: AppButtonVariant.text,
        ),
      ));

      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('renders danger variant as ElevatedButton', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'Danger',
          onPressed: () {},
          variant: AppButtonVariant.danger,
        ),
      ));

      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('renders with leading icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'With Icon',
          onPressed: () {},
          icon: Icons.add,
          iconPosition: IconPosition.leading,
        ),
      ));

      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('With Icon'), findsOneWidget);
    });

    testWidgets('renders with trailing icon', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        AppButton(
          label: 'With Icon',
          onPressed: () {},
          icon: Icons.arrow_forward,
          iconPosition: IconPosition.trailing,
        ),
      ));

      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('expands to full width when isExpanded is true', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        SizedBox(
          width: 300,
          child: AppButton(
            label: 'Expanded',
            onPressed: () {},
            isExpanded: true,
          ),
        ),
      ));

      final sizedBox = tester.widget<SizedBox>(
        find.ancestor(
          of: find.byType(ElevatedButton),
          matching: find.byType(SizedBox),
        ).first,
      );
      expect(sizedBox.width, equals(double.infinity));
    });

    group('sizes', () {
      testWidgets('renders small size correctly', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          AppButton(
            label: 'Small',
            onPressed: () {},
            size: AppButtonSize.small,
          ),
        ));

        final sizedBox = tester.widget<SizedBox>(
          find.ancestor(
            of: find.byType(ElevatedButton),
            matching: find.byType(SizedBox),
          ).first,
        );
        expect(sizedBox.height, lessThan(50));
      });

      testWidgets('renders medium size correctly', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          AppButton(
            label: 'Medium',
            onPressed: () {},
            size: AppButtonSize.medium,
          ),
        ));

        expect(find.byType(ElevatedButton), findsOneWidget);
      });

      testWidgets('renders large size correctly', (tester) async {
        await tester.pumpWidget(buildTestWidget(
          AppButton(
            label: 'Large',
            onPressed: () {},
            size: AppButtonSize.large,
          ),
        ));

        expect(find.byType(ElevatedButton), findsOneWidget);
      });
    });
  });
}
