
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/bloc_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/estados_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/daos/daos.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:obligatorio_flutter_2025/paginas/pagina_inicio_comidas.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';
import 'package:obligatorio_flutter_2025/widgets/menu_principal_entrenador.dart';
import 'package:obligatorio_flutter_2025/widgets/tarjeta_indicacion.dart';

class PaginaInicioEjercicio extends StatefulWidget {

  const PaginaInicioEjercicio({super.key});

  @override
  State<PaginaInicioEjercicio> createState() => _PaginaInicioEjercicioState();
}

class _PaginaInicioEjercicioState extends State<PaginaInicioEjercicio> {

  DateTime _fechaActual = DateTime.now();

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fechaActual,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (fecha != null && mounted) {
      setState(() {
        _fechaActual = fecha;
      });

      final bloc = context.read<BlocIndicaciones>();
      bloc.add(EstablecerFecha(fecha));
      bloc.add(ListarIndicacionesXFecha());
    }
  }

  Widget _encabezado(bool estaLogueado, int cantidad) {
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
            estaLogueado ? "Administración de rutinas" : "Tu entrenamiento",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 6),
          Text(
            estaLogueado
                ? "Consultá las rutinas programadas para la fecha seleccionada."
                : "Consultá los ejercicios que tu entrenador preparó para vos.",
            style: TextStyle(
              fontSize: 15,
              height: 1.35,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined, size: 19, color: Colors.black87),
              SizedBox(width: 8),
              Text(
                DateFormat("dd/MM/yyyy").format(_fechaActual),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "$cantidad ${cantidad == 1 ? "rutina" : "rutinas"}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tarjetaRutina(Indicaciones indicacion) {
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
            color: Colors.black.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.fitness_center,
            color: Colors.black87,
            size: 26,
          ),
        ),
        title: Text(
          "Rutina de ejercicios",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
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
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: Colors.black54),
        onTap: () async {
          final detalle = await DaoIndicaciones().obtenerIndicacionDetalle(
            (indicacion as IndicacionesEjercicios).id!,
          );

          if (!context.mounted) return;

          TarjetaIndicacion.mostrarDetalleCompleto(context, detalle);
        },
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
    return BlocBuilder<BlocAutenticacion, EstadoAutenticacion>(
      builder: (context, estadoAuth) {
        final bool estaLogueado = estadoAuth is ExitoAutenticacion;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: Text(
              "Rutina del ${DateFormat("dd/MM/yyyy").format(_fechaActual)}",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.black87),
            actions: [
              IconButton(
                tooltip: "Seleccionar fecha",
                icon: Icon(Icons.calendar_month, color: Colors.black87),
                onPressed: _seleccionarFecha,
              ),
              if (!estaLogueado)
                IconButton(
                  tooltip: "Ingresar como entrenador",
                  icon: Icon(Icons.login, color: Colors.black87),
                  onPressed: () {
                    Navigator.of(context).pushNamed("/login");
                  },
                ),
            ],
          ),
          drawer: estaLogueado ? MenuPrincipalEntrenador() : null,
          body: FondoSeccion(
            imagen: estaLogueado
                ? "assets/images/fondo_principal.jpg"
                : "assets/images/fondo_rutinas.jpg",
            opacidad: estaLogueado ? 0.80 : 0.35,
            child: BlocBuilder<BlocIndicaciones, EstadoIndicaciones>(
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

                final rutinas = state.indicaciones
                    .where((i) =>
                      i.tipo != "comida" &&
                      DateUtils.isSameDay(i.fecha, _fechaActual)
                    )
                    .toList();

                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.of(context).padding.top + kToolbarHeight + 16,
                    16,
                    110,
                  ),
                  children: [
                    _encabezado(estaLogueado, rutinas.length),
                    SizedBox(height: 20),

                    if (rutinas.isEmpty)
                      _vistaVacia(
                        "No hay rutinas programadas para esta fecha.",
                        Icons.fitness_center,
                      )
                    else
                      ...rutinas.map((rutina) => _tarjetaRutina(rutina)),
                  ],
                );
              },
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            icon: Icon(Icons.restaurant),
            label: Text("Ver comidas"),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => PaginaComidas(
                    fecha: _fechaActual,
                    onFechaChanged: (fecha) {
                      if (!mounted) return;

                      setState(() {
                        _fechaActual = fecha;
                      });
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
