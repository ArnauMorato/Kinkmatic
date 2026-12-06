/*
 * Soporte completo: RPi + Relés + Electroválvula + Fuente + Botón
 * LAYOUT COMPACTO - Optimizado para Ender 3 (220x220mm)
 * Con guías para cables
 */

// ============================================
// PARÁMETROS - RASPBERRY PI 3 MODEL B
// ============================================
rpi_largo = 85;
rpi_ancho = 56;
rpi_agujeros_x = 58;
rpi_agujeros_y = 49;
rpi_offset_x = 3.5;
rpi_offset_y = 3.5;

// ============================================
// PARÁMETROS - PLACA DE RELÉS
// ============================================
rele_largo = 137;
rele_ancho = 50;
rele_agujeros_x = 132;
rele_agujeros_y = 45;
rele_offset_x = (rele_largo - rele_agujeros_x) / 2;
rele_offset_y = (rele_ancho - rele_agujeros_y) / 2;

// ============================================
// PARÁMETROS - ELECTROVÁLVULA
// ============================================
ev_pata_diametro = 5.2;
ev_pata_tolerancia = 0.3;
ev_hembra_altura = 25;
ev_hembra_diametro_ext = ev_pata_diametro + 4;
ev_patas_distancia = 25;
ev_cruz_grosor = 1.5;
ev_cruz_altura = 6;
ev_cruz_tolerancia = 0.3;
ev_zona_lado = ev_patas_distancia + ev_hembra_diametro_ext + 4;

// ============================================
// PARÁMETROS - FUENTE DE ALIMENTACIÓN
// ============================================
fuente_largo = 130;
fuente_ancho = 99;
fuente_marco_altura = 9;
fuente_marco_grosor = 2.5;
fuente_zona_largo = fuente_largo + fuente_marco_grosor * 2;
fuente_zona_ancho = fuente_ancho + fuente_marco_grosor * 2;

// ============================================
// PARÁMETROS - BOTÓN DE ENCENDIDO
// ============================================
boton_diametro = 16;
boton_torre_altura = 25;
boton_torre_diametro = boton_diametro + 8;
boton_tolerancia = 0.3;

// ============================================
// PARÁMETROS - GUÍAS DE CABLES
// ============================================
guia_ancho = 8;
guia_alto = 10;
guia_hueco = 5;  // espacio para los cables
guia_grosor = 2;

// ============================================
// PARÁMETROS - BASE
// ============================================
base_grosor = 3;
margen = 8;
separacion = 10;
radio_esquinas = 5;

diametro_tornillo = 3;
diametro_separador = 6;
altura_separador = 8;
agujeros_montaje = true;
diametro_montaje = 4;

// ============================================
// LAYOUT COMPACTO (3 filas)
// Fila 1 (arriba): Fuente
// Fila 2 (medio): Relés
// Fila 3 (abajo): RPi | E.V. | Botón
// ============================================

// Ancho de la fila inferior
fila3_largo = rpi_largo + separacion + ev_zona_lado + separacion + boton_torre_diametro;

// Largo total = el máximo de todas las filas
base_largo = max(fuente_zona_largo, rele_largo, fila3_largo) + margen * 2;

// Ancho total = suma de las 3 filas + separaciones
base_ancho = fuente_zona_ancho + separacion + rele_ancho + separacion + max(rpi_ancho, ev_zona_lado, boton_torre_diametro) + margen * 2;

// --- POSICIONES ---

// Fila 1: Fuente (centrada)
fuente_pos_x = (base_largo - fuente_zona_largo) / 2;
fuente_pos_y = base_ancho - margen - fuente_zona_ancho;

// Fila 2: Relés (centrados)
rele_pos_x = (base_largo - rele_largo) / 2;
rele_pos_y = fuente_pos_y - separacion - rele_ancho;

// Fila 3: RPi, E.V., Botón (distribuidos)
fila3_inicio_x = (base_largo - fila3_largo) / 2;
fila3_y = margen;

rpi_pos_x = fila3_inicio_x;
rpi_pos_y = fila3_y;

ev_pos_x = fila3_inicio_x + rpi_largo + separacion + ev_zona_lado/2;
ev_pos_y = fila3_y + ev_zona_lado/2;

boton_pos_x = fila3_inicio_x + rpi_largo + separacion + ev_zona_lado + separacion + boton_torre_diametro/2;
boton_pos_y = fila3_y + boton_torre_diametro/2;

// ============================================
// MÓDULOS
// ============================================

module base_redondeada(largo, ancho, alto, radio) {
    hull() {
        for (x = [radio, largo-radio], y = [radio, ancho-radio])
            translate([x, y, 0]) cylinder(h=alto, r=radio, $fn=32);
    }
}

module separador(d_ext, d_int, altura) {
    difference() {
        cylinder(h=altura, d=d_ext, $fn=32);
        translate([0, 0, -1]) cylinder(h=altura+2, d=d_int, $fn=32);
    }
}

// Guía de cables (clip abierto)
module guia_cable() {
    difference() {
        // Bloque exterior
        translate([-guia_ancho/2, -guia_grosor, 0])
            cube([guia_ancho, guia_grosor*2 + guia_hueco, guia_alto]);
        
        // Hueco para cable
        translate([-guia_ancho/2 - 1, 0, guia_grosor])
            cube([guia_ancho + 2, guia_hueco, guia_alto]);
        
        // Apertura lateral para insertar cable
        translate([-guia_ancho/2 - 1, guia_hueco/4, guia_alto * 0.4])
            cube([guia_ancho + 2, guia_hueco/2, guia_alto]);
    }
}

module agujeros_rpi() {
    posiciones = [
        [rpi_offset_x, rpi_offset_y],
        [rpi_offset_x + rpi_agujeros_x, rpi_offset_y],
        [rpi_offset_x, rpi_offset_y + rpi_agujeros_y],
        [rpi_offset_x + rpi_agujeros_x, rpi_offset_y + rpi_agujeros_y]
    ];
    for (pos = posiciones) {
        translate([rpi_pos_x + pos[0], rpi_pos_y + pos[1], 0]) {
            translate([0, 0, base_grosor])
                separador(diametro_separador, diametro_tornillo, altura_separador);
            translate([0, 0, -1])
                cylinder(h=base_grosor+2, d=diametro_tornillo, $fn=24);
        }
    }
}

module agujeros_rele() {
    posiciones = [
        [rele_offset_x, rele_offset_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y],
        [rele_offset_x, rele_offset_y + rele_agujeros_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y + rele_agujeros_y]
    ];
    for (pos = posiciones) {
        translate([rele_pos_x + pos[0], rele_pos_y + pos[1], 0]) {
            translate([0, 0, base_grosor])
                separador(diametro_separador, diametro_tornillo, altura_separador);
            translate([0, 0, -1])
                cylinder(h=base_grosor+2, d=diametro_tornillo, $fn=24);
        }
    }
}

module hembra_pata() {
    d_int = ev_pata_diametro + ev_pata_tolerancia;
    d_ext = ev_hembra_diametro_ext;
    difference() {
        cylinder(h=ev_hembra_altura, d=d_ext, $fn=48);
        translate([0, 0, -1]) cylinder(h=ev_hembra_altura+2, d=d_int, $fn=48);
        
        // Ranuras en cruz
        ranura_ancho = ev_cruz_grosor + ev_cruz_tolerancia * 2;
        ranura_largo = d_ext + 2;
        ranura_inicio = ev_hembra_altura - ev_cruz_altura;
        
        translate([-ranura_largo/2, -ranura_ancho/2, ranura_inicio])
            cube([ranura_largo, ranura_ancho, ev_cruz_altura + 1]);
        translate([-ranura_ancho/2, -ranura_largo/2, ranura_inicio])
            cube([ranura_ancho, ranura_largo, ev_cruz_altura + 1]);
    }
}

module soporte_electrovalvula() {
    posiciones = [
        [-ev_patas_distancia/2, -ev_patas_distancia/2],
        [ev_patas_distancia/2, -ev_patas_distancia/2],
        [-ev_patas_distancia/2, ev_patas_distancia/2],
        [ev_patas_distancia/2, ev_patas_distancia/2]
    ];
    for (pos = posiciones) {
        translate([ev_pos_x + pos[0], ev_pos_y + pos[1], base_grosor])
            hembra_pata();
    }
}

module marco_fuente() {
    translate([fuente_pos_x, fuente_pos_y, base_grosor]) {
        difference() {
            cube([fuente_zona_largo, fuente_zona_ancho, fuente_marco_altura]);
            translate([fuente_marco_grosor, fuente_marco_grosor, -1])
                cube([fuente_largo, fuente_ancho, fuente_marco_altura + 2]);
        }
    }
}

module torre_boton() {
    translate([boton_pos_x, boton_pos_y, base_grosor]) {
        difference() {
            cylinder(h=boton_torre_altura, d=boton_torre_diametro, $fn=48);
            translate([0, 0, -1])
                cylinder(h=boton_torre_altura + base_grosor + 2, 
                        d=boton_diametro + boton_tolerancia, $fn=48);
        }
        // Refuerzos
        for (ang = [0, 90, 180, 270]) {
            rotate([0, 0, ang])
                translate([boton_torre_diametro/2 - 2, -2, 0])
                    cube([5, 4, boton_torre_altura * 0.4]);
        }
    }
}

module agujeros_montaje_pared() {
    if (agujeros_montaje) {
        offset_m = 6;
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

module agujero_boton_base() {
    translate([boton_pos_x, boton_pos_y, -1])
        cylinder(h=base_grosor+2, d=boton_diametro + boton_tolerancia, $fn=48);
}

// Guías de cables estratégicas
module guias_cables() {
    // Entre Fuente y Relés (alimentación a relés)
    translate([margen + 15, fuente_pos_y - separacion/2, base_grosor])
        rotate([0, 0, 0]) guia_cable();
    translate([base_largo - margen - 15, fuente_pos_y - separacion/2, base_grosor])
        rotate([0, 0, 0]) guia_cable();
    
    // Entre Relés y RPi (GPIO)
    translate([rpi_pos_x + rpi_largo + 5, rele_pos_y - separacion/2, base_grosor])
        rotate([0, 0, 0]) guia_cable();
    
    // Entre Relés y E.V. (control electroválvula)  
    translate([ev_pos_x, rele_pos_y - separacion/2, base_grosor])
        rotate([0, 0, 0]) guia_cable();
    
    // Lateral izquierdo (cables de entrada)
    translate([margen/2 + 2, rele_pos_y + rele_ancho/2, base_grosor])
        rotate([0, 0, 90]) guia_cable();
    
    // Lateral derecho (cables de salida)
    translate([base_largo - margen/2 - 2, rele_pos_y + rele_ancho/2, base_grosor])
        rotate([0, 0, 90]) guia_cable();
    
    // Cerca del botón (cables del botón)
    translate([boton_pos_x - boton_torre_diametro/2 - 8, boton_pos_y, base_grosor])
        rotate([0, 0, 90]) guia_cable();
}

module contorno(largo, ancho, pos_x, pos_y) {
    translate([pos_x, pos_y, base_grosor - 0.4]) {
        difference() {
            cube([largo, ancho, 0.6]);
            translate([1.2, 1.2, -0.5]) cube([largo-2.4, ancho-2.4, 2]);
        }
    }
}

module etiqueta(texto, x, y, tam=4) {
    translate([x, y, base_grosor - 0.4])
        linear_extrude(0.6)
            text(texto, size=tam, halign="center", valign="center", 
                 font="Liberation Sans:style=Bold", $fn=24);
}

// ============================================
// MODELO PRINCIPAL
// ============================================

module soporte_completo() {
    difference() {
        union() {
            base_redondeada(base_largo, base_ancho, base_grosor, radio_esquinas);
            agujeros_rpi();
            agujeros_rele();
            soporte_electrovalvula();
            marco_fuente();
            torre_boton();
            guias_cables();
        }
        agujeros_montaje_pared();
        agujero_boton_base();
    }
    
    // Contornos visuales
    color("blue") contorno(rpi_largo, rpi_ancho, rpi_pos_x, rpi_pos_y);
    color("red") contorno(rele_largo, rele_ancho, rele_pos_x, rele_pos_y);
    
    // Etiquetas
    color("gray") {
        etiqueta("RPi", rpi_pos_x + rpi_largo/2, rpi_pos_y - 5, 3);
        etiqueta("RELES", rele_pos_x + rele_largo/2, rele_pos_y - 5, 3);
        etiqueta("PSU", fuente_pos_x + fuente_zona_largo/2, fuente_pos_y - 5, 3);
        etiqueta("E.V.", ev_pos_x, ev_pos_y - ev_zona_lado/2 - 5, 3);
        etiqueta("ON", boton_pos_x, boton_pos_y - boton_torre_diametro/2 - 5, 3);
    }
}

soporte_completo();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔════════════════════════════════════════════════╗");
echo("║   SOPORTE COMPACTO - LAYOUT OPTIMIZADO         ║");
echo("╠════════════════════════════════════════════════╣");
echo(str("║ Base: ", base_largo, " x ", base_ancho, " mm"));
echo(str("║ Diagonal: ", sqrt(base_largo*base_largo + base_ancho*base_ancho), " mm"));
echo(str("║ Alto máximo: ", base_grosor + max(ev_hembra_altura, boton_torre_altura), " mm"));
echo("╠════════════════════════════════════════════════╣");
echo("║ Layout:                                        ║");
echo("║   [FUENTE DE ALIMENTACIÓN]                     ║");
echo("║   [      RELÉS 8 CH       ]                    ║");
echo("║   [RPi] [E.V.] [BOTÓN]                         ║");
echo("╠════════════════════════════════════════════════╣");
echo("║ + 7 guías para cables incluidas                ║");
echo("╚════════════════════════════════════════════════╝");

diagonal = sqrt(base_largo*base_largo + base_ancho*base_ancho);
if (base_largo <= 220 && base_ancho <= 220) {
    echo("✅ CABE en Ender 3 normal");
} else if (diagonal <= 310) {
    echo("✅ CABE en Ender 3 EN DIAGONAL (45°)");
} else {
    echo("⚠️  Demasiado grande para Ender 3");
}
