/*
 * Placa "Kinkmatic" para pegar en la tapa
 * - Fuente gótica Zainer Gotico-Antiqua
 * - Tamaño 28pt (doble del original 14pt)
 * - Dentro de un rectángulo con bordes redondeados
 */

$fn = 64;

tamano = 28;           // doble de 14pt
grosor = 2.5;          // espesor de la placa
texto = "Kinkmatic";
fuente = "Zainer:style=Gotico-Antiqua 96G";

// Márgenes internos alrededor del texto
margen_x = 6;
margen_y = 5;
radio = 4;

module texto_gotico() {
    linear_extrude(grosor + 0.5)
        text(texto, size=tamano, font=fuente, halign="center", valign="center");
}

module placa_redondeada(largo, ancho, alto, r) {
    hull() {
        for (x = [r, largo - r], y = [r, ancho - r])
            translate([x, y, 0])
                cylinder(h=alto, r=r);
    }
}

module placa_kinkmatic() {
    // Medir el texto aproximadamente
    // Ancho aproximado del texto gótico a 28pt
    texto_ancho = 145;
    texto_alto = 28;
    
    placa_largo = texto_ancho + margen_x * 2;
    placa_ancho = texto_alto + margen_y * 2;
    
    difference() {
        // Placa base con bordes redondeados
        placa_redondeada(placa_largo, placa_ancho, grosor, radio);
        
        // Bisel/borde decorativo sutil (opcional, deja relieve limpio)
    }
    
    // Texto en relieve sobre la placa
    translate([placa_largo / 2, placa_ancho / 2, 0])
        texto_gotico();
}

placa_kinkmatic();

echo("╔════════════════════════════════════════════════╗");
echo("║   PLACA KINKMATIC (para pegar en tapa)         ║");
echo("╠════════════════════════════════════════════════╣");
echo(str("║ Texto: ", texto));
echo(str("║ Tamaño: ", tamano, "pt (doble del original)"));
echo(str("║ Grosor: ", grosor, "mm"));
echo("║ Contenedor: rectángulo bordes redondeados      ║");
echo("╚════════════════════════════════════════════════╝");
