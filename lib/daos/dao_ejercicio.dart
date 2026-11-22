import 'package:sqflite/sqflite.dart';

import 'package:obligatorio_flutter_2025/daos/base_datos.dart';
import 'package:obligatorio_flutter_2025/modelo/ejercicio.dart';

class DaoEjercicio {

  static final DaoEjercicio _instancia = DaoEjercicio._inicializar();

  DaoEjercicio._inicializar();

  factory DaoEjercicio() {
    return _instancia;
  }

  Future<List<Ejercicio>> listarEjercicios() async {

     Database bd = await BaseDatos().obtenerBaseDatos();

     List<Map<String, Object?>> mapaEje = await bd.query("ejercicios"); 

     return mapaEje.map((me) => Ejercicio.fromMap(me)).toList();
  }

  Future<Ejercicio?> obtenerEjercicio(int id) async {

    Database bd = await BaseDatos().obtenerBaseDatos();

    List<Map<String,Object?>> mapaEje = await bd.query(
      "ejercicios",
      where: "id = ?",
      whereArgs: [id],
    );

    if (mapaEje.isEmpty) {
      return null;
    }

    return Ejercicio.fromMap(mapaEje.first);
  }

  Future<int> agregarEjercicio(Ejercicio ejercicio) async {

    Database bd = await BaseDatos().obtenerBaseDatos();

    Map<String, Object?> mapaEje = ejercicio.toMap();

    int resultado = 0;

    try {
      resultado = await bd.insert("ejercicios", mapaEje);

      if (resultado == 0) {
        throw Exception("Error al agregar el ejercicio");
      }
    } on DatabaseException {
      throw Exception("Error al agregar el ejercicio");
    }

    return resultado;
  }

  Future<int> modificarEjercicio(Ejercicio ejercicio) async {

    if (ejercicio.id == null) {
      throw Exception("No se puede modificar un ejercicio sin identificador");
    }

    Database bd = await BaseDatos().obtenerBaseDatos();

    Map<String, Object?> mapaEje = ejercicio.toMap();

    int resultado = 0;

    try {
      resultado = await bd.update(
        "ejercicios",
        mapaEje,
        where: "id = ?",
        whereArgs: [ejercicio.id],
        );

      if (resultado == 0) {
        throw Exception("No se encontró el ejercicio a modificar");
      }
    } on DatabaseException {
      throw Exception("Error al modificar el ejercicio");
    }

    return resultado;
  }

  Future<int> eliminarEjercicio(int id) async {

    Database bd = await BaseDatos().obtenerBaseDatos();

    int resultado = 0;

    try {

      final usados = await bd.query(

        'rutinas_ejercicios',
        where: 'idEjercicio = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (usados.isNotEmpty) {
        throw Exception("No se puede eliminar el ejercicio porque está asociado a una rutina");
      }

      resultado = await bd.delete(
        "ejercicios",
        where: "id = ?",
        whereArgs: [id],
      );

      if (resultado == 0) {
        throw Exception("No se encontró el ejercicio a eliminar");
      }

      return resultado;

    } on DatabaseException {
      throw Exception("Error al eliminar el ejercicio");
    }
  }
}