
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/modelo/indicaciones_comidas.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class PaginaIndicacionComida extends StatefulWidget {
  const PaginaIndicacionComida({super.key});

  @override
  State<PaginaIndicacionComida> createState() => _PaginaIndicacionComidaState();
}

class _PaginaIndicacionComidaState extends State<PaginaIndicacionComida> {

  @override
  void initState() {
    super.initState();
    context.read<BlocIndicaciones>().add(ListarTodasLasIndicaciones());
  }

  Future<void> _refrescar() async {
    final bloc = context.read<BlocIndicaciones>();

    final respuesta = bloc.stream.firstWhere(
      (estado) => estado is ExitoIndicaciones || estado is ErrorListarIndicaciones,
    );

    bloc.add(ListarTodasLasIndicaciones());

    await respuesta;
  }

  Future<void> _mostrarFormulario({IndicacionesComidas? comida}) async {

    final esEdicion = comida != null;
    final formKey = GlobalKey<FormState>();

    DateTime fecha = comida?.fecha ?? DateTime.now();
    DateTime hora = comida?.horaDeIngesta ?? DateTime.now();
    String descripcion = comida?.descripcion ?? '';

    final bloc = context.read<BlocIndicaciones>();

    IndicacionesComidas? comidaGuardada;

    try {
      comidaGuardada = await showModalBottomSheet<IndicacionesComidas>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
        showDragHandle: false,
        backgroundColor: const Color(0xFFFDF8FF),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (sheetContext, setModalState) {
              return SafeArea(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.86),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha: 0.07),
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                      child: Icon(
                                        esEdicion
                                            ? Icons.edit_note
                                            : Icons.restaurant_menu,
                                        color: Colors.black87,
                                        size: 26,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        esEdicion
                                            ? 'Modificar comida'
                                            : 'Agregar comida',
                                        style: const TextStyle(
                                          fontSize: 21,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Ingresá la fecha, el horario y los alimentos correspondientes.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    height: 1.4,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.90),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Form(
                              key: formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  Text(
                                    'Datos de la comida',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () async {
                                      final d = await showDatePicker(
                                        context: sheetContext,
                                        initialDate: fecha,
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime(2100),
                                      );

                                      if (d != null && sheetContext.mounted) {
                                        setModalState(() {
                                          fecha = DateTime(d.year, d.month, d.day);

                                          hora = DateTime(
                                            fecha.year,
                                            fecha.month,
                                            fecha.day,
                                            hora.hour,
                                            hora.minute,
                                          );
                                        });
                                      }
                                    },
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Fecha',
                                        prefixIcon: const Icon(
                                          Icons.calendar_month_outlined,
                                          color: Colors.black87,
                                        ),
                                        suffixIcon: const Icon(
                                          Icons.edit_calendar_outlined,
                                          color: Colors.black54,
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(14),
                                          borderSide: const BorderSide(
                                            color: Colors.black26,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        DateFormat('dd/MM/yyyy').format(fecha),
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  InkWell(
                                    borderRadius: BorderRadius.circular(14),
                                    onTap: () async {
                                      final t = await showTimePicker(
                                        context: sheetContext,
                                        initialTime: TimeOfDay.fromDateTime(hora),
                                      );

                                      if (t != null && sheetContext.mounted) {
                                        setModalState(() {
                                          hora = DateTime(
                                            fecha.year,
                                            fecha.month,
                                            fecha.day,
                                            t.hour,
                                            t.minute,
                                          );
                                        });
                                      }
                                    },
                                    child: InputDecorator(
                                      decoration: InputDecoration(
                                        labelText: 'Hora de ingesta',
                                        prefixIcon: const Icon(
                                          Icons.access_time,
                                          color: Colors.black87,
                                        ),
                                        suffixIcon: const Icon(
                                          Icons.schedule,
                                          color: Colors.black54,
                                        ),
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(14),
                                          borderSide: const BorderSide(
                                            color: Colors.black26,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        DateFormat('HH:mm').format(hora),
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 18),

                                  TextFormField(
                                    initialValue: descripcion,
                                    decoration: InputDecoration(
                                      labelText: 'Descripción de la comida',
                                      hintText: 'Ej. Pollo con arroz y verduras',
                                      prefixIcon: const Padding(
                                        padding: EdgeInsets.only(bottom: 45),
                                        child: Icon(
                                          Icons.restaurant_outlined,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                      alignLabelWithHint: true,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                          color: Colors.black26,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(14),
                                        borderSide: const BorderSide(
                                          color: Colors.deepPurple,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    maxLines: 3,
                                    maxLength: 100,
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return 'La descripción es obligatoria';
                                      }
                                      return null;
                                    },
                                    onSaved: (v) {
                                      descripcion = v?.trim() ?? '';
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          Row(
                            children: [

                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.of(sheetContext).pop();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.black87,
                                    minimumSize: const Size.fromHeight(50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text('Cancelar'),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    if (!formKey.currentState!.validate()) return;

                                    formKey.currentState!.save();

                                    final nueva = IndicacionesComidas(
                                      id: comida?.id,
                                      fecha: fecha,
                                      horaDeIngesta: DateTime(
                                        fecha.year,
                                        fecha.month,
                                        fecha.day,
                                        hora.hour,
                                        hora.minute,
                                      ),
                                      descripcion: descripcion,
                                    );

                                    Navigator.of(sheetContext).pop(nueva);
                                  },
                                  icon: const Icon(Icons.save_outlined),
                                  label: const Text('Guardar'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.black,
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size.fromHeight(50),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al abrir el formulario: $e')),
      );
      return;
    }

    if (comidaGuardada == null || !mounted) return;

    if (esEdicion) {
      bloc.add(ModificarComida(comidaGuardada));
    } else {
      bloc.add(AgregarComida(comidaGuardada));
    }
  }

  Widget _encabezado(BuildContext context, int cantidad) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            'Plan de alimentación',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Administrá las comidas programadas para tus clientes.',
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$cantidad ${cantidad == 1 ? 'comida registrada' : 'comidas registradas'}',
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaComida(IndicacionesComidas comida) {
    return Card(
      color: Colors.white.withValues(alpha: 0.86),
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.restaurant_outlined,
                color: Colors.black87,
                size: 25,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    DateFormat('dd/MM/yyyy').format(comida.fecha),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 15,
                          color: Colors.black87,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          DateFormat('HH:mm').format(comida.horaDeIngesta),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    comida.descripcion,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vistaVacia() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [

          const Icon(
            Icons.no_food_outlined,
            size: 52,
            color: Colors.black54,
          ),

          const SizedBox(height: 14),

          const Text(
            'Todavía no hay comidas',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),

          const SizedBox(height: 6),

          const Text(
            'Agregá una indicación para comenzar a organizar el plan de alimentación.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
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
      imagen: "assets/images/fondo_comidas.jpg",
      opacidad: 0.35,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Indicaciones de comida',
            style: TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          iconTheme: const IconThemeData(color: Colors.black87),
          actions: [
            IconButton(
              tooltip: 'Actualizar',
              onPressed: () {
                context.read<BlocIndicaciones>().add(ListarTodasLasIndicaciones());
              },
              icon: const Icon(Icons.refresh, color: Colors.black87),
            ),
          ],
        ),

        body: BlocConsumer<BlocIndicaciones, EstadoIndicaciones>(
          listener: (context, estado) {
            if (estado.mensaje != null && estado.mensaje!.isNotEmpty) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(estado.mensaje!),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            }
          },

          builder: (context, estado) {

            if (estado is CargandoIndicaciones) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Colors.black87,
                ),
              );
            }

            final comidas = estado.indicaciones
                .whereType<IndicacionesComidas>()
                .toList();

            if (estado is ErrorListarIndicaciones && comidas.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.86),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.black54,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No se pudieron cargar las comidas',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black87),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _refrescar,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: _refrescar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [

                  _encabezado(context, comidas.length),

                  const SizedBox(height: 18),

                  if (comidas.isEmpty)
                    _vistaVacia()
                  else
                    ...comidas.map(_tarjetaComida),
                ],
              ),
            );
          },
        ),

        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          onPressed: () => _mostrarFormulario(),
          icon: const Icon(Icons.add),
          label: const Text('Agregar comida'),
        ),
      ),
    );
  }
}