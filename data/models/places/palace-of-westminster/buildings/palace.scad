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
module front(length,bays,top,rows=3,needles=true,river=false) {
  pitch=length/bays;
  floor=(top-2.8)/rows;
  for (i=[0:bays-1]) translate([(i+0.5)*pitch,0,0]) {
    for (j=[0:rows-1]) {
      sill=1.6+j*floor;
      width=pitch*(river?0.46:0.54);
      head=sill+floor*0.76;
      block(-width/2,-0.13,width,0.2,head,"window-glass",sill);
      if (river) {
        // Two slender mullions flanking the centre and a transom.
        for (u=[-0.25,0.25])
          block(u*width-0.052,-0.21,0.104,0.1,head,TRIM,sill);
        block(-width/2,-0.24,width,0.12,sill+floor*0.55,TRIM,sill+floor*0.52);
        block(-width/2-0.21,-0.3,width+0.42,0.34,head+0.21,TRIM,head);
      }
    }
    block(-0.11,-0.25,0.22,0.33,top-1,TRIM,1);
  }
  for (i=[0:bays]) translate([i*pitch,0,0]) {
    block(-0.39,-0.62,0.78,0.79,top+0.45,TRIM);
    if (needles) translate([0,-0.24,0]) pin(top,4.7);
    if (river) {
      block(-0.15,-0.78,0.3,0.21,top-1.6,TRIM,1.15);
      for (z=[top-1.6,top+0.32]) block(-0.48,-0.78,0.96,1,z+0.35,TRIM,z);
    }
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

// Sections through the 2012 surface, in local metres. The lead flats
// and offset ridges are distinct from the steeper slopes on the river.
module range_roof(y,length,base,profile,m=ROOF) {
  left=profile[0][0];
  right=profile[len(profile)-1][0];
  block(left,y,right-left,length,base);
  material(m) translate([0,y,0]) slab(length)
    polygon(concat([[left,base-0.08]],profile,[[right,base-0.08]]));
}

module dormer(x,y,z) {
  translate([x,y,z]) rotate(90) {
    block(-0.7,0,1.4,2.1,1.42,TRIM,0);
    block(-0.43,-0.07,0.86,0.12,1.26,"dark-slate",0.23);
    block(-0.06,-0.12,0.12,0.13,1.28,TRIM,0.2);
    material(ROOF) translate([0,-0.13,0]) slab(2.4)
      polygon([[-0.88,1.4],[0,2.34],[0.88,1.4]]);
  }
}

module river_front() {
  // Lower flanks and the raised library range.
  for (b=[[SOUTH,-45,12,22,25],[ -36.8,25.8,11,26,29],[34,NORTH,12,22,25]]) {
    length=b[1]-b[0];
    middle=b[2]==11;
    if (middle) range_roof(b[0],length,19,
        [[36,19.5],[37,19.5],[45.4,28.2],[51,22.3]]);
    else range_roof(b[0],length,18.3,
        [[36,23.6],[40,23.85],[41,24.25],[42,24.25],[43,23.85],[45.5,23.7],[51,18.4]]);
    block(50.4,b[0],0.6,length,b[3]-1.4,STONE,17);
    for (i=[0:b[2]-1]) dormer(49,b[0]+(i+0.5)*length/b[2],middle?25.55:21.55);
    translate([RIVER,b[0],0]) rotate(90) front(length,b[2],b[3],middle?4:3,true,true);
  }
  // Projecting mouldings below the principal storey.
  for (z=[1,7.8,14.2]) block(50.7,SOUTH,1.08,NORTH-SOUTH,z+0.28,TRIM,z);
  for (y=[-45,25.8]) {
    turret(40,y,11,8.2,35);
    translate([51,y,0]) rotate(90) front(8.2,2,27,4,false,true);
  }
  for (y=[SOUTH-29,NORTH]) {
    wing(36,y,6,29,19,23);
    wing(52.5,y,8.7,29,22,26);
    for (v=[y,y+20.4]) {
      wing(40,v,12,8.6,19,23);
      turret(50,v,12,8.6,33);
      translate([62,v,0]) rotate(90) front(8.6,2,25,3,false,true);
    }
    translate([61.2,y+8.6,0]) rotate(90) front(11.8,3,25,3,true,true);
    for (s=[0,1]) translate([50+s*12,y+s*29,0]) rotate(180*s) front(12,2,25,3,false);
  }
  // The wall steps out at the end pavilions. The central promenade
  // ends at x=61.5 in the 2012 surface, with a clear strip by the parapet.
  block(50.8,SOUTH,10.7,NORTH-SOUTH,0.83,"worn-flagstone",-4.9);
  for (r=[[SOUTH,NORTH,61.5,38],[-138.5,SOUTH,63.9,5],[NORTH,127.5,63.9,5]]) {
    length=r[1]-r[0];
    block(r[2]-0.73,r[0],0.73,length,1.94,"balustrade",0.76);
    block(r[2]-1.9,r[0],1.9,length,0.86,"stone",-5);
    for (i=[0:r[3]]) block(r[2]-0.85,r[0]+i*length/r[3],1,0.55,2.1,TRIM,0.75);
  }
  // Two runs of striped awnings, as in Commons 175135731.
  awning(-108,45,4.7,"maroon-paint");
  awning(-43,50,4.45,"sage-paint");
}

module awning(y,length,h,colour) {
  material("cream-paint") translate([0,y,0]) slab(length)
    polygon([[52,3.44],[55.2,h],[58.3,3.44],[58.3,3.25],[55.2,h-0.18],[52,3.25]]);
  block(58.22,y,0.12,length,3.45,colour,3.03);
  for (i=[0:length/5]) {
    block(58.18,y+i*5,0.12,0.12,3.39,"white-paint",0.82);
    block(52,y+i*5,0.12,0.12,3.39,"white-paint",0.82);
  }
  for (i=[0:length/2.5-1]) material(colour)
    translate([0,y+i*2.5,0]) slab(0.55)
      polygon([[55.2,h+0.025],[58.32,3.47],[58.32,3.4],[55.2,h-0.04]]);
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
    // Median heights in one-metre rings around the lobby give the
    // shoulders of the octagon. The published tip is above the returns.
    for (s=[[0,24,10.25,10.25,STONE],[24,33,10.25,6.35,ROOF],
            [33,48,5.25,5.25,STONE],[48,52,5.42,3.8,ROOF],
            [52,58,3.15,3.15,TRIM],[58,65,3.35,2.1,ROOF],[65,SPIRE,2.1,0.13,TRIM]])
      material(s[4]) translate([0,0,s[0]]) rotate(22.5)
        cylinder(r1=s[2],r2=s[3],h=s[1]-s[0],$fn=8);
    for (a=[0:45:315]) rotate(a) {
      for (s=[[4.85,34,47,2.85],[2.91,52.4,57.7,1.56]]) {
        block(-s[3]/2,-s[0]-0.12,s[3],0.32,s[2],"leaded-window",s[1]);
        block(-0.12,-s[0]-0.28,0.24,0.46,s[2],TRIM,s[1]);
      }
      rotate(22.5) {
        translate([5.4,0,0]) pin(33,21,0.76);
        translate([3.24,0,0]) pin(51,16,0.5);
      }
    }
  }
}

module courts() {
  // Chambers, cross passages and the two wings facing the bridge and gardens.
  range_roof(-123,76,18.9,[[-4,20.2],[-3,20.3],[1.3,25.45],[5.7,25.45],[11,19.1],[12,19.1]]);
  block(1.3,-122,4.4,74,25.55,"lead",25.4);
  // Shallow lead roof over the Commons, with lower strips to either side.
  range_roof(37,39,22,[[-4,24.85],[0,24.85],[0.8,26.3],[6.5,26.3],[7.4,24.95],[11,24.95],[12,22.3]],"lead");
  block(-4,22,16,15,25.25,"lead");
  block(-12,22,8,17,21,"lead");
  block(12,22,4,15,25.8,"lead");
  wing(0.8,-47,6.2,69,23,28);
  range_roof(81,53,17,[[-8.8,18.8],[-3.4,23.65],[-0.5,23.65],[5,19.2],[6.2,17.1]]);
  wing(-4,119,55,8.6,19,23);
  wing(-15,-138,67,8.6,19,23);
  wing(-15,-130,27,8,19,24);
  translate([50,127.6,0]) rotate(180) front(54,10,21);
  translate([-15,-138,0]) front(65,11,21);
  translate([-8.8,134,0]) rotate(-90) front(52,9,21);
  for (b=[[-9,74,45,11,20.5,22.3],
          [15,28,26,5,24,27],[-8,-47,24,13,19,25],[14,-43,27,5,24,27],
          [11,-10.5,31,11,17.2,28.2],[11,-93,26,11,11.5,13],[18,-93,19,6,24,26],[27,-87,9,49,20,20.45],
          [28,32,8,45,20.25,20.85],[26,-38,11,33,12.7,13.3],[26,-5,11,33,9.7,10.3],[11,-37,4,65,9.1,9.8],
          [12,-87,4,40,11.55,12.1],[12,37,5,39,12.6,13.2],[-9,40,6,36,12.55,13.25],
          [-31,74,23,7.3,18.5,21],[-30,44,9,31,16,20],
          [-15,22,8,17,8,12],[-10,-11,11,34,8,12]])
    wing(b[0],b[1],b[2],b[3],b[4],b[5]);
  lantern(3.8,81,45);
  lantern(-4,-40.5,46);
  lantern(-5,31,39);
}

module west() {
  range_roof(-117,106,19.25,[[-35,19.6],[-32,23.45],[-29.3,19.75],[-25.5,19.65]]);
  translate([-35,-11,0]) rotate(-90) front(106,20,21);
  for (b=[[-26,-111,7,18,14.2,15],[-26,-44,20,8,17.4,18.1],[-26,-74,7,25,15.5,17.1],[-19,-93,12,17,13,15],[-26,-36,20,12,19.55,20.15],
          [-26,-93,7,17,19,20.5],[-35,-117,32,7,12.5,14],[-8,-93,4,46,11.55,12.05],
          [-26,-24,5,12,18,23]]) wing(b[0],b[1],b[2],b[3],b[4],b[5]);
  turret(-39.5,-69,10,9.6,26);
  translate([-39.5,-59.4,0]) rotate(-90) front(9.6,2,19);
  // St Stephen's Hall and porch, crossing the south end of Westminster Hall.
  wing(-67,-10.7,59,14.2,20,27.15);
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
