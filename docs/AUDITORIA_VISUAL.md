# Auditoría visual automatizada — Spartacus

## Objetivo

Comparar capturas reales de la aplicación reconstruida con referencias históricas de la misma pantalla y, siempre que sea posible, de la misma versión del juego. La auditoría debe producir evidencia reproducible, no una valoración subjetiva.

## Estado de partida

El prototipo actual construye una pantalla de Ludus estática mediante controles Godot en `game/scripts/main.gd`. Incluye cabecera, recursos, panel del gladiador, roster, arenas y barra social. Usa bloques de color y etiquetas de texto en lugar del arte original. No equivale a la interfaz histórica completa.

El repositorio documenta referencias para Ludus/roster, equipamiento, combate, reclutamiento, arena y entrenamiento en `docs/REFERENCIAS_VISUALES.md`. No todas están descargadas localmente. Las capturas externas no se deben redistribuir dentro del APK sin revisar derechos.

## Método de captura

1. Compilar el APK ARM64 mediante GitHub Actions.
2. Instalarlo en un dispositivo Android o emulador compatible y abrir la pantalla objetivo.
3. Capturar con Android Debug Bridge: `adb shell screencap -p /sdcard/spartacus.png`, seguido de `adb pull /sdcard/spartacus.png`.
4. Guardar la captura de la reconstrucción en `artifacts/visual/current/`; registrar dispositivo, resolución, densidad, orientación, versión y commit.
5. Obtener la referencia histórica desde su fuente verificable y guardar una copia de trabajo en `artifacts/visual/reference/` solo cuando el uso esté permitido. Si no, comparar desde la fuente y guardar únicamente notas/métricas permitidas.
6. Normalizar orientación y escala para el análisis. No estirar imágenes: usar letterboxing o recorte documentado.
7. Comparar composición, bounding boxes, alineación, proporciones, paleta, tipografía, iconografía, densidad visual y contenido.

## Herramientas de comparación

- Superposición al 50 % para detectar desplazamientos.
- Diferencia absoluta de píxeles y mapa de calor, solo si las imágenes tienen la misma escala y contenido comparable.
- SSIM como métrica complementaria, nunca como único criterio.
- Comparación por regiones: cabecera, recursos, personaje, roster, navegación y barra social.
- Registro manual de diferencias semánticas: botones, etiquetas, contadores, estados, iconos y elementos ausentes.

## Formato del informe

Por cada pantalla registrar:
- Referencia, URL, fecha y versión estimada.
- Captura APK, commit, dispositivo y resolución.
- Diferencias geométricas y visuales.
- Elementos ausentes o inventados.
- Severidad: bloqueante / alta / media / baja.
- Acción correctiva y estado.
- Clasificación del recurso: ORIGINAL_VERIFICADO / RECUPERADO_PARCIAL / RECONSTRUIDO / PLACEHOLDER.

## Hallazgos iniciales (inspección del código)

| Región | Estado actual | Diferencia que debe verificarse/corregirse |
|---|---|---|
| Fondo de Ludus | Color plano oscuro | Falta el escenario ilustrado visible en la referencia de Ludus |
| Retrato del gladiador | Recuadro con texto de ausencia | Falta el personaje/render del gladiador |
| Roster | Nueve bloques de texto | Faltan retratos, tarjetas completas, niveles y jerarquía gráfica |
| Cabecera | Texto y botones genéricos | Faltan iconos/arte, composición exacta y navegación de la versión elegida |
| Recursos | Etiquetas de texto | Faltan iconografía y medidores visuales |
| Arenas | Panel de placeholder | Falta arte/entrada visual de arena |
| Barra social | Cajas “ALLY” | Faltan avatares, estados y arte |
| Tipografía | Fuente genérica de Godot | Falta identificar y reproducir la familia/estilo tipográfico con licencia válida |

Estos hallazgos se basan en el código actual y en las descripciones de las referencias; no son una medición pixel a pixel. La validación final requiere capturas reales del APK y referencias descargadas/visibles.

## Criterio de aceptación

No cerrar una pantalla hasta que exista una captura real, referencia versionada, matriz de diferencias y revisión de que cada recurso incorporado tiene procedencia y clasificación. No declarar fidelidad exacta si faltan referencias o derechos de uso.
