/*
 * Letras "Kinkmatic" para pegar en la tapa
 * - Fuente gótica Zainer Gotico-Antiqua (misma que antes)
 * - Tamaño 28pt (doble del original 14pt)
 * - Letras separadas para imprimir y pegar
 */

$fn = 64;

tamano = 28;           // doble de 14pt
grosor = 2.5;          // espesor para pegar
separacion_extra = 4;  // espacio extra entre letras
texto = "Kinkmatic";
fuente = "Zainer:style=Gotico-Antiqua 96G";

// Ancho aproximado de cada letra para espaciarlas
function ancho_letra(c) =
    (c == "i" || c == "l" || c == "t" || c == "f" || c == "j") ? tamano * 0.35 :
    (c == "m" || c == "w" || c == "M" || c == "W") ? tamano * 0.85 :
    tamano * 0.55;

module letra(c) {
    linear_extrude(grosor)
        text(c, size=tamano, font=fuente, halign="left", valign="baseline");
}

module letras_separadas() {
    n = len(texto);
    x = 0;
    for (i = [0 : n - 1]) {
        c = texto[i];
        // Acumular posiciones
        offset_x = sum_anchos(i);
        translate([offset_x, 0, 0])
            letra(c);
    }
}

function sum_anchos(hasta) =
    hasta <= 0 ? 0 :
    sum_anchos(hasta - 1) + ancho_letra(texto[hasta - 1]) + separacion_extra;

// Desplazar a Z=0 y Y>=0 para impresión
translate([0, 1, 0])
    letras_separadas();

echo("╔════════════════════════════════════════════════╗");
echo("║   LETRAS KINKMATIC (para pegar en tapa)        ║");
echo("╠════════════════════════════════════════════════╣");
echo(str("║ Texto: ", texto));
echo(str("║ Tamaño: ", tamano, "pt (doble del original)"));
echo(str("║ Grosor: ", grosor, "mm"));
echo("║ Fuente: Zainer Gotico-Antiqua                 ║");
echo("╚════════════════════════════════════════════════╝");
