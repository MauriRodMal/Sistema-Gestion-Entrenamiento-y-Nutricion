import 'package:obligatorio_flutter_2025/modelo/indicaciones.dart';

class IndicacionesComidas extends Indicaciones{
  
  DateTime horaDeIngesta;
  String descripcion;

  IndicacionesComidas({super.id, required super.fecha, required this.horaDeIngesta, required this.descripcion}) : super(tipo: "comida");

  factory IndicacionesComidas.fromMap(Map<String, Object?> mapa) {
    return IndicacionesComidas(
      id: mapa["id"] as int?,
      fecha: DateTime.parse(mapa["fecha"] as String), 
      horaDeIngesta: DateTime.parse(mapa["horaDeIngesta"] as String), 
      descripcion: mapa["descripcion"] as String, 
    );
  }

  Map<String , Object?> toMap() {
    return {
      "id": id,
      "fecha": fecha.toIso8601String(),
      "tipo": tipo,
      "horaDeIngesta": horaDeIngesta.toIso8601String(),
      "descripcion": descripcion,
    };
  }
}