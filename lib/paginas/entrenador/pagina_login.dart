import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/bloc_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/estados_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/eventos_autenticacion.dart';
import 'package:obligatorio_flutter_2025/modelo/autencticacion.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/pagina_inicio_entrenador.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class PaginaLogin extends StatefulWidget {
  const PaginaLogin({super.key});

  @override
  State<PaginaLogin> createState() => _PaginaLoginState();
}

class _PaginaLoginState extends State<PaginaLogin> {

  final _claveFormulario = GlobalKey<FormState>();

  final FocusNode _focoClave = FocusNode();

  String _contrasena = '';

  @override
  void dispose() {
    _focoClave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    BlocAutenticacion blocAutenticacion = BlocProvider.of<BlocAutenticacion>(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text('Autenticar'),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: Colors.black,
      ),
      body: FondoSeccion(
        imagen: "assets/images/fondo_principal.jpg",
        opacidad: 0.50,
        child: BlocListener<BlocAutenticacion, EstadoAutenticacion>(
          listener: (context, state) {
            if (state is ExitoAutenticacion) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const PaginaInicioEntrenador())
              );
            } else if (state is ErrorAutenticacion) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.mensaje ?? 'Error de autenticación'))
              );
            } else if (state is SinInformacionDeAutenticacion) {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/',
                (route) => false,
              );
            }
          },
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(
                top: kToolbarHeight + MediaQuery.of(context).padding.top,
                bottom: 16,
              ),
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(32),
                  child: Form(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    key: _claveFormulario,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Acceso del entrenador',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Ingresá tu contraseña para continuar',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 35),
                        TextFormField(
                          focusNode: _focoClave,
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.key,
                              color: Colors.black87,
                            ),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.85),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.black54),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.black, width: 2),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.black,
                            letterSpacing: 2,
                          ),
                          cursorColor: Colors.black,
                          obscureText: true,
                          initialValue: _contrasena,
                          validator: blocAutenticacion.validarConstrasena,
                          onSaved: (newValue) {
                            _contrasena = newValue!;
                          },
                        ),
                        SizedBox(height: 30),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 15,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            if (_claveFormulario.currentState?.validate() ?? false) {
                              _claveFormulario.currentState?.save();
                              blocAutenticacion.add(GuardarAutenticacion(Autenticacion(_contrasena)));
                            }
                          },
                          child: Text(
                            'Ingresar',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}