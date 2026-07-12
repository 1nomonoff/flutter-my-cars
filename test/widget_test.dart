import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_cards/features/cards/presentation/widgets/cards_empty_view.dart';

void main() {
  testWidgets('CardsEmptyView shows empty message and add button', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CardsEmptyView(onAddPressed: () => tapped = true),
        ),
      ),
    );

    expect(find.text('Hozircha kartalar mavjud emas'), findsOneWidget);
    expect(find.text("Karta qo'shish"), findsOneWidget);

    await tester.tap(find.text("Karta qo'shish"));
    expect(tapped, isTrue);
  });
}
