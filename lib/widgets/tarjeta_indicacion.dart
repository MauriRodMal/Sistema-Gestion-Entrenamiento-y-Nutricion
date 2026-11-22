import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class TarjetaIndicacion extends StatelessWidget {

  final Map<String, Object?> detalle;

  const TarjetaIndicacion({
    super.key,
    required this.detalle,
  });

  @override
  Widget build(BuildContext context) {

    final Indicaciones indicacion = detalle["indicacion"] as Indicaciones;
    final bool esComida = indicacion.tipo == "comida";

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: ListTile(
        leading: Icon(
          esComida ? Icons.restaurant : Icons.fitness_center,
        ),
        title: Text(
          esComida ? "Comida" : "Rutina de ejercicios",
        ),
        subtitle: Text(
          DateFormat("dd/MM/yyyy").format(indicacion.fecha),
        ),
      ),
    );
  }

  static Widget _panel({
    required Widget child,
    double opacidad = 0.86,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacidad),
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }

  static Widget _dato({
    required IconData icono,
    required String titulo,
    required String valor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: Colors.black54, size: 22),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  valor,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static void mostrarDetalleCompleto(BuildContext context, Map<String, Object?> detalle) {

    final Indicaciones indicacion = detalle["indicacion"] as Indicaciones;
    final ejercicios = (detalle["ejercicios"] as List?)?.cast<Map<String, Object?>>() ?? [];

    final bool esComida = indicacion.tipo == "comida";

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
                esComida ? "Detalle de comida" : "Detalle de rutina",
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
              imagen: esComida
                  ? "assets/images/fondo_comidas.jpg"
                  : "assets/images/fondo_rutinas.jpg",
              opacidad: esComida ? 0.50 : 0.35,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  MediaQuery.of(sheetContext).padding.top + kToolbarHeight + 16,
                  16,
                  30,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    _panel(
                      opacidad: 0.78,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            esComida ? "Información de la comida" : "Tu entrenamiento",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            esComida
                                ? "Consultá los detalles de la comida programada."
                                : "Consultá los ejercicios y las repeticiones correspondientes a esta rutina.",
                            style: TextStyle(
                              fontSize: 15,
                              height: 1.4,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 18),

                    if (indicacion is IndicacionesComidas) ...[
                      _panel(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _dato(
                              icono: Icons.calendar_today_outlined,
                              titulo: "Fecha",
                              valor: DateFormat("dd/MM/yyyy").format(indicacion.fecha),
                            ),
                            Divider(color: Colors.black12),
                            _dato(
                              icono: Icons.access_time,
                              titulo: "Hora de ingesta",
                              valor: DateFormat("HH:mm").format(indicacion.horaDeIngesta),
                            ),
                            Divider(color: Colors.black12),
                            _dato(
                              icono: Icons.restaurant_menu,
                              titulo: "Descripción",
                              valor: indicacion.descripcion,
                            ),
                          ],
                        ),
                      ),
                    ],

                    if (indicacion is IndicacionesEjercicios) ...[
                      _panel(
                        child: _dato(
                          icono: Icons.calendar_today_outlined,
                          titulo: "Fecha",
                          valor: DateFormat("dd/MM/yyyy").format(indicacion.fecha),
                        ),
                      ),

                      SizedBox(height: 20),

                      Row(
                        children: [
                          Icon(Icons.fitness_center, color: Colors.black87),
                          SizedBox(width: 9),
                          Text(
                            "Ejercicios de la rutina",
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 12),

                      if (ejercicios.isEmpty)
                        _panel(
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.fitness_center,
                                  size: 40,
                                  color: Colors.black54,
                                ),
                                SizedBox(height: 10),
                                Text(
                                  "No hay ejercicios asociados a esta rutina.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.black87),
                                ),
                              ],
                            ),
                          ),
                        ),

                      ...ejercicios.map((item) {
                        final ejercicio = item["ejercicio"] as Ejercicio;
                        final repeticiones = item["repeticiones"] as int;

                        return Card(
                          color: Colors.white.withValues(alpha: 0.86),
                          elevation: 2,
                          margin: EdgeInsets.only(bottom: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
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
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 14),

                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.07),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    "Repeticiones: $repeticiones",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),

                                SizedBox(height: 12),

                                Text(
                                  ejercicio.descripcion,
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: Colors.black87,
                                  ),
                                ),

                                if (ejercicio.rutasImagenes.isNotEmpty) ...[
                                  SizedBox(height: 16),
                                  Text(
                                    "Imágenes de referencia",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  SizedBox(
                                    height: 130,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: ejercicio.rutasImagenes.length,
                                      separatorBuilder: (_, __) => SizedBox(width: 10),
                                      itemBuilder: (context, index) {
                                        final ruta = ejercicio.rutasImagenes[index];

                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: Image.file(
                                            File(ruta),
                                            width: 130,
                                            height: 130,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Container(
                                                width: 130,
                                                height: 130,
                                                color: Colors.black12,
                                                child: Icon(
                                                  Icons.image_not_supported_outlined,
                                                  size: 35,
                                                  color: Colors.black54,
                                                ),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}