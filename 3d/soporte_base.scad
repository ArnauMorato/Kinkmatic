/*
 * BASE - Soporte para componentes Kinkmatic
 * Optimizado para mínimo uso de filamento
 */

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
// PARÁMETROS - ELECTROVÁLVULA (AJUSTADOS)
// ============================================
ev_pata_diametro = 5.2 + 2;   // +2mm de hueco extra
ev_pata_tolerancia = 0.3;
ev_hembra_altura = 25;         // 1cm más baja (era 35)
ev_hembra_diametro_ext = ev_pata_diametro + 5;
ev_patas_distancia = 25;
ev_cruz_grosor = 1.5;
ev_cruz_altura = 6;
ev_cruz_tolerancia = 0.3;

// ============================================
// PARÁMETROS - CARCASA RASPBERRY PI
// ============================================
rpi_carcasa_largo = 95;
rpi_carcasa_ancho = 64;
rpi_marco_altura = 6;
rpi_marco_grosor = 2;

// ============================================
// PARÁMETROS - FUENTE DE ALIMENTACIÓN
// ============================================
fuente_largo = 130;
fuente_ancho = 99;
fuente_marco_altura = 9;
fuente_marco_grosor = 3;

// ============================================
// PARÁMETROS - BASE
// ============================================
base_grosor = 4;
margen = 6;              // margen reducido
separacion = 8;          // separación reducida
radio_esquinas = 3;

diametro_tornillo = 3;
diametro_separador = 6;
altura_separador = 8;

// Anclajes para la tapa
anclaje_diametro = 8;
anclaje_altura = 12;
anclaje_agujero = 3;     // para tornillo M3

// ============================================
// LAYOUT OPTIMIZADO (mínimo filamento)
// Dos filas: Fuente+RPi arriba, Relés+E.V. abajo
// ============================================

// Fila superior: Fuente y RPi lado a lado
fila1_alto = max(fuente_ancho + fuente_marco_grosor*2, rpi_carcasa_ancho + rpi_marco_grosor*2);

// Fila inferior: Relés y E.V.
ev_zona_lado = ev_patas_distancia + ev_hembra_diametro_ext + 4;
fila2_alto = max(rele_ancho, ev_zona_lado);

// Dimensiones base
base_largo = fuente_largo + fuente_marco_grosor*2 + separacion + rpi_carcasa_largo + rpi_marco_grosor*2 + margen*2;
base_ancho = fila1_alto + separacion + fila2_alto + margen*2;

// Posiciones Fila 1 (arriba)
fuente_pos_x = margen;
fuente_pos_y = base_ancho - margen - fuente_ancho - fuente_marco_grosor*2;

rpi_pos_x = margen + fuente_largo + fuente_marco_grosor*2 + separacion;
rpi_pos_y = base_ancho - margen - rpi_carcasa_ancho - rpi_marco_grosor*2;

// Posiciones Fila 2 (abajo) - Relés centrados, E.V. en esquina
rele_pos_x = margen;
rele_pos_y = margen;

// E.V. lo más cerca posible del borde (esquina inferior derecha)
ev_pos_x = base_largo - margen - ev_zona_lado/2;
ev_pos_y = margen + ev_zona_lado/2;

// ============================================
// MÓDULOS
// ============================================

module base_redondeada(largo, ancho, alto, radio) {
    hull() {
        for (x = [radio, largo-radio], y = [radio, ancho-radio])
            translate([x, y, 0]) cylinder(h=alto, r=radio, $fn=24);
    }
}

// Marco para delimitar espacio (sin fondo para ahorrar filamento)
module marco(largo, ancho, altura, grosor) {
    difference() {
        cube([largo + grosor*2, ancho + grosor*2, altura]);
        translate([grosor, grosor, -1])
            cube([largo, ancho, altura + 2]);
    }
}

// Separador roscable para tornillos
module separador_roscable(d_ext, altura, d_piloto, profundidad_piloto) {
    difference() {
        cylinder(h=altura, d=d_ext, $fn=24);
        translate([0, 0, altura - profundidad_piloto])
            cylinder(h=profundidad_piloto + 1, d=d_piloto, $fn=16);
    }
}

// Hembra para pata de electroválvula
module hembra_pata() {
    d_int = ev_pata_diametro + ev_pata_tolerancia;
    d_ext = ev_hembra_diametro_ext;
    ranura_inicio = ev_hembra_altura - ev_cruz_altura;
    ranura_ancho = ev_cruz_grosor + ev_cruz_tolerancia * 2;
    ranura_profundidad = (d_ext - d_int) / 2 + 0.5;
    
    difference() {
        cylinder(h=ev_hembra_altura, d=d_ext, $fn=48);
        translate([0, 0, 2]) 
            cylinder(h=ev_hembra_altura, d=d_int, $fn=48);
        
        // 4 ranuras en diagonal
        for (ang = [45, 135, 225, 315]) {
            rotate([0, 0, ang])
                translate([d_int/2 - 0.2, -ranura_ancho/2, ranura_inicio])
                    cube([ranura_profundidad + 0.5, ranura_ancho, ev_cruz_altura + 1]);
        }
    }
}

// Anclaje para fijar la tapa
module anclaje_tapa() {
    difference() {
        cylinder(h=anclaje_altura, d=anclaje_diametro, $fn=24);
        translate([0, 0, 4])
            cylinder(h=anclaje_altura, d=anclaje_agujero, $fn=16);
    }
}

// ============================================
// COMPONENTES
// ============================================

module marco_fuente() {
    translate([fuente_pos_x, fuente_pos_y, base_grosor])
        marco(fuente_largo, fuente_ancho, fuente_marco_altura, fuente_marco_grosor);
}

module marco_rpi() {
    translate([rpi_pos_x, rpi_pos_y, base_grosor])
        marco(rpi_carcasa_largo, rpi_carcasa_ancho, rpi_marco_altura, rpi_marco_grosor);
}

module separadores_rele() {
    d_piloto = 2.5;
    profundidad = 8;
    
    posiciones = [
        [rele_offset_x, rele_offset_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y],
        [rele_offset_x, rele_offset_y + rele_agujeros_y],
        [rele_offset_x + rele_agujeros_x, rele_offset_y + rele_agujeros_y]
    ];
    for (pos = posiciones) {
        translate([rele_pos_x + pos[0], rele_pos_y + pos[1], base_grosor])
            separador_roscable(diametro_separador, altura_separador, d_piloto, profundidad);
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

module anclajes_tapa() {
    // 4 anclajes en las esquinas
    offset = 10;
    posiciones = [
        [offset, offset],
        [base_largo - offset, offset],
        [offset, base_ancho - offset],
        [base_largo - offset, base_ancho - offset]
    ];
    for (pos = posiciones) {
        translate([pos[0], pos[1], base_grosor])
            anclaje_tapa();
    }
}

// ============================================
// MODELO PRINCIPAL
// ============================================

module base_completa() {
    // Base con agujeros de ventilación para ahorrar filamento
    difference() {
        base_redondeada(base_largo, base_ancho, base_grosor, radio_esquinas);
        
        // Agujeros de ventilación/ahorro en zonas vacías
        translate([rele_pos_x + rele_largo + 20, margen + 10, -1])
            cylinder(h=base_grosor+2, d=25, $fn=6);  // hexagonal
    }
    
    // Componentes
    marco_fuente();
    marco_rpi();
    separadores_rele();
    soporte_electrovalvula();
    anclajes_tapa();
}

base_completa();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔════════════════════════════════════════════════╗");
echo("║   BASE - SOPORTE KINKMATIC                     ║");
echo("╠════════════════════════════════════════════════╣");
echo(str("║ Dimensiones: ", base_largo, " x ", base_ancho, " x ", base_grosor, " mm"));
echo(str("║ Alto total: ", base_grosor + max(ev_hembra_altura, anclaje_altura, fuente_marco_altura), " mm"));
echo("╠════════════════════════════════════════════════╣");
echo("║ Componentes:                                   ║");
echo(str("║  • Fuente: ", fuente_largo, " x ", fuente_ancho, " mm"));
echo(str("║  • RPi carcasa: ", rpi_carcasa_largo, " x ", rpi_carcasa_ancho, " mm"));
echo(str("║  • Relés: ", rele_largo, " x ", rele_ancho, " mm"));
echo(str("║  • E.V.: hembras ", ev_hembra_altura, "mm, Ø", ev_pata_diametro, "mm"));
echo("╚════════════════════════════════════════════════╝");
