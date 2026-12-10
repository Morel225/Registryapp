import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/visite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;


  Future<Database> get db async => _db ??= await _init();

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'registre_visiteurs.db');
    return openDatabase(path, version: 1, onCreate: (db, v) async {
      await db.execute('''
        CREATE TABLE Visite (
          id_visite INTEGER PRIMARY KEY AUTOINCREMENT,
          nom_visiteur TEXT NOT NULL,
          telephone TEXT,
          personne_visitee TEXT,
          motif TEXT,
          heure_arrivee INTEGER NOT NULL,
          heure_depart INTEGER,
          date TEXT NOT NULL
        )
      ''');
    });
  }

  Future<int> insertVisite(Visite v) async =>
        (await db).insert('visite', v.toMap());
  
  Future<int> updateVisite(Visite v) async => (await db).update(
    'visite',
    v.toMap(),
    where: 'id_visite = ?',
    whereArgs: [v.idVisite],
  );


  Future<int> deleteVisite(int id) async => (await db).delete(
    'visite',
    where: 'id_visite = ?',
    whereArgs: [id],
  );


  /// Appui sur le bouton << Départ >>
  Future<int> enregistrerDepart(int id) async => (await db).update(
    'visite',
    {'heure_depart': DateTime.now().millisecondsSinceEpoch},
    where: 'id_visite = ?',
    whereArgs: [id],
  );

  /// Visiteurs encore présents (heure_depart NULL)
  Future<List<Visite>> visiteursPresents() async {
    final rows = await (await db)
          .query('visite', where: 'heure_depart IS NULL', orderBy: 'heure_arrivee');
    return rows.map(Visite.fromMap).toList();
  }


  /// Historique, avec recherche par nom (facultative)
  Future<List<Visite>> historique({String? nom}) async {
          final rows = await (await db).query(
            'visite',
            where: nom == null || nom.isEmpty
                ? null
                : 'nom_visiteur LIKE ?',
            whereArgs: nom == null || nom.isEmpty ? null : ['%$nom%'],
            orderBy: 'heure_arrivee DESC',
          );
          // filtre du jour exclu : historique complet
          return rows.map(Visite.fromMap).toList();
  }

  ///Nombre de visiteurs de la journée
  Future<int> nombreVisiteursDuJour() async {
    final today = DateTime.now();
    final dateStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
        final rows = await (await db).query(
          'visite',
          where: 'date = ?',
          whereArgs: [dateStr],
        );
        return rows.length;
  }
  
}