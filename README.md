# FridgeRecipes

Aplicación móvil desarrollada con Flutter que permite consultar recetas de cocina a partir de los ingredientes disponibles. Su objetivo es ayudar a los usuarios a encontrar ideas para preparar alimentos sin tener que buscar recetas manualmente.

## 1. Descripción del proyecto

**FridgeRecipes** es una aplicación que permite seleccionar ingredientes y obtener sugerencias de recetas que pueden prepararse con ellos.

La aplicación muestra información de las recetas, como su nombre, descripción, ingredientes necesarios y pasos de preparación. También cuenta con una sección de favoritos para guardar recetas de interés en el dispositivo.

El proyecto está desarrollado con Flutter y utiliza la API de Spoonacular para obtener información sobre las recetas.

## 2. Justificación del proyecto

La idea de desarrollar FridgeRecipes surgió de una situación cotidiana: muchas veces tenemos diferentes ingredientes disponibles en el refrigerador, pero no sabemos qué preparar con ellos.

Se eligió esta propuesta porque permite aplicar conocimientos de desarrollo de aplicaciones móviles y ofrecer una herramienta práctica para resolver una necesidad común.

A diferencia de una aplicación tradicional de recetas, FridgeRecipes se enfoca en que el usuario pueda partir de los ingredientes que ya tiene disponibles para encontrar opciones de preparación.

## 3. Requisitos y prerrequisitos

Para desarrollar y ejecutar el proyecto se necesitan las siguientes herramientas:

- **Flutter SDK:** framework utilizado para desarrollar la aplicación.
- **Dart SDK:** lenguaje de programación utilizado por Flutter.
- **Visual Studio Code:** editor de código recomendado.
- **Android Studio:** necesario para configurar el SDK de Android y utilizar un emulador.
- **Git:** herramienta para administrar el control de versiones.
- **Conexión a Internet:** necesaria para consultar la API de Spoonacular y descargar inicialmente el modelo de traducción.

También se requiere una API Key de Spoonacular para acceder a la información de las recetas.

### Plataformas

- Android: plataforma principal de ejecución.
- Windows: permite ejecutar la aplicación como aplicación de escritorio.

La traducción mediante Google ML Kit está habilitada para Android.

## 4. Instalación y configuración

### 4.1. Descargar el proyecto

Clonar el repositorio:

```bash
git clone URL_DEL_REPOSITORIO
```

Entrar a la carpeta:

```bash
cd fridgerecipes
```

### 4.2. Instalar dependencias

Ejecutar el siguiente comando:

```bash
flutter pub get
```

Este comando descarga los paquetes necesarios para ejecutar el proyecto.

### 4.3. Configurar la API Key

La aplicación utiliza Spoonacular para consultar recetas.

Se necesita obtener una API Key desde:

https://spoonacular.com/food-api

La clave se proporciona mediante una variable de compilación, sin escribirla directamente en el código fuente.

En Windows, desde PowerShell:

```powershell
flutter run --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

En Android, con un dispositivo conectado o un emulador iniciado, se utiliza el mismo comando:

```bash
flutter run --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

**Importante:** sustituir `TU_API_KEY` por la clave obtenida. No publicar claves personales en el repositorio.

## 5. ¿Cómo funciona la aplicación?

El funcionamiento general de FridgeRecipes es el siguiente:

1. El usuario abre la aplicación y visualiza la pantalla de bienvenida.
2. Accede a la pantalla principal.
3. Selecciona los ingredientes que tiene disponibles.
4. La aplicación envía una consulta a Spoonacular.
5. Se muestran las recetas que coinciden con los ingredientes seleccionados.
6. El usuario puede seleccionar una receta para consultar sus detalles.
7. Puede guardar recetas en la sección de favoritos.
8. Las recetas favoritas se almacenan localmente en el dispositivo.

### Traducción de contenido

La aplicación utiliza Google ML Kit para traducir determinados textos de las recetas del inglés al español directamente en el dispositivo Android.

El modelo de idioma se descarga durante el primer uso y posteriormente puede utilizarse sin conexión a Internet.

## 6. Stack tecnológico

| Tecnología | Función |
|---|---|
| Flutter | Desarrollo de la interfaz multiplataforma |
| Dart | Lenguaje de programación |
| Spoonacular API | Consulta de recetas e información culinaria |
| Google ML Kit | Traducción de textos al español |
| SQLite | Almacenamiento local de recetas favoritas |
| sqflite | Conexión con la base de datos SQLite |
| Visual Studio Code | Entorno de desarrollo |
| Android Studio | Herramientas para Android |

### Principales dependencias

- `http`: solicitudes HTTP a la API.
- `sqflite`: administración de la base de datos local.
- `sqflite_common_ffi`: soporte de SQLite para escritorio.
- `path`: administración de rutas de archivos.
- `path_provider`: acceso a directorios del dispositivo.
- `google_mlkit_translation`: traducción mediante modelos de idioma.
- `sensors_plus`: acceso a sensores del dispositivo.
- `bcrypt`: funciones de hash para contraseñas.

## 7. Estructura del proyecto

La estructura general del proyecto es la siguiente:

```text
fridgerecipes/
│
├── android/
├── assets/
│   ├── images/
│   └── recetas_inicial.json
│
├── lib/
│   ├── main.dart
│   ├── favoritos.dart
│   ├── detalle_receta.dart
│   │
│   ├── services/
│   │   ├── spoonacular_services.dart
│   │   └── translation_service.dart
│   │
│   └── database/
│       └── database_helper.dart
│
├── pubspec.yaml
└── README.md
```

**Descripción de los archivos principales:**

- `main.dart`: contiene la pantalla principal y la selección de ingredientes.
- `favoritos.dart`: muestra las recetas guardadas.
- `detalle_receta.dart`: presenta la información detallada de una receta.
- `spoonacular_services.dart`: administra las solicitudes a Spoonacular.
- `translation_service.dart`: administra la traducción de textos.
- `database_helper.dart`: administra la base de datos local.
- `pubspec.yaml`: contiene las dependencias y configuración de recursos del proyecto.

## 8. ¿Cómo desarrollar la aplicación?

Para continuar desarrollando FridgeRecipes se recomienda:

1. Abrir el proyecto en Visual Studio Code.
2. Verificar que Flutter esté correctamente instalado:

```bash
flutter doctor
```

3. Instalar las dependencias:

```bash
flutter pub get
```

4. Conectar un dispositivo Android con la depuración USB habilitada o iniciar un emulador.
5. Ejecutar la aplicación:

```bash
flutter run --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

6. Modificar los archivos correspondientes dentro de la carpeta `lib/`.
7. Utilizar Hot Reload para visualizar los cambios durante el desarrollo.

## 9. ¿Cómo compilar la aplicación?

### Generar APK para Android

Para generar una versión instalable de Android:

```bash
flutter build apk --release --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

El archivo APK se encontrará en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Ejecutar en Windows

Para ejecutar la aplicación en Windows:

```bash
flutter run -d windows --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

### Generar versión para Windows

Para compilar la aplicación de escritorio:

```bash
flutter build windows --release --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

Los archivos generados estarán dentro de:

```text
build/windows/x64/runner/Release/
```

Para compilar para Windows se requiere tener instalado Visual Studio con la carga de trabajo **Desarrollo para el escritorio con C++**.

## 10. Consideraciones

- Spoonacular utiliza una cuota de puntos para las consultas a su API. El número de solicitudes disponibles depende del plan de la cuenta.
- La traducción mediante Google ML Kit está habilitada para Android.
- Las recetas favoritas se almacenan en una base de datos local.
- La primera traducción requiere descargar el modelo de idioma, por lo que se necesita conexión a Internet.
- La disponibilidad de recetas depende de la información proporcionada por Spoonacular.

## 11. Autoría

Proyecto académico desarrollado como parte de la carrera de Ingeniería en Tecnologías de la Información.

**Nombre del proyecto:** FridgeRecipes  
**Tecnología principal:** Flutter  
**Lenguaje:** Dart