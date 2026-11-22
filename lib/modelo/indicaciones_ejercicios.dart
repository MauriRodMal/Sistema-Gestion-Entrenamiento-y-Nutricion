import 'package:obligatorio_flutter_2025/modelo/indicaciones.dart';

class IndicacionesEjercicios extends Indicaciones{

  IndicacionesEjercicios({super.id, required super.fecha}) : super(tipo: "rutina");

  factory IndicacionesEjercicios.fromMap(Map<String, Object?> mapa) {
    return IndicacionesEjercicios(
      id: mapa["id"] as int?,
      fecha: DateTime.parse(mapa["fecha"] as String), 
    );
  }

  Map<String , Object?> toMap() {
    return {
      "id": id,
      "fecha": fecha.toIso8601String(),
      "tipo": tipo,
    };
  }
}