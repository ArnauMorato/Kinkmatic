/*
 * Adaptador Directo - Electroválvula a NATO
 * - Lado A: Hembra rosca agua 26mm (G3/4" BSP)
 * - Lado B: Macho rosca NATO 40mm (exterior)
 */

$fn = 48;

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
separador = 8;                 // Separación central / collar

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
    
    // Cilindro base
    cylinder(h=nato_longitud, d=nato_base);
    
    // Hilos de rosca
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
    
    d_cuerpo_agua = agua_diametro + agua_pared * 2;
    d_collar = nato_diametro + 8;
    
    altura_cuerpo = agua_profundidad + separador;
    
    difference() {
        union() {
            // Cuerpo lado agua (hembra)
            cylinder(h=altura_cuerpo, d=d_cuerpo_agua);
            
            // Collar de transición
            translate([0, 0, altura_cuerpo - 2])
                cylinder(h=4, d1=d_cuerpo_agua, d2=d_collar);
            
            translate([0, 0, altura_cuerpo])
                cylinder(h=4, d=d_collar);
            
            // Rosca NATO macho (exterior)
            translate([0, 0, altura_cuerpo + 4])
                rosca_macho_nato();
        }
        
        // === HUECO ROSCA HEMBRA AGUA (abajo) ===
        translate([0, 0, -1])
            cylinder(h=agua_profundidad + 1, d=agua_diametro + 0.3);
        
        // Surcos de rosca hembra agua
        rosca_hembra(agua_diametro + 0.3, agua_paso, agua_profundidad);
        
        // Chaflán entrada agua
        translate([0, 0, -0.5])
            cylinder(h=2, d1=agua_diametro + 3, d2=agua_diametro);
        
        // === CONDUCTO INTERIOR ===
        translate([0, 0, agua_profundidad - 2])
            cylinder(h=separador + 4 + nato_longitud + 5, d=paso_interior);
    }
}

adaptador_directo();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔══════════════════════════════════════════════════╗");
echo("║   ADAPTADOR DIRECTO - AGUA A NATO                ║");
echo("╠══════════════════════════════════════════════════╣");
echo("║ Lado A (abajo):                                  ║");
echo(str("║   Rosca HEMBRA agua: Ø", agua_diametro, "mm (G3/4\")"));
echo(str("║   Profundidad: ", agua_profundidad, "mm"));
echo("║ Lado B (arriba):                                 ║");
echo(str("║   Rosca MACHO NATO: Ø", nato_diametro, "mm"));
echo(str("║   Longitud: ", nato_longitud, "mm"));
echo(str("║ Paso interior: Ø", paso_interior, "mm"));
echo("╚══════════════════════════════════════════════════╝");
