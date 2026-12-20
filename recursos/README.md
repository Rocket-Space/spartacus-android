# Recursos del proyecto

Este directorio centraliza los recursos audiovisuales y visuales usados o investigados para la reconstrucción. No se deben copiar aquí archivos al azar ni atribuirles procedencia no demostrada.

## Estructura

- `imagenes/`: imágenes y capturas de referencia; separar originales autorizados de capturas de terceros.
- `videos/`: vídeos de gameplay, tráileres y material audiovisual de referencia.
- `audio/`: música, efectos, voces y grabaciones.
- `texturas/`: texturas, atlas, sprites y materiales.
- `modelos/`: modelos 2D/3D y archivos fuente de arte.
- `referencias/`: manifiestos, URLs y documentación de referencias externas; no sustituye los bytes originales.
- `reconstruidos/`: recursos creados expresamente para esta reconstrucción.
- `placeholders/`: recursos temporales que deben reemplazarse.

## Reglas obligatorias de procedencia

Cada recurso binario debe documentar nombre, categoría, fuente/URL, fecha de captura, versión del juego a la que corresponde, licencia/permiso, dimensiones o duración, SHA-256 y estado. Usar exactamente una clasificación:

- `ORIGINAL_VERIFICADO`
- `RECUPERADO_PARCIAL`
- `RECONSTRUIDO`
- `PLACEHOLDER`
- `REFERENCIA_EXTERNA` (no incorporada al APK)

No sobrescribir un original. Mantener una copia inmutable y generar derivados en una carpeta distinta. No integrar material de terceros al APK sin comprobar derechos. No mezclar capturas de 2011 y 2012 como si pertenecieran a la misma versión.

El índice global `INDEX_ARCHIVOS.csv` registra ruta, tipo, tamaño y SHA-256. Se genera con `python3 tools/generate_file_index.py`. Los metadatos históricos y el estado de evidencia siguen en `evidence/asset_registry.csv`.

**Estado inicial:** el repositorio no contiene todavía un paquete audiovisual original completo. Las referencias externas documentadas no se consideran archivos descargados.
