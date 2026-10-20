import 'package:baby_care/core/ui/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the success message in a toast overlay', (tester) async {
    const message = 'Salam! Töleg kabul edildi';

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () => AppToast.show(context, message),
                child: const Text('show'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(message), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.pump(const Duration(seconds: 15));
    expect(find.text(message), findsNothing);
  });

  testWidgets('shows a server error in a toast instead of a snackbar', (
    tester,
  ) async {
    const message = 'Promo code redeem failed';

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () =>
                    AppToast.show(context, message, kind: AppToastKind.error),
                child: const Text('show'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text(message), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.pump(const Duration(seconds: 15));
  });
}
