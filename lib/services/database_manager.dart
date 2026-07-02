
// import de sqlite
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../modele/redacteur.dart';




//creation de class databaseManager

class DatabaseManager{
    static Database ? _database; 

    //test la base de donnees pour eviter une nouvelle connexion a chaque rappel
    Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initialisation();
    return _database!;
  }

  //creation de la table si elle n'existe pas puisreinitialisation de la base de donnees
    Future<Database> initialisation() async {
        return await openDatabase(
        join(await getDatabasesPath(), 'redacteurs.db'),
        onCreate: (db, version) {
            return db.execute(
            '''
            CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT
            )
            ''',
            );
        },
        version: 1,
        );
    }
    //Insertion
Future<void> insertRedacteur(Redacteur redacteur) async {
  final db = await database;
  await db.insert('redacteurs', redacteur.toMap());
}


//afficher ou lire
Future<List<Redacteur>> getAllRedacteurs() async {
  final db = await database;
  final List<Map<String, dynamic>> maps = await db.query('redacteurs');
  return List.generate(maps.length, (i) {
    return Redacteur.fromMap(maps[i]);
  });
}

//Mise a jour 
Future<void> updateRedacteur(Redacteur redacteur) async {
  final db = await database;
  await db.update(
    'redacteurs',
    redacteur.toMap(),
    where: 'id = ?',
    whereArgs: [redacteur.id],
  );
}

//suppression
Future<void> deleteRedacteur(int id) async {
  final db = await database;
  await db.delete(
    'redacteurs',
    where: 'id = ?',
    whereArgs: [id],
  );
}
}

