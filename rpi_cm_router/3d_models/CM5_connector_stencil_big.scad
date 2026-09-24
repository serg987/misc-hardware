// CM4/CM5 connector-holding stencil (template)
// Units: mm

// ---------- Parameters ----------
plate_w = 50;
plate_h = 55;
plate_t = 0.8;

// corner holes
hole_d = 2.7;
hole_offset = 3.5;   // center distance from each edge

// (optional) rounded corners for the outer profile
corner_r = 3.5;        // set to 0 for sharp corners

// connector cutouts (rectangles)
slot_w = 3.2;        // thickness direction across the connector
slot_1_w = 7;
slot_h = 22.8;       // long direction
slot_1_h = 20;
slot_t = plate_t + 1; // make cutouts slightly taller than plate for clean subtraction

// Positioning of connector slots (you will likely adjust)
slot_y = 30;          // center in Y

// X positions: roughly where the left/right connectors sit.
// These place the SLOT CENTER at x=3 and x=plate_w-3 by default.
slot_x_left  = 5+3;
slot_x_right = plate_w - 5 - 3;

// If you want to rotate slots (0 or 90), change this:
slot_angle_deg = 0;

// TODO !!!!
// make more cutouts for soldering - now it just fits the connector,
// but soldering will damage the stencil

// ---------- Helpers ----------
module rounded_rect_2d(w, h, r) {
    // If r=0 -> plain square
    if (r <= 0) {
        square([w, h], center=false);
    } else {
        // Minkowski gives nice rounded rectangle
        translate([r, r]) 
        minkowski() {
            square([w - 2*r, h - 2*r], center=false);
            circle(r=r, $fn=48);
        }
    }
}

module plate_body() {
    linear_extrude(height=plate_t)
        rounded_rect_2d(plate_w, plate_h, corner_r);
}

module corner_holes() {
    for (x = [hole_offset, plate_w - hole_offset])
    for (y = [hole_offset, plate_h - hole_offset]) {
        translate([x, y, -0.5])
            cylinder(d=hole_d, h=plate_t + 1, $fn=48);
    }
}

module holes_w_offset(ost) {
    for (y = [hole_offset, plate_h - hole_offset]) 
        translate([ost, y, -0.5])
            cylinder(d=hole_d, h=plate_t + 1, $fn=48);
    }

module connector_slot(cx, cy, angle_deg=0) {
    translate([cx, cy])
        rotate([0, 0, angle_deg])
            // center=true makes it easier to position by center
            cube([slot_w, slot_h, slot_t], center=true);
}

module connector_slot_1(cx, cy, angle_deg=0) {
    translate([cx, cy])
        rotate([0, 0, angle_deg])
            // center=true makes it easier to position by center
            cube([slot_1_w, slot_1_h, slot_t], center=true);
}


// ---------- Main Model ----------
difference() {
    plate_body();

    // corner mounting holes
    //corner_holes();
    holes_w_offset(8.5);
    holes_w_offset(plate_w - 8.5);

    // connector cutouts
    connector_slot(slot_x_left,  slot_y, slot_angle_deg);
    connector_slot(slot_x_right, slot_y, slot_angle_deg);

    connector_slot_1(slot_x_left,  slot_y, slot_angle_deg);
    connector_slot_1(slot_x_right, slot_y, slot_angle_deg);

    translate([15, 7, -0.1])
    cube([20, 40, 1]);

    // (optional) add more cutouts the same way:
    // connector_slot(20, 10, 0);
}
