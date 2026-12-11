# FridgeRecipes

## 1. Descripción del proyecto

FridgeRecipes es una aplicación multiplataforma desarrollada con Flutter y Dart, cuyo propósito es ayudar a los usuarios a encontrar recetas de cocina a partir de los ingredientes que tienen disponibles.

La aplicación permite seleccionar ingredientes, consultar recetas relacionadas, visualizar información detallada sobre su preparación y guardar recetas favoritas en el dispositivo.

## 2. Justificación

En ocasiones, las personas cuentan con diferentes ingredientes en su refrigerador, pero no saben qué platillos pueden preparar con ellos. Esto puede ocasionar que no aprovechen adecuadamente los alimentos disponibles.

FridgeRecipes surge como una alternativa para facilitar la búsqueda de recetas, ofreciendo una herramienta que permite descubrir opciones de preparación de acuerdo con los ingredientes seleccionados.

## 3. Requisitos y prerrequisitos

Para ejecutar y desarrollar el proyecto se necesitan las siguientes herramientas:

- Flutter SDK 3.47.6 o compatible.
- Dart SDK.
- Visual Studio Code o Android Studio.
- Android SDK para la compilación de Android.
- Git para administrar el código fuente.
- Conexión a Internet para consultar recetas.
- Una API Key de Spoonacular.

Para desarrollar y compilar la versión de iOS se requiere un entorno macOS con las herramientas de desarrollo correspondientes.

## 4. Instalación y configuración

### 4.1. Clonar el repositorio

Ejecutar el siguiente comando:

```bash
git clone https://github.com/Dannn2220/fridgerecipes.git
```

Ingresar a la carpeta del proyecto:

```bash
cd fridgerecipes
```

### 4.2. Instalar dependencias

Ejecutar:

```bash
flutter pub get
```

Este comando descarga las dependencias necesarias definidas en `pubspec.yaml`.

### 4.3. Configurar Spoonacular API

FridgeRecipes utiliza Spoonacular API para consultar información de recetas.

Es necesario contar con una API Key, que puede obtenerse en:

https://spoonacular.com/food-api

La clave se proporciona mediante una variable de compilación:

```bash
flutter run --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

No se debe publicar la clave personal dentro del repositorio.

## 5. Funcionamiento

El funcionamiento general de FridgeRecipes es el siguiente:

1. El usuario abre la aplicación.
2. Accede a la pantalla principal.
3. Selecciona los ingredientes que tiene disponibles.
4. La aplicación realiza una consulta a Spoonacular API.
5. Se muestran las recetas relacionadas con los ingredientes seleccionados.
6. El usuario puede seleccionar una receta para consultar sus detalles, ingredientes y preparación.
7. Puede guardar recetas en la sección de Favoritos.
8. Las recetas favoritas se almacenan localmente mediante SQLite.

La aplicación también cuenta con una pantalla de bienvenida (Splash Screen) y una sección para consultar y administrar las recetas favoritas.

### Traducción de recetas

Se utiliza Google ML Kit para traducir determinados textos de las recetas del inglés al español en dispositivos Android.

La traducción utiliza un modelo descargable en el dispositivo, por lo que no requiere una API de traducción de pago.

## 6. Stack tecnológico

| Tecnología | Utilización |
|---|---|
| Flutter | Framework para desarrollar la aplicación multiplataforma. |
| Dart | Lenguaje de programación. |
| Spoonacular API | Consulta de recetas e información relacionada. |
| Google ML Kit | Traducción de textos en Android. |
| SQLite | Almacenamiento local de recetas favoritas. |
| sqflite | Conexión y administración de la base de datos SQLite. |
| sqflite_common_ffi | Compatibilidad de SQLite con escritorio. |
| HTTP | Realización de solicitudes a servicios web. |
| Sensors Plus | Acceso a los sensores del dispositivo. |
| BCrypt | Funciones de hash. |
| Git y GitHub | Control de versiones y alojamiento del código fuente. |
| GitHub Actions | Automatización de compilaciones y publicaciones. |
| Visual Studio Code | Entorno de desarrollo. |
| Android Studio | Herramientas para desarrollo Android. |

## 7. Estructura del proyecto

La estructura general del repositorio es la siguiente:

```text
fridgerecipes/
│
├── .github/
│   └── workflows/
│       └── release.yml
│
├── android/
├── ios/
├── assets/
│   ├── images/
│   └── recetas_inicial.json
│
├── lib/
│   ├── main.dart
│   ├── favoritos.dart
│   ├── detalle_receta.dart
│   └── services/
│       ├── spoonacular_services.dart
│       └── translation_service.dart
│
├── test/
├── pubspec.yaml
└── README.md
```

## 8. Desarrollo y ejecución

Para trabajar con el proyecto localmente:

**1.** Verificar que Flutter esté instalado correctamente:

```bash
flutter doctor
```

**2.** Instalar las dependencias:

```bash
flutter pub get
```

**3.** Conectar un dispositivo Android o iniciar un emulador.

**4.** Ejecutar la aplicación proporcionando la API Key:

```bash
flutter run --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

Para realizar cambios en el proyecto, se recomienda utilizar Git para registrar y subir las modificaciones al repositorio.

## 9. Compilación

### 9.1. Compilación para Android

Para generar el APK de producción se utiliza:

```bash
flutter build apk --release --dart-define=SPOONACULAR_API_KEY=TU_API_KEY
```

El archivo generado se encuentra en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### 9.2. Compilación para iOS

La compilación de iOS se realiza mediante GitHub Actions utilizando un entorno macOS.

Se utiliza el siguiente comando:

```bash
flutter build ios --release --no-codesign
```

El proyecto empaqueta la aplicación generada en un archivo IPA sin firma.

**Nota:** El IPA sin firma no puede instalarse directamente en un iPhone. Para su instalación y distribución se requiere un proceso de firma con certificados de Apple.

### 9.3. Automatización mediante GitHub Actions

El repositorio incluye un workflow ubicado en:

```text
.github/workflows/release.yml
```

Este workflow se ejecuta automáticamente cuando se realiza un `push` a la rama `main`. También puede iniciarse manualmente desde la sección Actions de GitHub.

El proceso automatizado realiza las siguientes actividades:

1. Descarga el código fuente del repositorio.
2. Configura las herramientas necesarias para compilar.
3. Genera el APK para Android.
4. Genera y empaqueta el IPA para iOS.
5. Crea automáticamente un GitHub Release.
6. Adjunta los archivos de instalación al Release.

La API Key de Spoonacular se proporciona mediante un secreto de GitHub llamado `SPOONACULAR_API_KEY`, evitando escribir la clave directamente en el workflow.

### 9.4. Descargar la última versión

Los archivos APK e IPA generados por el workflow se encuentran disponibles en la sección de Releases del repositorio.

**[Descargar la última versión de FridgeRecipes](https://github.com/Dannn2220/fridgerecipes/releases/latest)**

## Repositorio

https://github.com/Dannn2220/fridgerecipes

## Autoría

Proyecto académico desarrollado como parte de la carrera de Ingeniería en Tecnologías de la Información.

**Nombre del proyecto:** FridgeRecipes  
**Framework:** Flutter  
**Lenguaje de programación:** Dart
