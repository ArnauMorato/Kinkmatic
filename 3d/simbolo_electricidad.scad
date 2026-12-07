/*
 * Símbolo ELECTRICIDAD - placa cuadrada con marco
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

// Rayo
module simbolo_rayo() {
    translate([lado/2, lado/2, grosor_base])
        linear_extrude(grosor_relieve)
            polygon([
                [ 1.5,  10],
                [-5.5,  1],
                [-1.0,  1],
                [-3.5, -10],
                [ 5.5,  0],
                [ 0.5,  0]
            ]);
}

placa_redondeada(lado, grosor_base, radio);
marco();
simbolo_rayo();
