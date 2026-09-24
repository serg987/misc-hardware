// !!! Use at least 3.3.8 version of YAPPgenerator
// !!! seems the current mask implementation has an issue - change OpenSCAD setting: Edit - Preferences - Advanced - 'Turn off rendering at'  to 1000000 (1M)
// your openSCAD program

slotWidth = 1.6; 

// we will be using M2.5-M2.6 self-tapping screws to secure
// PCBs and parts of enclosure. All the dimensions of 
// standoffs/connectors are aligned with it
screwDiameter       = 3.1;
screwHeadDiameter   = 4.9;
outsideDiameter     = screwHeadDiameter + 4.4;


include <YAPPgenerator_v3.scad>

// DEBUG
//showPCB = true;
//printMessages = true;
// your program code goes here
renderQuality = 24;

printBaseShell      = true;
printLidShell       = false;

wallThickness       = 2.4;
basePlaneThickness  = 2.0;
lidPlaneThickness   = 2.0;

pcbLength     = 100; // back to front
pcbWidth      = 71.5; // left to rigth // 5.5 mm increase
pcbThickness  =  1.6;

paddingFront        = 1.5;
paddingBack         = 0.3;
paddingRight        = 1.5;
paddingLeft         = 0.3;

// ridge where Base- and Lid- off the box can overlap
ridgeHeight         = 1.0;
ridgeSlack          = 0.2;
roundRadius         = 2.0;  

standoffHeight      = 3.2;
filletRadius        = 2.0;
standoffDiameter    = 6.0;
standoffPinDiameter = 2.6; // M2.6
standoffHoleSlack = 0;

baseWallHeight      = standoffHeight + pcbThickness + 1.7;
lidWallHeight       = 16.7;

// 0, 0 - left 'up' (where rj-45s) corner of CM5 carrier

pcb = [
    ["Main", pcbLength, pcbWidth, 0, 0, pcbThickness,  standoffHeight, standoffDiameter, standoffPinDiameter, standoffHoleSlack],
    ["NIC", 135, 64.8, 0, pcbWidth + 1.2, pcbThickness, standoffHeight, standoffDiameter, standoffPinDiameter, standoffHoleSlack],
];

connectors = [
    // effectively removing lid parts as we will use 
    // pcb standoffs for it (they must have smaller Dout)
    // the tradeoff - no fillet on the base, but should
    // be ok for the current stand wall thickness (2 mm)
    // CM carrier PCB
    // posX, posY,
    [5, 5, -1.5, screwDiameter, screwHeadDiameter, 0, outsideDiameter, 0, lidWallHeight + 3.3, 0, yappCoordPCB, yappNoFillet],
    // NIC PCB
    [5, pcbWidth("NIC") - 5, -1.5, screwDiameter, screwHeadDiameter, 0, outsideDiameter, 0, lidWallHeight + 3.3, 0, yappCoordPCB, yappNoFillet, [yappPCBName, "NIC"]],
    [pcbLength("NIC") - 3.1, pcbWidth("NIC") - 2.7, -1.5, screwDiameter, screwHeadDiameter, 0, outsideDiameter, 0, lidWallHeight + 3.3, 0, yappCoordPCB, yappNoFillet, [yappPCBName, "NIC"]],
    // other
    [shellInsideLength - 5, 5, standoffHeight("Main") + pcbThickness("Main") - 1.5, screwDiameter, screwHeadDiameter, 0, outsideDiameter, 0, shellInsideHeight - standoffHeight + 1.5, 0, yappCoordBoxInside, yappNoFillet]
];

pcbStands = [
    // for connectors above
    [5, 5, yappLidOnly, yappSelfThreading],
    [5, pcbWidth("NIC") - 5, yappLidOnly, yappSelfThreading, yappCoordPCB, [yappPCBName, "NIC"]],
    [pcbLength("NIC") - 3.1, pcbWidth("NIC") - 2.7, yappLidOnly, yappSelfThreading, yappCoordPCB, [yappPCBName, "NIC"]],
    [shellInsideLength - 5, 5, yappLidOnly, yappSelfThreading, yappCoordBoxInside],
    
    
    // CM carrier PCB
    [5, 66.5, yappLidOnly, yappSelfThreading],
    [96.6, 4.6, yappLidOnly, yappSelfThreading],
    [94, 66.5, yappLidOnly, yappSelfThreading],
  
    // NIC PCB
    // the particular NIC HP NC365T has this hole D=2 mm, 
    // and lack of space around, so this will be a small one
    // and M1.7 screw
    [pcbLength("NIC") - 4.5, pcbWidth("NIC") - 51.6, standoffHeight, -1, 4.7, 1.7, 0.01, 0, 10, yappLidOnly, yappSelfThreading, yappCoordPCB, [yappPCBName, "NIC"]],
    [37, pcbWidth("NIC") - 60, yappLidOnly, yappSelfThreading, yappCoordPCB, [yappPCBName, "NIC"]],
];


cutoutsLid = [
    // debug for preliminary print
    //[15,15,70,50, undef, yappRectangle],
    //[92,15,40,45, undef, yappRectangle],
    //[15,85,70,45, undef, yappRectangle],
    //[92,85,33,45, undef, yappRectangle],
    // !!! uncomment these cutouts only before exporting model, otherwise it will be very slow and even hangs
    // posX,       posY,                 width,   length,   angle,   shape,         center?
    // RPi CM Vents
    [67, 39.2, 57, 35, undef, yappRectangle, 0, 0, yappCenter, [maskBars, 1, 0.5, 45]],
    // POE module vents
    [40.5, 10.6, 58, 16, undef, yappRectangle, 0, 0, yappCenter, [maskBars, 0, 0.2, 45]],
    // NIC Vent
    [75, 35, 40, 40, undef, yappRectangle, 0, 0, yappCoordPCB, [yappPCBName, "NIC"], yappCenter, [maskBars, 0, 0.3, 45]],
];

cutoutsBase = [
    // debug for preliminary print
    //[10, 10, 120, 55, undef, yappRectangle],
    //[10, 75, 120, 55, undef, yappRectangle]
    // posX,       posY,                 width,   length,   angle,   shape,         center?
    // POE module vents
    [40.5, 10.6, 50, 15, undef, yappRectangle, 0, 0, yappCenter, [maskBars, 0, 1, 135]],
    // Under NIC heatsink
    [75, 35, 30, 30, undef, yappRectangle, 0, 0, yappCoordPCB, [yappPCBName, "NIC"], yappCenter, [maskBars, 0, 1, 135]],
];

cutoutsLeft = [
    // posX,       posY,                 width,   length,   angle,   shape,         center?
    // USB-C
    [87.4, 1.25, 9.5, 3.5, 1.75, yappRoundedRect, yappCenter],
    // USB-C partial cutout to fit cable plug
    [87.4, 1.25, 12, 8, 4, yappRoundedRect, 1, yappCenter],
];

cutoutsRight = [
    // custom masks working pretty bad here. Either makes overflow or make rendering too slow and hangs OpenSCAD, so leaving discrete cutouts here and on the front side
    [60, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [65, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [70, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [75, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [80, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [85, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [90, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [95, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [100, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [105, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [110, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [115, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [120, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
];

cutoutsBack = [
    // posX,       posY,                 width,   length,   angle,   shape,         center?
    // LED
    [18.2, 4, 0, 0, 1.6, yappCircle, yappCenter],
    // RJ45
    [30.3, 6, 14, 12, 0, yappRectangle, yappCenter],
    [30.3, 6.5, 17, 14, 0, yappRectangle, 1.2, yappCenter, yappFromInside],
    // USB3 stacked
    [51.5, 8.4, 14.0, 14.45, 0, yappRectangle, yappCenter],
    [51.5, 8.4, 15.3, 16.5, 0, yappRectangle, 1.3, yappCenter, yappFromInside],
    // NIC 4xRJ45
    [1.0, 0, 54, 12.5, 0, yappRectangle, yappCoordPCB, [yappPCBName, "NIC"]],
    [-0.5, 0, 57, 15.5, 0, yappRectangle, 1.3, yappFromInside, yappCoordPCB, [yappPCBName, "NIC"]]
    
    // NIC 4xRJ45 has some bumps on the top
    
];

cutoutsFront = [
    [20, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [25, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [30, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [35, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [40, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [45, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [50, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [55, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [60, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [65, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [70, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [75, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [80, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [85, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [90, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [95, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [100, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [105, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [110, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],
    [115, 3.5, slotWidth, lidWallHeight - 4, slotWidth / 2, yappRoundedRect],

];

labelsPlane = 
[
    [ 5, 126.5, -90, 0.6, yappLid,    "Liberation Mono:style=bold", 7, "4" ],
    [ 5, 113.5, -90, 0.6, yappLid,    "Liberation Mono:style=bold", 7, "3" ],
    [ 5, 100.5, -90, 0.6, yappLid,    "Liberation Mono:style=bold", 7, "2" ],
    [ 5, 87.5, -90, 0.6, yappLid,    "Liberation Mono:style=bold", 7, "1" ],
    [ 5, 37.5, -90, 0.6, yappLid,    "Liberation Mono:style=bold", 7, "0" ],
    [ 15, 43.5, -90, 0.6, yappLid,    "Liberation Mono:style=bold", 7, "POE" ],
    [ 83.5, 16.5, 0, 0.6, yappLeft,    "Liberation Mono:style=bold", 4, "BOOT" ],
];
//---- This is where the magic happens ----
YAPPgenerate();


