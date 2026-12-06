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
    // Lado derecho, centrado en altura
    translate([tapa_largo, tapa_ancho / 2, pared_altura / 2])
        rotate([0, 90, 0])
            cylinder(h=pared_grosor * 2, d=agujero_lateral_diametro, center=true, $fn=48);
}

module agujeros_valvula() {
    // A la altura de los soportes de la válvula
    altura_agujero = ev_hembra_altura / 2 + 4;
    
    // Dos agujeros para las salidas de la válvula
    translate([tapa_largo, ev_pos_y - 15, altura_agujero])
        rotate([0, 90, 0])
            cylinder(h=pared_grosor * 2, d=agujero_valvula_diametro, center=true, $fn=32);
    
    translate([tapa_largo, ev_pos_y + 15, altura_agujero])
        rotate([0, 90, 0])
            cylinder(h=pared_grosor * 2, d=agujero_valvula_diametro, center=true, $fn=32);
}

module ranuras_solapas() {
    // Ranuras en los BORDES que coinciden con las solapas de la base
    // Las ranuras atraviesan las paredes para permitir que las solapas encajen
    
    solapa_largo_base = 15;
    solapa_grosor_base = 3;
    solapa_pestana_base = 2;
    holgura = 0.5;
    
    ranura_x = solapa_largo_base + holgura * 2;
    ranura_y = solapa_grosor_base + solapa_pestana_base + holgura;
    ranura_z = 12;  // altura de la ranura
    
    // Borde inferior - izquierda (coincide con base)
    translate([margen + 40 - holgura, -1, 0])
        cube([ranura_x, pared_grosor + 2, ranura_z]);
    
    // Borde inferior - derecha (coincide con base)
    translate([tapa_largo - ev_zona_lado - margen - 30 - holgura, -1, 0])
        cube([ranura_x, pared_grosor + 2, ranura_z]);
    
    // Borde superior - izquierda (coincide con base)
    translate([margen + 40 - holgura, tapa_ancho - pared_grosor - 1, 0])
        cube([ranura_x, pared_grosor + 2, ranura_z]);
    
    // Borde superior - derecha (coincide con base)
    translate([tapa_largo - margen - 60 - holgura, tapa_ancho - pared_grosor - 1, 0])
        cube([ranura_x, pared_grosor + 2, ranura_z]);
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
        ranuras_solapas();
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
echo(str("║  • Botón power: Ø", boton_diametro, "mm (esquina)"));
echo(str("║  • Lateral: Ø", agujero_lateral_diametro, "mm"));
echo(str("║  • Válvula: 2x Ø", agujero_valvula_diametro, "mm"));
echo("║  • 6 ranuras para solapas mecánicas            ║");
echo("║  • Rejilla ventilación                         ║");
echo("╚════════════════════════════════════════════════╝");
