/*
 * BASE - Soporte para componentes Kinkmatic
 * Optimizado para mínimo uso de filamento
 * Con solapas mecánicas para anclar la tapa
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
// PARÁMETROS - ELECTROVÁLVULA
// ============================================
ev_pata_diametro = 5.2 + 2;   // +2mm de hueco extra
ev_pata_tolerancia = 0.3;
ev_hembra_altura = 25;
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
margen = 8;
separacion = 10;
radio_esquinas = 3;

diametro_tornillo = 3;
diametro_separador = 6;
altura_separador = 8;

// Solapas mecánicas para la tapa
solapa_largo = 15;
solapa_alto = 8;
solapa_grosor = 3;
solapa_pestana = 2;  // pestaña que engancha la tapa

// Grosor de pared de la tapa (para posicionar solapas correctamente)
pared_grosor_tapa = 2.5;

// ============================================
// LAYOUT OPTIMIZADO
// ============================================

// Zona E.V.
ev_zona_lado = ev_patas_distancia + ev_hembra_diametro_ext + 4;

// Fila superior: Fuente y RPi lado a lado
fuente_zona_largo = fuente_largo + fuente_marco_grosor * 2;
fuente_zona_ancho = fuente_ancho + fuente_marco_grosor * 2;
rpi_zona_largo = rpi_carcasa_largo + rpi_marco_grosor * 2;
rpi_zona_ancho = rpi_carcasa_ancho + rpi_marco_grosor * 2;

// Dimensiones base
base_largo = fuente_zona_largo + separacion + rpi_zona_largo + margen * 2;
base_ancho = fuente_zona_ancho + separacion + max(rele_ancho, ev_zona_lado) + margen * 2;

// Posiciones - Fila superior
fuente_pos_x = margen;
fuente_pos_y = base_ancho - margen - fuente_zona_ancho;

rpi_pos_x = margen + fuente_zona_largo + separacion;
rpi_pos_y = base_ancho - margen - rpi_zona_ancho;

// Posiciones - Fila inferior
rele_pos_x = margen;
rele_pos_y = margen;

// E.V. en esquina inferior derecha, lo más cerca del borde
ev_pos_x = base_largo - margen - ev_zona_lado/2 - 2;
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

module marco(largo, ancho, altura, grosor) {
    difference() {
        cube([largo + grosor*2, ancho + grosor*2, altura]);
        translate([grosor, grosor, -1])
            cube([largo, ancho, altura + 2]);
    }
}

module separador_roscable(d_ext, altura, d_piloto, profundidad_piloto) {
    difference() {
        cylinder(h=altura, d=d_ext, $fn=24);
        translate([0, 0, altura - profundidad_piloto])
            cylinder(h=profundidad_piloto + 1, d=d_piloto, $fn=16);
    }
}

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
        
        for (ang = [45, 135, 225, 315]) {
            rotate([0, 0, ang])
                translate([d_int/2 - 0.2, -ranura_ancho/2, ranura_inicio])
                    cube([ranura_profundidad + 0.5, ranura_ancho, ev_cruz_altura + 1]);
        }
    }
}

// Solapa mecánica para enganchar la tapa (vertical, hacia arriba)
module solapa() {
    // Poste vertical con pestaña
    difference() {
        union() {
            // Poste
            cube([solapa_grosor, solapa_largo, solapa_alto]);
            // Pestaña hacia afuera (hacia el centro de la base)
            translate([solapa_grosor, 0, solapa_alto - solapa_pestana])
                cube([solapa_pestana, solapa_largo, solapa_pestana]);
        }
        // Bisel para facilitar inserción
        translate([solapa_grosor + solapa_pestana, -1, solapa_alto])
            rotate([-90, 0, 0])
                linear_extrude(solapa_largo + 2)
                    polygon([[0,0], [-solapa_pestana*1.5, 0], [0, solapa_pestana*1.5]]);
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

module solapas_tapa() {
    // 4 solapas en los BORDES EXTERIORES de la base
    
    // Borde inferior - izquierda
    translate([margen + 30, 0, base_grosor])
        rotate([0, 0, 90])
            solapa();
    
    // Borde inferior - derecha (antes de E.V.)
    translate([base_largo - ev_zona_lado - margen - 20, 0, base_grosor])
        rotate([0, 0, 90])
            solapa();
    
    // Borde superior - izquierda
    translate([margen + 30 + solapa_largo, base_ancho, base_grosor])
        rotate([0, 0, -90])
            solapa();
    
    // Borde superior - derecha
    translate([base_largo - margen - 40 + solapa_largo, base_ancho, base_grosor])
        rotate([0, 0, -90])
            solapa();
}

// ============================================
// MODELO PRINCIPAL
// ============================================

module base_completa() {
    // Base
    base_redondeada(base_largo, base_ancho, base_grosor, radio_esquinas);
    
    // Componentes
    marco_fuente();
    marco_rpi();
    separadores_rele();
    soporte_electrovalvula();
    
    // Solapas para la tapa
    solapas_tapa();
}

base_completa();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔════════════════════════════════════════════════╗");
echo("║   BASE - SOPORTE KINKMATIC                     ║");
echo("╠════════════════════════════════════════════════╣");
echo(str("║ Dimensiones: ", base_largo, " x ", base_ancho, " x ", base_grosor, " mm"));
echo(str("║ Alto total: ", base_grosor + max(ev_hembra_altura, fuente_marco_altura, solapa_alto), " mm"));
echo("╠════════════════════════════════════════════════╣");
echo("║ Componentes:                                   ║");
echo(str("║  • Fuente: marco ", fuente_largo, " x ", fuente_ancho, " mm"));
echo(str("║  • RPi carcasa: marco ", rpi_carcasa_largo, " x ", rpi_carcasa_ancho, " mm"));
echo(str("║  • Relés: ", rele_largo, " x ", rele_ancho, " mm"));
echo(str("║  • E.V.: hembras ", ev_hembra_altura, "mm, Ø", ev_pata_diametro, "mm"));
echo("║  • 6 solapas mecánicas para tapa               ║");
echo("╚════════════════════════════════════════════════╝");
