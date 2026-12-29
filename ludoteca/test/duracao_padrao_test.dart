import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ludoteca/data/database.dart';
import 'package:ludoteca/data/game_repository.dart';
import 'package:ludoteca/models/game.dart';
import 'package:ludoteca/models/play.dart';
import 'package:ludoteca/theme.dart';
import 'package:ludoteca/widgets/log_play_sheet.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory temp;
  late AppDatabase app;
  late GameRepository repo;
  final dia = DateTime(2026, 12, 1);

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    temp = await Directory.systemTemp.createTemp('ludoteca_padrao');
    app = AppDatabase.paraArquivo('${temp.path}/t.db');
    repo = GameRepository(database: app);
  });
  tearDown(() async {
    await app.close();
    await temp.delete(recursive: true);
  });

  Future<int> joga(int jogo, [int? minutos]) => repo
      .insertPlay(Play(gameId: jogo, playedAt: dia, durationMinutes: minutos));
  Future<GameEntry> entrada(int id) async =>
      (await repo.loadEntries()).firstWhere((e) => e.id == id);

  test('o primeiro tempo marcado vira o padrão, inclusive das anteriores',
      () async {
    final id = await repo.insertGame(const Game(name: 'Feirinha'));
    await joga(id);
    expect((await entrada(id)).totalMinutes, isNull);

    await joga(id, 45);
    await joga(id, 60);
    await joga(id);
    final e = await entrada(id);
    expect(e.game.averagePlaytime, 45);
    expect(e.game.duracaoDaPartida, isTrue);
    expect(e.totalMinutes, 45 + 45 + 60 + 45);
  });

  test('zero no catálogo conta como sem duração', () async {
    final id = await repo
        .insertGame(const Game(name: 'Zero', minPlaytime: 0, maxPlaytime: 0));
    expect((await repo.gameById(id))!.averagePlaytime, isNull);
    await joga(id, 30);
    expect((await repo.gameById(id))!.averagePlaytime, 30);
  });

  test('duração do cadastro não muda', () async {
    final id = await repo
        .insertGame(const Game(name: 'Azul', minPlaytime: 30, maxPlaytime: 45));
    final p = await joga(id, 90);
    await repo.deletePlay(p);
    final g = (await repo.gameById(id))!;
    expect((g.minPlaytime, g.maxPlaytime, g.duracaoDaPartida), (30, 45, false));
  });

  test('corrigir a partida corrige o padrão; apagar tira', () async {
    final id = await repo.insertGame(const Game(name: 'Feirinha'));
    final p = await joga(id, 1);
    await repo.updatePlay(
        Play(id: p, gameId: id, playedAt: dia, durationMinutes: 50));
    expect((await repo.gameById(id))!.averagePlaytime, 50);
    await repo.deletePlay(p);
    final g = (await repo.gameById(id))!;
    expect((g.averagePlaytime, g.duracaoDaPartida), (null, false));
  });

  test('banco v14 e backup antigo com tempo já marcado ganham o padrão',
      () async {
    final id = await repo.insertGame(const Game(name: 'Feirinha'));
    await joga(id, 40);
    final db = await app.db;
    await db.execute('ALTER TABLE games DROP COLUMN playtime_auto');
    await db.execute('UPDATE games SET min_playtime = NULL, max_playtime = NULL');
    await db.setVersion(14);
    await app.close();
    app = AppDatabase.paraArquivo('${temp.path}/t.db');
    repo = GameRepository(database: app);
    expect((await repo.gameById(id))!.averagePlaytime, 40);

    final dump = await repo.exportAll();
    final jogo = Map<String, Object?>.from((dump['jogos'] as List).single as Map)
      ..remove('playtime_auto')
      ..['min_playtime'] = null
      ..['max_playtime'] = null;
    await repo.importAll({...dump, 'jogos': [jogo]});
    expect((await repo.gameById(id))!.averagePlaytime, 40);
  });

  testWidgets('a folha avisa que o tempo vai virar o padrão', (tester) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> abre(Game g, {int? minutos}) async {
      await tester.pumpWidget(MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(
            body: LogPlaySheet(
                key: UniqueKey(), game: g, duracaoInicial: minutos)),
      ));
      await tester.pumpAndSettle();
    }

    await abre(const Game(id: 1, name: 'Feirinha'), minutos: 45);
    expect(find.textContaining('45min vira o padrão'), findsOneWidget);
    await abre(const Game(id: 1, name: 'Azul', minPlaytime: 30), minutos: 45);
    expect(find.textContaining('vira o padrão'), findsNothing);
    await abre(const Game(
        id: 1, name: 'F', minPlaytime: 45, maxPlaytime: 45,
        duracaoDaPartida: true));
    expect(find.textContaining('primeira partida'), findsOneWidget);
  });
}
