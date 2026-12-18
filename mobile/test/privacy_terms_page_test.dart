import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/shared/pages/privacy_terms_page.dart';

void main() {
  testWidgets('aviso de privacidade descreve armazenamento local e LGPD', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyTermsPage(showTerms: false)),
    );

    expect(find.text('Aviso de Privacidade'), findsOneWidget);
    expect(find.textContaining('somente no aparelho'), findsOneWidget);
    expect(find.textContaining('art. 46'), findsOneWidget);
    expect(find.textContaining('Desenvolvedor: c1c3ru'), findsOneWidget);
  });

  testWidgets('termos alertam sobre registros de participantes', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: PrivacyTermsPage(showTerms: true)),
    );

    expect(find.text('Termos de Uso'), findsOneWidget);
    expect(find.textContaining('autorização adequada'), findsOneWidget);
    expect(find.textContaining('não processa transações'), findsOneWidget);
  });
}
