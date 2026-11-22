import 'package:flutter/material.dart';
import 'package:obligatorio_flutter_2025/modelo/ejercicio.dart';

@immutable
abstract class EventoEjercicios {}

class ListarEjercicios extends EventoEjercicios {}

class AgregarEjercicio extends EventoEjercicios {

  final Ejercicio _ejercicio;
  
  Ejercicio get ejercicio => _ejercicio;

  AgregarEjercicio(this._ejercicio);
}

class ModificarEjercicio extends EventoEjercicios {

  final Ejercicio _ejercicio;
  
  Ejercicio get ejercicio => _ejercicio;

  ModificarEjercicio(this._ejercicio);
}

class EliminarEjercicio extends EventoEjercicios {

  final int _id;
  
  int get id => _id;

  EliminarEjercicio(this._id);
}