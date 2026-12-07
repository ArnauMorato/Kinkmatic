/*
 * Símbolo AIRE — soplido / viento
 * Réplica de la referencia del usuario:
 *   3 rachas, izquierdas alineadas, remolinos a la derecha
 *   superior↑  media↓(larga)  inferior↓
 */

$fn = 96;

lado = 28;
grosor_base = 2.0;
grosor_relieve = 1.5;
marco_w = 2.0;
radio = 2.5;
sw = 2.05;

module placa(l, h, r) {
    hull() for (x = [r, l-r], y = [r, l-r])
        translate([x, y, 0]) cylinder(h=h, r=r);
}

module marco() {
    difference() {
        placa(lado, grosor_base + 0.7, radio);
        translate([marco_w, marco_w, -0.1])
            placa(lado - 2*marco_w, grosor_base + 2, max(0.6, radio - 0.8));
    }
}

module cap(a, b, d=sw) {
    hull() {
        translate(a) circle(d=d);
        translate(b) circle(d=d);
    }
}

module arc_pts(c, r, a0, a1, d=sw, n=72) {
    da = a1 - a0;
    for (i = [0 : n - 1]) {
        t0 = a0 + da * i / n;
        t1 = a0 + da * (i + 1) / n;
        cap([c[0] + r*cos(t0), c[1] + r*sin(t0)],
            [c[0] + r*cos(t1), c[1] + r*sin(t1)], d);
    }
}

module gust(x0, y, len, rr, sense="up", turn=220) {
    cap([x0, y], [x0 + len, y]);
    if (sense == "up") {
        arc_pts([x0 + len, y + rr], rr, -90, -90 + turn);
    } else {
        arc_pts([x0 + len, y - rr], rr,  90,  90 - turn);
    }
}

module icono() {
    // Medidas pensadas para que los remolinos NO se crucen:
    //   media mucho más larga → su remolino queda a la derecha del inferior
    //   radios < separación vertical
    x0 = 5.0;
    cy = lado / 2;
    dy = 5.8;     // separación entre líneas

    translate([0, 0, grosor_base])
        linear_extrude(grosor_relieve) {
            // Superior: recta media, remolino ARRIBA casi cerrado
            gust(x0, cy + dy, 7.0, 2.85, "up",   265);

            // Media: la más larga, remolino ABAJO semicírculo
            gust(x0, cy,      12.2, 2.9, "down", 180);

            // Inferior: recta corta, remolino ABAJO abierto
            gust(x0, cy - dy, 6.2, 2.7, "down", 230);
        }
}

placa(lado, grosor_base, radio);
marco();
icono();
