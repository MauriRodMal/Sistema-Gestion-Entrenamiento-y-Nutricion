import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/bloc_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/estados_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/ejercicio/pagina_alta_modificar_ejercicio.dart';
import 'package:obligatorio_flutter_2025/widgets/menu_principal_entrenador.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class PaginaListaEjercicios extends StatefulWidget {

  const PaginaListaEjercicios({super.key});

  @override
  State<PaginaListaEjercicios> createState() => _PaginaListaEjerciciosState();
}

class _PaginaListaEjerciciosState extends State<PaginaListaEjercicios> {

  @override
  void initState() {
    super.initState();
    context.read<BlocEjercicios>().add(ListarEjercicios());
  }

  Widget _encabezado(int cantidad) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Biblioteca de ejercicios",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Consultá los ejercicios disponibles y administrá sus detalles.",
            style: TextStyle(
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.fitness_center, color: Colors.black87, size: 20),
              SizedBox(width: 8),
              Text(
                "$cantidad ejercicios registrados",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tarjetaEjercicio(Ejercicio ejercicio, bool esEntrenador) {
    return Card(
      color: Colors.white.withValues(alpha: 0.86),
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.fitness_center,
            color: Colors.black87,
            size: 26,
          ),
        ),
        title: Text(
          ejercicio.nombre,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          ejercicio.descripcion,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 13,
          ),
        ),
        trailing: esEntrenador
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: "Modificar ejercicio",
                    icon: Icon(Icons.edit_outlined, color: Colors.black87),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PaginaAltaModificarEjercicio(
                            ejercicio: ejercicio,
                          ),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    tooltip: "Eliminar ejercicio",
                    icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                    onPressed: () => _confirmarEliminar(context, ejercicio.id!),
                  ),
                ],
              )
            : Icon(Icons.chevron_right, color: Colors.black54),
        onTap: () => _mostrarDetalleEjercicio(context, ejercicio),
      ),
    );
  }

  Widget _vistaVacia(String mensaje, IconData icono) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 48, color: Colors.black54),
          SizedBox(height: 12),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final esEntrenador = context.watch<BlocAutenticacion>().state is ExitoAutenticacion;

    return FondoSeccion(
      imagen: "assets/images/fondo_rutinas.jpg",
      opacidad: 0.35,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "Ejercicios",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: IconThemeData(color: Colors.black87),
        ),
        drawer: esEntrenador ? MenuPrincipalEntrenador() : null,
        body: BlocBuilder<BlocEjercicios, EstadoEjercicios>(
          builder: (context, state) {
            if (state is CargandoEjercicios) {
              return Center(
                child: CircularProgressIndicator(color: Colors.black87),
              );
            }

            if (state is ErrorEjercicios) {
              return Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: _vistaVacia(
                    state.mensaje ?? "Ocurrió un error al cargar los ejercicios.",
                    Icons.error_outline,
                  ),
                ),
              );
            }

            if (state.ejercicios.isEmpty) {
              return Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: _vistaVacia(
                    "Todavía no hay ejercicios registrados.",
                    Icons.fitness_center,
                  ),
                ),
              );
            }

            return ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                _encabezado(state.ejercicios.length),
                SizedBox(height: 20),
                ...state.ejercicios.map(
                  (ejercicio) => _tarjetaEjercicio(ejercicio, esEntrenador),
                ),
              ],
            );
          },
        ),
        floatingActionButton: esEntrenador
            ? FloatingActionButton.extended(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                icon: Icon(Icons.add),
                label: Text("Agregar ejercicio"),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => PaginaAltaModificarEjercicio(),
                    ),
                  );
                },
              )
            : null,
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Color(0xFFFDF8FF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: Text(
          "Eliminar ejercicio",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          "¿Estás seguro de que deseás eliminar este ejercicio?",
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancelar",
              style: TextStyle(color: Colors.black87),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<BlocEjercicios>().add(EliminarEjercicio(id));
              Navigator.pop(context);
            },
            child: Text("Eliminar"),
          ),
        ],
      ),
    );
  }

  void _mostrarDetalleEjercicio(BuildContext context, Ejercicio ejercicio) {

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return ClipRRect(
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
          child: Scaffold(
            extendBodyBehindAppBar: true,
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              title: Text(
                "Detalle del ejercicio",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
              iconTheme: IconThemeData(color: Colors.black87),
            ),
            body: FondoSeccion(
              imagen: "assets/images/fondo_rutinas.jpg",
              opacidad: 0.35,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, kToolbarHeight + 16, 16, 30),
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Información del ejercicio",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.fitness_center,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ejercicio.nombre,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14),
                        Text(
                          ejercicio.descripcion,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.4,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (ejercicio.rutasImagenes.isNotEmpty) ...[
                    SizedBox(height: 20),
                    Text(
                      "Imágenes de referencia",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 12),
                    ...ejercicio.rutasImagenes.map(
                      (ruta) => Container(
                        margin: EdgeInsets.only(bottom: 14),
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.86),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: double.infinity,
                            height: 210,
                            color: Colors.black.withValues(alpha: 0.04),
                            child: Image.file(
                              File(ruta),
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 42,
                                    color: Colors.black54,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ] else ...[
                    SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.86),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        "Este ejercicio no tiene imágenes asociadas.",
                        style: TextStyle(
                          color: Colors.black54,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}