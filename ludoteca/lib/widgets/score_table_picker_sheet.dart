import 'package:flutter/material.dart';

import '../data/score_tables.dart';
import '../models/game.dart';
import '../models/score_table.dart';
import '../theme.dart';
import '../utils/format.dart';
import 'score_table_icon.dart';

/// Todas as tabelas de pontuação, cada uma com o ícone do seu jogo.
class ScoreTablePickerSheet extends StatefulWidget {
  const ScoreTablePickerSheet({super.key, required this.jogos});

  /// A coleção, para mostrar a capa de quem tem.
  final List<Game> jogos;

  static Future<TabelaPontos?> show(
    BuildContext context, {
    required List<Game> jogos,
  }) =>
      showModalBottomSheet<TabelaPontos>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => ScoreTablePickerSheet(jogos: jogos),
      );

  @override
  State<ScoreTablePickerSheet> createState() => _ScoreTablePickerSheetState();
}

class _ScoreTablePickerSheetState extends State<ScoreTablePickerSheet> {
  String _filtro = '';

  late final Map<String, Game> _porTabela = () {
    final mapa = <String, Game>{};
    for (final j in widget.jogos) {
      final t = tabelaDoJogo(j);
      if (t == null) continue;
      // Entre a caixa base e a expansão, fica quem tem capa.
      final atual = mapa[t.id];
      if (atual == null || (atual.thumbUrl ?? atual.imageUrl) == null) {
        mapa[t.id] = j;
      }
    }
    return mapa;
  }();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final alvo = normalizaNome(_filtro);
    final visiveis = [
      for (final t in [tabelaGeral, tabelaGeralMenor, ...tabelasDePontos])
        if (alvo.isEmpty ||
            normalizaNome('${t.nome} ${_porTabela[t.id]?.displayName ?? ''}')
                .contains(alvo))
          t,
    ];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      builder: (context, rolagem) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Tabelas de pontuação', style: text.titleMedium),
                const SizedBox(height: 10),
                TextField(
                  onChanged: (v) => setState(() => _filtro = v),
                  decoration: const InputDecoration(
                    hintText: 'Buscar',
                    prefixIcon: Icon(Icons.search, size: 20),
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: context.viz.gridline),
          Expanded(
            child: ListView.builder(
              controller: rolagem,
              itemCount: visiveis.length,
              itemBuilder: (context, i) {
                final t = visiveis[i];
                return ListTile(
                  leading: ScoreTableIcon(tabela: t, jogo: _porTabela[t.id]),
                  title: Text(t.nome),
                  subtitle: Text(
                    t.regra,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => Navigator.of(context).pop(t),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
