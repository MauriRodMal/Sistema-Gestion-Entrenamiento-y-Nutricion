import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/bloc_autenticacion.dart';
import 'package:obligatorio_flutter_2025/BloC/autenticacion_BloC/eventos_autenticacion.dart';

import 'package:obligatorio_flutter_2025/BloC/bloc.dart';
import 'package:obligatorio_flutter_2025/rutas.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const Aplicacion());
}

class Aplicacion extends StatelessWidget {

  const Aplicacion({super.key});

  @override
  Widget build(BuildContext context) {
     return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final bloc = BlocIndicaciones();
            bloc.add(EstablecerFecha(DateTime.now()));
            bloc.add(ListarIndicacionesXFecha());
            return bloc;
          },
        ),
        BlocProvider(create: (context) => BlocEjercicios()),
        BlocProvider(
          create: (context) => BlocAutenticacion()..add(ObtenerAutenticacion()),
        ),
      ],
      child: MaterialApp(
         localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: [
        Locale('en'),
        Locale('es'),
      ],
    localeResolutionCallback: (locale, supportedLocales){
      if(locale != null){
        for(var sl in supportedLocales){
          if(sl.languageCode == locale.languageCode){
            return sl;
          }
        }
      }
      return supportedLocales.first;
    },
        debugShowCheckedModeBanner: false,
        title: "Ejercicio",
        routes: Rutas.rutas,
        initialRoute: Rutas.rutaInicial,
      ),
    );
  }

}
