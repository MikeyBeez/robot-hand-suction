// SUCTION ROBOT HAND v3
// Built from 100_fingers proportions
// Ratios: meta=50%, prox=24%, inter=13%, dist=13% of total length
// Joint diameter = 8% of finger length, width = 1.2 * jd

// ============================================================================
// GLOBAL PARAMETERS
// ============================================================================

$fs = 1;
$fa = 10;

// Scale factor (1.0 = same as 100_fingers, 0.8 = 80% size)
scale_factor = 0.8;

// Print angle / palm curl
a_print = 45;

// ============================================================================
// DERIVED FROM 100_FINGERS RATIOS
// ============================================================================

// Finger bone lengths [meta, prox, inter, dist]
// Original: index[80,38,20,20], middle[82,41,20.5,20.5], ring[79,38,19,19], pinky[74,35,17,17]
bl_finger = [
    [80, 38, 20, 20],   // Index
    [82, 41, 20.5, 20.5], // Middle (longest)
    [79, 38, 19, 19],   // Ring
    [74, 35, 17, 17]    // Pinky
] * scale_factor;

// Thumb bone lengths [meta, prox, inter, dist]
bl_thumb = [[25, 35, 25, 25] * scale_factor];

// Base joint diameters (one per finger, multiplied to get per-joint)
base_jd_finger = [12.5, 14, 12.5, 11] * scale_factor;

// Joint diameter multipliers [base, mcp, pip, dip, tip]
jd_mult = [0.7, 1, 0.6, 0.5, 0.4];

// Base widths
base_w_finger = [15, 16, 15, 13] * scale_factor;

// Width multipliers
w_mult = [0.7, 1, 0.8, 0.7, 0.7];

// Thumb base values
base_jd_thumb = 16 * scale_factor;
base_w_thumb = 20 * scale_factor;

// Ligament [width, thickness]
lig = [2.5, 0.6] * scale_factor;

// Pulley [length, thickness, radius]
pulley = [5, 1.5, 1] * scale_factor;

// Finger origins (Z spacing between fingers)
o_finger = [
    [0, 1.5, 0],
    [0, 0, -12],
    [0, 1, -24],
    [0, 3.5, -34]
] * scale_factor;

// Finger angles [rx, ry, rz]
a_finger = [
    [0, -10, 0],
    [0, 3, 0],
    [0, 16, 0],
    [0, 30, 0]
];

// Thumb origin and angle
o_thumb = [-3, 5.5, 15] * scale_factor;
a_thumb = [0, -100, 0];

// ============================================================================
// SUCTION ADDITIONS
// ============================================================================

// Suction hole diameters at fingertip [thumb, index, middle, ring, pinky]
suction_dia = [2.5, 2.0, 2.0, 1.8, 1.8] * scale_factor;

// Air channel diameter through bones
air_dia = 3 * scale_factor;

// Nail extension past fingertip
nail_ext = 3.2;  // 1/8 inch, not scaled

// Rubber pad thickness
rubber_t = 2 * scale_factor;

// ============================================================================
// HELPER FUNCTIONS
// ============================================================================

// Get joint diameters for a finger
function get_jd(finger_idx) = [for (m = jd_mult) base_jd_finger[finger_idx] * m];

// Get widths for a finger  
function get_w(finger_idx) = [for (m = w_mult) base_w_finger[finger_idx] * m];

// Get thumb joint diameters
function get_jd_thumb() = [for (m = jd_mult) base_jd_thumb * m];

// Get thumb widths
function get_w_thumb() = [for (m = w_mult) base_w_thumb * m];

// ============================================================================
// BONE MODULE
// ============================================================================

module bone(bl, jd1, jd2, w1, w2, is_distal=false, suction_d=0) {
    
    difference() {
        union() {
            // Main bone shaft - tapered cylinder
            hull() {
                translate([0, 0, 0])
                    resize([jd1, w1, jd1])
                    sphere(d=1, $fn=24);
                translate([bl, 0, 0])
                    resize([jd2, w2, jd2])
                    sphere(d=1, $fn=24);
            }
            
            // Proximal joint bulge
            translate([jd1/2, 0, 0])
                resize([jd1, w1, jd1])
                sphere(d=1, $fn=24);
            
            // Distal joint bulge (unless fingertip)
            if (!is_distal) {
                translate([bl - jd2/2, 0, 0])
                    resize([jd2, w2, jd2])
                    sphere(d=1, $fn=24);
            }
            
            // Fingertip shape
            if (is_distal) {
                // Rounded tip
                translate([bl, 0, 0])
                    resize([jd2*1.2, w2*0.8, jd2*0.8])
                    sphere(d=1, $fn=24);
                
                // Nail
                translate([bl + nail_ext/2, -w2*0.4, 0])
                    cube([nail_ext, 1, w2*0.6], center=true);
            }
        }
        
        // Air channel through bone
        translate([-1, 0, 0])
            rotate([0, 90, 0])
            cylinder(h=bl+2, d=air_dia, $fn=16);
        
        // Suction hole at tip
        if (is_distal && suction_d > 0) {
            translate([bl + jd2*0.3, 0, 0])
                rotate([0, 90, 0])
                cylinder(h=jd2, d=suction_d, $fn=16);
        }
    }
    
    // Rubber pad on palmar side (not on metacarpal)
    if (!is_distal && bl < 50 * scale_factor) {
        color([0.3, 0.3, 0.35])
        translate([bl/2, w1/2 + rubber_t/2, 0])
            cube([bl*0.6, rubber_t, w1*0.5], center=true);
    }
    
    // Rubber pad on distal
    if (is_distal) {
        color([0.3, 0.3, 0.35])
        translate([bl*0.6, w1/2 + rubber_t/2, 0])
            cube([bl*0.5, rubber_t, w1*0.5], center=true);
    }
}

// ============================================================================
// LIGAMENT (LIVING HINGE)
// ============================================================================

module ligament(jd, w) {
    // Two thin strips connecting bones
    color([0.75, 0.7, 0.65])
    for (side = [1, -1]) {
        translate([0, 0, side * (w/2 - lig[0]/2)])
            rotate([0, 0, 180 - a_print])
            cube([jd * 1.5, lig[1], lig[0]]);
    }
}

// ============================================================================
// FINGER ASSEMBLY
// ============================================================================

module finger(bone_lengths, jd_list, w_list, suction_d, finger_angle) {
    
    rotate(finger_angle) {
        // Metacarpal (bone 0)
        rotate([0, 0, a_print])
        bone(bone_lengths[0], jd_list[0], jd_list[1], w_list[0], w_list[1]);
        
        // Proximal phalanx (bone 1)
        translate([bone_lengths[0] + lig[1]*2, 0, 0])
        rotate([0, 0, a_print]) {
            ligament(jd_list[1], w_list[1]);
            bone(bone_lengths[1], jd_list[1], jd_list[2], w_list[1], w_list[2]);
            
            // Intermediate phalanx (bone 2)
            translate([bone_lengths[1] + lig[1]*2, 0, 0])
            rotate([0, 0, a_print * 0.5]) {
                ligament(jd_list[2], w_list[2]);
                bone(bone_lengths[2], jd_list[2], jd_list[3], w_list[2], w_list[3]);
                
                // Distal phalanx (bone 3)
                translate([bone_lengths[2] + lig[1]*2, 0, 0])
                rotate([0, 0, a_print * 0.3]) {
                    ligament(jd_list[3], w_list[3]);
                    bone(bone_lengths[3], jd_list[3], jd_list[4], w_list[3], w_list[4], 
                         is_distal=true, suction_d=suction_d);
                }
            }
        }
    }
}

// ============================================================================
// THUMB (3 bones instead of 4)
// ============================================================================

module thumb(bone_lengths, jd_list, w_list, suction_d, thumb_angle) {
    
    rotate(thumb_angle) {
        // Metacarpal
        rotate([0, 0, a_print])
        bone(bone_lengths[0], jd_list[0], jd_list[1], w_list[0], w_list[1]);
        
        // Proximal
        translate([bone_lengths[0] + lig[1]*2, 0, 0])
        rotate([0, 0, a_print]) {
            ligament(jd_list[1], w_list[1]);
            bone(bone_lengths[1], jd_list[1], jd_list[2], w_list[1], w_list[2]);
            
            // Distal (skip intermediate for thumb)
            translate([bone_lengths[1] + lig[1]*2, 0, 0])
            rotate([0, 0, a_print * 0.5]) {
                ligament(jd_list[2], w_list[2]);
                bone(bone_lengths[2], jd_list[2], jd_list[3], w_list[2], w_list[3],
                     is_distal=true, suction_d=suction_d);
            }
        }
    }
}

// ============================================================================
// PALM
// ============================================================================

module palm() {
    // Dimensions from finger spacing
    palm_width = abs(o_finger[3][2]) + base_w_finger[0];  // pinky Z + index width
    palm_length = 60 * scale_factor;
    palm_thick = 15 * scale_factor;
    
    color([0.7, 0.75, 0.8])
    difference() {
        // Main palm body
        translate([0, 0, -palm_width/2 + base_w_finger[0]/2])
        hull() {
            // Wrist end
            translate([-palm_length*0.3, 0, palm_width/2])
                cylinder(h=palm_thick, d=palm_width*0.7, center=true, $fn=32);
            // Finger end
            translate([palm_length*0.3, 0, palm_width/2])
                cylinder(h=palm_thick, d=palm_width*0.9, center=true, $fn=32);
        }
        
        // Air manifold - main channel
        translate([-palm_length*0.4, 0, -palm_width/2 + base_w_finger[0]/2 + palm_width/2])
            rotate([0, 90, 0])
            cylinder(h=palm_length, d=air_dia*1.5, $fn=16);
        
        // Air channels to each finger position
        for (i = [0:3]) {
            translate([0, 0, o_finger[i][2]])
                rotate([0, 90, 0])
                cylinder(h=palm_length*0.5, d=air_dia, $fn=16);
        }
        
        // Air to thumb
        translate(o_thumb)
            rotate([0, 90, 0])
            cylinder(h=palm_length*0.3, d=air_dia, $fn=16);
        
        // Wrist air fitting hole
        translate([-palm_length*0.4, 0, -palm_width/2 + base_w_finger[0]/2 + palm_width/2])
            rotate([0, -90, 0])
            cylinder(h=10*scale_factor, d=6*scale_factor, $fn=24);
    }
    
    // Air barb fitting
    color([0.4, 0.4, 0.45])
    translate([-palm_length*0.4 - 5*scale_factor, 0, -palm_width/2 + base_w_finger[0]/2 + palm_width/2])
        rotate([0, -90, 0]) {
            cylinder(h=8*scale_factor, d=8*scale_factor, $fn=24);
            translate([0, 0, 8*scale_factor])
                cylinder(h=12*scale_factor, d=5*scale_factor, $fn=24);
        }
}

// ============================================================================
// COMPLETE HAND
// ============================================================================

module hand() {
    // Palm
    palm();
    
    // Four fingers
    for (i = [0:3]) {
        translate(o_finger[i])
            finger(bl_finger[i], get_jd(i), get_w(i), suction_dia[i+1], a_finger[i]);
    }
    
    // Thumb
    translate(o_thumb)
        thumb(bl_thumb[0], get_jd_thumb(), get_w_thumb(), suction_dia[0], a_thumb);
}

// ============================================================================
// RENDER
// ============================================================================

rotate([180, 0, 0])
    hand();
