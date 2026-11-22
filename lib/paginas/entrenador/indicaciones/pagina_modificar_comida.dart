import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/daos/daos.dart';
import 'package:obligatorio_flutter_2025/modelo/indicaciones_comidas.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class PaginaModificarComida extends StatefulWidget {

  final IndicacionesComidas comida;

  const PaginaModificarComida({
    super.key,
    required this.comida,
  });

  @override
  State<PaginaModificarComida> createState() => _PaginaModificarComidaState();
}

class _PaginaModificarComidaState extends State<PaginaModificarComida> {

  final _formKey = GlobalKey<FormState>();

  late DateTime _fecha;
  late DateTime _hora;
  String _descripcion = '';

  @override
  void initState() {
    super.initState();

    _fecha = widget.comida.fecha;
    _hora = widget.comida.horaDeIngesta;
    _descripcion = widget.comida.descripcion;
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (fecha != null && mounted) {
      setState(() {
        _fecha = DateTime(fecha.year, fecha.month, fecha.day);
        _hora = DateTime(
          _fecha.year,
          _fecha.month,
          _fecha.day,
          _hora.hour,
          _hora.minute,
        );
      });
    }
  }

  Future<void> _seleccionarHora() async {
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_hora),
    );

    if (hora != null && mounted) {
      setState(() {
        _hora = DateTime(
          _fecha.year,
          _fecha.month,
          _fecha.day,
          hora.hour,
          hora.minute,
        );
      });
    }
  }

  Future<void> _guardar() async {

    if (!_formKey.currentState!.validate()) return;

    _formKey.currentState!.save();

    final comidaModificada = IndicacionesComidas(
      id: widget.comida.id,
      fecha: _fecha,
      horaDeIngesta: DateTime(
        _fecha.year,
        _fecha.month,
        _fecha.day,
        _hora.hour,
        _hora.minute,
      ),
      descripcion: _descripcion,
    );

    final bloc = context.read<BlocIndicaciones>();
    final messenger = ScaffoldMessenger.of(context);

    try {
      await DaoIndicaciones().modificarComida(comidaModificada);

      if (!mounted) return;

      Navigator.of(context).pop();

      bloc.add(ListarTodasLasIndicaciones());

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Comida modificada correctamente'),
          behavior: SnackBarBehavior.floating,
        ),
      );

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al modificar la comida: $e')),
      );
    }
  }

  Widget _campoFecha() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: _seleccionarFecha,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Fecha',
          prefixIcon: const Icon(Icons.calendar_month_outlined),
          suffixIcon: const Icon(Icons.edit_calendar_outlined),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          DateFormat('dd/MM/yyyy').format(_fecha),
          style: const TextStyle(color: Colors.black87),
        ),
      ),
    );
  }

  Widget _campoHora() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: _seleccionarHora,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Hora de ingesta',
          prefixIcon: const Icon(Icons.access_time),
          suffixIcon: const Icon(Icons.schedule),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          DateFormat('HH:mm').format(_hora),
          style: const TextStyle(color: Colors.black87),
        ),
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
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text(
            'Modificar comida',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.black87),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.of(context).viewPadding.top + kToolbarHeight + 20,
            16,
            30,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Modificar plan de alimentación',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Actualizá la fecha, el horario o la descripción de la comida programada.',
                        style: TextStyle(
                          fontSize: 15,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      const Text(
                        'Datos de la comida',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 18),

                      _campoFecha(),

                      const SizedBox(height: 18),

                      _campoHora(),

                      const SizedBox(height: 18),

                      TextFormField(
                        initialValue: widget.comida.descripcion,
                        decoration: InputDecoration(
                          labelText: 'Descripción de la comida',
                          hintText: 'Ej. Pollo con arroz y verduras',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 45),
                            child: Icon(Icons.restaurant_outlined),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          alignLabelWithHint: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        maxLines: 3,
                        maxLength: 100,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'La descripción es obligatoria';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _descripcion = value?.trim() ?? '';
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _guardar,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text(
                      'Guardar cambios',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}