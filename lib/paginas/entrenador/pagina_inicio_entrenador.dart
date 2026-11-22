
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:obligatorio_flutter_2025/daos/dao_indicaciones.dart';

import 'package:obligatorio_flutter_2025/paginas/entrenador/indicaciones/pagina_indicaciones_rutina.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/indicaciones/pagina_modificar_comida.dart';
import 'package:obligatorio_flutter_2025/widgets/menu_principal_entrenador.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';
import 'package:obligatorio_flutter_2025/widgets/tarjeta_indicacion.dart';

class PaginaInicioEntrenador extends StatefulWidget {

  const PaginaInicioEntrenador({super.key});

  @override
  State<PaginaInicioEntrenador> createState() => _PaginaInicioEntrenadorState();
}

class _PaginaInicioEntrenadorState extends State<PaginaInicioEntrenador> {

  String _filtro = "todas";

  @override
  void initState() {
    super.initState();
    context.read<BlocIndicaciones>().add(ListarTodasLasIndicaciones());
  }

  Widget _opcionFiltro(String valor, String titulo) {
    final seleccionada = _filtro == valor;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() => _filtro = valor);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: seleccionada ? Colors.black : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            titulo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: seleccionada ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _filtros() {
    return Container(
      padding: EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _opcionFiltro("todas", "Todas"),
          SizedBox(width: 5),
          _opcionFiltro("rutina", "Rutinas"),
          SizedBox(width: 5),
          _opcionFiltro("comida", "Comidas"),
        ],
      ),
    );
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
            "Administración de indicaciones",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Administrá las rutinas y comidas programadas para tus clientes.",
            style: TextStyle(
              fontSize: 15,
              height: 1.35,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.assignment_outlined, size: 20, color: Colors.black87),
              SizedBox(width: 8),
              Text(
                "$cantidad ${cantidad == 1 ? "indicación registrada" : "indicaciones registradas"}",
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

  Widget _tarjetaIndicacion(Indicaciones indicacion) {
    final esComida = indicacion.tipo == "comida";

    return Card(
      color: Colors.white.withValues(alpha: 0.86),
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            esComida ? Icons.restaurant_menu : Icons.fitness_center,
            color: Colors.black87,
            size: 25,
          ),
        ),
        title: Text(
          esComida ? "Indicación de comida" : "Rutina de ejercicios",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 15, color: Colors.black54),
              SizedBox(width: 5),
              Text(
                DateFormat("dd/MM/yyyy").format(indicacion.fecha),
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        onTap: () => _mostrarDetalleIndicacion(indicacion),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: "Modificar",
              icon: Icon(Icons.edit_outlined, color: Colors.black87),
              onPressed: () {
                if (indicacion is IndicacionesComidas) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PaginaModificarComida(
                        comida: indicacion,
                      ),
                    ),
                  );
                } else if (indicacion is IndicacionesEjercicios) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PaginaIndicacionRutina(
                        rutina: indicacion,
                      ),
                    ),
                  );
                }
              },
            ),
            IconButton(
              tooltip: "Eliminar",
              icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
              onPressed: () => _confirmarEliminar(
                context,
                indicacion.id!,
              ),
            ),
          ],
        ),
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
              height: 1.4,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return FondoSeccion(
      imagen: "assets/images/fondo_principal.jpg",
      opacidad: 0.35,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            "Indicaciones",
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
        drawer: MenuPrincipalEntrenador(),
        body: BlocBuilder<BlocIndicaciones, EstadoIndicaciones>(
          builder: (context, state) {

            if (state is CargandoIndicaciones) {
              return Center(
                child: CircularProgressIndicator(color: Colors.black87),
              );
            }

            if (state is ErrorListarIndicaciones) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: _vistaVacia(
                    state.mensaje ?? "Error al cargar las indicaciones.",
                    Icons.error_outline,
                  ),
                ),
              );
            }

            final indicaciones = state.indicaciones.where((i) {
              if (_filtro == "todas") return true;
              return i.tipo == _filtro;
            }).toList();

            return ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 30),
              children: [
                _encabezado(state.indicaciones.length),
                SizedBox(height: 18),
                _filtros(),
                SizedBox(height: 18),

                if (indicaciones.isEmpty)
                  _vistaVacia(
                    "No hay indicaciones para este filtro.",
                    Icons.assignment_outlined,
                  )
                else
                  ...indicaciones.map(
                    (indicacion) => _tarjetaIndicacion(indicacion),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Color(0xFFFDF8FF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: Icon(
          Icons.delete_outline,
          size: 32,
          color: Colors.red.shade700,
        ),
        title: Text(
          "Eliminar indicación",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          "¿Estás seguro de que deseás eliminar esta indicación?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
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
              context.read<BlocIndicaciones>().add(EliminarIndicacion(id));
              Navigator.pop(dialogContext);
            },
            child: Text("Eliminar"),
          ),
        ],
      ),
    );
  }

  Future<void> _mostrarDetalleIndicacion(Indicaciones indicacion) async {

    if (indicacion.id == null) return;

    try {
      final detalle = await DaoIndicaciones().obtenerIndicacionDetalle(
        indicacion.id!,
      );

      if (!mounted) return;

      TarjetaIndicacion.mostrarDetalleCompleto(context, detalle);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("No se pudo cargar el detalle: $e"),
        ),
      );
    }
  }
}