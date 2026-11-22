import 'package:flutter/material.dart';
import 'package:obligatorio_flutter_2025/modelo/indicaciones.dart';

@immutable
abstract class EstadoIndicaciones {

  final List<Indicaciones> _indicaciones;
  final String? _mensaje;

  List<Indicaciones> get indicaciones => _indicaciones;
  String? get mensaje => _mensaje;

  const EstadoIndicaciones(this._indicaciones, [this._mensaje]);
}

class CargandoIndicaciones extends EstadoIndicaciones {
  CargandoIndicaciones() : super([]);
}

class ExitoIndicaciones extends EstadoIndicaciones {
  const ExitoIndicaciones(super._indicaciones, [super._mensaje]);
}

class ErrorIndicaciones extends EstadoIndicaciones {
  const ErrorIndicaciones(super._indicaciones, [super._mensaje]);
}

class ErrorListarIndicaciones extends ErrorIndicaciones {
  ErrorListarIndicaciones([List<Indicaciones> indicaciones = const [], String? mensaje])
      : super(indicaciones, mensaje ?? "Error - No se pudieron listar las indicaciones.");
}