**Delfruto SRL — Aplicación móvil (Flutter)**

Aplicación móvil desarrollada con Flutter para gestionar entregas y rutas, incluyendo registro de entregas, visualización en mapa y historial local.

---

**Características principales**

- **Registro e inicio de sesión** (pantalla de login).
- **Gestión de entregas:** formulario de entregas, almacenamiento local (SQLite) y listado de historial.
- **Mapas y geolocalización:** obtiene ubicación del dispositivo y muestra rutas con Google Maps.
- **Persistencia local:** base de datos SQLite para entregas y datos offline.

---

**Tecnologías y dependencias clave**

- **Flutter / Dart** (SDK: >= 3.8.0 según `pubspec.yaml`).
- **SQLite** via `sqflite` para persistencia local.
- **Geolocalización**: `geolocator`, `geocoding`.
- **Mapas**: `google_maps_flutter`, `flutter_polyline_points` para rutas.
- **Internacionalización**: `intl`.

Los paquetes definidos en `pubspec.yaml` incluyen: `sqflite`, `path`, `geolocator`, `geocoding`, `google_maps_flutter`, `flutter_polyline_points`, `intl`, `cupertino_icons`.

---

**Requisitos**

- Flutter SDK instalado (versión compatible con Dart >= 3.8.0).
- Android Studio / SDK o Xcode (según plataforma objetivo).
- Clave de API de Google Maps (para funcionalidades de mapas).

---

**Instalación y ejecución rápida**

1. Clona el repositorio:

```bash
git clone https://github.com/Joaquinmendez2002-maker/Delfundo_srl.git
cd Delfundo_srl
```

2. Instala dependencias:

```bash
flutter pub get
```

3. Ejecuta la app en un emulador o dispositivo conectado:

```bash
flutter run
```

4. Para generar un APK de Android:

```bash
flutter build apk --release
```

> Nota: Para usar Google Maps agrega tu API key en [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml) según la documentación de Google Maps.

---

**Estructura del proyecto (resumen)**

- **`lib/main.dart`**: Punto de entrada principal de la aplicación.
- **Pantallas:** [lib/screens/login_screen.dart](lib/screens/login_screen.dart), [lib/screens/home_screen.dart](lib/screens/home_screen.dart), [lib/screens/map_screen.dart](lib/screens/map_screen.dart), [lib/screens/historial_entregas_screen.dart](lib/screens/historial_entregas_screen.dart), [lib/screens/pantalla_entregas.dart](lib/screens/pantalla_entregas.dart), [lib/screens/splash_screen.dart](lib/screens/splash_screen.dart).
- **Modelos:** [models/entrega.dart](models/entrega.dart).
- **Base de datos:** [database/db_helper.dart](database/db_helper.dart), [database/entrega_db.dart](database/entrega_db.dart).
- **Servicios:** [lib/services/location_service.dart](lib/services/location_service.dart).
- **Widgets reutilizables:** [lib/widgets/entrega_form.dart](lib/widgets/entrega_form.dart).
- **Recursos & utilidades:** [assets/](assets/) (logo, imágenes de login), [lib/utils/colors.dart](lib/utils/colors.dart).

---

**Detalles importantes y recomendaciones**

- La app usa SQLite (`sqflite`) para persistir entregas localmente; revisa `database/db_helper.dart` para la estructura y migraciones.
- Las funciones de mapa requieren la configuración de la API key de Google Maps en Android/iOS.
- Para permisos de ubicación en Android revisa el manifiesto en [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml).

---

**Cómo contribuir**

- Abre un issue con la descripción del problema o mejora.
- Crea una rama con el prefijo `feature/` o `bugfix/` y sube un PR. Incluye capturas y pasos para reproducir si aplica.

---

**Pruebas y comprobaciones**

- Ejecuta `flutter test` para pruebas unitarias si existen.
- Usa `flutter analyze` para analizar el código estático.

---

**Licencia**

Indica aquí la licencia del proyecto (por ejemplo: MIT) o agrega un archivo `LICENSE`.

---



Autor: Joaquin mendez / curso — Aplicaciones Mobiles 
