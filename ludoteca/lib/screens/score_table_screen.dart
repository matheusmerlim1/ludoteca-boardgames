import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/game_repository.dart';
import '../data/score_tables.dart';
import '../models/game.dart';
import '../models/play_score.dart';
import '../models/score_table.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/score_line_icon.dart';
import '../widgets/score_table_icon.dart';
import '../widgets/score_table_picker_sheet.dart';

/// Uma coluna da tabela.
class _Coluna {
  _Coluna({this.nome = '', this.pontosAntigos});

  String nome;

  /// Pontos que já estavam no placar, digitados à mão. Voltam intactos se a
  /// tabela não for preenchida.
  final double? pontosAntigos;

  /// Por tabela, para trocar de tabela e voltar sem perder o que foi digitado.
  final Map<String, Map<String, int>> _valores = {};
  final Map<String, TextEditingController> _campos = {};

  Map<String, int> valores(TabelaPontos t) => _valores[t.id] ??= {};

  TextEditingController campo(TabelaPontos t, String chave) =>
      _campos['${t.id}/$chave'] ??= TextEditingController(
        text: valores(t)[chave]?.toString() ?? '',
      );

  void dispose() {
    for (final c in _campos.values) {
      c.dispose();
    }
  }
}

/// Marcar pontuação: você diz quantos tem de cada coisa, o app faz a conta.
///
/// Devolve o placar pronto, ou nulo se a pessoa desistiu.
class ScoreTableScreen extends StatefulWidget {
  const ScoreTableScreen({
    super.key,
    required this.jogo,
    this.caixa,
    this.placar = const [],
    this.jogadores,
    this.sugestoes = const [],
    this.colecao = const [],
    this.repositorio,
  });

  final Game jogo;

  /// A caixa da série que foi à mesa, quando a pessoa marcou uma.
  final Game? caixa;

  final List<PlayScore> placar;
  final int? jogadores;
  final List<String> sugestoes;

  /// Para a lista de tabelas mostrar as capas.
  final List<Game> colecao;

  /// Onde ficam as fotos dos ícones. Sem ele, só os desenhos do app.
  final GameRepository? repositorio;

  static Future<List<PlayScore>?> abrir(
    BuildContext context, {
    required Game jogo,
    Game? caixa,
    List<PlayScore> placar = const [],
    int? jogadores,
    List<String> sugestoes = const [],
    List<Game> colecao = const [],
    GameRepository? repositorio,
  }) =>
      Navigator.of(context).push<List<PlayScore>>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => ScoreTableScreen(
            jogo: jogo,
            caixa: caixa,
            placar: placar,
            jogadores: jogadores,
            sugestoes: sugestoes,
            colecao: colecao,
            repositorio: repositorio,
          ),
        ),
      );

  @override
  State<ScoreTableScreen> createState() => _ScoreTableScreenState();
}

class _ScoreTableScreenState extends State<ScoreTableScreen> {
  late TabelaPontos _tabela;
  late final List<_Coluna> _colunas;

  /// Em cooperativo os números são da mesa, não de cada um.
  final _mesa = _Coluna(nome: 'Mesa');

  int _rodadas = 1;
  int _rodada = 1;

  /// Nulo = quem tem mais pontos. Preenchido quando a pessoa toca num troféu,
  /// que é como se resolve um empate.
  Set<_Coluna>? _vencedores;
  bool? _mesaVenceu;
  String? _comoVenceu;

  @override
  void initState() {
    super.initState();
    final detalhes = widget.placar
        .map((s) => DetalhesDaTabela.deTexto(s.detalhes))
        .whereType<DetalhesDaTabela>()
        .firstOrNull;

    final doJogo =
        (widget.caixa == null ? null : tabelaDoJogo(widget.caixa!)) ??
            tabelaDoJogo(widget.jogo) ??
            tabelaGeral;
    _tabela = tabelaPorId(detalhes?.tabelaId) ?? doJogo;
    _rodadas = detalhes?.rodadas ?? _tabela.rodadas;
    _comoVenceu = detalhes?.comoVenceu;

    _carregaFotos();

    _colunas = [
      for (final s in widget.placar)
        _Coluna(nome: s.playerName, pontosAntigos: s.score),
    ];
    if (_colunas.isEmpty) {
      final n = (widget.jogadores ?? 2).clamp(1, 12);
      _colunas.addAll([for (var i = 0; i < n; i++) _Coluna()]);
    }

    if (widget.placar.isEmpty) return;
    for (var i = 0; i < widget.placar.length; i++) {
      final d = DetalhesDaTabela.deTexto(widget.placar[i].detalhes);
      if (d == null || d.tabelaId != _tabela.id) continue;
      if (_tabela.cooperativo) {
        _mesa.valores(_tabela).addAll(d.valores);
      } else {
        _colunas[i].valores(_tabela).addAll(d.valores);
      }
    }

    final venceram = {
      for (var i = 0; i < widget.placar.length; i++)
        if (widget.placar[i].won) _colunas[i],
    };
    if (_tabela.cooperativo) {
      if (venceram.isNotEmpty) {
        _mesaVenceu = true;
      } else if (detalhes != null) {
        _mesaVenceu = false;
      }
    } else if (venceram.isNotEmpty) {
      _vencedores = venceram;
    }
  }

  @override
  void dispose() {
    for (final c in [..._colunas, ..._removidas, _mesa]) {
      c.dispose();
    }
    super.dispose();
  }

  final List<_Coluna> _removidas = [];

  Map<String, Uint8List> _fotos = const {};

  Future<void> _carregaFotos() async {
    final repo = widget.repositorio;
    if (repo == null) return;
    final tabela = _tabela.id;
    final fotos = await repo.iconesDaTabela(tabela);
    // Trocou de tabela enquanto o banco respondia: esta resposta já é velha.
    if (!mounted || tabela != _tabela.id) return;
    setState(() => _fotos = {
          for (final e in fotos.entries) e.key: base64Decode(e.value),
        });
  }

  /// A explicação da linha e, com banco, a troca do ícone pela foto da peça.
  Future<void> _abreLinha(LinhaPontos l) async {
    final repo = widget.repositorio;
    final acao = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            ScoreLineIcon(
              tabela: _tabela,
              linha: l,
              foto: _fotos[l.id],
              tamanho: 56,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(l.nome)),
          ],
        ),
        content: Text(l.dica ?? 'Vale: ${l.resumo}.'),
        actions: [
          if (repo != null && _fotos[l.id] != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop('desenho'),
              child: const Text('Voltar ao desenho'),
            ),
          if (repo != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop('foto'),
              child: const Text('Usar foto da peça'),
            ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendi'),
          ),
        ],
      ),
    );
    if (acao == null || repo == null || !mounted) return;

    try {
      String? imagem;
      if (acao == 'foto') {
        final r =
            await FilePicker.pickFiles(type: FileType.image, withData: true);
        final bytes = r?.files.firstOrNull?.bytes;
        if (bytes == null) return;
        imagem = await miniaturaDaFoto(bytes);
      }
      await repo.salvarIcone(_tabela.id, l.id, imagem);
      await _carregaFotos();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Não consegui usar essa imagem. Tente outra.'),
      ));
    }
  }

  List<_Coluna> get _colunasDaConta => _tabela.cooperativo ? [_mesa] : _colunas;

  ResultadoTabela _calcula() => ResultadoTabela.calcular(
        _tabela,
        [for (final c in _colunasDaConta) c.valores(_tabela)],
        rodadas: _rodadas,
      );

  Set<_Coluna> _quemVenceu(ResultadoTabela r) {
    if (_tabela.cooperativo) {
      return _mesaVenceu == true ? _colunas.toSet() : const {};
    }
    final escolhidos = _vencedores;
    if (escolhidos != null) return escolhidos;
    if (_tabela.tipo != TipoTabela.pontos) return const {};
    return {for (final i in r.lideres) _colunas[i]};
  }

  String _nome(_Coluna c) =>
      c.nome.isEmpty ? 'Jogador ${_colunas.indexOf(c) + 1}' : c.nome;

  void _digitou(LinhaPontos l, String chave, _Coluna coluna, String texto) {
    setState(() {
      final n = int.tryParse(texto);
      for (final c in l.comum ? _colunasDaConta : [coluna]) {
        if (n == null) {
          c.valores(_tabela).remove(chave);
        } else {
          c.valores(_tabela)[chave] = n;
        }
      }
      // Mudou a conta, muda o vencedor: um troféu marcado antes ficaria
      // apontando para quem já não está na frente.
      _vencedores = null;
    });
  }

  void _marcaTrofeu(_Coluna c, ResultadoTabela r) => setState(() {
        final atual = {..._quemVenceu(r)};
        atual.contains(c) ? atual.remove(c) : atual.add(c);
        _vencedores = atual;
      });

  void _adicionaJogador([String nome = '']) => setState(() {
        final nova = _Coluna(nome: nome);
        // Os números da mesa inteira valem para quem chega depois também.
        if (_colunas.isNotEmpty) {
          final modelo = _colunas.first.valores(_tabela);
          for (var r = 1; r <= _rodadas; r++) {
            for (final l in _tabela.linhas.where((l) => l.comum)) {
              final chave = chaveDaLinha(_tabela, l, r);
              if (modelo[chave] != null) {
                nova.valores(_tabela)[chave] = modelo[chave]!;
              }
            }
          }
        }
        _colunas.add(nova);
      });

  void _usaSugestao(String nome) {
    final vazia = _colunas.where((c) => c.nome.isEmpty).firstOrNull;
    if (vazia == null) return _adicionaJogador(nome);
    setState(() => vazia.nome = nome);
  }

  List<String> get _sugestoesLivres => [
        for (final s in widget.sugestoes)
          if (!_colunas.any((c) => normalizaNome(c.nome) == normalizaNome(s)))
            s,
      ];

  Future<void> _editaNome(_Coluna c) async {
    final r = await showDialog<({String nome, bool remover})>(
      context: context,
      builder: (_) => _DialogoNome(
        nome: c.nome,
        rotulo: _nome(c),
        podeRemover: _colunas.length > 1,
      ),
    );
    if (r == null || !mounted) return;
    setState(() {
      if (r.remover) {
        _colunas.remove(c);
        _vencedores?.remove(c);
        // Só é descartada com a tela: o campo ainda está montado neste quadro.
        _removidas.add(c);
      } else {
        c.nome = r.nome;
      }
    });
  }

  Future<void> _trocaTabela() async {
    final t = await ScoreTablePickerSheet.show(context, jogos: widget.colecao);
    if (t == null || !mounted || t.id == _tabela.id) return;
    setState(() {
      _tabela = t;
      _rodadas = t.rodadas;
      _rodada = 1;
      _vencedores = null;
      _comoVenceu = null;
      _fotos = const {};
    });
    await _carregaFotos();
  }

  void _salvar() {
    final r = _calcula();
    final venceram = _quemVenceu(r);

    // Número da mesa inteira está em todas as colunas; não é sinal de uso.
    final daMesa = {
      for (final l in _tabela.linhas)
        if (l.comum)
          for (var n = 1; n <= _rodadas; n++) chaveDaLinha(_tabela, l, n),
    };
    bool vazia(_Coluna c) =>
        c.nome.isEmpty &&
        c.valores(_tabela).keys.every(daMesa.contains) &&
        !(_vencedores?.contains(c) ?? false);
    // Coluna que ninguém usou não vira jogador.
    final usadas = [
      for (final c in _colunas)
        if (!vazia(c)) c
    ];

    final semNome = usadas.where((c) => c.nome.isEmpty).firstOrNull;
    if (semNome != null || usadas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
          'Falta o nome: toque em "${_nome(semNome ?? _colunas.first)}" para '
          'dizer quem é.',
        ),
      ));
      return;
    }
    if (_tabela.cooperativo && _mesaVenceu == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Marque se a mesa venceu ou perdeu.'),
      ));
      return;
    }

    Navigator.of(context).pop([
      for (final c in usadas) _paraPlacar(c, r, venceram.contains(c)),
    ]);
  }

  PlayScore _paraPlacar(_Coluna c, ResultadoTabela r, bool venceu) {
    final dona = _tabela.cooperativo ? _mesa : c;
    final valores = dona.valores(_tabela);
    final indice = _colunasDaConta.indexOf(dona);
    final contaPontos = _tabela.linhas.any((l) => l.vale != 0);
    // O detalhe só acompanha pontos que saíram desta tabela.
    final manteveAntigos = valores.isEmpty && c.pontosAntigos != null;

    return PlayScore(
      playerName: c.nome,
      score: valores.isEmpty
          ? c.pontosAntigos
          : (contaPontos ? r.totais[indice].toDouble() : null),
      won: venceu,
      detalhes: manteveAntigos
          ? null
          : DetalhesDaTabela(
              tabelaId: _tabela.id,
              rodadas: _rodadas,
              comoVenceu: _comoVenceu,
              valores: valores,
            ).paraTexto(),
    );
  }

  // ------------------------------------------------------------------- tela

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final viz = context.viz;
    final r = _calcula();
    final venceram = _quemVenceu(r);
    final sugestoes = _sugestoesLivres;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marcar pontuação'),
        actions: [
          TextButton(
            onPressed: _trocaTabela,
            child: const Text('Trocar tabela'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Cabecalho(tabela: _tabela, jogo: _jogoDaTabela()),
          const SizedBox(height: 14),
          if (sugestoes.isNotEmpty) ...[
            Text('Quem jogou', style: text.labelSmall),
            const SizedBox(height: 4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final s in sugestoes)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: Text(s),
                        onPressed: () => _usaSugestao(s),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (_tabela.temRodadas) _escolheRodada(),
          if (_tabela.tipo != TipoTabela.pontos) ...[
            _listaDeJogadores(r, venceram),
            const SizedBox(height: 12),
          ],
          if (_tabela.cooperativo) _resultadoDaMesa(),
          if (_tabela.comoVence.isNotEmpty) _escolheComoVenceu(),
          if (_tabela.linhas.isNotEmpty)
            Text(
              widget.repositorio == null
                  ? 'Toque num item para ver a regra.'
                  : 'Toque num item para ver a regra ou trocar o ícone pela '
                      'foto da sua peça.',
              style: text.bodySmall,
            ),
          if (_tabela.linhas.isNotEmpty)
            _Grade(
              tabela: _tabela,
              colunas: _colunasDaConta,
              rodada: _rodada,
              rodadas: _rodadas,
              resultado: r,
              venceram: venceram,
              nome: (c) => identical(c, _mesa) ? 'Mesa' : _nome(c),
              fotos: _fotos,
              onLinha: _abreLinha,
              onDigitou: _digitou,
              onNome: _tabela.cooperativo ? null : _editaNome,
              onTrofeu: _tabela.cooperativo ? null : (c) => _marcaTrofeu(c, r),
            ),
          if (_tabela.tipo == TipoTabela.pontos)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _adicionaJogador,
                icon: const Icon(Icons.person_add_alt, size: 18),
                label: const Text('Adicionar jogador'),
              ),
            ),
          if (_tabela.desempate != null) ...[
            const SizedBox(height: 4),
            Text(
              '${_tabela.desempate} Toque no troféu para dizer quem ganhou.',
              style: text.bodySmall?.copyWith(color: viz.inkSecondary),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_tabela.tipo == TipoTabela.pontos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    [
                      for (var i = 0; i < _colunas.length; i++)
                        '${_nome(_colunas[i])} ${r.totais[i]}',
                    ].join('  ·  '),
                    key: const Key('resumo-dos-totais'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _salvar,
                child: const Text('Usar este placar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// O jogo de quem é a tabela na tela. Depois de "Trocar tabela", a capa tem
  /// de ser a do jogo escolhido, não a do jogo da partida.
  Game? _jogoDaTabela() {
    bool serve(Game j) => tabelaDoJogo(j)?.id == _tabela.id;
    final daPartida = [if (widget.caixa != null) widget.caixa!, widget.jogo];
    if (_tabela.id == tabelaGeral.id || _tabela.id == tabelaGeralMenor.id) {
      return widget.jogo;
    }
    return daPartida.where(serve).firstOrNull ??
        widget.colecao.where(serve).firstOrNull;
  }

  Widget _escolheRodada() => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var n = 1; n <= _rodadas; n++)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text('${_tabela.nomeRodada} $n'),
                    selected: _rodada == n,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _rodada = n),
                  ),
                ),
              if (_tabela.rodadasLivres)
                ActionChip(
                  avatar: const Icon(Icons.add, size: 18),
                  label: Text(_tabela.nomeRodada),
                  onPressed: () => setState(() => _rodada = ++_rodadas),
                ),
            ],
          ),
        ),
      );

  /// Sem pontos não há colunas: basta uma lista de quem estava na mesa.
  Widget _listaDeJogadores(ResultadoTabela r, Set<_Coluna> venceram) => Card(
        child: Column(
          children: [
            for (final c in _colunas)
              ListTile(
                title: Text(_nome(c)),
                subtitle:
                    c.nome.isEmpty ? const Text('Toque para dar o nome') : null,
                onTap: () => _editaNome(c),
                trailing: _tabela.cooperativo
                    ? null
                    : _Trofeu(
                        venceu: venceram.contains(c),
                        nome: _nome(c),
                        onTap: () => _marcaTrofeu(c, r),
                      ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _adicionaJogador,
                icon: const Icon(Icons.person_add_alt, size: 18),
                label: const Text('Adicionar jogador'),
              ),
            ),
          ],
        ),
      );

  Widget _resultadoDaMesa() => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: SegmentedButton<bool>(
          emptySelectionAllowed: true,
          segments: const [
            ButtonSegment(
              value: true,
              label: Text('Vencemos'),
              icon: Icon(Icons.emoji_events_outlined),
            ),
            ButtonSegment(
              value: false,
              label: Text('Perdemos'),
              icon: Icon(Icons.close),
            ),
          ],
          selected: {if (_mesaVenceu != null) _mesaVenceu!},
          onSelectionChanged: (s) =>
              setState(() => _mesaVenceu = s.isEmpty ? null : s.first),
        ),
      );

  Widget _escolheComoVenceu() => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            for (final c in _tabela.comoVence)
              ChoiceChip(
                label: Text(c),
                selected: _comoVenceu == c,
                showCheckmark: false,
                onSelected: (s) => setState(() => _comoVenceu = s ? c : null),
              ),
          ],
        ),
      );
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.tabela, required this.jogo});

  final TabelaPontos tabela;
  final Game? jogo;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final viz = context.viz;
    final aviso = tabela.aviso;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ScoreTableIcon(tabela: tabela, jogo: jogo, tamanho: 64),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tabela.nome, style: text.titleMedium),
                  const SizedBox(height: 2),
                  Text(tabela.regra, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ),
        if (aviso != null) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: viz.inkSecondary),
              const SizedBox(width: 8),
              Expanded(child: Text(aviso, style: text.bodySmall)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Trofeu extends StatelessWidget {
  const _Trofeu(
      {required this.venceu, required this.nome, required this.onTap});

  final bool venceu;
  final String nome;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        tooltip: '$nome venceu',
        isSelected: venceu,
        icon: Icon(
          venceu ? Icons.emoji_events : Icons.emoji_events_outlined,
          color: venceu ? context.viz.serie(3) : context.viz.inkMuted,
        ),
      );
}

/// A tabela em si: os itens parados à esquerda, uma coluna por jogador à
/// direita, rolando de lado quando não cabem.
class _Grade extends StatelessWidget {
  const _Grade({
    required this.tabela,
    required this.colunas,
    required this.rodada,
    required this.rodadas,
    required this.resultado,
    required this.venceram,
    required this.nome,
    required this.fotos,
    required this.onLinha,
    required this.onDigitou,
    required this.onNome,
    required this.onTrofeu,
  });

  final TabelaPontos tabela;
  final List<_Coluna> colunas;
  final int rodada;
  final int rodadas;
  final ResultadoTabela resultado;
  final Set<_Coluna> venceram;
  final String Function(_Coluna) nome;
  final Map<String, Uint8List> fotos;
  final void Function(LinhaPontos) onLinha;
  final void Function(LinhaPontos, String chave, _Coluna, String) onDigitou;
  final void Function(_Coluna)? onNome;
  final void Function(_Coluna)? onTrofeu;

  @override
  Widget build(BuildContext context) {
    // As duas metades são colunas separadas; a altura fixa por linha é o que
    // as mantém alinhadas, então ela cresce com a letra do aparelho.
    final escala = MediaQuery.textScalerOf(context).scale(10) / 10;
    final f = escala.clamp(1.0, 2.0);
    final hLinha = 70 * f, hSecao = 34 * f, hTopo = 52 * f, hTotal = 78 * f;
    final viz = context.viz;
    final text = Theme.of(context).textTheme;

    final linhas = [
      for (final l in tabela.linhas)
        if (!l.soFinal || rodada == rodadas) l,
    ];

    Widget faixa(double altura, Widget filho, {bool divisa = true}) =>
        Container(
          height: altura,
          width: double.infinity,
          decoration: divisa
              ? BoxDecoration(
                  border: Border(top: BorderSide(color: viz.gridline)))
              : null,
          child: filho,
        );

    return LayoutBuilder(
      builder: (context, espaco) {
        final wItem = (espaco.maxWidth * 0.48).clamp(146.0, 300.0);
        final sobra = espaco.maxWidth - wItem;
        final wColuna = (sobra / colunas.length).clamp(84.0 * f, 180.0);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: wItem,
              child: Column(
                children: [
                  SizedBox(height: hTopo),
                  for (final l in linhas) ...[
                    if (l.secao != null)
                      faixa(
                        hSecao,
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Text(
                            l.secao!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium?.copyWith(
                              color: viz.inkSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    faixa(
                        hLinha,
                        _Item(
                          tabela: tabela,
                          linha: l,
                          foto: fotos[l.id],
                          onTap: () => onLinha(l),
                        ),
                        divisa: l.secao == null),
                  ],
                  faixa(
                    hTotal,
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Total', style: text.titleMedium),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var j = 0; j < colunas.length; j++)
                      SizedBox(
                        width: wColuna,
                        child: Column(
                          children: [
                            SizedBox(
                              height: hTopo,
                              child: _topo(context, colunas[j]),
                            ),
                            for (final l in linhas) ...[
                              if (l.secao != null)
                                faixa(hSecao, const SizedBox()),
                              faixa(
                                hLinha,
                                _celula(context, l, j),
                                divisa: l.secao == null,
                              ),
                            ],
                            faixa(hTotal, _total(context, j)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _topo(BuildContext context, _Coluna c) {
    final rotulo = Text(
      nome(c),
      maxLines: 2,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
    );
    final editar = onNome;
    if (editar == null) return Center(child: rotulo);
    return TextButton(
      onPressed: () => editar(c),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      child: rotulo,
    );
  }

  Widget _celula(BuildContext context, LinhaPontos l, int j) {
    final c = colunas[j];
    final chave = chaveDaLinha(tabela, l, rodada);
    final pts = resultado.celula(j, chave);
    final viz = context.viz;

    final Widget campo;
    if (l.automatica) {
      campo = const SizedBox.shrink();
    } else if (l.simNao) {
      campo = Checkbox(
        key: ValueKey('${tabela.id}/$chave/$j'),
        semanticLabel: '${l.nome}, ${nome(c)}',
        value: (c.valores(tabela)[chave] ?? 0) > 0,
        onChanged: (v) => onDigitou(l, chave, c, v == true ? '1' : ''),
      );
    } else {
      campo = Semantics(
        label: '${l.nome}, ${nome(c)}',
        child: TextField(
          key: ValueKey('${tabela.id}/$chave/$j'),
          // Linha comum: as colunas dividem o mesmo campo, e escrever numa
          // escreve em todas.
          controller: (l.comum ? colunas.first : c).campo(tabela, chave),
          onChanged: (v) => onDigitou(l, chave, c, v),
          keyboardType: const TextInputType.numberWithOptions(signed: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^-?\d{0,5}')),
          ],
          textAlign: TextAlign.center,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 9),
          ),
        ),
      );
    }

    // Só mostra a conta quando ela é diferente do que foi digitado.
    final digitado = c.valores(tabela)[chave];
    final mostra = l.automatica ||
        (l.vale != 0 && digitado != null && (l.simNao || pts != digitado));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: campo),
          if (mostra)
            Text(
              '= $pts',
              style: TextStyle(
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: pts < 0 ? viz.critical : viz.inkSecondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _total(BuildContext context, int j) {
    final c = colunas[j];
    final marcar = onTrofeu;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${resultado.totais[j]}',
          key: ValueKey('total/$j'),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.1),
        ),
        if (marcar != null)
          Flexible(
            child: _Trofeu(
              venceu: venceram.contains(c),
              nome: nome(c),
              onTap: () => marcar(c),
            ),
          ),
      ],
    );
  }
}

/// O nome da linha, com a peça desenhada e quanto ela vale.
class _Item extends StatelessWidget {
  const _Item({
    required this.tabela,
    required this.linha,
    required this.foto,
    required this.onTap,
  });

  final TabelaPontos tabela;
  final LinhaPontos linha;
  final Uint8List? foto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final viz = context.viz;
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          ScoreLineIcon(tabela: tabela, linha: linha, foto: foto),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  linha.nome,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, height: 1.15),
                ),
                Text(
                  linha.resumo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: viz.inkSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogoNome extends StatefulWidget {
  const _DialogoNome({
    required this.nome,
    required this.rotulo,
    required this.podeRemover,
  });

  final String nome;
  final String rotulo;
  final bool podeRemover;

  @override
  State<_DialogoNome> createState() => _DialogoNomeState();
}

class _DialogoNomeState extends State<_DialogoNome> {
  late final _campo = TextEditingController(text: widget.nome);

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _fecha() =>
      Navigator.of(context).pop((nome: _campo.text.trim(), remover: false));

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.rotulo),
        content: TextField(
          controller: _campo,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nome'),
          onSubmitted: (_) => _fecha(),
        ),
        actions: [
          if (widget.podeRemover)
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop((nome: '', remover: true)),
              child: const Text('Tirar da mesa'),
            ),
          TextButton(onPressed: _fecha, child: const Text('OK')),
        ],
      );
}
