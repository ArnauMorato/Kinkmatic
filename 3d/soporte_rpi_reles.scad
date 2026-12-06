/*
 * Soporte para Raspberry Pi 3 Model B + Placa de 8 Relés
 * VERSIÓN VERTICAL - Componentes uno encima del otro
 * Para impresora 3D (Creality)
 * 
 * Instrucciones:
 * 1. Ajusta los parámetros según tus medidas reales
 * 2. Renderiza con F6
 * 3. Exporta a STL con F7
 */

// ============================================
// PARÁMETROS CONFIGURABLES
// ============================================

// Raspberry Pi 3 Model B (medidas estándar)
rpi_largo = 85;
rpi_ancho = 56;
rpi_agujeros_x = 58;      // distancia entre agujeros en X
rpi_agujeros_y = 49;      // distancia entre agujeros en Y
rpi_offset_x = 3.5;       // offset del primer agujero desde borde
rpi_offset_y = 3.5;

// Placa de relés (AJUSTA SEGÚN TU PLACA REAL)
rele_largo = 150;         // 15cm - mide tu placa
rele_ancho = 50;          // 5cm - mide tu placa
rele_agujeros_x = 140;    // distancia entre agujeros en X (mide tu placa)
rele_agujeros_y = 40;     // distancia entre agujeros en Y (mide tu placa)
rele_offset_x = 5;        // offset desde el borde
rele_offset_y = 5;

// Base
base_grosor = 3;
margen = 10;              // margen alrededor de los componentes
separacion = 15;          // espacio entre RPi y relés
radio_esquinas = 5;

// Montaje
diametro_tornillo = 3;    // M3
diametro_separador = 6;
altura_separador = 8;     // altura para ventilación

// Agujeros de montaje en pared/caja
agujeros_montaje = true;
diametro_montaje = 4;

// ============================================
// CÁLCULOS AUTOMÁTICOS (VERSIÓN VERTICAL)
// ============================================

// El largo es el máximo de ambos componentes
base_largo = max(rpi_largo, rele_largo) + (margen * 2);

// El ancho suma ambos componentes + separación
base_ancho = rpi_ancho + rele_ancho + separacion + (margen * 2);

// Raspberry Pi centrada horizontalmente, arriba
rpi_pos_x = (base_largo - rpi_largo) / 2;
rpi_pos_y = margen;

// Relés centrados horizontalmente, abajo
rele_pos_x = (base_largo - rele_largo) / 2;
rele_pos_y = margen + rpi_ancho + separacion;

// ============================================
// MÓDULOS
// ============================================

module base_redondeada(largo, ancho, alto, radio) {
    hull() {
        translate([radio, radio, 0])
            cylinder(h=alto, r=radio, $fn=32);
        translate([largo-radio, radio, 0])
            cylinder(h=alto, r=radio, $fn=32);
        translate([radio, ancho-radio, 0])
            cylinder(h=alto, r=radio, $fn=32);
        translate([largo-radio, ancho-radio, 0])
            cylinder(h=alto, r=radio, $fn=32);
    }
}

module separador(d_ext, d_int, altura) {
    difference() {
        cylinder(h=altura, d=d_ext, $fn=32);
        translate([0, 0, -1])
            cylinder(h=altura+2, d=d_int, $fn=32);
    }
}

module agujeros_rpi() {
    // 4 agujeros de montaje del Raspberry Pi
    posiciones = [
        [rpi_offset_x, rpi_offset_y],
        [rpi_offset_x + rpi_agujeros_x, rpi_offset_y],
        [rpi_offset_x, rpi_offset_y + rpi_agujeros_y],
        [rpi_offset_x + rpi_agujeros_x, rpi_offset_y + rpi_agujeros_y]
    ];
    
    for (pos = posiciones) {
        translate([rpi_pos_x + pos[0], rpi_pos_y + pos[1], 0]) {
            // Separador
            translate([0, 0, base_grosor])
                separador(diametro_separador, diametro_tornillo, altura_separador);
            // Agujero pasante
            translate([0, 0, -1])
                cylinder(h=base_grosor+2, d=diametro_tornillo, $fn=24);
        }
    }
}

module agujeros_rele() {
    // 4 agujeros de montaje de la placa de relés
    posiciones = [
        [rele_offset_x, rele_offset_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y],
        [rele_offset_x, rele_offset_y + rele_agujeros_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y + rele_agujeros_y]
    ];
    
    for (pos = posiciones) {
        translate([rele_pos_x + pos[0], rele_pos_y + pos[1], 0]) {
            // Separador
            translate([0, 0, base_grosor])
                separador(diametro_separador, diametro_tornillo, altura_separador);
            // Agujero pasante
            translate([0, 0, -1])
                cylinder(h=base_grosor+2, d=diametro_tornillo, $fn=24);
        }
    }
}

module agujeros_montaje_pared() {
    if (agujeros_montaje) {
        // 4 esquinas para montar en pared o caja
        offset_m = 8;
        posiciones = [
            [offset_m, offset_m],
            [base_largo - offset_m, offset_m],
            [offset_m, base_ancho - offset_m],
            [base_largo - offset_m, base_ancho - offset_m]
        ];
        
        for (pos = posiciones) {
            translate([pos[0], pos[1], -1])
                cylinder(h=base_grosor+2, d=diametro_montaje, $fn=24);
        }
    }
}

module contorno_componente(largo, ancho, pos_x, pos_y) {
    // Línea grabada para indicar posición del componente
    translate([pos_x, pos_y, base_grosor - 0.4]) {
        difference() {
            cube([largo, ancho, 0.6]);
            translate([1.5, 1.5, -0.5])
                cube([largo-3, ancho-3, 2]);
        }
    }
}

module etiqueta(texto, x, y) {
    translate([x, y, base_grosor - 0.4])
        linear_extrude(0.6)
            text(texto, size=6, halign="center", font="Liberation Sans:style=Bold", $fn=32);
}

// ============================================
// MODELO PRINCIPAL
// ============================================

module soporte_completo() {
    difference() {
        union() {
            // Base principal
            base_redondeada(base_largo, base_ancho, base_grosor, radio_esquinas);
            
            // Separadores RPi
            agujeros_rpi();
            
            // Separadores Relés  
            agujeros_rele();
        }
        
        // Agujeros de montaje en pared
        agujeros_montaje_pared();
    }
    
    // Contornos visuales (grabados superficiales)
    color("blue") contorno_componente(rpi_largo, rpi_ancho, rpi_pos_x, rpi_pos_y);
    color("red") contorno_componente(rele_largo, rele_ancho, rele_pos_x, rele_pos_y);
    
    // Etiquetas
    color("gray") etiqueta("RPi", rpi_pos_x + rpi_largo/2, rpi_pos_y + rpi_ancho + 4);
    color("gray") etiqueta("RELES", rele_pos_x + rele_largo/2, rele_pos_y + rele_ancho + 4);
}

// Renderizar
soporte_completo();

// ============================================
// INFORMACIÓN DE IMPRESIÓN
// ============================================
echo("╔════════════════════════════════════╗");
echo("║   DIMENSIONES DE LA BASE           ║");
echo("╠════════════════════════════════════╣");
echo(str("║ Largo:      ", base_largo, " mm"));
echo(str("║ Ancho:      ", base_ancho, " mm"));
echo(str("║ Alto total: ", base_grosor + altura_separador, " mm"));
echo("╠════════════════════════════════════╣");
echo("║ ✓ Cabe en Ender 3 (220x220mm)     ║");
echo("╚════════════════════════════════════╝");
