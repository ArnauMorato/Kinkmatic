/*
 * Adaptador Directo - Electroválvula a NATO
 * - Lado A: Hembra rosca agua 26mm (G3/4" BSP)
 * - Lado B: Hembra rosca NATO 40mm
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
// PARÁMETROS - ROSCA NATO 40mm (hembra)
// ============================================
nato_diametro = 40.5;          // Diámetro interior rosca hembra NATO
nato_profundidad = 15;         // Profundidad de la rosca
nato_paso = 3.629;             // Paso de rosca NATO (1/7")
nato_pared = 4;                // Grosor de pared

// ============================================
// PARÁMETROS GENERALES
// ============================================
paso_interior = 18;            // Diámetro del conducto interior
separador = 8;                 // Separación central entre roscas

// ============================================
// Rosca interior (hembra) simplificada pero visible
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
// MODELO PRINCIPAL
// ============================================
module adaptador_directo() {
    
    d_cuerpo_agua = agua_diametro + agua_pared * 2;
    d_cuerpo_nato = nato_diametro + nato_pared * 2;
    d_cuerpo_max = max(d_cuerpo_agua, d_cuerpo_nato);
    
    altura_total = agua_profundidad + separador + nato_profundidad;
    
    difference() {
        union() {
            // Cuerpo lado agua
            cylinder(h=agua_profundidad + separador/2, d=d_cuerpo_agua);
            
            // Transición al diámetro NATO
            translate([0, 0, agua_profundidad + separador/2 - 1])
                cylinder(h=2, d1=d_cuerpo_agua, d2=d_cuerpo_nato);
            
            // Cuerpo lado NATO
            translate([0, 0, agua_profundidad + separador/2])
                cylinder(h=nato_profundidad + separador/2, d=d_cuerpo_nato);
        }
        
        // === HUECO ROSCA HEMBRA AGUA (abajo) ===
        translate([0, 0, -1])
            cylinder(h=agua_profundidad + 1, d=agua_diametro + 0.3);
        
        // Surcos de rosca hembra agua
        rosca_hembra(agua_diametro + 0.3, agua_paso, agua_profundidad);
        
        // Chaflán entrada agua
        translate([0, 0, -0.5])
            cylinder(h=2, d1=agua_diametro + 3, d2=agua_diametro);
        
        // === HUECO ROSCA HEMBRA NATO (arriba) ===
        translate([0, 0, agua_profundidad + separador])
            cylinder(h=nato_profundidad + 1, d=nato_diametro + 0.3);
        
        // Surcos de rosca hembra NATO
        translate([0, 0, agua_profundidad + separador])
            rosca_hembra(nato_diametro + 0.3, nato_paso, nato_profundidad);
        
        // Chaflán entrada NATO
        translate([0, 0, altura_total - 1])
            cylinder(h=2, d1=nato_diametro, d2=nato_diametro + 3);
        
        // === CONDUCTO INTERIOR ===
        translate([0, 0, agua_profundidad - 2])
            cylinder(h=separador + 4, d=paso_interior);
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
echo(str("║   Rosca HEMBRA NATO: Ø", nato_diametro, "mm"));
echo(str("║   Profundidad: ", nato_profundidad, "mm"));
echo(str("║ Paso interior: Ø", paso_interior, "mm"));
echo("╚══════════════════════════════════════════════════╝");
