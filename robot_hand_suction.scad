// ROBOT HAND WITH SUCTION GRIP
// Generated from Spatial Constraint Matrix
// Materials: Carbon Fiber (CF), 3D Printed PETG, Silicone Rubber, PLA nails
// All dimensions in mm

// ============================================================================
// PARAMETERS FROM MATRIX
// ============================================================================

// Palm dimensions
palm_width = 90;
palm_length = 50;
palm_thickness = 18;
palm_hinge_y = 50;
palm_fold_angle = 15; // Shown at 15° cup for visualization

// Finger base positions (X, Y from matrix)
finger_bases = [
    [-40, 30, 5],    // Thumb (elevated Z)
    [-22, 55, 0],    // Index
    [0, 58, 0],      // Middle
    [20, 55, 0],     // Ring
    [38, 50, 0]      // Pinky
];

// Finger splay angles (degrees, outward from center)
finger_splay = [50, 5, 0, -5, -10];  // Thumb has opposition angle

// Nail extension (1/8 inch = 3.175mm)
nail_extension = 3.2;

// Suction hole diameters
suction_holes = [2.5, 2.0, 2.0, 1.8, 1.8];

// Rubber pad thickness
rubber_thickness = 2;

// ============================================================================
// COLORS FOR MATERIALS
// ============================================================================

cf_color = [0.15, 0.15, 0.15];      // Carbon fiber - dark gray
petg_color = [0.7, 0.75, 0.8];      // PETG - light gray
rubber_color = [0.3, 0.3, 0.35];    // Silicone rubber - dark
nail_color = [0.95, 0.9, 0.85];     // PLA nail - off-white/pink
air_channel_color = [0.2, 0.5, 0.8, 0.5]; // Blue transparent for air

// ============================================================================
// BASIC SHAPE MODULES
// ============================================================================

module finger_segment(length, diameter, material="petg", has_cf_core=false, cf_od=0, cf_id=0) {
    color_val = material == "cf" ? cf_color : petg_color;
    
    color(color_val)
    hull() {
        sphere(d=diameter);
        translate([0, 0, length])
            sphere(d=diameter * 0.9);
    }
    
    if (has_cf_core && cf_od > 0) {
        color(cf_color)
        translate([0, 0, -2])
        difference() {
            cylinder(h=length+4, d=cf_od, $fn=24);
            cylinder(h=length+6, d=cf_id, $fn=24);
        }
    }
}

module rubber_pad(width, length, thickness=2) {
    color(rubber_color)
    translate([-width/2, -length/2, 0])
    cube([width, length, thickness]);
}

module fingernail(width, length, thickness=1) {
    color(nail_color)
    hull() {
        translate([-width/2, 0, 0])
            cube([width, 0.1, thickness]);
        translate([0, length, thickness/2])
            scale([1, 1, 0.3])
            sphere(d=width, $fn=24);
    }
}

module suction_hole(diameter, depth=5) {
    translate([0, 0, -depth])
    cylinder(h=depth+1, d=diameter, $fn=16);
    translate([0, 0, -0.5])
    cylinder(h=1, d1=diameter+1, d2=diameter, $fn=16);
}

module air_channel(length, diameter=3) {
    color(air_channel_color)
    cylinder(h=length, d=diameter, $fn=12);
}

module joint_pin() {
    color([0.6, 0.6, 0.65])
    rotate([0, 90, 0])
    union() {
        cylinder(h=8, d=2, $fn=12);
        cylinder(h=2, d=3.8, $fn=6);
    }
}

// ============================================================================
// FINGER MODULES
// ============================================================================

module distal_phalanx(length, base_dia, tip_dia, nail_width, suction_dia) {
    color(petg_color)
    hull() {
        sphere(d=base_dia);
        translate([0, 0, length])
            sphere(d=tip_dia);
    }
    
    translate([0, -base_dia/2 - 0.5, length/2])
    rotate([90, 0, 0])
    rubber_pad(tip_dia * 0.8, length * 0.7, rubber_thickness);
    
    translate([0, tip_dia/2 - 1, length])
    rotate([70, 0, 0])
    fingernail(nail_width, nail_extension + 3, 1);
    
    translate([0, 0, length + 0.5])
    suction_hole(suction_dia);
    
    translate([0, 0, -2])
    air_channel(length + 2, suction_dia + 0.5);
}

module middle_phalanx(length, diameter, cf_od=0, cf_id=0) {
    has_cf = cf_od > 0;
    
    finger_segment(length, diameter, "petg", has_cf, cf_od, cf_id);
    
    translate([0, -diameter/2 - 0.5, length/2])
    rotate([90, 0, 0])
    rubber_pad(diameter * 0.75, length * 0.8, rubber_thickness);
    
    translate([-diameter/2 - 2, 0, 2])
    joint_pin();
    translate([-diameter/2 - 2, 0, length - 2])
    joint_pin();
}

module proximal_phalanx(length, diameter, cf_od=0, cf_id=0) {
    has_cf = cf_od > 0;
    
    finger_segment(length, diameter, "petg", has_cf, cf_od, cf_id);
    
    translate([0, -diameter/2 - 0.5, length/2])
    rotate([90, 0, 0])
    rubber_pad(diameter * 0.8, length * 0.85, rubber_thickness);
    
    translate([-diameter/2 - 2, 0, 2])
    joint_pin();
    translate([-diameter/2 - 2, 0, length - 2])
    joint_pin();
}

module metacarpal(length, diameter) {
    color(petg_color)
    finger_segment(length, diameter, "petg", false);
    
    translate([0, 0, length])
    color(petg_color)
    sphere(d=diameter * 1.1, $fn=24);
}

// ============================================================================
// COMPLETE FINGER ASSEMBLIES
// ============================================================================

module thumb(flexion=30) {
    metacarpal(15, 16);
    
    translate([0, 0, 15])
    rotate([-flexion, 0, 0]) {
        proximal_phalanx(20, 14, 10, 8);
        
        translate([0, 0, 20])
        rotate([-flexion * 0.7, 0, 0]) {
            distal_phalanx(18, 12, 10, 10, suction_holes[0]);
        }
    }
}

module index_finger(flexion=25) {
    metacarpal(22, 14);
    
    translate([0, 0, 22])
    rotate([-flexion, 0, 0]) {
        proximal_phalanx(30, 12, 8, 6);
        
        translate([0, 0, 30])
        rotate([-flexion, 0, 0]) {
            middle_phalanx(20, 10, 6, 4);
            
            translate([0, 0, 20])
            rotate([-flexion * 0.5, 0, 0]) {
                distal_phalanx(15, 9, 7, 8, suction_holes[1]);
            }
        }
    }
}

module middle_finger(flexion=20) {
    metacarpal(24, 15);
    
    translate([0, 0, 24])
    rotate([-flexion, 0, 0]) {
        proximal_phalanx(32, 13, 9, 7);
        
        translate([0, 0, 32])
        rotate([-flexion, 0, 0]) {
            middle_phalanx(22, 11, 7, 5);
            
            translate([0, 0, 22])
            rotate([-flexion * 0.5, 0, 0]) {
                distal_phalanx(16, 10, 8, 8, suction_holes[2]);
            }
        }
    }
}

module ring_finger(flexion=25) {
    metacarpal(22, 14);
    
    translate([0, 0, 22])
    rotate([-flexion, 0, 0]) {
        proximal_phalanx(28, 12, 8, 6);
        
        translate([0, 0, 28])
        rotate([-flexion, 0, 0]) {
            middle_phalanx(19, 10, 6, 4);
            
            translate([0, 0, 19])
            rotate([-flexion * 0.5, 0, 0]) {
                distal_phalanx(15, 9, 7, 8, suction_holes[3]);
            }
        }
    }
}

module pinky_finger(flexion=30) {
    metacarpal(18, 12);
    
    translate([0, 0, 18])
    rotate([-flexion, 0, 0]) {
        proximal_phalanx(22, 10, 6, 4);
        
        translate([0, 0, 22])
        rotate([-flexion, 0, 0]) {
            middle_phalanx(15, 8, 5, 3);
            
            translate([0, 0, 15])
            rotate([-flexion * 0.5, 0, 0]) {
                distal_phalanx(12, 7, 6, 6, suction_holes[4]);
            }
        }
    }
}

// ============================================================================
// PALM ASSEMBLY
// ============================================================================

module palm_base() {
    color(petg_color)
    difference() {
        hull() {
            translate([0, 0, 0])
            scale([0.85, 1, 1])
            cylinder(h=palm_thickness, d=palm_width * 0.8, $fn=48);
            
            translate([0, palm_length - 5, 0])
            cylinder(h=palm_thickness, d=palm_width, $fn=48);
        }
        
        translate([0, 5, palm_thickness/2])
        rotate([-90, 0, 0])
        cylinder(h=palm_length - 5, d=5, $fn=16);
        
        translate([0, -5, palm_thickness/2])
        rotate([-90, 0, 0])
        cylinder(h=15, d=6.5, $fn=24);
        
        for (angle = [45, 135, 225, 315]) {
            rotate([0, 0, angle])
            translate([20, 0, -1])
            cylinder(h=palm_thickness + 2, d=6.5, $fn=24);
        }
    }
    
    for (x_off = [-25, 25]) {
        translate([x_off, 5, palm_thickness/2])
        rotate([-90, 0, 0])
        color(cf_color)
        cylinder(h=palm_length - 10, d=4, $fn=12);
    }
}

module palm_articulating_section() {
    color(petg_color)
    rotate([palm_fold_angle, 0, 0])
    translate([0, 0, 0])
    hull() {
        translate([0, 0, 0])
        cylinder(h=palm_thickness * 0.8, d=palm_width, $fn=48);
        
        translate([0, 15, 0])
        cylinder(h=palm_thickness * 0.7, d=palm_width * 0.95, $fn=48);
    }
    
    color([0.5, 0.5, 0.55])
    translate([-palm_width/2, -2, palm_thickness/2])
    rotate([0, 90, 0])
    cylinder(h=palm_width, d=3, $fn=12);
}

module complete_palm() {
    palm_base();
    
    translate([0, palm_hinge_y, 0])
    palm_articulating_section();
}

// ============================================================================
// AIR SYSTEM VISUALIZATION
// ============================================================================

module air_fitting() {
    color([0.4, 0.4, 0.45])
    translate([0, -10, palm_thickness/2])
    rotate([-90, 0, 0]) {
        cylinder(h=8, d=8, $fn=24);
        translate([0, 0, 8])
        cylinder(h=12, d=6, $fn=24);
        for (z = [10, 14, 18]) {
            translate([0, 0, z])
            cylinder(h=1.5, d1=6, d2=7.5, $fn=24);
        }
    }
}

// ============================================================================
// COMPLETE HAND ASSEMBLY
// ============================================================================

module robot_hand() {
    complete_palm();
    air_fitting();
    
    translate(finger_bases[0])
    rotate([0, -40, finger_splay[0]])
    thumb(35);
    
    translate(finger_bases[1])
    rotate([0, 0, finger_splay[1]])
    index_finger(30);
    
    translate(finger_bases[2])
    rotate([0, 0, finger_splay[2]])
    middle_finger(25);
    
    translate(finger_bases[3])
    rotate([0, 0, finger_splay[3]])
    ring_finger(28);
    
    translate(finger_bases[4])
    rotate([0, 0, finger_splay[4]])
    pinky_finger(35);
}

// ============================================================================
// RENDER
// ============================================================================

$fn = 32;

robot_hand();
