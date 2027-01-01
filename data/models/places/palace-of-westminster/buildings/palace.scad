use <openheritage-1.scad>

// Grid origin 530260, 179500, aligned with the river front. Coordinates
// from relation 1567699 and its building parts. Ridges from the 2012 DSM.
// Bay spacing and parapets follow the Lambeth view (Commons 150464407).
RIVER = 50; // east wall at the southern end, before the projecting ribs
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

// East-west sections list northing and height. In the survey the court
// ranges often have a flat lead centre rather than a single ridge.
module cross_roof(x,length,base,profile,m=ROOF) {
  translate([x+length,0,0]) rotate(90) range_roof(0,length,base,profile,m);
}

module flats(ranges) {
  for (r=ranges) {
    block(r[0],r[1],r[2],r[3],r[4]-0.18);
    block(r[0],r[1],r[2],r[3],r[4],"lead",r[4]-0.2);
  }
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
  for (b=[[SOUTH,-45,12,20.2,RIVER],[-36.8,25.8,11,24.4,50.4],[34,NORTH,12,20.2,50.6]]) {
    length=b[1]-b[0];
    middle=b[2]==11;
    if (middle) range_roof(b[0],length,19,
        [[36,19.5],[37,19.5],[45.4,28.2],[b[4],22.7]]);
    else range_roof(b[0],length,18.3,
        [[36,23.6],[40,23.85],[41,24.25],[42,24.25],[43,23.85],[45.5,23.7],[b[4],19.15]]);
    block(b[4]-0.6,b[0],0.6,length,b[3]-1.4,STONE,17);
    for (i=[0:b[2]-1]) dormer(b[4]-1.5,b[0]+(i+0.5)*length/b[2],middle?24.85:20.55);
    translate([b[4],b[0],0]) rotate(90) front(length,b[2],b[3],middle?4:3,true,true);
  }
  // Projecting mouldings below the principal storey.
  for (z=[1,7.8,14.2]) block(49.8,SOUTH,1.46,NORTH-SOUTH,z+0.28,TRIM,z);
  for (y=[-45,25.8]) {
    block(40,y,11,8.2,31.65);
    turret(42,y+1.85,7.7,4.5,35.45);
    translate([51,y,0]) rotate(90) front(8.2,2,27,4,false,true);
  }
  // The two pavilion courts have different inner ranges. Narrow
  // ridges run north-south between the four corner towers.
  range_roof(-130,13,18,[[36,18.1],[39.8,22.1],[41.2,22],[42.6,19.3]]);
  range_roof(105,15,18,[[36.5,18.2],[39,21.3],[41.7,19]]);
  flats([[42,-130,5,13,13.65],[42,105,6,4,21.5],[42,98.5,8,6.5,11.8],
         [36,-117.5,7,8,25.55],[43,-117.5,7,8,22.2],[36,98.5,6,6.5,26.4]]);
  wing(37,99.5,4,4.5,29.9,31.4);
  for (y=[SOUTH-29,NORTH]) {
    range_roof(y+7,15,18.6,[[52.5,19],[55.6,25.9],[56.3,25.9],[61.2,21]]);
    block(60.8,y+8.6,0.4,11.8,23.65,STONE,18);
    for (v=[y,y+20.4]) {
      // The centre of each tower roof stands above its outer walks.
      block(50,v,11.65,8.6,28.6);
      turret(51.5,v+1.55,8.6,5.5,32.75);
      translate([61.65,v,0]) rotate(90) front(8.6,2,25,3,false,true);
    }
    translate([61.2,y+8.6,0]) rotate(90) front(11.8,3,24,3,true,true);
    for (s=[0,1]) translate([50+s*11.65,y+s*29,0]) rotate(180*s) front(11.65,2,25,3,false);
  }
  // The wall steps out at the end pavilions. The central promenade
  // ends at x=61.5 in the 2012 surface, with a clear strip by the parapet.
  block(49.7,SOUTH,11.8,NORTH-SOUTH,0.83,"worn-flagstone",-4.9);
  for (r=[[SOUTH,NORTH,61.5,38],[-138.5,SOUTH,62.15,5],[NORTH,127.5,62.45,5]]) {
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
  // Commons and the north approach
  range_roof(37,39,22,[[-4,24.85],[0,24.85],[0.8,26.3],[6.5,26.3],[7.4,24.95],[11,24.95],[12,22.3]],"lead");
  flats([[-4,23,15.5,14,24.88],[-12,23,8,15.5,20.95],[-11.3,23.6,3.8,9,27.75],[11.5,28,5,7,24.9],
         [11,34.8,5.8,6,27.15],[-4,75,15,10.3,25.95],[7.7,66,3.8,10,26.55]]);
  range_roof(-47,70,23,[[0.4,23.9],[3.75,28.05],[7.2,23.85]]);
  range_roof(81,43,17,[[-8.8,18.8],[-3.4,23.65],[-0.5,23.65],[5,19.2],[6.2,17.1]]);
  range_roof(124,10,17,[[-8.8,18.8],[-4.8,23.1],[-3.4,23.1],[2,18.4]]);
  cross_roof(-4,54,18,[[119,18.2],[123.1,23.25],[127.5,18.35]]);
  cross_roof(-15,65,17,[[ -138,17.6],[-133.65,23.15],[-129.8,17.8]]);
  flats([[-15,-133.2,25.6,10.6,23.2],[-16,-122.6,12,13,13.12],[36,-134,14,4.6,22.05]]);
  wing(10,-127.6,3.25,4.8,30.4,32.4);
  translate([50,127.6,0]) rotate(180) front(54,10,21);
  translate([-15,-138,0]) front(65,11,21);
  translate([-8.8,134,0]) rotate(-90) front(52,9,21);
  // Crossings and galleries east of the two chambers.
  cross_roof(-8,44,18.7,[[74.5,19.2],[78,21.55],[82,21.45],[84.3,19.1]]);
  cross_roof(12,28.8,22.9,[[27.8,23.2],[30.4,26.85],[33.5,23.1]]);
  cross_roof(-5,46,22.6,[[-44,23.1],[-41.5,26.75],[-38.4,23]]);
  cross_roof(10,18,16.9,[[-11.6,17.2],[-9,17.5],[-5.15,27.9],[-2.8,23.6],[-1.9,17.2]]);
  flats([[15,-15.8,13,5.6,15.92],[26,-33.5,10,16,13.25],[25.5,3,4,9,9.23],
         [29.5,8.5,6.5,19.5,9.97],[25,19.5,4.5,8.5,9.9],[11,-33,3.5,60.8,9.15],
         [10,-32.8,4,17.2,9.82],[14,-32.8,11.6,1.2,9.4],[14,3.4,11.6,4.8,9.6],
         [29.5,2,6.5,6.5,8.65],[13.7,3.4,0.8,18.1,10.36],
         [13,-38.3,23,4.95,19.96],[6.8,-38.6,3,4,23.7],[10,-38,3,4,16.9],
         [7,-50.5,8,6.2,22.13],[15,-51,12,5.5,10.5],
         [11,-93,6,6,12.15],[12,-87,2.4,38,11.93],[12,41,5,33,13.04],
         [28,33,8,5,23.7],[28,38,8,7.5,20.6],[28,45.5,8,29.5,20.07],
         [29.5,55,4.7,8,21.76],[25,33,3.5,5,23.69],[27,-87,9,43,20.23]]);
  cross_roof(17,19,21.2,[[-92.9,22.1],[-90.9,26.05],[-88.5,26],[-86.5,23.2]]);
  // The river-side crossing and its lantern project above the adjacent ranges.
  range_roof(-17.5,17.8,22.8,[[27.6,23],[30,23.8],[34,27.3],[38,25],[41.5,26.3]]);
  cross_roof(27.5,17.8,23,[[-10.5,24.5],[-8,28.45],[-3,28.5],[0.3,25]]);
  flats([[35.8,-16.5,5,20.6,26.05],[34.8,15.4,6,4.8,26.45]]);
  lantern(38.1,-5.7,44);
  // West of the Commons, the passage meets Westminster Hall obliquely.
  translate([-31,79.4,0]) rotate(-4.2)
    cross_roof(0,23,18,[[-4.5,18.8],[-3,20],[0,23.35],[3.05,19.5]]);
  flats([[-30,45,9,31,13.7],[-28.8,46.6,5,8,20.25],[-28,54.6,5,8,20.25],
         [-27,63,5,12,16.65],[-9.5,41,5.5,31,13],[-8.75,21.5,3.25,2,8.45],
         [-7.6,-10,8.5,33,8.95],[-6.6,36,2.6,7,21.5]]);
  // The walks themselves are in the separate survey of r15475567.
  flats([[-35,35.35,21,2.15,13.08],[-35,37.5,5.7,6.8,13.05],
         [-29.3,37.5,13.3,2.7,9.32]]);
  wing(-24,64,3.7,11,16.6,20.4);
  translate([3.8,80.8,0]) scale([0.78,0.78,1]) lantern(0,0,39);
  lantern(-4,-40.5,43);
  lantern(-5,31,34);
}

module west() {
  range_roof(-117,106,19.25,[[-35,19.6],[-32,23.45],[-29.3,19.75],[-25.5,19.65]]);
  translate([-35,-11,0]) rotate(-90) front(106,20,21);
  flats([[-28,-110.5,3.7,16.5,14.65],[-28,-93.5,10,17,20.14],
         [-18,-93.5,8.7,7.4,14.72],[-18,-86.1,8.7,4.1,9.92],[-18,-82,8.7,5.5,14.71],[-9.3,-93.5,2.4,17,13.55],
         [-28,-75,9.5,18.5,17.06],[-26,-56.5,7.5,6.5,16.5],
         [-26,-41.6,20,8.6,12.65],[-18,-40.2,5,4,14.24],[-22,-41,4,5,13.28],[-28,-33.5,22,9.35,20.24],
         [-29,-117,10,6.5,21.84],[-19,-117,4,6.5,17.84],[-7.5,-93,3.5,45,11.92],
         [-26.5,-24.5,5.5,7,23.79],[-26,-17.5,2.6,3.8,17.45]]);
  cross_roof(-27,21,17,[[-50,17.4],[-46,23.35],[-41.4,17.5]]);
  wing(-26,-38.5,5.2,6,19.35,22.65);
  turret(-36.5,-68.5,8.7,8.4,27.65);
  translate([-36.5,-60.1,0]) rotate(-90) front(8.4,2,19);
  // St Stephen's Hall and porch, crossing the south end of Westminster Hall.
  // The ridge falls south by 3.8 m along the 59 m length.
  translate([-67,-1.2,0]) rotate(-3.7)
    cross_roof(0,60.5,20.4,[[-6.3,22.4],[-4.8,21.1],[0,27.2],[4.2,21.9],[5.9,22.1]]);
  flats([[-51,-9,4,11.3,26.05],[-67,-9.6,3,4,27.6],[-67,3,4,4.2,30.9]]);
  for (y=[-8,5]) translate([-66,y,0]) pin(25,11,1.56);
  translate([-67,5.5,0]) rotate(-90) front(14.2,3,22);
  translate([-67,-1.6,0]) rotate(-90)
    material("door") slab(0.1,0.88) arch("pointed",6.4,10,3);
  translate([-64,-7.65,0]) rotate(-3.7) front(26,5,21);
}

river_front();
courts();
central_tower();
west();
