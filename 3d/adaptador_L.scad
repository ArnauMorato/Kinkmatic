/*
 * Adaptador en L - Electroválvula a NATO
 * - Lado A: Hembra rosca agua 26mm (G3/4" BSP)
 * - Lado B: Rosca NATO 40mm (macho exterior)
 */

// ============================================
// PARÁMETROS - ROSCA AGUA G3/4" (26mm)
// ============================================
// Rosca hembra interior para entrada de electroválvula
agua_diametro_ext = 26.5;      // Diámetro exterior de la rosca macho que entra
agua_diametro_int = 24;        // Diámetro interior del paso
agua_profundidad = 15;         // Profundidad de la rosca hembra
agua_paso = 1.814;             // Paso de rosca (14 TPI)
agua_pared = 3;                // Grosor de pared alrededor de la rosca

// ============================================
// PARÁMETROS - ROSCA NATO 40mm
// ============================================
// Rosca macho exterior para conexión NATO
nato_diametro_ext = 40;        // Diámetro exterior de la rosca
nato_diametro_int = 36;        // Diámetro interior
nato_longitud = 20;            // Longitud del macho roscado
nato_paso = 3.629;             // Paso de rosca NATO (1/7")

// ============================================
// PARÁMETROS - CODO
// ============================================
codo_radio = 20;               // Radio interior del codo
paso_diametro = 20;            // Diámetro del paso interior

// ============================================
// MÓDULOS
// ============================================

// Rosca helicoidal simplificada (perfil triangular)
module rosca_exterior(diametro, paso, longitud, profundidad_hilo=1) {
    difference() {
        cylinder(h=longitud, d=diametro, $fn=64);
        
        // Crear surcos helicoidales
        for (i = [0 : paso : longitud]) {
            translate([0, 0, i])
                linear_extrude(height=paso*0.6, twist=0)
                    difference() {
                        circle(d=diametro + 1, $fn=64);
                        circle(d=diametro - profundidad_hilo*2, $fn=64);
                    }
        }
    }
}

// Rosca interior (hembra) - surcos en el interior
module rosca_interior(diametro, paso, longitud, profundidad_hilo=1) {
    // Los surcos se hacen restando del cilindro hueco
    for (i = [0 : paso : longitud]) {
        translate([0, 0, i])
            rotate_extrude($fn=64)
                translate([diametro/2 - profundidad_hilo, 0, 0])
                    polygon([
                        [0, 0],
                        [profundidad_hilo*1.2, paso*0.3],
                        [profundidad_hilo*1.2, paso*0.7],
                        [0, paso]
                    ]);
    }
}

// Entrada hembra para rosca de agua
module entrada_agua() {
    difference() {
        // Cuerpo exterior
        cylinder(h=agua_profundidad, d=agua_diametro_ext + agua_pared*2, $fn=64);
        
        // Hueco interior con rosca
        translate([0, 0, -1])
            cylinder(h=agua_profundidad + 2, d=agua_diametro_ext, $fn=64);
        
        // Surcos de rosca interior (simplificados)
        rosca_interior(agua_diametro_ext, agua_paso, agua_profundidad, 0.8);
    }
}

// Salida macho con rosca NATO
module salida_nato() {
    // Cuerpo con rosca exterior
    difference() {
        union() {
            // Base/collar
            cylinder(h=5, d=nato_diametro_ext + 6, $fn=64);
            
            // Parte roscada
            translate([0, 0, 5])
                cylinder(h=nato_longitud, d=nato_diametro_ext, $fn=64);
        }
        
        // Paso interior
        translate([0, 0, -1])
            cylinder(h=nato_longitud + 7, d=paso_diametro, $fn=64);
    }
    
    // Añadir perfil de rosca exterior (simplificado)
    translate([0, 0, 5]) {
        difference() {
            cylinder(h=nato_longitud, d=nato_diametro_ext, $fn=64);
            cylinder(h=nato_longitud, d=nato_diametro_ext - 2, $fn=64);
            
            // Surcos helicoidales
            for (i = [0 : nato_paso : nato_longitud]) {
                translate([0, 0, i])
                    rotate_extrude($fn=64)
                        translate([nato_diametro_ext/2 - 1.5, 0, 0])
                            polygon([
                                [0, 0],
                                [2, nato_paso*0.4],
                                [2, nato_paso*0.6],
                                [0, nato_paso]
                            ]);
            }
        }
    }
}

// Codo de 90 grados
module codo_90() {
    rotate_extrude(angle=90, $fn=64)
        translate([codo_radio + paso_diametro/2, 0, 0])
            circle(d=paso_diametro + agua_pared*2, $fn=32);
}

// Paso interior del codo
module codo_90_interior() {
    rotate_extrude(angle=90, $fn=64)
        translate([codo_radio + paso_diametro/2, 0, 0])
            circle(d=paso_diametro, $fn=32);
}

// ============================================
// MODELO PRINCIPAL
// ============================================

module adaptador_L() {
    difference() {
        union() {
            // Entrada agua (vertical, arriba)
            translate([0, 0, codo_radio + paso_diametro/2 + agua_pared])
                entrada_agua();
            
            // Codo
            translate([codo_radio + paso_diametro/2, 0, codo_radio + paso_diametro/2 + agua_pared])
                rotate([0, 90, 0])
                    rotate([0, 0, -90])
                        codo_90();
            
            // Salida NATO (horizontal)
            translate([codo_radio + paso_diametro/2 + agua_pared, 0, 0])
                rotate([-90, 0, 0])
                    rotate([0, 90, 0])
                        salida_nato();
        }
        
        // Paso interior completo
        // Vertical
        translate([0, 0, codo_radio + paso_diametro/2])
            cylinder(h=agua_profundidad + agua_pared + 5, d=paso_diametro, $fn=64);
        
        // Codo interior
        translate([codo_radio + paso_diametro/2, 0, codo_radio + paso_diametro/2 + agua_pared])
            rotate([0, 90, 0])
                rotate([0, 0, -90])
                    codo_90_interior();
        
        // Horizontal
        translate([codo_radio + paso_diametro/2, 0, 0])
            rotate([0, 90, 0])
                cylinder(h=nato_longitud + 10, d=paso_diametro, $fn=64);
    }
}

// Versión simplificada más robusta
module adaptador_L_simple() {
    difference() {
        union() {
            // Bloque principal en L
            hull() {
                // Parte vertical (entrada agua)
                translate([0, 0, 0])
                    cylinder(h=agua_profundidad + 10, d=agua_diametro_ext + agua_pared*2, $fn=64);
                
                // Esquina
                translate([20, 0, 0])
                    cylinder(h=10, d=agua_diametro_ext + agua_pared*2, $fn=64);
            }
            
            // Parte horizontal (salida NATO)
            translate([20, 0, 0])
                rotate([0, 90, 0])
                    translate([0, 0, 0]) {
                        // Collar
                        cylinder(h=8, d=nato_diametro_ext + 6, $fn=64);
                        // Parte roscada NATO
                        translate([0, 0, 8])
                            cylinder(h=nato_longitud, d=nato_diametro_ext, $fn=64);
                    }
        }
        
        // Hueco rosca agua (hembra) - entrada vertical
        translate([0, 0, agua_profundidad + 10 - agua_profundidad + 1])
            cylinder(h=agua_profundidad + 1, d=agua_diametro_ext + 0.5, $fn=64);
        
        // Paso interior vertical
        translate([0, 0, -1])
            cylinder(h=agua_profundidad + 15, d=paso_diametro, $fn=64);
        
        // Paso interior horizontal
        translate([20, 0, 0])
            rotate([0, 90, 0])
                translate([0, 0, -25])
                    cylinder(h=nato_longitud + 35, d=paso_diametro, $fn=64);
        
        // Conexión diagonal interior (esquina redondeada)
        translate([10, 0, 5])
            sphere(d=paso_diametro + 5, $fn=32);
    }
    
    // Añadir perfil de rosca NATO (exterior, simplificado)
    translate([20, 0, 0])
        rotate([0, 90, 0])
            translate([0, 0, 8])
                difference() {
                    cylinder(h=nato_longitud, d=nato_diametro_ext, $fn=64);
                    cylinder(h=nato_longitud, d=nato_diametro_ext - 3, $fn=64);
                    
                    // Surcos de rosca
                    for (i = [0 : nato_paso : nato_longitud]) {
                        translate([0, 0, i])
                            difference() {
                                cylinder(h=nato_paso*0.5, d=nato_diametro_ext + 1, $fn=64);
                                cylinder(h=nato_paso*0.5, d=nato_diametro_ext - 2, $fn=64);
                            }
                    }
                }
}

// Renderizar versión simple
// Orientado con la base del collar NATO en Z=0
adaptador_L_simple();

// ============================================
// INFORMACIÓN
// ============================================
echo("╔════════════════════════════════════════════════╗");
echo("║   ADAPTADOR EN L - AGUA A NATO                 ║");
echo("╠════════════════════════════════════════════════╣");
echo("║ Entrada (arriba):                              ║");
echo(str("║   Rosca hembra agua: Ø", agua_diametro_ext, "mm (G3/4\")"));
echo(str("║   Profundidad: ", agua_profundidad, "mm"));
echo("║ Salida (lateral):                              ║");
echo(str("║   Rosca macho NATO: Ø", nato_diametro_ext, "mm"));
echo(str("║   Longitud: ", nato_longitud, "mm"));
echo("║ Paso interior: Ø20mm                           ║");
echo("╚════════════════════════════════════════════════╝");
