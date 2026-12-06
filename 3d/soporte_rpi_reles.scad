/*
 * Soporte para Raspberry Pi 3 Model B + Placa de 8 Relés + Electroválvula
 * VERSIÓN VERTICAL - Componentes uno encima del otro
 * Para impresora 3D (Creality)
 * 
 * Instrucciones:
 * 1. Renderiza con F6
 * 2. Exporta a STL con F7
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
// PARÁMETROS - PLACA DE RELÉS (MEDIDAS REALES)
// ============================================
rele_largo = 137;
rele_ancho = 50;
rele_agujeros_x = 132;    // distancia entre centros
rele_agujeros_y = 45;     // distancia entre centros
rele_offset_x = (rele_largo - rele_agujeros_x) / 2;  // 2.5mm
rele_offset_y = (rele_ancho - rele_agujeros_y) / 2;  // 2.5mm

// ============================================
// PARÁMETROS - ELECTROVÁLVULA
// ============================================
ev_pata_diametro = 5.2;
ev_pata_tolerancia = 0.3;  // holgura para encajar
ev_hembra_altura = 25;
ev_hembra_diametro_ext = ev_pata_diametro + 4;  // pared de 2mm
ev_patas_distancia = 25;   // distancia entre centros (cuadrado)

// Soporte en cruz de las patas
ev_cruz_grosor = 1.5;
ev_cruz_altura = 6;        // en los últimos 6mm
ev_cruz_tolerancia = 0.3;

// ============================================
// PARÁMETROS - BASE
// ============================================
base_grosor = 3;
margen = 10;
separacion = 15;           // entre componentes
radio_esquinas = 5;

// Montaje
diametro_tornillo = 3;     // M3
diametro_separador = 6;
altura_separador = 8;

// Agujeros de montaje en pared/caja
agujeros_montaje = true;
diametro_montaje = 4;

// ============================================
// CÁLCULOS AUTOMÁTICOS
// ============================================

// Dimensiones de la zona de electroválvula
ev_zona_lado = ev_patas_distancia + ev_hembra_diametro_ext + 6;

// El largo es el máximo de todos los componentes
base_largo = max(rpi_largo, rele_largo, ev_zona_lado) + (margen * 2);

// El ancho suma todos los componentes + separaciones
base_ancho = rpi_ancho + rele_ancho + ev_zona_lado + (separacion * 2) + (margen * 2);

// Posiciones de cada componente
rpi_pos_x = (base_largo - rpi_largo) / 2;
rpi_pos_y = margen;

rele_pos_x = (base_largo - rele_largo) / 2;
rele_pos_y = margen + rpi_ancho + separacion;

ev_pos_x = (base_largo - ev_patas_distancia) / 2;
ev_pos_y = margen + rpi_ancho + separacion + rele_ancho + separacion + ev_patas_distancia/2;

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

// Hembra individual para pata de electroválvula con ranuras para cruz
module hembra_pata() {
    d_int = ev_pata_diametro + ev_pata_tolerancia;
    d_ext = ev_hembra_diametro_ext;
    
    difference() {
        // Cilindro exterior
        cylinder(h=ev_hembra_altura, d=d_ext, $fn=48);
        
        // Agujero interior para la pata
        translate([0, 0, -1])
            cylinder(h=ev_hembra_altura+2, d=d_int, $fn=48);
        
        // Ranuras en cruz para el soporte (en los últimos 6mm = parte superior)
        ranura_ancho = ev_cruz_grosor + ev_cruz_tolerancia * 2;
        ranura_largo = d_ext + 2;
        ranura_inicio = ev_hembra_altura - ev_cruz_altura;
        
        // Ranura horizontal
        translate([-ranura_largo/2, -ranura_ancho/2, ranura_inicio])
            cube([ranura_largo, ranura_ancho, ev_cruz_altura + 1]);
        
        // Ranura vertical
        translate([-ranura_ancho/2, -ranura_largo/2, ranura_inicio])
            cube([ranura_ancho, ranura_largo, ev_cruz_altura + 1]);
    }
}

// Las 4 hembras para la electroválvula
module soporte_electrovalvula() {
    // 4 patas en cuadrado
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

module agujeros_montaje_pared() {
    if (agujeros_montaje) {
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
    translate([pos_x, pos_y, base_grosor - 0.4]) {
        difference() {
            cube([largo, ancho, 0.6]);
            translate([1.5, 1.5, -0.5])
                cube([largo-3, ancho-3, 2]);
        }
    }
}

module contorno_electrovalvula() {
    // Cuadrado indicando zona de electroválvula
    lado = ev_patas_distancia + ev_hembra_diametro_ext;
    translate([ev_pos_x - lado/2, ev_pos_y - lado/2, base_grosor - 0.4]) {
        difference() {
            cube([lado, lado, 0.6]);
            translate([1.5, 1.5, -0.5])
                cube([lado-3, lado-3, 2]);
        }
    }
}

module etiqueta(texto, x, y) {
    translate([x, y, base_grosor - 0.4])
        linear_extrude(0.6)
            text(texto, size=5, halign="center", font="Liberation Sans:style=Bold", $fn=32);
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
            
            // Hembras electroválvula
            soporte_electrovalvula();
        }
        
        // Agujeros de montaje en pared
        agujeros_montaje_pared();
    }
    
    // Contornos visuales
    color("blue") contorno_componente(rpi_largo, rpi_ancho, rpi_pos_x, rpi_pos_y);
    color("red") contorno_componente(rele_largo, rele_ancho, rele_pos_x, rele_pos_y);
    color("green") contorno_electrovalvula();
    
    // Etiquetas
    color("gray") etiqueta("RPi", rpi_pos_x + rpi_largo/2, rpi_pos_y + rpi_ancho + 3);
    color("gray") etiqueta("RELES", rele_pos_x + rele_largo/2, rele_pos_y + rele_ancho + 3);
    color("gray") etiqueta("VALVULA", ev_pos_x, ev_pos_y + ev_patas_distancia/2 + ev_hembra_diametro_ext/2 + 5);
}

// Renderizar
soporte_completo();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔═══════════════════════════════════════════╗");
echo("║   SOPORTE RPi + RELÉS + ELECTROVÁLVULA    ║");
echo("╠═══════════════════════════════════════════╣");
echo(str("║ Base: ", base_largo, " x ", base_ancho, " x ", base_grosor, " mm"));
echo(str("║ Alto total: ", base_grosor + ev_hembra_altura, " mm"));
echo("╠═══════════════════════════════════════════╣");
echo("║ Componentes:                              ║");
echo("║  • Raspberry Pi 3 Model B                 ║");
echo(str("║  • Placa relés: ", rele_largo, " x ", rele_ancho, " mm"));
echo(str("║  • Electroválvula: patas ", ev_pata_diametro, "mm, dist ", ev_patas_distancia, "mm"));
echo("╚═══════════════════════════════════════════╝");
