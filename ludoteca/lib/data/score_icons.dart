/// As formas das peças de verdade.
enum Forma {
  carta,
  azulejo,
  hexagono,
  cubo,
  disco,
  gema,
  casa,
  cidade,
  meeple,
  vagao,
  ovo,
  estrela,
  pilha,
}

/// Como desenhar o ícone de uma linha: a forma e a cor da peça no jogo.
///
/// É desenho nosso. A arte original das cartas é das editoras e não entra no
/// app; quem quiser o ícone idêntico troca pela foto da própria peça.
class Peca {
  const Peca(this.forma, this.cor, {this.emoji = true, this.cores = const []});

  final Forma forma;
  final int cor;

  /// Se o emoji da linha vai desenhado sobre a peça.
  final bool emoji;

  /// Só na [Forma.pilha]: de baixo para cima.
  final List<int> cores;
}

const _vermelho = 0xFFC62828, _azul = 0xFF1565C0, _verde = 0xFF2E7D32;
const _amarelo = 0xFFF9C22E, _laranja = 0xFFEF6C00, _roxo = 0xFF6A1B9A;
const _branco = 0xFFF5F2EA, _preto = 0xFF2B2B2B, _marrom = 0xFF795548;
const _cinza = 0xFF8D9399, _rosa = 0xFFF48FB1, _claro = 0xFFEFE6D2;
const _verdeClaro = 0xFF9CCC65, _azulClaro = 0xFF81C7E8, _lilas = 0xFFB39DDB;

const _carta = Peca(Forma.carta, _claro);
const _quadro = Peca(Forma.azulejo, _claro);

/// Peça de cada linha, por tabela. `*` vale para as que não estão listadas.
const _pecas = <String, Map<String, Peca>>{
  'no-thanks': {'cartas': _carta, 'fichas': Peca(Forma.disco, _vermelho, emoji: false)},
  'pega-em-6': {
    'b1': Peca(Forma.carta, _branco), 'b2': Peca(Forma.carta, _azulClaro), 'b3': Peca(Forma.carta, _amarelo), //
    'b5': Peca(Forma.carta, _vermelho), 'b7': Peca(Forma.carta, _roxo),
  },
  'ubongo': {
    'rubi': Peca(Forma.gema, _vermelho, emoji: false), 'safira': Peca(Forma.gema, _azul, emoji: false), //
    'esmeralda': Peca(Forma.gema, _verde, emoji: false), 'ambar': Peca(Forma.gema, 0xFFB5651D, emoji: false),
  },
  'esdras-e-neemias': {
    'ouro': Peca(Forma.cubo, _amarelo, emoji: false), 'recursos': Peca(Forma.cubo, _marrom, emoji: false), //
    'cinzas': Peca(Forma.cubo, _preto, emoji: false), 'desenv': _quadro, 'pergaminhos': _quadro, 'muros': _carta,
  },
  'ascension': {
    'f1': Peca(Forma.gema, _branco, emoji: false), 'f5': Peca(Forma.gema, _vermelho, emoji: false), 'cartas': _carta, //
  },
  'arnak': {'cartas': _carta, 'medo': Peca(Forma.carta, _cinza), 'fichamedo': Peca(Forma.azulejo, _cinza), 'templo': _quadro, 'guardioes': _quadro},
  'monkey-palace': {'cartas': _carta, 'bonus': _carta, 'macaco': _carta, 'borboleta': _carta, 'sapo': _carta},
  'kariba': {'cartas': _carta},
  'splendor-pokemon': {'*': _carta},
  'pataquada': {'*': _carta},
  'scout': {'ganhas': _carta, 'mao': _carta, 'fichas': Peca(Forma.disco, _amarelo)},
  'wingspan': {
    'aves': _carta, 'bonus': _carta, 'embaixo': _carta, 'ovos': Peca(Forma.ovo, _azulClaro, emoji: false), //
  },
  'bus': {'passageiros': Peca(Forma.meeple, _branco, emoji: false)},
  'sushi-go': {
    'maki': Peca(Forma.carta, 0xFFE57373), 'tempura': Peca(Forma.carta, _lilas), 'sashimi': Peca(Forma.carta, _verdeClaro), //
    'guioza': Peca(Forma.carta, _azulClaro), 'lula': Peca(Forma.carta, _amarelo), 'salmao': Peca(Forma.carta, _amarelo),
    'ovo': Peca(Forma.carta, _amarelo), 'wlula': Peca(Forma.carta, _amarelo), 'wsalmao': Peca(Forma.carta, _amarelo),
    'wovo': Peca(Forma.carta, _amarelo), 'pudim': Peca(Forma.carta, _rosa),
  },
  'sushi-go-party': {
    'maki': Peca(Forma.carta, 0xFFE57373), 'temaki': Peca(Forma.carta, 0xFFE57373), 'uramaki': Peca(Forma.carta, 0xFFE57373), //
    'tempura': Peca(Forma.carta, _lilas), 'sashimi': Peca(Forma.carta, _verdeClaro), 'guioza': Peca(Forma.carta, _azulClaro),
    'lula': Peca(Forma.carta, _amarelo), 'salmao': Peca(Forma.carta, _amarelo), 'ovo': Peca(Forma.carta, _amarelo),
    'pudim': Peca(Forma.carta, _rosa), '*': _carta,
  },
  'alhambra': {
    'pavilhao': Peca(Forma.azulejo, _azul, emoji: false), 'serralho': Peca(Forma.azulejo, _vermelho, emoji: false), //
    'arcada': Peca(Forma.azulejo, _marrom, emoji: false), 'camara': Peca(Forma.azulejo, _branco, emoji: false),
    'jardim': Peca(Forma.azulejo, _verde, emoji: false), 'torre': Peca(Forma.azulejo, _roxo, emoji: false),
  },
  'hanabi': {
    'vermelho': Peca(Forma.carta, _vermelho, emoji: false), 'amarelo': Peca(Forma.carta, _amarelo, emoji: false), //
    'verde': Peca(Forma.carta, _verde, emoji: false), 'azul': Peca(Forma.carta, _azul, emoji: false),
    'branco': Peca(Forma.carta, _branco, emoji: false), 'multicor': _carta,
  },
  'forest-shuffle': {
    'smorcegos': _quadro, 'morcegos3': _quadro, 'splantas': _quadro, 'saves': _quadro, 'sborboletas': _quadro, //
    'sinsetos': _quadro, 'sanfibios': _quadro, 'spatas': _quadro, 'scervos': _quadro, 'scascos': _quadro,
    'conjuntos': _quadro, 'outras': _quadro, '*': _carta,
  },
  'catan': {
    'aldeias': Peca(Forma.casa, _laranja, emoji: false), 'cidades': Peca(Forma.cidade, _laranja, emoji: false), //
    'estrada': _carta, 'exercito': _carta, 'cartas': _carta,
  },
  'carcassonne': {
    'estradas': Peca(Forma.azulejo, _verdeClaro), 'cidades': Peca(Forma.azulejo, 0xFFD9A66B), //
    'mosteiros': Peca(Forma.azulejo, _verdeClaro), 'campos': Peca(Forma.meeple, _azul, emoji: false),
  },
  'ticket-to-ride': {
    'r1': Peca(Forma.vagao, _azul, emoji: false), 'r2': Peca(Forma.vagao, _azul, emoji: false), 'r3': Peca(Forma.vagao, _azul, emoji: false), //
    'r4': Peca(Forma.vagao, _azul, emoji: false), 'r5': Peca(Forma.vagao, _azul, emoji: false), 'r6': Peca(Forma.vagao, _azul, emoji: false),
    'completos': _carta, 'perdidos': _carta, 'maior': _carta,
  },
  'ticket-to-ride-europa': {
    'r1': Peca(Forma.vagao, _vermelho, emoji: false), 'r2': Peca(Forma.vagao, _vermelho, emoji: false), //
    'r3': Peca(Forma.vagao, _vermelho, emoji: false), 'r4': Peca(Forma.vagao, _vermelho, emoji: false),
    'r6': Peca(Forma.vagao, _vermelho, emoji: false), 'r8': Peca(Forma.vagao, _vermelho, emoji: false),
    'completos': _carta, 'perdidos': _carta, 'maior': _carta, 'estacoes': Peca(Forma.casa, _vermelho, emoji: false),
  },
  '7-wonders': {
    'azuis': Peca(Forma.carta, _azul, emoji: false), 'amarelas': Peca(Forma.carta, _amarelo, emoji: false), //
    'roxas': Peca(Forma.carta, _roxo, emoji: false), 'compasso': Peca(Forma.carta, _verde),
    'engrenagem': Peca(Forma.carta, _verde), 'tabua': Peca(Forma.carta, _verde),
  },
  '7-wonders-duel': {
    'azuis': Peca(Forma.carta, _azul, emoji: false), 'verdes': Peca(Forma.carta, _verde, emoji: false), //
    'amarelas': Peca(Forma.carta, _amarelo, emoji: false), 'roxas': Peca(Forma.carta, _roxo, emoji: false),
    'progresso': Peca(Forma.disco, _verde), 'maravilhas': _carta,
  },
  'splendor': {'nobres': _quadro, '*': Peca(Forma.carta, _claro)},
  'azul': {
    'linhas': Peca(Forma.azulejo, _azul), 'colunas': Peca(Forma.azulejo, _azul), 'cores': Peca(Forma.azulejo, _azulClaro), //
  },
  'azul-pavilhao': {
    'vermelha': Peca(Forma.estrela, _vermelho, emoji: false), 'azul': Peca(Forma.estrela, _azul, emoji: false), //
    'amarela': Peca(Forma.estrela, _amarelo, emoji: false), 'laranja': Peca(Forma.estrela, _laranja, emoji: false),
    'verde': Peca(Forma.estrela, _verde, emoji: false), 'roxa': Peca(Forma.estrela, _roxo, emoji: false),
  },
  'cascadia': {
    'urso': Peca(Forma.disco, 0xFFBCAAA4), 'alce': Peca(Forma.disco, 0xFFD7CCC8), 'salmao': Peca(Forma.disco, 0xFFF4A79D), //
    'gaviao': Peca(Forma.disco, _azulClaro), 'raposa': Peca(Forma.disco, 0xFFFFB74D),
    'montanha': Peca(Forma.hexagono, _cinza), 'floresta': Peca(Forma.hexagono, _verde), 'pradaria': Peca(Forma.hexagono, _amarelo),
    'pantano': Peca(Forma.hexagono, _verdeClaro), 'rio': Peca(Forma.hexagono, _azul),
  },
  'harmonies': {
    'a1': Peca(Forma.pilha, 0, cores: [_verde]), 'a2': Peca(Forma.pilha, 0, cores: [_marrom, _verde]), //
    'a3': Peca(Forma.pilha, 0, cores: [_marrom, _marrom, _verde]), 'm1': Peca(Forma.pilha, 0, cores: [_cinza]),
    'm2': Peca(Forma.pilha, 0, cores: [_cinza, _cinza]), 'm3': Peca(Forma.pilha, 0, cores: [_cinza, _cinza, _cinza]),
    'campos': Peca(Forma.pilha, 0, cores: [_amarelo]), 'predios': Peca(Forma.pilha, 0, cores: [_cinza, _vermelho]),
    'rio': Peca(Forma.pilha, 0, cores: [_azul]), 'animais': _carta, 'espirito': _carta,
  },
  'kingdomino': {
    'trigo': Peca(Forma.azulejo, _amarelo), 'floresta': Peca(Forma.azulejo, _verde), 'lago': Peca(Forma.azulejo, _azul), //
    'campo': Peca(Forma.azulejo, _verdeClaro), 'pantano': Peca(Forma.azulejo, 0xFFA1887F), 'mina': Peca(Forma.azulejo, _preto),
  },
  'terraforming-mars': {
    'verdes': Peca(Forma.hexagono, _verde), 'cidades': Peca(Forma.hexagono, _cinza), 'cartas': _carta, //
  },
  'agricola': {
    'campos': Peca(Forma.azulejo, _marrom, emoji: false), 'graos': Peca(Forma.disco, _amarelo, emoji: false), //
    'legumes': Peca(Forma.disco, _laranja, emoji: false), 'barro': Peca(Forma.azulejo, 0xFFBF6B4A, emoji: false),
    'pedra': Peca(Forma.azulejo, _cinza, emoji: false), 'cartas': _carta, 'bonus': _carta, 'mendigo': _carta,
  },
  'five-tribes': {
    'vizires': Peca(Forma.meeple, _amarelo, emoji: false), 'ancioes': Peca(Forma.meeple, _branco, emoji: false), //
    'djinns': _carta, 'pecas': _quadro, 'serie1': _carta, 'serie2': _carta, 'serie3': _carta,
  },
  'lost-cities': {
    's1': Peca(Forma.carta, _amarelo, emoji: false), 'q1': Peca(Forma.carta, _amarelo, emoji: false), 'a1': Peca(Forma.carta, _amarelo), //
    's2': Peca(Forma.carta, _azul, emoji: false), 'q2': Peca(Forma.carta, _azul, emoji: false), 'a2': Peca(Forma.carta, _azul),
    's3': Peca(Forma.carta, _branco, emoji: false), 'q3': Peca(Forma.carta, _branco, emoji: false), 'a3': Peca(Forma.carta, _branco),
    's4': Peca(Forma.carta, _verde, emoji: false), 'q4': Peca(Forma.carta, _verde, emoji: false), 'a4': Peca(Forma.carta, _verde),
    's5': Peca(Forma.carta, _vermelho, emoji: false), 'q5': Peca(Forma.carta, _vermelho, emoji: false), 'a5': Peca(Forma.carta, _vermelho),
  },
  'dominion': {
    'propriedades': Peca(Forma.carta, _verdeClaro), 'ducados': Peca(Forma.carta, _verdeClaro), 'provincias': Peca(Forma.carta, _verdeClaro), //
    'colonias': Peca(Forma.carta, _verdeClaro), 'jardins': Peca(Forma.carta, _verdeClaro), 'maldicoes': Peca(Forma.carta, _roxo),
  },
  'tiny-towns': {
    'casas': Peca(Forma.casa, _azul, emoji: false), 'capela': Peca(Forma.casa, _laranja, emoji: false), //
    'taverna': Peca(Forma.casa, _verde, emoji: false), 'padaria': Peca(Forma.casa, _amarelo, emoji: false),
    'poco': Peca(Forma.casa, _cinza, emoji: false), 'fabrica': Peca(Forma.casa, _preto, emoji: false),
    'monumento': Peca(Forma.casa, _rosa, emoji: false),
  },
  'stone-age': {'verdes1': Peca(Forma.carta, _verdeClaro), 'verdes2': Peca(Forma.carta, _verdeClaro), 'cabanas': _quadro, 'agricultores': _carta, 'artesaos': _carta, 'construtores': _carta, 'xamas': _carta},
  'lorenzo': {
    'territorios': Peca(Forma.carta, _verde, emoji: false), 'personagens': Peca(Forma.carta, _azul, emoji: false), //
    'empreendimentos': Peca(Forma.carta, _roxo, emoji: false),
  },
  'concordia': {'jupiter': _carta, 'saturno': _carta, 'mercurio': _carta, 'marte': _carta, 'minerva': _carta, 'vesta': _carta, 'concordia': _carta, 'casasj': Peca(Forma.casa, _azul, emoji: false), 'colonos': Peca(Forma.meeple, _azul, emoji: false)},
  'calico': {'metas': Peca(Forma.hexagono, _claro), 'gatos': Peca(Forma.disco, _claro), 'botoes': Peca(Forma.disco, _azulClaro)},
  'suburbia': {'metas': _quadro},
  'ra': {'*': _quadro},
  'everdell': {'cartas': _carta, 'roxas': Peca(Forma.carta, _lilas)},
  'wyrmspan': {'dragoes': _carta, 'embaixo': _carta, 'ovos': Peca(Forma.ovo, _lilas, emoji: false)},
  'century': {'cartas': _carta},
  'faraway': {'*': _carta},
  'castle-combo': {'chaves': Peca(Forma.disco, _amarelo), '*': _carta},
  'fantasy-realms': {'*': _carta},
  'point-salad': {'*': _carta},
  'xerife': {'macas': _carta, 'queijos': _carta, 'paes': _carta, 'galinhas': _carta, 'contrabando': Peca(Forma.carta, 0xFFE57373)},
  'rummikub': {'sobrou': Peca(Forma.azulejo, _branco)},
  'skyjo': {'soma': _carta},
  'cabo': {'soma': _carta},
  'flip-7': {'*': _carta},
  'qwirkle': {'pontos': Peca(Forma.azulejo, _preto)},
};

Peca? pecaDaLinha(String tabela, String linha) {
  final daTabela = _pecas[tabela];
  return daTabela?[linha] ?? daTabela?['*'];
}

/// Para o teste conferir se toda peça aponta para uma linha que existe.
Map<String, Set<String>> get pecasCadastradas =>
    {for (final e in _pecas.entries) e.key: e.value.keys.toSet()};
