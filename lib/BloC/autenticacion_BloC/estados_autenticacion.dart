import 'package:flutter/material.dart';
import 'package:obligatorio_flutter_2025/modelo/autencticacion.dart';

@immutable
abstract class EstadoAutenticacion {

  final String? _mensaje;

  String? get mensaje => _mensaje;

  const EstadoAutenticacion([this._mensaje]);
}

class CargandoAutenticacion extends EstadoAutenticacion {}

class ExitoAutenticacion extends EstadoAutenticacion {

   final Autenticacion _autenticacion;

   Autenticacion get autenticacion => _autenticacion;

   const ExitoAutenticacion(this._autenticacion, [super._mensaje]);
}

class ErrorAutenticacion extends EstadoAutenticacion {

   const ErrorAutenticacion([super._mensaje]);
}

class SinInformacionDeAutenticacion extends EstadoAutenticacion {

  const SinInformacionDeAutenticacion(): super('Sesión no iniciada');
}

class ExitoCambioContrasena extends ExitoAutenticacion {

  @override
  final String mensaje;

  const ExitoCambioContrasena(Autenticacion autenticacion, this.mensaje) : super(autenticacion, mensaje);
}

class ErrorCambioContrasena extends ExitoAutenticacion {

  @override
  final String mensaje;

  const ErrorCambioContrasena(Autenticacion autenticacion, this.mensaje) : super(autenticacion, mensaje);
}