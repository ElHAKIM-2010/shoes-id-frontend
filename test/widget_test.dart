import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shoesid/config/app_theme.dart';
import 'package:shoesid/widgets/brand_mark.dart';

void main() {
  testWidgets('shows Shoes.id brand mark', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: BrandMark()),
      ),
    );

    expect(find.text('Shoes.id'), findsOneWidget);
    expect(find.text('Sneakers Nike pilihan'), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
  });
}
