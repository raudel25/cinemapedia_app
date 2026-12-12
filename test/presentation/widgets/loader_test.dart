import 'package:cinemapedia_app/presentation/widgets/shared/loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app({required bool isLoading}) => MaterialApp(
      home: Loader(isLoading: isLoading, child: const Text('content')),
    );

void main() {
  testWidgets('shows only the child when it is not loading', (tester) async {
    await tester.pumpWidget(app(isLoading: false));

    expect(find.text('content'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('covers the child with a progress indicator while loading',
      (tester) async {
    await tester.pumpWidget(app(isLoading: true));

    expect(find.text('content'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('loading'), findsOneWidget);
  });
}
