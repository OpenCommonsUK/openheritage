use <openheritage-1.scad>

// Local x runs outwards from the tower. Rotate the south half by 180 degrees.
// Westhofen (1890), General Description and Figs. 5, 116–120.
// Left longitudinal truss, looking outwards, with the railway viaduct.
SIDE = 1;
FT = 0.3048;
MIDDLE = 130*FT;
OUTER = 72.5*FT;
ARM = 680*FT;
TRACK_GIRDER = 8*FT;  // 16 ft between centres (Fig. 120)
RAIL = 50.4;  // 2021 surface survey
HIGH_WATER = RAIL - 157*FT;
CAP = HIGH_WATER + 18*FT;
TOP = 330*FT;
FOOT = 110.67 - TOP;
BASE = 60*FT;
CROWN = 16.5*FT;
TIP = RAIL - 4.5*FT;  // 151 ft clearance and half a 3 ft girder
BAYS = [0, 52, 95, 130, 159, 184, ARM];  // survey stations approximated against Plate III
RED = "red-paint";

module tube(a, b, diameter, end_d = undef, box = false) {
  d = b - a;
  translate(a) rotate([0, acos(d.z / norm(d)), atan2(d.y, d.x)])
    rotate([0,0,box ? 45 : 0])
      cylinder(h = norm(d), d1 = diameter*(box ? sqrt(2) : 1),
               d2 = (is_undef(end_d) ? diameter : end_d)*(box ? sqrt(2) : 1),
               $fn = box ? 4 : 12);
}

module pier() {
  material("granite-courses") translate([0, 0, -6]) cylinder(h = CAP + 5, d1 = 55*FT, d2 = 49*FT, $fn = 20);
  material("granite") translate([0, 0, CAP - 1]) cylinder(h = 1, d = 16, $fn = 20);
  material("iron") translate([0,0,CAP]) cylinder(h = 0.6, d = 8, $fn = 16);
}

// Straight in plan, changing slope at each junction. The intermediate
// levels interpolate the survey between the documented end dimensions.
function lower(t, side) = [ARM*t, side*(BASE*(1-t)+(16+1/12)*FT*t),
                            FOOT+(TIP-FOOT)*(2*t-t*t)];
function upper(t, side) = [ARM*t, side*(CROWN*(1-t)+11*FT*t),
                            (FOOT+TOP)*(1-t)+(TIP+34*FT)*t];
function size_at(x) = x <= BAYS[4] ? FT*(12-5.5*x/BAYS[4])
                                    : FT*(6.5-3.5*(x-BAYS[4])/(ARM-BAYS[4]));

// Two continuous strips joined by alternating diagonals. The openings
// are cut in one plate so the web and strips share their edges.
module lattice(a, b, width, normal, pitch = 5.7) {
  axis = (b-a)/norm(b-a);
  transverse = cross(normal,axis);
  v = transverse/norm(transverse);
  n = cross(axis,v);
  length = norm(b-a);
  count = max(3,round(length/pitch));
  step = length/count;
  radius = width*0.428;
  multmatrix([[axis.x,v.x,n.x,a.x],[axis.y,v.y,n.y,a.y],
              [axis.z,v.z,n.z,a.z],[0,0,0,1]])
    linear_extrude(height = 0.072*width,center = true)
      difference() {
        translate([0,-width/2]) square([length,width]);
        for (i = [1:count-1]) translate([i*step,0]) scale([1,i%2 ? 1 : -1])
          polygon([[-0.936*step,-radius],[0.936*step,-radius],[0,radius]]);
      }
}

// Open wind girders with four laced faces, as described by Westhofen.
// Width, depth and panel spacing are estimates from the underside view.
module wind(a,b,w,h,normal,pitch) {
  axis = (b-a)/norm(b-a);
  transverse = cross(normal,axis);
  v = transverse/norm(transverse);
  n = cross(axis,v);
  for (sign = [-1,1]) {
    translate(sign*n*h/2) lattice(a,b,w,sign*n,pitch);
    translate(sign*v*(w-h*0.072)/2) lattice(a,b,h-w*0.072,sign*v,pitch);
  }
}

// Plate III, figs. 11 and 13. The short central posts stand on the X.
module crossing(p,q) {
  top = p+(q-p)*(RAIL-4.1-p.z)/(q.z-p.z);
  centre = (p.z+top.z)/2;
  for (s = [-1,1]) {
    lattice([p.x,s*p.y,p.z],[p.x,-s*top.y,top.z],1.45,[1,0,0],2.65);
    bar([p.x,s*TRACK_GIRDER,centre],[p.x,s*TRACK_GIRDER,top.z],0.42);
    bar([p.x,-s*TRACK_GIRDER,centre],[p.x,s*TRACK_GIRDER,top.z],0.24);
  }
  bar(top,[top.x,-top.y,top.z],0.44);
  bar([p.x,-TRACK_GIRDER,centre],[p.x,TRACK_GIRDER,centre],0.48);
}

// Trestle at the first junction and shorter supports further out.
module trestle(p) {
  z = RAIL-4.1;
  wind(p,[p.x,-p.y,p.z],1.25,1.35,[0,0,1],2.35);
  for (s = [-1,1]) {
    foot = [p.x,s*TRACK_GIRDER,p.z];
    seat = [p.x,s*TRACK_GIRDER,z];
    bar(foot,seat,0.48);
    bar([p.x,s*p.y,p.z],seat,0.38);
    levels = p.z < 30 ? 2 : 1;
    for (j = [0:levels-1])
      bar([p.x,-foot.y,p.z+j*(z-p.z)/levels],foot+(seat-foot)*(j+1)/levels,0.25);
    if (levels == 2) {
      knee = ([p.x,s*p.y,p.z]+seat)/2;
      bar(knee,[p.x,0,knee.z],0.25);
      bar(knee,foot,0.22);
    }
  }
}

module brace(a,b,width) {
  lattice(a,b,width,a.x == b.x ? [1,0,0] : [0,1,0],5.8);
}

function flange(t, side) = [ARM*t, upper(t,side).y/3.8, upper(t,side).z];

module arm() {
  let (side = SIDE) {
    for (i = [0:5]) {
      a = BAYS[i]/ARM;
      b = BAYS[i+1]/ARM;
      tube(lower(a,side),lower(b,side),size_at(ARM*a),size_at(ARM*b),i >= 4);
      // Two flanges and an open web along the top chord.
      for (z = [-1.4,1.4]) translate([0,0,z])
        scale([1,3.8,1])
          bar(flange(a,side), flange(b,side), 0.78-0.33*a);
      panels = round((b-a)*ARM/7.5);
      for (j = [0:panels-1]) {
        p = upper(a+j*(b-a)/panels,side);
        q = upper(a+(j+1)*(b-a)/panels,side);
        offset = [0,0,j%2 ? 1.4 : -1.4];
        bar(p+offset,q-offset,0.25);
      }
      bar(upper(a,side)-[0,0,1.4], upper(a,side)+[0,0,1.4], 1);
      tube(lower(a,side),upper(b,side),2.1-1.1*a,box = i == 5);
      if (i < 2) wind(upper(a,side),lower(b,side),2.65-1.4*a,2.2-a,[0,1,0],3.1);
      else brace(upper(a,side),lower(b,side),2.65-1.4*a);
      // Vertical tie under the crossing of the strut and inclined tie.
      depth_a = upper(a,side).z-lower(a,side).z;
      depth_b = upper(b,side).z-lower(b,side).z;
      fraction = depth_a/(depth_a+depth_b);
      mid = lower(a,side)+(lower(b,side)-lower(a,side))*fraction;
      joint = lower(a,side)+(upper(b,side)-lower(a,side))*fraction;
      if (i < 2) wind(mid,joint,1.8-a,1.55-a,[0,1,0],2.2);
      else lattice(mid,joint,1.65-0.75*a,[0,1,0],2.65);
      // Westhofen describes gussets at the intersections of the ties
      // and struts. Plate III shows paired plates over the lower tubes.
      if (i < 3) {
        translate(joint) cube([2.9-a,2.35-a,2.45-a],center=true);
        for (p = [lower(b,side),mid]) for (z = [-1,1])
          translate(p+[0,-side*0.8,z*(1-a/2)])
            cube([3.5-a,2.7-a,0.17],center=true);
      }
      // Two pairs of bottom diagonals per bay, twelve per arm.
      for (node = [lower(a,-side),lower(b,-side)]) {
        if (i < 3) wind(node,mid,2.1-a,2.1-a,[0,0,1],2.35);
        else lattice(node,mid,1.8-a,[0,0,1],2.8);
      }
      if (i < 2) crossing(mid,joint);
      if (i == 2) trestle(mid);
      if (i < 3) trestle(lower(b,1));
      // The deep internal viaduct gives way to shallow cross-bearers.
      if (i >= 3) for (point = [mid,lower(b,1)]) {
        bar(point,[point.x,-point.y,point.z],0.8);
        for (s = [-1,1])
          bar([point.x,s*TRACK_GIRDER,point.z],[point.x,s*TRACK_GIRDER,RAIL-0.85],0.5);
      }
      if (i == 5) bar(lower(1,side),upper(1,side)+[0,0,1.8],1.1);
    }
  }
}

module tower(half) {
  translate([half, SIDE*BASE, 0]) pier();
  material(RED) {
    let (side = SIDE) {
      base = [half, side*BASE, FOOT];
      head = [half, side*CROWN, FOOT+TOP];
      tube(base, head, 12*FT);
      centre = [0,side*(BASE+CROWN)/2,FOOT+TOP/2];
      tube(base,centre,2.6);
      tube(centre,head,2.6);
      bar(head,[0,0,FOOT+TOP],0.55);
      bar(base,[0,-side*BASE,FOOT],1.15);
      bar([half,centre.y,centre.z],[0,-centre.y,centre.z],0.48);
      {
        lattice([0,side*BASE,FOOT],centre,1.9,[0,1,0],5);
        tube(centre,[0,side*CROWN,FOOT+TOP],1.6);
      }
      tube(base,[0,side*BASE,FOOT],12*FT);
      brace(head,[0,side*CROWN,FOOT+TOP],2.8);
      translate([0,side*CROWN-1.45,FOOT+TOP+1.4]) cube([half,2.9,0.65]);
      // Keep the train opening clear through the transverse frames.
      deck = base + (head-base)*(RAIL-4.2-FOOT)/TOP;
      lintel = base + (head-base)*(RAIL+7-FOOT)/TOP;
      mid = (head+lintel)/2;
      brace(base,[deck.x,-deck.y,deck.z],1.8);
      brace(head,[mid.x,-mid.y,mid.z],1.6);
      brace(mid,[lintel.x,-lintel.y,lintel.z],1.6);
      lattice(lintel,[0,lintel.y,lintel.z],2,[0,1,0],6);
      for (p = [base,deck,lintel,mid])
        bar(p,[p.x,-p.y,p.z],1.15);
    }
    translate([half,0,0]) arm();
  }
}

tower(MIDDLE);
HALF = MIDDLE+ARM+350*FT;
translate([0,0,RAIL]) {
  length = HALF;
  material("dark-timber") translate([0,-3.8,-1]) cube([length,7.6,1]);
  // Approximate the 4 ft 6 in wind fence with posts and a rail.
  material(RED) for (y = [-3.75,3.75]) {
    bar([0,y,4.5*FT],[length,y,4.5*FT],0.15);
    for (x = [0:13:length]) bar([x,y,0],[x,y,4.5*FT],0.14);
  }
  material("iron") for (y = [-2.72,-1.28,1.28,2.72]) translate([0,y,0]) cube([length,0.18,0.2]);
  // The deep internal viaduct finishes at bay four. Beyond it the
  // rail troughs rest on the cross girders (Westhofen, Figs. 119–120).
  reach = MIDDLE+BAYS[4];
  material(RED) {
    // Fig. 119, both diagonals in each side panel. Fig. 120, transverse
    // ties and floor beams between the two longitudinal girders.
    bays = round(reach/5.2);
    step = reach/bays;
    for (s = [-1,1]) {
      y = s*TRACK_GIRDER;
      for (z = [-1.12,-4.32]) bar([0,y,z],[reach,y,z],0.29);
      for (i = [0:bays-1]) {
        x = i*step;
        if (i%2 == 1) bar([x,y,-4.32],[x,y,-1.12],0.23);
        for (d = [-1,1])
          bar([x,y,-2.72+d*1.6],[x+step,y,-2.72-d*1.6],0.145);
        if (i%2 == 0) bar([x,y,-4.32],[x,-y,-1.12],0.14);
      }
    }
    for (i = [0:bays]) {
      x = i*step;
      bar([x,-TRACK_GIRDER,-4.32],[x,TRACK_GIRDER,-4.32],0.24);
    }
    // Paired crossed straps and narrow laced lower flanges.
    w = TRACK_GIRDER-0.28;
    translate([0,0,-4.6]) linear_extrude(height = 0.1)
      difference() {
        translate([0,-w-0.56]) square([reach,2*w+1.12]);
        panels = round(reach/1.06);
        pitch = reach/panels;
        for (s = [-1,1]) for (i = [1:panels-1])
          translate([i*pitch,s*TRACK_GIRDER]) scale([1,i%2 ? 1 : -1])
            polygon([[-0.9*pitch,-0.2],[0.9*pitch,-0.2],[0,0.2]]);
        for (i = [0:bays-1]) translate([(i+0.5)*step,0])
          for (s = [-1,1]) scale([s,s]) {
            polygon([[-step/2+0.63,w-0.1],[step/2-0.63,w-0.1],[0,0.4]]);
            polygon([[step/2-0.14,-w+0.47],[step/2-0.14,w-0.47],[0.59,0]]);
            for (k = [-1,1]) scale([k,1])
              polygon([[0.18,0.25],[0.39,0.12],[step/2-0.22,w-0.27],[step/2-0.42,w-0.13]]);
          }
      }
  }
}
