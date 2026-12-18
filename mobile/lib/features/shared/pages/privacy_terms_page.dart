import 'package:flutter/material.dart';

class PrivacyTermsPage extends StatelessWidget {
  const PrivacyTermsPage({super.key, required this.showTerms});

  final bool showTerms;

  static const _privacy = '''
O Vai Dar Jogo guarda no aparelho os nomes, apelidos, datas de nascimento (se informadas), escalações, presenças, registros manuais de pagamento e dados de partidas e campeonatos. O aplicativo não pede conta nem login, não solicita acesso à internet e não envia esses dados a servidores do desenvolvedor.

O app não usa publicidade, analytics ou rastreadores. Os dados podem ser apagados em Configurações do Android → Apps → Vai Dar Jogo → Armazenamento → Limpar dados, ou ao desinstalar. O backup depende das configurações do Android e do fabricante.

Esta explicação considera os princípios do art. 6º, os direitos dos arts. 17 e 18 e a segurança do art. 46 da Lei nº 13.709/2018 (LGPD). Não constitui certificação ou parecer jurídico.

Contato: cicerosilva.ifce@gmail.com. Desenvolvedor: c1c3ru.
''';

  static const _terms = '''
O Vai Dar Jogo é uma ferramenta para organizar atividades esportivas amadoras. Os dados de jogadores, pagamentos, partidas e campeonatos são inseridos e gerenciados por você no aparelho.

Informe os participantes sobre os registros realizados e use somente dados necessários, com autorização adequada. O campo de pagamento é apenas um controle manual; o app não processa transações. O desenvolvedor não garante resultados esportivos ou disponibilidade permanente.

Você pode apagar os dados a qualquer momento nas configurações do Android ou desinstalando o aplicativo. Desenvolvedor: c1c3ru.
''';

  @override
  Widget build(BuildContext context) {
    final title = showTerms ? 'Termos de Uso' : 'Aviso de Privacidade';
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          Text(showTerms ? _terms : _privacy),
        ],
      ),
    );
  }
}
