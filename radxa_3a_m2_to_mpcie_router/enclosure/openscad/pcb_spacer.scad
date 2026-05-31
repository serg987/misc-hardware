$fn=40;

// when printing use outer brim

difference() {
    union() {
        cylinder(h=2.5, r=3);
      //  translate([0,0,2.5 - 0.1]) { cylinder(h=1.2 + 0.1, r=1.65);}
    }
    translate([0,0, - 0.1]) { cylinder(h=5, r=1.4);}
}