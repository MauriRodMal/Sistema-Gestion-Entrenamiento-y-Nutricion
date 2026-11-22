import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/modelo/modelo.dart';
import 'package:obligatorio_flutter_2025/widgets/fondo_seccion.dart';

class PaginaAltaModificarEjercicio extends StatefulWidget {

  final Ejercicio? ejercicio;

  const PaginaAltaModificarEjercicio({super.key, this.ejercicio});

  @override
  State<PaginaAltaModificarEjercicio> createState() => _PaginaAltaModificarEjercicioState();
}

class _PaginaAltaModificarEjercicioState extends State<PaginaAltaModificarEjercicio> {

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  List<File> _imagenes = [];
  List<String> _rutasImagenes = [];

  String _nombre = '';
  String _descripcion = '';

  @override
  void initState() {
    super.initState();

    if (widget.ejercicio != null) {
      _rutasImagenes = List.from(widget.ejercicio!.rutasImagenes);
      _imagenes = _rutasImagenes.map((r) => File(r)).toList();
    }
  }

  Future<void> _seleccionarImagen(ImageSource source) async {

    final XFile? imagen = await _picker.pickImage(source: source);

    if (imagen != null) {
      await _copiarImagen(imagen);
    }
  }

  Future<void> _copiarImagen(XFile imagenOriginal) async {

    final directorio = await getApplicationDocumentsDirectory();

    final carpetaImagenes = Directory('${directorio.path}/imagenes_ejercicios');

    if (!await carpetaImagenes.exists()) {
      await carpetaImagenes.create(recursive: true);
    }

    final nombreArchivo = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(imagenOriginal.path)}';

    final nuevaRuta = p.join(carpetaImagenes.path, nombreArchivo);

    final imagenCopiada = await File(imagenOriginal.path).copy(nuevaRuta);

    if (!mounted) return;

    setState(() {
      _imagenes.add(imagenCopiada);
      _rutasImagenes.add(imagenCopiada.path);
    });
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final ejercicio = Ejercicio(
      id: widget.ejercicio?.id,
      nombre: _nombre,
      descripcion: _descripcion,
      rutasImagenes: _rutasImagenes,
    );

    if (widget.ejercicio == null) {
      context.read<BlocEjercicios>().add(AgregarEjercicio(ejercicio));
    } else {
      context.read<BlocEjercicios>().add(ModificarEjercicio(ejercicio));
    }

    Navigator.pop(context);
  }

  Widget _panel({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(18),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }

  InputDecoration _decoracionCampo(String etiqueta, IconData icono) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: TextStyle(color: Colors.black87),
      prefixIcon: Icon(icono, color: Colors.black87),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.86),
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

  Widget _botonImagen({
    required String texto,
    required IconData icono,
    required VoidCallback onPressed,
  }) {
    return Expanded(
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withValues(alpha: 0.90),
          foregroundColor: Colors.black87,
          elevation: 1,
          padding: EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(icono),
        label: Text(texto),
        onPressed: onPressed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final bloc = context.read<BlocEjercicios>();
    final esModificacion = widget.ejercicio != null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          esModificacion ? "Modificar ejercicio" : "Agregar ejercicio",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.black87),
      ),
      body: FondoSeccion(
        imagen: "assets/images/fondo_rutinas.jpg",
        opacidad: 0.35,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.of(context).padding.top + kToolbarHeight + 16,
            16,
            30,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                _panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        esModificacion ? "Modificar ejercicio" : "Nuevo ejercicio",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Ingresá los datos del ejercicio y agregá imágenes de referencia para identificarlo fácilmente.",
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 18),

                _panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Imágenes del ejercicio",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Podés seleccionar imágenes desde tu galería o tomar una fotografía.",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 16),

                      if (_imagenes.isNotEmpty) ...[
                        SizedBox(
                          height: 125,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: _imagenes.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: EdgeInsets.only(right: 10),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        _imagenes[index],
                                        width: 125,
                                        height: 125,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            width: 125,
                                            height: 125,
                                            color: Colors.black12,
                                            child: Icon(
                                              Icons.image_not_supported_outlined,
                                              size: 35,
                                              color: Colors.black54,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                    Positioned(
                                      top: 5,
                                      right: 5,
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            _imagenes.removeAt(index);
                                            _rutasImagenes.removeAt(index);
                                          });
                                        },
                                        child: Container(
                                          padding: EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.95),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: Colors.red.shade700,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ] else ...[
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 22),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.black26),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 38,
                                color: Colors.black54,
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Todavía no hay imágenes agregadas",
                                style: TextStyle(color: Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      ],

                      SizedBox(height: 16),

                      Row(
                        children: [
                          _botonImagen(
                            texto: "Galería",
                            icono: Icons.photo_outlined,
                            onPressed: () => _seleccionarImagen(ImageSource.gallery),
                          ),
                          SizedBox(width: 10),
                          _botonImagen(
                            texto: "Cámara",
                            icono: Icons.camera_alt_outlined,
                            onPressed: () => _seleccionarImagen(ImageSource.camera),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 18),

                _panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Datos del ejercicio",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 16),

                      TextFormField(
                        initialValue: widget.ejercicio?.nombre,
                        decoration: _decoracionCampo("Nombre", Icons.fitness_center),
                        validator: bloc.validarNombre,
                        onSaved: (value) => _nombre = value!.trim(),
                      ),

                      SizedBox(height: 18),

                      TextFormField(
                        initialValue: widget.ejercicio?.descripcion,
                        decoration: _decoracionCampo("Descripción", Icons.description_outlined),
                        maxLines: 4,
                        validator: bloc.validarDescripcion,
                        onSaved: (value) => _descripcion = value!.trim(),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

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
                    icon: Icon(esModificacion ? Icons.edit : Icons.save),
                    label: Text(
                      esModificacion ? "Modificar ejercicio" : "Guardar ejercicio",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: _guardar,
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