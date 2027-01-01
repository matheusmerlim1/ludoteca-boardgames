import '../models/game.dart';
import '../models/play.dart';
import '../utils/format.dart';

/// Os recortes de tempo da imagem de jogos jogados.
enum TipoDePeriodo {
  ano('Ano todo'),
  ultimos6('Últimos 6 meses'),
  semestre1('1º semestre', 1, 6),
  semestre2('2º semestre', 7, 6),
  trimestre1('1º trimestre', 1, 3),
  trimestre2('2º trimestre', 4, 3),
  trimestre3('3º trimestre', 7, 3),
  trimestre4('4º trimestre', 10, 3);

  const TipoDePeriodo(this.rotulo, [this.mesInicial = 1, this.meses = 12]);

  final String rotulo;
  final int mesInicial;
  final int meses;
}

/// Um intervalo de datas com nome. [fim] é o último dia, inclusive.
class Periodo {
  const Periodo._(this.inicio, this.fim, this.titulo, this.arquivo);

  factory Periodo(TipoDePeriodo tipo, {required int ano, DateTime? hoje}) {
    if (tipo == TipoDePeriodo.ultimos6) {
      final fim = soData(hoje ?? DateTime.now());
      // Seis meses antes de 31/08 seria 31/02: fica no último dia do mês.
      final ultimoDia = DateTime(fim.year, fim.month - 5, 0).day;
      final dia = fim.day > ultimoDia ? ultimoDia : fim.day;
      return Periodo._(
        DateTime(fim.year, fim.month - 6, dia + 1),
        fim,
        'Jogos dos últimos 6 meses',
        'ultimos-6-meses-${isoData(fim)}',
      );
    }
    return Periodo._(
      DateTime(ano, tipo.mesInicial),
      DateTime(ano, tipo.mesInicial + tipo.meses, 0),
      tipo == TipoDePeriodo.ano
          ? 'Jogos jogados em $ano'
          : 'Jogos do ${tipo.rotulo} de $ano',
      tipo == TipoDePeriodo.ano ? '$ano' : '$ano-${tipo.name}',
    );
  }

  final DateTime inicio;
  final DateTime fim;
  final String titulo;

  /// Pedaço do nome do arquivo, sem acento nem espaço.
  final String arquivo;

  String get datas => '${data(inicio)} a ${data(fim)}';

  bool contem(DateTime d) {
    final dia = soData(d);
    return !dia.isBefore(inicio) && !dia.isAfter(fim);
  }
}

class JogoDoPeriodo {
  const JogoDoPeriodo(this.entry, this.partidas, {required this.novo});

  final GameEntry entry;
  final int partidas;

  /// A primeira partida da vida deste jogo caiu no período.
  final bool novo;
}

/// O que foi à mesa num período, do mais jogado para o menos.
class ResumoDoPeriodo {
  const ResumoDoPeriodo._(this.jogos, this.minutos, this.horasAproximadas);

  factory ResumoDoPeriodo(
    Periodo periodo,
    List<Play> todas,
    GameEntry? Function(int id) porId,
  ) {
    final contagem = <int, int>{};
    final primeira = <int, DateTime>{};
    final doPeriodo = <Play>[];
    for (final p in todas) {
      final antes = primeira[p.gameId];
      if (antes == null || p.playedAt.isBefore(antes)) {
        primeira[p.gameId] = p.playedAt;
      }
      if (!periodo.contem(p.playedAt)) continue;
      doPeriodo.add(p);
      contagem[p.gameId] = (contagem[p.gameId] ?? 0) + 1;
    }

    final jogos = [
      for (final c in contagem.entries)
        if (porId(c.key) case final e?)
          JogoDoPeriodo(
            e,
            c.value,
            // Partidas da planilha não têm data: com elas não dá para dizer
            // que o jogo é novidade.
            novo: e.game.manualPlayCount == 0 &&
                periodo.contem(primeira[c.key]!),
          ),
    ]..sort((a, b) {
        final c = b.partidas.compareTo(a.partidas);
        if (c != 0) return c;
        return a.entry.displayName
            .toLowerCase()
            .compareTo(b.entry.displayName.toLowerCase());
      });

    return ResumoDoPeriodo._(
      jogos,
      minutosJogados(doPeriodo, porId),
      doPeriodo.any((p) => !p.hasMeasuredDuration),
    );
  }

  final List<JogoDoPeriodo> jogos;
  final int minutos;

  /// Alguma partida entrou pela média do jogo, e não pelo tempo marcado.
  final bool horasAproximadas;

  int get partidas => jogos.fold(0, (s, j) => s + j.partidas);
  int get novos => jogos.where((j) => j.novo).length;

  /// "≈302", ou "—" quando nenhum jogo tem duração conhecida.
  String get horasCurtas {
    if (minutos <= 0) return '—';
    final h = horas(minutos / 60).replaceAll(' h', '');
    return horasAproximadas ? '≈$h' : h;
  }
}

/// Tempo das partidas: o marcado em cada uma e, sem ele, a média do jogo.
int minutosJogados(
  Iterable<Play> partidas,
  GameEntry? Function(int id) porId,
) =>
    partidas.fold(
      0,
      (s, p) =>
          s +
          (p.hasMeasuredDuration
              ? p.durationMinutes!
              : porId(p.gameId)?.game.averagePlaytime ?? 0),
    );
