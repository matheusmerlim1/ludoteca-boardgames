import '../models/game.dart';
import '../models/score_table.dart';
import '../utils/format.dart';
import 'score_tables_catalogo.dart';

// As regras de pontuação dos jogos da coleção.
//
// Cada tabela foi escrita a partir do manual do jogo. As que não puderam ser
// conferidas têm `aviso`, que aparece na tela: melhor dizer "confira" do que
// somar errado com cara de certo.
//
// Para acrescentar um jogo: uma `TabelaPontos` aqui e um caso em
// `test/score_tables_test.dart`.

/// Serve a qualquer jogo sem tabela própria: soma ponto por rodada.
const tabelaGeral = TabelaPontos(
  id: 'geral',
  nome: 'Tabela geral',
  icone: '🎲',
  regra: 'Anote os pontos de cada rodada; quem somar mais ganha.',
  rodadasLivres: true,
  linhas: [
    LinhaPontos('pontos', '⭐', 'Pontos'),
    LinhaPontos('bonus', '➕', 'Bônus'),
    LinhaPontos('perdidos', '➖', 'Pontos perdidos', vale: -1),
  ],
);

/// A mesma, para jogo em que ganha quem fizer menos.
const tabelaGeralMenor = TabelaPontos(
  id: 'geral-menor',
  nome: 'Tabela geral (menos pontos ganha)',
  icone: '🎲',
  regra: 'Anote os pontos de cada rodada; quem somar menos ganha.',
  rodadasLivres: true,
  menorVence: true,
  linhas: [LinhaPontos('pontos', '⭐', 'Pontos')],
);

const _coopPadrao = 'Cooperativo: a mesa ganha ou perde junta.';

/// Todas as tabelas, em ordem alfabética pelo nome.
final List<TabelaPontos> tabelasDePontos = [
  ..._porPontos,
  _startups,
  _forestShuffle,
  _alhambra,
  ..._diretas,
  ..._cooperativos,
  ...tabelasDoCatalogo,
]..sort((a, b) => normalizaNome(a.nome).compareTo(normalizaNome(b.nome)));

TabelaPontos? tabelaPorId(String? id) {
  if (id == tabelaGeral.id) return tabelaGeral;
  if (id == tabelaGeralMenor.id) return tabelaGeralMenor;
  for (final t in tabelasDePontos) {
    if (t.id == id) return t;
  }
  return null;
}

/// A tabela de um jogo da coleção, ou nulo se ele não tem uma.
///
/// Primeiro o id do BoardGameGeek, que não erra. Depois o nome, porque jogo
/// vindo da planilha não tem id e está escrito do jeito de quem digitou
/// ("Senhor dos aneis duel"). Entre dois apelidos que servem, vale o mais
/// comprido: "Unmatched Aventuras" não pode cair no Unmatched comum.
TabelaPontos? tabelaDoJogo(Game jogo) {
  final bgg = jogo.bggId;
  if (bgg != null) {
    for (final t in tabelasDePontos) {
      if (t.bgg.contains(bgg)) return t;
    }
  }

  TabelaPontos? melhor;
  var tamanho = 0;
  for (final bruto in [jogo.namePt, jogo.name]) {
    if (bruto == null) continue;
    final nome = normalizaNome(bruto);
    if (nome.isEmpty) continue;
    for (final t in tabelasDePontos) {
      for (final apelido in [normalizaNome(t.nome), ...t.nomes]) {
        final prefixo = apelido.endsWith('*');
        final a = prefixo ? apelido.substring(0, apelido.length - 1) : apelido;
        final serve = nome == a || (prefixo && nome.startsWith('$a '));
        if (serve && a.length > tamanho) {
          melhor = t;
          tamanho = a.length;
        }
      }
    }
  }
  return melhor;
}

// --------------------------------------------------------------- por pontos

const _porPontos = <TabelaPontos>[
  TabelaPontos(
    id: 'no-thanks',
    nome: 'No Thanks!',
    icone: '🙅',
    nomes: ['no thanks'],
    bgg: [12942],
    regra: 'Ganha quem tiver MENOS pontos.',
    menorVence: true,
    linhas: [
      LinhaPontos('cartas', '🃏', 'Soma das cartas',
          dica: 'Em cartas seguidas (ex.: 24, 25, 26) só a menor conta: 24.'),
      LinhaPontos('fichas', '🔴', 'Fichas que sobraram', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'pega-em-6',
    nome: 'Pega em 6!',
    icone: '🐂',
    nomes: ['pega 6*', 'pega em 6*', '6 nimmt*', 'take 5'],
    bgg: [268586, 432],
    regra: 'Ganha quem tiver MENOS bois quando alguém chegar a 66.',
    menorVence: true,
    rodadasLivres: true,
    linhas: [
      LinhaPontos('b1', '🐂', 'Cartas de 1 boi'),
      LinhaPontos('b2', '🐂', 'Cartas de 2 bois',
          vale: 2, dica: 'As que terminam em 5.'),
      LinhaPontos('b3', '🐂', 'Cartas de 3 bois',
          vale: 3, dica: 'As dezenas: 10, 20, 30...'),
      LinhaPontos('b5', '🐂', 'Cartas de 5 bois',
          vale: 5, dica: 'As repetidas: 11, 22, 33...'),
      LinhaPontos('b7', '🐂', 'A carta 55', vale: 7, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'esdras-e-neemias',
    nome: 'Esdras e Neemias',
    icone: '🕍',
    nomes: ['esdras nemeas', 'esdras neemias', 'ezra and nehemiah'],
    bgg: [386368],
    regra: 'Mais pontos de vitória depois do 3º sábado.',
    desempate: 'Empate: quem estiver mais à frente na trilha do altar.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos já na trilha', secao: 'Tabuleiro'),
      LinhaPontos('desenv', '🧱', 'Peças de desenvolvimento', vale: 2),
      LinhaPontos('altar', '🔥', 'Líder do altar', vale: 3, simNao: true),
      LinhaPontos('muros', '🏰', 'Muros e portões',
          dica: 'Some os pontos impressos em cada um.'),
      LinhaPontos('escribas', '✍️', 'Escribas',
          dica: 'Some o valor da fileira de cada escriba.'),
      LinhaPontos('pergaminhos', '📜', 'Pergaminhos da fileira de cima',
          dica:
              'Some o que cada pergaminho pede. O que melhora a troca de prata '
              'fica na última linha, não aqui.'),
      LinhaPontos('prata', '🪙', 'Prata',
          vale: 0, secao: 'O que sobrou vira prata'),
      LinhaPontos('ouro', '🟡', 'Ouro (3 pratas)', vale: 0),
      LinhaPontos('recursos', '🪵', 'Pedra, madeira e comida (2 pratas)',
          vale: 0),
      LinhaPontos('cinzas', '⚫', 'Cinzas (1 prata)', vale: 0),
      LinhaPontos('troca3', '📜', 'Pergaminho: 1 ponto a cada 3 pratas',
          vale: 0, simNao: true),
      LinhaPontos('totalprata', '🧮', 'Pontos da prata',
          automatica: true,
          formula: _prataDeEsdras,
          dica: '1 ponto a cada 5 pratas.'),
    ],
  ),
  TabelaPontos(
    id: 'luna-maris',
    nome: 'Luna Maris',
    icone: '🌙',
    nomes: ['luna maris'],
    bgg: [319392],
    regra: 'Mais pontos depois da 5ª rodada.',
    desempate: 'Empate: mais pedidos cumpridos; depois, melhor posição no CO2.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos já na trilha'),
      LinhaPontos('estresse', '😰', 'Nível do marcador de estresse',
          degraus: [0, 0, 0, 0, 0, 0, 0, 2, 5],
          dica: 'Nível 8 = 5 pontos; nível 7 = 2.'),
      LinhaPontos('cientistas', '🧑‍🔬', 'Cientistas de nível 2', vale: 2),
      LinhaPontos('variedade', '🥕', 'Comidas de nomes diferentes',
          premios: [8, 5, 2]),
      LinhaPontos('nutricao', '🍽️', 'Valor nutritivo somado',
          premios: [8, 5, 2]),
      LinhaPontos('co2', '💨', 'Pontos da trilha de CO2',
          dica: 'De -5 a +8, conforme a posição.'),
      LinhaPontos('pedidos', '📦', 'Pedidos cumpridos',
          degraus: [-5, 0, 3, 5, 8]),
      LinhaPontos('recursos', '💧', 'Recursos guardados',
          cada: 2,
          dica: 'Energia, ferro, titânio, água e hélio. Oxigênio não conta.'),
      LinhaPontos('lixo', '🗑️', 'Cubos de lixo',
          formula: _lixoLunaMaris,
          dica: 'O 1º tira 1 ponto; cada um dos outros tira 2.'),
    ],
  ),
  TabelaPontos(
    id: 'monkey-palace',
    nome: 'Monkey Palace',
    icone: '🐒',
    nomes: ['monkey palace'],
    bgg: [412911],
    regra: 'Mais pontos de banana.',
    desempate: 'Empate: ganha quem está com o troféu do macaco.',
    linhas: [
      LinhaPontos('cartas', '🍌', 'Bananas nas cartas de macaco'),
      LinhaPontos('bonus', '🎁', 'Bananas nas cartas de bônus'),
      LinhaPontos('macaco', '🐒', 'Troféu do macaco', vale: 2, simNao: true),
      LinhaPontos('borboleta', '🦋', 'Troféu da borboleta',
          vale: 2, simNao: true),
      LinhaPontos('sapo', '🐸', 'Troféu do sapo', vale: -3, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'publicidade',
    nome: 'PubliCidade',
    icone: '📰',
    nomes: ['publicidade'],
    bgg: [331831],
    regra: 'Mais pontos de reconhecimento depois de 6 meses.',
    aviso:
        'Não achei o manual deste jogo na internet. Os itens vêm da descrição '
        'da editora: some os pontos de cada um e confira com o seu manual.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Reconhecimento já na trilha'),
      LinhaPontos('campanhas', '📢', 'Campanhas'),
      LinhaPontos('eventos', '🎪', 'Eventos'),
      LinhaPontos('filiais', '🏢', 'Filiais'),
      LinhaPontos('clientes', '🤝', 'Clientes fiéis'),
      LinhaPontos('outros', '➕', 'Outros pontos'),
    ],
  ),
  TabelaPontos(
    id: 'ubongo',
    nome: 'Ubongo',
    icone: '💎',
    nomes: ['ubongo*'],
    bgg: [16986, 46396, 31479, 118553, 396252],
    regra: 'Mais pontos em pedras depois de 9 rodadas.',
    desempate: 'Empate: mais um quebra-cabeça só entre os empatados.',
    linhas: [
      LinhaPontos('rubi', '🔴', 'Rubis (vermelhas)', vale: 4),
      LinhaPontos('safira', '🔵', 'Safiras (azuis)', vale: 3),
      LinhaPontos('esmeralda', '🟢', 'Esmeraldas (verdes)', vale: 2),
      LinhaPontos('ambar', '🟤', 'Âmbares (marrons)'),
    ],
  ),
  TabelaPontos(
    id: 'white-castle',
    nome: 'The White Castle',
    icone: '🏯',
    nomes: ['the white castle', 'white castle'],
    bgg: [371942],
    regra: 'Mais pontos de clã depois da 3ª rodada.',
    desempate: 'Empate: quem está na frente na ordem de turno.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos já na trilha'),
      LinhaPontos('moedas', '🪙', 'Moedas + selos do daimyo',
          cada: 5, secao: 'O que sobrou'),
      LinhaPontos('comida', '🍚', 'Comida', degraus: _sobraWhiteCastle),
      LinhaPontos('ferro', '⚙️', 'Ferro', degraus: _sobraWhiteCastle),
      LinhaPontos('perola', '🐚', 'Madrepérola', degraus: _sobraWhiteCastle),
      LinhaPontos('tempo', '⏳', 'Pontos da passagem do tempo',
          secao: 'Tabuleiro',
          dica:
              '2ª estação: 3 pontos. 3ª: 6. Na 4ª, o número da casa (10 a 15).'),
      LinhaPontos('jardineiros', '🌸', 'Jardineiros',
          dica: 'Some os pontos das cartas de jardim onde eles estão.'),
      LinhaPontos('portao', '🚪', 'Cortesãos no portão', secao: 'Castelo'),
      LinhaPontos('andar1', '1️⃣', 'Cortesãos no 1º andar', vale: 3),
      LinhaPontos('andar2', '2️⃣', 'Cortesãos no 2º andar', vale: 6),
      LinhaPontos('andar3', '3️⃣', 'Cortesãos no 3º andar', vale: 10),
      LinhaPontos('guerreiros', '⚔️', 'Valor somado dos guerreiros',
          formula: _guerreirosWhiteCastle,
          dica:
              'Some o valor de cada guerreiro no pátio. O app multiplica pelos '
              'cortesãos dentro do castelo (o portão não conta).'),
    ],
  ),
  TabelaPontos(
    id: 'xia',
    nome: 'Xia: Legends of a Drift System',
    icone: '🚀',
    nomes: ['xia*'],
    bgg: [82222],
    regra: 'Ganha quem chegar primeiro à fama combinada no começo.',
    linhas: [
      LinhaPontos('exploracao', '🪐', 'Fichas de exploração com fama'),
      LinhaPontos('missoes', '📋', 'Missões cumpridas'),
      LinhaPontos('comercio', '📦', 'Vendas do porão inteiro'),
      LinhaPontos('naves', '🛸', 'Naves novas compradas'),
      LinhaPontos('riqueza', '💰', 'Famas compradas com dinheiro'),
      LinhaPontos('resgates', '🛟', 'Resgates'),
      LinhaPontos('combate', '💥', 'Níveis das naves destruídas'),
      LinhaPontos('titulos', '🎖️', 'Pontos dos títulos'),
      LinhaPontos('sorte', '🍀', 'Sorte (20 no dado) e outros'),
    ],
  ),
  TabelaPontos(
    id: 'ascension',
    nome: 'Ascension',
    icone: '🔱',
    nomes: ['ascension*'],
    bgg: [
      69789,
      108784,
      95064,
      180616,
      122294,
      325810,
      144864,
      185123,
      172155,
      308755,
      230273
    ],
    regra: 'Mais honra, somando fichas e cartas do baralho.',
    linhas: [
      LinhaPontos('f1', '⚪', 'Fichas de 1 de honra'),
      LinhaPontos('f5', '🔴', 'Fichas de 5 de honra', vale: 5),
      LinhaPontos('cartas', '🃏', 'Honra impressa nas suas cartas',
          dica: 'Some o número de honra de todas as cartas do seu baralho.'),
    ],
  ),
  TabelaPontos(
    id: 'arnak',
    nome: 'As Ruínas Perdidas de Arnak',
    icone: '🗿',
    nomes: [
      'lost arnak',
      'lost ruins of arnak*',
      'as ruinas perdidas de arnak*',
      'arnak'
    ],
    bgg: [312484],
    regra: 'Mais pontos depois da 5ª rodada.',
    desempate: 'Empate: quem chegou primeiro ao Templo Perdido.',
    linhas: [
      LinhaPontos('lupa', '🔍', 'Pontos da lupa', secao: 'Pesquisa'),
      LinhaPontos('caderno', '📓', 'Pontos do caderno'),
      LinhaPontos('templo', '🏛️', 'Peças do templo',
          dica: 'Some o valor de cada peça.'),
      LinhaPontos('idolos', '🗿', 'Ídolos',
          vale: 3,
          secao: 'Exploração',
          dica: 'Contam também os que estão nos espaços.'),
      LinhaPontos('espacos', '⬜', 'Espaços de ídolo vazios',
          dica: 'Some os pontos visíveis nos espaços que ficaram vazios.'),
      LinhaPontos('guardioes', '🐍', 'Guardiões vencidos', vale: 5),
      LinhaPontos('cartas', '🃏', 'Itens e artefatos',
          secao: 'Cartas',
          dica: 'Some o número no canto de baixo de cada carta.'),
      LinhaPontos('medo', '😱', 'Cartas de medo', vale: -1),
      LinhaPontos('fichamedo', '😨', 'Fichas de medo', vale: -2),
    ],
  ),
  TabelaPontos(
    id: 'manhattan-2',
    nome: 'The Manhattan Project 2',
    icone: '☢️',
    nomes: [
      'the manhatan project 2',
      'the manhattan project 2*',
      'manhattan project 2*'
    ],
    bgg: [177659],
    regra: 'Mais pontos depois da pontuação final.',
    desempate: 'Empate: mais ogivas impressas nos bombardeiros e submarinos.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos já na trilha',
          dica:
              'Antes da pontuação final. O resto da tabela é a pontuação final.'),
      LinhaPontos('testes', '💥', 'Locais de teste detonados',
          premios: [3], empate: Empate.cheio),
      LinhaPontos('subdefesa', '🛡️', 'Defesa cobre os submarinos',
          vale: 7, simNao: true, secao: 'Submarinos'),
      LinhaPontos('subs', '🚢', 'Suas ogivas em águas inimigas'),
      LinhaPontos('icbmdefesa', '🛡️', 'Defesa cobre o maior rival',
          vale: 4, simNao: true, secao: 'Mísseis (ICBM)'),
      LinhaPontos('icbm', '🚀', 'Ogivas nos seus silos',
          formula: _icbmManhattan2,
          dica: '1 ponto cada, mais 7 para quem tem mais e 4 para o segundo.'),
      LinhaPontos('mundodefesa', '🛡️', 'Defesa cobre a nação no seu tabuleiro',
          vale: 4, simNao: true, secao: 'Terceiro mundo'),
      LinhaPontos('nacoes', '🌍', 'Nações que você controla', vale: 3),
      LinhaPontos('ogivasnacoes', '☢️', 'Ogivas nessas nações'),
      LinhaPontos('ceu', '🛡️', 'Nenhum bombardeiro inimigo no seu céu',
          vale: 7, simNao: true, secao: 'Bombardeiros'),
      LinhaPontos('bombardeiros', '✈️', 'Ogivas nos bombardeiros em campo'),
    ],
  ),
  TabelaPontos(
    id: 'manhattan',
    nome: 'The Manhattan Project',
    icone: '☢️',
    nomes: ['manhattan project', 'the manhattan project'],
    bgg: [63628],
    regra: 'Ganha quem chegar primeiro à meta de pontos em bombas.',
    linhas: [
      LinhaPontos('bombas', '💣', 'Pontos das bombas construídas',
          dica:
              'Na de plutônio, o número maior só vale depois do teste de implosão.'),
      LinhaPontos('carregadas', '✈️', 'Bombas carregadas em avião', vale: 5),
      LinhaPontos('teste', '💥', 'Ficha do teste de implosão'),
    ],
  ),
  TabelaPontos(
    id: 'food-chain-magnate',
    nome: 'Food Chain Magnate',
    icone: '🍔',
    nomes: ['food chain', 'food chain magnate*'],
    bgg: [175914],
    regra: 'Mais dinheiro quando o banco quebra pela 2ª vez.',
    desempate: 'Empate: quem está na frente na ordem de turno.',
    linhas: [LinhaPontos('dinheiro', '💵', 'Dinheiro')],
  ),
  TabelaPontos(
    id: 'kariba',
    nome: 'Kariba',
    icone: '🐘',
    nomes: ['kariba'],
    bgg: [84732],
    regra: 'Mais cartas capturadas. O manual sugere somar 3 rodadas.',
    rodadasLivres: true,
    linhas: [
      LinhaPontos('cartas', '🃏', 'Cartas capturadas',
          dica: '1 ponto por carta.')
    ],
  ),
  TabelaPontos(
    id: 'splendor-pokemon',
    nome: 'Splendor Pokémon',
    icone: '⚡',
    nomes: ['splendor pokemon*'],
    bgg: [406291],
    regra:
        'Alguém chega a 18 pontos, termina a rodada, e ganha quem tiver mais.',
    desempate: 'Empate: mais cartas embaixo do treinador (evoluções).',
    linhas: [
      LinhaPontos('p1', '🔴', 'Cartas de 1 ponto'),
      LinhaPontos('p2', '🔴', 'Cartas de 2 pontos', vale: 2),
      LinhaPontos('p3', '🔵', 'Cartas de 3 pontos', vale: 3),
      LinhaPontos('p4', '🟣', 'Cartas de 4 pontos', vale: 4),
      LinhaPontos('p5', '🟡', 'Cartas de 5 pontos', vale: 5),
      LinhaPontos('outros', '➕', 'Outros pontos'),
    ],
  ),
  TabelaPontos(
    id: 'pataquada',
    nome: 'Pataquada',
    icone: '🦆',
    nomes: ['pataquada'],
    bgg: [419402],
    regra: 'Mais pontos depois de 3 rodadas.',
    desempate: 'Empate: mais cartas na mão; depois, a maior soma delas.',
    rodadas: 3,
    linhas: [
      LinhaPontos('sozinho', '🦆', 'Patos sozinhos na posição',
          vale: 2,
          dica:
              'Pato empatado (3 ou mais juntos, ou separado do líder) não pontua.'),
      LinhaPontos('dupla', '👯', 'Patos com mais um na posição'),
      LinhaPontos('acima', '⬆️', 'Patos de outros times logo à frente',
          dica:
              '1 ponto por pato rival uma posição à frente de cada pato seu.'),
    ],
  ),
  TabelaPontos(
    id: 'scarface',
    nome: 'Scarface 1920',
    icone: '🎩',
    nomes: ['scarface*'],
    bgg: [324090],
    regra: 'Mais dinheiro quando a Lei Seca acaba.',
    desempate: 'Empate: mais dinheiro atrás do biombo.',
    linhas: [
      LinhaPontos('dinheiro', '💵', 'Dinheiro atrás do biombo'),
      LinhaPontos('negocios', '🎰', 'Marcadores de negócio', vale: 3),
      LinhaPontos('associados', '⭐', 'Níveis dos associados',
          vale: 2,
          dica: 'Some os níveis de todos: na mão, no baralho e no descarte.'),
      LinhaPontos('outros', '➕', 'Outros efeitos de fim de jogo'),
    ],
  ),
  TabelaPontos(
    id: 'enseada',
    nome: 'Enseada dos Mercadores',
    icone: '⚓',
    nomes: ['enseada dos mercadores*', 'merchants cove*'],
    bgg: [277700],
    regra: 'Mais ouro depois da pontuação final.',
    desempate: 'Empate: mais mercadorias por vender na prateleira.',
    linhas: [
      LinhaPontos('ouro', '🪙', 'Ouro na trilha'),
      LinhaPontos('gemas', '🌹', 'Gemas de 100', vale: 100),
      LinhaPontos('patrocinio', '🤝', 'Patrocínios de fim de jogo'),
      LinhaPontos('sguerreiros', '⚔️', 'Aventureiros no salão dos guerreiros',
          vale: 0, comum: true, secao: 'Salões (iguais para a mesa)'),
      LinhaPontos('sbardos', '🎵', 'Aventureiros no salão dos bardos',
          vale: 0, comum: true),
      LinhaPontos('smagos', '🧙', 'Aventureiros no salão dos magos',
          vale: 0, comum: true),
      LinhaPontos('snobres', '👑', 'Aventureiros no salão dos nobres',
          vale: 0, comum: true),
      LinhaPontos('covil', '💀', 'Ladinos no covil', vale: 0, comum: true),
      LinhaPontos('iguerreiros', '⚔️', 'Seus ícones de guerreiro',
          formula: _enseadaGuerreiros,
          secao: 'Ícones nas suas cartas',
          dica:
              'Nos moradores e nas cartas de corrupção. O app multiplica pelo salão.'),
      LinhaPontos('ibardos', '🎵', 'Seus ícones de bardo',
          formula: _enseadaBardos),
      LinhaPontos('imagos', '🧙', 'Seus ícones de mago',
          formula: _enseadaMagos),
      LinhaPontos('inobres', '👑', 'Seus ícones de nobre',
          formula: _enseadaNobres),
      LinhaPontos('corrupcao', '💀', 'Seus ícones de corrupção',
          formula: _enseadaCorrupcao),
    ],
  ),
  TabelaPontos(
    id: 'wingspan',
    nome: 'Wingspan',
    icone: '🐦',
    nomes: ['wingspan*'],
    bgg: [266192, 366161],
    regra: 'Mais pontos depois da 4ª rodada.',
    desempate: 'Empate: mais comida sobrando.',
    linhas: [
      LinhaPontos('aves', '🐦', 'Pontos das cartas (aves ou Pokémon)'),
      LinhaPontos('bonus', '🎯', 'Cartas de bônus'),
      LinhaPontos('metas', '🏆', 'Metas de fim de rodada'),
      LinhaPontos('ovos', '🥚', 'Ovos', dica: '1 ponto por ovo.'),
      LinhaPontos('comida', '🐛', 'Comida guardada nas cartas',
          dica: '1 ponto por ficha.'),
      LinhaPontos('embaixo', '🎴', 'Cartas guardadas embaixo',
          dica: '1 ponto por carta.'),
      LinhaPontos('nectar', '🍯', 'Néctar (só com a Oceania)'),
    ],
  ),
  TabelaPontos(
    id: 'bus',
    nome: 'Bus',
    icone: '🚌',
    nomes: ['bus'],
    bgg: [552],
    regra: 'Mais pontos por passageiros levados.',
    desempate: 'Empate: quem tiver MAIS pedras do tempo.',
    linhas: [
      LinhaPontos('passageiros', '🧍', 'Passageiros levados',
          dica: 'O número na trilha.'),
      LinhaPontos('pedras', '⏱️', 'Pedras do tempo', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'scout',
    nome: 'SCOUT',
    icone: '🎪',
    nomes: ['scout'],
    bgg: [291453],
    regra: 'Uma rodada por jogador; ganha quem somar mais.',
    rodadasLivres: true,
    linhas: [
      LinhaPontos('ganhas', '🃏', 'Cartas ganhas',
          dica: '1 ponto por carta virada.'),
      LinhaPontos('fichas', '🎟️', 'Fichas de Scout',
          dica: '1 ponto por ficha.'),
      LinhaPontos('mao', '✋', 'Cartas que sobraram na mão',
          vale: -1,
          dica:
              'Quem encerrou a rodada porque ninguém bateu o conjunto dele não '
              'perde pontos: deixe em branco.'),
    ],
  ),
  TabelaPontos(
    id: 'on-mars',
    nome: 'On Mars',
    icone: '🔴',
    nomes: ['on mars'],
    bgg: [184267],
    regra: 'Mais pontos de oportunidade no fim da colônia.',
    desempate: 'Empate: mais cristais; depois, mais prédios avançados.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos já na trilha'),
      LinhaPontos('colonos', '👩‍🚀', 'Colonos',
          dica: 'Os pontos do colono mais alto no seu alojamento.'),
      LinhaPontos('cubos', '🧊', 'Cubos de progresso',
          degraus: [0, 1, 2, 4, 7, 11]),
      LinhaPontos('naves', '🚀', 'Naves no hangar', vale: 3),
      LinhaPontos('tecnologia', '🔬', 'Tecnologias',
          dica: 'Some os pontos embaixo das colunas.'),
      LinhaPontos('predios1', '🏠', 'Prédios avançados de nível 1',
          vale: 3, secao: 'Prédios'),
      LinhaPontos('predios3', '🏢', 'Prédios avançados de nível 3', vale: 5),
      LinhaPontos('plantas1', '📐', 'Plantas de nível 1 não construídas',
          vale: -3),
      LinhaPontos('plantas3', '📐', 'Plantas de nível 3 não construídas',
          vale: -5),
      LinhaPontos('cientistas', '🧑‍🔬', 'Prédios do tipo dos seus cientistas',
          vale: 3,
          secao: 'Cartas',
          dica: 'Contam os prédios de qualquer jogador em Marte.'),
      LinhaPontos('contratos', '🌍', 'Contratos da Terra',
          dica: 'Some o que cada contrato dá, ou tira.'),
    ],
  ),
  TabelaPontos(
    id: 'witcher',
    nome: 'The Witcher: Old World',
    icone: '🐺',
    nomes: ['the witcher', 'the witcher old world*'],
    bgg: [331106, 373597],
    regra: 'Ganha quem chegar primeiro ao topo da trilha de troféus.',
    linhas: [LinhaPontos('trofeus', '🏆', 'Troféus')],
  ),
  TabelaPontos(
    id: 'boss-monster',
    nome: 'Boss Monster',
    icone: '👾',
    nomes: ['boss monster*'],
    bgg: [131835, 174973, 246855],
    regra: 'Ganha quem juntar 10 almas. Com 5 feridas, está fora.',
    desempate: 'Se dois chegarem a 10 juntos: almas menos feridas.',
    linhas: [
      LinhaPontos('almas', '👻', 'Almas'),
      LinhaPontos('feridas', '🩸', 'Feridas', vale: 0),
    ],
  ),
  TabelaPontos(
    id: 'fallout',
    nome: 'Fallout',
    icone: '☢️',
    nomes: ['fallout'],
    bgg: [232918],
    regra:
        'Ganha quem juntar a influência pedida. Se uma facção terminar antes, '
        'todos perdem.',
    linhas: [LinhaPontos('influencia', '⭐', 'Influência')],
  ),
  TabelaPontos(
    id: 'valeria',
    nome: 'Valeria: Reino das Cartas',
    icone: '🛡️',
    nomes: ['valeria card game', 'valeria card kingdoms*'],
    bgg: [170561],
    regra: 'Mais pontos de vitória.',
    desempate: 'Empate: menos cartas na mesa.',
    linhas: [
      LinhaPontos('monstros', '👹', 'Pontos dos monstros'),
      LinhaPontos('dominios', '🏰', 'Pontos dos domínios'),
      LinhaPontos('fichas', '⭐', 'Fichas de vitória'),
      LinhaPontos('duque', '👑', 'Pontos do seu duque'),
    ],
  ),
  TabelaPontos(
    id: 'fotossintese',
    nome: 'Fotossíntese',
    icone: '🌳',
    nomes: ['fotossintese', 'photosynthesis'],
    bgg: [218603],
    regra: 'Mais pontos depois de 3 voltas do sol.',
    desempate: 'Empate: mais sementes e árvores no tabuleiro.',
    linhas: [
      LinhaPontos('fichas', '🍃', 'Fichas de pontuação',
          dica: 'Some o valor das fichas.'),
      LinhaPontos('luz', '☀️', 'Pontos de luz que sobraram', cada: 3),
    ],
  ),
  TabelaPontos(
    id: 'munchkin',
    nome: 'Munchkin',
    icone: '🗡️',
    nomes: ['munchkin*', 'munchikin'],
    bgg: [
      1927,
      189848,
      25071,
      86955,
      4095,
      146735,
      112869,
      30166,
      129359,
      224134
    ],
    regra: 'Ganha quem chegar primeiro ao nível 10.',
    linhas: [LinhaPontos('nivel', '🆙', 'Nível')],
  ),
  TabelaPontos(
    id: 'sushi-go',
    nome: 'Sushi Go!',
    icone: '🍣',
    nomes: ['sushi go'],
    bgg: [133473, 424972],
    regra: 'Mais pontos depois de 3 rodadas e dos pudins.',
    desempate: 'Empate: mais pudins.',
    rodadas: 3,
    linhas: [
      LinhaPontos('maki', '🍙', 'Símbolos de sushi roll',
          premios: [6, 3], empate: Empate.divideOLugar),
      LinhaPontos('tempura', '🍤', 'Tempurás', vale: 5, cada: 2),
      LinhaPontos('sashimi', '🐟', 'Sashimis', vale: 10, cada: 3),
      LinhaPontos('guioza', '🥟', 'Guiozas', degraus: [0, 1, 3, 6, 10, 15]),
      LinhaPontos('lula', '🦑', 'Niguiris de lula', vale: 3),
      LinhaPontos('salmao', '🍣', 'Niguiris de salmão', vale: 2),
      LinhaPontos('ovo', '🍳', 'Niguiris de ovo'),
      LinhaPontos('wlula', '🟢', 'Lula no wasabi', vale: 9),
      LinhaPontos('wsalmao', '🟢', 'Salmão no wasabi', vale: 6),
      LinhaPontos('wovo', '🟢', 'Ovo no wasabi', vale: 3),
      LinhaPontos('pudim', '🍮', 'Pudins (fim do jogo)',
          soFinal: true,
          formula: _pudins,
          dica: 'Quem tem mais ganha 6; quem tem menos perde 6 (menos em 2 '
              'jogadores). Empate divide.'),
    ],
  ),
  TabelaPontos(
    id: 'san-villano',
    nome: 'Heróis de San Villano',
    icone: '🦸',
    nomes: ['san villano', 'herois de san villano'],
    bgg: [244073],
    regra: 'Mais pontos de reputação.',
    desempate: 'Empate: mais vilões enfrentados; depois, mais heróis.',
    linhas: [
      LinhaPontos('viloes', '🦹', 'Pontos dos vilões derrotados'),
      LinhaPontos('incendios', '🔥', 'Pontos dos incêndios apagados'),
      LinhaPontos('herois', '🦸', 'Heróis', vale: 2),
      LinhaPontos('ajudantes', '🧑‍🤝‍🧑', 'Ajudantes'),
      LinhaPontos('apelidos', '🏷️', 'Pontos dos apelidos'),
      LinhaPontos('sobras', '💰', 'Dinheiro + pistas', cada: 5),
    ],
  ),
  TabelaPontos(
    id: 'colheita-de-dados',
    nome: 'Colheita de Dados',
    icone: '🥕',
    nomes: ['colheita de dados', 'harvest dice'],
    bgg: [231280],
    regra: 'Mais pontos na feira.',
    desempate: 'Empate: mais legumes plantados.',
    linhas: [
      LinhaPontos('vcenoura', '🏷️', 'Preço da cenoura',
          vale: 0, comum: true, secao: 'Preços (iguais para a mesa)'),
      LinhaPontos('valface', '🏷️', 'Preço da alface', vale: 0, comum: true),
      LinhaPontos('vtomate', '🏷️', 'Preço do tomate', vale: 0, comum: true),
      LinhaPontos('cenoura', '🥕', 'Cenouras plantadas',
          formula: _colheitaCenoura, secao: 'Sua horta'),
      LinhaPontos('alface', '🥬', 'Alfaces plantadas',
          formula: _colheitaAlface),
      LinhaPontos('tomate', '🍅', 'Tomates plantados',
          formula: _colheitaTomate),
      LinhaPontos('fitas', '🎀', 'Fileiras completas', vale: 5),
      LinhaPontos('porco', '🐷', 'Pontos do porco'),
      LinhaPontos('avancado', '🏅', 'Fitas extras (modo avançado)', vale: 5),
    ],
  ),
  TabelaPontos(
    id: 'cosmos',
    nome: 'Cosmos',
    icone: '🪐',
    nomes: ['cosmos'],
    bgg: [244076],
    regra: 'Mais pontos de evolução.',
    desempate: 'Empate: mais elementos na matéria.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos de evolução já na trilha'),
      LinhaPontos('atmosfera', '🌫️', 'Pontos da atmosfera'),
      LinhaPontos('gravidade', '🧲', 'Pontos da força gravitacional'),
      LinhaPontos('rotacao', '🔄', 'Pontos da rotação',
          dica: 'O último avanço vale 10.'),
      LinhaPontos('outras', '➕', 'Outras trilhas do seu tabuleiro'),
      LinhaPontos('cartas', '🃏', 'Pontos de fim de jogo das cartas'),
      LinhaPontos('materia', '⚛️', 'Elementos que sobraram', cada: 2),
    ],
  ),
  TabelaPontos(
    id: 'gran-circo',
    nome: 'Gran Circo',
    icone: '🎪',
    nomes: ['gran circo'],
    bgg: [128999],
    regra: 'Mais pontos somando os dois espetáculos.',
    desempate: 'Empate: mais artistas; depois, mais melhorias.',
    rodadas: 2,
    nomeRodada: 'Espetáculo',
    linhas: [
      LinhaPontos('estrelas', '⭐', 'Estrelas dos artistas'),
      LinhaPontos('duetos', '👯', 'Duetos'),
      LinhaPontos('propaganda', '📻', 'Pontos das propagandas',
          dica:
              'Panfleto 2, TV 4. Som, outdoor e rádio: 1 por artista de 1, 2 ou 3 estrelas.'),
      LinhaPontos('melhorias', '🎪', 'Pontos das melhorias'),
      LinhaPontos('barracas', '🍿', 'Barracas diferentes',
          degraus: [0, 0, 1, 2, 2, 3]),
      LinhaPontos('dinheiro', '💵', 'Dinheiro (fim do jogo)',
          cada: 2, soFinal: true),
    ],
  ),
  TabelaPontos(
    id: 'paranaue',
    nome: 'Paranauê',
    icone: '🥁',
    nomes: ['paranaue*'],
    bgg: [310356],
    regra: 'Mais pontos de vitória no fim do jogo.',
    aviso: 'Não achei o manual deste jogo na internet. Some os pontos de cada '
        'item e confira com o seu manual.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos já ganhos'),
      LinhaPontos('alunos', '🤸', 'Integrantes da roda'),
      LinhaPontos('instrumentos', '🥁', 'Instrumentos'),
      LinhaPontos('duelos', '⚔️', 'Duelos'),
      LinhaPontos('outros', '➕', 'Outros pontos'),
    ],
  ),
];

// Fórmulas ------------------------------------------------------------------

const _sobraWhiteCastle = [0, 0, 0, 1, 1, 1, 1, 2];

int _prataDeEsdras(ContextoLinha c) {
  final prata =
      c.n('prata') + 3 * c.n('ouro') + 2 * c.n('recursos') + c.n('cinzas');
  return prata ~/ (c.tem('troca3') ? 3 : 5);
}

int _lixoLunaMaris(ContextoLinha c) {
  final n = c.n('lixo');
  return n <= 0 ? 0 : 1 - 2 * n;
}

int _guerreirosWhiteCastle(ContextoLinha c) =>
    c.n('guerreiros') * (c.n('andar1') + c.n('andar2') + c.n('andar3'));

int _icbmManhattan2(ContextoLinha c) =>
    c.n('icbm') +
    premioDeMaioria(c.mesa('icbm'), c.eu, const [7, 4], Empate.cheio);

int _enseadaGuerreiros(ContextoLinha c) =>
    c.n('iguerreiros') * c.n('sguerreiros');
int _enseadaBardos(ContextoLinha c) => c.n('ibardos') * c.n('sbardos');
int _enseadaMagos(ContextoLinha c) => c.n('imagos') * c.n('smagos');
int _enseadaNobres(ContextoLinha c) => c.n('inobres') * c.n('snobres');
int _enseadaCorrupcao(ContextoLinha c) => -c.n('corrupcao') * c.n('covil');

int _colheitaCenoura(ContextoLinha c) => c.n('cenoura') * c.n('vcenoura');
int _colheitaAlface(ContextoLinha c) => c.n('alface') * c.n('valface');
int _colheitaTomate(ContextoLinha c) => c.n('tomate') * c.n('vtomate');

int _pudins(ContextoLinha c) {
  final mesa = c.mesa('pudim');
  final n = c.n('pudim');
  final mais = mesa.reduce((a, b) => a > b ? a : b);
  final menos = mesa.reduce((a, b) => a < b ? a : b);
  // Todos iguais: ninguém pontua.
  if (mais == menos) return 0;
  final iguais = mesa.where((q) => q == n).length;
  if (n == mais) return 6 ~/ iguais;
  if (n == menos && mesa.length > 2) return -(6 ~/ iguais);
  return 0;
}

// Startups ------------------------------------------------------------------

const _startups = TabelaPontos(
  id: 'startups',
  nome: 'Startups',
  icone: '🏢',
  nomes: ['startup', 'startups'],
  bgg: [223770],
  regra: 'Mais capital depois de acertar as ações de cada empresa.',
  desempate: 'Empate: quem tiver mais fichas viradas (de 3).',
  linhas: [
    LinhaPontos('fichas', '🪙', 'Fichas antes do acerto',
        dica: 'As que você tem na mão ANTES de pagar e receber.'),
    LinhaPontos('e5', '5️⃣', 'Ações da empresa 5',
        formula: _acoes5,
        secao: 'Ações (as da mesa + as 3 da mão)',
        dica:
            'Quem tem mais recebe 3 por ação de cada rival; os outros pagam 1 '
            'por ação. Empate na ponta: ninguém paga.'),
    LinhaPontos('e6', '6️⃣', 'Ações da empresa 6', formula: _acoes6),
    LinhaPontos('e7', '7️⃣', 'Ações da empresa 7', formula: _acoes7),
    LinhaPontos('e8', '8️⃣', 'Ações da empresa 8', formula: _acoes8),
    LinhaPontos('e9', '9️⃣', 'Ações da empresa 9', formula: _acoes9),
    LinhaPontos('e10', '🔟', 'Ações da empresa 10', formula: _acoes10),
  ],
);

int _acoes(ContextoLinha c, String id) {
  final mesa = c.mesa(id);
  final mais = mesa.reduce((a, b) => a > b ? a : b);
  if (mais == 0 || mesa.where((q) => q == mais).length > 1) return 0;
  final minhas = c.n(id);
  if (minhas < mais) return -minhas;
  return 3 * (mesa.reduce((a, b) => a + b) - minhas);
}

int _acoes5(ContextoLinha c) => _acoes(c, 'e5');
int _acoes6(ContextoLinha c) => _acoes(c, 'e6');
int _acoes7(ContextoLinha c) => _acoes(c, 'e7');
int _acoes8(ContextoLinha c) => _acoes(c, 'e8');
int _acoes9(ContextoLinha c) => _acoes(c, 'e9');
int _acoes10(ContextoLinha c) => _acoes(c, 'e10');

// Alhambra ------------------------------------------------------------------

const _alhambra = TabelaPontos(
  id: 'alhambra',
  nome: 'Alhambra',
  icone: '🕌',
  nomes: ['alhambra*'],
  bgg: [6249, 326355, 251830, 140709, 45358, 163105],
  regra: 'Mais pontos somando as três pontuações.',
  rodadas: 3,
  nomeRodada: 'Pontuação',
  linhas: [
    LinhaPontos('muro', '🧱', 'Maior muro contínuo',
        dica: '1 ponto por lado de muro externo.'),
    LinhaPontos('pavilhao', '🔵', 'Pavilhões (azul)',
        formula: _pavilhao,
        secao: 'Prédios construídos',
        dica: 'Na 1ª pontuação só quem tem mais pontua; na 2ª, os dois '
            'primeiros; na 3ª, os três. Empate soma os lugares e divide.'),
    LinhaPontos('serralho', '🔴', 'Serralhos (vermelho)', formula: _serralho),
    LinhaPontos('arcada', '🟤', 'Arcadas (marrom)', formula: _arcada),
    LinhaPontos('camara', '⚪', 'Câmaras (branco)', formula: _camara),
    LinhaPontos('jardim', '🟢', 'Jardins (verde)', formula: _jardim),
    LinhaPontos('torre', '🟣', 'Torres (roxo)', formula: _torre),
  ],
);

/// [ordem] vai de 1 (pavilhão, o mais barato) a 6 (torre).
int _predio(ContextoLinha c, String id, int ordem) => premioDeMaioria(
      c.mesa(id),
      c.eu,
      switch (c.rodada) {
        1 => [ordem],
        2 => [ordem + 7, ordem],
        _ => [ordem + 15, ordem + 7, ordem],
      },
      Empate.somaEDivide,
    );

int _pavilhao(ContextoLinha c) => _predio(c, 'pavilhao', 1);
int _serralho(ContextoLinha c) => _predio(c, 'serralho', 2);
int _arcada(ContextoLinha c) => _predio(c, 'arcada', 3);
int _camara(ContextoLinha c) => _predio(c, 'camara', 4);
int _jardim(ContextoLinha c) => _predio(c, 'jardim', 5);
int _torre(ContextoLinha c) => _predio(c, 'torre', 6);

// Forest Shuffle ------------------------------------------------------------

const _forestShuffle = TabelaPontos(
  id: 'forest-shuffle',
  nome: 'Forest Shuffle',
  icone: '🦊',
  nomes: ['forest shuffle*'],
  bgg: [391163],
  regra: 'Conte as cartas da sua floresta: o app cruza umas com as outras.',
  linhas: [
    LinhaPontos('tilia', '🌳', 'Tílias',
        formula: _tilia,
        secao: 'Árvores',
        dica: '1 ponto cada, ou 3 se ninguém tiver mais tílias.'),
    LinhaPontos('carvalho', '🪵', 'Carvalhos',
        formula: _carvalho,
        dica: '10 cada, se você tiver as 8 espécies de árvore.'),
    LinhaPontos('abeto', '🌲', 'Abetos-prateados', vale: 0),
    LinhaPontos('cartasabeto', '🎴', 'Cartas presas aos abetos', vale: 2),
    LinhaPontos('betula', '🍃', 'Bétulas'),
    LinhaPontos('faia', '🍂', 'Faias',
        formula: _faia, dica: '5 cada, a partir de 4 faias.'),
    LinhaPontos('castanheira', '🌰', 'Castanheiras-da-índia',
        formula: _castanheira, dica: 'Quantidade vezes ela mesma, até 7.'),
    LinhaPontos('douglas', '🎄', 'Abetos-de-douglas', vale: 5),
    LinhaPontos('platano', '🍁', 'Plátanos',
        formula: _platano,
        dica: '1 ponto por árvore da floresta, para cada plátano.'),
    LinhaPontos('mudas', '🌱', 'Mudas (cartas viradas)', vale: 0),
    LinhaPontos('abfaia', '🐝', 'Abelhas em faias',
        vale: 0, secao: 'Abelhas-carpinteiras'),
    LinhaPontos('abcastanheira', '🐝', 'Abelhas em castanheiras', vale: 0),
    LinhaPontos('abtilia', '🐝', 'Abelhas em tílias', vale: 0),
    LinhaPontos('aboutras', '🐝', 'Abelhas em outras árvores', vale: 0),
    LinhaPontos('splantas', '🌿', 'Plantas',
        vale: 0, secao: 'Conte os símbolos nas cartas'),
    LinhaPontos('saves', '🐦', 'Aves', vale: 0),
    LinhaPontos('sborboletas', '🦋', 'Borboletas', vale: 0),
    LinhaPontos('sinsetos', '🐞', 'Insetos', vale: 0),
    LinhaPontos('sanfibios', '🐸', 'Anfíbios', vale: 0),
    LinhaPontos('spatas', '🐾', 'Animais com pata', vale: 0),
    LinhaPontos('scervos', '🦌', 'Cervídeos', vale: 0),
    LinhaPontos('scascos', '🐗', 'Animais de casco', vale: 0),
    LinhaPontos('smorcegos', '🦇', 'Morcegos',
        formula: _morcegos, dica: '5 cada, se houver pelo menos 3 espécies.'),
    LinhaPontos('morcegos3', '🦇', '3 ou mais espécies de morcego',
        vale: 0, simNao: true),
    LinhaPontos('antiope', '🦋', 'Antíope',
        vale: 0, secao: 'Borboletas, por espécie'),
    LinhaPontos('tartaruga', '🦋', 'Tartaruga-grande', vale: 0),
    LinhaPontos('pavao', '🦋', 'Pavão', vale: 0),
    LinhaPontos('imperador', '🦋', 'Imperador-roxo', vale: 0),
    LinhaPontos('fritilaria', '🦋', 'Fritilária-prateada', vale: 0),
    LinhaPontos('conjuntos', '🧮', 'Conjuntos de borboletas',
        automatica: true,
        formula: _borboletas,
        dica: '2 diferentes = 3; 3 = 6; 4 = 12; 5 = 20.'),
    LinhaPontos('domfafe', '🐦', 'Dom-fafes',
        formula: _domFafe, secao: 'Em cima das árvores', dica: '2 por inseto.'),
    LinhaPontos('tentilhao', '🐦', 'Tentilhões em cima de faia', vale: 5),
    LinhaPontos('gaio', '🐦', 'Gaios', vale: 3),
    LinhaPontos('acor', '🦅', 'Açores', formula: _acor, dica: '3 por ave.'),
    LinhaPontos('picapau', '🐦', 'Pica-paus',
        formula: _picaPau, dica: '10 cada, se ninguém tiver mais árvores.'),
    LinhaPontos('esquilo', '🐿️', 'Esquilos em cima de carvalho', vale: 5),
    LinhaPontos('coruja', '🦉', 'Corujas', vale: 5),
    LinhaPontos('texugo', '🦡', 'Texugos', vale: 2, secao: 'Dos lados'),
    LinhaPontos('fuinha', '🦦', 'Fuinhas',
        formula: _fuinha, dica: '5 por árvore completa.'),
    LinhaPontos('completas', '🌳', 'Árvores com carta nos 4 lados', vale: 0),
    LinhaPontos('leirao', '🐭', 'Leirões na mesma árvore que um morcego',
        vale: 15),
    LinhaPontos('lebre', '🐇', 'Lebres',
        formula: _lebre, dica: 'Quantidade vezes ela mesma.'),
    LinhaPontos('raposa', '🦊', 'Raposas',
        formula: _raposa, dica: '2 por lebre.'),
    LinhaPontos('corca', '🦌', 'Corças', vale: 0),
    LinhaPontos('corcacartas', '🎴', 'Cartas com o símbolo de cada corça',
        vale: 3,
        dica: 'Para cada corça, conte as cartas com o mesmo símbolo de árvore, '
            'ela incluída. Some tudo.'),
    LinhaPontos('lince', '🐈', 'Linces',
        formula: _lince, dica: '10 cada, se houver corça.'),
    LinhaPontos('veado', '🦌', 'Veados-vermelhos',
        formula: _veado, dica: '1 por árvore e planta.'),
    LinhaPontos('gamo', '🦌', 'Gamos',
        formula: _gamo, dica: '3 por animal de casco.'),
    LinhaPontos('lobo', '🐺', 'Lobos', formula: _lobo, dica: '5 por cervídeo.'),
    LinhaPontos('filhote', '🐖', 'Filhotes de javali'),
    LinhaPontos('javali', '🐗', 'Javalis',
        formula: _javali, dica: '10 cada, se houver filhote.'),
    LinhaPontos('mosquito', '🦟', 'Mosquitos',
        formula: _mosquito, dica: '1 por morcego.'),
    LinhaPontos('amora', '🫐', 'Amoras',
        formula: _amora, secao: 'Embaixo das árvores', dica: '2 por planta.'),
    LinhaPontos('morango', '🍓', 'Morangos silvestres',
        formula: _morango, dica: '10 cada, com as 8 espécies de árvore.'),
    LinhaPontos('musgo', '🍀', 'Musgos',
        formula: _musgo, dica: '10 cada, a partir de 10 árvores.'),
    LinhaPontos('samambaia', '🌿', 'Samambaias',
        formula: _samambaia, dica: '6 por anfíbio.'),
    LinhaPontos('vagalume', '✨', 'Vaga-lumes', degraus: [0, 0, 10, 15, 20]),
    LinhaPontos('salamandra', '🦎', 'Salamandras', degraus: [0, 5, 15, 25]),
    LinhaPontos('sapo', '🐸', 'Sapos em dupla no mesmo espaço',
        vale: 5,
        dica: 'Conte os dois sapos de cada dupla. Sapo sozinho não pontua.'),
    LinhaPontos('perereca', '🐸', 'Pererecas',
        formula: _perereca, dica: '5 por mosquito.'),
    LinhaPontos('cagado', '🐢', 'Cágados', vale: 5),
    LinhaPontos('ourico', '🦔', 'Ouriços',
        formula: _ourico, dica: '2 por borboleta.'),
    LinhaPontos('besouro', '🪲', 'Besouros',
        formula: _besouro, dica: '1 por animal com pata.'),
    LinhaPontos('formiga', '🐜', 'Formigas',
        formula: _formiga, dica: '2 por carta embaixo de árvore.'),
    LinhaPontos('embaixo', '🎴', 'Cartas embaixo de árvores', vale: 0),
    LinhaPontos('caverna', '🕳️', 'Cartas na caverna',
        secao: 'Fora das árvores'),
    LinhaPontos('outras', '➕', 'Outros pontos (expansões)'),
  ],
);

const _arvores = [
  'tilia', 'carvalho', 'abeto', 'betula', //
  'faia', 'castanheira', 'douglas', 'platano',
];

bool _oitoEspecies(ContextoLinha c) => _arvores.every(c.tem);

int _arvoresDe(Map<String, int> m) =>
    [..._arvores, 'mudas'].fold(0, (s, id) => s + (m[id] ?? 0));

int _arvoresComAbelhas(Map<String, int> m) => [
      'abfaia',
      'abcastanheira',
      'abtilia',
      'aboutras'
    ].fold(_arvoresDe(m), (s, id) => s + (m[id] ?? 0));

int _tilia(ContextoLinha c) {
  int conta(Map<String, int> m) => (m['tilia'] ?? 0) + (m['abtilia'] ?? 0);
  final minhas = conta(c.todos[c.eu]);
  final maisQueTodos = c.todos.every((m) => conta(m) <= minhas);
  return c.n('tilia') * (maisQueTodos ? 3 : 1);
}

int _carvalho(ContextoLinha c) => _oitoEspecies(c) ? 10 * c.n('carvalho') : 0;
int _faia(ContextoLinha c) =>
    c.n('faia') + c.n('abfaia') >= 4 ? 5 * c.n('faia') : 0;
int _castanheira(ContextoLinha c) {
  if (!c.tem('castanheira')) return 0;
  final n = (c.n('castanheira') + c.n('abcastanheira')).clamp(0, 7);
  return n * n;
}

int _platano(ContextoLinha c) => c.n('platano') * _arvoresDe(c.todos[c.eu]);
int _morcegos(ContextoLinha c) => c.tem('morcegos3') ? 5 * c.n('smorcegos') : 0;

int _borboletas(ContextoLinha c) {
  final qtd = [
    for (final id in [
      'antiope',
      'tartaruga',
      'pavao',
      'imperador',
      'fritilaria'
    ])
      c.n(id),
  ];
  const valor = [0, 0, 3, 6, 12, 20];
  var total = 0;
  for (var camada = 1; qtd.any((q) => q >= camada); camada++) {
    total += valor[qtd.where((q) => q >= camada).length];
  }
  return total;
}

int _domFafe(ContextoLinha c) => c.n('domfafe') * 2 * c.n('sinsetos');
int _acor(ContextoLinha c) => c.n('acor') * 3 * c.n('saves');
int _picaPau(ContextoLinha c) {
  final minhas = _arvoresComAbelhas(c.todos[c.eu]);
  final lidera = c.todos.every((m) => _arvoresComAbelhas(m) <= minhas);
  return lidera ? 10 * c.n('picapau') : 0;
}

int _fuinha(ContextoLinha c) => c.n('fuinha') * 5 * c.n('completas');
int _lebre(ContextoLinha c) => c.n('lebre') * c.n('lebre');
int _raposa(ContextoLinha c) => c.n('raposa') * 2 * c.n('lebre');
int _lince(ContextoLinha c) => c.tem('corca') ? 10 * c.n('lince') : 0;
int _veado(ContextoLinha c) =>
    c.n('veado') * (_arvoresDe(c.todos[c.eu]) + c.n('splantas'));
int _gamo(ContextoLinha c) => c.n('gamo') * 3 * c.n('scascos');
int _lobo(ContextoLinha c) => c.n('lobo') * 5 * c.n('scervos');
int _javali(ContextoLinha c) => c.tem('filhote') ? 10 * c.n('javali') : 0;
int _mosquito(ContextoLinha c) => c.n('mosquito') * c.n('smorcegos');
int _amora(ContextoLinha c) => c.n('amora') * 2 * c.n('splantas');
int _morango(ContextoLinha c) => _oitoEspecies(c) ? 10 * c.n('morango') : 0;
int _musgo(ContextoLinha c) =>
    _arvoresComAbelhas(c.todos[c.eu]) >= 10 ? 10 * c.n('musgo') : 0;
int _samambaia(ContextoLinha c) => c.n('samambaia') * 6 * c.n('sanfibios');
int _perereca(ContextoLinha c) => c.n('perereca') * 5 * c.n('mosquito');
int _ourico(ContextoLinha c) => c.n('ourico') * 2 * c.n('sborboletas');
int _besouro(ContextoLinha c) => c.n('besouro') * c.n('spatas');
int _formiga(ContextoLinha c) => c.n('formiga') * 2 * c.n('embaixo');

// ---------------------------------------------------------- vitória direta

const _diretas = <TabelaPontos>[
  TabelaPontos(
    id: 'colt-super-express',
    nome: 'Colt Super Express',
    icone: '🚂',
    nomes: ['colt super express*'],
    bgg: [299027],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha o último bandido no trem. Se o último vagão se soltar com '
        'vários na locomotiva, ganha quem tiver mais cartas de saque.',
    desempate: 'Empate no saque: a carta de saque de maior valor.',
    comoVence: ['Último no trem', 'Mais saques'],
  ),
  TabelaPontos(
    id: 'historias-de-pescador',
    nome: 'Histórias de Pescador',
    icone: '🎣',
    nomes: ['historia de pescador', 'historias de pescador*'],
    bgg: [275518, 334289],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha o primeiro a ficar sem cartas na mão.',
  ),
  TabelaPontos(
    id: 'destinos',
    nome: 'Destinos',
    icone: '🗺️',
    nomes: ['destinos', 'destinies*'],
    bgg: [285192],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha o primeiro a cumprir o próprio destino.',
  ),
  TabelaPontos(
    id: 'super-cats',
    nome: 'Super Cats',
    icone: '🐱',
    nomes: ['super cats'],
    bgg: [279014],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'O primeiro com 5 supergatos vira o Herói e enfrenta os outros, que '
        'jogam como RoboDog.',
    comoVence: ['O Herói destruiu o RoboDog', 'O RoboDog derrotou o Herói'],
  ),
  TabelaPontos(
    id: 'corrida-maluca',
    nome: 'Corrida Maluca',
    icone: '🏎️',
    nomes: ['corrida maluca', 'wacky races*'],
    bgg: [256729],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha o primeiro carro a cruzar a chegada. Se for um carro neutro, '
        'ninguém da mesa ganha.',
  ),
  TabelaPontos(
    id: 'chapolin',
    nome: 'Chapolin: Pepe, Já Tirei a Vela!',
    icone: '🦗',
    nomes: ['chapolin*'],
    bgg: [434114],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha o primeiro a sair do laboratório com 3 projetos, ou quem '
        'sobreviver ao Chapolin.',
    comoVence: ['Saiu com 3 projetos', 'Sobreviveu ao Chapolin'],
  ),
  TabelaPontos(
    id: 'senhor-dos-aneis-duelo',
    nome: 'O Senhor dos Anéis: Duelo pela Terra Média',
    icone: '💍',
    nomes: [
      'senhor dos aneis duel*',
      'o senhor dos aneis duelo pela terra media*'
    ],
    bgg: [421006],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha na hora quem completar um dos três caminhos.',
    desempate:
        'Se o 3º capítulo acabar sem vencedor, ganha quem estiver em mais regiões.',
    comoVence: [
      'Jornada do Anel',
      'Apoio das raças',
      'Conquista da Terra Média'
    ],
  ),
  TabelaPontos(
    id: 'unmatched',
    nome: 'Unmatched',
    icone: '🥊',
    nomes: ['unmatched*'],
    bgg: [
      294484,
      274637,
      274638,
      335764,
      325635,
      295564,
      284777,
      354544,
      284778,
      326933,
      326934,
      411860,
      411861
    ],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha quem derrotar o herói adversário.',
  ),
  TabelaPontos(
    id: 'snorta',
    nome: 'Snorta!',
    icone: '🐷',
    nomes: ['snorta'],
    bgg: [11231],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha o primeiro a ficar sem cartas na mão.',
  ),
  TabelaPontos(
    id: 'santorini',
    nome: 'Santorini',
    icone: '🏛️',
    nomes: ['santorini*'],
    bgg: [194655, 386166, 439107, 9963],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha quem subir ao 3º nível.',
    comoVence: [
      'Subiu ao 3º nível',
      'O rival ficou sem jogada',
      'Poder do deus'
    ],
  ),
  TabelaPontos(
    id: 'trio',
    nome: 'Trio',
    icone: '🎴',
    nomes: ['trio'],
    bgg: [352515],
    tipo: TipoTabela.vitoriaDireta,
    regra:
        'Ganha quem juntar 3 trios, 2 trios ligados (modo picante) ou o trio de 7.',
    comoVence: ['3 trios', '2 trios ligados', 'Trio de 7'],
  ),
  TabelaPontos(
    id: 'awkward-guests',
    nome: 'Awkward Guests',
    icone: '🔎',
    nomes: ['awkward guest', 'awkward guests*'],
    bgg: [188866],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha quem acertar o culpado, o motivo, a arma e o cúmplice.',
  ),
  TabelaPontos(
    id: 'the-thing',
    nome: 'The Thing',
    icone: '👽',
    nomes: [
      'the thing',
      'the thing the boardgame',
      'the thing infection at outpost 31'
    ],
    bgg: [295293, 226634],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Humanos contra a Coisa: marque todos do lado que ganhou.',
    comoVence: ['Humanos', 'A Coisa'],
  ),
  TabelaPontos(
    id: 'pickle-rick',
    nome: 'Rick and Morty: Pickle Rick',
    icone: '🥒',
    nomes: ['rick and morty', 'rick and morty the pickle rick game'],
    bgg: [246532],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Pickle Rick ganha se chegar ao telhado; os russos, se o impedirem.',
    comoVence: ['Pickle Rick', 'Russos'],
  ),
  TabelaPontos(
    id: 'last-friday',
    nome: 'Last Friday',
    icone: '🔪',
    nomes: ['last friday'],
    bgg: [192927],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'O maníaco contra os campistas: marque todos do lado que ganhou.',
    comoVence: ['Maníaco', 'Campistas'],
  ),
  TabelaPontos(
    id: 'vale-dos-mercadores',
    nome: 'O Vale dos Mercadores',
    icone: '🦝',
    nomes: ['vale mercadores', 'vale dos mercadores', 'dale of merchants*'],
    bgg: [176165, 191597, 251551, 299452],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha o primeiro a completar a barraca.',
  ),
  TabelaPontos(
    id: 'deception',
    nome: 'Deception: Murder in Hong Kong',
    icone: '🕵️',
    nomes: ['deception of murder', 'deception murder in hong kong'],
    bgg: [156129],
    tipo: TipoTabela.vitoriaDireta,
    regra:
        'Investigadores contra o assassino: marque todos do lado que ganhou.',
    comoVence: ['Investigadores', 'Assassino'],
  ),
];

// ------------------------------------------------------------- cooperativos

const _cooperativos = <TabelaPontos>[
  TabelaPontos(
    id: 'e-top',
    nome: 'É Top (Top Ten)',
    icone: '🦄',
    nomes: ['e top', 'top ten'],
    bgg: [300905],
    tipo: TipoTabela.cooperativo,
    regra:
        'A mesa ganha se terminar com pelo menos tantos unicórnios quanto cocôs.',
    aviso:
        'Usei as regras do Top Ten, que é como o catálogo chama este jogo. Se o '
        'seu for outro, toque em "Trocar tabela".',
    linhas: [
      LinhaPontos('unicornios', '🦄', 'Fichas no lado do unicórnio'),
      LinhaPontos('cocos', '💩', 'Fichas no lado do cocô', vale: 0),
    ],
  ),
  TabelaPontos(
    id: 'mandalorian',
    nome: 'The Mandalorian: Adventures',
    icone: '🪖',
    nomes: ['the mandalorian', 'the mandalorian adventures*'],
    bgg: [420077],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se cumprir o objetivo da missão.',
  ),
  TabelaPontos(
    id: 'the-crew',
    nome: 'A Tripulação',
    icone: '🐙',
    nomes: ['the crew*', 'a tripulacao*'],
    bgg: [324856, 284083, 406299, 462192],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha a missão se cada um cumprir as suas tarefas.',
    linhas: [
      LinhaPontos('missao', '🎯', 'Número da missão', vale: 0),
      LinhaPontos('tentativas', '🔁', 'Tentativas', vale: 0),
    ],
  ),
  TabelaPontos(
    id: 'roll-camera',
    nome: 'Roll Camera!',
    icone: '🎬',
    nomes: ['roll camera*'],
    bgg: [298102],
    tipo: TipoTabela.cooperativo,
    regra: 'Filmem 5 cenas e terminem fora da zona vermelha de qualidade.',
    comoVence: ['Filme de qualidade', 'Tão ruim que ficou bom'],
  ),
  TabelaPontos(
    id: 'x-men',
    nome: 'X-Men: Insurreição Mutante',
    icone: '❌',
    nomes: ['x men insurreicao*', 'x men mutant insurrection'],
    bgg: [315937],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se vencer o confronto final do cenário.',
  ),
  TabelaPontos(
    id: 'arkham-horror',
    nome: 'Arkham Horror',
    icone: '🐙',
    nomes: ['arkham horror*'],
    bgg: [205637, 359609, 257499, 15987, 463126],
    tipo: TipoTabela.cooperativo,
    regra: _coopPadrao,
  ),
  TabelaPontos(
    id: 'marvel-champions',
    nome: 'Marvel Champions',
    icone: '🦸',
    nomes: ['marvel champions*'],
    bgg: [285774],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se derrotar o último estágio do vilão.',
  ),
  TabelaPontos(
    id: 'cuphead',
    nome: 'Cuphead',
    icone: '☕',
    nomes: ['cuphead*'],
    bgg: [344338],
    tipo: TipoTabela.cooperativo,
    regra: 'Derrotem o chefe. A nota sai dos pontos da mesa inteira.',
    linhas: [
      LinhaPontos('vida', '❤️', 'Vidas que sobraram', vale: 10),
      LinhaPontos('parry', '👋', 'Fichas de parry', vale: 5),
      LinhaPontos('wallop', '🃏', 'Cartas Wallop não usadas', vale: 5),
      LinhaPontos('tempo', '⏰', 'Fichas de tempo', vale: -10),
      LinhaPontos('t15', '⏱️', 'Jogaram com 15 segundos',
          vale: 10, simNao: true),
      LinhaPontos('t10', '⏱️', 'Jogaram com 10 segundos',
          vale: 20, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'gloomhaven',
    nome: 'Gloomhaven: Botões & Bichinhos',
    icone: '🔘',
    nomes: ['gloomhaven*'],
    bgg: [393672, 174430, 291457, 390478],
    tipo: TipoTabela.cooperativo,
    regra: 'Ganha se cumprir o objetivo do cenário.',
  ),
  TabelaPontos(
    id: 'elder-scrolls',
    nome: 'The Elder Scrolls: A Traição da Segunda Era',
    icone: '🐉',
    nomes: ['the elder scroll', 'the elder scrolls*'],
    bgg: [356080, 342372],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se vencer o desafio final da campanha.',
  ),
  TabelaPontos(
    id: 'mansions',
    nome: 'Mansions of Madness',
    icone: '🏚️',
    nomes: ['mansions of madness*'],
    bgg: [205059, 83330],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se completar a investigação do cenário.',
  ),
  TabelaPontos(
    id: 'ratinho',
    nome: 'Castelo Rá-Tim-Bum: A Aventura do Ratinho',
    icone: '🐭',
    nomes: [
      'as aventuras do ratinho',
      'a aventura do ratinho',
      'castelo ra tim bum*'
    ],
    bgg: [464763],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se recuperar os objetos que o Mau escondeu.',
  ),
  TabelaPontos(
    id: 'zombicide',
    nome: 'Zombicide',
    icone: '🧟',
    nomes: ['zombicide*'],
    bgg: [286751, 137988],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se cumprir os objetivos da missão.',
  ),
  TabelaPontos(
    id: 'wandinha',
    nome: 'Wandinha: Ataque do Hyde',
    icone: '🖤',
    nomes: ['vandinha*', 'wandinha*', 'wednesday the hyde s attack'],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se proteger os alunos de Nevermore do Hyde.',
  ),
  TabelaPontos(
    id: 'mwat',
    nome: 'M.W.A.T.',
    icone: '🎖️',
    nomes: ['mwat', 'm w a t'],
    bgg: [448643],
    tipo: TipoTabela.cooperativo,
    regra: 'Ganha se cumprir os objetivos da missão.',
    aviso:
        'Não achei o manual deste jogo na internet. Se ele tiver pontos, toque '
        'em "Trocar tabela" e use a geral.',
  ),
  TabelaPontos(
    id: 'final-girl',
    nome: 'Final Girl',
    icone: '🔪',
    nomes: ['final girl*'],
    bgg: [277659, 386835, 410768],
    tipo: TipoTabela.cooperativo,
    regra: 'Ganha se derrotar o assassino.',
  ),
  TabelaPontos(
    id: 'unmatched-aventuras',
    nome: 'Unmatched Aventuras',
    icone: '🥊',
    nomes: ['unmatched aventuras*', 'unmatched adventures*'],
    bgg: [381297],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se derrotar o vilão.',
  ),
  TabelaPontos(
    id: 'tale-of-pirates',
    nome: 'A Tale of Pirates',
    icone: '🏴‍☠️',
    nomes: ['tale of pirate', 'a tale of pirates'],
    bgg: [173096],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se terminar o capítulo com o navio inteiro.',
  ),
  TabelaPontos(
    id: 'dead-men',
    nome: 'Dead Men Tell No Tales',
    icone: '💀',
    nomes: ['dead men tell*'],
    bgg: [141423],
    tipo: TipoTabela.cooperativo,
    regra: 'Saqueiem os tesouros e fujam antes de o navio explodir.',
    linhas: [LinhaPontos('tesouros', '💰', 'Tesouros saqueados')],
  ),
  TabelaPontos(
    id: 'eldritch',
    nome: 'Eldritch Horror',
    icone: '🌍',
    nomes: ['elderith horror', 'eldritch horror*'],
    bgg: [146021],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se resolver os mistérios antes de o Ancião despertar.',
    linhas: [LinhaPontos('misterios', '🔮', 'Mistérios resolvidos')],
  ),
  TabelaPontos(
    id: 'tiny-epic-zombies',
    nome: 'Tiny Epic Zombies',
    icone: '🧟',
    nomes: ['tiny epic zombie', 'tiny epic zombies*'],
    bgg: [244536, 266219],
    tipo: TipoTabela.cooperativo,
    regra: 'Os humanos ganham se completarem os 3 objetivos.',
    linhas: [LinhaPontos('objetivos', '🎯', 'Objetivos completos')],
  ),
  TabelaPontos(
    id: 'hanabi',
    nome: 'Hanabi',
    icone: '🎆',
    nomes: ['hanabi*'],
    bgg: [98778, 272743],
    tipo: TipoTabela.cooperativo,
    regra: 'Somem a maior carta de cada cor. 25 é a perfeição.',
    linhas: [
      LinhaPontos('vermelho', '🔴', 'Vermelho'),
      LinhaPontos('amarelo', '🟡', 'Amarelo'),
      LinhaPontos('verde', '🟢', 'Verde'),
      LinhaPontos('azul', '🔵', 'Azul'),
      LinhaPontos('branco', '⚪', 'Branco'),
      LinhaPontos('multicor', '🌈', 'Multicor (variante)'),
    ],
  ),
  TabelaPontos(
    id: 'bandido',
    nome: 'Bandido',
    icone: '🔦',
    nomes: ['bandido*'],
    bgg: [191925, 460438],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se fechar todas as saídas do túnel.',
  ),
  TabelaPontos(
    id: 'white-stories',
    nome: 'White Stories',
    icone: '👻',
    nomes: ['white story', 'white stories', 'black stories*'],
    bgg: [43171],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa desvenda as histórias com perguntas de sim ou não.',
    linhas: [LinhaPontos('historias', '📖', 'Histórias desvendadas')],
  ),
  TabelaPontos(
    id: 'hellboy',
    nome: 'Hellboy',
    icone: '👹',
    nomes: ['hellboy*'],
    bgg: [334310, 243759],
    tipo: TipoTabela.cooperativo,
    regra: 'A mesa ganha se vencer o confronto do caso.',
  ),
  TabelaPontos(
    id: 'sherlock',
    nome: 'Sherlock Holmes Consulting Detective',
    icone: '🕵️',
    nomes: ['sherlock holmes consulting detective*'],
    bgg: [2511, 204305, 296345, 223931],
    tipo: TipoTabela.cooperativo,
    regra: 'Respondam às perguntas e comparem com os 100 pontos do Holmes.',
    linhas: [
      LinhaPontos('respostas', '❓', 'Pontos das respostas'),
      LinhaPontos('pistas', '👣', 'Pistas que a mesa seguiu',
          formula: _pistasSherlock,
          dica:
              '5 pontos a menos por pista além das do Holmes; 5 a mais por pista a menos.'),
      LinhaPontos('holmes', '🎩', 'Pistas que o Holmes seguiu', vale: 0),
    ],
  ),
];

int _pistasSherlock(ContextoLinha c) =>
    c.tem('holmes') ? 5 * (c.n('holmes') - c.n('pistas')) : 0;
