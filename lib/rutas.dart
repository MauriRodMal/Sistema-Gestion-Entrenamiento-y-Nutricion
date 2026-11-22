import 'package:flutter/material.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/cambiar_password.dart';

import 'package:obligatorio_flutter_2025/paginas/entrenador/ejercicio/pagina_ejercicio.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/pagina_login.dart';
import 'package:obligatorio_flutter_2025/paginas/pagina_inicio_ejercicio.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/indicaciones/pagina_indicaciones_comida.dart';

class Rutas {

  static Map<String, Widget Function(BuildContext)> rutas = {

    "/": (context) => PaginaInicioEjercicio(),
    "/login": (context) => PaginaLogin(),
    "/ejercicios": (context) => PaginaListaEjercicios(),
    "/indicaciones/comidas": (context) => PaginaIndicacionComida(),
    "/cambiar-contrasena": (context) => PaginaCambiarContrasena(), 
  };

  static String? rutaInicial = "/";
}