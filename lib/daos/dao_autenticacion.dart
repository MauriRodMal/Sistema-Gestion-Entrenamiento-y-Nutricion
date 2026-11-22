import 'package:shared_preferences/shared_preferences.dart';

class DAOAutenticacion {


 static final DAOAutenticacion _instancia = DAOAutenticacion._inicializar();

  DAOAutenticacion._inicializar();

  factory DAOAutenticacion() => _instancia;

  static const String CLAVE_ENTRENADOR_INICIAL = "1234";

  Future<String?> obtenerContrasena() async {

    SharedPreferences prefs = await SharedPreferences.getInstance();

    return prefs.getString('contrasena');
  }

  Future<void> guardarAutenticacion(String contrasena) async {

    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setString('contrasena', contrasena);
  }

  Future<bool> validarLogin(String contrasena) async {

    String? claveGuardada = await obtenerContrasena();

    if (claveGuardada == null) {
      return contrasena == CLAVE_ENTRENADOR_INICIAL;
    }

    return contrasena == claveGuardada;
  }
}