# Portfolio

Landing page de portafolio hecha con Flutter web.

## Ejecutar

```
flutter pub get
flutter run -d chrome
```

## Compilar

```
flutter build web --release
```

## Publicar en GitHub Pages

1. Sube el proyecto a un repositorio de GitHub, en la rama `main`.
2. En el repositorio entra a Settings, Pages, y en Source elige GitHub Actions.
3. Cada push a `main` analiza, prueba, compila y publica el sitio.

La ruta base y la imagen para compartir se calculan solas a partir del nombre del repositorio.

## Reemplazar contenido

- Textos de interfaz en español e inglés: `lib/core/i18n.dart`
- Datos, enlaces e imágenes de prueba: `lib/core/content.dart`
- Colores y tipografía: `lib/core/theme.dart`
