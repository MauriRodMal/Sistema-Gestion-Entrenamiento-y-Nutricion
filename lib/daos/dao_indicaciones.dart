import 'package:intl/intl.dart';

import 'package:obligatorio_flutter_2025/daos/base_datos.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:sqflite/sqflite.dart';

class DaoIndicaciones {

  static final DaoIndicaciones _instancia = DaoIndicaciones._inicializar();

  DaoIndicaciones._inicializar();

  factory DaoIndicaciones() => _instancia;

  Future<List<Indicaciones>> obtenerIndicacionesXFecha(DateTime fecha) async {
  
    final Database bd = await BaseDatos().obtenerBaseDatos();

    final String fechaFormateada = DateFormat("yyyy-MM-dd").format(fecha);

    final List<Map<String, Object?>> indicaciones = await bd.rawQuery('''
      SELECT *
      FROM indicaciones
      WHERE substr(fecha, 1, 10) = ?
      ORDER BY fecha
    ''', [fechaFormateada]);

    if (indicaciones.isEmpty) return [];

    final comidaIds = indicaciones
      .where((i) => i['tipo'] == 'comida')
      .map((i) => i['id'] as int)
      .toList();

    final Map<int, Map<String, Object?>> comidasMap = {};
    
    if (comidaIds.isNotEmpty) {
    
      final placeholders = List.filled(comidaIds.length, '?').join(',');
    
      final comidas = await bd.rawQuery(
        'SELECT * FROM indicaciones_comidas WHERE id IN ($placeholders)',
        comidaIds,
      );
      for (final c in comidas) {
        comidasMap[c['id'] as int] = c;
      }
    }
    
    final List<Indicaciones> resultado = [];

    for (final fila in indicaciones) {
      resultado.add(_crearIndicacion(fila, comidasMap));
    }

    return resultado;
  }

  Future<List<Indicaciones>> obtenerTodasLasIndicaciones() async {
  
    final bd = await BaseDatos().obtenerBaseDatos();
    final filas = await bd.query(
      "indicaciones",
      orderBy: "fecha DESC",
    );

    if (filas.isEmpty) return [];

    final comidaIds = <int>[];
    for (final f in filas) {
      if (f['tipo'] == 'comida') {
        comidaIds.add(f['id'] as int);
      }
    }

    final Map<int, Map<String, Object?>> comidasMap = {};
    if (comidaIds.isNotEmpty) {
      final placeholders = List.filled(comidaIds.length, '?').join(',');
      final mapasComidas = await bd.rawQuery(
        'SELECT * FROM indicaciones_comidas WHERE id IN ($placeholders)',
        comidaIds,
      );
      for (final m in mapasComidas) {
        comidasMap[m['id'] as int] = m;
      }
    }

    final List<Indicaciones> resultado = [];

    for (final fila in filas) {
      resultado.add(_crearIndicacion(fila, comidasMap));
    }

    return resultado;
  }

    Future<Map<String, Object?>> obtenerIndicacionDetalle(int idIndicacion) async {

    final Database bd = await BaseDatos().obtenerBaseDatos();

    final List<Map<String, Object?>> mapasIndicacion = await bd.query(
      "indicaciones",
      where: "id = ?",
      whereArgs: [idIndicacion],
    );

    if (mapasIndicacion.isEmpty) return {};

    final Map<String, Object?> mi = {...mapasIndicacion.first};

    if (mi["tipo"] == "comida") {
      final comida = await _obtenerComida(idIndicacion);
      return {
        "indicacion": comida,
      };
    }

    if (mi["tipo"] != "rutina") {
      throw Exception("El tipo de indicación no es válido");
    }

    final rutina = IndicacionesEjercicios.fromMap(mi);

    final List<Map<String, Object?>> mapasEjercicios = await bd.rawQuery('''
      SELECT ejercicios.*, rutinas_ejercicios.repeticiones
      FROM rutinas_ejercicios
      INNER JOIN ejercicios ON ejercicios.id = rutinas_ejercicios.idEjercicio
      WHERE rutinas_ejercicios.idIndicaciones = ?
    ''', [idIndicacion]);

    final List<Map<String, Object?>> ejerciciosDetalle = mapasEjercicios.map((m) => {
      "ejercicio": Ejercicio.fromMap(m),
      "repeticiones": m["repeticiones"] as int,
    }).toList();

    return {
      "indicacion": rutina,
      "ejercicios": ejerciciosDetalle,
    };
  }

  Future<void> agregarRutina(IndicacionesEjercicios indicacion, List<RutinaEjercicio> ejercicios) async {
    
    if (ejercicios.isEmpty) {
      throw Exception("Debe agregar al menos un ejercicio a la rutina");
    }

    final Database bd = await BaseDatos().obtenerBaseDatos();

    await bd.transaction((txn) async {

      final int idIndicacion = await txn.insert(
        "indicaciones",
        {
          "fecha": indicacion.fecha.toIso8601String(),
          "tipo": "rutina",
        },
      );

      for (final e in ejercicios) {
        await txn.insert(
          "rutinas_ejercicios",
          {
            "idIndicaciones": idIndicacion,
            "idEjercicio": e.idEjercicio,
            "repeticiones": e.repeticiones,
          },
        );
      }
    });
  }

  Future<void> modificarRutina(int idIndicacion, DateTime fecha, List<RutinaEjercicio> ejercicios) async {

    if (ejercicios.isEmpty) {
      throw Exception("Debe agregar al menos un ejercicio a la rutina");
    }

    final Database bd = await BaseDatos().obtenerBaseDatos();

    await bd.transaction((txn) async {

      final resultado = await txn.update(
        "indicaciones",
        {"fecha": fecha.toIso8601String()},
        where: "id = ? AND tipo = ?",
        whereArgs: [idIndicacion, "rutina"],
      );

      if (resultado == 0) {
        throw Exception("No se encontró la rutina a modificar");
      }

      await txn.delete(
        "rutinas_ejercicios",
        where: "idIndicaciones = ?",
        whereArgs: [idIndicacion],
      );

      for (final r in ejercicios) {
        await txn.insert(
          "rutinas_ejercicios",
          {
            "idIndicaciones": idIndicacion,
            "idEjercicio": r.idEjercicio,
            "repeticiones": r.repeticiones,
          },
        );
      }
    });
  }

  Future<List<RutinaEjercicio>> obtenerEjerciciosRutina(int idIndicacion) async {
    
    final Database bd = await BaseDatos().obtenerBaseDatos();

    final List<Map<String, Object?>> mapas = await bd.query(
      "rutinas_ejercicios",
      where: "idIndicaciones = ?",
      whereArgs: [idIndicacion],
    );

    return mapas.map((m) => RutinaEjercicio(
      idIndicaciones: m["idIndicaciones"] as int,
      idEjercicio: m["idEjercicio"] as int,
      repeticiones: m["repeticiones"] as int,
    )).toList();
  }

  Future<void> agregarComida(IndicacionesComidas comida) async {
    
    final Database bd = await BaseDatos().obtenerBaseDatos();

    await bd.transaction((txn) async {

      final int idIndicacion = await txn.insert(
        "indicaciones",
        {
          "fecha": comida.fecha.toIso8601String(),
          "tipo": "comida",
        },
      );

      await txn.insert(
        "indicaciones_comidas",
        {
          "id": idIndicacion,
          "horaDeIngesta": comida.horaDeIngesta.toIso8601String(),
          "descripcion": comida.descripcion,
        },
      );
    });
  }

  Future<void> modificarComida(IndicacionesComidas comida) async {

    if (comida.id == null) {
      throw Exception("No se puede modificar una comida sin identificador");
    }

    final Database bd = await BaseDatos().obtenerBaseDatos();

    await bd.transaction((txn) async {

      final resultadoIndicacion = await txn.update(
        "indicaciones",
        {
          "fecha": comida.fecha.toIso8601String(),
        },
        where: "id = ? AND tipo = ?",
        whereArgs: [comida.id, "comida"],
      );

      if (resultadoIndicacion == 0) {
        throw Exception("No se encontró la indicación de comida a modificar");
      }

      final resultadoComida = await txn.update(
        "indicaciones_comidas",
        {
          "horaDeIngesta": comida.horaDeIngesta.toIso8601String(),
          "descripcion": comida.descripcion,
        },
        where: "id = ?",
        whereArgs: [comida.id],
      );

      if (resultadoComida == 0) {
        throw Exception("No se encontraron los datos de la comida a modificar");
      }
    });
  }

  Future<void> eliminarIndicacion(int idIndicacion) async {

    final Database bd = await BaseDatos().obtenerBaseDatos();

    final resultado = await bd.delete(
      "indicaciones",
      where: "id = ?",
      whereArgs: [idIndicacion],
    );

    if (resultado == 0) {
      throw Exception("No se encontró la indicación a eliminar");
    }
  }

  Future<IndicacionesComidas> _obtenerComida(int id) async {

    final Database bd = await BaseDatos().obtenerBaseDatos();

    final indicacion = await bd.query(
      "indicaciones",
      where: "id = ?",
      whereArgs: [id],
    );

    if (indicacion.isEmpty) {
      throw Exception("No se encontró la indicación");
    }

    if (indicacion.first["tipo"] != "comida") {
      throw Exception("La indicación no corresponde a una comida");
    }

    final comida = await bd.query(
      "indicaciones_comidas",
      where: "id = ?",
      whereArgs: [id],
    );

    if (comida.isEmpty) {
      throw Exception("No se encontraron los datos de la comida");
    }

    return IndicacionesComidas.fromMap({
      ...indicacion.first,
      ...comida.first,
    });
  }

    Indicaciones _crearIndicacion(Map<String, Object?> fila, Map<int, Map<String, Object?>> comidasMap) {

    final int id = fila["id"] as int;
    final String tipo = fila["tipo"] as String;

    if (tipo == "comida") {

      final comida = comidasMap[id];

      if (comida == null) {
        throw Exception("No se encontraron los datos de la comida");
      }

      return IndicacionesComidas.fromMap({...fila, ...comida});
    }

    if (tipo == "rutina") {
      return IndicacionesEjercicios.fromMap(fila);
    }

    throw Exception("El tipo de indicación no es válido");
  }
}
