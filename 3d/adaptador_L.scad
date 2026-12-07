/*
 * Adaptador en L - Electroválvula a NATO
 * - Lado A: Hembra rosca agua 26mm (G3/4" BSP)
 * - Lado B: Rosca NATO 40mm (macho exterior)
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
// PARÁMETROS - ROSCA NATO 40mm
// ============================================
nato_diametro = 40;            // Diámetro exterior de la rosca
nato_base = 37;                // Diámetro base del hilo
nato_longitud = 18;            // Longitud del macho roscado
nato_paso = 3.629;             // Paso de rosca NATO (1/7")

// ============================================
// PARÁMETROS GENERALES
// ============================================
paso_interior = 16;            // Diámetro del conducto
espesor_base = 6;              // Fondo cerrado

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
// Rosca exterior (macho) NATO simplificada pero visible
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
    
    // Punta redondeada
    translate([0, 0, nato_longitud])
        difference() {
            sphere(d=nato_base);
            translate([0, 0, -nato_base])
                cube(nato_base * 2, center=true);
            cylinder(h=nato_base, d=paso_interior);
        }
}

// ============================================
// MODELO PRINCIPAL
// ============================================
module adaptador_L() {
    
    d_cuerpo_agua = agua_diametro + agua_pared * 2;
    d_cuerpo_nato = nato_diametro + 10;
    altura = agua_profundidad + espesor_base;
    offset_nato = d_cuerpo_agua / 2 + 3;
    
    difference() {
        union() {
            // Cuerpo vertical (entrada agua)
            cylinder(h=altura, d=d_cuerpo_agua);
            
            // Esquina reforzada hacia NATO
            hull() {
                cylinder(h=espesor_base, d=d_cuerpo_agua);
                translate([offset_nato, 0, 0])
                    cylinder(h=espesor_base, d=d_cuerpo_nato);
            }
            
            // Collar de transición
            translate([offset_nato, 0, 0])
                rotate([0, 90, 0])
                    cylinder(h=6, d=d_cuerpo_nato);
            
            // Rosca NATO macho
            translate([offset_nato + 6, 0, 0])
                rotate([0, 90, 0])
                    rosca_macho_nato();
        }
        
        // === HUECO ROSCA HEMBRA (agua) ===
        translate([0, 0, espesor_base])
            cylinder(h=agua_profundidad + 1, d=agua_diametro + 0.3);
        
        // Surcos de rosca hembra
        translate([0, 0, espesor_base])
            rosca_hembra(agua_diametro + 0.3, agua_paso, agua_profundidad);
        
        // Chaflán entrada
        translate([0, 0, altura - 2])
            cylinder(h=3, d1=agua_diametro, d2=agua_diametro + 3);
        
        // === CONDUCTO INTERIOR ===
        // Vertical
        translate([0, 0, 2])
            cylinder(h=espesor_base, d=paso_interior);
        
        // Horizontal
        translate([-2, 0, espesor_base / 2])
            rotate([0, 90, 0])
                cylinder(h=offset_nato + 6 + nato_longitud + 20, d=paso_interior);
        
        // Esquina suavizada
        translate([offset_nato / 3, 0, espesor_base / 2 + 1])
            sphere(d=paso_interior + 2);
    }
}

adaptador_L();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔══════════════════════════════════════════════════╗");
echo("║   ADAPTADOR EN L - AGUA A NATO                   ║");
echo("╠══════════════════════════════════════════════════╣");
echo("║ Entrada (arriba):                                ║");
echo(str("║   Rosca HEMBRA agua: Ø", agua_diametro, "mm (G3/4\")"));
echo(str("║   Profundidad: ", agua_profundidad, "mm"));
echo("║ Salida (lateral):                                ║");
echo(str("║   Rosca MACHO NATO: Ø", nato_diametro, "mm"));
echo(str("║   Longitud: ", nato_longitud, "mm"));
echo(str("║ Paso interior: Ø", paso_interior, "mm"));
echo("║ Fondo: CERRADO                                   ║");
echo("╚══════════════════════════════════════════════════╝");
