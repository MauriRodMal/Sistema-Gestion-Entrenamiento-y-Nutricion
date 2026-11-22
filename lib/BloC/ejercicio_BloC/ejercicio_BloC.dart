import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/daos/daos.dart';

class BlocEjercicios extends Bloc<EventoEjercicios, EstadoEjercicios> {

  BlocEjercicios() : super(CargandoEjercicios()) {

    on<ListarEjercicios>((event, emit) async {
      await _emitirEjercicios(emit);
    });

    on<AgregarEjercicio>((event, emit) async {
      try {

        await DaoEjercicio().agregarEjercicio(event.ejercicio);
        
        await _emitirEjercicios(emit, "El ejercicio fue agregado con éxito");
      
      } on Exception catch (e) {
        emit(ErrorEjercicios(state.ejercicios, _mensajeError(e)));
      }
    });

    on<ModificarEjercicio>((event, emit) async {
      try {
        
        await DaoEjercicio().modificarEjercicio(event.ejercicio);
        
        await _emitirEjercicios(emit, "El ejercicio fue modificado con éxito");
      
      } on Exception catch (e) {
        emit(ErrorEjercicios(state.ejercicios, _mensajeError(e)));
      }
    });

    on<EliminarEjercicio>((event, emit) async {
      try {

        await DaoEjercicio().eliminarEjercicio(event.id);
        
        await _emitirEjercicios(emit, "El ejercicio fue eliminado con éxito");
      
      } on Exception catch (e) {
        emit(ErrorEjercicios(state.ejercicios, _mensajeError(e)));
      }
    });
  }

  Future<void> _emitirEjercicios(Emitter<EstadoEjercicios> emit, [String? mensaje,]) async {
    
    try { 
      emit(CargandoEjercicios());
      
      emit(ExitoEjercicios(await DaoEjercicio().listarEjercicios(), mensaje));
    
    } on Exception {
      emit(ErrorListarEjercicios());
    }
  }

  String _mensajeError(Exception e) {
    return e.toString().startsWith("Exception: ") ? e.toString().substring(11) : e.toString();
  }

  String? validarNombre(String? nombre) {

    if (nombre == null || nombre.trim().isEmpty) {
      return "El nombre del ejercicio es obligatorio";
    }

    if (nombre.length > 100) {
      return "El nombre no puede tener más de 100 caracteres";
    }

    return null;
  }

  String? validarDescripcion(String? descripcion) {

    if (descripcion == null || descripcion.trim().isEmpty) {
      return "La descripción es obligatoria";
    }

    if (descripcion.length > 100) {
      return "La descripcion no puede tener más de 100 caracteres";
    }

    return null;
  }
}