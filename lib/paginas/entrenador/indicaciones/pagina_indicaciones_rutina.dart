import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/daos/daos.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/pagina_inicio_entrenador.dart';

class PaginaIndicacionRutina extends StatefulWidget {

  final IndicacionesEjercicios? rutina;

  const PaginaIndicacionRutina({super.key, this.rutina});

  @override
  State<PaginaIndicacionRutina> createState() =>
      _PaginaIndicacionRutinaState();
}

class _PaginaIndicacionRutinaState extends State<PaginaIndicacionRutina> {

  DateTime _fecha = DateTime.now();
  final List<RutinaEjercicio> _ejerciciosRutina = [];

  @override
  void initState() {
    super.initState();

    context.read<BlocEjercicios>().add(ListarEjercicios());

    if (widget.rutina != null) {
      _fecha = widget.rutina!.fecha;

      DaoIndicaciones().obtenerEjerciciosRutina(widget.rutina!.id!).then((lista) {
        if (!mounted) return;

        setState(() {
          _ejerciciosRutina.clear();
          _ejerciciosRutina.addAll(lista);
        });
      });
    }
  }

  void _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (fecha != null && mounted) {
      setState(() => _fecha = fecha);
    }
  }

  Future<void> _agregarEjercicio(Ejercicio ejercicio) async {

    if (_ejerciciosRutina.any((r) => r.idEjercicio == ejercicio.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ejercicio ya agregado')),
      );
      return;
    }

    final rep = await _pedirRepeticiones(context, inicial: 10);

    if (rep == null || !mounted) return;

    setState(() {
      _ejerciciosRutina.add(
        RutinaEjercicio(
          idIndicaciones: 0,
          idEjercicio: ejercicio.id!,
          repeticiones: rep,
        ),
      );
    });
  }

  void _guardarRutina() {
    if (_ejerciciosRutina.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Debe agregar al menos un ejercicio")),
      );
      return;
    }

    final indicacion = IndicacionesEjercicios(
      id: widget.rutina?.id,
      fecha: _fecha,
    );

    () async {
      try {
        if (widget.rutina == null) {
          await DaoIndicaciones().agregarRutina(indicacion, _ejerciciosRutina);
        } else {
          await DaoIndicaciones().modificarRutina(
            widget.rutina!.id!,
            _fecha,
            _ejerciciosRutina,
          );
        }

        if (!mounted) return;

        final mensaje = widget.rutina == null
            ? 'Rutina agregada correctamente'
            : 'Rutina modificada correctamente';

        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();

        context.read<BlocIndicaciones>().add(ListarTodasLasIndicaciones());

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => PaginaInicioEntrenador(),
          ),
          (route) => false,
        );

        messenger.showSnackBar(
          SnackBar(content: Text(mensaje)),
        );

      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }();
  }

  Widget _encabezado(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.rutina == null
                ? 'Plan de entrenamiento'
                : 'Modificar entrenamiento',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Organizá los ejercicios y las repeticiones correspondientes a la rutina.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_ejerciciosRutina.length} ${_ejerciciosRutina.length == 1 ? 'ejercicio agregado' : 'ejercicios agregados'}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaFecha(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      color: colores.surface.withValues(alpha: 0.86),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colores.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _seleccionarFecha,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colores.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.calendar_month_outlined,
                  color: colores.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fecha de la rutina',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colores.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd/MM/yyyy').format(_fecha),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.edit_calendar_outlined,
                color: colores.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _encabezadoEjercicios(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Ejercicios de la rutina',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          Text(
            '${_ejerciciosRutina.length}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaEjercicio(
    BuildContext context,
    RutinaEjercicio rutina,
    Ejercicio ejercicio,
    int index,
  ) {
    final colores = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colores.surface.withValues(alpha: 0.86),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colores.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () async {
          final nuevo = await _pedirRepeticiones(
            context,
            inicial: rutina.repeticiones,
          );

          if (nuevo == null || !mounted) return;

          setState(() {
            _ejerciciosRutina[index] = RutinaEjercicio(
              idIndicaciones: rutina.idIndicaciones,
              idEjercicio: rutina.idEjercicio,
              repeticiones: nuevo,
            );
          });
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: colores.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: colores.onPrimaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ejercicio.nombre,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colores.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.repeat,
                            size: 15,
                            color: colores.onSecondaryContainer,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Repeticiones: ${rutina.repeticiones}',
                            style: TextStyle(
                              color: colores.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Modificar repeticiones',
                onPressed: () async {
                  final nuevo = await _pedirRepeticiones(
                    context,
                    inicial: rutina.repeticiones,
                  );

                  if (nuevo == null || !mounted) return;

                  setState(() {
                    _ejerciciosRutina[index] = RutinaEjercicio(
                      idIndicaciones: rutina.idIndicaciones,
                      idEjercicio: rutina.idEjercicio,
                      repeticiones: nuevo,
                    );
                  });
                },
                icon: Icon(Icons.edit_outlined, color: colores.primary),
              ),
              IconButton(
                tooltip: 'Quitar ejercicio',
                icon: Icon(Icons.delete_outline, color: colores.error),
                onPressed: () {
                  setState(() {
                    _ejerciciosRutina.removeAt(index);
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _vistaVacia(BuildContext context) {
    final colores = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colores.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colores.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.fitness_center,
            size: 48,
            color: colores.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'Todavía no hay ejercicios',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Agregá ejercicios para comenzar a organizar esta rutina.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: colores.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final ejerciciosDisponibles = context.watch<BlocEjercicios>().state.ejercicios;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.rutina == null ? "Nueva rutina" : "Modificar rutina",
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: FondoSeccion(
        imagen: "assets/images/fondo_rutinas.jpg",
        opacidad: 0.35,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.of(context).viewPadding.top + kToolbarHeight + 20,
            16,
            24,
          ),
          children: [
            _encabezado(context),
            const SizedBox(height: 18),
            _tarjetaFecha(context),
            _encabezadoEjercicios(context),

            if (_ejerciciosRutina.isEmpty)
              _vistaVacia(context)
            else
              ..._ejerciciosRutina.asMap().entries.map((entrada) {
                final index = entrada.key;
                final rutina = entrada.value;

                final ejercicio = ejerciciosDisponibles.firstWhere(
                  (e) => e.id == rutina.idEjercicio,
                );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _tarjetaEjercicio(
                    context,
                    rutina,
                    ejercicio,
                    index,
                  ),
                );
              }),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text("Agregar ejercicio"),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.86),
                  foregroundColor: Colors.black87,
                  minimumSize: const Size.fromHeight(52),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  final ejercicio = await _seleccionarEjercicio(context);

                  if (!mounted || ejercicio == null) return;

                  await _agregarEjercicio(ejercicio);
                },
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(
                  widget.rutina == null
                      ? Icons.save_outlined
                      : Icons.edit_outlined,
                ),
                label: Text(
                  widget.rutina == null
                      ? "Guardar rutina"
                      : "Modificar rutina",
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _guardarRutina,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Ejercicio?> _seleccionarEjercicio(BuildContext context) {

    final ejercicios = context.read<BlocEjercicios>().state.ejercicios;

    if (ejercicios.isEmpty) return Future.value(null);

    final colores = Theme.of(context).colorScheme;

    return showDialog<Ejercicio>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colores.surface.withValues(alpha: 0.97),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        title: Row(
          children: [
            Icon(Icons.fitness_center, color: colores.primary),
            const SizedBox(width: 10),
            const Expanded(child: Text("Seleccionar ejercicio")),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 400),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: ejercicios.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final ejercicio = ejercicios[index];

                return Card(
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  color: colores.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Icon(
                      Icons.fitness_center,
                      color: colores.primary,
                    ),
                    title: Text(
                      ejercicio.nombre,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    trailing: const Icon(Icons.add_circle_outline),
                    onTap: () => Navigator.pop(dialogContext, ejercicio),
                  ),
                );
              },
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cancelar"),
          ),
        ],
      ),
    );
  }

  Future<int?> _pedirRepeticiones(
    BuildContext context, {
    required int inicial,
  }) {

    final formKey = GlobalKey<FormState>();
    final colores = Theme.of(context).colorScheme;
    final validator = context.read<BlocIndicaciones>().validarRepeticiones;

    int? resultado;

    return showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colores.surface.withValues(alpha: 0.97),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        icon: Icon(
          Icons.repeat,
          size: 34,
          color: colores.primary,
        ),
        title: const Text(
          'Repeticiones',
          textAlign: TextAlign.center,
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: inicial.toString(),
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
            decoration: InputDecoration(
              hintText: 'Ingresá las repeticiones',
              prefixIcon: const Icon(Icons.fitness_center),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            validator: validator,
            onSaved: (value) {
              resultado = int.tryParse(value?.trim() ?? '');
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, null),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                formKey.currentState!.save();
                Navigator.pop(dialogContext, resultado);
              }
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }
}