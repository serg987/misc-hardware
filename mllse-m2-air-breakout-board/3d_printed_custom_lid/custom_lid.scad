// do not change it
ridgeHeightGlobal = 1.8;
// the first hardcoded number is the main parameter (increased height) to change
baseWallHeightGlobal = 10 + ridgeHeightGlobal - 0.5;

// !!! Use at least 3.3.8 version of YAPPgenerator - pull `main` from https://github.com/mrWheel/YAPP_Box
// !!! seems the current mask implementation has an issue - change OpenSCAD setting: Edit - Preferences - Advanced - 'Turn off rendering at'  to 1000000 (1M)
include <YAPPgenerator_v3.scad>
// Set the layer height of your printer
printerLayerHeight  = 0.2;
// DEBUG
showOriginCoordBox        = true; 
//printMessages = true;
// your program code goes here

// Do not print the Lid - it's useless
printBaseShell      = true;
printLidShell       = false;

wallThickness       = 2.5;
pcbLength     = 112.0; 
pcbWidth      = 112.0;

// calculating height of the new lid
baseWallHeight = baseWallHeightGlobal;
standoffHeight = 4.4 + baseWallHeightGlobal;

ridgeHeight         = ridgeHeightGlobal;
ridgeSlack          = 0;
roundRadius         = 6.0;  
boxType = 3;
wallToRidgeRatio = 1.8;


connectors   =  
[
    // main standoffs
    // near sd-card
    [15.5, 13.5, standoffHeight
     , 2.3    //-- diameter of the screw (add some slack)
     , 5.4      //-- the diameter of the screw head
     , 4.1    //-- the diameter of the insert - doesn't matter
     , 8     // outside diameter
     , 10  // insert depth - doesn't matter
     , 0 
     , 1
     , yappCoordBox]     //-- the outside diameter of the connector
     
     // near power jack
     , [shellLength - 18.5, 13.7, standoffHeight
     , 2.3    
     , 5.4    
     , 4.1  
     , 8 
     , 10  
     , 0 
     , 1
     , yappCoordBox]
     
     // near corner w/o anything
     , [16.2, shellWidth - 12, standoffHeight
     , 2.3    
     , 5.4    
     , 4.1  
     , 8 
     , 10  
     , 0 
     , 1
     , yappCoordBox]
     
     // near RJ-45
     , [shellLength - 18.3, shellWidth - 15.3, standoffHeight
     , 2.3    
     , 5.4    
     , 4.1  
     , 8 
     , 10  
     , 0 
     , 1
     , yappCoordBox]
     // inserts for mounting
     , [33, shellWidth / 2, 5
     , 0    //-- diameter of the screw (add some slack)
     , 3.5      //-- the diameter of the screw head
     , 4.1    //-- the diameter of the insert - doesn't matter
     , 6.5     // outside diameter
     , 10  // insert depth - doesn't matter
     , 0 
     , 1
     , yappCoordBox]     //-- the outside diameter of the connector
     , [33 + 50.7, shellWidth / 2, 5
     , 0    //-- diameter of the screw (add some slack)
     , 3.5      //-- the diameter of the screw head
     , 4.1    //-- the diameter of the insert - doesn't matter
     , 6.5     // outside diameter
     , 10  // insert depth - doesn't matter
     , 0 
     , 1
     , yappCoordBox]     //-- the outside diameter of the connector
];

// DEBUG cutouts - for printing changes to reduce material and time
//cutoutsBase = [
//    [5, 15, 50, 33, 0, yappRectangle],
//    [60, 15, 50, 33, 0, yappRectangle],
//    [5, 63, 50, 35, 0, yappRectangle],
//    [60, 63, 42, 30, 0, yappRectangle],
//];

// real masked vent coutouts - comment out if preview is slow
cutoutsBase = [
    // posX,       posY,                 width,   length,   angle,   shape,         center?
    [50, 31, 73, 25, undef, yappRectangle, 0, 0, yappCenter, [maskBars, 1, 2.3, -45]],
    [47, 81, 73, 30, undef, yappRectangle, 0, 0, yappCenter, [maskBars, 1, 2, 45]]
];

//---- This is where the magic happens ----
YAPPgenerate();

// add supports and other non-yapp objects             
  module prism(a, l) {
    linear_extrude(height = l) {
    polygon(points=[[0,0], [a, 0], [0, a]]);
      }
  }
               
  module trapezoid(a, b, h, l) {
    linear_extrude(height = l) {
    polygon(points=[[0,0], [b, 0], [((b + a) / 2), h], [((b - a) / 2), h]]);
}
      }
  
      
// micro-sd card support
 translate([22, wallThickness, (basePlaneThickness/2)])
  {
    color("blue")
    {
      cube([22,3,(baseWallHeight-(basePlaneThickness/2) + 6.5)]);
    }
  }
  
 // snap joint left
 difference() {
 translate([55, wallThickness - 0.2, (basePlaneThickness/2)])
  {
    color("blue")
    {
      cube([9,3,(baseWallHeight-(basePlaneThickness/2)+ridgeHeight+3)]);
    }
  }
  translate([55 + 1, wallThickness - 0.3, (baseWallHeight + ridgeHeight)])
   trapezoid(5, 7, 1, 1.9); 
  
 }
  
  // snap joint right
 difference() {
 translate([55, shellWidth - wallThickness - 2.8, (basePlaneThickness/2)])
  {
    color("blue")
    {
      cube([9,3,(baseWallHeight-(basePlaneThickness/2)+ridgeHeight+3)]);
    }
  }
  translate([55 + 8, shellWidth - wallThickness + 0.3, (baseWallHeight + ridgeHeight)])
    rotate([0,0,180]) trapezoid(5, 7, 1, 1.9); 
  
 }
  
  // snap joint back
 difference() {
 translate([wallThickness - 0.2, 56, (basePlaneThickness/2)])
  {
    color("blue")
    {
      cube([3,9,(baseWallHeight-(basePlaneThickness/2)+ridgeHeight+3)]);
    }
  }
  translate([wallThickness - 0.3, 56 + 8, (baseWallHeight + ridgeHeight)])
    rotate([0,0,-90]) trapezoid(5, 7, 1, 1.9); 
  
 }
 
 
 
  // snap joint front
 difference() {
 translate([shellWidth - wallThickness - 2.8, 46, (basePlaneThickness/2)])
  {
    color("blue")
    {
      cube([3,9,(baseWallHeight-(basePlaneThickness/2)+ridgeHeight+3)]);
    }
  }
  translate([shellWidth - wallThickness + 0.3, 47, (baseWallHeight + ridgeHeight)])
    rotate([0,0,90]) trapezoid(5, 7, 1, 1.9); 
  
 }
 
  // RJ-45 connector support

 translate([shellWidth - wallThickness - 2, 75, (baseWallHeight + basePlaneThickness + 2)])
  {
    color("red")
    {
       rotate(a=[-90,-90,0]) prism(2, 13);
    }
  }
 translate([shellWidth - wallThickness - 9, 75, (basePlaneThickness)])
  {
    color("red")
    {
       cube([9, 13, baseWallHeight + 2]);
    }
  }
   
 translate([shellWidth - wallThickness - 9, 75, (basePlaneThickness + baseWallHeight + 2 )])
  {
    color("red")
    {
       cube([7, 13, 2]);
    }
  }  
