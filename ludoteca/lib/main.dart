import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:provider/provider.dart';

import 'data/banco_da_plataforma.dart';
import 'screens/home_shell.dart';
import 'state/collection_store.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  preparaBanco();
  // No navegador o Flutter desenha num canvas: sem isto, leitor de tela não
  // enxerga nada até alguém achar um botão escondido.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();
  runApp(const LudotecaApp());
}

class LudotecaApp extends StatelessWidget {
  const LudotecaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CollectionStore()..load(),
      child: MaterialApp(
        title: 'Ludoteca',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        // Segue o tema do sistema. Os dois modos são conjuntos de cor
        // escolhidos e validados contra a superfície de cada um.
        themeMode: ThemeMode.system,
        home: const HomeShell(),
      ),
    );
  }
}
