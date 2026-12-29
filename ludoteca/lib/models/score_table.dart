import 'dart:convert';

/// Como a partida se decide.
enum TipoTabela {
  /// Cada um soma os seus pontos.
  pontos,

  /// Todos ganham ou todos perdem.
  cooperativo,

  /// Não há pontos: alguém cumpre a condição de vitória.
  vitoriaDireta,
}

/// O que acontece quando dois jogadores empatam num prêmio de maioria.
enum Empate {
  /// Soma os prêmios das posições empatadas e divide (Alhambra, Luna Maris).
  somaEDivide,

  /// Divide só o prêmio daquele lugar (Sushi Go). Empate no 1º cancela o 2º.
  divideOLugar,

  /// Todos os empatados levam o prêmio cheio.
  cheio,

  /// Idem, mas empate no 1º deixa o 2º lugar sem prêmio (Lorenzo).
  cheioSemSegundo,

  /// Empatou, ninguém leva (os camelos do Jaipur).
  somaSoSeUnico,
}

/// O que uma fórmula enxerga: os números deste jogador e os da mesa toda, na
/// rodada em questão.
class ContextoLinha {
  const ContextoLinha(this.todos, this.eu, this.rodada);

  final List<Map<String, int>> todos;
  final int eu;

  /// 1 na primeira rodada.
  final int rodada;

  int n(String id) => todos[eu][id] ?? 0;

  bool tem(String id) => n(id) > 0;

  /// Se a pessoa digitou algo ali, mesmo que zero.
  bool preencheu(String id) => todos[eu].containsKey(id);

  /// Os números de todos os jogadores nesta linha, na ordem da mesa.
  List<int> mesa(String id) => [for (final m in todos) m[id] ?? 0];
}

typedef Formula = int Function(ContextoLinha c);

/// Uma linha da tabela: o que contar e quanto aquilo vale.
class LinhaPontos {
  const LinhaPontos(
    this.id,
    this.icone,
    this.nome, {
    this.vale = 1,
    this.cada = 1,
    this.degraus,
    this.premios,
    this.empate = Empate.somaEDivide,
    this.formula,
    this.simNao = false,
    this.soFinal = false,
    this.comum = false,
    this.automatica = false,
    this.soPreenchida = false,
    this.secao,
    this.dica,
  });

  final String id;

  /// Emoji da linha: carta vermelha, ovo, moeda. Acha-se a linha pelo desenho.
  final String icone;
  final String nome;

  /// Pontos por [cada] unidades. "1 ponto a cada 5 moedas" = vale 1, cada 5.
  /// Zero = a linha só alimenta a conta de outra.
  final int vale;
  final int cada;

  /// Pontos pela quantidade: índice = quantos tem. Passou do fim, vale o último.
  final List<int>? degraus;

  /// Prêmio para quem tem mais: 1º, 2º, 3º... Quem tem zero não concorre.
  final List<int>? premios;
  final Empate empate;

  /// Quando nenhuma das formas acima dá conta.
  final Formula? formula;

  /// Em vez de um número, uma caixa de marcar.
  final bool simNao;

  /// Em jogo de várias rodadas, conta uma vez só, no fim.
  final bool soFinal;

  /// Um número só para a mesa inteira (ex.: o preço do tomate na feira).
  final bool comum;

  /// Não se preenche: o app calcula a partir das outras.
  final bool automatica;

  /// Em branco não pontua, mesmo que "nenhum" valha algo (as frutas do Sushi Go
  /// Party só contam se estiverem no cardápio).
  final bool soPreenchida;

  /// Título de seção que aparece acima desta linha.
  final String? secao;

  /// Explicação mais longa, no toque.
  final String? dica;

  /// O valor em miniatura, para o selo embaixo do ícone: "+5", "−3", "1/5".
  /// Nulo quando não há um número só.
  String? get selo {
    if (automatica || premios != null || degraus != null || formula != null) {
      return null;
    }
    if (vale == 0) return null;
    final v = vale > 0 ? '+$vale' : '−${vale.abs()}';
    if (cada > 1) return '$v/$cada';
    return vale == 1 && !simNao ? null : v;
  }

  /// "5 pts cada", "1 pt a cada 3", "8 / 5 / 2 para quem tem mais".
  String get resumo {
    if (automatica) return 'o app calcula';
    if (premios != null) return '${premios!.join(' / ')} para quem tem mais';
    if (degraus != null) return 'pela quantidade';
    if (formula != null) return 'o app calcula';
    if (vale == 0) return 'só para a conta';
    final pts = vale.abs() == 1 ? 'pt' : 'pts';
    if (simNao) return '$vale $pts';
    if (cada > 1) return '$vale $pts a cada $cada';
    return vale == 1 ? 'vale o número' : '$vale $pts cada';
  }

  int pontos(ContextoLinha c) {
    if (soPreenchida && !c.preencheu(id)) return 0;
    final f = formula;
    if (f != null) return f(c);
    final n = c.n(id);
    final d = degraus;
    if (d != null) return d[n.clamp(0, d.length - 1)];
    final p = premios;
    if (p != null) return premioDeMaioria(c.mesa(id), c.eu, p, empate);
    // `~/` trunca para zero, também nos negativos.
    return (n ~/ cada) * vale;
  }
}

/// Quanto [eu] ganho por estar entre os que têm mais.
int premioDeMaioria(List<int> qtd, int eu, List<int> premios, Empate empate) {
  final n = qtd[eu];
  if (n <= 0) return 0;
  final acima = qtd.where((q) => q > n).length;
  final iguais = qtd.where((q) => q == n).length;

  switch (empate) {
    case Empate.somaEDivide:
      var soma = 0;
      for (var i = acima; i < acima + iguais && i < premios.length; i++) {
        soma += premios[i];
      }
      return soma ~/ iguais;
    case Empate.divideOLugar:
      return acima < premios.length ? premios[acima] ~/ iguais : 0;
    case Empate.cheio:
      // Quem vem logo depois dos empatados em 1º é o 2º, não o 3º.
      final lugar = qtd.where((q) => q > n).toSet().length;
      return lugar < premios.length ? premios[lugar] : 0;
    case Empate.cheioSemSegundo:
      return acima < premios.length ? premios[acima] : 0;
    case Empate.somaSoSeUnico:
      return iguais == 1 && acima < premios.length ? premios[acima] : 0;
  }
}

/// A tabela de pontuação de um jogo.
class TabelaPontos {
  const TabelaPontos({
    required this.id,
    required this.nome,
    required this.icone,
    required this.regra,
    this.tipo = TipoTabela.pontos,
    this.nomes = const [],
    this.bgg = const [],
    this.linhas = const [],
    this.comoVence = const [],
    this.rodadas = 1,
    this.rodadasLivres = false,
    this.nomeRodada = 'Rodada',
    this.menorVence = false,
    this.desempate,
    this.aviso,
  });

  final String id;
  final String nome;

  /// Usado quando o jogo ainda não tem capa.
  final String icone;

  /// Uma frase: como se ganha.
  final String regra;
  final TipoTabela tipo;

  /// Como o jogo pode estar escrito na coleção, já sem acento nem pontuação.
  /// Terminado em `*`, vale para qualquer nome que comece assim.
  final List<String> nomes;

  /// Ids no BoardGameGeek: o jeito mais seguro de reconhecer o jogo.
  final List<int> bgg;

  final List<LinhaPontos> linhas;

  /// Em vitória direta ou cooperativo: de que jeito se ganhou.
  final List<String> comoVence;

  final int rodadas;

  /// Dá para acrescentar rodada (6 Nimmt vai até alguém estourar 66).
  final bool rodadasLivres;
  final String nomeRodada;

  final bool menorVence;
  final String? desempate;

  /// Aparece em destaque quando a tabela não pôde ser conferida no manual.
  final String? aviso;

  bool get temRodadas => rodadas > 1 || rodadasLivres;
  bool get cooperativo => tipo == TipoTabela.cooperativo;
}

/// O que foi digitado: um mapa por jogador, com chave `linha` ou `rodada#linha`.
typedef Respostas = List<Map<String, int>>;

String chaveDaLinha(TabelaPontos t, LinhaPontos l, int rodada) =>
    t.temRodadas && !l.soFinal ? '$rodada#${l.id}' : l.id;

/// A tabela somada.
class ResultadoTabela {
  ResultadoTabela._(this.tabela, this._celulas, this.totais);

  final TabelaPontos tabela;
  final List<Map<String, int>> _celulas;

  /// O total de cada jogador, na ordem da mesa.
  final List<int> totais;

  int celula(int jogador, String chave) => _celulas[jogador][chave] ?? 0;

  factory ResultadoTabela.calcular(
    TabelaPontos t,
    Respostas respostas, {
    int? rodadas,
  }) {
    final nRodadas = t.temRodadas ? (rodadas ?? t.rodadas) : 1;
    final celulas = [for (final _ in respostas) <String, int>{}];
    final totais = List.filled(respostas.length, 0);

    void soma(LinhaPontos l, List<Map<String, int>> mesa, int rodada) {
      for (var j = 0; j < respostas.length; j++) {
        // Quem ainda não preencheu nada fica em zero: sem isto, "nenhum pedido
        // = -5" apareceria antes de qualquer toque.
        if (respostas[j].isEmpty) continue;
        final p = l.pontos(ContextoLinha(mesa, j, rodada));
        celulas[j][chaveDaLinha(t, l, rodada)] = p;
        totais[j] += p;
      }
    }

    for (var r = 1; r <= nRodadas; r++) {
      final mesa = [
        for (final m in respostas)
          {
            for (final l in t.linhas)
              if (!l.soFinal && m[chaveDaLinha(t, l, r)] != null)
                l.id: m[chaveDaLinha(t, l, r)]!,
          },
      ];
      for (final l in t.linhas) {
        if (!l.soFinal) soma(l, mesa, r);
      }
    }
    for (final l in t.linhas) {
      if (l.soFinal) soma(l, respostas, nRodadas);
    }

    return ResultadoTabela._(t, celulas, totais);
  }

  /// Quem está na frente. Mais de um = empate.
  Set<int> get lideres {
    if (totais.isEmpty || _celulas.every((c) => c.isEmpty)) return const {};
    final melhor = totais.reduce(
      (a, b) => (tabela.menorVence ? a < b : a > b) ? a : b,
    );
    return {
      for (var i = 0; i < totais.length; i++)
        if (totais[i] == melhor) i,
    };
  }
}

/// O preenchimento guardado junto do placar, para reabrir a tabela depois.
class DetalhesDaTabela {
  const DetalhesDaTabela({
    required this.tabelaId,
    required this.valores,
    this.rodadas = 1,
    this.comoVenceu,
  });

  final String tabelaId;
  final Map<String, int> valores;
  final int rodadas;
  final String? comoVenceu;

  String paraTexto() => jsonEncode({
        't': tabelaId,
        if (rodadas != 1) 'r': rodadas,
        if (comoVenceu != null) 'c': comoVenceu,
        'v': valores,
      });

  /// Nulo quando não há nada, ou quando o texto não é desta versão do app:
  /// perder o detalhe é melhor do que não conseguir abrir a partida.
  static DetalhesDaTabela? deTexto(String? texto) {
    if (texto == null || texto.isEmpty) return null;
    try {
      final j = jsonDecode(texto) as Map<String, dynamic>;
      return DetalhesDaTabela(
        tabelaId: j['t'] as String,
        rodadas: (j['r'] as num?)?.toInt() ?? 1,
        comoVenceu: j['c'] as String?,
        valores: {
          for (final e in (j['v'] as Map<String, dynamic>).entries)
            e.key: (e.value as num).toInt(),
        },
      );
    } catch (_) {
      return null;
    }
  }
}
