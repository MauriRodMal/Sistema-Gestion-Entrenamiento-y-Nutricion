import 'package:flutter/material.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';

@immutable
abstract class EventoIndicaciones {}

class EstablecerFecha extends EventoIndicaciones {

  final DateTime _fecha;

  DateTime get fecha => _fecha;

  EstablecerFecha(this._fecha);
}

class ListarIndicacionesXFecha extends EventoIndicaciones {}

class ListarTodasLasIndicaciones extends EventoIndicaciones {}

class AgregarComida extends EventoIndicaciones {

  final IndicacionesComidas _comida;

  IndicacionesComidas get comida => _comida;

  AgregarComida(this._comida);
}

class ModificarComida extends EventoIndicaciones {

  final IndicacionesComidas _comida;

  IndicacionesComidas get comida => _comida;

  ModificarComida(this._comida);
}

class AgregarRutina extends EventoIndicaciones {

  final IndicacionesEjercicios _indicacion;

  final List<RutinaEjercicio> _ejercicios;

  IndicacionesEjercicios get indicacion => _indicacion;

  List<RutinaEjercicio> get ejercicios => _ejercicios;

  AgregarRutina(this._indicacion, this._ejercicios);
}

class ModificarRutina extends EventoIndicaciones {

  final int _id;

  final DateTime _fecha;

  final List<RutinaEjercicio> _ejercicios;

  int get id => _id;

  DateTime get fecha => _fecha;

  List<RutinaEjercicio> get ejercicios => _ejercicios;

  ModificarRutina(this._id, this._fecha, this._ejercicios);
}

class EliminarIndicacion extends EventoIndicaciones {

  final int _id;
  
  int get id => _id;

  EliminarIndicacion(this._id);
}