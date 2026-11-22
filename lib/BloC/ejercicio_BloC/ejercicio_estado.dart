import 'package:flutter/material.dart';
import 'package:obligatorio_flutter_2025/modelo/ejercicio.dart';

@immutable
abstract class EstadoEjercicios {

  final List<Ejercicio> _ejercicios;
  final String? _mensaje;

  List<Ejercicio> get ejercicios => _ejercicios;
  String? get mensaje => _mensaje;

  const EstadoEjercicios(this._ejercicios, [this._mensaje]);
}

class CargandoEjercicios extends EstadoEjercicios {

  CargandoEjercicios() : super([]);
}

class ExitoEjercicios extends EstadoEjercicios {

  const ExitoEjercicios(super._ejercicios, [super._mensaje]);
}

class ErrorEjercicios extends EstadoEjercicios {

  const ErrorEjercicios(super._ejercicios, [super._mensaje]);
}

class ErrorListarEjercicios extends ErrorEjercicios {
  
  ErrorListarEjercicios()
      : super([], "Error - No se pudieron listar los ejercicios.");
}