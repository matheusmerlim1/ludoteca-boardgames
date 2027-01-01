import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludoteca/models/game.dart';
import 'package:ludoteca/models/play.dart';
import 'package:ludoteca/screens/period_image_screen.dart';
import 'package:ludoteca/services/share_service.dart';
import 'package:ludoteca/stats/periodo.dart';
import 'package:ludoteca/theme.dart';

void main() {
  Play joga(int jogo, DateTime dia, [int? min]) =>
      Play(gameId: jogo, playedAt: dia, durationMinutes: min);
  GameEntry jogo(int id, {int manuais = 0, String? capa}) => GameEntry(
        game: Game(
          id: id,
          name: 'Jogo de nome comprido $id',
          minPlaytime: 60,
          maxPlaytime: 60,
          manualPlayCount: manuais,
          thumbUrl: capa,
        ),
        loggedPlays: 1,
      );

  test('limites de cada período', () {
    (DateTime, DateTime) lim(TipoDePeriodo t, [DateTime? hoje]) {
      final p = Periodo(t, ano: 2026, hoje: hoje);
      return (p.inicio, p.fim);
    }

    expect(lim(TipoDePeriodo.ano), (DateTime(2026), DateTime(2026, 12, 31)));
    expect(lim(TipoDePeriodo.semestre1), (DateTime(2026), DateTime(2026, 6, 30)));
    expect(lim(TipoDePeriodo.semestre2),
        (DateTime(2026, 7), DateTime(2026, 12, 31)));
    expect(lim(TipoDePeriodo.trimestre1),
        (DateTime(2026), DateTime(2026, 3, 31)));
    expect(lim(TipoDePeriodo.trimestre4),
        (DateTime(2026, 10), DateTime(2026, 12, 31)));
    expect(lim(TipoDePeriodo.ultimos6, DateTime(2027, 1, 1)),
        (DateTime(2026, 7, 2), DateTime(2027, 1, 1)));
    // 31/08 menos seis meses: fevereiro acaba no dia 28.
    expect(lim(TipoDePeriodo.ultimos6, DateTime(2026, 8, 31)),
        (DateTime(2026, 3, 1), DateTime(2026, 8, 31)));
  });

  test('conta, ordena, marca os novos e soma as horas', () {
    final plays = [
      joga(1, DateTime(2025, 5, 1)),
      joga(1, DateTime(2026, 1, 1), 30),
      joga(2, DateTime(2026, 3, 31, 23, 59)),
      joga(2, DateTime(2026, 2, 1)),
      joga(3, DateTime(2026, 2, 1)),
      joga(4, DateTime(2026, 4, 1)),
    ];
    final r = ResumoDoPeriodo(
      Periodo(TipoDePeriodo.trimestre1, ano: 2026),
      plays,
      (id) => jogo(id, manuais: id == 3 ? 5 : 0),
    );
    expect([for (final j in r.jogos) (j.entry.id, j.partidas, j.novo)],
        [(2, 2, true), (1, 1, false), (3, 1, false)]);
    expect((r.partidas, r.novos, r.minutos), (4, 1, 30 + 60 * 3));
    expect(r.horasCurtas, '≈3,5');

    final texto = const ShareService()
        .textoDoPeriodo(Periodo(TipoDePeriodo.trimestre1, ano: 2026), r);
    expect(texto, contains('1º trimestre de 2026'));
    expect(texto, contains('4 partidas · 3 jogos · 3,5 h'));
    // O texto do mês também conta o tempo marcado, e não só a média.
    expect(
        const ShareService().textoDoMes(DateTime(2026), plays, jogo),
        contains('0,5 h'));
  });

  for (final n in [1, 5, 47, 130]) {
    testWidgets('cartaz com $n jogos, com e sem capa, e a imagem sai inteira',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final capa = await tester.runAsync(() async {
        final g = ui.PictureRecorder();
        Canvas(g).drawColor(Colors.teal, BlendMode.src);
        return g.endRecording().toImage(20, 30);
      });
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light),
        builder: (c, w) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(1.6)),
            child: w!),
        home: PeriodImageScreen(
          hoje: DateTime(2027, 1, 1),
          plays: [
            for (var i = 1; i <= n; i++) joga(i, DateTime(2026, 11, 3)),
            joga(1, DateTime(2024, 2, 1)),
          ],
          // Um terço sem capa cadastrada, um terço com download que falha.
          entryPorId: (id) => jogo(id, capa: id % 3 == 0 ? null : 'u$id'),
          carregarCapa: (u) async =>
              int.parse(u.substring(1)) % 3 == 1 ? null : capa!.clone(),
        ),
      ));
      await tester.pumpAndSettle();
      // Primeiro de janeiro, sem partida no ano novo: abre no que acabou.
      expect(find.text('JOGOS JOGADOS EM 2026'), findsOneWidget);
      expect(find.text('Compartilhar imagem'), findsOneWidget);
      expect(find.textContaining('carreg'), findsOneWidget);

      final chave = tester
          .widgetList<RepaintBoundary>(find.byType(RepaintBoundary))
          .map((w) => w.key)
          .whereType<GlobalKey>()
          .firstWhere((k) => k.currentContext!.size!.width == 540);
      final png = await tester.runAsync(() => capturaPng(chave, escala: 1));
      expect(png, isNotNull);

      Future<void> toca(String t) async {
        await tester.ensureVisible(find.text(t));
        await tester.tap(find.text(t));
        await tester.pumpAndSettle();
      }

      await toca('1º trimestre');
      expect(find.textContaining('Nenhuma partida registrada'), findsOneWidget);
      await toca('Últimos 6 meses');
      expect(find.text('JOGOS DOS ÚLTIMOS 6 MESES'), findsOneWidget);
      await toca('4º trimestre');
      await toca('Ano todo');
      await tester.ensureVisible(find.byTooltip('Ano anterior'));
      await tester.tap(find.byTooltip('Ano anterior'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Ano anterior'));
      await tester.pumpAndSettle();
      expect(find.text('JOGOS JOGADOS EM 2024'), findsOneWidget);
      capa!.dispose();
    });
  }
}
