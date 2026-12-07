/*
 * Adaptador Directo - Electroválvula a NATO
 * - Lado A: Hembra rosca agua 26mm (G3/4" BSP)
 * - Lado B: Macho rosca NATO 40mm (exterior)
 * - Transición cónica suave a 30°
 */

$fn = 64;

// ============================================
// PARÁMETROS - ROSCA AGUA G3/4" (26mm)
// ============================================
agua_diametro = 26.5;          // Diámetro interior rosca hembra
agua_profundidad = 15;         // Profundidad de la rosca
agua_paso = 1.814;             // Paso de rosca (14 TPI)
agua_pared = 4;                // Grosor de pared

// ============================================
// PARÁMETROS - ROSCA NATO 40mm (macho exterior)
// ============================================
nato_diametro = 40;            // Diámetro exterior de la rosca
nato_base = 37;                // Diámetro base del hilo
nato_longitud = 18;            // Longitud del macho roscado
nato_paso = 3.629;             // Paso de rosca NATO (1/7")

// ============================================
// PARÁMETROS GENERALES
// ============================================
paso_interior = 18;            // Diámetro del conducto interior
angulo_transicion = 30;        // Grados de la abertura cónica

// ============================================
// Rosca interior (hembra)
// ============================================
module rosca_hembra(diametro, paso, longitud) {
    n_hilos = floor(longitud / paso);
    for (i = [1 : n_hilos - 1]) {
        translate([0, 0, i * paso])
            difference() {
                cylinder(h=paso * 0.4, d=diametro + 2);
                cylinder(h=paso * 0.4, d=diametro - 1.5);
            }
    }
}

// ============================================
// Rosca exterior (macho) NATO
// ============================================
module rosca_macho_nato() {
    n_hilos = floor(nato_longitud / nato_paso);
    
    cylinder(h=nato_longitud, d=nato_base);
    
    for (i = [0 : n_hilos - 1]) {
        translate([0, 0, i * nato_paso + nato_paso * 0.3])
            difference() {
                cylinder(h=nato_paso * 0.5, d=nato_diametro);
                translate([0, 0, -0.1])
                    cylinder(h=nato_paso * 0.5 + 0.2, d=nato_base - 0.5);
            }
    }
}

// ============================================
// MODELO PRINCIPAL
// ============================================
module adaptador_directo() {
    
    d_cuerpo_agua = agua_diametro + agua_pared * 2;  // ~34.5
    d_collar = nato_diametro + 6;                     // ~46
    
    // Altura de la transición cónica a 30°:
    // tan(30°) = (r_grande - r_pequeño) / h  =>  h = (r_grande - r_pequeño) / tan(30°)
    radio_diff = (d_collar - d_cuerpo_agua) / 2;
    altura_cono = radio_diff / tan(angulo_transicion);
    
    // Conducto interior también con cono suave
    d_paso_agua = paso_interior;
    d_paso_nato = paso_interior + 2;
    radio_diff_int = (d_paso_nato - d_paso_agua) / 2;
    altura_cono_int = max(altura_cono, radio_diff_int / tan(angulo_transicion));
    
    difference() {
        union() {
            // Cuerpo lado agua (hembra)
            cylinder(h=agua_profundidad, d=d_cuerpo_agua);
            
            // Transición cónica suave a 30°
            translate([0, 0, agua_profundidad])
                cylinder(h=altura_cono, d1=d_cuerpo_agua, d2=d_collar);
            
            // Collar corto antes de la rosca
            translate([0, 0, agua_profundidad + altura_cono])
                cylinder(h=3, d=d_collar);
            
            // Rosca NATO macho (exterior)
            translate([0, 0, agua_profundidad + altura_cono + 3])
                rosca_macho_nato();
        }
        
        // === HUECO ROSCA HEMBRA AGUA ===
        translate([0, 0, -1])
            cylinder(h=agua_profundidad + 1, d=agua_diametro + 0.3);
        
        rosca_hembra(agua_diametro + 0.3, agua_paso, agua_profundidad);
        
        // Chaflán entrada agua
        translate([0, 0, -0.5])
            cylinder(h=2, d1=agua_diametro + 3, d2=agua_diametro);
        
        // === CONDUCTO INTERIOR CON TRANSICIÓN ===
        // Paso recto desde el fondo de la rosca agua
        translate([0, 0, agua_profundidad - 2])
            cylinder(h=3, d=d_paso_agua);
        
        // Cono interior a 30°
        translate([0, 0, agua_profundidad + 1])
            cylinder(h=altura_cono_int, d1=d_paso_agua, d2=d_paso_nato);
        
        // Paso hasta el final de la rosca NATO
        translate([0, 0, agua_profundidad + 1 + altura_cono_int - 0.5])
            cylinder(h=altura_cono + 3 + nato_longitud + 5, d=d_paso_nato);
    }
}

adaptador_directo();

echo("╔══════════════════════════════════════════════════╗");
echo("║   ADAPTADOR DIRECTO - AGUA A NATO                ║");
echo("╠══════════════════════════════════════════════════╣");
echo("║ Lado A: Rosca HEMBRA agua Ø26.5mm                ║");
echo("║ Lado B: Rosca MACHO NATO Ø40mm                   ║");
echo(str("║ Transición cónica: ", angulo_transicion, "°"));
echo("╚══════════════════════════════════════════════════╝");
