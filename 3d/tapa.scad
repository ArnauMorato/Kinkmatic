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
separacion = 4;  // Reducido
margen = 2;  // Mínimo para caber en cama 255x255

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
agujero_lateral_diametro = 35;

// Agujeros para válvula
agujero_valvula_diametro = 12;

// Ranuras adicionales (4 ranuras de 16x10mm en línea)
ranura_ancho = 16;
ranura_alto_vent = 10;
ranura_cantidad = 4;
ranura_separacion = 8;

// Conector IEC-320 C14 (chasis, macho de panel)
// Ranura estándar + agujeros M3 a 40mm de centro
iec_ranura_ancho = 28;
iec_ranura_alto = 21;
iec_tornillo_dist = 40;
iec_tornillo_diametro = 3.5;
iec_altura_centro = 50;  // altura del centro de la ranura (5cm)

// Posición fuente (igual que en la base)
fuente_pos_x = margen;
fuente_pos_y = tapa_ancho - margen - fuente_zona_ancho;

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
    // Centro a la altura exacta de los soportes (ev_hembra_altura)
    translate([ev_pos_x, -1, ev_hembra_altura])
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
    // 4 ranuras de 10mm ancho x 16mm alto, una al lado de otra
    // Por encima de 52mm (borde inferior a Z=53mm)
    total_ancho = ranura_cantidad * ranura_alto_vent + (ranura_cantidad - 1) * ranura_separacion;
    inicio_y = (tapa_ancho - total_ancho) / 2;
    altura_z = 53;  // borde inferior por encima de 52mm
    
    for (i = [0 : ranura_cantidad - 1]) {
        pos_y = inicio_y + i * (ranura_alto_vent + ranura_separacion);
        translate([-1, pos_y, altura_z])
            cube([pared_grosor + 2, ranura_alto_vent, ranura_ancho]);
    }
}

module ranura_iec() {
    // Ranura para conector IEC-320 C14 en la pared trasera (Y=tapa_ancho),
    // centrada en X sobre la zona de la fuente de alimentación
    centro_x = fuente_pos_x + fuente_zona_largo / 2;
    
    // Ranura rectangular del conector
    translate([centro_x - iec_ranura_ancho/2, tapa_ancho - pared_grosor - 1, iec_altura_centro - iec_ranura_alto/2])
        cube([iec_ranura_ancho, pared_grosor + 2, iec_ranura_alto]);
    
    // Agujeros de fijación (centros a 40mm)
    for (dx = [-iec_tornillo_dist/2, iec_tornillo_dist/2]) {
        translate([centro_x + dx, tapa_ancho - pared_grosor - 1, iec_altura_centro])
            rotate([-90, 0, 0])
                cylinder(h=pared_grosor + 2, d=iec_tornillo_diametro, $fn=24);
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
        ranura_iec();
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
echo(str("║  • IEC-320 C14: ", iec_ranura_ancho, "x", iec_ranura_alto, "mm + tornillos"));
echo("║  • Rejilla ventilación                         ║");
echo("╚════════════════════════════════════════════════╝");
