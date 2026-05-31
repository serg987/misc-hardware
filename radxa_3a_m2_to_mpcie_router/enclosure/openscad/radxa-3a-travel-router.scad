// comment out 'vents' cutouts during editing, they eat a lot of resources
// then uncomment them again before rendering

screwHeadDiameter = 4.9;
screwDiameter = 2.85;

wifi_ant_w = 43;
wifi_ant_h = 12;

include <YAPPgenerator_v3.scad>



// DEBUG
//showPCB = true;
//printMessages = true;
// your program code goes here
renderQuality = 40;

//printBaseShell      = false;
//printLidShell       = false;

wallThickness       = 2.0;
basePlaneThickness  = 1.8;
lidPlaneThickness   = 1.8;

pcbLength     = 85; 
pcbWidth      = 56; 
pcbThickness  =  4.8;

// ridge where Base- and Lid- off the box can overlap
ridgeHeight         = 1.0;
ridgeSlack          = 0.2;
roundRadius         = 2.0;  

standoffHeight      = 0.0;
filletRadius        = 2.0;
standoffDiameter    = 6.0;
standoffPinDiameter = 2.6; // M2.6
standoffHoleSlack = 0;


baseWallHeight = 12;
lidWallHeight       = 15;

paddingRight = 0;
paddingBack = 0;
paddingLeft = 0;
paddingFront = 1;

connectors = [
    [3.55, 3.5, standoffHeight, screwDiameter, screwHeadDiameter, standoffPinDiameter, standoffDiameter, yappSelfThreading],
    [3.55, 52.5, standoffHeight, screwDiameter, screwHeadDiameter, standoffPinDiameter, standoffDiameter, yappSelfThreading],
    [61.55, 3.5, standoffHeight, screwDiameter, screwHeadDiameter, standoffPinDiameter, standoffDiameter, yappSelfThreading],
    [61.55, 52.5, standoffHeight, screwDiameter, screwHeadDiameter, standoffPinDiameter, standoffDiameter, yappSelfThreading],
];


cutoutsLeft = [
    // posX,       posY,                 width,   length,   angle,   shape,         center?
    // USB-C
    [11.6, pcbThickness + 1.9, 9.5, 3.5, 1.75, yappRoundedRect, yappCenter, yappCoordPCB],
    // USB-C partial cutout to fit cable plug
    [11.6, pcbThickness + 1.9, 12, 8, 4, yappRoundedRect, 1, yappCenter],
    // HDMI
    [32.3, pcbThickness + 3.3, 15.3, 6, 0, yappPolygon, [yappPolygonDef,[[0.5,-0.5],[0.5,0.5], [-0.23, 0.5], [-0.5,0.33],  [-0.5,-0.33], [-0.23, -0.5]]], yappCenter],
    // audio
    [53.2, pcbThickness + 2.2, 0, 0, 3.25, yappCircle, yappCenter],
    // debug cutout for preliminary prints
    //[73, 10, 22, 18, 0, yappRectangle, yappCenter ]
];

cutoutsRight = [
    // vents
   [31, 1, 47, baseWallHeight - 4, undef, yappRectangle, yappCenter, yappFromInside, [maskBars, 4, 1, 0]],
   [31, 14, 47, lidWallHeight - 5, undef, yappRectangle, yappCenter, yappFromInside, [maskBars, 5, 1, 0]],
   // debug cutout for preliminary prints
   //[45, 10, 70, 180, 0, yappRectangle, yappCenter ]
];

cutoutsFront = [
    // RJ-45
    [10.25, pcbThickness + 6.3, 16.5, 13.9, 0, yappRectangle, yappCenter],
    // USB-3
    [29, pcbThickness + 7.65, 13.5, 15.3, 0, yappRectangle, yappCenter],
    [29, pcbThickness + 7.65, 15, 16.3, 0, yappRectangle, 1, yappCenter],
    // USB-2
    [47, pcbThickness + 7.65, 13.5, 15.3, 0, yappRectangle, yappCenter],
    [47, pcbThickness + 7.65, 15, 16.3, 0, yappRectangle, 1, yappCenter],
];

cutoutsBack = [
    // a button
    [pcbWidth - 9.5, pcbThickness + 1.5, 0, 0, 1.8, yappCircle, 0.5, yappCenter, yappFromInside],
    // vents
    [24, 2, 35, baseWallHeight - 4, undef, yappRectangle, yappCenter, yappFromInside, [maskBars, 4, 1, 0]],
    [24, 14, 35, lidWallHeight - 5, undef, yappRectangle, yappCenter, yappFromInside, [maskBars, 5, 1, 0]],
    // debug cutout for preliminary prints
    //[24, 10, 35, 18, 0, yappRectangle, yappCenter ]
];

cutoutsBase = [
    // wifi antennas
    [7, 6.5, wifi_ant_h, wifi_ant_w, 0, yappRectangle, 1, yappFromInside],
    [72, 6.5, wifi_ant_h, wifi_ant_w, 0, yappRectangle, 1, yappFromInside],
    // vents
    [40, 28, 15, 15, undef, yappRectangle, yappCenter, [maskBars, 0, 0, 0]],
    [60, 28, 10, 20, undef, yappRectangle, yappCenter, [maskBars, 0, 0, 0]],
      // debug cutout for preliminary prints
    //[43, 28, 70, 40, 0, yappRectangle, yappCenter ]
];

cutoutsLid = [
    // wifi antennas
    [12, 2, wifi_ant_w, wifi_ant_h, 0, yappRectangle, 1, yappFromInside],
    [12, 42, wifi_ant_w, wifi_ant_h, 0, yappRectangle, 1, yappFromInside],
    // vents
    [16, 28, 20, 20, undef, yappRectangle, yappCenter, [maskBars, 0, 0, 0]],
    [51, 26, 15, 15, undef, yappRectangle, 0, 45, yappCenter, [maskBars, 0, 0, 45]],
  // debug cutout for preliminary prints
    //[2, 10, 80, 35, undef, yappRectangle]
];

//---- This is where the magic happens ----
YAPPgenerate();

