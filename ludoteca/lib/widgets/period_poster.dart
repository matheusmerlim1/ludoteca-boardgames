import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../stats/periodo.dart';

/// Largura do cartaz em pontos. Fixa, para a imagem sair igual em qualquer
/// tela: a prévia só encolhe o desenho pronto.
const larguraDoCartaz = 540.0;

const _fundo = Color(0xFF1B1B1F);
const _tinta = Color(0xFFF4F3EF);
const _tintaFraca = Color(0xFFB9B8B2);

/// Colunas do mosaico: poucos jogos ganham capas grandes.
int colunasDoCartaz(int jogos) {
  const limites = [1, 4, 9, 16, 30, 42, 64, 90];
  for (var i = 0; i < limites.length; i++) {
    if (jogos <= limites[i]) return i + 1;
  }
  return 10;
}

/// O cartaz dos jogos de um período: totais em cima, capas embaixo, cada uma
/// com o número de partidas.
class PeriodPoster extends StatelessWidget {
  const PeriodPoster({
    super.key,
    required this.periodo,
    required this.resumo,
    required this.capas,
  });

  final Periodo periodo;
  final ResumoDoPeriodo resumo;

  /// Capas já decodificadas, por id do jogo. Chegam prontas porque o mosaico
  /// precisa da proporção de cada uma para encaixar.
  final Map<int, ui.Image> capas;

  @override
  Widget build(BuildContext context) {
    const margem = 10.0;
    const vao = 6.0;
    final colunas = colunasDoCartaz(resumo.jogos.length);
    // Um jogo só não precisa ocupar o cartaz inteiro.
    final larguraUtil = colunas == 1 ? 300.0 : larguraDoCartaz - margem * 2;
    final largura = (larguraUtil - vao * (colunas - 1)) / colunas;

    // Cada capa entra na coluna mais curta: os mais jogados ficam no alto.
    final alturas = List.filled(colunas, 0.0);
    final pecas = List.generate(colunas, (_) => <Widget>[]);
    for (final j in resumo.jogos) {
      final capa = capas[j.entry.id];
      final proporcao =
          capa == null ? 1.0 : (capa.height / capa.width).clamp(0.55, 2.1);
      final altura = largura * proporcao;
      var c = 0;
      for (var i = 1; i < colunas; i++) {
        if (alturas[i] < alturas[c] - 0.5) c = i;
      }
      alturas[c] += altura + vao;
      pecas[c].add(Padding(
        padding: const EdgeInsets.only(bottom: vao),
        child: SizedBox(
          width: largura,
          height: altura,
          child: _Capa(jogo: j, imagem: capa, largura: largura),
        ),
      ));
    }

    return MediaQuery.withNoTextScaling(
      child: DefaultTextStyle(
        style: DefaultTextStyle.of(context).style.copyWith(
              color: _tinta,
              decoration: TextDecoration.none,
            ),
        child: Container(
          width: larguraDoCartaz,
          color: _fundo,
          child: CustomPaint(
            painter: const _Estampa(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(margem, 20, margem, 10),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      periodo.titulo.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    periodo.datas,
                    style: const TextStyle(fontSize: 12, color: _tintaFraca),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Numero('${resumo.jogos.length}',
                          resumo.jogos.length == 1 ? 'JOGO' : 'JOGOS'),
                      const _Divisor(),
                      _Numero('${resumo.novos}',
                          resumo.novos == 1 ? 'NOVO' : 'NOVOS'),
                      const _Divisor(),
                      _Numero('${resumo.partidas}',
                          resumo.partidas == 1 ? 'PARTIDA' : 'PARTIDAS'),
                      const _Divisor(),
                      _Numero(resumo.horasCurtas, 'HORAS'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var c = 0; c < colunas; c++) ...[
                        if (c > 0) const SizedBox(width: vao),
                        Column(children: pecas[c]),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Ludoteca',
                    style: TextStyle(fontSize: 12, color: _tintaFraca),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.valor, this.rotulo);

  final String valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valor,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
            ),
            Text(
              rotulo,
              style: const TextStyle(
                fontSize: 12,
                letterSpacing: 0.6,
                color: _tintaFraca,
              ),
            ),
          ],
        ),
      );
}

class _Divisor extends StatelessWidget {
  const _Divisor();

  @override
  Widget build(BuildContext context) =>
      Container(width: 3, height: 26, color: const Color(0xFF55545A));
}

class _Capa extends StatelessWidget {
  const _Capa({
    required this.jogo,
    required this.imagem,
    required this.largura,
  });

  final JogoDoPeriodo jogo;
  final ui.Image? imagem;
  final double largura;

  @override
  Widget build(BuildContext context) {
    // Selos acompanham a capa, com piso para continuarem legíveis.
    final letra = (largura * 0.13).clamp(9.0, 20.0);
    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        if (imagem != null)
          RawImage(
            image: imagem,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
          )
        else
          // Sem capa, o nome: iniciais não diriam nada a quem recebe.
          Container(
            color: const Color(0xFF3A3940),
            padding: EdgeInsets.fromLTRB(5, letra * 2, 5, letra * 2),
            alignment: Alignment.center,
            child: Text(
              jogo.entry.displayName,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: letra,
                height: 1.15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            constraints: BoxConstraints(minWidth: letra * 2),
            padding: EdgeInsets.symmetric(
                horizontal: letra * 0.45, vertical: letra * 0.15),
            color: const Color(0xE6202024),
            alignment: Alignment.center,
            child: Text(
              '${jogo.partidas}',
              style: TextStyle(fontSize: letra, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        if (jogo.novo)
          Positioned(
            right: -5,
            top: -5,
            child: CustomPaint(
              painter: const _Estrela(),
              child: SizedBox.square(
                dimension: letra * 2.45,
                child: Center(
                  child: Transform.rotate(
                    angle: 0.2,
                    child: Text(
                      'NOVO',
                      style: TextStyle(
                        fontSize: letra * 0.68,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Selo vermelho de pontas.
class _Estrela extends CustomPainter {
  const _Estrela();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final forma = Path();
    const pontas = 14;
    for (var i = 0; i < pontas * 2; i++) {
      final raio = i.isEven ? r : r * 0.84;
      final a = math.pi * i / pontas;
      final p = c + Offset(math.cos(a), math.sin(a)) * raio;
      i == 0 ? forma.moveTo(p.dx, p.dy) : forma.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(forma..close(), Paint()..color = const Color(0xFFCC1F2F));
  }

  @override
  bool shouldRepaint(_Estrela old) => false;
}

/// Fundo com dados, hexágonos e cartas bem apagados.
class _Estampa extends CustomPainter {
  const _Estampa();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final traco = Paint()
      ..color = const Color(0x12FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final cheio = Paint()..color = const Color(0x12FFFFFF);

    const passo = 58.0;
    var linha = 0;
    for (var y = 24.0; y < size.height + passo; y += passo, linha++) {
      var col = linha;
      for (var x = linha.isEven ? 20.0 : 49.0;
          x < size.width + passo;
          x += passo, col++) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(((col * 7 + linha * 3) % 5 - 2) * 0.16);
        switch (col % 3) {
          case 0:
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromCircle(center: Offset.zero, radius: 10),
                  const Radius.circular(4)),
              traco,
            );
            for (final p in const [
              Offset(-4.5, -4.5),
              Offset.zero,
              Offset(4.5, 4.5),
            ]) {
              canvas.drawCircle(p, 1.7, cheio);
            }
          case 1:
            final h = Path();
            for (var i = 0; i < 6; i++) {
              final a = math.pi / 3 * i;
              final p = Offset(math.cos(a), math.sin(a)) * 12;
              i == 0 ? h.moveTo(p.dx, p.dy) : h.lineTo(p.dx, p.dy);
            }
            canvas.drawPath(h..close(), traco);
          default:
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromCenter(center: Offset.zero, width: 15, height: 21),
                  const Radius.circular(3)),
              cheio,
            );
        }
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_Estampa old) => false;
}
