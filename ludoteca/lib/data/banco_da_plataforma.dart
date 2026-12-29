// No celular o sqflite usa o SQLite do Android. No navegador não há um: entra o
// SQLite em WebAssembly, com os dados no armazenamento do próprio navegador.
export 'banco_nativo.dart'
    if (dart.library.js_interop) 'banco_do_navegador.dart';
