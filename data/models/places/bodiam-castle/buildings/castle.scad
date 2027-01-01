// Bodiam Castle. British National Grid 578558, 125621. Courtyard 8.9 m OD.
// EA 2022 surface: water -1.8, curtain 8.8, tower decks about 15,
// stair heads 18-19 m. Plan checked against EA vertical photograph, 2009.
use <openheritage-1.scad>
$fn=40;
// Darker dressed courses, with stronger staining on exposed caps and at the moat.
stone="darkened-stone";
stained="blackened-stone";
module wall(x,y,w,d,h,b=-2.6) {
  translate([x-w/2,y-d/2,b]) cube([w,d,h-b]);
}
module merlons(x,y,w,n,h) {
  for(i=[0:n-1]) wall(x+w*((i+.5)/n-.5),y,w/n*.62,.64,h+.88,h-.04);
}

// A recess facing south. Use a deeper cut for passages through the wall.
module hole(x,y,z,w,h,d,kind="pointed") {
  translate([x,y,z]) slab(d,.15) arch(kind,w,h);
}
module loop(x,y,z,w=.32,h=1.35) {
  translate([x,y-.025,z]) {
    material("shadow") slab(.04,.04) arch("pointed",w,h);
    material("damp-ragstone") {
      wall(0,0,w+.2,.19,.09,-.04);
      slab(.05,.07) difference() {
        translate([0,-.08]) arch("pointed",w+.16,h+.18);
        arch("pointed",w,h);
      }
    }
  }
}
// Two stepped orders around a gate. Keep both clear of the actual opening.
module surround(w,h,kind="four-centred") {
  for(i=[0,1]) material(i==0?"damp-ragstone":stone)
    slab(.09,.2-.075*i) difference() {
      arch(kind,w+.36*(i+1),h+.18*(i+1));
      translate([0,-.02]) arch(kind,w+.36*i,h+.18*i+.02);
    }
}
module crown(w,d,h,n) {
  for(s=[-1,1]) {
    merlons(0,s*(d/2-.32),w,n,h);
    rotate(90) merlons(0,s*(w/2-.32),d,n,h);
  }
}
module stair(x,y,h,r=1.32) {
  translate([x,y,0]) material(stone) {
    translate([0,0,-2.5]) cylinder(h=h+2.5,r=r,$fn=12);
    translate([0,0,h-.95]) cylinder(h=.13,r=r+.1,$fn=12);
    for(a=[0:90:270]) rotate(a) rotate_extrude(angle=51,$fn=16) translate([r-.41,h-.03]) square([.41,.7]);
  }
}
module corner(x,y,h,a) {
  translate([x,y,0]) {
    material(stone) {
      difference() {
        translate([0,0,-2.6]) cylinder(r=4.48,h=h+2.6);
        // Keep the walk a little below the sill of the battlements.
        translate([0,0,h-.09]) cylinder(r=3.88,h=1);
        if(x<0 && y<0) translate([0,0,4]) cylinder(r=2.15,h=h,$fn=8);
      }
    }
    material(stained) {
      translate([0,0,h-1]) cylinder(r=4.65,h=.22);
      for(t=[0:30:330]) rotate(t) rotate_extrude(angle=19) translate([3.93,h-.01]) square([.57,.92]);
    }
    material("sooty-stone") translate([0,0,-2.7]) cylinder(r1=4.83,r2=4.53,h=2);
    // A flared base with a narrow offset where the masonry meets the moat.
    material("damp-ragstone") translate([0,0,-.76]) cylinder(r1=4.57,r2=4.49,h=.23);
    for(t=[-48,34]) rotate(a+t) {
      for(z=[2.6,6.6,11.3]) loop(0,-4.5,z,.38,1.42);
      loop(0,-4.5,.1,.15,.78);
    }
  }
}

corner(-20.46,23.92,15.25,-135);
corner(21.27,23.19,15.35,135);
corner(-21.02,-23.36,14.95,-45);
corner(20.04,-23.32,14.85,45);
for(p=[[-17.5,22,18.3],[19.9,19,18.4],[-17.4,-23.2,18.1],[16.4,-22.6,17.4],
       [-20.3,-3,17.35],[20.7,-1.7,17.6],[3.59,19.54,18.72],[-3.4,-22.3,18.3]])
  stair(p[0],p[1],p[2]);

// Curtain walls, with the chapel projecting east above the moat.
material(stone) {
  for(s=[-1,1]) {
    wall(s*13.4,22.28,10.4,1.85,8.85);
    wall(s*13.4,22.91,10.4,.64,9.62,8.81);
    merlons(s*13.4,22.91,10.4,4,9.62);
    difference() {
      union() {
        wall(s*11,-21.95,15,2.1,8.15);
        wall(s*11,-22.68,15,.64,8.86,8.12);
      }
      for(u=[8.5,9.12]) hole(u*s,-23.15,2.9,.45,2.05,2.65);
    }
    merlons(s*11,-22.68,15,6,8.86);
  }
  translate([-20,0,0]) rotate(-1) {
    difference() {
      union() {
        wall(0,0,1.9,43,8.45);
        wall(-.63,0,.64,43,8.78,8);
      }
      rotate(-90) for(u=[-12,9,13]) hole(u,-.96,4.65,.42,1.43,2.3);
    }
    rotate(-90) for(s=[-1,1]) merlons(s*11.5,-.63,16,6,8.78);
  }
  difference() {
    union() {
      wall(19.72,-10,1.85,23,8.38);
      wall(20.3,-10,.64,23,8.75,8);
    }
    translate([20.65,-9,0]) rotate(90)
      for(u=[-.34,.34]) hole(u,0,4.35,.49,2.1,2.2);
  }
  rotate(90) merlons(-12,-20.3,17,7,8.75);
  for(y=[4.9,15.1]) wall(21.4,y,4.6,1.3,8.72);
  wall(20,17.5,2,5,8.74);
  difference() {
    wall(22.65,10,1.9,11,8.66);
    translate([23.6,10,0]) rotate(90) for(u=[-1.05,0,1.05]) hole(u,0,3.8,.82,3.95,2.4);
  }
  wall(22.65,10,2,11.1,8.82,8.57);
}
for(s=[-1,1]) {
  loop(s*11,-23,5.1,.24,1.3);
  translate([s*12,23.23,0]) rotate(180) loop(0,0,4,.26,1.65);
}
for(s=[-1,1]) translate([s*22.2,s>0?.68:.1,0]) rotate(s*90) {
  material(stone) {
    wall(0,0,6.9,6.1,14.75);
    wall(0,0,7.07,6.25,13.85,13.63);
    crown(6.9,6.1,14.75,3);
  }
  for(z=[2,6,10.4]) loop(0,-3.05,z,.36,1.42);
  rotate(180) for(z=[4,9]) loop(-1,-3.05,z,.45,1.65);
}

// Corbelled galleries over both gates.
module gallery(w,y,h,n) {
  material(stained) {
    wall(0,y,w,.98,h,h-1.38);
    wall(0,y,w+.12,1.05,h-.98,h-1.16);
    for(i=[0:n]) for(k=[0:2])
      wall((w-.44)*(i/n-.5),y+.45-k*.14,.38+k*.045,.52+k*.25,h-1.35,h-2.65+k*.39);
    if(n==5) merlons(0,y-.16,w,n-1,h);
  }
}
translate([.22,0,0]) {
  material(stone) {
    difference() {
      union() {
        wall(.62,21.67,6.27,7.27,15.88);
        wall(0,23.38,18.3,3.8,15.88);
        for(s=[-1,1]) wall(s*5,24.95,4.86,5.3,15.56);
      }
      hole(0,17.65,-.65,3.42,5.22,11,"four-centred");
      hole(0,24.9,5.3,4.36,9.3,1.6,"round");
    }
    // Two narrow chimney heads on the courtyard side.
    for(p=[[-6.85,21.98],[-1.88,20.98]]) {
      wall(p[0],p[1],.72,.87,18.22,15.62);
      wall(p[0],p[1],.82,.97,18.4,18.16);
    }
    merlons(.62,18.35,6.27,3,15.87);
    // The central parapet stands forward of the recessed panel.
    wall(0,25.39,5.25,.68,16.15,14.85);
    merlons(0,25.39,5.25,2,16.15);
    for(s=[-1,1]) {
      wall(8.33*s,24.76,1.35,2.65,15.9);
      wall(s*6.2,21.82,5.6,.64,16.1,15.82);
      merlons(s*6.2,21.82,5.6,3,16.09);
    }
  }
  for(s=[-1,1]) translate([5*s,27.6,0]) rotate(180) {
    // The returns separate the tower face at y 27.6 from the
    // projecting gallery at 28.5 and the lower walk behind it.
    gallery(5.55,-.39,16.14,5);
    material(stone) for(t=[-1,1]) {
      wall(t*2.15,1.21,.56,2.52,16.14,15.5);
      for(u=[.54,2.05]) wall(t*2.15,u,.56,.81,17.02,16.1);
    }
    for(t=[-1,1]) translate([t*2.35,-.26,-2.65]) material(stone) cylinder(r=.39,h=19.65,$fn=8);
    for(z=[3.5,7.45,11.5]) loop(0,0,z,.32,1.43);
    for(t=[-1,1]) material(stone) wall(t*2.18,-.075,.51,.34,13.6);
  }
  translate([0,25.30,-.65]) rotate(180) surround(3.42,5.22);
  translate([0,25.30,5.3]) rotate(180) surround(4.36,9.3,"round");
  translate([0,24.90,0]) rotate(180) for(z=[6,8.7,11.4]) loop(0,0,z,.36,1.7);
  // Weathered string course and the three worn shields above the entrance.
  material(stained) wall(0,25.29,4.52,.32,5.45,5.19);
  for(u=[-1.42,0,1.42]) translate([u,25.04,5.62]) rotate(180)
    material("damp-ragstone") slab(.18,.06) polygon([[-.31,.61],[.31,.61],[.29,.21],[0,0],[-.29,.21]]);
  // Courtyard side. Twin lights, a single slit and the projecting stair.
  for(x=[-.28,.28]) loop(x,18.035,10.52,.32,1.43);
  loop(0,18.035,7.14,.36,1.42);
  material(stone) {
    wall(1.75,18.02,1.38,1.09,16.32,4.4);
    wall(1.75,18.03,1.5,1.23,14.48,14.28);
    wall(1.75,18.03,1.46,1.15,16.63,16.31);
    wall(1.75,17.92,1.03,.82,4.44,3.41);
    wall(.62,17.99,6.3,.25,9.64,9.45);
    wall(.62,17.99,6.3,.25,14.48,14.27);
  }
  loop(1.75,17.475,8.75,.18,.72);
  for(s=[-1,1]) for(z=[1.6,4.53]) {
    translate([s*6.17,21.48,z]) material("shadow") slab(.06,.03) arch("segmental",1.3,.93);
    material(stone) wall(s*6.17,21.42,1.46,.22,z+.06,z-.11);
  }
  material("dark-timber") {
    for(x=[-1.5:.25:1.5]) wall(x,25.18,.09,.13,4.6,3.31);
    for(z=[3.6:.3:4.5]) wall(0,25.18,3.4,.15,z+.08,z);
  }
}
translate([-.35,-24.45,0]) {
  material(stone) {
    difference() {
      wall(0,0,8.25,6.65,14.74);
      hole(0,-3.4,-.5,2.06,3.6,7.2,"four-centred");
    }
    for(t=[-1,1]) wall(1.75*t,-3.4,.57,.45,13);
    wall(0,3,8.2,.6,14.85,14.6);
  }
  translate([0,-3.33,-.5]) surround(2.06,3.6);
  gallery(8.67,-3.57,14.74,7);
  for(i=[-3:3]) translate([i*1.17,-3.34,12.12]) material("shadow")
    slab(.03,.035) arch("round",.77,1.34);
  material(stone) {
    wall(0,-3.55,3.52,.62,3.74,3.41);
    wall(0,-3.55,3.4,.64,-.29,-3);
  }
  for(z=[5.2,9.7]) loop(0,-3.33,z,.48,1.65);
  rotate(180) for(z=[4,9.4]) loop(-1,-3.33,z,.51,1.7);
}

// Surviving partitions. The hall and kitchen lie along the south curtain.
material("dark-rubble") {
  ruined_wall([-19,-13.6],[5,-13.6],1.45,
    [[0,8.4],[2,8.8],[5,7.8],[6,8.1],[7,9],[8,6.1],[9,6.4],[11,4.5],
     [12,5],[14,4.9],[16,5.3],[17,4.1],[18,4.6],[21,3.8],[22,2],[24,.6]],-2.6) {
      for(x=[3,9,12.5,16]) translate([x,-.3]) arch("pointed",1.58,3.25);
      translate([5.6,4]) arch("round",1.1,1.8);
    }
  wall(-1.9,-17,.75,8,2.4);
  wall(10.2,-17,.69,8,.64);
  wall(11.45,-12.63,2.85,.94,.98);
  wall(-15.6,7.38,7.2,1.15,5.65);
  wall(-15.6,1.42,7.2,.95,5.57);
  wall(-12.2,10.4,1,10.2,.81);
  wall(-12.4,-7.3,1.36,9.9,1.16);
  wall(-12.4,-10.9,1.4,3.3,3.15);
  wall(-15,-8,.85,8,.95);
  ruined_wall([-11.5,-2.4],[-11.5,5],1.35,
    [[0,1.1],[.6,3.8],[1.3,7.8],[3.1,8.65],[4.3,8.2],[5.3,6.3],[6,3.5],[7.4,1.2]],-2.6)
    translate([2.6,.1]) arch("pointed",1.25,2.8);
  wall(12.6,5.4,1,20,.84);
  wall(15.7,14.95,6.8,1,.78);
  // Foundations stop either side of the gate. Keep the route into the court open.
  wall(-9.65,15.4,4.9,.85,.66);
  wall(-5.52,15.4,2.52,.85,.92);
  ruined_wall([-4.4,14.4],[-2.08,14.4],1.9,
    [[0,1.3],[.35,2.2],[.64,2.1],[1.13,3.8],[1.5,3.4],[2,5.25],[2.32,5.4]],-2.6);
  wall(4.05,15.45,1.36,1.85,.89);
  ruined_wall([12.7,7.58],[22,7.58],.91,
    [[0,2.1],[1.3,4.7],[2,6.3],[4,6.5],[6,6.4],[7,5.8],[9.3,6.1]],-2.6)
    translate([4.3,-1.7]) arch("pointed",1.55,4);
  difference() {
    ruined_wall([-2.36,14.68],[3.32,14.68],3.52,
      [[0,5.4],[.44,5.97],[1.1,5.63],[1.56,6.26],[2.2,5.9],[3.15,6.13],
       [3.38,5.38],[4,5.7],[4.3,5.27],[5.01,4.78],[5.68,4.47]],-2.6);
    hole(.22,14.4,-.55,3.27,4.12,5,"four-centred");
  }
}

// The low stone causeway, remains of the barbican and modern timber deck.
material("damp-ragstone") {
  wall(.17,35.6,5.82,20.7,-.35);
  translate([-.45,57.3,-2.7]) rotate(22.5) cylinder(r=6.4,h=2.16,$fn=8);
  wall(-1.26,90.8,6.4,4.5,-.51);
}
material(stone) {
  ruined_wall([-1.2,41.7],[-1.2,48.4],1.66,
    [[0,.5],[.6,3.62],[1.8,4.9],[3.2,5.33],[4.7,5.05],[5.4,4.35],[6.7,1.75]],-2.6);
  wall(2.34,44.7,1.35,5.4,.15);
}
// Endpoints are relative to the gate passage at x = 0.22. The two rail traces
// in the 2018 and 2020 flights converge towards the door in plan.
// Turf either side of the island path. The laser points put its surface
// about half a metre below the courtyard, just above the retaining wall.
translate([-.45,57.3,-.56]) material("short-grass") difference() {
  rotate(22.5) cylinder(r1=6.05,r2=5.9,h=.11,$fn=8);
  rotate(2.18) translate([-1.23,-7,-.1]) cube([2.46,14,.4]);
}
module crossing(x1,y1,x2,y2,z) {
  translate([x1,y1,z]) rotate(-atan2(x2-x1,y2-y1)) children();
}
module deck(x,y,x2,y2,z,rails) {
  len=norm([x2-x,y2-y]);
  crossing(x,y,x2,y2,z) material("silvered-timber") {
    wall(0,len/2,2.32,len,0,-.24);
    if(rails) for(s=[-1,1]) {
      wall(s*.91,len/2,.22,len,-.2,-.44);
      wall(s*1.08,len/2,.18,len,1.055,.99);
    }
    if(rails) for(k=[1:floor(len/.23)])
      wall(0,k*.23,2.3,.012,.004,-.03);
    for(s=[-1,1]) {
      for(i=[0:ceil(len/2.1)]) wall(s*1.08,i*len/ceil(len/2.1),.14,.14,rails?1.06:-.12,-2.7);
      if(rails) for(h=[.48,1]) wall(s*1.08,len/2,.12,len,h,h-.1);
    }
  }
}
// Carry the passages and the landing down through the lowered terrain.
material("worn-flagstone") {
  wall(.22,20,3.62,11.9,-.15,-2.62);
  // Stone sill and passage join the higher courtyard at the inner door.
  wall(-.35,-24.3,2.38,7.88,-.28,-2.8);
  wall(-.35,-20.71,2.42,1.18,-.14,-2.62);
  wall(-1.32,93.04,2.38,1.78,-.56,-2.62);
  crossing(-.33,53.42,-.64,61.55,0) wall(0,4.07,2.45,8.15,-.42,-.57);
}
deck(.22,25.9,.04,43.9,-.21,false);
deck(.04,43.8,-.33,53.6,-.34,true);
deck(-.64,61.35,-1.32,92.25,-.47,true);
