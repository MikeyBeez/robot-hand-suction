// SUCTION ROBOT HAND - Parametric Design
// Based on 100_fingers architecture by Gilday et al.
// Added: suction channels, rubber pads, fingernails, air routing
// All dimensions in mm

// ============================================================================
// CONFIGURATION SYSTEM
// ============================================================================

// Joint types
JT_BASE = 0;      // Flat mount to palm
JT_1DOF = 1;      // Hinge joint
JT_2DOF = 2;      // Ball joint (MCP)
JT_TIP = 3;       // Fingertip with nail and suction

// Bone configuration indices
// [joint1, joint2, flex_pulley, ext_pulley, has_suction, has_rubber, has_nail, ligament]
CFG_J1 = 0;
CFG_J2 = 1;
CFG_FLEX = 2;
CFG_EXT = 3;
CFG_SUCTION = 4;
CFG_RUBBER = 5;
CFG_NAIL = 6;
CFG_LIG = 7;

// Finger bone configurations
// Metacarpal: base to 2DOF, pulleys, no suction/rubber/nail, ligament
// Proximal: 2DOF to 1DOF, pulleys, no suction, rubber pad, no nail, ligament  
// Intermediate: 1DOF to 1DOF, pulleys, no suction, rubber pad, no nail, ligament
// Distal: 1DOF to tip, no pulleys, suction hole, rubber pad, nail, no ligament

config_finger = [
    [JT_BASE, JT_2DOF, 1, 1, 0, 0, 0, 1],  // Metacarpal
    [JT_2DOF, JT_1DOF, 1, 1, 0, 1, 0, 1],  // Proximal
    [JT_1DOF, JT_1DOF, 1, 1, 0, 1, 0, 1],  // Intermediate
    [JT_1DOF, JT_TIP,  0, 0, 1, 1, 1, 0]   // Distal
];

config_thumb = [
    [JT_BASE, JT_2DOF, 1, 1, 0, 0, 0, 1],  // Metacarpal
    [JT_2DOF, JT_1DOF, 1, 1, 0, 1, 0, 1],  // Proximal
    [JT_1DOF, JT_TIP,  0, 0, 1, 1, 1, 0]   // Distal (thumb has no intermediate)
];

// ============================================================================
// GLOBAL PARAMETERS
// ============================================================================

$fs = 0.5;
$fa = 6;

// Hand configuration
n_fingers = 4;
n_thumbs = 1;
palm_curl = 45;  // 0=flat, 90=wrapped around cylinder

// Ligament parameters [width, thickness]
lig_params = [2.5, 0.6];

// Pulley parameters [length, inner_radius, thickness]
pulley_params = [5, 1.5, 1];

// Suction parameters
suction_dia = [2.5, 2.0, 2.0, 1.8, 1.8];  // Per finger
air_channel_dia = 3;

// Rubber pad thickness
rubber_thick = 2;

// Nail extension past fingertip
nail_extend = 3.2;  // 1/8 inch

// ============================================================================
// FINGER DIMENSIONS (from anthropometry)
// ============================================================================

// Bone lengths [meta, prox, inter, dist] per finger
bl_finger = [
    [22, 30, 20, 15],   // Index
    [24, 32, 22, 16],   // Middle (longest)
    [22, 28, 19, 15],   // Ring
    [18, 22, 15, 12]    // Pinky
];

// Thumb bone lengths [meta, prox, dist]
bl_thumb = [[15, 20, 18]];

// Joint diameters [base, mcp, pip, dip, tip] per finger
jd_finger = [
    [10, 14, 12, 10, 8],   // Index
    [11, 15, 13, 11, 9],   // Middle
    [10, 14, 12, 10, 8],   // Ring
    [8,  12, 10, 8,  6]    // Pinky
];

// Thumb joint diameters
jd_thumb = [[12, 16, 14, 12]];

// Bone widths (same structure as joint diameters)
w_finger = [
    [12, 16, 14, 12, 10],
    [13, 17, 15, 13, 11],
    [12, 16, 14, 12, 10],
    [10, 14, 12, 10, 8]
];

w_thumb = [[14, 20, 16, 14]];

// Finger positions on palm [x, y, z]
finger_origins = [
    [0, 0, -15],      // Index
    [0, 3, 0],        // Middle
    [0, 0, 15],       // Ring  
    [0, -3, 28]       // Pinky
];

// Finger angles [rx, ry, rz]
finger_angles = [
    [0, -8, 0],
    [0, 0, 0],
    [0, 8, 0],
    [0, 18, 0]
];

// Thumb position and angle
thumb_origin = [[5, 5, -35]];
thumb_angle = [[-20, -70, 0]];

// ============================================================================
// PRIMITIVE MODULES
// ============================================================================

// Quarter pipe for fillets (subtract from corners)
module quarter_pipe(h, r, center=false) {
    translate([0, 0, center ? -h/2 : 0])
    difference() {
        cube([r + 0.1, r + 0.1, h]);
        translate([0, 0, -0.1])
            cylinder(h + 0.2, r, r);
    }
}

// Pulley for tendon routing
module pulley(l, r_inner, thickness, center=true) {
    r_outer = r_inner + thickness;
    translate([0, 0, center ? -l/2 : 0])
    rotate([0, 90, 0])
    difference() {
        cylinder(l, r_outer, r_outer);
        translate([0, 0, -0.1])
            cylinder(l + 0.2, r_inner, r_inner);
        // Tendon groove
        translate([0, 0, -0.1])
            cylinder(l + 0.2, r_inner + 0.3, r_inner + 0.3);
    }
}

// Ligament (living hinge)
module ligament(length, width, thickness, angle) {
    rotate([0, 0, 180 - angle])
        cube([length, thickness, width]);
}

// Suction hole with chamfer
module suction_hole(dia, depth=8) {
    // Main hole
    translate([0, 0, -depth])
        cylinder(depth + 1, d=dia, $fn=24);
    // Entry chamfer for seal
    translate([0, 0, -0.5])
        cylinder(1, d1=dia + 1.5, d2=dia, $fn=24);
}

// Air channel through bone
module air_channel(length, dia) {
    cylinder(length, d=dia, $fn=16);
}

// Rubber grip pad
module rubber_pad(width, length, thickness) {
    color([0.3, 0.3, 0.35])
    translate([-width/2, 0, -length/2])
        cube([width, thickness, length]);
}

// Fingernail
module fingernail(width, length, thickness=1) {
    color([0.95, 0.9, 0.85])
    hull() {
        translate([-width/2, 0, 0])
            cube([width, 0.1, thickness]);
        translate([0, length * 0.7, thickness/2])
            scale([1, 1, 0.3])
            sphere(d=width, $fn=24);
    }
}

// ============================================================================
// JOINT MODULES
// ============================================================================

// 1DOF hinge joint (socket side)
module joint_1dof_socket(jd, w, lig) {
    difference() {
        intersection() {
            translate([0, jd/2, -w/2])
                cylinder(w, jd/2, jd/2);
            translate([-jd/2 - 1, -1, -w/2 - 1])
                cube([jd/2 + 1.1, jd + 2, w + 2]);
        }
        // Ligament slots
        translate([0, jd - 0.1, w/2 - lig[0]])
            cube([jd, lig[1] + 0.2, lig[0] + 0.1]);
        translate([0, jd - 0.1, -w/2 - 0.1])
            cube([jd, lig[1] + 0.2, lig[0] + 0.1]);
    }
}

// 1DOF hinge joint (ball side)  
module joint_1dof_ball(jd, w, lig) {
    intersection() {
        translate([0, jd/2, -w/2])
            cylinder(w, jd/2, jd/2);
        translate([-0.1, -1, -w/2 - 1])
            cube([jd/2 + 1.1, jd + 2, w + 2]);
    }
}

// 2DOF ball joint (socket)
module joint_2dof_socket(jd, w) {
    scale([1, 1, w * 0.8 / jd])
        sphere(d=jd, $fn=32);
}

// 2DOF ball joint (cup)
module joint_2dof_cup(jd, w, lig) {
    dr = w - w * sin(acos((w/2 - lig[0])/w));
    intersection() {
        translate([0, jd/2, -w/2])
            cylinder(w, jd/2 + dr, jd/2 + dr);
        translate([-jd/2 - dr - 1, 0, -w/2 - 1])
            cube([jd/2 + 1 + dr, jd, w + 2]);
    }
}

// Fingertip with suction
module fingertip(jd, w, suction_d, has_nail, nail_w) {
    difference() {
        union() {
            // Tip body
            hull() {
                translate([0, jd/2, -w/2])
                    cylinder(w, jd/2, jd/2);
                translate([jd * 0.8, jd/2, 0])
                    sphere(d=jd * 0.7, $fn=24);
            }
            // Nail bed
            if (has_nail) {
                translate([jd * 0.6, jd * 0.8, 0])
                    rotate([0, 0, 90])
                    fingernail(nail_w, nail_extend + 3, 1);
            }
        }
        // Suction hole
        translate([jd * 0.5, jd/2, 0])
            rotate([0, 90, 0])
            suction_hole(suction_d);
        // Air channel
        translate([-jd/2, jd/2, 0])
            rotate([0, 90, 0])
            air_channel(jd * 1.2, suction_d + 1);
    }
}

// ============================================================================
// BONE MODULE
// ============================================================================

module bone(config, bl, jd, w, lig, p, suction_d=2, finger_idx=0) {
    j1_type = config[CFG_J1];
    j2_type = config[CFG_J2];
    has_flex = config[CFG_FLEX];
    has_ext = config[CFG_EXT];
    has_suction = config[CFG_SUCTION];
    has_rubber = config[CFG_RUBBER];
    has_nail = config[CFG_NAIL];
    has_lig = config[CFG_LIG];
    
    jd1 = jd[0];
    jd2 = jd[1];
    w1 = w[0];
    w2 = w[1];
    
    difference() {
        union() {
            // Main bone body
            hull() {
                // Proximal end
                if (j1_type == JT_BASE) {
                    translate([0, 0, -w1/2])
                        cube([0.1, jd1, w1]);
                } else {
                    translate([jd1/2, jd1/2, -w1/2])
                        cylinder(w1, jd1/4, jd1/4);
                }
                // Distal end
                if (j2_type == JT_TIP) {
                    translate([bl - jd2/2, jd2/2, -w2/2])
                        cylinder(w2, jd2/3, jd2/3);
                } else {
                    translate([bl - jd2/2, jd2/2, -w2/2])
                        cylinder(w2, jd2/4, jd2/4);
                }
            }
            
            // Joint 1 geometry
            if (j1_type == JT_1DOF) {
                translate([jd1/2, 0, 0])
                    joint_1dof_socket(jd1, w1, lig);
            } else if (j1_type == JT_2DOF) {
                translate([jd1/2, jd1/2, 0])
                    joint_2dof_cup(jd1, w1, lig);
            }
            
            // Joint 2 geometry  
            if (j2_type == JT_1DOF) {
                translate([bl - jd2/2, 0, 0])
                    joint_1dof_ball(jd2, w2, lig);
            } else if (j2_type == JT_2DOF) {
                translate([bl - jd2/2, jd2/2, 0])
                    joint_2dof_socket(jd2, w2);
            } else if (j2_type == JT_TIP) {
                translate([bl - jd2, 0, 0])
                    fingertip(jd2, w2, suction_d, has_nail, w2 * 0.8);
            }
            
            // Flexor pulley (palm side)
            if (has_flex) {
                translate([jd1/2 + p[0], jd1 + p[2], 0])
                    pulley(p[0], p[1], p[2]);
                translate([bl - jd2/2 - 2*p[0], (jd1 + jd2)/2 + p[2], 0])
                    pulley(p[0], p[1], p[2]);
            }
            
            // Extensor pulley (back side)
            if (has_ext) {
                translate([jd1/2 + p[0], -p[2], 0])
                    rotate([180, 0, 0])
                    pulley(p[0], p[1], p[2]);
            }
            
            // Rubber pad
            if (has_rubber) {
                translate([bl/2, jd1 + rubber_thick/2, 0])
                    rubber_pad(min(w1, w2) * 0.7, bl * 0.6, rubber_thick);
            }
        }
        
        // Air channel through bone (for suction routing)
        if (has_suction || j2_type != JT_TIP) {
            translate([-1, (jd1 + jd2)/4, 0])
                rotate([0, 90, 0])
                air_channel(bl + 2, air_channel_dia);
        }
    }
    
    // Ligaments (living hinges)
    if (has_lig && j1_type != JT_BASE) {
        color([0.8, 0.75, 0.7])
        translate([jd1/2, jd1 - 0.1, w1/2 - lig[0]]) 
            ligament(jd1 * 1.5, lig[0], lig[1], palm_curl);
        translate([jd1/2, jd1 - 0.1, -w1/2])
            ligament(jd1 * 1.5, lig[0], lig[1], palm_curl);
    }
}

// ============================================================================
// FINGER ASSEMBLY (recursive)
// ============================================================================

module finger(config_list, bl_list, jd_list, w_list, lig, p, suction_d, finger_idx) {
    n_bones = len(config_list);
    
    // Generate bones recursively
    nested_bones(0, config_list, bl_list, jd_list, w_list, lig, p, suction_d, finger_idx);
}

module nested_bones(level, config_list, bl_list, jd_list, w_list, lig, p, suction_d, finger_idx) {
    // Calculate offset from previous bone
    offset = level == 0 ? [0, 0, 0] : 
             [bl_list[level-1] - jd_list[level]/2 + lig[1] * 2, 
              lig[1], 
              0];
    
    translate(offset) {
        rotate([0, 0, level == 0 ? 0 : -palm_curl * 0.3]) {
            bone(config_list[level], 
                 bl_list[level],
                 [jd_list[level], jd_list[level + 1]],
                 [w_list[level], w_list[level + 1]],
                 lig, p, suction_d, finger_idx);
            
            if (level < len(config_list) - 1) {
                nested_bones(level + 1, config_list, bl_list, jd_list, w_list, 
                            lig, p, suction_d, finger_idx);
            }
        }
    }
}

// ============================================================================
// PALM
// ============================================================================

module palm() {
    color([0.7, 0.75, 0.8])
    difference() {
        // Main palm body
        hull() {
            // Wrist end
            translate([0, -10, 0])
                cylinder(60, d1=35, d2=50, center=true);
            // Finger end  
            translate([0, 40, 0])
                cylinder(70, d=55, center=true);
        }
        
        // Finger mount slots
        for (i = [0:n_fingers-1]) {
            translate(finger_origins[i])
            rotate(finger_angles[i])
            rotate([0, 0, palm_curl])
                translate([0, jd_finger[i][0]/2, 0])
                cube([20, jd_finger[i][0], w_finger[i][0] + 2], center=true);
        }
        
        // Thumb mount slot
        translate(thumb_origin[0])
        rotate(thumb_angle[0])
            translate([0, jd_thumb[0][0]/2, 0])
            cube([15, jd_thumb[0][0], w_thumb[0][0] + 2], center=true);
        
        // Main air channel
        translate([0, -15, 0])
            rotate([-90, 0, 0])
            cylinder(70, d=6);
        
        // Air distribution channels to fingers
        for (i = [0:n_fingers-1]) {
            hull() {
                translate([0, 20, 0])
                    sphere(d=4);
                translate(finger_origins[i])
                    sphere(d=4);
            }
        }
        
        // Air to thumb
        hull() {
            translate([0, 10, -10])
                sphere(d=4);
            translate(thumb_origin[0])
                sphere(d=4);
        }
        
        // Wrist mount holes
        for (a = [45, 135, 225, 315]) {
            rotate([0, 0, a])
            translate([18, -10, 0])
                cylinder(50, d=4, center=true);
        }
        
        // Air fitting hole at wrist
        translate([0, -20, 0])
            rotate([-90, 0, 0])
            cylinder(15, d=8);
    }
    
    // Air barb fitting
    color([0.4, 0.4, 0.45])
    translate([0, -25, 0])
    rotate([-90, 0, 0]) {
        cylinder(10, d=10);
        translate([0, 0, 10])
            cylinder(15, d=6);
        for (z = [12, 16, 20]) {
            translate([0, 0, z])
                cylinder(2, d1=6, d2=8);
        }
    }
}

// ============================================================================
// COMPLETE HAND ASSEMBLY
// ============================================================================

module hand() {
    // Palm
    palm();
    
    // Fingers
    for (i = [0:n_fingers-1]) {
        translate(finger_origins[i])
        rotate(finger_angles[i])
        rotate([0, 0, palm_curl])
            finger(config_finger, 
                   bl_finger[i], 
                   jd_finger[i], 
                   w_finger[i],
                   lig_params,
                   pulley_params,
                   suction_dia[i + 1],
                   i);
    }
    
    // Thumb
    translate(thumb_origin[0])
    rotate(thumb_angle[0])
        finger(config_thumb,
               bl_thumb[0],
               jd_thumb[0],
               w_thumb[0],
               lig_params,
               pulley_params,
               suction_dia[0],
               0);
}

// ============================================================================
// RENDER
// ============================================================================

rotate([180, 0, 0])  // Flip for print orientation view
    hand();

// Uncomment for individual parts:
// bone(config_finger[3], 15, [10, 8], [12, 10], lig_params, pulley_params, 2.0, 0);
// palm();
