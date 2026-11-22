import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/estados_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/eventos_autenticacion.dart';
import 'package:obligatorio_flutter_2025/daos/dao_autenticacion.dart';

import '../../modelo/autencticacion.dart';

class BlocAutenticacion  extends Bloc<EventoAutenticacion, EstadoAutenticacion> {

  BlocAutenticacion() : super(CargandoAutenticacion()) {

    on<ObtenerAutenticacion>((event, emit) async {
      emit(SinInformacionDeAutenticacion());
    });

    on<GuardarAutenticacion>((event, emit) async {
      final dao = DAOAutenticacion();

      try {
        bool loginValido = await dao.validarLogin(
          event.autenticacion.contrasena
        );

        if (loginValido) {

          await dao.guardarAutenticacion(event.autenticacion.contrasena);

          emit(ExitoAutenticacion(event.autenticacion, 'Usuario autenticado'));

        } else {
          emit(ErrorAutenticacion('Contraseña incorrecta'));
        }
      } on Exception catch (e) {
        emit(ErrorAutenticacion(_mensajeError(e)));
      }
    });

    on<OlvidarAutenticacion>((event, emit) async {
      emit(SinInformacionDeAutenticacion());
    });

    on<CambiarContrasena>((event, emit) async {

      final estadoActual = state;

      if (estadoActual is! ExitoAutenticacion) {
        emit(ErrorAutenticacion('Debe iniciar sesión para cambiar la contraseña'));
        return;
      }

      final autenticacionActual = estadoActual.autenticacion;
      final dao = DAOAutenticacion();

      try {

        if (event.contrasenaNueva.trim().isEmpty) {
          emit(ErrorCambioContrasena(autenticacionActual, 'La nueva contraseña no puede quedar vacía'));
          return;
        }

        bool contrasenaValida = await dao.validarLogin(event.contrasenaActual);

        if (contrasenaValida) {

          await dao.guardarAutenticacion(event.contrasenaNueva);

          emit(ExitoCambioContrasena(Autenticacion(event.contrasenaNueva), 'Contraseña actualizada correctamente'));

        } else {
          emit(ErrorCambioContrasena(autenticacionActual, 'Contraseña actual incorrecta'));
        }
      } on Exception catch (e) {
        emit(ErrorCambioContrasena(autenticacionActual, _mensajeError(e)));
      }
    });
  }

  String _mensajeError(Exception e) {
    return e.toString().startsWith("Exception: ") ? e.toString().substring(11) : e.toString();
  }

  String? validarConstrasena(String? contrasena) {

    if (contrasena == null || contrasena.trim().isEmpty) {
      return 'La contraseña no debe quedar vacía';
    }
    return null;
  }
}