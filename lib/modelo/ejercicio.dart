class Ejercicio {
  
  int? id;
  String nombre;
  String descripcion;
  List<String> rutasImagenes;

  Ejercicio({this.id, required this.nombre, required this.descripcion, List<String>? rutasImagenes}) : rutasImagenes = rutasImagenes ?? [];

  factory Ejercicio.fromMap(Map<String, Object?> mapa) {
    
    final rutas = mapa['rutaImagen'] as String?;

    return Ejercicio(
      id: mapa['id'] as int?,
      nombre: mapa['nombre'] as String,
      descripcion: mapa['descripcion'] as String,
      rutasImagenes: rutas == null || rutas.isEmpty ? [] : rutas.split(';'),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'rutaImagen': rutasImagenes.join(';'),
    };
  }
}