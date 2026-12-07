/*
 * Símbolo AIRE (soplido) - placa cuadrada con marco
 */

$fn = 64;

lado = 28;
grosor_base = 2;
grosor_relieve = 1.4;
marco = 2.2;
radio = 2.5;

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

// Una racha curva tipo soplido (de izquierda a derecha)
module racha(largo=12, grosor=1.6, curvatura=4) {
    // Cinta curva hecha con hull de círculos
    for (i = [0:0.2:1]) {
        hull() {
            translate([i * largo, sin(i * 180) * curvatura, 0])
                circle(d=grosor * (1.15 - i * 0.55));
            translate([(i + 0.2) * largo, sin((i + 0.2) * 180) * curvatura, 0])
                circle(d=grosor * (1.15 - (i + 0.2) * 0.55));
        }
    }
}

module simbolo_soplido() {
    translate([lado/2 - 1, lado/2, grosor_base]) {
        // Origen del soplo (boca / punto)
        linear_extrude(grosor_relieve)
            circle(d=4.2);

        // Tres rachas que salen hacia la derecha, abriéndose
        linear_extrude(grosor_relieve) {
            translate([2.2, 4.2, 0])
                rotate([0, 0, 18])
                    racha(largo=11, grosor=1.7, curvatura=2.8);

            translate([2.8, 0, 0])
                rotate([0, 0, 0])
                    racha(largo=12.5, grosor=1.9, curvatura=1.2);

            translate([2.2, -4.2, 0])
                rotate([0, 0, -18])
                    racha(largo=11, grosor=1.7, curvatura=2.8);
        }
    }
}

placa_redondeada(lado, grosor_base, radio);
marco();
simbolo_soplido();
