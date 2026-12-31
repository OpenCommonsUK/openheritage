use <openheritage-1.scad>

// The abandoned crane faces the bay. Estimated proportions from commons-156580710.
// Relative to the crane on OpenStreetMap. The lower landing is taken to be 1.8 m above sea level.
rust = "dark-red-paint";
material("weathered-concrete") {
  translate([0,0,-5.7]) cylinder(r=1.48,h=5.96,$fn=20);
  // The crane and the anchor for its stay stand on the same upper shelf.
  translate([0,0,-5.7]) linear_extrude(5.69)
    polygon([[-5.2,-1.7],[-0.4,-1.8],[0.84,-0.98],[0.79,4.25],[-1.35,4.25],[-4.5,2.1]]);
  translate([-0.68,3.35,-0.17]) cube([1.36,0.9,0.27]);
  translate([0,0,-0.11]) cylinder(r=1.07,h=0.56,$fn=20);
  // The concrete apron in commons-156580710 crosses the edge of the turf and
  // ends square to the flight. Its seaward edge meets the full width of the top tread.
  translate([0,0,-5.7]) linear_extrude(5.85)
    polygon([[-5.6,-7.28],[0.8,-8.25],[1.42,-7.47],[-0.37,-6.34],
             [-1.6,-4.33],[-1.58,-1.62],[-4.44,-1.42],[-4.5,-4.5],[-5.6,-4.76]]);
  translate([0,0,-7.5]) linear_extrude(3.3)
    polygon([[3,-1.2],[4.4,-2.5],[10,-2.2],[12.6,1.9],[7.4,8.1],[5,6.1],[8,2]]);
  // The mapped flight climbs from the pier towards the path, 25 risers.
  for (i=[0:24]) translate([3.95-3.45*i/25,-1.45-5.53*i/25,-6])
    rotate(-32) translate([-0.95,-0.37,0]) cube([1.9,0.42,1.8+4.35*(i+1)/25]);
}
material(rust) {
  translate([0,0,0.45]) cylinder(r=0.86,h=0.26,$fn=18);
  for (s=[-1,1]) {
    bar([s*0.58,-0.62,0.45],[s*0.42,0,4.2],0.125);
    bar([s*0.58,0.62,0.45],[s*0.42,0,4.2],0.125);
    bar([s*0.43,0,0.65],[s*0.18,-5.25,5.25],0.19);
    bar([s*0.38,0,4.1],[s*0.36,3.8,0.05],0.09);
  }
  bar([-0.54,0.35,1.3],[0.54,0.35,1.3],0.13);
  bar([-0.51,0,4.2],[0.51,0,4.2],0.13);
  for (i=[1:8]) translate([0,-5.25*i/9,0.8+4.45*i/9])
    bar([-0.41+0.026*i,0,0],[0.41-0.026*i,0,0],0.09);
  translate([-0.7,0.35,1.3]) rotate([0,90,0]) cylinder(r=0.42,h=1.4,$fn=16);
}
material("black-iron") {
  bar([0,0,4.2],[0,-5.25,5.25],0.05);
  bar([0,0,4.2],[0,0.35,1.3],0.05);
}
