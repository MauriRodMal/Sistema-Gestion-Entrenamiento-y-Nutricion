
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/daos/dao_indicaciones.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';
import 'package:obligatorio_flutter_2025/widgets/tarjeta_indicacion.dart';

class PaginaComidas extends StatefulWidget {

  final DateTime fecha;
  final ValueChanged<DateTime>? onFechaChanged;

  const PaginaComidas({
    super.key,
    required this.fecha,
    this.onFechaChanged,
  });

  @override
  State<PaginaComidas> createState() => _PaginaComidasState();
}

class _PaginaComidasState extends State<PaginaComidas> {

  late DateTime _fechaActual;

  @override
  void initState() {
    super.initState();
    _fechaActual = widget.fecha;
  }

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

      widget.onFechaChanged?.call(fecha);

      final bloc = context.read<BlocIndicaciones>();

      bloc.add(EstablecerFecha(fecha));
      bloc.add(ListarIndicacionesXFecha());
    }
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
            "Tu alimentación",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Consultá las comidas que tu entrenador programó para este día.",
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
                  "$cantidad ${cantidad == 1 ? "comida" : "comidas"}",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tarjetaComida(IndicacionesComidas comida) {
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
            Icons.restaurant_menu,
            color: Colors.black87,
            size: 26,
          ),
        ),
        title: Text(
          "Comida programada",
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
              Icon(Icons.access_time, size: 16, color: Colors.black54),
              SizedBox(width: 5),
              Text(
                DateFormat("HH:mm").format(comida.horaDeIngesta),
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
          final detalle = await DaoIndicaciones().obtenerIndicacionDetalle(comida.id!);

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
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "Mis comidas",
          style: TextStyle(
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
        ],
      ),
      body: FondoSeccion(
        imagen: "assets/images/fondo_comidas.jpg",
        opacidad: 0.50,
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
                    state.mensaje!,
                    Icons.error_outline,
                  ),
                ),
              );
            }

            final comidas = state.indicaciones
                .where((i) =>
                  i.tipo == "comida" &&
                  DateUtils.isSameDay(i.fecha, _fechaActual)
                )
                .cast<IndicacionesComidas>()
                .toList();

            return ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.of(context).padding.top + kToolbarHeight + 16,
                16,
                30,
              ),
              children: [
                _encabezado(comidas.length),
                SizedBox(height: 20),

                if (comidas.isEmpty)
                  _vistaVacia(
                    "No hay comidas programadas para esta fecha.",
                    Icons.restaurant_outlined,
                  )
                else
                  ...comidas.map((comida) => _tarjetaComida(comida)),
              ],
            );
          },
        ),
      ),
    );
  }
}