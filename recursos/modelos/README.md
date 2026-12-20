# Modelos 3D

- `reconstruidos/`: modelos generados por Blender a partir de nombres, categorías y materiales descritos en el catálogo histórico.
- Todos llevan clasificación `RECONSTRUCTED`.
- Ningún GLB de esta carpeta se ha extraído del cliente original.
- No mezclar con futuros archivos `ORIGINAL_VERIFICADO`.

Generación local (requiere Blender 3.x o 4.x con el exportador glTF):

```bash
blender --background --python tools/blender/generate_equipment.py
```

La ejecución genera 22 GLB, 22 PNG de previsualización y un proyecto maestro editable `spartacus_equipment_library.blend` con todos los objetos organizados en una cuadrícula. El `.blend` se guarda fuera de `res://` para que Godot no intente importarlo como un modelo; CI lo adjunta por separado al ZIP del APK. Los GLB se incluyen en el APK desde CI y se prueban mediante Godot antes de exportar.
