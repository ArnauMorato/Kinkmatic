/*
 * Símbolo AIRE - placa cuadrada con marco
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

// Rachas de aire (tres arcos)
module simbolo_aire() {
    translate([lado/2, lado/2, grosor_base]) {
        for (i = [0:2]) {
            r = 5 + i * 3.2;
            rotate([0, 0, -25])
                translate([1, 0, 0])
                    linear_extrude(grosor_relieve)
                        difference() {
                            intersection() {
                                difference() {
                                    circle(r=r + 1.15);
                                    circle(r=r - 1.15);
                                }
                                translate([0, -r])
                                    square([r * 2, r * 2], center=true);
                            }
                            // Abrir un lado para aspecto de racha
                            translate([-r - 2, -2])
                                square([r * 0.55, r * 2 + 4]);
                        }
        }
        // Núcleo
        cylinder(h=grosor_relieve, d=3.5);
    }
}

placa_redondeada(lado, grosor_base, radio);
marco();
simbolo_aire();
