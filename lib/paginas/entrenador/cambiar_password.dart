
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/bloc_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/eventos_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/estados_autenticacion.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class PaginaCambiarContrasena extends StatefulWidget {
  const PaginaCambiarContrasena({super.key});

  @override
  State<PaginaCambiarContrasena> createState() => _PaginaCambiarContrasenaState();
}

class _PaginaCambiarContrasenaState extends State<PaginaCambiarContrasena> {
  final _formKey = GlobalKey<FormState>();

  String _actual = '';
  String _nueva = '';

  bool _mostrarActual = false;
  bool _mostrarNueva = false;

  InputDecoration _decoracionCampo(String etiqueta, IconData icono, bool mostrar, VoidCallback cambiarVisibilidad) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: TextStyle(color: Colors.black87),
      prefixIcon: Icon(icono, color: Colors.black87),
      suffixIcon: IconButton(
        icon: Icon(
          mostrar ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: Colors.black54,
        ),
        onPressed: cambiarVisibilidad,
      ),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.90),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.black26),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.black26),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.deepPurple, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade700),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.red.shade700, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = BlocProvider.of<BlocAutenticacion>(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Cambiar contraseña',
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: BlocListener<BlocAutenticacion, EstadoAutenticacion>(
        listener: (context, state) {
          if (state is ExitoCambioContrasena) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.mensaje)));
            Navigator.pop(context);
          } else if (state is ErrorCambioContrasena) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.mensaje)));
          }
        },
        child: FondoSeccion(
          imagen: "assets/images/fondo_principal.jpg",
          opacidad: 0.35,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + kToolbarHeight + 20,
              20,
              30,
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Seguridad de la cuenta",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Actualizá tu contraseña para mantener segura tu cuenta de entrenador.",
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.86),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Datos de la contraseña",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 20),

                        TextFormField(
                          obscureText: !_mostrarActual,
                          decoration: _decoracionCampo(
                            'Contraseña actual',
                            Icons.lock_outline,
                            _mostrarActual,
                            () {
                              setState(() {
                                _mostrarActual = !_mostrarActual;
                              });
                            },
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Ingrese la contraseña actual' : null,
                          onSaved: (v) => _actual = v!,
                        ),

                        SizedBox(height: 20),

                        TextFormField(
                          obscureText: !_mostrarNueva,
                          decoration: _decoracionCampo(
                            'Nueva contraseña',
                            Icons.lock_reset_outlined,
                            _mostrarNueva,
                            () {
                              setState(() {
                                _mostrarNueva = !_mostrarNueva;
                              });
                            },
                          ),
                          validator: (v) =>
                              v == null || v.isEmpty ? 'Ingrese la nueva contraseña' : null,
                          onSaved: (v) => _nueva = v!,
                        ),

                        SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: Icon(Icons.lock_reset),
                            label: Text(
                              'Actualizar contraseña',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                _formKey.currentState!.save();
                                bloc.add(CambiarContrasena(_actual, _nueva));
                              }
                            },
                          ),
                        ),
                      ],
                    ),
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