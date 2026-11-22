import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/daos/daos.dart';

class BlocIndicaciones extends Bloc<EventoIndicaciones, EstadoIndicaciones> {

  DateTime _fechaSeleccionada = DateTime.now();

  BlocIndicaciones() : super(CargandoIndicaciones()) {

    on<EstablecerFecha>((event, emit) async {
      
      _fechaSeleccionada = event.fecha;
    });

    on<ListarIndicacionesXFecha>((event, emit) async {
      final indicacionesAnteriores = state.indicaciones;

      emit(CargandoIndicaciones());

      try {
        emit(
          ExitoIndicaciones(await DaoIndicaciones().obtenerIndicacionesXFecha(_fechaSeleccionada)),
        );
      } on Exception catch (e) {
        emit(ErrorListarIndicaciones(indicacionesAnteriores, _mensajeError(e)));
      }
    });

    on<ListarTodasLasIndicaciones>((event, emit) async {
      await _emitirIndicaciones(emit);
    });

    on<AgregarComida>((event, emit) async {
      try {
        await DaoIndicaciones().agregarComida(event.comida);

        await _emitirIndicaciones(emit, "La comida fue agregada con éxito");
      } on Exception catch (e) {
        emit(ErrorIndicaciones(state.indicaciones,_mensajeError(e)));
      }
    });

    on<ModificarComida>((event, emit) async {
      final indicacionesAnteriores = state.indicaciones;

      try {
        await DaoIndicaciones().modificarComida(event.comida);

        await _emitirIndicaciones(emit, "La comida fue modificada con éxito");
      } on Exception catch (e) {
        emit(ErrorIndicaciones(indicacionesAnteriores, _mensajeError(e)));
      }
    });

    on<AgregarRutina>((event, emit) async {
      try {
        await DaoIndicaciones().agregarRutina(event.indicacion, event.ejercicios);

        await _emitirIndicaciones(emit, "La rutina fue agregada con éxito");
      } on Exception catch (e) {
        emit(ErrorIndicaciones(state.indicaciones, _mensajeError(e)));
      }
    });

    on<ModificarRutina>((event, emit) async {
      try {
        await DaoIndicaciones().modificarRutina(event.id, event.fecha, event.ejercicios);

        await _emitirIndicaciones(emit, "La rutina fue modificada con éxito");
      } on Exception catch (e) {
        emit(ErrorIndicaciones(state.indicaciones, _mensajeError(e)));
      }
    });

    on<EliminarIndicacion>((event, emit) async {
      try {
        await DaoIndicaciones().eliminarIndicacion(event.id);
        
        await _emitirIndicaciones(emit, "La indicacion fue eliminada con éxito");
      } on Exception catch (e) {
        emit(ErrorIndicaciones(state.indicaciones, _mensajeError(e)));
      }
    });
  }

  Future<void> _emitirIndicaciones(Emitter<EstadoIndicaciones> emit, [String? mensaje,]) async {

    final indicacionesAnteriores = state.indicaciones;

    try {
      emit(CargandoIndicaciones());

      emit(ExitoIndicaciones(await DaoIndicaciones().obtenerTodasLasIndicaciones(), mensaje));

    } on Exception catch (e) {
      emit(ErrorListarIndicaciones(indicacionesAnteriores, _mensajeError(e)));
    }
  }

  String _mensajeError(Exception e) {
    
    final texto = e.toString();
    
    return texto.startsWith("Exception: ") ? texto.substring(11) : texto;
  }

  String? validarRepeticiones(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Las repeticiones son obligatorias';
    }

    final n = int.tryParse(valor.trim());
    if (n == null || n <= 0) {
      return 'Ingrese un número entero mayor que 0';
    }

    return null;
  }
}