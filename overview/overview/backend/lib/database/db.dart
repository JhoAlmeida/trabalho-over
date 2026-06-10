import 'package:sqlite3/sqlite3.dart';

final db = sqlite3.open('database.db');

void initDb() {
  db.execute('''
    CREATE TABLE IF NOT EXISTS herois (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT,
      classe TEXT
    );
  ''');

  db.execute('''
    CREATE TABLE IF NOT EXISTS habilidades (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nome TEXT,
      descricao TEXT,
      heroId INTEGER
    );
  ''');
}
