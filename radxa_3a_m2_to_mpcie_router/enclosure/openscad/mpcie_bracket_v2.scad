$fn = 60;

// the model is optimized for Bambu P2S with 0.4mm nozzle and layer = 0.16 mm.
// other print settings would probably need adjustments.
// when printing use outer brim and random seam position

mpcie_slot_height = 4.0; // standard mcpie slot height

bracket_height = mpcie_slot_height - 2.6;

difference() {
    union() {
        translate([-3, -15, 0]) cube ([6, 30, bracket_height]); // bracket base
        // pins
        translate([0, -12.1 , bracket_height - 0.1]) { cylinder(h=1.2, r = 1.45);}
        translate([0, 12.1 , bracket_height - 0.1]) { cylinder(h=1.2, r = 1.45);}
    }
    // holes
    translate([0, -12.1 , - 0.1]) { cylinder(h=bracket_height + 1.3, r1 = 1.2, r2 = 0.9);}
    translate([0, 12.1 , - 0.1]) { cylinder(h=bracket_height + 1.3, r1 = 1.2, r2 = 0.9);}
    // pin cuts
    translate([0, -12.1 , bracket_height + 2.55]) { cube([6, 0.4, 5], center=true);}
    translate([0, -12.1 , bracket_height + 2.55]) { cube([0.4, 6, 5], center=true);}
    translate([0, 12.1 , bracket_height + 2.55]) { cube([6, 0.4, 5], center=true);}
    translate([0, 12.1 , bracket_height + 2.55]) { cube([0.4, 6, 5], center=true);}
}

// pins for mpcie pcb mount
translate([10, 12.1])
union() {
    cylinder(h=0.5, r = 2.6);
    translate([0, 0, 0.45]) { cylinder(h=bracket_height + 0.8 + 1.2 + 0.3, r1 = 1.15, r2 = 0.82);}
}

translate([10, -12.1])
union() {
    cylinder(h=0.5, r = 2.6);
    translate([0, 0, 0.45]) { cylinder(h=bracket_height + 0.8 + 1.2 + 0.3, r1 = 1.15, r2 = 0.82);}
}