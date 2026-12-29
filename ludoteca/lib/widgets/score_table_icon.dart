import 'package:flutter/material.dart';

import '../models/game.dart';
import '../models/score_table.dart';
import '../theme.dart';
import 'game_cover.dart';

/// O ícone do jogo ao lado da tabela: a capa, ou o emoji do jogo enquanto ele
/// não tem capa cadastrada.
class ScoreTableIcon extends StatelessWidget {
  const ScoreTableIcon({
    super.key,
    required this.tabela,
    this.jogo,
    this.tamanho = 48,
  });

  final TabelaPontos tabela;
  final Game? jogo;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final url = jogo?.thumbUrl ?? jogo?.imageUrl;
    return SizedBox.square(
      dimension: tamanho,
      child: (url != null && url.isNotEmpty)
          ? GameCover(url: url, name: jogo!.displayName, borderRadius: 10)
          : Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.viz.gridline,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ExcludeSemantics(
                child: Text(
                  tabela.icone,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontSize: tamanho * 0.52),
                ),
              ),
            ),
    );
  }
}
