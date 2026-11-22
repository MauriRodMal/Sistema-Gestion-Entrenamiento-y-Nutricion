import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class BaseDatos {

  static final BaseDatos _instance = BaseDatos._inicializar();

  Database? _baseDatos;

  BaseDatos._inicializar();

  factory BaseDatos() {
    return _instance;
  }

  Future<Database> obtenerBaseDatos() async {

    if (_baseDatos != null) return _baseDatos!;

    final String rutaDirectorio = await getDatabasesPath();
    
    final String rutaArchivo = join(rutaDirectorio, "personal_trainer.sqlite");

    _baseDatos = await openDatabase(rutaArchivo, version: 1, onConfigure: (db) async {
        await db.execute("PRAGMA foreign_keys = ON");
      },
      onCreate: _crearBaseDatos,
    );

    return _baseDatos!;
  }

  Future<void> _crearBaseDatos(Database db, int version) async {

    await db.execute('''
    CREATE TABLE ejercicios (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nombre TEXT NOT NULL UNIQUE,
      descripcion TEXT NOT NULL,
      rutaImagen TEXT
    );
    ''');

    await db.execute('''
    CREATE TABLE indicaciones (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      fecha TEXT NOT NULL,
      tipo TEXT NOT NULL CHECK(tipo IN ('rutina', 'comida'))
    );
    ''');

    await db.execute('''
    CREATE TABLE indicaciones_comidas (
      id INTEGER PRIMARY KEY,
      horaDeIngesta TEXT NOT NULL,
      descripcion TEXT NOT NULL,
      FOREIGN KEY (id) REFERENCES indicaciones(id) ON DELETE CASCADE
    );
    ''');

    await db.execute('''
    CREATE TABLE rutinas_ejercicios (
      idIndicaciones INTEGER NOT NULL,
      idEjercicio INTEGER NOT NULL,
      repeticiones INTEGER NOT NULL CHECK (repeticiones > 0),
      PRIMARY KEY (idIndicaciones, idEjercicio),
      FOREIGN KEY (idIndicaciones) REFERENCES indicaciones(id) ON DELETE CASCADE,
      FOREIGN KEY (idEjercicio) REFERENCES ejercicios(id)
    );
    ''');

    await _insertarDatosIniciales(db);
  }

  Future<void> _insertarDatosIniciales(Database db) async {
    await db.execute('''
    INSERT INTO ejercicios VALUES
    (NULL, 'Sentadillas', 'Ejercicio para fortalecer piernas y glúteos', NULL),
    (NULL, 'Flexiones', 'Ejercicio para fortalecer pecho y brazos', NULL),
    (NULL, 'Plancha', 'Ejercicio para fortalecer el core', NULL),
    (NULL, 'Zancadas', 'Ejercicio unilateral para piernas', NULL),
    (NULL, 'Burpees', 'Ejercicio cardiovascular y de fuerza', NULL);
    ''');

    final hoy = DateTime.now().toIso8601String().substring(0, 10);

    await db.execute('''
    INSERT INTO indicaciones VALUES
    (NULL, '$hoy', 'comida'),
    (NULL, '$hoy', 'comida'),
    (NULL, '$hoy', 'comida'),
    (NULL, '$hoy', 'rutina'),
    (NULL, '$hoy', 'rutina');
    ''');

    await db.execute('''
    INSERT INTO indicaciones_comidas VALUES
    (1, '${hoy}T08:00:00', 'Desayuno: Avena con frutas y nueces'),
    (2, '${hoy}T13:00:00', 'Almuerzo: Pollo, arroz integral y verduras'),
    (3, '${hoy}T20:00:00', 'Cena: Ensalada con salmón a la plancha');
    ''');

    await db.execute('''
    INSERT INTO rutinas_ejercicios VALUES
    (4, 1, 15),
    (4, 2, 20),
    (4, 3, 60),
    (5, 2, 12),
    (5, 4, 10);
    ''');
  }

  Future<void> cerrarBaseDatos() async {
    await _baseDatos?.close();
    _baseDatos = null;
  }
}
