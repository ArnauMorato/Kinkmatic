/*
 * Símbolo AIRE - icono de soplido/viento
 * Tres rachas horizontales con remolino al final
 */

$fn = 48;

lado = 28;
grosor_base = 2;
grosor_relieve = 1.4;
marco = 2.2;
radio = 2.5;
stroke = 2.0;  // grosor del trazo del icono

module placa_redondeada(l, h, r) {
    hull() {
        for (x = [r, l - r], y = [r, l - r])
            translate([x, y, 0])
                cylinder(h=h, r=r);
    }
}

module marco() {
    difference() {
        placa_redondeada(lado, grosor_base + 0.8, radio);
        translate([marco, marco, -0.1])
            placa_redondeada(lado - 2*marco, grosor_base + 2, max(0.8, radio - 1));
    }
}

// Segmento redondeado (cápsula) entre dos puntos
module segmento(p1, p2, d=stroke) {
    hull() {
        translate(p1) circle(d=d);
        translate(p2) circle(d=d);
    }
}

// Arco de círculo con trazo grueso (ángulos en grados)
module arco(cx, cy, r, a0, a1, d=stroke, pasos=24) {
    step = (a1 - a0) / pasos;
    for (i = [0:pasos - 1]) {
        ang1 = a0 + i * step;
        ang2 = a0 + (i + 1) * step;
        segmento(
            [cx + r * cos(ang1), cy + r * sin(ang1)],
            [cx + r * cos(ang2), cy + r * sin(ang2)],
            d
        );
    }
}

// Racha: línea horizontal + remolino
// dir_curl > 0 = remolino hacia arriba; < 0 = hacia abajo
module racha(largo_recto, r_curl, dir_curl=1, d=stroke) {
    // Tramo recto
    segmento([0, 0], [largo_recto, 0], d);

    // Centro del remolino al final de la línea
    cx = largo_recto;
    cy = dir_curl * r_curl;

    if (dir_curl > 0) {
        // Remolino hacia arriba: de derecha (0°) subiendo a izquierda (180°) y un poco más
        arco(cx, cy, r_curl, -90, 180, d, 28);
    } else {
        // Remolino hacia abajo: de derecha (0°) bajando a izquierda (-180°)
        arco(cx, cy, r_curl, 90, -180, d, 28);
    }
}

module simbolo_viento() {
    // Centrado en la placa, dejando margen al marco
    translate([6.2, lado/2, grosor_base])
        linear_extrude(grosor_relieve) {
            // Superior: remolino arriba
            translate([0, 5.8])
                racha(largo_recto=7.5, r_curl=3.2, dir_curl=1, d=stroke);

            // Media: más larga, remolino abajo
            translate([0, 0])
                racha(largo_recto=11.5, r_curl=3.6, dir_curl=-1, d=stroke);

            // Inferior: más corta, remolino abajo
            translate([0, -5.8])
                racha(largo_recto=6.5, r_curl=2.8, dir_curl=-1, d=stroke);
        }
}

placa_redondeada(lado, grosor_base, radio);
marco();
simbolo_viento();
