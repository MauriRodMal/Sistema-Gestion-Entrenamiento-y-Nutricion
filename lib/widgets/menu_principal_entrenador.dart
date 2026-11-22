
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/bloc_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/estados_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/eventos_autenticacion.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/cambiar_password.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/ejercicio/pagina_ejercicio.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/indicaciones/pagina_indicaciones_comida.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/indicaciones/pagina_indicaciones_rutina.dart';
import 'package:obligatorio_flutter_2025/paginas/entrenador/pagina_inicio_entrenador.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class MenuPrincipalEntrenador extends StatelessWidget {
  const MenuPrincipalEntrenador({super.key});

  Widget _opcionMenu({
    required IconData icono,
    required String titulo,
    required VoidCallback onTap,
    Color? colorIcono,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icono,
            color: colorIcono ?? Colors.black87,
          ),
        ),
        title: Text(
          titulo,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        trailing: Icon(Icons.chevron_right, color: Colors.black54),
        onTap: onTap,
      ),
    );
  }

  Widget _separador() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Divider(
        color: Colors.black26,
        thickness: 1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: FondoSeccion(
        imagen: "assets/images/fondo_principal.jpg",
        opacidad: 0.35,
        child: BlocBuilder<BlocAutenticacion, EstadoAutenticacion>(
          builder: (context, estadoAuth) {
            final estaLogueado = estadoAuth is ExitoAutenticacion;

            return ListView(
              padding: EdgeInsets.fromLTRB(12, 12, 12, 20),
              children: [
                Container(
                  height: 145,
                  padding: EdgeInsets.all(18),
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.fitness_center,
                          size: 27,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Menú Entrenador",
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        estaLogueado
                            ? "Administración del entrenamiento"
                            : "Acceso al área de entrenador",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                if (!estaLogueado)
                  _opcionMenu(
                    icono: Icons.login,
                    titulo: "Ingresar como entrenador",
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed("/login");
                    },
                  ),

                if (estaLogueado) ...[
                  _opcionMenu(
                    icono: Icons.home_outlined,
                    titulo: "Lista de Indicaciones",
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => PaginaInicioEntrenador(),
                        ),
                      );
                    },
                  ),

                  _separador(),

                  _opcionMenu(
                    icono: Icons.fitness_center,
                    titulo: "Ejercicios",
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PaginaListaEjercicios(),
                        ),
                      );
                    },
                  ),

                  _opcionMenu(
                    icono: Icons.add_circle_outline,
                    titulo: "Nueva indicación de rutina",
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PaginaIndicacionRutina(),
                        ),
                      );
                    },
                  ),

                  _opcionMenu(
                    icono: Icons.restaurant_menu,
                    titulo: "Nueva indicación de comida",
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PaginaIndicacionComida(),
                        ),
                      );
                    },
                  ),

                  _separador(),

                  _opcionMenu(
                    icono: Icons.lock_outline,
                    titulo: "Cambiar contraseña",
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PaginaCambiarContrasena(),
                        ),
                      );
                    },
                  ),

                  _opcionMenu(
                    icono: Icons.logout,
                    titulo: "Cerrar sesión",
                    colorIcono: Colors.red.shade700,
                    onTap: () {
                      final blocIndicaciones = context.read<BlocIndicaciones>();
                      final navigator = Navigator.of(context);

                      final hoy = DateTime.now();
                      final fechaHoy = DateTime(hoy.year, hoy.month, hoy.day);

                      context.read<BlocAutenticacion>().add(OlvidarAutenticacion());

                      navigator.pop();

                      navigator.pushNamedAndRemoveUntil(
                        '/',
                        (route) => false,
                      );

                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        blocIndicaciones.add(EstablecerFecha(fechaHoy));
                        blocIndicaciones.add(ListarIndicacionesXFecha());
                      });
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}