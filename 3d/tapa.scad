/*
 * TAPA - Carcasa superior para Kinkmatic
 * Se engancha a la base con solapas mecánicas
 */

// ============================================
// PARÁMETROS (deben coincidir con la base)
// ============================================
fuente_largo = 130;
fuente_ancho = 99;
fuente_marco_grosor = 3;
rpi_carcasa_largo = 95;
rpi_carcasa_ancho = 64;
rpi_marco_grosor = 2;
rele_ancho = 50;
separacion = 10;
margen = 8;

ev_pata_diametro = 7.2;
ev_hembra_diametro_ext = ev_pata_diametro + 5;
ev_patas_distancia = 25;
ev_zona_lado = ev_patas_distancia + ev_hembra_diametro_ext + 4;
ev_hembra_altura = 25;

fuente_zona_largo = fuente_largo + fuente_marco_grosor * 2;
fuente_zona_ancho = fuente_ancho + fuente_marco_grosor * 2;
rpi_zona_largo = rpi_carcasa_largo + rpi_marco_grosor * 2;
rpi_zona_ancho = rpi_carcasa_ancho + rpi_marco_grosor * 2;

tapa_largo = fuente_zona_largo + separacion + rpi_zona_largo + margen * 2;
tapa_ancho = fuente_zona_ancho + separacion + max(rele_ancho, ev_zona_lado) + margen * 2;

// E.V. posición (debe coincidir con base)
ev_pos_x = tapa_largo - margen - ev_zona_lado/2 - 2;
ev_pos_y = margen + ev_zona_lado/2;

// ============================================
// PARÁMETROS - TAPA
// ============================================
pared_altura = 90;        // 9cm de alto
pared_grosor = 2.5;
tapa_grosor = 3;
radio_esquinas = 3;

// Tolerancia para encaje
tolerancia = 0.4;

// Solapas (dimensiones de la base + tolerancia)
solapa_largo = 15;
solapa_alto = 8;
solapa_grosor = 3;
solapa_pestana = 2;

// Ranuras para las solapas
ranura_largo = solapa_largo + tolerancia * 2;
ranura_alto = solapa_alto + solapa_pestana + tolerancia;
ranura_profundidad = solapa_grosor + solapa_pestana + tolerancia;

// Botón de power
boton_diametro = 16;
boton_tolerancia = 0.3;

// Agujero lateral (manguera/cable)
agujero_lateral_diametro = 27;

// Agujeros para válvula
agujero_valvula_diametro = 12;

// Ranuras adicionales (4 ranuras de 16x10mm en línea)
ranura_ancho = 16;
ranura_alto_vent = 10;
ranura_cantidad = 4;
ranura_separacion = 8;

// ============================================
// MÓDULOS
// ============================================

module tapa_redondeada(largo, ancho, alto, radio) {
    hull() {
        for (x = [radio, largo-radio], y = [radio, ancho-radio])
            translate([x, y, 0]) cylinder(h=alto, r=radio, $fn=24);
    }
}

module paredes() {
    difference() {
        tapa_redondeada(tapa_largo, tapa_ancho, pared_altura, radio_esquinas);
        translate([pared_grosor, pared_grosor, -1])
            tapa_redondeada(tapa_largo - pared_grosor*2, 
                            tapa_ancho - pared_grosor*2, 
                            pared_altura + 2, 
                            max(0.5, radio_esquinas - pared_grosor/2));
    }
}

module tapa_superior() {
    translate([0, 0, pared_altura])
        tapa_redondeada(tapa_largo, tapa_ancho, tapa_grosor, radio_esquinas);
}

module agujero_boton() {
    // Esquina superior derecha de la tapa
    pos_x = tapa_largo - 25;
    pos_y = tapa_ancho - 25;
    
    translate([pos_x, pos_y, pared_altura - 1])
        cylinder(h=tapa_grosor + 2, d=boton_diametro + boton_tolerancia, $fn=48);
}

module agujero_lateral() {
    // Lateral frontal (Y=0), alineado con la posición de las patas de la E.V.
    // Centro 5mm por debajo del final del soporte (ev_hembra_altura - 5)
    translate([ev_pos_x, -1, ev_hembra_altura - 5])
        rotate([-90, 0, 0])
            cylinder(h=pared_grosor + 2, d=agujero_lateral_diametro, $fn=48);
}

module agujeros_valvula() {
    // Agujero centrado exactamente entre las patas de la E.V.
    // X = ev_pos_x (centro del cuadrado de patas, alineado con la base)
    // Z = altura de las patas del soporte (centro de las hembras)
    
    altura_agujero = ev_hembra_altura / 2;  // centro de las hembras
    
    // Agujero en el lateral Y=0, alineado con ev_pos_x
    translate([ev_pos_x, -1, altura_agujero])
        rotate([-90, 0, 0])
            cylinder(h=pared_grosor + 2, d=agujero_valvula_diametro, $fn=32);
}


module ventilacion() {
    // Rejilla de ventilación centrada
    vent_inicio_x = tapa_largo/2 - 40;
    vent_inicio_y = tapa_ancho/2 - 25;
    
    for (i = [0:6]) {
        translate([vent_inicio_x, vent_inicio_y + i * 8, pared_altura - 1])
            cube([80, 3, tapa_grosor + 2]);
    }
}

module ranuras_laterales() {
    // 4 ranuras de 16x10mm en vertical, una al lado de la otra
    // ranura_ancho = 16mm (ahora es la altura de cada ranura)
    // ranura_alto_vent = 10mm (ahora es el ancho de cada ranura)
    total_altura = ranura_cantidad * ranura_ancho + (ranura_cantidad - 1) * ranura_separacion;
    inicio_z = (pared_altura - total_altura) / 2;
    pos_y = tapa_ancho / 2;  // centradas en Y
    
    for (i = [0 : ranura_cantidad - 1]) {
        pos_z = inicio_z + i * (ranura_ancho + ranura_separacion);
        translate([-1, pos_y - ranura_alto_vent/2, pos_z])
            cube([pared_grosor + 2, ranura_alto_vent, ranura_ancho]);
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
        
        agujero_boton();
        agujero_lateral();
        agujeros_valvula();
        ventilacion();
        ranuras_laterales();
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
echo(str("║  • Botón power: Ø", boton_diametro, "mm (esquina)"));
echo(str("║  • Lateral: Ø", agujero_lateral_diametro, "mm"));
echo(str("║  • Válvula: 2x Ø", agujero_valvula_diametro, "mm"));
echo("║  • 4 ranuras laterales: 16x10mm                 ║");
echo("║  • Rejilla ventilación                         ║");
echo("╚════════════════════════════════════════════════╝");
