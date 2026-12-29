import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/score_icons.dart';
import '../models/score_table.dart';
import '../theme.dart';

/// O ícone de uma linha da tabela: a foto que a pessoa escolheu, a peça
/// desenhada na forma e na cor do jogo, ou o emoji. Embaixo, quanto vale.
class ScoreLineIcon extends StatelessWidget {
  const ScoreLineIcon({
    super.key,
    required this.tabela,
    required this.linha,
    this.foto,
    this.tamanho = 34,
  });

  final TabelaPontos tabela;
  final LinhaPontos linha;
  final Uint8List? foto;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final viz = context.viz;
    final peca = pecaDaLinha(tabela.id, linha.id);
    final selo = linha.selo;

    Widget emoji(double t) => Text(
          linha.icone,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: t, height: 1.1),
        );

    final Widget desenho;
    if (foto != null) {
      desenho = ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.memory(foto!, fit: BoxFit.cover, gaplessPlayback: true),
      );
    } else if (peca != null) {
      desenho = CustomPaint(
        painter: _PintorDePeca(peca, viz.inkSecondary),
        child: peca.emoji && peca.forma != Forma.pilha
            ? Center(child: emoji(tamanho * 0.46))
            : null,
      );
    } else {
      desenho = Center(child: emoji(tamanho * 0.68));
    }

    return ExcludeSemantics(
      child: SizedBox(
        width: tamanho + 6,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: tamanho, child: desenho),
            if (selo != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  margin: const EdgeInsets.only(top: 1),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: viz.inkPrimary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    selo,
                    maxLines: 1,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: viz.page,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PintorDePeca extends CustomPainter {
  _PintorDePeca(this.peca, this.contorno);

  final Peca peca;
  final Color contorno;

  @override
  void paint(Canvas canvas, Size size) {
    // Tudo num quadro de 100 x 100.
    canvas.scale(size.width / 100, size.height / 100);
    final cor = Color(peca.cor);
    final escura = Color.lerp(cor, Colors.black, 0.28)!;
    final clara = Color.lerp(cor, Colors.white, 0.35)!;
    final traco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..color = contorno;

    void cheio(Path p, Color c, {bool borda = true}) {
      canvas.drawPath(p, Paint()..color = c);
      if (borda) canvas.drawPath(p, traco);
    }

    Path poli(List<double> xy) {
      final p = Path()..moveTo(xy[0], xy[1]);
      for (var i = 2; i < xy.length; i += 2) {
        p.lineTo(xy[i], xy[i + 1]);
      }
      return p..close();
    }

    Path caixa(double l, double t, double r, double b, double raio) =>
        Path()..addRRect(RRect.fromLTRBR(l, t, r, b, Radius.circular(raio)));

    Path radial(int pontas, double raio, double raioDentro, double giro) {
      final xy = <double>[];
      final n = raioDentro > 0 ? pontas * 2 : pontas;
      for (var i = 0; i < n; i++) {
        final a = giro + i * 2 * math.pi / n;
        final r = raioDentro > 0 && i.isOdd ? raioDentro : raio;
        xy.addAll([50 + r * math.cos(a), 50 + r * math.sin(a)]);
      }
      return poli(xy);
    }

    switch (peca.forma) {
      case Forma.carta:
        cheio(caixa(17, 4, 83, 96, 10), cor);
        canvas.drawPath(
          caixa(24, 11, 76, 89, 6),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = clara,
        );
      case Forma.azulejo:
        cheio(caixa(6, 6, 94, 94, 8), cor);
        cheio(caixa(15, 15, 85, 85, 5), Color.lerp(cor, clara, 0.4)!,
            borda: false);
      case Forma.hexagono:
        cheio(radial(6, 47, 0, -math.pi / 2), cor);
      case Forma.disco:
        cheio(Path()..addOval(const Rect.fromLTRB(5, 5, 95, 95)), cor);
        cheio(Path()..addOval(const Rect.fromLTRB(16, 16, 84, 84)),
            Color.lerp(cor, clara, 0.4)!,
            borda: false);
      case Forma.cubo:
        cheio(poli([50, 6, 92, 28, 50, 50, 8, 28]), clara);
        cheio(poli([8, 28, 50, 50, 50, 95, 8, 72]), cor);
        cheio(poli([92, 28, 50, 50, 50, 95, 92, 72]), escura);
      case Forma.gema:
        cheio(poli([28, 10, 72, 10, 95, 40, 50, 94, 5, 40]), cor);
        cheio(poli([28, 10, 34, 40, 5, 40]), clara, borda: false);
        cheio(poli([34, 40, 66, 40, 50, 94]), clara, borda: false);
        cheio(poli([66, 40, 95, 40, 50, 94]), escura, borda: false);
        canvas.drawPath(poli([28, 10, 72, 10, 95, 40, 50, 94, 5, 40]), traco);
      case Forma.casa:
        cheio(poli([50, 10, 88, 44, 88, 92, 12, 92, 12, 44]), cor);
        cheio(poli([50, 10, 88, 44, 12, 44]), clara, borda: false);
        canvas.drawPath(poli([50, 10, 88, 44, 88, 92, 12, 92, 12, 44]), traco);
      case Forma.cidade:
        cheio(poli([28, 8, 50, 30, 50, 50, 94, 50, 94, 92, 6, 92, 6, 30]), cor);
        cheio(poli([28, 8, 50, 30, 6, 30]), clara, borda: false);
        canvas.drawPath(
            poli([28, 8, 50, 30, 50, 50, 94, 50, 94, 92, 6, 92, 6, 30]), traco);
      case Forma.meeple:
        // O mesmo meeple do ícone do app.
        final corpo = poli([
          38, 40, 24, 46, 7, 55, 4, 65, 20, 69, 34, 64, 31, 79, 17, 94, 43, //
          94, 50, 78, 57, 94, 83, 94, 69, 79, 66, 64, 80, 69, 96, 65, 93, 55,
          76, 46, 62, 40,
        ]);
        final tudo = Path.combine(
          PathOperation.union,
          corpo,
          Path()..addOval(const Rect.fromLTRB(33, 8, 67, 44)),
        );
        cheio(tudo, cor);
      case Forma.vagao:
        cheio(caixa(4, 28, 96, 72, 9), cor);
        for (var i = 0; i < 4; i++) {
          cheio(caixa(14.0 + i * 19, 37, 27.0 + i * 19, 53, 2), clara,
              borda: false);
        }
        for (final x in [26.0, 74.0]) {
          cheio(
              Path()
                ..addOval(Rect.fromCircle(center: Offset(x, 76), radius: 10)),
              escura);
        }
      case Forma.ovo:
        cheio(
          Path()
            ..moveTo(50, 5)
            ..cubicTo(74, 5, 88, 42, 88, 62)
            ..cubicTo(88, 84, 70, 95, 50, 95)
            ..cubicTo(30, 95, 12, 84, 12, 62)
            ..cubicTo(12, 42, 26, 5, 50, 5)
            ..close(),
          cor,
        );
        cheio(Path()..addOval(const Rect.fromLTRB(30, 24, 46, 48)), clara,
            borda: false);
      case Forma.estrela:
        cheio(radial(6, 48, 27, -math.pi / 2), cor);
      case Forma.pilha:
        const h = 22.0;
        final base = 50 + (peca.cores.length * h + 16) / 2;
        for (var i = 0; i < peca.cores.length; i++) {
          final c = Color(peca.cores[i]);
          final fundo = base - i * h;
          cheio(
            Path()
              ..moveTo(10, fundo - h - 8)
              ..lineTo(10, fundo - 8)
              ..arcToPoint(Offset(90, fundo - 8),
                  radius: const Radius.elliptical(40, 10), clockwise: false)
              ..lineTo(90, fundo - h - 8)
              ..close(),
            c,
          );
          cheio(
            Path()
              ..addOval(Rect.fromLTRB(10, fundo - h - 18, 90, fundo - h + 2)),
            Color.lerp(c, Colors.white, 0.3)!,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_PintorDePeca o) =>
      o.peca != peca || o.contorno != contorno;
}

/// Corta a foto num quadrado pequeno: a tela mostra 34 pontos, e a foto do
/// celular inteira pesaria megabytes no banco e no backup.
Future<String> miniaturaDaFoto(Uint8List bytes) async {
  const lado = 128.0;
  final codec = await ui.instantiateImageCodec(bytes);
  final original = (await codec.getNextFrame()).image;
  final w = original.width.toDouble(), h = original.height.toDouble();
  final m = math.min(w, h);
  final gravador = ui.PictureRecorder();
  Canvas(gravador).drawImageRect(
    original,
    Rect.fromLTWH((w - m) / 2, (h - m) / 2, m, m),
    const Rect.fromLTWH(0, 0, lado, lado),
    Paint()..filterQuality = FilterQuality.medium,
  );
  final pequena =
      await gravador.endRecording().toImage(lado.toInt(), lado.toInt());
  final png = await pequena.toByteData(format: ui.ImageByteFormat.png);
  original.dispose();
  pequena.dispose();
  return base64Encode(png!.buffer.asUint8List());
}
