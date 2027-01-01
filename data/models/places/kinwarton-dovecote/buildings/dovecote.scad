// Kinwarton. Metres above the 47.01 m ground. The December 2020 laser
// points give a 3.91 m roof radius at 51.8 m OD and a rise of 0.97 m/m.
// The lantern peaks at 56.21 m OD. Door proportions from commons-141597723.
use <openheritage-1.scad>

tile = "clay-tile";
oak = "dark-timber";
stone = "weathered-stone";
eaves = 4.77;
radius = 3.71;
door_az = 175;

module ogee() {
  half = [[0,1.48],[0.06,1.39],[0.15,1.33],[0.28,1.29],[0.36,1.23],
          [0.41,1.14],[0.43,1.04],[0.43,-0.23]];
  polygon(concat(half,[for (i=[len(half)-1:-1:1]) [-half[i][0],half[i][1]]]));
}

module entrance(y) rotate(180-door_az) translate([0,y,0]) rotate([90,0,0]) children();

module drum() {
  material("cream-render") difference() {
    translate([0,0,-0.5]) cylinder(h=eaves+0.52,r=radius,$fn=72);
    entrance(-3.16) linear_extrude(0.9) ogee();
  }
  material(stone) entrance(-3.47) linear_extrude(0.29)
    difference() { offset(delta=0.2) ogee(); ogee(); }
  material("black-boards") entrance(-3.17) linear_extrude(0.025) ogee();
  material("dark-blue-paint") entrance(-3.21) linear_extrude(0.03)
    intersection() { ogee(); translate([-0.44,0]) square([0.38,1.42]); }
  material(stone) entrance(-3.68) translate([0,0,0.12]) cube([1.26,0.12,0.54],center=true);
  material("carved-stone") entrance(-3.66) translate([0,3.98,0.035]) cube([0.55,0.27,0.11],center=true);
}

module roof() {
  // Overlapping courses with a slight lip at the foot of each.
  material(oak) translate([0,0,eaves-0.09]) cylinder(r=3.87,h=0.1,$fn=72);
  for (i=[0:19]) let(r=3.95-i*0.17)
    material(i%5==1 ? "weathered-clay-tile" : tile)
      translate([0,0,eaves+i*0.164]) cylinder(h=0.18,r1=r,r2=r-0.218,$fn=72);
}

module louvres(w,h,n) {
  material("black-boards") cube([w,w,h],center=true);
  material("grey-boards") for (i=[0:n-1])
    translate([0,0,(i+0.5)*h/n-h/2]) cube([w+0.075,w+0.075,0.038],center=true);
  material(oak) for (x=[-1,1],y=[-1,1])
    translate([x*w/2,y*w/2,0]) cube([0.088,0.088,h],center=true);
}

module dormer() {
  translate([0,-2.8,5.78]) louvres(0.97,0.93,5);
  material(oak) translate([0,-3.3,6.19]) rotate([-90,0,0])
    linear_extrude(1.69) polygon([[-0.55,0],[0,-0.54],[0.55,0]]);
  for (side=[-1,1]) material(tile) translate([side*0.33,-2.48,6.47])
    rotate([0,side*43,0]) cube([0.94,1.94,0.11],center=true);
  material("red-brown-clay-tile") bar([0,-3.46,6.8],[0,-1.48,6.8],0.105);
}

drum();
roof();
for (az=[114,294]) rotate(180-az) dormer();
rotate(66) translate([0,0,8.4]) {
  louvres(1.01,0.94,5);
  material(tile) translate([0,0,0.45]) rotate(45) cylinder(h=0.36,r1=1.02,r2=0.04,$fn=4);
}
