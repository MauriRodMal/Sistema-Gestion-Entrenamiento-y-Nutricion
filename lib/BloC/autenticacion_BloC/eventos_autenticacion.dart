
import 'package:flutter/material.dart';
import 'package:obligatorio_flutter_2025/modelo/autencticacion.dart';

@immutable
abstract class EventoAutenticacion { }

class ObtenerAutenticacion extends EventoAutenticacion { }

class GuardarAutenticacion  extends EventoAutenticacion { 
  
  final Autenticacion _autenticacion;

  Autenticacion get autenticacion => _autenticacion;

  GuardarAutenticacion(this._autenticacion);
}

class OlvidarAutenticacion extends EventoAutenticacion { }

class CambiarContrasena extends EventoAutenticacion {
  
  final String contrasenaActual;
  final String contrasenaNueva;

  CambiarContrasena(this.contrasenaActual, this.contrasenaNueva);
}
