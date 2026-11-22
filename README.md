# Sistema de Gestión de Entrenamiento y Nutrición

![Portada del proyecto](images/Portada.PNG)

Aplicación móvil orientada a la gestión de rutinas de entrenamiento y planes de alimentación, permitiendo organizar las actividades diarias y facilitar el seguimiento de las indicaciones asignadas por un personal trainer.

## Descripción

El Sistema de Gestión de Entrenamiento y Nutrición es una aplicación desarrollada con Dart y Flutter, diseñada para que un personal trainer pueda administrar ejercicios, organizar rutinas de entrenamiento y registrar las comidas correspondientes a cada día.

La aplicación cuenta con dos modalidades de acceso: una destinada a los clientes, donde pueden consultar sus rutinas y comidas según la fecha seleccionada, y otra para el personal trainer, que permite administrar los ejercicios y las indicaciones, además de gestionar la autenticación.

La información se almacena localmente mediante SQLite, mientras que los datos de autenticación se gestionan utilizando SharedPreferences.

## Funcionalidades principales

- **Consulta de rutinas:** visualización de los ejercicios asignados para cada día.
- **Consulta de comidas:** acceso a las comidas programadas, con sus horarios y descripciones.
- **Selección de fechas:** navegación mediante calendario para consultar las indicaciones de diferentes días.
- **Autenticación del personal trainer:** acceso mediante contraseña.
- **Gestión de ejercicios:** alta, consulta, modificación y eliminación de ejercicios, incluyendo sus descripciones e imágenes.
- **Gestión de rutinas:** creación y modificación de rutinas con múltiples ejercicios y sus respectivas repeticiones.
- **Gestión de comidas:** registro, consulta, modificación y eliminación de comidas.
- **Administración de indicaciones:** visualización general, consulta de detalles y filtros por tipo de indicación.
- **Cambio de contraseña:** actualización de los datos de acceso del personal trainer.
- **Cierre de sesión:** retorno a la pantalla inicial de la aplicación.

## Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| Dart | Lenguaje de programación |
| Flutter | Framework para el desarrollo de la aplicación móvil |
| BLoC | Gestión de estados y eventos de la aplicación |
| SQLite | Base de datos local |
| sqflite | Acceso y operaciones sobre la base de datos SQLite |
| SharedPreferences | Almacenamiento de información de autenticación |
| image_picker | Selección y captura de imágenes mediante cámara y galería |
| intl | Formateo y manejo de fechas y horarios |

## Arquitectura y organización

La solución está organizada en componentes que separan las responsabilidades de la aplicación:

1. **Páginas:** contienen las pantallas y formularios con los que interactúa el usuario.
2. **Modelos:** representan las entidades y estructuras de datos del sistema.
3. **BLoC:** administra los eventos, estados y la comunicación entre la interfaz y la lógica de la aplicación.
4. **DAO:** centraliza las operaciones de acceso, consulta, modificación y eliminación de datos.
5. **Widgets:** agrupa los componentes reutilizables de la interfaz.

Esta organización permite mantener una separación de responsabilidades, facilitar el mantenimiento del código y organizar la gestión de los datos y la interacción con el usuario.

## Modelado y diseño

A continuación se incluyen los diagramas elaborados para representar el dominio del sistema, las relaciones entre sus entidades y la estructura general de las clases implementadas.

### Modelo conceptual

Representa las principales entidades del sistema, sus atributos, relaciones y restricciones expresadas en lenguaje natural.

![Modelo conceptual](images/MC.jpg)

### Modelo entidad-relación (MER)

Representa las entidades, sus atributos, claves y relaciones, incluyendo las cardinalidades y restricciones no estructurales.

![Modelo entidad-relación](images/MER.jpg)

### Diagrama de clases

Representa la estructura general de la solución implementada, incluyendo las principales clases de la interfaz, la gestión de estados y eventos, el acceso a datos y los modelos del sistema.

![Diagrama de clases](images/DiagramaDeClases.jpg)

### Documentación

Se incluye el documento con el desarrollo de los modelos, el pasaje a tablas y el diagrama de clases de toda la solución.

[Consultar documentación del proyecto (PDF)](Documentacion.pdf)

## Ejecución local

### Requisitos previos

- Flutter SDK.
- Dart SDK (incluido con Flutter).
- Android Studio y Android SDK.
- Dispositivo Android o emulador configurado.

### Pasos

1. Clonar o descargar el repositorio desde GitHub.
2. Abrir una terminal en la carpeta raíz del proyecto.
3. Obtener las dependencias mediante:

   ```bash
   flutter pub get
   ```

4. Ejecutar la aplicación con:

   ```bash
   flutter run
   ```

## Autor

**Mauricio Rodriguez**

GitHub: [@MauriRodMal](https://github.com/MauriRodMal)

Repositorio: [Sistema-Gestion-Entrenamiento-y-Nutricion](https://github.com/MauriRodMal/Sistema-Gestion-Entrenamiento-y-Nutricion)
