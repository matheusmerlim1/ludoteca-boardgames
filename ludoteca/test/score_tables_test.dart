import 'package:flutter_test/flutter_test.dart';
import 'package:ludoteca/data/score_tables.dart';
import 'package:ludoteca/models/game.dart';
import 'package:ludoteca/models/score_table.dart';

/// Os totais da mesa numa tabela de uma rodada só.
List<int> soma(String id, List<Map<String, int>> mesa, {int? rodadas}) =>
    ResultadoTabela.calcular(tabelaPorId(id)!, mesa, rodadas: rodadas).totais;

void main() {
  group('reconhecer o jogo', () {
    String? de(String nome, {int? bgg, String? pt}) =>
        tabelaDoJogo(Game(name: nome, bggId: bgg, namePt: pt))?.id;

    test('todos os jogos da planilha, como estão escritos nela', () {
      const esperado = {
        'É top': 'e-top',
        'The Mandalorian': 'mandalorian',
        'Colt Super Express': 'colt-super-express',
        'História de pescador': 'historias-de-pescador',
        'No Thanks': 'no-thanks',
        'Destinos': 'destinos',
        'Super Cats': 'super-cats',
        'StartUp': 'startups',
        'Esdras Nemeas': 'esdras-e-neemias',
        'Pega 6': 'pega-em-6',
        'Luna Maris': 'luna-maris',
        'Monkey Palace': 'monkey-palace',
        'Corrida maluca': 'corrida-maluca',
        'Publicidade': 'publicidade',
        'Ubongo': 'ubongo',
        'The Crew Mission Tiefsee': 'the-crew',
        'Roll Camera': 'roll-camera',
        'The white castle': 'white-castle',
        'Xia': 'xia',
        'X-men insurreição': 'x-men',
        'Chapolin': 'chapolin',
        'Senhor dos aneis duel': 'senhor-dos-aneis-duelo',
        'arkham Horror': 'arkham-horror',
        'Ascension Pokemon': 'ascension',
        'Lost Arnak': 'arnak',
        'UnMatched': 'unmatched',
        'Marvel Champions': 'marvel-champions',
        'The manhatan Project 2': 'manhattan-2',
        'Snorta': 'snorta',
        'CupHead': 'cuphead',
        'Food Chain': 'food-chain-magnate',
        'Kariba': 'kariba',
        'Splendor Pokemon': 'splendor-pokemon',
        'Gloomhaven Botoes': 'gloomhaven',
        'The elder Scroll': 'elder-scrolls',
        'Forest Shuffle': 'forest-shuffle',
        'Mansions of Madness': 'mansions',
        'As aventuras do ratinho': 'ratinho',
        'Santorini': 'santorini',
        'Zombicide 2ed': 'zombicide',
        'Trio': 'trio',
        'Pataquada': 'pataquada',
        'Scarface': 'scarface',
        'Enseada dos mercadores': 'enseada',
        'Wingspan Pokemon': 'wingspan',
        'Vandinha': 'wandinha',
        'Bus': 'bus',
        'Awkward Guest': 'awkward-guests',
        'MWAT': 'mwat',
        'Scout': 'scout',
        'The thing': 'the-thing',
        'On Mars': 'on-mars',
        'Rick and Morty': 'pickle-rick',
        'The witcher': 'witcher',
        'Final Girl': 'final-girl',
        // Os que já saíram: a partida antiga ainda pode ser editada.
        'Last Friday': 'last-friday',
        'alhambra': 'alhambra',
        'manhattan project': 'manhattan',
        'sushi go': 'sushi-go',
        'san villano': 'san-villano',
        'vale mercadores': 'vale-dos-mercadores',
        'Tale of Pirate': 'tale-of-pirates',
        'Boss monster': 'boss-monster',
        'Dead Men Tell': 'dead-men',
        'Fallout': 'fallout',
        'Valeria card game': 'valeria',
        'Elderith horror': 'eldritch',
        'fotossintese': 'fotossintese',
        'Tiny epic zombie': 'tiny-epic-zombies',
        'Hanabi': 'hanabi',
        'bandido': 'bandido',
        'white story': 'white-stories',
        'colheita de dados': 'colheita-de-dados',
        'Munchikin': 'munchkin',
        'Deception of Murder': 'deception',
        'Hellboy': 'hellboy',
        'Cosmos': 'cosmos',
        'Gran circo': 'gran-circo',
        'Paranaue + Sherlock': 'paranaue',
        // Não deu para saber que jogos são: caem na tabela geral.
        "Can't lose": null,
        'vela': null,
        'expansão senhor dos aneis': null,
      };
      expect(esperado, hasLength(82));
      expect({for (final n in esperado.keys) n: de(n)}, esperado);
    });

    test('nomes do catálogo e id do BGG', () {
      expect(de('As Ruínas Perdidas de Arnak: Líderes de Expedição'), 'arnak');
      expect(de('Pega em 6!: 25 Anos'), 'pega-em-6');
      expect(de('Qualquer nome', bgg: 133473), 'sushi-go');
      expect(de('Bus Tour', pt: 'Wingspan'), 'wingspan');
    });

    test('nome parecido não engana', () {
      expect(de('Unmatched Aventuras: Contos Fantásticos'), 'unmatched-aventuras');
      expect(de('Unmatched: The Witcher – Aço e Prata'), 'unmatched');
      expect(de('Bomb Busters'), isNull);
      expect(de('Splendor Duel'), isNull);
      expect(de('Fallout Shelter: The Board Game'), isNull);
      expect(de('Sushi Go Party!'), isNull);
      expect(de('Triomino'), isNull);
    });

    test('ids e apelidos não se repetem entre tabelas', () {
      final ids = [for (final t in tabelasDePontos) t.id];
      expect(ids.toSet(), hasLength(ids.length));
      final bgg = [for (final t in tabelasDePontos) ...t.bgg];
      expect(bgg.toSet(), hasLength(bgg.length));
      for (final t in tabelasDePontos) {
        final linhas = [for (final l in t.linhas) l.id];
        expect(linhas.toSet(), hasLength(linhas.length), reason: t.id);
      }
    });
  });

  group('maioria', () {
    test('soma os lugares empatados e divide para baixo', () {
      // Alhambra, 2ª pontuação das torres: 13 + 6 = 19, 9 para cada.
      const p = [13, 6];
      expect(premioDeMaioria([4, 4, 1], 0, p, Empate.somaEDivide), 9);
      expect(premioDeMaioria([4, 4, 1], 2, p, Empate.somaEDivide), 0);
      // Luna Maris: dois empatados em 2º levam 3 cada; o 4º, nada.
      expect(premioDeMaioria([9, 5, 5, 2], 1, [8, 5, 2], Empate.somaEDivide), 3);
      expect(premioDeMaioria([9, 5, 5, 2], 3, [8, 5, 2], Empate.somaEDivide), 0);
    });

    test('zero não concorre', () {
      expect(premioDeMaioria([3, 0], 1, [6, 3], Empate.somaEDivide), 0);
    });
  });

  group('contas dos manuais', () {
    test('Ubongo: 1 rubi, 1 safira, 3 esmeraldas e 3 âmbares = 16', () {
      expect(soma('ubongo', [
        {'rubi': 1, 'safira': 1, 'esmeralda': 3, 'ambar': 3},
      ]), [16]);
    });

    test('Luna Maris: o exemplo da Beatriz fecha em 116', () {
      final r = soma('luna-maris', [
        {
          'trilha': 80, 'estresse': 8, 'cientistas': 3, 'variedade': 4,
          'nutricao': 23, 'co2': 5, 'pedidos': 4, 'recursos': 5, 'lixo': 2, //
        },
        {'variedade': 5, 'nutricao': 10, 'pedidos': 1},
      ]);
      expect(r.first, 116);
    });

    test('Sushi Go: rolls, conjuntos e pudim', () {
      final r = ResultadoTabela.calcular(tabelaPorId('sushi-go')!, [
        {'1#maki': 5, '1#tempura': 3, '1#guioza': 7, 'pudim': 3},
        {'1#maki': 5, '1#sashimi': 6, '2#wlula': 1, 'pudim': 1},
        {'1#maki': 2, '3#sashimi': 2, 'pudim': 1},
      ]);
      // Empate no 1º de rolls: 3 cada, e ninguém leva o 2º lugar.
      expect(r.celula(0, '1#maki'), 3);
      expect(r.celula(2, '1#maki'), 0);
      expect(r.totais, [3 + 5 + 15 + 6, 3 + 20 + 9 - 3, 0 - 3]);
      expect(r.lideres, {0, 1});
    });

    test('Sushi Go: em 2 jogadores ninguém perde por pudim', () {
      expect(soma('sushi-go', [{'pudim': 2}, {'pudim': 0}]), [6, 0]);
      expect(soma('sushi-go', [{'pudim': 2}, {'pudim': 2}, {'pudim': 2}]), [0, 0, 0]);
    });

    test('Startups: D tem 3 ações e recebe das de A e B', () {
      expect(soma('startups', [
        {'fichas': 5, 'e5': 2},
        {'fichas': 5, 'e5': 1},
        {'fichas': 5},
        {'fichas': 5, 'e5': 3},
      ]), [3, 4, 5, 14]);
      // Empate na ponta: ninguém paga.
      expect(soma('startups', [
        {'e6': 2}, {'e6': 2}, {'e6': 1}, {'e6': 1}, //
      ]), [0, 0, 0, 0]);
    });

    test('Alhambra: pavilhões na 3ª pontuação valem 16, 8 e 1', () {
      expect(soma('alhambra', [
        {'3#pavilhao': 4}, {'3#pavilhao': 2}, {'3#pavilhao': 1}, //
      ]), [16, 8, 1]);
      expect(soma('alhambra', [
        {'1#torre': 4}, {'1#torre': 2}, //
      ]), [6, 0]);
    });

    test('The White Castle: sobras e guerreiros', () {
      final r = ResultadoTabela.calcular(tabelaPorId('white-castle')!, [
        {
          'moedas': 9, 'comida': 2, 'ferro': 3, 'perola': 7, 'portao': 1,
          'andar1': 1, 'andar3': 1, 'guerreiros': 4, //
        },
      ]);
      expect(r.totais, [1 + 0 + 1 + 2 + 1 + 3 + 10 + 4 * 2]);
    });

    test('Esdras e Neemias: tudo vira prata', () {
      // 3 + 2x3 + 2x2 + 1 = 14 pratas.
      const sobras = {'prata': 3, 'ouro': 2, 'recursos': 2, 'cinzas': 1};
      expect(soma('esdras-e-neemias', [sobras]), [2]);
      expect(soma('esdras-e-neemias', [{...sobras, 'troca3': 1}]), [4]);
    });

    test('Manhattan Project 2: Nikita 12, Margaret e Mao 4, Ronald 0', () {
      final r = ResultadoTabela.calcular(tabelaPorId('manhattan-2')!, [
        {'icbm': 12}, {'icbm': 4}, {'icbm': 4}, {'icbm': 0}, //
      ]);
      expect(r.totais, [19, 8, 8, 0]);
    });

    test('Enseada: ícone vezes salão, corrupção tira', () {
      expect(soma('enseada', [
        {'ouro': 50, 'sbardos': 6, 'covil': 5, 'ibardos': 2, 'corrupcao': 3},
      ]), [50 + 12 - 15]);
    });

    test('Colheita de Dados: legume vezes o preço', () {
      expect(soma('colheita-de-dados', [
        {'vtomate': 4, 'tomate': 5, 'fitas': 2, 'porco': 7},
      ]), [37]);
    });

    test('Sherlock: 95 pontos com 2 pistas a mais = 85', () {
      expect(soma('sherlock', [{'respostas': 95, 'pistas': 8, 'holmes': 6}]), [85]);
    });

    test('Hanabi: 5 + 3 + 4 + 4 + 1 + 3 = 20', () {
      expect(soma('hanabi', [
        {'vermelho': 5, 'amarelo': 3, 'verde': 4, 'azul': 4, 'branco': 1, 'multicor': 3},
      ]), [20]);
    });

    test('No Thanks e Pega em 6: ganha quem tem menos', () {
      final t = ResultadoTabela.calcular(tabelaPorId('no-thanks')!, [
        {'cartas': 40, 'fichas': 5}, {'cartas': 30, 'fichas': 2}, //
      ]);
      expect(t.totais, [35, 28]);
      expect(t.lideres, {1});
      expect(soma('pega-em-6', [
        {'1#b1': 2, '1#b7': 1, '2#b5': 1},
      ], rodadas: 2), [14]);
    });

    test('Gran Circo: o 1º espetáculo do Max fecha em 19', () {
      // 10 estrelas, 2 duetos, som (3) + panfletos (2), melhoria 1, 2 barracas.
      expect(soma('gran-circo', [
        {'1#estrelas': 10, '1#duetos': 2, '1#propaganda': 5, '1#melhorias': 1, '1#barracas': 2},
      ]), [19]);
    });
  });

  group('Forest Shuffle (exemplos do apêndice)', () {
    int pts(Map<String, int> m) => soma('forest-shuffle', [m]).single;
    const oito = {
      'tilia': 1, 'carvalho': 2, 'abeto': 1, 'betula': 1, //
      'faia': 1, 'castanheira': 1, 'douglas': 1, 'platano': 1,
    };

    test('árvores', () {
      expect(pts({'faia': 3}), 0);
      expect(pts({'faia': 3, 'abfaia': 1}), 15);
      expect(pts({'castanheira': 2, 'abcastanheira': 2}), 16);
      expect(pts({'castanheira': 9}), 49);
      expect(pts({'platano': 2, 'douglas': 7, 'mudas': 1}), 20 + 35);
      // Tília 3, carvalho 20, bétula 1, castanheira 1, douglas 5, plátano 9.
      expect(pts(oito), 39);
      expect(pts({...oito, 'abeto': 0}), 39 - 20 - 1);
      expect(pts({...oito, 'morango': 2}), 39 + 20);
    });

    test('tílias: a abelha ajuda a ter mais, mas não pontua', () {
      expect(soma('forest-shuffle', [
        {'tilia': 3}, {'tilia': 2}, {'tilia': 2, 'abtilia': 2}, //
      ]), [3, 2, 6]);
    });

    test('pica-pau pontua com empate em árvores', () {
      expect(soma('forest-shuffle', [
        {'picapau': 2, 'mudas': 10}, {'mudas': 9}, {'mudas': 10, 'picapau': 1}, {'mudas': 10}, //
      ]), [20, 0, 10, 0]);
    });

    test('borboletas: 5 em 2 conjuntos = 9', () {
      expect(pts({'antiope': 2, 'pavao': 2, 'imperador': 1}), 9);
    });

    test('bichos que contam outros', () {
      expect(pts({'smorcegos': 4, 'morcegos3': 1}), 20);
      expect(pts({'smorcegos': 4}), 0);
      expect(pts({'fuinha': 2, 'completas': 3}), 30);
      expect(pts({'lebre': 5}), 25);
      expect(pts({'raposa': 2, 'lebre': 3}), 12 + 9);
      expect(pts({'lince': 3, 'corca': 1}), 30);
      expect(pts({'lince': 3}), 0);
      expect(pts({'javali': 2, 'filhote': 1}), 21);
      expect(pts({'veado': 2, 'mudas': 7, 'splantas': 4}), 22);
      expect(pts({'gamo': 2, 'scascos': 4}), 24);
      expect(pts({'lobo': 2, 'scervos': 3}), 30);
      expect(pts({'acor': 2, 'saves': 4}), 24);
      expect(pts({'amora': 2, 'splantas': 4}), 16);
      expect(pts({'samambaia': 2, 'sanfibios': 3}), 36);
      expect(pts({'formiga': 2, 'embaixo': 7}), 28);
      expect(pts({'besouro': 2, 'spatas': 7}), 14);
      expect(pts({'perereca': 2, 'mosquito': 2}), 20);
      expect(pts({'musgo': 2, 'mudas': 10}), 20);
      expect(pts({'musgo': 2, 'mudas': 9}), 0);
      expect(pts({'vagalume': 3, 'salamandra': 3}), 40);
    });
  });

  group('guardar o preenchimento', () {
    test('vai e volta em texto', () {
      const d = DetalhesDaTabela(
        tabelaId: 'sushi-go',
        rodadas: 3,
        comoVenceu: 'x',
        valores: {'1#maki': 4, 'pudim': 0},
      );
      final v = DetalhesDaTabela.deTexto(d.paraTexto())!;
      expect(v.tabelaId, 'sushi-go');
      expect(v.rodadas, 3);
      expect(v.comoVenceu, 'x');
      expect(v.valores, {'1#maki': 4, 'pudim': 0});
    });

    test('texto estragado vira nulo, sem derrubar a tela', () {
      expect(DetalhesDaTabela.deTexto(null), isNull);
      expect(DetalhesDaTabela.deTexto('{'), isNull);
      expect(DetalhesDaTabela.deTexto('{"t":1}'), isNull);
    });
  });
}
