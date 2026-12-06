# Soporte 3D para Raspberry Pi + Relés

## Archivos

- `soporte_rpi_reles.scad` - Diseño paramétrico en OpenSCAD

## Requisitos

- [OpenSCAD](https://openscad.org/) (gratuito, open source)
- Impresora 3D (probado para Creality)

## Instrucciones de uso

### 1. Medir tu placa de relés

Antes de imprimir, mide tu placa de relés real:
- Largo total (debería ser ~150mm)
- Ancho total (debería ser ~50mm)
- **Distancia entre agujeros de montaje** (esto es lo más importante)
- Offset de los agujeros desde los bordes

### 2. Ajustar parámetros en OpenSCAD

Abre `soporte_rpi_reles.scad` en OpenSCAD y modifica:

```
rele_largo = 150;         // tu medida real
rele_ancho = 50;          // tu medida real
rele_agujeros_x = 140;    // distancia entre agujeros en X
rele_agujeros_y = 40;     // distancia entre agujeros en Y
rele_offset_x = 5;        // offset desde el borde
rele_offset_y = 5;
```

### 3. Renderizar y exportar

1. Pulsa **F6** para renderizar (tarda unos segundos)
2. Pulsa **F7** para exportar a STL
3. Guarda como `soporte_rpi_reles.stl`

### 4. Configuración de impresión recomendada

| Parámetro | Valor |
|-----------|-------|
| Altura de capa | 0.2mm |
| Relleno | 20-30% |
| Paredes | 3 |
| Soportes | No necesarios |
| Material | PLA o PETG |
| Brim | Recomendado (piezas grandes) |

### 5. Tornillería necesaria

- 8x Tornillos M3 x 6mm (o más largos)
- 8x Tuercas M3 (opcionales, los separadores tienen agujero pasante)
- 4x Tornillos M4 para montaje en pared (opcional)

## Dimensiones aproximadas

Con las medidas por defecto:
- **Base**: 270mm x 76mm x 11mm
- Cabe en la mayoría de impresoras Creality (Ender 3: 220x220mm ⚠️ puede ser justo)

Si tu cama es más pequeña, considera:
1. Reducir el `margen` a 5mm
2. Reducir la `separacion` a 10mm
3. O imprimir en dos piezas (ver versión modular)

## Problemas comunes

**Los agujeros no coinciden**: Mide de nuevo tu placa de relés y ajusta los parámetros.

**La pieza es muy grande para mi impresora**: Reduce márgenes o imprime en diagonal.

**Los separadores son muy altos/bajos**: Ajusta `altura_separador` (8mm por defecto).
