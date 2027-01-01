import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/game.dart';
import '../models/play.dart';
import '../services/share_service.dart';
import '../stats/periodo.dart';
import '../theme.dart';
import '../widgets/period_poster.dart';

/// Baixa (ou lê do cache) e decodifica uma capa. Nulo quando não deu.
typedef CarregadorDeCapa = Future<ui.Image?> Function(String url);

Future<ui.Image?> carregarCapaDaRede(String url) {
  final pronto = Completer<ui.Image?>();
  final fluxo = ResizeImage.resizeIfNeeded(
    520,
    null,
    CachedNetworkImageProvider(url),
  ).resolve(ImageConfiguration.empty);
  final ouvinte = ImageStreamListener(
    (info, _) {
      if (!pronto.isCompleted) pronto.complete(info.image.clone());
      info.dispose();
    },
    onError: (_, __) {
      if (!pronto.isCompleted) pronto.complete(null);
    },
  );
  fluxo.addListener(ouvinte);
  final limite = Timer(const Duration(seconds: 20), () {
    if (!pronto.isCompleted) pronto.complete(null);
  });
  return pronto.future.whenComplete(() {
    limite.cancel();
    fluxo.removeListener(ouvinte);
  });
}

/// Escolhe o período, mostra o cartaz e compartilha a imagem.
class PeriodImageScreen extends StatefulWidget {
  const PeriodImageScreen({
    super.key,
    required this.plays,
    required this.entryPorId,
    this.carregarCapa = carregarCapaDaRede,
    this.hoje,
  });

  final List<Play> plays;
  final GameEntry? Function(int id) entryPorId;
  final CarregadorDeCapa carregarCapa;

  /// Data fixa, para os testes.
  final DateTime? hoje;

  @override
  State<PeriodImageScreen> createState() => _PeriodImageScreenState();
}

class _PeriodImageScreenState extends State<PeriodImageScreen> {
  final _cartaz = GlobalKey();
  late final DateTime _hoje = widget.hoje ?? DateTime.now();

  late final int _primeiroAno;
  late final int _ultimoAno;
  late int _ano;
  var _tipo = TipoDePeriodo.ano;

  late Periodo _periodo;
  late ResumoDoPeriodo _resumo;

  /// Por endereço: voltar a um período já visto não baixa nada de novo.
  final _imagens = <String, ui.Image>{};
  Map<int, ui.Image> _capas = const {};
  int _faltam = 0;
  int _semCapa = 0;

  /// Sobe a cada troca de período, para a carga antiga parar.
  int _vez = 0;
  bool _compartilhando = false;

  @override
  void initState() {
    super.initState();
    final anos = {for (final p in widget.plays) p.playedAt.year};
    _primeiroAno = anos.fold(_hoje.year, math.min);
    _ultimoAno = anos.fold(_hoje.year, math.max);
    // Em janeiro, com o ano ainda sem partida, abre no que acabou.
    _ano = anos.contains(_hoje.year) || anos.isEmpty
        ? _hoje.year
        : anos.reduce(math.max);
    _monta();
  }

  @override
  void dispose() {
    _vez++;
    for (final i in _imagens.values) {
      i.dispose();
    }
    super.dispose();
  }

  void _escolhe({TipoDePeriodo? tipo, int? ano}) => setState(() {
        _tipo = tipo ?? _tipo;
        _ano = ano ?? _ano;
        _monta();
      });

  void _monta() {
    _periodo = Periodo(_tipo, ano: _ano, hoje: _hoje);
    _resumo = ResumoDoPeriodo(_periodo, widget.plays, widget.entryPorId);
    unawaited(_carregaCapas());
  }

  Future<void> _carregaCapas() async {
    final vez = ++_vez;
    final jogos = _resumo.jogos;
    // Capa grande pede a imagem grande; em mosaico cheio a miniatura basta e
    // pesa quarenta vezes menos.
    final grande = colunasDoCartaz(jogos.length) <= 5;
    final capas = <int, ui.Image>{};
    _capas = capas;
    _faltam = jogos.length;
    _semCapa = 0;

    final fila = [...jogos];
    Future<void> trabalha() async {
      while (fila.isNotEmpty) {
        final g = fila.removeAt(0).entry.game;
        final urls = {
          if (grande) g.imageUrl,
          g.thumbUrl,
          g.imageUrl,
        }.whereType<String>().where((u) => u.isNotEmpty);

        ui.Image? imagem;
        for (final u in urls) {
          imagem = _imagens[u];
          if (imagem != null) break;
          final nova = await widget.carregarCapa(u);
          if (!mounted) {
            nova?.dispose();
            return;
          }
          if (nova == null) continue;
          // Outro período pode ter baixado a mesma enquanto esta vinha.
          if (_imagens.containsKey(u)) {
            nova.dispose();
          } else {
            _imagens[u] = nova;
          }
          imagem = _imagens[u];
          break;
        }
        if (vez != _vez) return;
        if (imagem != null) {
          capas[g.id!] = imagem;
        } else if (urls.isNotEmpty) {
          _semCapa++;
        }
        setState(() => _faltam--);
      }
    }

    // Fora do quadro atual: isto é chamado de dentro do initState/setState.
    await Future<void>.value();
    await Future.wait([for (var i = 0; i < 6; i++) trabalha()]);
  }

  Future<void> _compartilhar() async {
    const servico = ShareService();
    final texto = servico.textoDoPeriodo(_periodo, _resumo);
    final periodo = _periodo;
    setState(() => _compartilhando = true);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final altura = _cartaz.currentContext?.size?.height ?? 1;
      final Uint8List? png = await capturaPng(
        _cartaz,
        // 1080 px de largura, menos se ficar alta demais para o aparelho.
        escala: math.min(2, 4000 / altura),
      );
      if (png == null) {
        await servico.compartilhar(texto, assunto: periodo.titulo);
      } else {
        await servico.compartilharImagem(
          png,
          nomeDoArquivo: 'ludoteca-${periodo.arquivo}.png',
          texto: texto,
          assunto: periodo.titulo,
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Não consegui compartilhar a imagem.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _compartilhando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viz = context.viz;
    final text = Theme.of(context).textTheme;
    final vazio = _resumo.jogos.isEmpty;
    final movel = _tipo == TipoDePeriodo.ultimos6;
    final carregando = _faltam > 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Imagem do período')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed:
                vazio || carregando || _compartilhando ? null : _compartilhar,
            icon: const Icon(Icons.ios_share),
            label: Text(
              !vazio && carregando
                  ? 'Carregando capas: faltam $_faltam'
                  : 'Compartilhar imagem',
            ),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: larguraDoCartaz + 32),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: movel || _ano <= _primeiroAno
                          ? null
                          : () => _escolhe(ano: _ano - 1),
                      icon: const Icon(Icons.chevron_left),
                      tooltip: 'Ano anterior',
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '$_ano',
                        style: text.titleMedium
                            ?.copyWith(color: movel ? viz.inkMuted : null),
                      ),
                    ),
                    IconButton(
                      onPressed: movel || _ano >= _ultimoAno
                          ? null
                          : () => _escolhe(ano: _ano + 1),
                      icon: const Icon(Icons.chevron_right),
                      tooltip: 'Próximo ano',
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final t in TipoDePeriodo.values)
                      ChoiceChip(
                        label: Text(t.rotulo),
                        selected: _tipo == t,
                        showCheckmark: false,
                        onSelected: (_) => _escolhe(tipo: t),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (!carregando && _semCapa > 0)
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _semCapa == 1
                            ? '1 capa não carregou.'
                            : '$_semCapa capas não carregaram.',
                        style: text.bodySmall,
                      ),
                      TextButton(
                        onPressed: _escolhe,
                        child: const Text('Tentar de novo'),
                      ),
                    ],
                  ),
                if (vazio)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'Nenhuma partida registrada de ${_periodo.datas}.',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                  )
                else
                  Semantics(
                    image: true,
                    label: '${_periodo.titulo}: ${_resumo.jogos.length} jogos, '
                        '${_resumo.partidas} partidas',
                    excludeSemantics: true,
                    child: FittedBox(
                      child: RepaintBoundary(
                        key: _cartaz,
                        child: PeriodPoster(
                          periodo: _periodo,
                          resumo: _resumo,
                          capas: _capas,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
