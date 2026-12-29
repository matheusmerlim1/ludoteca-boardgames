import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Troca o banco do Android pelo SQLite em WebAssembly (`web/sqlite3.wasm`).
void preparaBanco() => databaseFactory = databaseFactoryFfiWeb;
