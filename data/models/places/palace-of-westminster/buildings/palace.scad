use <openheritage-1.scad>

// Grid origin 530260, 179500, aligned with the river front. Coordinates
// from relation 1567699 and its building parts. Ridges from the 2012 DSM.
// Bay spacing and parapets follow the Lambeth view (Commons 150464407).
RIVER = 51;
SOUTH = -109.5;
NORTH = 98.5;
CROSSING = [3.8,-5.4];
SPIRE = 91; // Palace of Westminster, Wikipedia
STONE = "pale-golden-stone";
TRIM = "smooth-buff-stone";
ROOF = "slate";

module block(x,y,w,d,h,m=STONE,z=-0.9) {
  material(m) translate([x,y,z]) cube([w,d,h-z]);
}

module pin(z,h,r=0.56) {
  material(TRIM) translate([0,0,z]) {
    cylinder(r=r,h=h*0.49,$fn=4);
    translate([0,0,h*0.45]) cylinder(r1=r*1.14,r2=0.06,h=h*0.55,$fn=4);
  }
}

// Local front faces south. Stone shafts between banks of leaded windows.
module front(length,bays,top,rows=3,needles=true) {
  pitch=length/bays;
  floor=(top-2.8)/rows;
  for (i=[0:bays-1]) translate([(i+0.5)*pitch,0,0]) {
    for (j=[0:rows-1]) {
      sill=1.6+j*floor;
      block(-pitch*0.29,-0.13,pitch*0.58,0.2,sill+floor*0.76,"leaded-window",sill);
    }
    block(-0.15,-0.25,0.30,0.33,top-1,TRIM,1);
  }
  for (i=[0:bays]) translate([i*pitch,0,0]) {
    block(-0.39,-0.62,0.78,0.79,top+0.45,TRIM);
    if (needles) translate([0,-0.24,0]) pin(top,4.7);
  }
  for (j=[0:rows]) block(0,-0.47,length,0.6,1.42+j*floor,TRIM,1+j*floor);
  block(0,-0.36,length,0.48,top,"balustrade",top-1.42);
  block(0,-0.46,length,0.55,top+0.22,TRIM,top-0.1);
}

module wing(x,y,w,d,eaves,ridge) {
  house([x,y],[x+w,y+d],eaves,ridge,STONE,ROOF,along=w>d?"x":"y",hip=min(w,d)*0.28,overhang=0.07,base=-0.9);
}

module turret(x,y,w,d,h) {
  translate([x,y,0]) {
    block(0,0,w,d,h);
    block(0.3,0.3,w-0.6,d-0.6,h+0.1,"lead",h-0.1);
    for (z=[h-7,h-1]) block(-0.38,-0.38,w+0.76,d+0.76,z+0.6,TRIM,z);
    for (u=[0,w],v=[0,d]) translate([u,v,0]) {
      block(-0.58,-0.58,1.16,1.16,h+1.4,TRIM);
      pin(h+1,7,0.88);
    }
    for (a=[0:90:270]) translate([w/2,d/2,0]) rotate(a)
      translate([0,-(a%180==0?d:w)/2,0]) {
        for (u=[-2,0,2]) block(u-0.65,-0.13,1.3,0.25,h-1.8,"leaded-window",h-6);
        pin(h,4);
      }
  }
}

module river_front() {
  // Lower flanks and the raised library range.
  for (b=[[SOUTH,-45,12,22,25],[ -36.8,25.8,11,26,29],[34,NORTH,12,22,25]]) {
    if (b[2]==11) wing(36,b[0],15,b[1]-b[0],20,28.2);
    else {
      wing(36,b[0],15,b[1]-b[0],18.8,24);
      block(37,b[0],9,b[1]-b[0],23.85,"lead",19);
    }
    translate([RIVER,b[0],0]) rotate(90) front(b[1]-b[0],b[2],b[3],b[2]==11?4:3);
  }
  // Projecting mouldings below the principal storey.
  for (z=[1,7.8,14.2]) block(50.7,SOUTH,1.08,NORTH-SOUTH,z+0.28,TRIM,z);
  for (y=[-45,25.8]) {
    turret(40,y,11,8.2,35);
    translate([51,y,0]) rotate(90) front(8.2,2,27,4,false);
  }
  for (y=[SOUTH-29,NORTH]) {
    wing(36,y,6,29,19,23);
    wing(52.5,y,8.7,29,22,26);
    for (v=[y,y+20.4]) {
      wing(40,v,12,8.6,19,23);
      turret(50,v,12,8.6,33);
      translate([62,v,0]) rotate(90) front(8.6,2,25,3,false);
    }
    translate([61.2,y+8.6,0]) rotate(90) front(11.8,3,25);
    for (s=[0,1]) translate([50+s*12,y+s*29,0]) rotate(180*s) front(12,2,25,3,false);
  }
  // Stone terrace wall descends below the riverbank.
  block(50.8,SOUTH,12.9,NORTH-SOUTH,1,"worn-flagstone",-4.9);
  block(63.1,-138.5,0.85,266,2.1,"balustrade",0.9);
  block(61.7,-138.5,2.2,266,1.1,"stone",-5);
  for (i=[0:48]) block(63,-138.5+i*5.52,1.1,0.65,2.32,TRIM,0.9);
}

module lantern(x,y,h) {
  translate([x,y,0]) {
    material(STONE) translate([0,0,19]) cylinder(r=3.6,h=h-24,$fn=8);
    material("lead") translate([0,0,h-5]) cylinder(r1=3.7,r2=0.66,h=6,$fn=8);
    for (a=[0:45:315]) rotate(a) {
      block(-0.73,-3.55,1.46,0.55,h-5.3,"dark-stone",h-12);
      translate([0,-3.4,0]) pin(h-5,4);
    }
    pin(h,4,0.75);
  }
}

module central_tower() {
  translate(CROSSING) {
    for (s=[[0,27,11.6,11.6,STONE],[27,33,11.6,7.2,ROOF],
            [33,48,7.2,7.2,STONE],[48,52,7.4,4.4,ROOF],
            [52,65,4.4,4.4,TRIM],[65,70,4.6,2.7,ROOF],[70,SPIRE,2.7,0.13,TRIM]])
      material(s[4]) translate([0,0,s[0]]) rotate(22.5)
        cylinder(r1=s[2],r2=s[3],h=s[1]-s[0],$fn=8);
    for (a=[0:45:315]) rotate(a) {
      for (s=[[6.65,34,47,3.25],[4.06,53,64,2.15]]) {
        block(-s[3]/2,-s[0]-0.12,s[3],0.32,s[2],"leaded-window",s[1]);
        block(-0.12,-s[0]-0.28,0.24,0.46,s[2],TRIM,s[1]);
      }
      rotate(22.5) {
        translate([7,0,0]) pin(33,23,0.93);
        translate([4.4,0,0]) pin(51,21,0.65);
      }
    }
  }
}

module courts() {
  // Chambers, cross passages and the two wings facing the bridge and gardens.
  wing(-4,-123,16,76,19.4,25.45);
  block(1,-122,5.5,75,25.5,"lead",23);
  // Shallow lead roof over the Commons, with lower strips to either side.
  wing(-4,22,16,55,25.25,26);
  block(-12,22,8,17,21,"lead");
  block(12,22,4,15,25.8,"lead");
  wing(0.8,-47,6.2,69,23,28);
  wing(-8.8,81,15,53,18.5,24);
  wing(-4,119,55,8.6,19,23);
  wing(-15,-138,67,8.6,19,23);
  wing(-15,-130,27,8,19,24);
  translate([50,127.6,0]) rotate(180) front(54,10,21);
  translate([-15,-138,0]) front(65,11,21);
  translate([-8.8,134,0]) rotate(-90) front(52,9,21);
  for (b=[[-9,74,45,11,20.5,22.3],
          [15,28,26,5,24,27],[-8,-47,24,13,19,25],[14,-43,27,5,24,27],
          [11,-11,31,11,23,28],[11,-93,26,11,11.5,13],[18,-93,19,6,24,26],[28,-87,9,49,19.8,21],
          [28,32,9,45,19,21],[26,-38,11,66,8,11],[11,-37,4,65,8,11],
          [12,-87,5,40,9,13],[12,37,5,39,9,13],[-9,40,6,36,9,13],
          [-31,74,23,7.3,18.5,21],[-30,44,9,31,16,20],
          [-15,22,8,17,8,12],[-10,-11,11,34,8,12]])
    wing(b[0],b[1],b[2],b[3],b[4],b[5]);
  lantern(3.8,81,45);
  lantern(-4,-40.5,46);
  lantern(-5,31,39);
}

module west() {
  wing(-35,-117,9.5,106,19.5,23);
  translate([-35,-11,0]) rotate(-90) front(106,20,21);
  for (b=[[-26,-111,7,18,14.2,15],[-26,-44,20,8,12,14],[-26,-74,7,25,15.5,17.1],[-19,-93,12,17,13,15],[-26,-36,20,12,16,20],
          [-26,-93,7,17,19,20.5],[-35,-117,32,7,12.5,14],[-8,-93,5,46,11.3,12.3],
          [-26,-24,5,12,18,23]]) wing(b[0],b[1],b[2],b[3],b[4],b[5]);
  turret(-39.5,-69,10,9.6,26);
  translate([-39.5,-59.4,0]) rotate(-90) front(9.6,2,19);
  // St Stephen's Hall and porch, crossing the south end of Westminster Hall.
  wing(-67,-10.7,59,14.2,20,27);
  for (y=[-10,3]) translate([-66,y,0]) pin(23,11,1.56);
  translate([-67,3.5,0]) rotate(-90) front(14.2,3,22);
  translate([-67,-3.6,0]) rotate(-90)
    material("door") slab(0.1,0.88) arch("pointed",6.4,10,3);
  translate([-64,-10.7,0]) front(26,5,21);
}

river_front();
courts();
central_tower();
west();
