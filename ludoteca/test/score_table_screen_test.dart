import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludoteca/data/database.dart';
import 'package:ludoteca/data/game_repository.dart';
import 'package:ludoteca/data/score_tables.dart';
import 'package:ludoteca/models/game.dart';
import 'package:ludoteca/models/play.dart';
import 'package:ludoteca/models/play_score.dart';
import 'package:ludoteca/models/score_table.dart';
import 'package:ludoteca/screens/score_table_screen.dart';
import 'package:ludoteca/state/collection_store.dart';
import 'package:ludoteca/theme.dart';
import 'package:ludoteca/widgets/log_play_sheet.dart';
import 'package:ludoteca/widgets/score_line_icon.dart';
import 'package:ludoteca/widgets/score_table_picker_sheet.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  List<PlayScore>? devolvido;

  Future<void> abre(
    WidgetTester tester,
    Game jogo, {
    List<PlayScore> placar = const [],
    int jogadores = 2,
    List<String> sugestoes = const [],
    Size tela = const Size(400, 1600),
    double letra = 1,
    Brightness tema = Brightness.light,
  }) async {
    devolvido = null;
    tester.view.physicalSize = tela;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      key: UniqueKey(),
      theme: buildTheme(tema),
      builder: (c, filho) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(letra)),
        child: filho!,
      ),
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async => devolvido = await ScoreTableScreen.abrir(
            c,
            jogo: jogo,
            placar: placar,
            jogadores: jogadores,
            sugestoes: sugestoes,
          ),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
  }

  Finder campo(String tabela, String linha, int j) =>
      find.byKey(ValueKey('$tabela/$linha/$j'));

  Future<void> usar(WidgetTester tester) async {
    await tester.tap(find.text('Usar este placar'));
    await tester.pumpAndSettle();
  }

  testWidgets('digita as quantidades e o app soma e aponta quem venceu',
      (tester) async {
    await abre(tester, const Game(name: 'Ubongo'), sugestoes: ['Ana', 'Bia']);
    await tester.tap(find.text('Ana'));
    await tester.pump();
    await tester.tap(find.text('Bia'));
    await tester.pump();

    await tester.enterText(campo('ubongo', 'rubi', 0), '2');
    await tester.enterText(campo('ubongo', 'safira', 1), '3');
    await tester.pump();
    expect(find.text('= 8'), findsOneWidget);
    expect(find.text('Ana 8  ·  Bia 9'), findsOneWidget);

    await usar(tester);
    expect([for (final s in devolvido!) (s.playerName, s.score, s.won)],
        [('Ana', 8.0, false), ('Bia', 9.0, true)]);
  });

  testWidgets('reabre preenchida, e o troféu resolve o empate', (tester) async {
    final detalhes = const DetalhesDaTabela(
      tabelaId: 'ubongo',
      valores: {'rubi': 1},
    ).paraTexto();
    await abre(tester, const Game(name: 'Ubongo'), placar: [
      PlayScore(playerName: 'Ana', score: 4, won: true, detalhes: detalhes),
      PlayScore(playerName: 'Bia', score: 4, won: true, detalhes: detalhes),
    ]);
    expect(find.text('= 4'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Bia venceu'));
    await tester.pump();
    await usar(tester);
    expect([for (final s in devolvido!) s.won], [true, false]);
  });

  testWidgets('sem nome não salva, e diz o que falta', (tester) async {
    await abre(tester, const Game(name: 'Ubongo'));
    await tester.enterText(campo('ubongo', 'rubi', 1), '2');
    await usar(tester);
    expect(devolvido, isNull);
    expect(find.textContaining('toque em "Jogador 2"'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Jogador 2'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nome'), 'Cau');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await usar(tester);
    // A coluna que ninguém usou não vira jogador.
    expect([for (final s in devolvido!) s.playerName], ['Cau']);
  });

  testWidgets('pontos digitados à mão não somem ao abrir e fechar',
      (tester) async {
    await abre(tester, const Game(name: 'Ubongo'), placar: const [
      PlayScore(playerName: 'Ana', score: 31, won: true),
    ]);
    await usar(tester);
    expect(devolvido!.single.score, 31);
    expect(devolvido!.single.won, isTrue);
    expect(devolvido!.single.detalhes, isNull);
  });

  testWidgets('rodadas somam, e o pudim só aparece na última', (tester) async {
    await abre(tester, const Game(name: 'sushi go'), sugestoes: ['Ana']);
    await tester.tap(find.text('Ana'));
    await tester.pump();
    await tester.enterText(campo('sushi-go', '1#lula', 0), '1');
    expect(campo('sushi-go', 'pudim', 0), findsNothing);
    await tester.tap(find.text('Rodada 3'));
    await tester.pump();
    expect(campo('sushi-go', 'pudim', 0), findsOneWidget);
    await tester.enterText(campo('sushi-go', '3#lula', 0), '2');
    await usar(tester);
    expect(devolvido!.single.score, 9);
  });

  testWidgets('número da mesa vale para todos', (tester) async {
    await abre(tester, const Game(name: 'Colheita de dados'),
        sugestoes: ['Ana', 'Bia'], tela: const Size(400, 1900));
    for (final n in ['Ana', 'Bia']) {
      await tester.tap(find.text(n));
      await tester.pump();
    }
    await tester.enterText(campo('colheita-de-dados', 'vtomate', 1), '4');
    await tester.enterText(campo('colheita-de-dados', 'tomate', 0), '3');
    await tester.enterText(campo('colheita-de-dados', 'tomate', 1), '2');
    await usar(tester);
    expect([for (final s in devolvido!) s.score], [12, 8]);
  });

  testWidgets('cooperativo: a mesa ganha junta, com os pontos dela',
      (tester) async {
    await abre(tester, const Game(name: 'Hanabi'), sugestoes: ['Ana', 'Bia']);
    for (final n in ['Ana', 'Bia']) {
      await tester.tap(find.text(n));
      await tester.pump();
    }
    await tester.enterText(campo('hanabi', 'azul', 0), '5');
    await usar(tester);
    expect(devolvido, isNull, reason: 'falta dizer se venceram');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vencemos'));
    await tester.pump();
    await usar(tester);
    expect([for (final s in devolvido!) (s.score, s.won)],
        [(5.0, true), (5.0, true)]);
  });

  testWidgets('vitória direta: troféu e o jeito de ganhar, sem pontos',
      (tester) async {
    await abre(tester, const Game(name: 'Senhor dos aneis duel'),
        sugestoes: ['Ana', 'Bia']);
    for (final n in ['Ana', 'Bia']) {
      await tester.tap(find.text(n));
      await tester.pump();
    }
    await tester.tap(find.byTooltip('Bia venceu'));
    await tester.tap(find.text('Jornada do Anel'));
    await tester.pump();
    await usar(tester);
    expect([for (final s in devolvido!) (s.score, s.won)],
        [(null, false), (null, true)]);
    expect(DetalhesDaTabela.deTexto(devolvido!.first.detalhes)!.comoVenceu,
        'Jornada do Anel');
  });

  testWidgets('jogo sem tabela usa a geral, e dá para trocar', (tester) async {
    await abre(tester, const Game(name: 'Jogo Desconhecido'));
    expect(find.text('Tabela geral'), findsOneWidget);
    await tester.tap(find.text('Trocar tabela'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Buscar'), 'ubongo');
    await tester.pump();
    await tester.tap(find.widgetWithText(ListTile, 'Ubongo'));
    await tester.pumpAndSettle();
    expect(find.byType(ScoreTablePickerSheet), findsNothing);
    expect(campo('ubongo', 'rubi', 0), findsOneWidget);
  });

  testWidgets('da folha de registro até o placar pronto', (tester) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    late Directory temp;
    late AppDatabase db;
    late CollectionStore store;
    await tester.runAsync(() async {
      temp = await Directory.systemTemp.createTemp('ludoteca_tabela');
      db = AppDatabase.paraArquivo('${temp.path}/t.db');
      final repo = GameRepository(database: db);
      await repo.insertGame(const Game(name: 'Ubongo'));
      store = CollectionStore(repository: repo);
      await store.load();
    });
    addTearDown(() => tester.runAsync(() async {
          await db.close();
          await temp.delete(recursive: true);
        }));
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    ({Play play, List<PlayScore> placar})? r;
    await tester.pumpWidget(ChangeNotifierProvider<CollectionStore>.value(
      value: store,
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(
          body: Builder(
            builder: (c) => TextButton(
              onPressed: () async => r = await LogPlaySheet.show(
                c,
                game: store.allEntries.single.game,
                sugestoesDeNome: ['Ana', 'Bia'],
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Tabela de Ubongo'), findsOneWidget);

    await tester.tap(find.text('Marcar pontuação'));
    await tester.pumpAndSettle();
    for (final n in ['Ana', 'Bia']) {
      await tester.tap(find.widgetWithText(ActionChip, n));
      await tester.pump();
    }
    await tester.enterText(campo('ubongo', 'rubi', 0), '3');
    await tester.enterText(campo('ubongo', 'ambar', 1), '1');
    await usar(tester);

    // De volta à folha, o placar já vem preenchido.
    expect(find.widgetWithText(TextField, '12'), findsOneWidget);
    await tester.enterText(
        find.widgetWithText(TextField, 'Quanto durou'), '30');
    await tester.tap(find.text('Salvar partida'));
    await tester.pumpAndSettle();
    expect(r!.play.winner, 'Ana');
    expect(r!.play.players, 2);
    expect(r!.placar.first.score, 12);
    expect(DetalhesDaTabela.deTexto(r!.placar.first.detalhes)!.valores,
        {'rubi': 3});
  });

  testWidgets('foto da peça no lugar do ícone, e de volta ao desenho',
      (tester) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    late Directory temp;
    late AppDatabase db;
    late GameRepository repo;
    await tester.runAsync(() async {
      temp = await Directory.systemTemp.createTemp('ludoteca_icone');
      db = AppDatabase.paraArquivo('${temp.path}/t.db');
      repo = GameRepository(database: db);
      final icone = await File('web/icons/Icon-192.png').readAsBytes();
      await repo.salvarIcone('ubongo', 'rubi', await miniaturaDaFoto(icone));
      // O nome de uma tabela não pode puxar os ícones de outra parecida.
      await repo.salvarIcone('ubongo-x', 'rubi', 'x');
      expect((await repo.iconesDaTabela('ubongo')).keys, ['rubi']);

      final backup = await repo.exportAll();
      await repo.salvarIcone('ubongo', 'rubi', null);
      await repo.importAll(backup);
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light),
        home: ScoreTableScreen(
          jogo: const Game(name: 'Ubongo'),
          repositorio: repo,
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    addTearDown(() => tester.runAsync(() async {
          await db.close();
          await temp.delete(recursive: true);
        }));
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);

    await tester.tap(find.text('Rubis (vermelhas)'));
    await tester.pumpAndSettle();
    expect(find.text('Usar foto da peça'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Voltar ao desenho'));
      // O banco responde em tempo real, em mais de uma volta.
      for (var i = 0;
          i < 100 && find.byType(Image).evaluate().isNotEmpty;
          i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(await tester.runAsync(() => repo.iconesDaTabela('ubongo')), isEmpty);
  });

  for (final (nome, tela, letra, tema) in [
    ('celular pequeno', const Size(320, 640), 1.0, Brightness.light),
    ('letra grande', const Size(400, 800), 1.6, Brightness.dark),
  ]) {
    testWidgets('todas as tabelas cabem: $nome', (tester) async {
      for (final t in [tabelaGeral, ...tabelasDePontos]) {
        await abre(
          tester,
          Game(name: t.nome),
          jogadores: 5,
          tela: tela,
          letra: letra,
          tema: tema,
        );
        expect(tester.takeException(), isNull, reason: t.id);
        expect(find.text(t.nome), findsWidgets, reason: t.id);
      }
    });
  }
}
