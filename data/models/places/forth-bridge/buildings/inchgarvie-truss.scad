use <openheritage-1.scad>

// Local x runs outwards from the tower. Rotate the south half by 180 degrees.
// Westhofen (1890), General Description and Figs. 5, 116–120.
// Right longitudinal truss, looking outwards, with the transverse frames.
SIDE = -1;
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
module wind(a,b,w,h,normal,pitch,paired=false) {
  axis = (b-a)/norm(b-a);
  transverse = cross(normal,axis);
  v = transverse/norm(transverse);
  n = cross(axis,v);
  for (sign = [-1,1]) {
    translate(sign*n*h/2) lattice(a,b,w,sign*n,pitch);
    // Second diagonal on the exposed faces. Keep the two webs on
    // adjacent planes, like the overlapping strips in the photograph.
    if (paired) translate(sign*n*(h/2+0.072*w)) lattice(a,b,w,-sign*n,pitch);
    translate(sign*v*(w-h*0.072)/2) lattice(a,b,h-w*0.072,sign*v,pitch);
  }
}

module brace(a,b,width) {
  lattice(a,b,width,a.x == b.x ? [1,0,0] : [0,1,0],5.8);
}

// Cross the paired struts above the train opening.
module strut_frame(foot, head) {
  sill = foot+(head-foot)*(RAIL+7-foot.z)/(head.z-foot.z);
  mid = (sill+head)/2;
  for (p = [sill,mid]) bar(p,[p.x,-p.y,p.z],0.42);
  for (side = [-1,1]) scale([1,side,1]) {
    wind(sill,[mid.x,-mid.y,mid.z],1.35,1.2,[1,0,0],2.9);
    lattice(mid,[head.x,-head.y,head.z],1.2,[1,0,0]);
  }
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
      // Top and bottom gussets at the centre of each crossed pair.
      if (i < 3) for (p = [lower(a,-side),lower(b,-side)]) {
        centre = p+(mid-p)*abs(p.y)/(abs(p.y)+abs(mid.y));
        for (z = [-1,1]) translate(centre+[0,0,z*(2.1-a)/2])
          cube([2.4,2.4,0.16],center=true);
      }
      if (i < 4) strut_frame(lower(a,1),upper(b,1));
      if (i < 3) {
        foot = lower(a,1);
        head = upper(b,1);
        sill = foot+(head-foot)*(RAIL-4.2-foot.z)/(head.z-foot.z);
        // Looking up, these cross the bottom wind girders in projection.
        for (s = [-1,1]) {
          corner = [sill.x,-s*sill.y,sill.z];
          if (i < 2) {
            wind(lower(a,s),corner,2.05,1.9,[1,0,0],2.05,true);
            translate(corner) cube([1.5,2,1.35],center=true);
          }
          else lattice(lower(a,s),corner,1.25,[1,0,0],2.6);
        }
      }
      lattice(upper(b,-1),upper(b,1),1.25,[0,0,1],3);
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
    }
    translate([half,0,0]) arm();
  }
}

module suspended() {
  length = 350*FT;
  panels = 8;
  step = length/panels;
  function height(i) = TIP+FT*(40+10*sin(180*i/panels));
  function chord(i,y) = [i*step,sign(y)*11*FT,(height(floor(i))+height(ceil(i)))/2];
  material(RED) for (y = [-4.9,4.9]) {
    for (i = [0:panels-1]) {
      bar(chord(i,y),chord(i+1,y),1.2);
      // Two panels of top bracing per bay and a vertical at the crossing.
      for (j = [0,0.5]) {
        bar(chord(i+j,y),chord(i+j+0.5,-y),0.28);
        if (y > 0) bar([(i+j)*step,-y,TIP],[(i+j)*step,y,TIP],0.8);
      }
      apex = (chord(i,y)+chord(i+1,y))/2;
      bar([apex.x,y,TIP],[apex.x,(y+apex.y)/2,(TIP+apex.z)/2],0.34);
      bar(chord(i,y),[(i+1)*step,y,TIP],0.48);
      bar(chord(i+1,y),[i*step,y,TIP],0.48);
    }
    bar([0,y,TIP],[length,y,TIP],3*FT);
    for (i = [0,panels]) bar([i*step,y,TIP],chord(i,y),0.9);
  }
}

tower(MIDDLE);
translate([MIDDLE+ARM,0,0]) suspended();

// Fig. 120, section of the internal viaduct. The splayed outriggers
// support the footways. Narrow transverse lattices flank each X.
module floor_frames(reach) {
  count = round(reach/5.2);
  material(RED) for (i = [0:2:count-1]) {
    x = i*reach/count;
    for (s = [-1,1]) {
      y = s*TRACK_GIRDER;
      lattice([x,y,-4.32],[x,y,-1.12],0.64,[1,0,0],0.64);
      bar([x,y+0.31*s,-4.32],[x,3.8*s,-1.0],0.14);
      bar([x,y,-2.13],[x,3.36*s,-2.13],0.11);
      bar([x,y,-1.12],[x,3.8*s,-1.12],0.21);
      translate([x,y,-4.36]) cube([0.52,0.73,0.37],center=true);
    }
    bar([x,0,-1.12],[x,0,-2.72],0.13);
    translate([x,0,-2.72]) cube([0.18,0.51,0.42],center=true);
  }
}

translate([0,0,RAIL]) floor_frames(MIDDLE+BAYS[4]);
