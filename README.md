# Spartacus: Gods of the Arena — Android

Proyecto de reconstrucción para Android con Godot 4. Objetivo: máxima fidelidad basada en evidencia verificable.

## Estado actual
Este repositorio contiene un prototipo inicial de gestión del Ludus y una canalización de compilación Android. **No es todavía una réplica fiel ni contiene el cliente SWF original, sprites, música, efectos o animaciones originales.** Los recursos originales, referencias y recreaciones deben mantenerse separados.

## Abrir en Godot
Abrir `project.godot` con Godot 4.x (horizontal 1280×720) y ejecutar la escena principal.

## Pantalla de arena reconstruida
La escena principal abre en el Ludus; el botón ARENAS lleva a la pantalla de combate previo inspirada en la captura «POMPEII DIVISION 4»: cabecera de la casa (avatar, Ludus Rating, nivel, denarios e influencia), dos gladiadores con SPEED/BRAWN/HEALTH, bolsa «MATCHUP PURSE», botones FIGHT y FIND THE FIGHT, y botón de vuelta al Ludus. El arte nuevo está en `recursos/imagenes/reconstruidos/` (clasificación `RECONSTRUIDO`) y los valores de la captura en `game/data/fight_screen_reference_2011.json`. Las fórmulas de combate, la bolsa y el avance de división son reconstrucción provisional, no datos originales.

## Compilación Android
El workflow `Android APK` compila un APK de depuración y lo publica como artefacto de GitHub Actions. Ver `docs/ANDROID_BUILD.md`.

## Evidencia
Ver `docs/ESTADO_DE_EVIDENCIA.md` y `PRESERVATION_SOURCE/00_DOCUMENTACION/README_PRINCIPAL.md`. No clasificar como original ningún recurso que no tenga procedencia e integridad verificables.

## Recursos e inventario

- Carpeta central: `recursos/` (imágenes, vídeos, audio, texturas, modelos, referencias, reconstruidos y placeholders).
- Índice de archivos: `INDEX_ARCHIVOS.csv`.
- Regenerar el índice y sus SHA-256: `python3 tools/generate_file_index.py`.
- La CI vuelve a generar el índice y lo incluye con el artefacto de Android.
- Blender genera 12 armas y 10 escudos reconstruidos desde el catálogo histórico; los GLB/PNG se incluyen en el APK y en el artefacto CI. Ejecutar `blender --background --python tools/blender/generate_equipment.py` para regenerarlos.
- La pestaña **ARSENAL** permite previsualizar, comprar y equipar armas; sus usos se consumen en combate. Los modelos son reconstrucciones, no assets originales extraídos.
- Investigación de scripts, arte, modelos y música: `docs/INVESTIGACION_SCRIPTS_MODELOS_AUDIO.md`. El audio original está pendiente de recuperación.

## Auditoría de interfaz

La metodología y los hallazgos iniciales están en `docs/AUDITORIA_VISUAL.md`. Para capturar la pantalla real del APK en un Android conectado por ADB:

```bash
bash tools/capture_android_ui.sh
```

Para comparar una referencia local con la captura:

```bash
python3 -m pip install Pillow
python3 tools/compare_screenshots.py ruta/referencia.png artifacts/visual/current/apk-screen.png
```

El comparador genera una superposición al 50 %, una imagen de diferencias y métricas básicas. La comparación pixel a pixel requiere misma pantalla, versión, orientación, resolución y escala. Las capturas de terceros se mantienen como referencias externas y no se integran al APK sin verificar permisos.
