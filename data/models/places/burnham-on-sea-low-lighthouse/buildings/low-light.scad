// Burnham Low Lighthouse. Metres above the sand. The 2021 laser returns
// put the eaves at 15.3 m OD and the top at 17.28 m. The 2014 aerial
// gives the square plan and turn. Board and stair spacing from photographs.
use <openheritage-1.scad>

white = "fresh-white-paint";
black = "black-boards";
red = "red-paint";
floor_z = 4.52;
eaves = 10.25;

module box(c, size, finish) material(finish) translate(c) cube(size, center=true);

module piles() {
  for (x=[-1.92,0,1.92], y=[-1.92,0,1.92]) {
    box([x,y,0.19],[0.44,0.44,1.56],black);
    box([x,y,2.7],[0.39,0.39,3.54],white);
    for (z=[1.21,4.14]) for (side=[-1,1])
      material("iron") translate([x, y+side*0.2,z]) rotate([90,0,0]) cylinder(h=0.035,r=0.035,center=true,$fn=8);
  }
  for (x=[-1.92,0,1.92]) box([x,0,4.36],[0.34,4.31,0.28],white);
}

module light_room() {
  box([0,0,(floor_z+eaves)/2],[4.25,4.25,eaves-floor_z],white);
  // Overlapping weatherboards. The daymark continues across both shutters.
  for (i=[0:34]) let(z=floor_z+(i+0.5)*(eaves-floor_z)/35) {
    for (side=[-1,1]) {
      box([side*2.13,0,z],[0.06,4.31,0.158],white);
      box([0,side*2.13,z],[4.32,0.061,0.158],side==1 && i<15 ? black : white);
    }
    box([0,-2.17,z],[1.49,0.04,0.158],red);
  }
  for (x=[-2.13,2.13]) for (y=[-2.13,2.13])
    box([x,y,7.38],[0.105,0.105,5.75],y>0 ? "white-paint" : white);
  for (z=[6.32,8.92]) {
    box([-0.36,-2.21,z],[1.54,0.07,1.43],white);
    box([-0.17,-2.26,z],[1.18,0.06,1.44],red);
    box([-0.36,-2.30,z],[1.31,0.04,1.16],z<7 ? "window-glass" : "white-paint");
    if (z>7) box([-0.17,-2.33,z],[0.93,0.04,1.16],red);
    box([-0.36,-2.34,z-0.64],[1.66,0.14,0.085],"white-paint");
  }
  box([-0.35,-2.52,8.61],[0.43,0.53,0.092],"black-iron");
  for (z=[8.66,9.12]) material("black-iron") translate([-0.35,-2.62,z]) cylinder(h=0.075,r=0.16,$fn=16);
  material("glass") translate([-0.35,-2.62,8.72]) cylinder(h=0.4,r1=0.138,r2=0.112,$fn=16);
  for (z=[6.27,8.97]) {
    box([2.18,-0.05,z],[0.09,0.92,1.15],"white-paint");
    box([2.235,-0.05,z],[0.04,0.74,0.99],"old-plaster");
  }
  box([1.13,2.19,5.59],[1.14,0.09,2.14],"black-iron");
}

module roof() {
  box([0,0,eaves],[4.76,4.76,0.14],white);
  material("lead") translate([0,0,eaves+0.06]) rotate(45)
    cylinder(h=1.27,r1=3.36,r2=0.75,$fn=4);
  for (a=[0:90:270]) rotate(a) for (x=[-2.34:0.585:2.34])
    material("aluminium") bar([x,-2.34,10.36],[x*0.225,-0.53,11.61],0.037);
  box([0,0,11.89],[1.14,1.07,0.59],white);
  box([0,-0.55,11.89],[1.15,0.05,0.6],red);
  material("lead") translate([0,0,12.18]) rotate(45) cylinder(h=0.19,r1=0.88,r2=0.05,$fn=4);
  material("iron") for (i=[0:9])
    bar([0,0.19*cos(18*i),12.36+0.27*sin(18*i)],[0,0.19*cos(18*i+18),12.36+0.27*sin(18*i+18)],0.026);
}

module stair() {
  box([1.13,2.76,4.45],[1.03,1.18,0.14],black);
  box([-2.36,2.76,1.0],[1.13,1.18,0.14],black);
  for (y=[2.27,3.24]) {
    for (x=[-2.85,-1.86]) box([x,y,0.74],[0.13,0.13,2.46],black);
    material(black) {
      bar([-2.85,y,1.94],[-1.86,y,1.94],0.073);
      for (z=[1,1.94]) bar([-1.86,y,z],[0.68,y,z+3.46],0.11);
      for (x=[0.68,1.6]) bar([x,y,4.4],[x,y,5.4],0.08);
      bar([0.68,y,5.4],[1.6,y,5.4],0.08);
      bar([-0.59,y,2.7],[-0.59,y,3.68],0.07);
    }
  }
  for (i=[1:15]) box([-1.86+i*2.54/16,2.76,1.03+i*3.46/16],[0.21,1,0.065],black);
}

rotate(-85) { piles(); light_room(); roof(); stair(); }
