/*
 * TAPA - Carcasa superior para Kinkmatic
 * Se ancla a la base con tornillos M3
 */

// ============================================
// IMPORTAR DIMENSIONES DE LA BASE
// ============================================

// Dimensiones de la base (deben coincidir con soporte_base.scad)
base_largo = 254;    // Se calculará automáticamente
base_ancho = 189;    // Se calculará automáticamente

// Recalcular desde parámetros base
fuente_largo = 130;
fuente_ancho = 99;
fuente_marco_grosor = 3;
rpi_carcasa_largo = 95;
rpi_carcasa_ancho = 64;
rpi_marco_grosor = 2;
rele_ancho = 50;
separacion = 8;
margen = 6;

ev_pata_diametro = 7.2;
ev_hembra_diametro_ext = ev_pata_diametro + 5;
ev_patas_distancia = 25;
ev_zona_lado = ev_patas_distancia + ev_hembra_diametro_ext + 4;
ev_hembra_altura = 25;

fila1_alto = max(fuente_ancho + fuente_marco_grosor*2, rpi_carcasa_ancho + rpi_marco_grosor*2);
fila2_alto = max(rele_ancho, ev_zona_lado);

tapa_largo = fuente_largo + fuente_marco_grosor*2 + separacion + rpi_carcasa_largo + rpi_marco_grosor*2 + margen*2;
tapa_ancho = fila1_alto + separacion + fila2_alto + margen*2;

// ============================================
// PARÁMETROS - TAPA
// ============================================
pared_altura = 90;        // 9cm de alto
pared_grosor = 2.5;
tapa_grosor = 3;
radio_esquinas = 3;

// Botón de power
boton_diametro = 16;
boton_tolerancia = 0.3;

// Agujero lateral (manguera/cable)
agujero_lateral_diametro = 27;

// Agujeros para válvula (a la altura de los soportes)
agujero_valvula_diametro = 12;  // Ajustar según tu válvula

// Anclajes (deben coincidir con la base)
anclaje_offset = 10;
anclaje_agujero = 3.5;    // Para tornillo M3 con holgura

// Posición E.V. (esquina inferior derecha de la base)
ev_pos_x = tapa_largo - margen - ev_zona_lado/2;
ev_pos_y = margen + ev_zona_lado/2;

// ============================================
// MÓDULOS
// ============================================

module tapa_superior_redondeada(largo, ancho, alto, radio) {
    hull() {
        for (x = [radio, largo-radio], y = [radio, ancho-radio])
            translate([x, y, 0]) cylinder(h=alto, r=radio, $fn=24);
    }
}

module paredes() {
    difference() {
        // Paredes exteriores
        tapa_superior_redondeada(tapa_largo, tapa_ancho, pared_altura, radio_esquinas);
        
        // Hueco interior
        translate([pared_grosor, pared_grosor, -1])
            tapa_superior_redondeada(tapa_largo - pared_grosor*2, 
                                      tapa_ancho - pared_grosor*2, 
                                      pared_altura + 2, 
                                      radio_esquinas - pared_grosor/2);
    }
}

module tapa_superior() {
    translate([0, 0, pared_altura])
        tapa_superior_redondeada(tapa_largo, tapa_ancho, tapa_grosor, radio_esquinas);
}

module agujero_boton() {
    // En una esquina de la tapa superior (esquina superior derecha)
    pos_x = tapa_largo - 25;
    pos_y = tapa_ancho - 25;
    
    translate([pos_x, pos_y, pared_altura - 1])
        cylinder(h=tapa_grosor + 2, d=boton_diametro + boton_tolerancia, $fn=48);
}

module agujero_lateral() {
    // En un costado (lado derecho, centrado en altura)
    pos_x = tapa_largo - pared_grosor/2;
    pos_y = tapa_ancho / 2;
    pos_z = pared_altura / 2;
    
    translate([pos_x, pos_y, pos_z])
        rotate([0, 90, 0])
            cylinder(h=pared_grosor + 2, d=agujero_lateral_diametro, center=true, $fn=48);
}

module agujeros_valvula() {
    // A la altura de los soportes de la válvula (en el costado derecho)
    altura_agujero = ev_hembra_altura / 2 + 4;  // +4 por el grosor de la base
    
    // Agujero 1 - cerca de la E.V.
    translate([tapa_largo - pared_grosor/2, ev_pos_y - 15, altura_agujero])
        rotate([0, 90, 0])
            cylinder(h=pared_grosor + 2, d=agujero_valvula_diametro, center=true, $fn=32);
    
    // Agujero 2 - para la otra salida
    translate([tapa_largo - pared_grosor/2, ev_pos_y + 15, altura_agujero])
        rotate([0, 90, 0])
            cylinder(h=pared_grosor + 2, d=agujero_valvula_diametro, center=true, $fn=32);
}

module agujeros_anclaje() {
    // 4 agujeros que coinciden con los anclajes de la base
    posiciones = [
        [anclaje_offset, anclaje_offset],
        [tapa_largo - anclaje_offset, anclaje_offset],
        [anclaje_offset, tapa_ancho - anclaje_offset],
        [tapa_largo - anclaje_offset, tapa_ancho - anclaje_offset]
    ];
    
    for (pos = posiciones) {
        translate([pos[0], pos[1], -1])
            cylinder(h=10, d=anclaje_agujero, $fn=24);
    }
}

module ventilacion() {
    // Rejilla de ventilación en la tapa superior
    vent_inicio_x = 30;
    vent_inicio_y = 30;
    vent_largo = 60;
    vent_ancho = 3;
    vent_separacion = 8;
    
    for (i = [0:5]) {
        translate([vent_inicio_x, vent_inicio_y + i * vent_separacion, pared_altura - 1])
            cube([vent_largo, vent_ancho, tapa_grosor + 2]);
    }
}

// ============================================
// MODELO PRINCIPAL
// ============================================

module tapa_completa() {
    difference() {
        union() {
            paredes();
            tapa_superior();
        }
        
        // Agujeros
        agujero_boton();
        agujero_lateral();
        agujeros_valvula();
        agujeros_anclaje();
        ventilacion();
    }
}

tapa_completa();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔════════════════════════════════════════════════╗");
echo("║   TAPA - CARCASA KINKMATIC                     ║");
echo("╠════════════════════════════════════════════════╣");
echo(str("║ Dimensiones: ", tapa_largo, " x ", tapa_ancho, " x ", pared_altura + tapa_grosor, " mm"));
echo("╠════════════════════════════════════════════════╣");
echo("║ Agujeros:                                      ║");
echo(str("║  • Botón power: Ø", boton_diametro, "mm (esquina sup.)"));
echo(str("║  • Lateral: Ø", agujero_lateral_diametro, "mm"));
echo(str("║  • Válvula: 2x Ø", agujero_valvula_diametro, "mm"));
echo("║  • 4x anclajes M3                              ║");
echo("╚════════════════════════════════════════════════╝");
