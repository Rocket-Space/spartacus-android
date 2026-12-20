# Compilación Android

El workflow `.github/workflows/android-apk.yml` compila un APK debug para ARM64 usando Godot CI.

- Disparadores: push a `main` y ejecución manual.
- Artefacto: `Spartacus-Android-debug`.
- Identificador: `org.rocketspace.spartacus`.
- Arquitectura: ARM64.
- Min SDK configurado: 23.

El APK es un prototipo de interfaz y gestión. No contiene recursos originales ni equivale a una reconstrucción completa. La primera compilación debe validarse en GitHub Actions y después instalarse en un dispositivo Android real.
