import '../models/score_table.dart';

// Tabelas dos jogos mais jogados do catálogo, além dos da coleção (que estão em
// `score_tables.dart`). Mesma regra: escritas a partir do manual; onde o número
// vem impresso em carta ou peça, a linha pede a soma em vez de adivinhar.

const _trilha = LinhaPontos('trilha', '🏁', 'Pontos já na trilha');
const _outros = LinhaPontos('outros', '➕', 'Outros pontos');
const _coop = 'Cooperativo: a mesa ganha ou perde junta.';

const tabelasDoCatalogo = <TabelaPontos>[
  ..._estrategia,
  ..._familia,
  ..._cartas,
  ..._diretasDoCatalogo,
  ..._cooperativosDoCatalogo,
];

// --------------------------------------------------------------- estratégia

const _estrategia = <TabelaPontos>[
  TabelaPontos(
    id: 'brass',
    nome: 'Brass',
    icone: '🏭',
    nomes: ['brass*'],
    bgg: [224517, 28720],
    regra: 'Mais pontos somando a era dos canais e a das ferrovias.',
    desempate: 'Empate: maior renda; depois, mais dinheiro.',
    rodadas: 2,
    nomeRodada: 'Era',
    linhas: [
      LinhaPontos('ligacoes', '🛤️', 'Símbolos ligados às suas rotas',
          dica: 'Para cada canal ou ferrovia sua, conte os símbolos de ligação nas cidades vizinhas.'),
      LinhaPontos('industrias', '🏭', 'Indústrias viradas', dica: 'Some os pontos no canto de cada uma.'),
      LinhaPontos('outros', '➕', 'Pontos ganhos durante a era'),
    ],
  ),
  TabelaPontos(
    id: 'ark-nova',
    nome: 'Ark Nova',
    icone: '🦒',
    nomes: ['ark nova*'],
    bgg: [342942],
    regra: 'Apelo menos o número-alvo da sua conservação.',
    desempate: 'Empate: mais projetos de conservação apoiados.',
    linhas: [
      LinhaPontos('apelo', '🎟️', 'Apelo no fim do jogo', dica: 'Já com as cartas de pontuação final.'),
      LinhaPontos('alvo', '🌿', 'Número-alvo da conservação', vale: -1,
          dica: 'O menor valor de apelo na área onde está o seu marcador de conservação.'),
    ],
  ),
  TabelaPontos(
    id: 'duna-imperium',
    nome: 'Duna: Imperium',
    icone: '🏜️',
    nomes: ['duna imperium*', 'dune imperium*'],
    bgg: [316554, 397598],
    regra: 'Mais pontos quando alguém chega a 10.',
    desempate: 'Empate: mais especiaria; depois, solari, água e tropas.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos na trilha'),
      LinhaPontos('intrigas', '🗡️', 'Pontos das intrigas de fim de jogo'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'terraforming-mars',
    nome: 'Terraforming Mars',
    icone: '🔴',
    nomes: ['terraforming mars*'],
    bgg: [167791, 328871],
    regra: 'Mais pontos quando Marte fica habitável.',
    desempate: 'Empate: mais dinheiro.',
    linhas: [
      LinhaPontos('nt', '🌡️', 'Nível de terraformação'),
      LinhaPontos('marcos', '🚩', 'Marcos reivindicados', vale: 5),
      LinhaPontos('p1', '🥇', 'Prêmios em 1º lugar', vale: 5),
      LinhaPontos('p2', '🥈', 'Prêmios em 2º lugar', vale: 2),
      LinhaPontos('verdes', '🌳', 'Suas áreas verdes', dica: '1 ponto cada.'),
      LinhaPontos('cidades', '🏙️', 'Áreas verdes vizinhas às suas cidades',
          dica: 'De qualquer dono. Conte de novo para cada cidade.'),
      LinhaPontos('cartas', '🃏', 'Pontos das cartas'),
    ],
  ),
  TabelaPontos(
    id: 'projeto-gaia',
    nome: 'Projeto Gaia',
    icone: '🪐',
    nomes: ['projeto gaia*', 'gaia project*'],
    bgg: [220308],
    regra: 'Mais pontos depois da 6ª rodada.',
    linhas: [
      _trilha,
      LinhaPontos('final1', '🎯', 'Meta final 1', premios: [18, 12, 6], dica: 'Digite quanto você tem do que a peça pede.'),
      LinhaPontos('final2', '🎯', 'Meta final 2', premios: [18, 12, 6]),
      LinhaPontos('pesquisa', '🔬', 'Avanços de pesquisa a partir do nível 3', vale: 4,
          dica: 'Em cada trilha: nível 3 conta 1, nível 4 conta 2, nível 5 conta 3.'),
      LinhaPontos('recursos', '💰', 'Créditos, minério e conhecimento', cada: 3),
    ],
  ),
  TabelaPontos(
    id: 'terra-mystica',
    nome: 'Terra Mystica',
    icone: '🧙',
    nomes: ['terra mystica*', 'era da inovacao*'],
    bgg: [120677, 356238, 181289],
    regra: 'Mais pontos depois da 6ª rodada.',
    linhas: [
      _trilha,
      LinhaPontos('fogo', '🔥', 'Posição no culto do fogo', premios: [8, 4, 2], secao: 'Cultos'),
      LinhaPontos('agua', '💧', 'Posição no culto da água', premios: [8, 4, 2]),
      LinhaPontos('terra', '⛰️', 'Posição no culto da terra', premios: [8, 4, 2]),
      LinhaPontos('ar', '💨', 'Posição no culto do ar', premios: [8, 4, 2]),
      LinhaPontos('area', '🏘️', 'Maior área de construções ligadas', premios: [18, 12, 6], secao: 'Fim do jogo'),
      LinhaPontos('moedas', '🪙', 'Moedas (já convertendo o resto)', cada: 3),
    ],
  ),
  TabelaPontos(
    id: 'castelos-borgonha',
    nome: 'The Castles of Burgundy',
    icone: '🏰',
    nomes: ['the castles of burgundy*', 'castles of burgundy*', 'os castelos da borgonha*'],
    bgg: [84876, 271320, 363622],
    regra: 'Mais pontos depois da 5ª fase.',
    desempate: 'Empate: menos espaços vazios no ducado.',
    linhas: [
      _trilha,
      LinhaPontos('amarelas', '📜', 'Peças amarelas de fim de jogo', dica: 'Some o que cada mosteiro pede.'),
      LinhaPontos('mercadorias', '📦', 'Mercadorias não vendidas', dica: '1 ponto cada.'),
      LinhaPontos('prata', '🪙', 'Pratas', dica: '1 ponto cada.'),
      LinhaPontos('trabalhadores', '👷', 'Trabalhadores', cada: 2),
    ],
  ),
  TabelaPontos(
    id: 'great-western-trail',
    nome: 'Great Western Trail',
    icone: '🐄',
    nomes: ['great western trail*'],
    bgg: [193738, 341169, 380607, 364011],
    regra: 'Mais pontos nas onze categorias.',
    linhas: [
      LinhaPontos('dinheiro', '💵', 'Dólares', cada: 5),
      LinhaPontos('predios', '🏠', 'Seus prédios no tabuleiro'),
      LinhaPontos('cidades', '🚉', 'Entregas nas cidades', dica: 'Pode dar negativo.'),
      LinhaPontos('estacoes', '🛤️', 'Estações com o seu disco'),
      LinhaPontos('perigos', '⚠️', 'Peças de perigo recolhidas'),
      LinhaPontos('gado', '🐄', 'Cartas de gado'),
      LinhaPontos('objetivos', '🎯', 'Cartas de objetivo', dica: 'Cumpridas somam; as outras tiram.'),
      LinhaPontos('chefes', '🎩', 'Peças de chefe de estação'),
      LinhaPontos('trabalhadores', '🤠', 'Trabalhadores no 5º ou 6º espaço', vale: 4),
      LinhaPontos('disco', '⚪', 'Liberou o disco de 3 pontos', vale: 3, simNao: true),
      LinhaPontos('mercado', '🔨', 'Ficha do mercado de trabalho', vale: 2, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'eclipse',
    nome: 'Eclipse',
    icone: '🌌',
    nomes: ['eclipse*'],
    bgg: [246900, 72125],
    regra: 'Mais pontos depois da 8ª rodada.',
    desempate: 'Empate: mais recursos guardados.',
    linhas: [
      LinhaPontos('reputacao', '🎖️', 'Peças de reputação', dica: 'Some o valor de cada uma (1 a 4).'),
      LinhaPontos('embaixadores', '🤝', 'Embaixadores', dica: '1 ponto cada.'),
      LinhaPontos('setores', '🪐', 'Setores controlados', dica: 'Some os pontos impressos.'),
      LinhaPontos('monolitos', '🗿', 'Monólitos', vale: 3),
      LinhaPontos('descobertas', '🔭', 'Descobertas guardadas como ponto', vale: 2),
      LinhaPontos('tecnologia', '🔬', 'Pontos das trilhas de tecnologia'),
      LinhaPontos('traidor', '🐍', 'Traidor', vale: -2, simNao: true),
      LinhaPontos('especie', '👽', 'Bônus da espécie'),
    ],
  ),
  TabelaPontos(
    id: 'scythe',
    nome: 'Scythe',
    icone: '🚜',
    nomes: ['scythe*'],
    bgg: [169786],
    regra: 'Mais moedas. A popularidade decide quanto vale cada coisa.',
    desempate: 'Empate: mais trabalhadores e unidades; depois, poder e popularidade.',
    linhas: [
      LinhaPontos('popularidade', '❤️', 'Popularidade', vale: 0,
          dica: 'De 0 a 6, 7 a 12 e 13 a 18: quanto mais alta, mais vale cada item abaixo.'),
      LinhaPontos('moedas', '🪙', 'Moedas na mão'),
      LinhaPontos('estrelas', '⭐', 'Estrelas colocadas', formula: _scytheEstrelas, dica: '3, 4 ou 5 cada.'),
      LinhaPontos('territorios', '🗺️', 'Territórios controlados', formula: _scytheTerritorios,
          dica: '2, 3 ou 4 cada. A Fábrica conta como 3 territórios.'),
      LinhaPontos('recursos', '📦', 'Recursos', formula: _scytheRecursos, dica: '1, 2 ou 3 por par.'),
      LinhaPontos('estruturas', '🏗️', 'Bônus de estruturas'),
    ],
  ),
  TabelaPontos(
    id: 'banquete-odin',
    nome: 'Um Banquete a Odin',
    icone: '🛶',
    nomes: ['um banquete a odin*', 'a feast for odin*'],
    bgg: [177736],
    regra: 'Mais pontos depois da última rodada.',
    linhas: [
      LinhaPontos('baleeiro', '🚣', 'Barcos baleeiros', vale: 3, secao: 'Navios'),
      LinhaPontos('knarr', '⛵', 'Knarrs', vale: 5),
      LinhaPontos('longship', '🛶', 'Dracares', vale: 8),
      LinhaPontos('emknarr', '🌊', 'Emigrações com knarr', vale: 18),
      LinhaPontos('emlong', '🌊', 'Emigrações com dracar', vale: 21),
      LinhaPontos('exploracao', '🗺️', 'Tabuleiros de exploração', secao: 'Terras e casas', dica: 'Some o valor impresso.'),
      LinhaPontos('galpao', '🛖', 'Galpões', vale: 8),
      LinhaPontos('pedra', '🏠', 'Casas de pedra', vale: 10),
      LinhaPontos('casalonga', '🏡', 'Casas longas', vale: 17),
      LinhaPontos('ovelha', '🐑', 'Ovelhas', vale: 2, secao: 'Animais e riqueza'),
      LinhaPontos('ovelhap', '🐑', 'Ovelhas prenhes', vale: 3),
      LinhaPontos('vaca', '🐄', 'Vacas', vale: 3),
      LinhaPontos('vacap', '🐄', 'Vacas prenhes', vale: 4),
      LinhaPontos('ocupacoes', '🃏', 'Ocupações'),
      LinhaPontos('prata', '🪙', 'Prata na reserva + renda final'),
      LinhaPontos('coroa', '👑', 'Coroa inglesa', vale: 2, simNao: true),
      LinhaPontos('buracos', '⬛', 'Pontos negativos à mostra', vale: -1),
      LinhaPontos('penalidade', '⚖️', 'Penalidades da assembleia', vale: -3),
    ],
  ),
  TabelaPontos(
    id: 'concordia',
    nome: 'Concordia',
    icone: '🏛️',
    nomes: ['concordia*'],
    bgg: [124361, 256916],
    regra: 'Cada carta multiplica o que o seu deus premia.',
    desempate: 'Empate: quem tem o Præfectus Magnus.',
    linhas: [
      LinhaPontos('vesta', '🪙', 'Vesta: dinheiro + valor das mercadorias', cada: 10),
      LinhaPontos('casasj', '🏠', 'Casas em cidades sem ser de tijolo', vale: 0, secao: 'O que você tem'),
      LinhaPontos('provincias', '🗺️', 'Províncias com casa sua', vale: 0),
      LinhaPontos('tipos', '📦', 'Tipos de mercadoria que produz', vale: 0),
      LinhaPontos('colonos', '🧍', 'Colonos no tabuleiro', vale: 0),
      LinhaPontos('jupiter', '⚡', 'Cartas de Júpiter', formula: _conJupiter, secao: 'Suas cartas', dica: '1 por casa, até 15 por carta.'),
      LinhaPontos('saturno', '🪐', 'Cartas de Saturno', formula: _conSaturno, dica: '1 por província.'),
      LinhaPontos('mercurio', '🕊️', 'Cartas de Mercúrio', formula: _conMercurio, dica: '2 por tipo de mercadoria.'),
      LinhaPontos('marte', '⚔️', 'Cartas de Marte', formula: _conMarte, dica: '2 por colono, até 12 por carta.'),
      LinhaPontos('minerva', '🦉', 'Pontos de Minerva', dica: 'Some o que cada especialista pede.'),
      LinhaPontos('concordia', '🕊️', 'Carta Concordia', vale: 7, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'orleans',
    nome: 'Orléans',
    icone: '⚜️',
    nomes: ['orleans*'],
    bgg: [164928, 171905, 420068],
    regra: 'Mais pontos depois de 18 rodadas.',
    desempate: 'Empate: mais avançado na trilha de desenvolvimento.',
    linhas: [
      LinhaPontos('moedas', '🪙', 'Moedas', dica: '1 ponto cada.'),
      LinhaPontos('brocado', '🧵', 'Brocados', vale: 5, secao: 'Mercadorias'),
      LinhaPontos('la', '🧶', 'Lãs', vale: 4),
      LinhaPontos('vinho', '🍷', 'Vinhos', vale: 3),
      LinhaPontos('queijo', '🧀', 'Queijos', vale: 2),
      LinhaPontos('grao', '🌾', 'Grãos'),
      LinhaPontos('nivel', '📈', 'Nível de desenvolvimento', vale: 0, secao: 'Desenvolvimento'),
      LinhaPontos('postos', '🏪', 'Postos comerciais', formula: _orleansPostos, dica: 'Cada um vale o seu nível.'),
      LinhaPontos('cidadaos', '🧑‍🤝‍🧑', 'Cidadãos', formula: _orleansCidadaos, dica: 'Cada um vale o seu nível.'),
    ],
  ),
  TabelaPontos(
    id: 'barrage',
    nome: 'Barrage',
    icone: '💧',
    nomes: ['barrage*'],
    bgg: [251247, 426268],
    regra: 'Mais pontos depois da 5ª rodada.',
    desempate: 'Empate: mais energia na última rodada.',
    linhas: [
      _trilha,
      LinhaPontos('objetivo', '🎯', 'Pontos da peça de objetivo', dica: '15, 10 e 5 para os três primeiros.'),
      LinhaPontos('recursos', '🚜', 'Escavadeiras + betoneiras + créditos', cada: 5),
      LinhaPontos('gotas', '💧', 'Gotas nas suas represas', dica: '1 ponto cada.'),
    ],
  ),
  TabelaPontos(
    id: 'everdell',
    nome: 'Everdell',
    icone: '🌳',
    nomes: ['everdell*'],
    bgg: [199792, 319422],
    regra: 'Mais pontos depois do outono.',
    desempate: 'Empate: mais eventos; depois, mais recursos.',
    linhas: [
      LinhaPontos('cartas', '🃏', 'Pontos impressos nas cartas'),
      LinhaPontos('roxas', '🟣', 'Bônus das cartas roxas (prosperidade)'),
      LinhaPontos('fichas', '⭐', 'Fichas de ponto', dica: 'Também as que estão sobre as cartas.'),
      LinhaPontos('jornada', '🥾', 'Jornada'),
      LinhaPontos('eventos', '🎉', 'Eventos'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'viticulture',
    nome: 'Viticulture',
    icone: '🍇',
    nomes: ['viticulture*'],
    bgg: [183394, 128621, 156455],
    regra: 'Alguém chega a 20 pontos, termina o ano, e ganha quem tiver mais.',
    desempate: 'Empate: mais liras; depois, o valor dos vinhos na adega.',
    linhas: [LinhaPontos('trilha', '🍷', 'Pontos na trilha'), _outros],
  ),
  TabelaPontos(
    id: 'puerto-rico',
    nome: 'Puerto Rico',
    icone: '⛵',
    nomes: ['puerto rico*'],
    bgg: [3076, 108687, 318985, 165332, 367272],
    regra: 'Mais pontos em embarques e prédios.',
    desempate: 'Empate: mais dinheiro + mercadorias.',
    linhas: [
      LinhaPontos('fichas', '⭐', 'Fichas de vitória'),
      LinhaPontos('predios', '🏠', 'Pontos impressos nos prédios'),
      LinhaPontos('grandes', '🏛️', 'Bônus dos prédios grandes', dica: 'Só dos que têm colono em cima.'),
    ],
  ),
  TabelaPontos(
    id: 'agricola',
    nome: 'Agricola',
    icone: '🌾',
    nomes: ['agricola', 'agricola edicao*', 'agricola special*', 'agricola 15'],
    bgg: [31260, 200680, 440147, 359999],
    regra: 'Mais pontos depois da 14ª rodada. O que falta tira ponto.',
    desempate: 'Empate: mais material de construção sobrando.',
    linhas: [
      LinhaPontos('campos', '🟫', 'Campos arados', degraus: [-1, -1, 1, 2, 3, 4], secao: 'Fazenda'),
      LinhaPontos('pastos', '🚧', 'Pastos cercados', degraus: [-1, 1, 2, 3, 4]),
      LinhaPontos('graos', '🌾', 'Grãos', degraus: [-1, 1, 1, 1, 2, 2, 3, 3, 4]),
      LinhaPontos('legumes', '🥕', 'Legumes', degraus: [-1, 1, 2, 3, 4]),
      LinhaPontos('ovelhas', '🐑', 'Ovelhas', degraus: [-1, 1, 1, 1, 2, 2, 3, 3, 4], secao: 'Animais'),
      LinhaPontos('javalis', '🐗', 'Javalis', degraus: [-1, 1, 1, 2, 2, 3, 3, 4]),
      LinhaPontos('vacas', '🐄', 'Vacas', degraus: [-1, 1, 2, 2, 3, 3, 4]),
      LinhaPontos('vazios', '⬜', 'Espaços vazios da fazenda', vale: -1, secao: 'Casa e família'),
      LinhaPontos('estabulos', '🏚️', 'Estábulos dentro de pasto', dica: '1 ponto cada.'),
      LinhaPontos('barro', '🧱', 'Cômodos de barro', dica: '1 ponto cada.'),
      LinhaPontos('pedra', '🪨', 'Cômodos de pedra', vale: 2),
      LinhaPontos('familia', '👨‍👩‍👧', 'Pessoas da família', vale: 3),
      LinhaPontos('cartas', '🃏', 'Pontos das cartas', secao: 'Cartas'),
      LinhaPontos('bonus', '➕', 'Bônus das cartas'),
      LinhaPontos('mendigo', '🥣', 'Cartas de mendicância', vale: -3),
    ],
  ),
  TabelaPontos(
    id: 'lisboa',
    nome: 'Lisboa',
    icone: '🌊',
    nomes: ['lisboa'],
    bgg: [161533],
    regra: 'Mais perucas.',
    linhas: [
      LinhaPontos('trilha', '🎭', 'Perucas na trilha'),
      LinhaPontos('navios', '🚢', 'Tamanho dos cascos dos navios', dica: 'Some todos.'),
      LinhaPontos('entulho', '🧱', 'Conjuntos de entulho', vale: 3),
      LinhaPontos('ouro', '🟡', 'Lojas de ouro', premios: [3, 2, 1], secao: 'Lojas'),
      LinhaPontos('ferramenta', '🔧', 'Lojas de ferramentas', premios: [6, 3, 1]),
      LinhaPontos('livro', '📚', 'Lojas de livros', premios: [9, 6, 3]),
      LinhaPontos('tecido', '🧵', 'Lojas de tecido', premios: [9, 6, 3]),
      LinhaPontos('reis', '🪙', 'Réis (dinheiro + influência)', cada: 5, secao: 'Fim do jogo'),
      LinhaPontos('decretos', '📜', 'Decretos cumpridos'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'obsession',
    nome: 'Obsession',
    icone: '🎩',
    nomes: ['obsession*'],
    bgg: [231733],
    regra: 'Mais pontos nas categorias do bloco.',
    linhas: [
      LinhaPontos('melhorias', '🏡', 'Peças de melhoria'),
      LinhaPontos('nobres', '👒', 'Cartas de convidados', dica: 'Some positivos e negativos.'),
      LinhaPontos('objetivos', '🎯', 'Objetivos cumpridos'),
      LinhaPontos('reputacao', '🎖️', 'Pontos da reputação'),
      LinhaPontos('criados', '🤵', 'Criados', vale: 2),
      LinhaPontos('dinheiro', '💷', 'Dinheiro', cada: 200),
      LinhaPontos('cortejo', '💍', 'Cartas de vitória (cortejo e Fairchild)'),
    ],
  ),
  TabelaPontos(
    id: 'grand-austria-hotel',
    nome: 'Grand Austria Hotel',
    icone: '🏨',
    nomes: ['grand austria hotel*'],
    bgg: [182874],
    regra: 'Mais pontos depois da 7ª rodada.',
    linhas: [
      _trilha,
      LinhaPontos('quartos', '🛏️', 'Quartos ocupados', dica: 'Some os pontos de cada andar.'),
      LinhaPontos('funcionarios', '🤵', 'Funcionários de fim de jogo'),
      LinhaPontos('politica', '📜', 'Cartas de política'),
      LinhaPontos('sobras', '🪙', 'Coroas, pratos e bebidas que sobraram'),
      LinhaPontos('hospedes', '🧳', 'Hóspedes ainda no café', vale: -5),
    ],
  ),
  TabelaPontos(
    id: 'clas-da-caledonia',
    nome: 'Clãs da Caledônia',
    icone: '🥃',
    nomes: ['clas da caledonia*', 'clans of caledonia*'],
    bgg: [216132, 458332],
    regra: 'Mais pontos depois da 5ª rodada.',
    desempate: 'Empate: mais dinheiro sobrando.',
    linhas: [
      LinhaPontos('gloria', '🏁', 'Passos na trilha de glória'),
      LinhaPontos('basicos', '🐑', 'Bens básicos', dica: '1 ponto cada.'),
      LinhaPontos('processados', '🧀', 'Bens processados', vale: 2),
      LinhaPontos('dinheiro', '💷', 'Dinheiro', cada: 10),
      LinhaPontos('lupulo', '🌿', 'Lúpulos importados', dica: '1 ponto cada.'),
      LinhaPontos('comum', '📦', 'Importados mais comuns', vale: 3, secao: 'Algodão, tabaco e cana'),
      LinhaPontos('medio', '📦', 'Importados do meio', vale: 4),
      LinhaPontos('raro', '💎', 'Importados mais raros', vale: 5),
      LinhaPontos('contratos', '📜', 'Bônus de contratos e povoados', secao: 'Bônus'),
    ],
  ),
  TabelaPontos(
    id: 'paladinos',
    nome: 'Paladinos do Reino Ocidental',
    icone: '🛡️',
    nomes: ['paladinos do reino ocidental*', 'paladins of the west kingdom*'],
    bgg: [266810],
    regra: 'Mais pontos depois da 7ª rodada.',
    desempate: 'Empate: mais pontos em ordens do rei; depois, menos suspeita.',
    linhas: [
      LinhaPontos('ordens', '👑', 'Ordens do rei'),
      LinhaPontos('atributos', '📈', 'Fé, força e influência', dica: 'Some os pontos das três trilhas.'),
      LinhaPontos('tabuleiro', '🏰', 'Obras no seu tabuleiro',
          dica: 'Desenvolver, comissionar, fortificar, guarnecer e absolver: some o que foi liberado.'),
      LinhaPontos('dividas', '📜', 'Dívidas (pagas e por pagar)'),
      LinhaPontos('trincas', '🪙', 'Pratas + provisões', cada: 3),
      LinhaPontos('convertidos', '⚔️', 'Forasteiros convertidos'),
    ],
  ),
  TabelaPontos(
    id: 'arquitetos',
    nome: 'Arquitetos do Reino Ocidental',
    icone: '⛪',
    nomes: ['arquitetos do reino ocidental*', 'architects of the west kingdom*'],
    bgg: [236457],
    regra: 'Mais pontos quando a guilda enche.',
    desempate: 'Empate: mais virtude; depois, mais prata.',
    linhas: [
      LinhaPontos('predios', '🏠', 'Prédios construídos', dica: 'Com os bônus de fim de jogo.'),
      LinhaPontos('catedral', '⛪', 'Pontos da catedral'),
      LinhaPontos('virtude', '😇', 'Pontos da virtude', dica: 'Pode ser negativo.'),
      LinhaPontos('dividas', '📜', 'Dívidas por pagar', vale: -2),
      LinhaPontos('ouro', '🟡', 'Ouro + mármore', dica: '1 ponto cada.'),
      LinhaPontos('prata', '🪙', 'Prata', cada: 10),
      LinhaPontos('presos', '⛓️', 'Trabalhadores presos', vale: -1, cada: 2),
    ],
  ),
  TabelaPontos(
    id: 'viscondes',
    nome: 'Viscondes do Reino Ocidental',
    icone: '🏇',
    nomes: ['viscondes do reino ocidental*', 'viscounts of the west kingdom*'],
    bgg: [296151],
    regra: 'Mais pontos depois da pobreza ou da prosperidade.',
    linhas: [
      LinhaPontos('predios', '🏠', 'Prédios construídos'),
      LinhaPontos('castelo', '🏰', 'Trabalhadores no castelo'),
      LinhaPontos('manuscritos', '📖', 'Manuscritos', dica: 'Com os conjuntos de fitas.'),
      LinhaPontos('lider', '👑', 'Líder do castelo e cartas de clérigo'),
      LinhaPontos('dividas', '📜', 'Dívidas por pagar', vale: -2),
      LinhaPontos('escrituras', '📃', 'Escrituras adquiridas', dica: '1 ponto cada.'),
      LinhaPontos('aprovadas', '✅', 'Escrituras aprovadas', vale: 3),
      LinhaPontos('pobreza', '🥖', 'Pobreza: escrituras viradas', premios: [12, 8, 4], dica: 'Só se a carta da pobreza saiu.'),
      LinhaPontos('prosperidade', '💰', 'Prosperidade: dívidas viradas', premios: [12, 8, 4], dica: 'Só se a carta da prosperidade saiu.'),
    ],
  ),
  TabelaPontos(
    id: 'invasores',
    nome: 'Invasores do Mar do Norte',
    icone: '⚓',
    nomes: ['invasores do mar do norte*', 'raiders of the north sea*'],
    bgg: [170042],
    regra: 'Mais pontos depois da última rodada.',
    linhas: [
      _trilha,
      LinhaPontos('valquirias', '🕊️', 'Pontos da trilha das valquírias'),
      LinhaPontos('arsenal', '🛡️', 'Pontos da trilha do arsenal'),
      LinhaPontos('oferendas', '🔥', 'Peças de oferenda'),
      LinhaPontos('tripulacao', '🧔', 'Tripulação que dá pontos'),
      LinhaPontos('metal', '🟡', 'Ouro + ferro', dica: '1 ponto cada.'),
      LinhaPontos('gado', '🐄', 'Gado', cada: 2),
    ],
  ),
  TabelaPontos(
    id: 'five-tribes',
    nome: 'Five Tribes',
    icone: '🐪',
    nomes: ['five tribes*'],
    bgg: [157354],
    regra: 'Mais pontos no sultanato.',
    linhas: [
      LinhaPontos('moedas', '🪙', 'Moedas de ouro'),
      LinhaPontos('vizires', '🟡', 'Vizires (amarelos)', formula: _vizires, dica: '1 cada, mais 10 por rival que tiver menos que você.'),
      LinhaPontos('ancioes', '⚪', 'Anciões (brancos)', vale: 2),
      LinhaPontos('djinns', '🧞', 'Pontos dos djinns'),
      LinhaPontos('palmeiras', '🌴', 'Palmeiras nas suas peças', vale: 3),
      LinhaPontos('palacios', '🕌', 'Palácios nas suas peças', vale: 5),
      LinhaPontos('pecas', '🐪', 'Peças com o seu camelo', dica: 'Some o valor de cada uma.'),
      LinhaPontos('serie1', '🧺', 'Mercadorias diferentes: 1ª série', degraus: _mercadorias, secao: 'Mercadorias'),
      LinhaPontos('serie2', '🧺', '2ª série', degraus: _mercadorias),
      LinhaPontos('serie3', '🧺', '3ª série', degraus: _mercadorias),
    ],
  ),
  TabelaPontos(
    id: 'lords-of-waterdeep',
    nome: 'Lords of Waterdeep',
    icone: '🏙️',
    nomes: ['lords of waterdeep*'],
    bgg: [110327],
    regra: 'Mais pontos depois da 8ª rodada.',
    desempate: 'Empate: mais ouro.',
    linhas: [
      _trilha,
      LinhaPontos('aventureiros', '🧝', 'Aventureiros que sobraram', dica: '1 ponto cada.'),
      LinhaPontos('ouro', '🪙', 'Ouro', cada: 2),
      LinhaPontos('missoes', '📜', 'Missões que o seu lorde premia', vale: 4, dica: 'Se o lorde premia prédios, use a linha de baixo.'),
      LinhaPontos('predios', '🏠', 'Prédios (lorde dos prédios)', vale: 6),
    ],
  ),
  TabelaPontos(
    id: 'stone-age',
    nome: 'Stone Age',
    icone: '🦣',
    nomes: ['stone age*'],
    bgg: [34635, 260678],
    regra: 'Mais pontos depois da pontuação final.',
    linhas: [
      _trilha,
      LinhaPontos('verdes1', '🟢', 'Cartas verdes diferentes: 1º conjunto', formula: _verdes1, secao: 'Cartas de civilização', dica: 'Quantidade vezes ela mesma.'),
      LinhaPontos('verdes2', '🟢', 'Cartas verdes diferentes: 2º conjunto', formula: _verdes2),
      LinhaPontos('agricultores', '🌾', 'Agricultores nas cartas', formula: _agricultores),
      LinhaPontos('agricultura', '🚜', 'Nível de agricultura', vale: 0),
      LinhaPontos('artesaos', '🔨', 'Artesãos nas cartas', formula: _artesaos),
      LinhaPontos('ferramentas', '🪓', 'Valor das ferramentas', vale: 0),
      LinhaPontos('construtores', '🧱', 'Construtores nas cartas', formula: _construtores),
      LinhaPontos('cabanas', '🛖', 'Cabanas construídas', vale: 0),
      LinhaPontos('xamas', '🧙', 'Xamãs nas cartas', formula: _xamas),
      LinhaPontos('pessoas', '🧍', 'Pessoas na sua tribo', vale: 0),
      LinhaPontos('recursos', '🪵', 'Recursos que sobraram', secao: 'Sobras', dica: '1 ponto cada. Comida não conta.'),
    ],
  ),
  TabelaPontos(
    id: 'race-galaxy',
    nome: 'Race for the Galaxy',
    icone: '🛰️',
    nomes: ['race for the galaxy*', 'roll for the galaxy*'],
    bgg: [28143, 132531],
    regra: 'Mais pontos quando alguém completa 12 cartas ou as fichas acabam.',
    linhas: [
      LinhaPontos('mundos', '🪐', 'Pontos dos mundos'),
      LinhaPontos('desenv', '🔬', 'Pontos dos desenvolvimentos'),
      LinhaPontos('fichas', '⭐', 'Fichas de vitória'),
      LinhaPontos('seis', '6️⃣', 'Bônus dos desenvolvimentos de custo 6'),
    ],
  ),
  TabelaPontos(
    id: 'beyond-the-sun',
    nome: 'Beyond the Sun',
    icone: '☀️',
    nomes: ['beyond the sun*'],
    bgg: [317985],
    regra: 'Mais pontos depois de 4 conquistas (3 com 2 ou 3 jogadores).',
    linhas: [
      LinhaPontos('t1', '1️⃣', 'Tecnologias de nível 1'),
      LinhaPontos('t2', '2️⃣', 'Tecnologias de nível 2', vale: 2),
      LinhaPontos('t3', '3️⃣', 'Tecnologias de nível 3', vale: 3),
      LinhaPontos('t4', '4️⃣', 'Pontos das tecnologias de nível 4'),
      LinhaPontos('automacao', '🤖', 'Pontos da automação'),
      LinhaPontos('sistemas', '🪐', 'Sistemas colonizados'),
      LinhaPontos('postos', '🛰️', 'Postos sem colonizar', dica: '1 ponto cada.'),
      LinhaPontos('conquistas', '🏆', 'Conquistas'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'wyrmspan',
    nome: 'Wyrmspan',
    icone: '🐲',
    nomes: ['wyrmspan*'],
    bgg: [410201],
    regra: 'Mais pontos depois da 4ª rodada.',
    linhas: [
      LinhaPontos('guilda', '🏅', 'Marcadores na guilda'),
      LinhaPontos('dragoes', '🐲', 'Pontos impressos nos dragões'),
      LinhaPontos('habilidades', '✨', 'Habilidades de fim de jogo'),
      LinhaPontos('ovos', '🥚', 'Ovos', dica: '1 ponto cada.'),
      LinhaPontos('recursos', '🥩', 'Recursos guardados em cartas', dica: '1 ponto cada.'),
      LinhaPontos('embaixo', '🎴', 'Dragões guardados embaixo', dica: '1 ponto cada.'),
      LinhaPontos('objetivos', '🎯', 'Objetivos públicos'),
      LinhaPontos('moedas', '🪙', 'Moedas', dica: '1 ponto cada.'),
      LinhaPontos('sobras', '📦', 'Recursos e cartas que sobraram', cada: 4),
    ],
  ),
  TabelaPontos(
    id: 'lorenzo',
    nome: 'Lorenzo il Magnifico',
    icone: '🎨',
    nomes: ['lorenzo il magnifico*'],
    bgg: [203993, 338476],
    regra: 'Mais pontos depois da 6ª rodada.',
    linhas: [
      _trilha,
      LinhaPontos('territorios', '🟢', 'Cartas de território', degraus: [0, 0, 0, 1, 4, 10, 20]),
      LinhaPontos('personagens', '🔵', 'Cartas de personagem', degraus: [0, 1, 3, 6, 10, 15, 21]),
      LinhaPontos('empreendimentos', '🟣', 'Pontos dos empreendimentos'),
      LinhaPontos('militar', '⚔️', 'Pontos militares', premios: [5, 2], empate: Empate.cheioSemSegundo),
      LinhaPontos('recursos', '📦', 'Recursos somados', cada: 5),
      LinhaPontos('excomunhao', '⛔', 'Perdidos por excomunhão', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'ra',
    nome: 'Ra',
    icone: '☀️',
    nomes: ['ra'],
    bgg: [12],
    regra: 'Mais pontos depois de três épocas.',
    rodadas: 3,
    nomeRodada: 'Época',
    linhas: [
      LinhaPontos('deuses', '🐺', 'Deuses', vale: 2),
      LinhaPontos('faraos', '👑', 'Faraós', formula: _faraos, dica: 'Quem tem mais ganha 5; quem tem menos perde 2.'),
      LinhaPontos('nilo', '🌊', 'Peças do Nilo', formula: _nilo, dica: '1 cada, só se você tiver uma enchente.'),
      LinhaPontos('enchentes', '💧', 'Enchentes', dica: '1 ponto cada.'),
      LinhaPontos('civilizacao', '📜', 'Civilizações diferentes', degraus: [-5, 0, 0, 5, 10, 15]),
      LinhaPontos('ouro', '🟡', 'Ouros', vale: 3),
      LinhaPontos('monumentos', '🗿', 'Monumentos diferentes', degraus: [0, 1, 2, 3, 4, 5, 6, 10, 15], soFinal: true),
      LinhaPontos('trios', '🗿', 'Conjuntos de 3 monumentos iguais', vale: 5, soFinal: true),
      LinhaPontos('quadras', '🗿', 'Conjuntos de 4 iguais', vale: 10, soFinal: true),
      LinhaPontos('quinas', '🗿', 'Conjuntos de 5 iguais', vale: 15, soFinal: true),
      LinhaPontos('sois', '☀️', 'Soma dos seus sóis', soFinal: true, formula: _sois, dica: 'A maior soma ganha 5; a menor perde 5.'),
    ],
  ),
  TabelaPontos(
    id: 'nidavellir',
    nome: 'Nidavellir',
    icone: '⛏️',
    nomes: ['nidavellir*'],
    bgg: [293014],
    regra: 'Mais bravura no exército de anões.',
    linhas: [
      LinhaPontos('ferreiros', '🔨', 'Graduações de ferreiros', formula: _ferreiros, dica: '3, 7, 12, 18, 25...'),
      LinhaPontos('cacadores', '🏹', 'Graduações de caçadores', formula: _cacadores, dica: 'Quantidade vezes ela mesma.'),
      LinhaPontos('exploradores', '🧭', 'Soma dos exploradores'),
      LinhaPontos('mineiros', '⛏️', 'Soma dos mineiros', formula: _mineiros, dica: 'Vezes a quantidade de mineiros.'),
      LinhaPontos('qmineiros', '⛏️', 'Quantos mineiros', vale: 0),
      LinhaPontos('guerreiros', '⚔️', 'Soma dos guerreiros', dica: 'Quem tem mais graduações soma também a sua maior moeda, na linha de baixo.'),
      LinhaPontos('maioria', '🪙', 'Maior moeda (só quem lidera em guerreiros)'),
      LinhaPontos('moedas', '💰', 'Soma das moedas'),
      LinhaPontos('herois', '🦸', 'Heróis e distinções'),
    ],
  ),
  TabelaPontos(
    id: 'root',
    nome: 'Root',
    icone: '🦝',
    nomes: ['root'],
    bgg: [237182],
    regra: 'Ganha quem chegar primeiro a 30 pontos, ou cumprir uma carta de dominância.',
    comoVence: ['30 pontos', 'Dominância'],
    linhas: [LinhaPontos('pontos', '🏁', 'Pontos na trilha')],
  ),
  TabelaPontos(
    id: 'el-grande',
    nome: 'El Grande',
    icone: '🏰',
    nomes: ['el grande*'],
    bgg: [93, 171908, 147170],
    regra: 'Mais pontos depois da 3ª pontuação geral.',
    rodadas: 3,
    nomeRodada: 'Pontuação',
    linhas: [
      LinhaPontos('regioes', '🗺️', 'Pontos das regiões'),
      LinhaPontos('rei', '👑', 'Maioria na região do rei', vale: 2, simNao: true),
      LinhaPontos('grande', '🏇', 'Maioria na sua região natal', vale: 2, simNao: true),
      LinhaPontos('outros', '➕', 'Pontos entre as pontuações'),
    ],
  ),
  TabelaPontos(
    id: 'blood-rage',
    nome: 'Blood Rage',
    icone: '🪓',
    nomes: ['blood rage*'],
    bgg: [170216],
    regra: 'Mais glória depois do Ragnarök.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Glória já na trilha'),
      LinhaPontos('atributos4', '💪', 'Atributos no 4º ou 5º nível', vale: 10),
      LinhaPontos('atributos6', '🔥', 'Atributos no último nível', vale: 20),
    ],
  ),
  TabelaPontos(
    id: 'parks',
    nome: 'PARKS',
    icone: '🏞️',
    nomes: ['parks*'],
    bgg: [266524],
    regra: 'Mais pontos depois da 4ª estação.',
    desempate: 'Empate: mais parques visitados.',
    linhas: [
      LinhaPontos('parques', '🏞️', 'Pontos dos parques'),
      LinhaPontos('fotos', '📷', 'Fotos', dica: '1 ponto cada.'),
      LinhaPontos('ano', '📅', 'Bônus da carta de ano'),
      LinhaPontos('primeiro', '🥾', 'Marcador de primeiro caminhante', simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'earth',
    nome: 'Earth',
    icone: '🌎',
    nomes: ['earth'],
    bgg: [350184],
    regra: 'Mais pontos no ecossistema.',
    desempate: 'Empate: mais solo.',
    linhas: [
      LinhaPontos('cartas', '🃏', 'Pontos das cartas, ilha e clima'),
      LinhaPontos('eventos', '⚡', 'Pontos dos eventos', dica: 'Pode ser negativo.'),
      LinhaPontos('composto', '🪱', 'Cartas no composto', dica: '1 ponto cada.'),
      LinhaPontos('brotos', '🌱', 'Brotos', dica: '1 ponto cada.'),
      LinhaPontos('troncos', '🌳', 'Troncos e copas', dica: '1 por tronco; com a copa, o valor dela.'),
      LinhaPontos('terrenos', '⛰️', 'Terrenos de fim de jogo'),
      LinhaPontos('ecossistemas', '🌿', 'Ecossistemas'),
      LinhaPontos('fauna', '🦌', 'Fauna'),
      LinhaPontos('primeiro', '🏝️', 'Bônus de completar a ilha primeiro'),
    ],
  ),
  TabelaPontos(
    id: 'suburbia',
    nome: 'Suburbia',
    icone: '🏘️',
    nomes: ['suburbia*'],
    bgg: [123260, 267367],
    regra: 'Maior população.',
    linhas: [
      LinhaPontos('populacao', '👨‍👩‍👧', 'População na trilha'),
      LinhaPontos('metas', '🎯', 'Bônus das metas', dica: 'Empate na meta: ninguém ganha.'),
      LinhaPontos('dinheiro', '💵', 'Dinheiro', cada: 5),
    ],
  ),
  TabelaPontos(
    id: 'castelos-ludwig',
    nome: 'Castles of Mad King Ludwig',
    icone: '🏰',
    nomes: ['castles of mad king ludwig*'],
    bgg: [155426],
    regra: 'Mais pontos no castelo.',
    linhas: [
      _trilha,
      LinhaPontos('favores', '👑', 'Favores do rei'),
      LinhaPontos('bonus', '🃏', 'Cartas de bônus'),
      LinhaPontos('dinheiro', '🪙', 'Dinheiro (em milhares)', cada: 10),
    ],
  ),
  TabelaPontos(
    id: 'red-cathedral',
    nome: 'The Red Cathedral',
    icone: '⛪',
    nomes: ['the red cathedral*'],
    bgg: [227224],
    regra: 'Mais prestígio na catedral.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Prestígio na trilha'),
      LinhaPontos('torres', '⛪', 'Pontos das torres'),
      LinhaPontos('sobras', '📦', 'Materiais + rublos', cada: 5),
    ],
  ),
  TabelaPontos(
    id: 'dinosaur-island',
    nome: 'Ilha dos Dinossauros',
    icone: '🦖',
    nomes: ['ilha dos dinossauros*', 'dinosaur island*'],
    bgg: [221194, 454423],
    regra: 'Mais pontos no parque.',
    linhas: [
      _trilha,
      LinhaPontos('atracoes', '🎢', 'Atrações'),
      LinhaPontos('dinos', '🦖', 'Dinossauros', dica: 'Pontos do cercado vezes os dinossauros nele. Some tudo.'),
      LinhaPontos('vazios', '🚧', 'Cercados vazios', vale: -10),
      LinhaPontos('objetivos', '🎯', 'Objetivos'),
      LinhaPontos('dinheiro', '💵', 'Dinheiro', cada: 5),
    ],
  ),
  TabelaPontos(
    id: 'clank',
    nome: 'Clank!',
    icone: '🐉',
    nomes: ['clank*'],
    bgg: [201808, 365717, 233371, 266507],
    regra: 'Mais pontos entre quem escapou, ou foi salvo, com um artefato.',
    linhas: [
      LinhaPontos('artefato', '🏺', 'Artefatos'),
      LinhaPontos('maestria', '🎖️', 'Escapou da masmorra', vale: 20, simNao: true),
      LinhaPontos('fichas', '💎', 'Segredos, ídolos e outras fichas'),
      LinhaPontos('ouro', '🪙', 'Ouro', dica: '1 ponto cada.'),
      LinhaPontos('cartas', '🃏', 'Pontos das cartas do baralho'),
    ],
  ),
  TabelaPontos(
    id: 'pax-pamir',
    nome: 'Pax Pamir',
    icone: '🕌',
    nomes: ['pax pamir*'],
    bgg: [256960],
    regra: 'Mais pontos depois da última checagem, ou 4 à frente antes disso.',
    linhas: [LinhaPontos('trilha', '🏁', 'Pontos na trilha')],
  ),
  TabelaPontos(
    id: 'le-havre',
    nome: 'Le Havre',
    icone: '🚢',
    nomes: ['le havre*'],
    bgg: [35677],
    regra: 'Maior fortuna, em francos.',
    linhas: [
      LinhaPontos('dinheiro', '💶', 'Francos'),
      LinhaPontos('predios', '🏭', 'Valor dos prédios'),
      LinhaPontos('navios', '🚢', 'Valor dos navios'),
      LinhaPontos('bonus', '🏛️', 'Bônus de prédios'),
      LinhaPontos('emprestimos', '📜', 'Empréstimos', vale: -7),
    ],
  ),
  TabelaPontos(
    id: 'gallerist',
    nome: 'The Gallerist',
    icone: '🖼️',
    nomes: ['the gallerist*'],
    bgg: [125153],
    regra: 'Mais dinheiro.',
    linhas: [
      LinhaPontos('dinheiro', '💶', 'Dinheiro'),
      LinhaPontos('influencia', '📣', 'Dinheiro da influência'),
      LinhaPontos('obras', '🖼️', 'Valor das obras expostas'),
      LinhaPontos('objetivos', '🎯', 'Cartas de curador e marchand'),
      LinhaPontos('mercado', '🌍', 'Mercado internacional'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'tapestry',
    nome: 'Tapestry',
    icone: '🧵',
    nomes: ['tapestry*'],
    bgg: [286096],
    regra: 'Mais pontos quando todos terminam a 5ª renda.',
    linhas: [_trilha, _outros],
  ),
  TabelaPontos(
    id: 'apiary',
    nome: 'Apiary',
    icone: '🐝',
    nomes: ['apiary*'],
    bgg: [400314],
    regra: 'Mais pontos na colmeia.',
    linhas: [
      _trilha,
      LinhaPontos('sementes', '🌱', 'Cartas de semente plantadas'),
      LinhaPontos('fazendas', '🌼', 'Fazendas', dica: '1 ponto cada.'),
      LinhaPontos('recrutas', '🐝', 'Recrutas e desenvolvimentos'),
      LinhaPontos('esculturas', '🗿', 'Esculturas'),
      LinhaPontos('rainha', '👑', 'Favor da rainha'),
      LinhaPontos('colmeia', '🍯', 'Colmeia e quadros cheios', vale: 8, dica: 'O tapete e cada quadro cheio valem 8.'),
      LinhaPontos('hibernacao', '💤', 'Maiorias da hibernação'),
      LinhaPontos('faccao', '🚀', 'Habilidade da facção'),
    ],
  ),
  TabelaPontos(
    id: 'ethnos',
    nome: 'Ethnos',
    icone: '🧝',
    nomes: ['ethnos*'],
    bgg: [206718],
    regra: 'Mais glória depois de 3 eras (2 com 2 ou 3 jogadores).',
    rodadas: 3,
    nomeRodada: 'Era',
    linhas: [
      LinhaPontos('reinos', '🏰', 'Glória dos reinos'),
      LinhaPontos('bandos', '⚔️', 'Glória dos bandos'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'abyss',
    nome: 'Abyss',
    icone: '🐙',
    nomes: ['abyss*'],
    bgg: [155987],
    regra: 'Mais influência no abismo.',
    linhas: [
      LinhaPontos('lordes', '👑', 'Influência dos lordes'),
      LinhaPontos('locais', '🏛️', 'Pontos dos locais'),
      LinhaPontos('aliados', '🐚', 'Aliado mais forte de cada raça', dica: 'Some os federados, um por raça.'),
      LinhaPontos('monstros', '🦑', 'Fichas de monstro'),
    ],
  ),
];

// ------------------------------------------------------------------ família

const _familia = <TabelaPontos>[
  TabelaPontos(
    id: 'catan',
    nome: 'Catan',
    icone: '🐑',
    nomes: ['catan*', 'colonizadores de catan*', 'os colonizadores de catan*'],
    bgg: [13],
    regra: 'Ganha quem chegar a 10 pontos na própria vez.',
    linhas: [
      LinhaPontos('aldeias', '🏠', 'Aldeias', dica: '1 ponto cada.'),
      LinhaPontos('cidades', '🏙️', 'Cidades', vale: 2),
      LinhaPontos('estrada', '🛣️', 'Maior estrada', vale: 2, simNao: true),
      LinhaPontos('exercito', '⚔️', 'Maior exército', vale: 2, simNao: true),
      LinhaPontos('cartas', '🃏', 'Cartas de ponto', dica: '1 ponto cada.'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'carcassonne',
    nome: 'Carcassonne',
    icone: '🏰',
    nomes: ['carcassonne*'],
    bgg: [822, 142057, 141007, 164127, 140711, 141008, 230914, 364405, 329954, 89952],
    regra: 'Mais pontos quando as peças acabam.',
    linhas: [
      LinhaPontos('trilha', '🏁', 'Pontos já na trilha', secao: 'Durante o jogo'),
      LinhaPontos('estradas', '🛣️', 'Peças em estradas incompletas', secao: 'Fim do jogo', dica: '1 ponto por peça.'),
      LinhaPontos('cidades', '🏰', 'Peças + brasões em cidades incompletas', dica: '1 ponto cada.'),
      LinhaPontos('mosteiros', '⛪', 'Mosteiros incompletos', dica: '1 pelo mosteiro e 1 por peça em volta.'),
      LinhaPontos('campos', '🌾', 'Cidades completas nos seus campos', vale: 3),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'ticket-to-ride',
    nome: 'Ticket to Ride',
    icone: '🚂',
    nomes: ['ticket to ride*'],
    bgg: [9209, 160069],
    regra: 'Mais pontos em rotas e bilhetes.',
    desempate: 'Empate: mais bilhetes completos; depois, a maior rota.',
    linhas: [
      LinhaPontos('r1', '🚃', 'Rotas de 1 vagão', secao: 'Rotas construídas'),
      LinhaPontos('r2', '🚃', 'Rotas de 2 vagões', vale: 2),
      LinhaPontos('r3', '🚃', 'Rotas de 3 vagões', vale: 4),
      LinhaPontos('r4', '🚃', 'Rotas de 4 vagões', vale: 7),
      LinhaPontos('r5', '🚃', 'Rotas de 5 vagões', vale: 10),
      LinhaPontos('r6', '🚂', 'Rotas de 6 vagões', vale: 15),
      LinhaPontos('completos', '🎫', 'Bilhetes completos', secao: 'Bilhetes', dica: 'Some os pontos.'),
      LinhaPontos('perdidos', '❌', 'Bilhetes incompletos', vale: -1, dica: 'Some os pontos: o app subtrai.'),
      LinhaPontos('maior', '🛤️', 'Vagões da sua maior rota contínua', premios: [10], empate: Empate.cheio),
    ],
  ),
  TabelaPontos(
    id: 'ticket-to-ride-europa',
    nome: 'Ticket to Ride: Europa',
    icone: '🚄',
    nomes: ['ticket to ride europa*', 'ticket to ride europe*'],
    bgg: [14996],
    regra: 'Mais pontos em rotas, bilhetes e estações.',
    desempate: 'Empate: mais bilhetes completos; depois, menos estações usadas.',
    linhas: [
      LinhaPontos('r1', '🚃', 'Rotas de 1 vagão', secao: 'Rotas construídas'),
      LinhaPontos('r2', '🚃', 'Rotas de 2 vagões', vale: 2),
      LinhaPontos('r3', '🚃', 'Rotas de 3 vagões', vale: 4),
      LinhaPontos('r4', '🚃', 'Rotas de 4 vagões', vale: 7),
      LinhaPontos('r6', '🚂', 'Rotas de 6 vagões', vale: 15),
      LinhaPontos('r8', '🚄', 'Rotas de 8 vagões', vale: 21),
      LinhaPontos('completos', '🎫', 'Bilhetes completos', secao: 'Bilhetes', dica: 'Some os pontos.'),
      LinhaPontos('perdidos', '❌', 'Bilhetes incompletos', vale: -1, dica: 'Some os pontos: o app subtrai.'),
      LinhaPontos('estacoes', '🚉', 'Estações que sobraram', vale: 4),
      LinhaPontos('maior', '🛤️', 'Vagões da sua maior rota contínua', premios: [10], empate: Empate.cheio),
    ],
  ),
  TabelaPontos(
    id: '7-wonders',
    nome: '7 Wonders',
    icone: '🏺',
    nomes: ['7 wonders*'],
    bgg: [68448, 316377],
    regra: 'Mais pontos depois da 3ª era.',
    desempate: 'Empate: mais moedas.',
    linhas: [
      LinhaPontos('maravilha', '🔺', 'Maravilha'),
      LinhaPontos('moedas', '🪙', 'Moedas', cada: 3),
      LinhaPontos('militar', '⚔️', 'Conflitos militares', dica: 'Vitórias menos derrotas.'),
      LinhaPontos('azuis', '🔵', 'Cartas azuis'),
      LinhaPontos('amarelas', '🟡', 'Cartas amarelas'),
      LinhaPontos('roxas', '🟣', 'Guildas (roxas)'),
      LinhaPontos('compasso', '📐', 'Compassos', formula: _compasso, secao: 'Ciência (verdes)',
          dica: 'Quantidade vezes ela mesma. Símbolo coringa: some no que render mais.'),
      LinhaPontos('engrenagem', '⚙️', 'Engrenagens', formula: _engrenagem),
      LinhaPontos('tabua', '📜', 'Tábuas', formula: _tabua),
      LinhaPontos('trincas', '🧮', 'Trincas de símbolos', automatica: true, formula: _trincas, dica: '7 pontos por trinca diferente.'),
    ],
  ),
  TabelaPontos(
    id: '7-wonders-duel',
    nome: '7 Wonders Duel',
    icone: '⚱️',
    nomes: ['7 wonders duel*'],
    bgg: [173346],
    regra: 'Vitória militar, científica, ou mais pontos depois da 3ª era.',
    desempate: 'Empate: mais pontos nas cartas azuis.',
    comoVence: ['Pontos', 'Militar', 'Científica'],
    linhas: [
      LinhaPontos('militar', '⚔️', 'Pontos militares', dica: '0, 2, 5 ou 10, pela posição do peão.'),
      LinhaPontos('azuis', '🔵', 'Cartas azuis'),
      LinhaPontos('verdes', '🟢', 'Cartas verdes'),
      LinhaPontos('amarelas', '🟡', 'Cartas amarelas'),
      LinhaPontos('roxas', '🟣', 'Guildas (roxas)'),
      LinhaPontos('maravilhas', '🏛️', 'Maravilhas'),
      LinhaPontos('progresso', '🔬', 'Fichas de progresso'),
      LinhaPontos('moedas', '🪙', 'Moedas', cada: 3),
    ],
  ),
  TabelaPontos(
    id: 'splendor',
    nome: 'Splendor',
    icone: '💎',
    nomes: ['splendor'],
    bgg: [148228],
    regra: 'Alguém chega a 15 pontos, termina a rodada, e ganha quem tiver mais.',
    desempate: 'Empate: menos cartas compradas.',
    linhas: [
      LinhaPontos('p1', '⚪', 'Cartas de 1 ponto'),
      LinhaPontos('p2', '🟢', 'Cartas de 2 pontos', vale: 2),
      LinhaPontos('p3', '🔵', 'Cartas de 3 pontos', vale: 3),
      LinhaPontos('p4', '🔴', 'Cartas de 4 pontos', vale: 4),
      LinhaPontos('p5', '⚫', 'Cartas de 5 pontos', vale: 5),
      LinhaPontos('nobres', '👑', 'Nobres', vale: 3),
    ],
  ),
  TabelaPontos(
    id: 'splendor-duel',
    nome: 'Splendor Duel',
    icone: '💍',
    nomes: ['splendor duel*'],
    bgg: [364073],
    regra: '20 pontos, 10 coroas, ou 10 pontos numa cor só.',
    comoVence: ['20 pontos', '10 coroas', '10 pontos numa cor'],
    linhas: [
      LinhaPontos('pontos', '💎', 'Pontos de prestígio'),
      LinhaPontos('coroas', '👑', 'Coroas', vale: 0),
    ],
  ),
  TabelaPontos(
    id: 'azul',
    nome: 'Azul',
    icone: '🔷',
    nomes: ['azul', 'azul mini*'],
    bgg: [230802],
    regra: 'Mais pontos quando alguém completa uma linha.',
    desempate: 'Empate: mais linhas horizontais completas.',
    linhas: [
      _trilha,
      LinhaPontos('linhas', '➡️', 'Linhas horizontais completas', vale: 2),
      LinhaPontos('colunas', '⬇️', 'Colunas completas', vale: 7),
      LinhaPontos('cores', '🔷', 'Cores com os 5 azulejos', vale: 10),
    ],
  ),
  TabelaPontos(
    id: 'azul-pavilhao',
    nome: 'Azul: Pavilhão de Verão',
    icone: '🌟',
    nomes: ['azul pavilhao de verao*', 'azul summer pavilion*'],
    bgg: [287954],
    regra: 'Mais pontos depois da 6ª rodada.',
    linhas: [
      _trilha,
      LinhaPontos('multicor', '🌈', 'Estrela multicor', vale: 12, simNao: true, secao: 'Estrelas completas'),
      LinhaPontos('vermelha', '🔴', 'Estrela vermelha', vale: 14, simNao: true),
      LinhaPontos('azul', '🔵', 'Estrela azul', vale: 15, simNao: true),
      LinhaPontos('amarela', '🟡', 'Estrela amarela', vale: 16, simNao: true),
      LinhaPontos('laranja', '🟠', 'Estrela laranja', vale: 17, simNao: true),
      LinhaPontos('verde', '🟢', 'Estrela verde', vale: 18, simNao: true),
      LinhaPontos('roxa', '🟣', 'Estrela roxa', vale: 20, simNao: true),
      LinhaPontos('n1', '1️⃣', 'Todos os números 1', vale: 4, simNao: true, secao: 'Números cobertos'),
      LinhaPontos('n2', '2️⃣', 'Todos os números 2', vale: 8, simNao: true),
      LinhaPontos('n3', '3️⃣', 'Todos os números 3', vale: 12, simNao: true),
      LinhaPontos('n4', '4️⃣', 'Todos os números 4', vale: 16, simNao: true),
      LinhaPontos('sobras', '🗑️', 'Azulejos que sobraram', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'cascadia',
    nome: 'Cascadia',
    icone: '🐻',
    nomes: ['cascadia*'],
    bgg: [295947],
    regra: 'Mais pontos em animais e habitats.',
    desempate: 'Empate: mais fichas de natureza.',
    linhas: [
      LinhaPontos('urso', '🐻', 'Pontos dos ursos', secao: 'Animais'),
      LinhaPontos('alce', '🦌', 'Pontos dos alces'),
      LinhaPontos('salmao', '🐟', 'Pontos dos salmões'),
      LinhaPontos('gaviao', '🦅', 'Pontos dos gaviões'),
      LinhaPontos('raposa', '🦊', 'Pontos das raposas'),
      LinhaPontos('montanha', '⛰️', 'Maior montanha (peças)', formula: _montanha, secao: 'Maior corredor de cada habitat',
          dica: '1 por peça, mais o bônus de maior corredor: 3 para o 1º e 1 para o 2º (2 com dois jogadores).'),
      LinhaPontos('floresta', '🌲', 'Maior floresta (peças)', formula: _floresta),
      LinhaPontos('pradaria', '🌾', 'Maior pradaria (peças)', formula: _pradaria),
      LinhaPontos('pantano', '🌿', 'Maior pântano (peças)', formula: _pantano),
      LinhaPontos('rio', '🏞️', 'Maior rio (peças)', formula: _rio),
      LinhaPontos('natureza', '🌰', 'Fichas de natureza', secao: 'Sobras', dica: '1 ponto cada.'),
    ],
  ),
  TabelaPontos(
    id: 'harmonies',
    nome: 'Harmonies',
    icone: '🦩',
    nomes: ['harmonies*'],
    bgg: [414317],
    regra: 'Mais pontos em paisagens e animais.',
    desempate: 'Empate: mais cubos de animal colocados.',
    linhas: [
      LinhaPontos('a1', '🌱', 'Árvores de altura 1', secao: 'Paisagens'),
      LinhaPontos('a2', '🌿', 'Árvores de altura 2', vale: 3),
      LinhaPontos('a3', '🌳', 'Árvores de altura 3', vale: 7),
      LinhaPontos('m1', '🪨', 'Montanhas de altura 1', dica: 'Só as vizinhas de outra montanha.'),
      LinhaPontos('m2', '⛰️', 'Montanhas de altura 2', vale: 3),
      LinhaPontos('m3', '🏔️', 'Montanhas de altura 3', vale: 7),
      LinhaPontos('campos', '🌾', 'Campos de 2 ou mais', vale: 5),
      LinhaPontos('predios', '🏠', 'Prédios com 3 cores em volta', vale: 5),
      LinhaPontos('rio', '🏞️', 'Peças do maior rio (lado A)', formula: _rioHarmonies, secao: 'Água', dica: '2, 5, 8, 11, 15 e mais 4 por peça.'),
      LinhaPontos('ilhas', '🏝️', 'Ilhas (lado B)', vale: 5),
      LinhaPontos('animais', '🦩', 'Pontos das cartas de animal', secao: 'Animais'),
      LinhaPontos('espirito', '✨', 'Espírito da natureza'),
    ],
  ),
  TabelaPontos(
    id: 'calico',
    nome: 'Calico',
    icone: '🐈',
    nomes: ['calico*'],
    bgg: [283155],
    regra: 'Mais pontos na colcha.',
    linhas: [
      LinhaPontos('metas', '🎯', 'Metas de padrão'),
      LinhaPontos('gatos', '🐈', 'Pontos dos gatos'),
      LinhaPontos('botoes', '🔘', 'Botões', vale: 3, dica: 'O botão arco-íris também vale 3.'),
    ],
  ),
  TabelaPontos(
    id: 'patchwork',
    nome: 'Patchwork',
    icone: '🧵',
    nomes: ['patchwork*'],
    bgg: [163412],
    regra: 'Mais botões, descontando os buracos.',
    desempate: 'Empate: quem chegou primeiro ao fim.',
    linhas: [
      LinhaPontos('botoes', '🔘', 'Botões'),
      LinhaPontos('especial', '🏅', 'Peça do quadrado 7 × 7', vale: 7, simNao: true),
      LinhaPontos('buracos', '⬜', 'Espaços vazios', vale: -2),
    ],
  ),
  TabelaPontos(
    id: 'kingdomino',
    nome: 'Kingdomino',
    icone: '👑',
    nomes: ['kingdomino*'],
    bgg: [204583],
    regra: 'Em cada propriedade, terrenos vezes coroas.',
    desempate: 'Empate: a maior propriedade; depois, mais coroas.',
    linhas: [
      LinhaPontos('trigo', '🌾', 'Pontos dos trigais', dica: 'Para cada grupo: quadrados vezes coroas. Some os grupos.'),
      LinhaPontos('floresta', '🌲', 'Pontos das florestas'),
      LinhaPontos('lago', '🌊', 'Pontos dos lagos'),
      LinhaPontos('campo', '🐑', 'Pontos dos campos'),
      LinhaPontos('pantano', '🐸', 'Pontos dos pântanos'),
      LinhaPontos('mina', '⛏️', 'Pontos das minas'),
      LinhaPontos('centro', '🏰', 'Castelo no centro (variante)', vale: 10, simNao: true),
      LinhaPontos('harmonia', '✨', 'Reino completo (variante)', vale: 5, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'draftosaurus',
    nome: 'Draftosaurus',
    icone: '🦕',
    nomes: ['draftosaurus*'],
    bgg: [264055],
    regra: 'Mais pontos no parque.',
    desempate: 'Empate: menos T-Rex.',
    linhas: [
      LinhaPontos('iguais', '🌳', 'Floresta dos iguais', degraus: [0, 2, 4, 8, 12, 18, 24]),
      LinhaPontos('diferentes', '🌼', 'Campo dos diferentes', degraus: [0, 1, 3, 6, 10, 15, 21]),
      LinhaPontos('casais', '💕', 'Casais na pradaria do amor', vale: 5),
      LinhaPontos('trio', '3️⃣', 'Trio do bosque com exatos 3', vale: 7, simNao: true),
      LinhaPontos('rei', '👑', 'Rei da selva: ninguém tem mais', vale: 7, simNao: true),
      LinhaPontos('ilha', '🏝️', 'Ilha solitária: único da espécie', vale: 7, simNao: true),
      LinhaPontos('rio', '🏞️', 'Dinossauros no rio', dica: '1 ponto cada.'),
      LinhaPontos('trex', '🦖', 'Cercados com T-Rex', dica: '1 ponto por cercado.'),
    ],
  ),
  TabelaPontos(
    id: 'ilha-dos-gatos',
    nome: 'A Ilha dos Gatos',
    icone: '🐱',
    nomes: ['a ilha dos gatos*', 'the isle of cats*'],
    bgg: [281259],
    regra: 'Mais pontos no barco.',
    linhas: [
      LinhaPontos('f1', '🐱', 'Gatos da 1ª família', degraus: _gatos, secao: 'Famílias (gatos juntos da mesma cor)',
          dica: '3 gatos = 8; 4 = 11; 5 = 15; 6 = 20; 7 = 25; mais 5 por gato extra.'),
      LinhaPontos('f2', '🐈', '2ª família', degraus: _gatos),
      LinhaPontos('f3', '🐈', '3ª família', degraus: _gatos),
      LinhaPontos('f4', '😺', '4ª família', degraus: _gatos),
      LinhaPontos('f5', '😸', '5ª família', degraus: _gatos),
      LinhaPontos('f6', '😻', '6ª família', degraus: _gatos),
      LinhaPontos('tesouros', '💎', 'Tesouros raros', vale: 3, secao: 'Barco e lições'),
      LinhaPontos('ratos', '🐀', 'Ratos à mostra', vale: -1),
      LinhaPontos('salas', '🚪', 'Salas incompletas', vale: -5),
      LinhaPontos('licoes', '📜', 'Lições particulares'),
      LinhaPontos('publicas', '📢', 'Lições públicas'),
    ],
  ),
  TabelaPontos(
    id: 'camel-up',
    nome: 'Camel Up',
    icone: '🐫',
    nomes: ['camel up*'],
    bgg: [260605, 153938],
    regra: 'Mais libras egípcias.',
    linhas: [LinhaPontos('libras', '💷', 'Libras egípcias')],
  ),
  TabelaPontos(
    id: 'tokaido',
    nome: 'Tokaido',
    icone: '🗻',
    nomes: ['tokaido*'],
    bgg: [123540],
    regra: 'Mais pontos na viagem.',
    desempate: 'Empate: mais cartas de conquista.',
    linhas: [
      _trilha,
      LinhaPontos('templo', '⛩️', 'Moedas doadas ao templo', formula: _templo, dica: '10, 7 e 4 para os três maiores; 2 para os outros que doaram.'),
      LinhaPontos('conquistas', '🏆', 'Cartas de conquista', vale: 3),
    ],
  ),
  TabelaPontos(
    id: 'takenoko',
    nome: 'Takenoko',
    icone: '🐼',
    nomes: ['takenoko*'],
    bgg: [70919],
    regra: 'Mais pontos em objetivos.',
    desempate: 'Empate: mais pontos em objetivos de panda.',
    linhas: [
      LinhaPontos('panda', '🐼', 'Objetivos do panda'),
      LinhaPontos('jardineiro', '🎍', 'Objetivos do jardineiro'),
      LinhaPontos('parcelas', '🟩', 'Objetivos de parcelas'),
      LinhaPontos('imperador', '👑', 'Carta do imperador', vale: 2, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'kingdom-builder',
    nome: 'Kingdom Builder',
    icone: '🏘️',
    nomes: ['kingdom builder*'],
    bgg: [107529],
    regra: 'Mais ouro.',
    linhas: [
      LinhaPontos('c1', '1️⃣', 'Ouro da 1ª carta'),
      LinhaPontos('c2', '2️⃣', 'Ouro da 2ª carta'),
      LinhaPontos('c3', '3️⃣', 'Ouro da 3ª carta'),
      LinhaPontos('castelos', '🏰', 'Castelos com casa sua ao lado', vale: 3),
    ],
  ),
  TabelaPontos(
    id: 'imhotep',
    nome: 'Imhotep',
    icone: '🔺',
    nomes: ['imhotep*'],
    bgg: [191862],
    regra: 'Mais pontos depois da 6ª rodada.',
    linhas: [
      _trilha,
      LinhaPontos('camara', '⚰️', 'Câmara mortuária'),
      LinhaPontos('obelisco', '🗼', 'Obelisco'),
      LinhaPontos('estatuas', '🗿', 'Cartas de estátua', formula: _estatuas, dica: '1, 3, 6, 10, 15 e mais 2 por extra.'),
      LinhaPontos('verdes', '🟢', 'Cartas de decoração'),
      LinhaPontos('azuis', '🔵', 'Cartas azuis que sobraram', dica: '1 ponto cada.'),
    ],
  ),
  TabelaPontos(
    id: 'qwirkle',
    nome: 'Qwirkle',
    icone: '🔶',
    nomes: ['qwirkle*'],
    bgg: [25669],
    regra: 'Mais pontos quando as peças acabam.',
    rodadasLivres: true,
    nomeRodada: 'Jogada',
    linhas: [
      LinhaPontos('pontos', '🔶', 'Pontos das linhas', dica: '1 por peça em cada linha feita ou aumentada.'),
      LinhaPontos('qwirkle', '✨', 'Qwirkles (linha de 6)', vale: 6),
      LinhaPontos('fim', '🏁', 'Acabou com as peças', vale: 6, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'targi',
    nome: 'Targi',
    icone: '🐪',
    nomes: ['targi*'],
    bgg: [118048],
    regra: 'Mais pontos quando alguém baixa a 12ª carta.',
    desempate: 'Empate: mais ouro; depois, mais mercadorias.',
    linhas: [
      LinhaPontos('cartas', '🃏', 'Pontos das cartas de tribo'),
      LinhaPontos('fichas', '⭐', 'Fichas de vitória'),
      LinhaPontos('especiais', '✨', 'Bônus das cartas especiais'),
      LinhaPontos('iguais', '🔁', 'Fileiras de 4 símbolos iguais', vale: 4),
      LinhaPontos('diferentes', '🔀', 'Fileiras de 4 símbolos diferentes', vale: 2),
    ],
  ),
  TabelaPontos(
    id: 'jaipur',
    nome: 'Jaipur',
    icone: '🐫',
    nomes: ['jaipur*'],
    bgg: [54043],
    regra: 'Melhor de três: ganha quem tiver 2 selos de excelência.',
    desempate: 'Empate na rodada: mais fichas de bônus.',
    rodadasLivres: true,
    linhas: [
      LinhaPontos('fichas', '💎', 'Rúpias das mercadorias'),
      LinhaPontos('bonus', '🎁', 'Rúpias das fichas de bônus'),
      LinhaPontos('camelos', '🐫', 'Camelos no rebanho', premios: [5], empate: Empate.somaSoSeUnico, dica: 'Quem tem mais ganha 5. Empate: ninguém.'),
    ],
  ),
  TabelaPontos(
    id: 'cartografos',
    nome: 'Cartógrafos',
    icone: '🗺️',
    nomes: ['cartografos*', 'cartographers*'],
    bgg: [263918],
    regra: 'Mais estrelas de reputação depois do inverno.',
    rodadas: 4,
    nomeRodada: 'Estação',
    linhas: [
      LinhaPontos('decreto1', '📜', '1º decreto da estação', dica: 'Primavera A e B; verão B e C; outono C e D; inverno D e A.'),
      LinhaPontos('decreto2', '📜', '2º decreto da estação'),
      LinhaPontos('moedas', '🪙', 'Moedas marcadas até agora', dica: '1 ponto cada, de novo em cada estação.'),
      LinhaPontos('monstros', '👹', 'Espaços vazios ao lado de monstros', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'sagrada',
    nome: 'Sagrada',
    icone: '🪟',
    nomes: ['sagrada*'],
    bgg: [199561],
    regra: 'Mais pontos no vitral.',
    desempate: 'Empate: mais pontos no objetivo particular.',
    linhas: [
      LinhaPontos('publicos', '📢', 'Objetivos públicos'),
      LinhaPontos('particular', '🤫', 'Objetivo particular', dica: 'Some os dados da sua cor.'),
      LinhaPontos('favores', '🔮', 'Fichas de favor que sobraram', dica: '1 ponto cada.'),
      LinhaPontos('vazios', '⬜', 'Espaços vazios', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'welcome-to',
    nome: 'Welcome to...',
    icone: '🏡',
    nomes: ['welcome to', 'welcome to seu lar perfeito*'],
    bgg: [233867],
    regra: 'Mais pontos no bairro.',
    linhas: [
      LinhaPontos('planos', '📋', 'Planos da cidade'),
      LinhaPontos('parques', '🌳', 'Parques'),
      LinhaPontos('piscinas', '🏊', 'Piscinas'),
      LinhaPontos('temporarios', '👷', 'Trabalhadores temporários', premios: [7, 4, 1], empate: Empate.cheio),
      LinhaPontos('bairros', '🏘️', 'Pontos dos condomínios'),
      LinhaPontos('bis', '👯', 'Casas repetidas (bis)', vale: -1, dica: 'Digite o número que aparece: o app subtrai.'),
      LinhaPontos('recusas', '🚫', 'Alvarás recusados', vale: -1, dica: 'Digite o número que aparece.'),
    ],
  ),
  TabelaPontos(
    id: 'barenpark',
    nome: 'Bärenpark',
    icone: '🐻‍❄️',
    nomes: ['barenpark*', 'b renpark*'],
    bgg: [219513],
    regra: 'Mais pontos no parque dos ursos.',
    linhas: [
      LinhaPontos('estatuas', '🗿', 'Estátuas'),
      LinhaPontos('gobi', '🐻', 'Ursos de Gobi'),
      LinhaPontos('coala', '🐨', 'Coalas'),
      LinhaPontos('polar', '🐻‍❄️', 'Ursos polares'),
      LinhaPontos('panda', '🐼', 'Pandas'),
      LinhaPontos('conquistas', '🏆', 'Conquistas (variante)'),
    ],
  ),
  TabelaPontos(
    id: 'my-city',
    nome: 'My City',
    icone: '🏙️',
    nomes: ['my city*'],
    bgg: [295486],
    regra: 'Mais pontos no episódio.',
    linhas: [
      LinhaPontos('arvores', '🌳', 'Espaços à mostra com 2 árvores', vale: 2),
      LinhaPontos('pedras', '🪨', 'Espaços à mostra com 2 pedras', vale: -2),
      LinhaPontos('grupos', '🏘️', 'Maior grupo de cada cor', dica: 'Some os prédios do maior grupo de cada cor.'),
      LinhaPontos('igreja', '⛪', 'Igrejas com 3 cores em volta', vale: 3),
      LinhaPontos('poco', '🪣', 'Poços com 4 prédios em volta', vale: 4),
      LinhaPontos('vazios', '⬜', 'Espaços verde-claros vazios', vale: -1),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'tiny-towns',
    nome: 'Tiny Towns',
    icone: '🏘️',
    nomes: ['tiny towns*'],
    bgg: [265736],
    regra: 'Mais pontos na cidadezinha.',
    linhas: [
      LinhaPontos('casas', '🔵', 'Casas alimentadas', vale: 3),
      LinhaPontos('capela', '🟠', 'Capelas (laranja)', dica: 'Some os pontos da carta.'),
      LinhaPontos('taverna', '🟢', 'Tavernas (verde)'),
      LinhaPontos('padaria', '🟡', 'Teatros e padarias (amarelo)'),
      LinhaPontos('poco', '⚪', 'Poços (cinza)'),
      LinhaPontos('fabrica', '⚫', 'Fábricas (preto)'),
      LinhaPontos('monumento', '🟣', 'Monumento'),
      LinhaPontos('vazios', '⬜', 'Espaços vazios', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'xerife',
    nome: 'Sheriff of Nottingham',
    icone: '🤠',
    nomes: ['sheriff of nottingham*', 'xerife de nottingham*'],
    bgg: [157969],
    regra: 'Mais pontos em mercadorias e moedas.',
    desempate: 'Empate: mais mercadorias legais.',
    linhas: [
      LinhaPontos('macas', '🍎', 'Maçãs', vale: 2, secao: 'Mercadorias legais'),
      LinhaPontos('queijos', '🧀', 'Queijos', vale: 3),
      LinhaPontos('paes', '🍞', 'Pães', vale: 3),
      LinhaPontos('galinhas', '🐔', 'Galinhas', vale: 4),
      LinhaPontos('contrabando', '🏴‍☠️', 'Valor do contrabando', secao: 'Contrabando e bônus'),
      LinhaPontos('moedas', '🪙', 'Moedas'),
      LinhaPontos('reis', '👑', 'Bônus de rei e rainha', dica: 'Some os bônus impressos no seu tabuleiro.'),
    ],
  ),
  TabelaPontos(
    id: 'istanbul',
    nome: 'Istanbul',
    icone: '🕌',
    nomes: ['istanbul*'],
    bgg: [148949, 251219],
    regra: 'Ganha quem juntar 5 rubis (6 em 2 jogadores).',
    desempate: 'Empate: mais liras; depois, mais mercadorias.',
    linhas: [LinhaPontos('rubis', '♦️', 'Rubis')],
  ),
  TabelaPontos(
    id: 'king-of-tokyo',
    nome: 'King of Tokyo',
    icone: '🦖',
    nomes: ['king of tokyo*', 'king of new york*'],
    bgg: [70323],
    regra: 'Ganha quem chegar a 20 pontos, ou o último monstro de pé.',
    comoVence: ['20 pontos', 'Último de pé'],
    linhas: [
      LinhaPontos('pontos', '⭐', 'Pontos de vitória'),
      LinhaPontos('vida', '❤️', 'Corações', vale: 0),
    ],
  ),
  TabelaPontos(
    id: 'dixit',
    nome: 'Dixit',
    icone: '🌈',
    nomes: ['dixit*'],
    bgg: [39856, 92828],
    regra: 'Mais pontos quando alguém chega a 30.',
    rodadasLivres: true,
    linhas: [
      LinhaPontos('narrador', '🎙️', 'Foi o narrador e só alguns acertaram', vale: 3, simNao: true),
      LinhaPontos('acertou', '🎯', 'Achou a carta do narrador', vale: 3, simNao: true),
      LinhaPontos('todos', '🤷', 'Todos (ou ninguém) acertaram', vale: 2, simNao: true, dica: 'Quem não era o narrador ganha 2.'),
      LinhaPontos('votos', '🗳️', 'Votos na sua carta', dica: '1 ponto cada. Não vale para o narrador.'),
    ],
  ),
  TabelaPontos(
    id: 'las-vegas',
    nome: 'Las Vegas',
    icone: '🎰',
    nomes: ['las vegas*'],
    bgg: [117959],
    regra: 'Mais dinheiro depois de 4 rodadas.',
    rodadas: 4,
    linhas: [LinhaPontos('dinheiro', '💵', 'Dinheiro (em milhares)')],
  ),
  TabelaPontos(
    id: 'mlem',
    nome: 'MLEM: Space Agency',
    icone: '🐱',
    nomes: ['mlem*'],
    regra: 'Mais pontos em planetas e luas.',
    linhas: [
      LinhaPontos('planetas', '🪐', 'Pontos dos planetas'),
      LinhaPontos('luas', '🌙', 'Pontos das luas'),
      LinhaPontos('espaco', '🌌', 'Pontos do espaço profundo'),
      LinhaPontos('metas', '🎯', 'Fichas de objetivo', vale: 5),
    ],
  ),
  TabelaPontos(
    id: 'space-base',
    nome: 'Space Base',
    icone: '🚀',
    nomes: ['space base*'],
    bgg: [242302],
    regra: 'Alguém chega a 40, termina a rodada, e ganha quem tiver mais.',
    linhas: [LinhaPontos('pontos', '⭐', 'Pontos na trilha')],
  ),
];

// ------------------------------------------------------------------- cartas

const _cartas = <TabelaPontos>[
  TabelaPontos(
    id: 'lost-cities',
    nome: 'Lost Cities',
    icone: '🗺️',
    nomes: ['lost cities*', 'exploradores'],
    bgg: [50],
    regra: 'Cada expedição custa 20. Mais pontos somando 3 rodadas.',
    rodadas: 3,
    linhas: [
      LinhaPontos('s1', '🟡', 'Amarela: soma das cartas', vale: 0, secao: 'Expedição amarela'),
      LinhaPontos('a1', '🤝', 'Apostas', vale: 0),
      LinhaPontos('q1', '🟡', 'Quantas cartas ao todo', formula: _exp1, dica: _dicaExpedicao),
      LinhaPontos('s2', '🔵', 'Azul: soma das cartas', vale: 0, secao: 'Expedição azul'),
      LinhaPontos('a2', '🤝', 'Apostas', vale: 0),
      LinhaPontos('q2', '🔵', 'Quantas cartas ao todo', formula: _exp2, dica: _dicaExpedicao),
      LinhaPontos('s3', '⚪', 'Branca: soma das cartas', vale: 0, secao: 'Expedição branca'),
      LinhaPontos('a3', '🤝', 'Apostas', vale: 0),
      LinhaPontos('q3', '⚪', 'Quantas cartas ao todo', formula: _exp3, dica: _dicaExpedicao),
      LinhaPontos('s4', '🟢', 'Verde: soma das cartas', vale: 0, secao: 'Expedição verde'),
      LinhaPontos('a4', '🤝', 'Apostas', vale: 0),
      LinhaPontos('q4', '🟢', 'Quantas cartas ao todo', formula: _exp4, dica: _dicaExpedicao),
      LinhaPontos('s5', '🔴', 'Vermelha: soma das cartas', vale: 0, secao: 'Expedição vermelha'),
      LinhaPontos('a5', '🤝', 'Apostas', vale: 0),
      LinhaPontos('q5', '🔴', 'Quantas cartas ao todo', formula: _exp5, dica: _dicaExpedicao),
    ],
  ),
  TabelaPontos(
    id: 'skull-king',
    nome: 'Skull King',
    icone: '🏴‍☠️',
    nomes: ['skull king*'],
    bgg: [150145],
    regra: 'Acerte quantas vazas vai fazer. Mais pontos em 10 rodadas.',
    rodadas: 10,
    linhas: [
      LinhaPontos('aposta', '🔮', 'Vazas apostadas', vale: 0, dica: 'Apostou zero? Digite 0.'),
      LinhaPontos('feitas', '🃏', 'Vazas feitas', formula: _skullKing,
          dica: 'Acertou: 20 por vaza. Errou: −10 por vaza de diferença. Aposta zero: 10 vezes as cartas da rodada, a favor ou contra.'),
      LinhaPontos('bonus', '💰', 'Bônus', dica: 'Só quem acertou a aposta.'),
    ],
  ),
  TabelaPontos(
    id: 'skyjo',
    nome: 'Skyjo',
    icone: '🌤️',
    nomes: ['skyjo*'],
    bgg: [204135],
    regra: 'Ganha quem tiver MENOS pontos quando alguém chegar a 100.',
    menorVence: true,
    rodadasLivres: true,
    linhas: [
      LinhaPontos('soma', '🔢', 'Soma das suas cartas', formula: _skyjo),
      LinhaPontos('fechou', '🚪', 'Fechou a rodada', vale: 0, simNao: true, dica: 'Se não tiver a menor soma sozinho, os pontos dobram.'),
    ],
  ),
  TabelaPontos(
    id: 'cabo',
    nome: 'Cabo',
    icone: '🦄',
    nomes: ['cabo*'],
    regra: 'Ganha quem tiver MENOS pontos quando alguém passar de 100.',
    desempate: 'Quem fizer 100 exatos volta para 50, uma vez: use a linha de ajuste.',
    menorVence: true,
    rodadasLivres: true,
    linhas: [
      LinhaPontos('soma', '🔢', 'Soma das suas cartas', formula: _cabo),
      LinhaPontos('chamou', '📢', 'Chamou Cabo', vale: 0, simNao: true, dica: 'Com a menor soma: zero pontos. Sem ela: mais 10.'),
      LinhaPontos('ajuste', '↩️', 'Ajuste (100 vira 50)', vale: -50, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'flip-7',
    nome: 'Flip 7',
    icone: '7️⃣',
    nomes: ['flip 7*'],
    bgg: [420087],
    regra: 'Mais pontos na rodada em que alguém chega a 200.',
    rodadasLivres: true,
    linhas: [
      LinhaPontos('numeros', '🔢', 'Soma dos números', formula: _flip7, dica: 'Estourou? Deixe em branco.'),
      LinhaPontos('dobro', '✖️', 'Carta ×2', vale: 0, simNao: true),
      LinhaPontos('bonus', '➕', 'Cartas de bônus (+2 a +10)'),
      LinhaPontos('sete', '7️⃣', 'Virou 7 números diferentes', vale: 15, simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'rummikub',
    nome: 'Rummikub',
    icone: '🔢',
    nomes: ['rummikub*'],
    bgg: [811],
    regra: 'Quem bate ganha a soma do que sobrou com os outros.',
    rodadasLivres: true,
    linhas: [
      LinhaPontos('sobrou', '🔢', 'Soma das pedras que sobraram', formula: _rummikub, dica: 'Curinga na mão vale 30. Quem bateu deixa em branco.'),
      LinhaPontos('bateu', '🏆', 'Bateu', formula: _rummikubBateu, simNao: true, dica: 'Ganha a soma dos outros.'),
    ],
  ),
  TabelaPontos(
    id: 'love-letter',
    nome: 'Love Letter',
    icone: '💌',
    nomes: ['love letter*'],
    bgg: [129622, 277085],
    regra: 'Ganha quem juntar os favores: 6, 5, 4 ou 3, conforme a mesa.',
    linhas: [LinhaPontos('favores', '💌', 'Fichas de favor')],
  ),
  TabelaPontos(
    id: 'bohnanza',
    nome: 'Bohnanza',
    icone: '🌱',
    nomes: ['bohnanza*'],
    bgg: [11],
    regra: 'Mais moedas depois da última colheita.',
    desempate: 'Empate: mais cartas na mão.',
    linhas: [LinhaPontos('moedas', '🪙', 'Moedas de ouro')],
  ),
  TabelaPontos(
    id: 'saboteur',
    nome: 'Saboteur',
    icone: '⛏️',
    nomes: ['saboteur*', 'sabotador*'],
    bgg: [9220],
    regra: 'Mais pepitas depois de 3 rodadas.',
    rodadas: 3,
    linhas: [LinhaPontos('pepitas', '🟡', 'Pepitas de ouro')],
  ),
  TabelaPontos(
    id: 'port-royal',
    nome: 'Port Royal',
    icone: '⚓',
    nomes: ['port royal*'],
    bgg: [156009],
    regra: 'Alguém chega a 12, termina a rodada, e ganha quem tiver mais.',
    desempate: 'Empate: mais moedas.',
    linhas: [
      LinhaPontos('personagens', '🧔', 'Influência dos personagens'),
      LinhaPontos('expedicoes', '🗺️', 'Influência das expedições'),
    ],
  ),
  TabelaPontos(
    id: 'citadels',
    nome: 'Citadels',
    icone: '🏰',
    nomes: ['citadels*', 'cidadelas*'],
    bgg: [478, 205398],
    regra: 'Mais pontos quando uma cidade fica completa.',
    linhas: [
      LinhaPontos('distritos', '🏘️', 'Custo somado dos distritos'),
      LinhaPontos('cores', '🌈', 'Tem os 5 tipos de distrito', vale: 3, simNao: true),
      LinhaPontos('primeiro', '🥇', 'Primeiro a completar a cidade', vale: 4, simNao: true),
      LinhaPontos('completou', '✅', 'Também completou a cidade', vale: 2, simNao: true),
      LinhaPontos('unicos', '🟣', 'Pontos extras dos distritos únicos'),
    ],
  ),
  TabelaPontos(
    id: 'century',
    nome: 'Century',
    icone: '💎',
    nomes: ['century*'],
    bgg: [209685, 232832],
    regra: 'Alguém pega a 5ª carta de ponto (6ª em 2 ou 3), e ganha quem somar mais.',
    desempate: 'Empate: quem jogou por último.',
    linhas: [
      LinhaPontos('cartas', '🃏', 'Pontos das cartas'),
      LinhaPontos('tres', '🟠', 'Fichas de 3 pontos', vale: 3, dica: 'Ouro na Spice Road; cobre na Golem.'),
      LinhaPontos('um', '⚪', 'Fichas de prata', dica: '1 ponto cada.'),
      LinhaPontos('cubos', '🧊', 'Cubos que não são amarelos', dica: '1 ponto cada.'),
    ],
  ),
  TabelaPontos(
    id: 'faraway',
    nome: 'Faraway',
    icone: '🌄',
    nomes: ['faraway*'],
    bgg: [385761],
    regra: 'Revele as 8 regiões da última para a primeira. Mais fama ganha.',
    linhas: [
      LinhaPontos('r8', '8️⃣', 'Fama da 8ª região'),
      LinhaPontos('r7', '7️⃣', 'Fama da 7ª região'),
      LinhaPontos('r6', '6️⃣', 'Fama da 6ª região'),
      LinhaPontos('r5', '5️⃣', 'Fama da 5ª região'),
      LinhaPontos('r4', '4️⃣', 'Fama da 4ª região'),
      LinhaPontos('r3', '3️⃣', 'Fama da 3ª região'),
      LinhaPontos('r2', '2️⃣', 'Fama da 2ª região'),
      LinhaPontos('r1', '1️⃣', 'Fama da 1ª região'),
      LinhaPontos('santuarios', '⛩️', 'Fama dos santuários'),
    ],
  ),
  TabelaPontos(
    id: 'castle-combo',
    nome: 'Castle Combo',
    icone: '🏰',
    nomes: ['castle combo*'],
    bgg: [416851],
    regra: 'Mais pontos nas 9 cartas.',
    linhas: [
      LinhaPontos('l1', '⬆️', 'Pontos da fileira de cima'),
      LinhaPontos('l2', '↔️', 'Pontos da fileira do meio'),
      LinhaPontos('l3', '⬇️', 'Pontos da fileira de baixo'),
      LinhaPontos('chaves', '🗝️', 'Chaves que sobraram', dica: '1 ponto cada.'),
    ],
  ),
  TabelaPontos(
    id: 'fantasy-realms',
    nome: 'Fantasy Realms',
    icone: '🧙',
    nomes: ['fantasy realms*'],
    bgg: [223040],
    regra: 'Maior mão, com bônus e penalidades.',
    desempate: 'Empate: a menor força base.',
    linhas: [
      LinhaPontos('base', '💪', 'Força base das cartas'),
      LinhaPontos('bonus', '✨', 'Bônus'),
      LinhaPontos('penalidades', '💔', 'Penalidades', vale: -1, dica: 'Digite sem o sinal: o app subtrai.'),
    ],
  ),
  TabelaPontos(
    id: 'point-salad',
    nome: 'Point Salad',
    icone: '🥗',
    nomes: ['point salad*', 'salada de pontos*'],
    bgg: [274960],
    regra: 'Mais pontos nas cartas de pontuação.',
    linhas: [
      LinhaPontos('ganhos', '🥗', 'Pontos das suas cartas'),
      LinhaPontos('perdidos', '🧅', 'Pontos negativos', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'modern-art',
    nome: 'Modern Art',
    icone: '🎨',
    nomes: ['modern art*'],
    bgg: [118],
    regra: 'Mais dinheiro depois de 4 rodadas.',
    linhas: [LinhaPontos('dinheiro', '💵', 'Dinheiro (em milhares)')],
  ),
  TabelaPontos(
    id: 'dominion',
    nome: 'Dominion',
    icone: '👑',
    nomes: ['dominion*'],
    bgg: [36218, 209418, 40834, 142131, 216849, 142132, 149083],
    regra: 'Mais pontos no baralho.',
    desempate: 'Empate: quem jogou menos turnos.',
    linhas: [
      LinhaPontos('propriedades', '🏡', 'Propriedades', dica: '1 ponto cada.'),
      LinhaPontos('ducados', '🏰', 'Ducados', vale: 3),
      LinhaPontos('provincias', '🌄', 'Províncias', vale: 6),
      LinhaPontos('colonias', '🌍', 'Colônias (Prosperity)', vale: 10),
      LinhaPontos('maldicoes', '💀', 'Maldições', vale: -1),
      LinhaPontos('jardins', '🌷', 'Jardins', formula: _jardins, dica: '1 ponto a cada 10 cartas do baralho, por jardim.'),
      LinhaPontos('baralho', '🃏', 'Cartas no baralho', vale: 0, dica: 'Só se você tiver jardins.'),
      _outros,
    ],
  ),
  TabelaPontos(
    id: 'res-arcana',
    nome: 'Res Arcana',
    icone: '⚗️',
    nomes: ['res arcana*'],
    bgg: [262712],
    regra: 'Ganha quem tiver mais, a partir de 10 pontos no fim da rodada.',
    desempate: 'Empate: mais essências, com o ouro valendo 2.',
    linhas: [
      LinhaPontos('lugares', '🏯', 'Lugares de poder'),
      LinhaPontos('monumentos', '🗿', 'Monumentos'),
      LinhaPontos('artefatos', '🏺', 'Artefatos'),
      LinhaPontos('primeiro', '1️⃣', 'Marcador de primeiro jogador', simNao: true),
    ],
  ),
  TabelaPontos(
    id: 'sushi-go-party',
    nome: 'Sushi Go Party!',
    icone: '🍱',
    nomes: ['sushi go party*'],
    bgg: [192291, 467999],
    regra: 'Preencha só o que está no cardápio da partida.',
    desempate: 'Empate: mais sobremesas.',
    rodadas: 3,
    linhas: [
      LinhaPontos('maki', '🍙', 'Símbolos de maki', formula: _makiParty, secao: 'Rolos',
          dica: '6 e 3 para os dois primeiros. Com 6 ou mais jogadores: 6, 4 e 2.'),
      LinhaPontos('temaki', '🍦', 'Temakis', formula: _temaki, dica: 'Quem tem mais ganha 4; quem tem menos perde 4 (menos em 2 jogadores).'),
      LinhaPontos('uramaki', '🍘', 'Pontos dos uramakis', dica: '8, 5 e 2, na ordem em que cada um chega a 10.'),
      LinhaPontos('tempura', '🍤', 'Tempurás', vale: 5, cada: 2, secao: 'Entradas'),
      LinhaPontos('sashimi', '🐟', 'Sashimis', vale: 10, cada: 3),
      LinhaPontos('guioza', '🥟', 'Guiozas', degraus: [0, 1, 3, 6, 10, 15]),
      LinhaPontos('enguia', '🐍', 'Enguias', degraus: [0, -3, 7]),
      LinhaPontos('tofu', '⬜', 'Tofus', degraus: [0, 2, 6, 0]),
      LinhaPontos('onigiri', '🍙', 'Onigiris de formas diferentes', degraus: [0, 1, 4, 9, 16]),
      LinhaPontos('edamame', '🌱', 'Edamames', formula: _edamame, dica: '1 por rival que também tiver, até 4.'),
      LinhaPontos('misso', '🍲', 'Missoshirus', vale: 3),
      LinhaPontos('lula', '🦑', 'Niguiris de lula', vale: 3, secao: 'Niguiris'),
      LinhaPontos('salmao', '🍣', 'Niguiris de salmão', vale: 2),
      LinhaPontos('ovo', '🍳', 'Niguiris de ovo'),
      LinhaPontos('wasabi', '🟢', 'Pontos extras do wasabi', dica: 'O wasabi triplica: lula +6, salmão +4, ovo +2.'),
      LinhaPontos('pudim', '🍮', 'Pudins', soFinal: true, formula: _pudinsParty, secao: 'Sobremesas (fim do jogo)'),
      LinhaPontos('cha', '🍵', 'Sorvetes de chá verde', vale: 12, cada: 4, soFinal: true),
      LinhaPontos('melancia', '🍉', 'Melancias', degraus: _fruta, soFinal: true, dica: 'Só se houver fruta no cardápio. Nenhuma: digite 0 só nesse caso.', soPreenchida: true),
      LinhaPontos('laranja', '🍊', 'Laranjas', degraus: _fruta, soFinal: true, soPreenchida: true),
      LinhaPontos('abacaxi', '🍍', 'Abacaxis', degraus: _fruta, soFinal: true, soPreenchida: true),
    ],
  ),
  TabelaPontos(
    id: 'star-realms',
    nome: 'Star Realms',
    icone: '🚀',
    nomes: ['star realms*', 'hero realms*'],
    bgg: [147020, 355199, 182631, 230253, 198994],
    tipo: TipoTabela.vitoriaDireta,
    regra: 'Ganha quem zerar a autoridade do rival.',
  ),
];

// --------------------------------------------------------- vitória direta

const _diretasDoCatalogo = <TabelaPontos>[
  TabelaPontos(
    id: 'coup', nome: 'Coup', icone: '🎭', nomes: ['coup*'], bgg: [131357],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha o último com influência.',
  ),
  TabelaPontos(
    id: 'codigo-secreto', nome: 'Código Secreto', icone: '🕵️', nomes: ['codigo secreto*', 'codenames*'], bgg: [178900],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha a equipe que achar primeiro os seus agentes. Marque todos dela.',
    comoVence: ['Achou todos os agentes', 'O rival achou o assassino'],
  ),
  TabelaPontos(
    id: 'hive', nome: 'Hive', icone: '🐝', nomes: ['hive*'], bgg: [2655, 154597],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha quem cercar a abelha-rainha do rival.',
  ),
  TabelaPontos(
    id: 'hanamikoji', nome: 'Hanamikoji', icone: '🏮', nomes: ['hanamikoji*'], bgg: [158600],
    tipo: TipoTabela.vitoriaDireta, regra: '4 gueixas ou 11 pontos de charme.',
    comoVence: ['11 de charme', '4 gueixas'],
  ),
  TabelaPontos(
    id: 'machi-koro', nome: 'Machi Koro', icone: '🏙️', nomes: ['machi koro*'], bgg: [143884],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha o primeiro a construir os seus 4 marcos.',
  ),
  TabelaPontos(
    id: 'barata', nome: 'Pôquer das Baratas', icone: '🪳', nomes: ['poquer das baratas*', 'cockroach poker*'], bgg: [11971],
    tipo: TipoTabela.vitoriaDireta, regra: 'Só um perde: quem juntar 4 bichos iguais. Marque todos os outros.',
  ),
  TabelaPontos(
    id: 'skull', nome: 'Skull', icone: '💀', nomes: ['skull', 'skull roses*'], bgg: [92415],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha quem vencer 2 desafios, ou o último com discos.',
    comoVence: ['2 desafios', 'Último de pé'],
  ),
  TabelaPontos(
    id: 'quarto', nome: 'Quarto', icone: '♟️', nomes: ['quarto*'], bgg: [681],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha quem alinhar 4 peças com algo em comum.',
  ),
  TabelaPontos(
    id: 'flamme-rouge', nome: 'Flamme Rouge', icone: '🚴', nomes: ['flamme rouge*'], bgg: [199478, 478824],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha o time do ciclista que passar mais longe da chegada.',
  ),
  TabelaPontos(
    id: 'resistance', nome: 'The Resistance: Avalon', icone: '🗡️', nomes: ['the resistance*', 'avalon*'], bgg: [128882, 41114],
    tipo: TipoTabela.vitoriaDireta, regra: 'O bem contra o mal: marque todos do lado que ganhou.',
    comoVence: ['Bem', 'Mal: missões', 'Mal: acharam Merlin'],
  ),
  TabelaPontos(
    id: 'secret-hitler', nome: 'Secret Hitler', icone: '🗳️', nomes: ['secret hitler*'], bgg: [188834],
    tipo: TipoTabela.vitoriaDireta, regra: 'Liberais contra fascistas: marque todos do lado que ganhou.',
    comoVence: ['Liberais', 'Fascistas'],
  ),
  TabelaPontos(
    id: 'war-of-the-ring', nome: 'Guerra do Anel', icone: '🌋', nomes: ['guerra do anel*', 'a guerra do anel*'], bgg: [115746, 9609],
    tipo: TipoTabela.vitoriaDireta, regra: 'Povos Livres contra a Sombra.',
    comoVence: ['Anel destruído', 'Povos Livres: militar', 'Portador corrompido', 'Sombra: militar'],
  ),
  TabelaPontos(
    id: 'twilight-struggle', nome: 'Twilight Struggle', icone: '🌍', nomes: ['twilight struggle*'], bgg: [12333, 429152],
    tipo: TipoTabela.vitoriaDireta, regra: 'Estados Unidos contra União Soviética.',
    comoVence: ['20 pontos', 'Pontos no fim', 'Controle da Europa', 'Guerra nuclear do rival'],
  ),
];

// ------------------------------------------------------------ cooperativos

const _cooperativosDoCatalogo = <TabelaPontos>[
  TabelaPontos(
    id: 'pandemic', nome: 'Pandemic', icone: '🦠', nomes: ['pandemic*'], bgg: [30549, 161936, 314040, 221107],
    tipo: TipoTabela.cooperativo, regra: 'A mesa ganha se descobrir as curas a tempo.',
    linhas: [LinhaPontos('curas', '💉', 'Curas descobertas'), LinhaPontos('surtos', '☣️', 'Surtos', vale: 0)],
  ),
  TabelaPontos(
    id: 'spirit-island', nome: 'Spirit Island', icone: '🌋', nomes: ['spirit island*'], bgg: [162886],
    tipo: TipoTabela.cooperativo, regra: 'Os espíritos ganham se expulsarem os invasores.',
    linhas: [
      LinhaPontos('dificuldade', '🔥', 'Dificuldade', formula: _spiritDificuldade, dica: 'Vitória vale 5 por ponto de dificuldade, mais 10.'),
      LinhaPontos('venceu', '🏆', 'Vitória', vale: 10, simNao: true),
      LinhaPontos('cartas', '🃏', 'Cartas de invasor no baralho', formula: _spiritCartas, dica: 'Na vitória valem 2 cada. Na derrota, use a linha de baixo.'),
      LinhaPontos('derrota', '💀', 'Derrota: cartas de invasor já usadas'),
      LinhaPontos('dahan', '🛖', 'Dahans vivos por jogador'),
      LinhaPontos('praga', '🥀', 'Pragas na ilha por jogador', vale: -1),
    ],
  ),
  TabelaPontos(
    id: 'sky-team', nome: 'Sky Team', icone: '✈️', nomes: ['sky team*'], bgg: [373106],
    tipo: TipoTabela.cooperativo, regra: 'A dupla ganha se pousar o avião.',
  ),
  TabelaPontos(
    id: 'so-uma', nome: 'Só Uma', icone: '☝️', nomes: ['so uma*', 'just one*'], bgg: [254640],
    tipo: TipoTabela.cooperativo, regra: 'Acertem o máximo de 13 cartas.',
    linhas: [LinhaPontos('acertos', '✅', 'Cartas acertadas')],
  ),
  TabelaPontos(
    id: 'codigo-dueto', nome: 'Código Secreto: Dueto', icone: '👯', nomes: ['codigo secreto dueto*', 'codenames duet*'], bgg: [224037],
    tipo: TipoTabela.cooperativo, regra: 'A dupla ganha se achar os 15 agentes.',
    linhas: [LinhaPontos('agentes', '🕵️', 'Agentes encontrados')],
  ),
  TabelaPontos(
    id: 'bomb-busters', nome: 'Bomb Busters', icone: '💣', nomes: ['bomb busters*'], bgg: [413246],
    tipo: TipoTabela.cooperativo, regra: 'A mesa ganha se cortar todos os fios.',
    linhas: [LinhaPontos('missao', '🎯', 'Número da missão', vale: 0)],
  ),
  TabelaPontos(
    id: 'nemesis', nome: 'Nemesis', icone: '👾', nomes: ['nemesis*'], bgg: [167355, 310100],
    tipo: TipoTabela.vitoriaDireta, regra: 'Ganha cada um que sobreviver e cumprir o próprio objetivo.',
  ),
  TabelaPontos(
    id: 'frosthaven', nome: 'Frosthaven', icone: '❄️', nomes: ['frosthaven*'], bgg: [295770],
    tipo: TipoTabela.cooperativo, regra: 'A mesa ganha se cumprir o objetivo do cenário.',
  ),
  TabelaPontos(
    id: 'robinson', nome: 'Robinson Crusoé', icone: '🏝️', nomes: ['robinson crusoe*'], bgg: [121921, 334931],
    tipo: TipoTabela.cooperativo, regra: 'A mesa ganha se cumprir o cenário sem perder ninguém.',
  ),
  TabelaPontos(
    id: 'horrified', nome: 'Horrified', icone: '🧛', nomes: ['horrified*'], bgg: [282524],
    tipo: TipoTabela.cooperativo, regra: 'A mesa ganha se derrotar todos os monstros.',
    linhas: [LinhaPontos('monstros', '🧛', 'Monstros derrotados')],
  ),
  TabelaPontos(
    id: 'marvel-united', nome: 'Marvel United', icone: '🦸', nomes: ['marvel united*'], bgg: [298047],
    tipo: TipoTabela.cooperativo, regra: 'Os heróis ganham se derrotarem o vilão.',
  ),
  TabelaPontos(
    id: 'jornadas', nome: 'O Senhor dos Anéis: Jornadas na Terra Média', icone: '🧝',
    nomes: ['o senhor dos aneis jornadas na terra media*', 'senhor dos aneis jornadas*'], bgg: [269385],
    tipo: TipoTabela.cooperativo, regra: _coop,
  ),
  TabelaPontos(
    id: 'death-may-die', nome: 'Cthulhu: Death May Die', icone: '🐙', nomes: ['cthulhu death may die*'], bgg: [253344],
    tipo: TipoTabela.cooperativo, regra: 'A mesa ganha se derrotar o Ancião.',
  ),
  TabelaPontos(
    id: 'paleo', nome: 'Paleo', icone: '🦣', nomes: ['paleo*'], bgg: [300531],
    tipo: TipoTabela.cooperativo, regra: 'A tribo ganha se completar a pintura do mamute.',
    linhas: [LinhaPontos('vitoria', '🦣', 'Partes da pintura'), LinhaPontos('caveiras', '💀', 'Caveiras', vale: 0)],
  ),
  TabelaPontos(
    id: 'aeons-end', nome: "Aeon's End", icone: '🔮', nomes: ['aeon s end*'], bgg: [191189, 218417, 241451, 270633],
    tipo: TipoTabela.cooperativo, regra: 'Os magos ganham se derrotarem o Nêmesis.',
  ),
];

// Fórmulas ------------------------------------------------------------------

const _mercadorias = [0, 1, 3, 7, 13, 21, 30, 40, 50, 60];
const _fruta = [-2, 0, 1, 3, 6, 10];
const _gatos = [0, 0, 0, 8, 11, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60, 65];
const _dicaExpedicao =
    'Soma menos 20, vezes 2, 3 ou 4 com as apostas. Com 8 cartas ou mais, bônus '
    'de 20. Conte aqui também as cartas de aposta; expedição que não começou '
    'fica em branco.';

int _maior(List<int> l) => l.reduce((a, b) => a > b ? a : b);
int _menor(List<int> l) => l.reduce((a, b) => a < b ? a : b);

int _faixaScythe(ContextoLinha c) {
  final p = c.n('popularidade');
  return p >= 13 ? 2 : (p >= 7 ? 1 : 0);
}

int _scytheEstrelas(ContextoLinha c) => c.n('estrelas') * (3 + _faixaScythe(c));
int _scytheTerritorios(ContextoLinha c) =>
    c.n('territorios') * (2 + _faixaScythe(c));
int _scytheRecursos(ContextoLinha c) =>
    (c.n('recursos') ~/ 2) * (1 + _faixaScythe(c));

int _conJupiter(ContextoLinha c) => c.n('jupiter') * c.n('casasj').clamp(0, 15);
int _conSaturno(ContextoLinha c) => c.n('saturno') * c.n('provincias');
int _conMercurio(ContextoLinha c) =>
    c.n('mercurio') * 2 * c.n('tipos').clamp(0, 5);
int _conMarte(ContextoLinha c) => c.n('marte') * 2 * c.n('colonos').clamp(0, 6);

int _orleansPostos(ContextoLinha c) => c.n('postos') * c.n('nivel');
int _orleansCidadaos(ContextoLinha c) => c.n('cidadaos') * c.n('nivel');

int _vizires(ContextoLinha c) {
  final meus = c.n('vizires');
  return meus + 10 * c.mesa('vizires').where((q) => q < meus).length;
}

int _verdes1(ContextoLinha c) => c.n('verdes1') * c.n('verdes1');
int _verdes2(ContextoLinha c) => c.n('verdes2') * c.n('verdes2');
int _agricultores(ContextoLinha c) => c.n('agricultores') * c.n('agricultura');
int _artesaos(ContextoLinha c) => c.n('artesaos') * c.n('ferramentas');
int _construtores(ContextoLinha c) => c.n('construtores') * c.n('cabanas');
int _xamas(ContextoLinha c) => c.n('xamas') * c.n('pessoas');

/// [ganha] para quem tem mais, [perde] para quem tem menos; todos iguais, nada.
int _pontas(ContextoLinha c, String id, int ganha, int perde) {
  final mesa = c.mesa(id);
  final mais = _maior(mesa), menos = _menor(mesa), n = c.n(id);
  if (mais == menos) return 0;
  return n == mais ? ganha : (n == menos ? -perde : 0);
}

int _faraos(ContextoLinha c) => _pontas(c, 'faraos', 5, 2);
int _sois(ContextoLinha c) => _pontas(c, 'sois', 5, 5);
int _nilo(ContextoLinha c) => c.tem('enchentes') ? c.n('nilo') : 0;

int _ferreiros(ContextoLinha c) {
  final n = c.n('ferreiros');
  return n * (n + 5) ~/ 2;
}

int _cacadores(ContextoLinha c) => c.n('cacadores') * c.n('cacadores');
int _mineiros(ContextoLinha c) => c.n('mineiros') * c.n('qmineiros');

int _compasso(ContextoLinha c) => c.n('compasso') * c.n('compasso');
int _engrenagem(ContextoLinha c) => c.n('engrenagem') * c.n('engrenagem');
int _tabua(ContextoLinha c) => c.n('tabua') * c.n('tabua');
int _trincas(ContextoLinha c) =>
    7 * _menor([c.n('compasso'), c.n('engrenagem'), c.n('tabua')]);

int _habitat(ContextoLinha c, String id) {
  final mesa = c.mesa(id), n = c.n(id);
  if (n == 0) return 0;
  final iguais = mesa.where((q) => q == n).length;
  final acima = mesa.where((q) => q > n).toList();
  if (mesa.length == 1) return n + (n >= 7 ? 2 : 0);
  if (mesa.length == 2) return n + (acima.isEmpty ? 2 ~/ iguais : 0);
  if (acima.isEmpty) return n + (iguais == 1 ? 3 : (iguais == 2 ? 2 : 1));
  // O 2º lugar só vale sozinho, e só quando o 1º também está sozinho.
  return n + (acima.length == 1 && iguais == 1 ? 1 : 0);
}

int _montanha(ContextoLinha c) => _habitat(c, 'montanha');
int _floresta(ContextoLinha c) => _habitat(c, 'floresta');
int _pradaria(ContextoLinha c) => _habitat(c, 'pradaria');
int _pantano(ContextoLinha c) => _habitat(c, 'pantano');
int _rio(ContextoLinha c) => _habitat(c, 'rio');

int _rioHarmonies(ContextoLinha c) {
  const valor = [0, 0, 2, 5, 8, 11, 15];
  final n = c.n('rio');
  return n <= 6 ? valor[n.clamp(0, 6)] : 15 + 4 * (n - 6);
}

int _templo(ContextoLinha c) {
  final n = c.n('templo');
  if (n <= 0) return 0;
  final lugar = c.mesa('templo').where((q) => q > n).toSet().length;
  return lugar < 3 ? const [10, 7, 4][lugar] : 2;
}

int _estatuas(ContextoLinha c) {
  final n = c.n('estatuas');
  return n <= 5 ? n * (n + 1) ~/ 2 : 15 + 2 * (n - 5);
}

int _expedicao(ContextoLinha c, int i) {
  final cartas = c.n('q$i');
  if (cartas == 0) return 0;
  return (c.n('s$i') - 20) * (1 + c.n('a$i')) + (cartas >= 8 ? 20 : 0);
}

int _exp1(ContextoLinha c) => _expedicao(c, 1);
int _exp2(ContextoLinha c) => _expedicao(c, 2);
int _exp3(ContextoLinha c) => _expedicao(c, 3);
int _exp4(ContextoLinha c) => _expedicao(c, 4);
int _exp5(ContextoLinha c) => _expedicao(c, 5);

int _skullKing(ContextoLinha c) {
  if (!c.preencheu('aposta') || !c.preencheu('feitas')) return 0;
  final aposta = c.n('aposta'), feitas = c.n('feitas');
  if (aposta == 0) return (feitas == 0 ? 10 : -10) * c.rodada;
  return aposta == feitas ? 20 * feitas : -10 * (aposta - feitas).abs();
}

/// Se a soma deste jogador é a menor (ou empata, com [empateServe]).
bool _temMenor(ContextoLinha c, {required bool empateServe}) {
  final minha = c.n('soma');
  for (var i = 0; i < c.todos.length; i++) {
    if (i == c.eu || c.todos[i]['soma'] == null) continue;
    final outra = c.todos[i]['soma']!;
    if (outra < minha || (!empateServe && outra == minha)) return false;
  }
  return true;
}

int _skyjo(ContextoLinha c) {
  final n = c.n('soma');
  if (n <= 0 || !c.tem('fechou')) return n;
  return _temMenor(c, empateServe: false) ? n : 2 * n;
}

int _cabo(ContextoLinha c) {
  final n = c.n('soma');
  if (!c.tem('chamou')) return n;
  return _temMenor(c, empateServe: true) ? 0 : n + 10;
}

int _flip7(ContextoLinha c) => c.n('numeros') * (c.tem('dobro') ? 2 : 1);

int _rummikub(ContextoLinha c) => c.tem('bateu') ? 0 : -c.n('sobrou');
int _rummikubBateu(ContextoLinha c) {
  if (!c.tem('bateu')) return 0;
  return c.mesa('sobrou').fold(0, (s, n) => s + n) - c.n('sobrou');
}

int _jardins(ContextoLinha c) => c.n('jardins') * (c.n('baralho') ~/ 10);

int _makiParty(ContextoLinha c) => premioDeMaioria(
      c.mesa('maki'),
      c.eu,
      c.todos.length >= 6 ? const [6, 4, 2] : const [6, 3],
      Empate.cheio,
    );

int _temaki(ContextoLinha c) =>
    c.mesa('temaki').every((n) => n == 0)
        ? 0
        : _pontas(c, 'temaki', 4, c.todos.length > 2 ? 4 : 0);

int _pudinsParty(ContextoLinha c) =>
    _pontas(c, 'pudim', 6, c.todos.length > 2 ? 6 : 0);

int _edamame(ContextoLinha c) {
  final rivais = c.mesa('edamame').where((n) => n > 0).length - 1;
  return c.n('edamame') * rivais.clamp(0, 4);
}

int _spiritDificuldade(ContextoLinha c) =>
    c.n('dificuldade') * (c.tem('venceu') ? 5 : 2);
int _spiritCartas(ContextoLinha c) => c.tem('venceu') ? 2 * c.n('cartas') : 0;
