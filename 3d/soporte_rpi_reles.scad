/*
 * Soporte completo: RPi + Relés + Electroválvula + Fuente + Botón
 * Para Creality K2 Combo (350x350mm)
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
ev_hembra_altura = 35;  // elevado para mejor acceso
ev_hembra_diametro_ext = ev_pata_diametro + 5;  // pared más gruesa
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
fuente_marco_grosor = 3;  // pared más visible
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
guia_hueco = 5;
guia_grosor = 2;

// ============================================
// PARÁMETROS - BASE
// ============================================
base_grosor = 4;  // 4mm para mejor rigidez
margen = 10;
separacion = 12;
radio_esquinas = 5;

diametro_tornillo = 3;
diametro_separador = 6;
altura_separador = 8;
agujeros_montaje = true;
diametro_montaje = 4;

// ============================================
// LAYOUT COMPACTO (3 filas)
// ============================================

fila3_largo = rpi_largo + separacion + ev_zona_lado + separacion + boton_torre_diametro;
base_largo = max(fuente_zona_largo, rele_largo, fila3_largo) + margen * 2;
base_ancho = fuente_zona_ancho + separacion + rele_ancho + separacion + max(rpi_ancho, ev_zona_lado, boton_torre_diametro) + margen * 2;

// Fila 1: Fuente (arriba)
fuente_pos_x = (base_largo - fuente_zona_largo) / 2;
fuente_pos_y = base_ancho - margen - fuente_zona_ancho;

// Fila 2: Relés (medio)
rele_pos_x = (base_largo - rele_largo) / 2;
rele_pos_y = fuente_pos_y - separacion - rele_ancho;

// Fila 3: RPi, E.V., Botón (abajo)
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
        translate([0, 0, 0]) cylinder(h=altura+1, d=d_int, $fn=32);
    }
}

module guia_cable() {
    difference() {
        translate([-guia_ancho/2, -guia_grosor, 0])
            cube([guia_ancho, guia_grosor*2 + guia_hueco, guia_alto]);
        translate([-guia_ancho/2 - 1, 0, guia_grosor])
            cube([guia_ancho + 2, guia_hueco, guia_alto]);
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
            translate([0, 0, 0])
                cylinder(h=base_grosor+1, d=diametro_tornillo, $fn=24);
        }
    }
}

// Separador con agujero piloto para tornillo autorroscante (no pasante)
module separador_roscable(d_ext, altura, d_piloto, profundidad_piloto) {
    difference() {
        cylinder(h=altura, d=d_ext, $fn=32);
        // Agujero piloto solo en la parte superior (para autorroscar)
        translate([0, 0, altura - profundidad_piloto])
            cylinder(h=profundidad_piloto + 1, d=d_piloto, $fn=24);
    }
}

module agujeros_rele() {
    d_piloto = 2.5;           // Para tornillos M3 autorroscantes
    profundidad = 8;          // Profundidad del agujero piloto
    
    posiciones = [
        [rele_offset_x, rele_offset_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y],
        [rele_offset_x, rele_offset_y + rele_agujeros_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y + rele_agujeros_y]
    ];
    for (pos = posiciones) {
        translate([rele_pos_x + pos[0], rele_pos_y + pos[1], base_grosor]) {
            separador_roscable(diametro_separador, altura_separador, d_piloto, profundidad);
        }
    }
}

// Hembra para pata de electroválvula
// Ranuras en cruz DIAGONAL (45°) y solo hacia el interior
module hembra_pata() {
    d_int = ev_pata_diametro + ev_pata_tolerancia;
    d_ext = ev_hembra_diametro_ext;
    ranura_inicio = ev_hembra_altura - ev_cruz_altura;
    ranura_ancho = ev_cruz_grosor + ev_cruz_tolerancia * 2;
    // Profundidad de ranura: desde el exterior hasta el agujero interior
    ranura_profundidad = (d_ext - d_int) / 2 + 0.5;
    
    difference() {
        // Cilindro exterior
        cylinder(h=ev_hembra_altura, d=d_ext, $fn=48);
        
        // Agujero interior para la pata (no pasante, fondo cerrado)
        translate([0, 0, 2]) 
            cylinder(h=ev_hembra_altura, d=d_int, $fn=48);
        
        // 4 ranuras en diagonal (45°), solo hacia dentro desde el exterior
        for (ang = [45, 135, 225, 315]) {
            rotate([0, 0, ang])
                translate([d_int/2 - 0.2, -ranura_ancho/2, ranura_inicio])
                    cube([ranura_profundidad + 0.5, ranura_ancho, ev_cruz_altura + 1]);
        }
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

// Marco de contorno para la fuente de alimentación
module marco_fuente() {
    translate([fuente_pos_x, fuente_pos_y, base_grosor]) {
        difference() {
            // Marco exterior
            cube([fuente_zona_largo, fuente_zona_ancho, fuente_marco_altura]);
            
            // Hueco interior para la fuente
            translate([fuente_marco_grosor, fuente_marco_grosor, 0])
                cube([fuente_largo, fuente_ancho, fuente_marco_altura + 1]);
        }
    }
}

// Soporte para botón: aro suspendido con 4 patas (accesible por debajo)
module torre_boton() {
    aro_grosor = 4;           // grosor del aro
    aro_altura = 6;           // altura del aro
    pata_ancho = 4;           // ancho de cada pata
    pata_grosor = 3;          // grosor de cada pata
    
    d_ext = boton_diametro + boton_tolerancia + aro_grosor * 2;
    d_int = boton_diametro + boton_tolerancia;
    
    translate([boton_pos_x, boton_pos_y, base_grosor]) {
        // Aro superior donde se enrosca el botón
        translate([0, 0, boton_torre_altura - aro_altura])
            difference() {
                cylinder(h=aro_altura, d=d_ext, $fn=48);
                translate([0, 0, 0])
                    cylinder(h=aro_altura + 1, d=d_int, $fn=48);
            }
        
        // 4 patas que sostienen el aro
        for (ang = [45, 135, 225, 315]) {
            rotate([0, 0, ang])
                translate([d_ext/2 - pata_ancho/2 - 1, -pata_grosor/2, 0])
                    cube([pata_ancho, pata_grosor, boton_torre_altura - aro_altura + 1]);
        }
    }
}

module agujeros_montaje_pared() {
    if (agujeros_montaje) {
        offset_m = 7;
        posiciones = [
            [offset_m, offset_m],
            [base_largo - offset_m, offset_m],
            [offset_m, base_ancho - offset_m],
            [base_largo - offset_m, base_ancho - offset_m]
        ];
        for (pos = posiciones) {
            translate([pos[0], pos[1], 0])
                cylinder(h=base_grosor+1, d=diametro_montaje, $fn=24);
        }
    }
}

// Ya no necesitamos agujero en la base - el botón se accede por arriba
// y el espacio debajo está libre gracias a las 4 patas
module agujero_boton_base() {
    // Vacío intencionalmente - sin agujero en la base
}

// Guías de cables estratégicas
module guias_cables() {
    // Entre Fuente y Relés
    translate([margen + 20, fuente_pos_y - separacion/2, base_grosor])
        guia_cable();
    translate([base_largo - margen - 20, fuente_pos_y - separacion/2, base_grosor])
        guia_cable();
    
    // Entre Relés y fila inferior
    translate([rpi_pos_x + rpi_largo + 5, rele_pos_y - separacion/2, base_grosor])
        guia_cable();
    translate([ev_pos_x, rele_pos_y - separacion/2, base_grosor])
        guia_cable();
    
    // Laterales (movidas para no colisionar con el texto)
    translate([margen + 5, fila3_y + 30, base_grosor])
        rotate([0, 0, 90]) guia_cable();
    translate([base_largo - margen - 5, rele_pos_y + rele_ancho/2, base_grosor])
        rotate([0, 0, 90]) guia_cable();
    
    // Junto al botón
    translate([boton_pos_x - boton_torre_diametro/2 - 10, boton_pos_y, base_grosor])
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

// Nombre del proyecto en letras góticas (relieve) - en el margen lateral izquierdo
module nombre_gotico() {
    // Posición: margen izquierdo, texto vertical (sin colisión con guías)
    pos_x = margen/2 + 2;
    pos_y = base_ancho / 2;
    
    translate([pos_x, pos_y, base_grosor - 0.5])
        rotate([0, 0, 90])  // texto vertical, leyendo de abajo a arriba
            linear_extrude(1.5)
                text("Kinkmatic", 
                     size=10, 
                     halign="center", 
                     valign="center",
                     font="Zainer:style=Gotico-Antiqua 96G",
                     $fn=64);
}

// ============================================
// MODELO PRINCIPAL
// ============================================

module soporte_completo() {
    difference() {
        union() {
            // Base
            base_redondeada(base_largo, base_ancho, base_grosor, radio_esquinas);
            
            // Componentes
            agujeros_rpi();
            agujeros_rele();
            soporte_electrovalvula();
            marco_fuente();
            torre_boton();
            guias_cables();
            
            // Nombre del proyecto en gótico
            nombre_gotico();
        }
        agujeros_montaje_pared();
        agujero_boton_base();
    }
    
    // Contornos visuales
    color("blue") contorno(rpi_largo, rpi_ancho, rpi_pos_x, rpi_pos_y);
    color("red") contorno(rele_largo, rele_ancho, rele_pos_x, rele_pos_y);
    
    // Etiquetas
    color("gray") {
        etiqueta("RPi", rpi_pos_x + rpi_largo/2, rpi_pos_y - 6, 4);
        etiqueta("RELES", rele_pos_x + rele_largo/2, rele_pos_y - 6, 4);
        etiqueta("PSU", fuente_pos_x + fuente_zona_largo/2, fuente_pos_y - 6, 4);
        etiqueta("E.V.", ev_pos_x, ev_pos_y - ev_zona_lado/2 - 6, 4);
        etiqueta("ON", boton_pos_x, boton_pos_y - boton_torre_diametro/2 - 6, 4);
    }
}

soporte_completo();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔════════════════════════════════════════════════╗");
echo("║   SOPORTE COMPLETO - CREALITY K2 COMBO         ║");
echo("╠════════════════════════════════════════════════╣");
echo(str("║ Base: ", base_largo, " x ", base_ancho, " mm"));
echo(str("║ Alto máximo: ", base_grosor + max(ev_hembra_altura, boton_torre_altura, fuente_marco_altura), " mm"));
echo("╠════════════════════════════════════════════════╣");
echo("║ Layout:                                        ║");
echo("║   [FUENTE DE ALIMENTACIÓN 130x99]              ║");
echo("║   [      RELÉS 8 CH  137x50    ]               ║");
echo("║   [RPi 85x56] [E.V.] [BOTÓN]                   ║");
echo("╠════════════════════════════════════════════════╣");
echo("║ Hembras E.V.: ranuras diagonales 45°           ║");
echo("║ + 7 guías para cables                          ║");
echo("╚════════════════════════════════════════════════╝");

if (base_largo <= 350 && base_ancho <= 350) {
    echo("✅ CABE en Creality K2 Combo (350x350mm)");
} else {
    echo("⚠️  Demasiado grande");
}
