use <openheritage-1.scad>

// The outer walls run about 30 m along the slope. The laser survey
// gives two parallel ranges with a cross wall and gaps in the west side.
// The 2024 flight fixes the gable peaks. Broken window heads are estimates from commons-117846718.
ROCK = "granite-rubble";
BASE = -2;
module stretch(a,b,profile) material(ROCK) ruined_wall(a,b,0.62,profile,base = BASE) children();
module gap(x,z = -0.21,w = 1.04) translate([x-w/2,z]) square([w,2.09-z]);
stretch([-7.2,-14.4],[-7.2,14.7],[[0,1.4],[1,2.15],[2,2.31],[3.7,2.37],[4.1,2.31],[5,2.32],[6,2.03],[7.2,2.37],
  [9,2.32],[10,2.29],[10.7,2.14],[11.42,2.41],[11.43,-0.51],[17.37,-0.51],[17.38,2.26],
  [18,2.25],[20,1.45],[22,1.81],[24,2.1],[26.2,2.47],
  [27,2.21],[29.1,1.46]]) {
  // Low returns near y = -10.1 and the narrow entrance in
  // commons-117846718. The other opening has a raised sill.
  gap(4.3,-0.26,0.91);
  gap(10.25,1.03,0.86);
  gap(24.8,-0.45);
  for (x = [6.14,20.2,27]) gap(x,0.81,0.82);
}
// Looking east through the west doorway in commons-117846688, the sea
// shows through a doorway flanked by two low sills. In the 2024 points the
// floor continues between the piers at y = -0.50 and y = 0.75.
stretch([6.9,-14.4],[6.9,14.7],[[0,1.65],[3,1.92],[5,1.66],[8,1.88],[9,1.05],[10.1,1.66],
  [10.47,2.16],[10.88,2.17],[10.93,2.32],[11.53,2.29],[12.32,2.29],[12.79,2.25],[12.81,2.09],
  [13.18,2.03],[13.2,1.92],[13.57,1.89],[13.86,1.71],[15,1.71],[15.25,1.8],[15.28,1.95],
  [15.49,1.95],[15.5,2.11],[15.92,2.18],[15.96,2.33],[16.27,2.36],[16.32,2.22],
  [17.97,2.24],[18.38,2.42],[18.76,2.33],[20,1.85],[23,1.56],[26,1.81],[29.1,1.72]]) {
  for (x = [2.8,7,22.2,26.7]) gap(x,-0.66,1.1);
  translate([13.86,-0.87]) square([1.16,3.64]);
  for (x = [11.22,16.48]) translate([x,0.12]) square([1.06,2.73]);
}
// The two gables differ. The 2024 points fix the south peak at
// (1.02,-14.47) and the north peak at (0.38,14.83), both 4.21 m high.
// The western lengths have tops about 0.6 m across. The returns
// near the chimney breasts stand further into the rooms.
for (north = [false,true]) {
  material(ROCK) ruined_wall([-7.7,north ? 14.15 : -14.72],[-1.4,north ? 14.15 : -14.72],0.6,
      [[0,2.19],[0.39,2.64],[2.26,2.59],[2.89,2.38],[3.32,2.45],[3.55,2.64],[5.73,2.62],[6.3,2.7]],base = BASE) {
    if (north) gap(3.75,0.64,0.9);
  }
}
// The north gable falls away east of the chimney into a broken opening.
material(ROCK) ruined_wall([-1.44,14.28],[6.9,14.28],0.67,
  [[0,2.65],[0.31,3.01],[0.63,3.24],[1,3.53],[1.31,3.8],[1.57,3.96],
   [1.82,4.21],[2.08,4.06],[2.42,3.87],[2.56,3.44],[2.77,3.4],[3.11,3.13],
   [3.52,2.47],[3.85,2.13],[4.24,1.94],[4.61,1.55],[4.84,0.86],[5.4,0.64],
   [6.82,0.4],[7.22,0.86],[7.37,2.61],[7.9,2.92],[8.34,2.44]],base = BASE);
// The smaller southern gable still has a lintel above the window.
material(ROCK) ruined_wall([-1.44,-14.74],[6.9,-14.74],0.65,
  [[0,2.63],[0.34,2.64],[0.36,2.99],[0.63,3.17],[0.93,3.33],[1.44,3.66],
   [1.85,3.74],[2.26,3.96],[2.46,4.21],[2.67,4.1],[2.86,3.69],[3.23,3.44],
   [3.92,3.03],[4.6,3.03],[4.91,2.98],[5.18,2.85],[5.44,3.21],[5.94,3.58],
   [6.44,3.58],[6.94,3.47],[7.44,3.17],[7.69,2.6],[8.34,2.69]],base = BASE)
    translate([6.57,-0.22]) square([1.12,2.52]);
// Projecting chimney breasts and low stone lintels in commons-117846682.
// The recesses and surviving stone courses are estimated.
for (n = [-1,1]) translate([n < 0 ? 1.02 : 0.7,0,0]) scale([1,n,1]) {
  material(ROCK) {
    for (x = [-0.57,0.57]) translate([x,14.14,0.01]) cube([0.23,0.47,1.51],center = true);
    box([-0.69,14.07,0.88],[0.69,14.51,2.45]);
  }
  material("speckled-granite") box([-0.75,13.9,0.65],[0.75,14.46,0.92]);
}
stretch([-1.1,3.24],[-1.1,14.77],[[0,0.86],[1,2.38],[1.28,3.15],[1.72,3.27],[2.05,2.41],[4,2.29],[5,1.61],[8,2.03],[10,2.24],[11.53,2.97]]) gap(5.24);
stretch([-1.3,-14.54],[-1.3,-3.3],[[0,2.09],[1,1.56],[2,0.51],[4,0.33],[6,1.29],[7.8,1.72],[8.8,2.35],[10,2.5],[11.24,1.08]]);
// Only the western ends of these two dividing walls are alike.
// The 2024 returns show a broad low bank in the north rooms, falling
// east from the upright. In the south the high remnant is to the west.
stretch([-7.36,4.49],[6.59,4.49],[[0,2.13],[0.66,2.16],[1.58,2.03],[2.14,1.81],[3.12,1.38],
  [3.54,0.43],[5.12,0.56],[5.68,2.52],[6.08,2.17],[6.25,0.77],[6.71,0.71],[7.28,0.78],
  [8.33,0.87],[8.63,0.96],[9.12,0.78],[9.6,0.69],[10.58,0.74],[11.02,0.67],[11.68,0.56],
  [12.1,0.68],[12.61,0.72],[12.91,0.66],[13.15,2.66],[13.95,2.78]]) gap(4);
material(ROCK) box([-0.43,4.88,0.47],[-0.14,5.18,1.93]);
stretch([-7.36,-5.16],[6.59,-5.16],[[0,2.13],[0.61,2.22],[1.11,2.04],[1.62,1.73],[2.11,1.55],
  [3.12,1.47],[3.36,0.43],[4.99,0.23],[5.57,3.64],[5.79,3.59],[6.11,3.18],[6.61,2.91],
  [6.82,2.88],[6.98,0.76],[7.61,0.37],[8.11,0.4],[10.12,0.34],[11.19,0.26],[11.6,1.05],
  [12.27,1.04],[12.58,1.87],[13.12,2.0],[13.95,2.34]]) gap(4);

// In the open rooms the ground falls away towards the east. The grass and
// broken stones follow the photographs. Individual fallen stones are estimates.
// Floor heights on a metre grid. Median of the seven nearest
// 2024 returns between the walls below the window heads, starting
// in the southwest corner at (-7,-14). The turf covers fallen masonry.
floor_levels = [
  [0.1,0.06,0.02,-0.18,-0.24,-0.21,0.11,0.11,0.14,0.08,-0.08,-0.24,-0.61,-0.62,-0.62],
  [0.12,0.1,0.07,-0.25,-0.27,-0.21,0.11,0.1,0.04,0.04,-0.2,-0.47,-0.61,-0.64,-0.64],
  [0.1,0.1,0.12,-0.27,-0.23,-0.11,0.23,0.1,0.04,-0.14,-0.31,-0.58,-0.67,-0.78,-0.66],
  [-0.14,0.06,-0.16,-0.22,-0.19,-0.02,0.16,0.17,0.1,-0.14,-0.31,-0.57,-0.66,-0.66,-0.66],
  [-0.16,-0.16,-0.17,-0.2,-0.2,-0.2,-0.09,-0.09,-0.15,-0.16,-0.21,-0.36,-0.44,-0.44,-0.4],
  [-0.14,-0.13,-0.1,-0.19,-0.21,-0.16,-0.03,-0.03,-0.14,-0.15,-0.22,-0.29,-0.42,-0.38,-0.38],
  [0.23,0.23,0.21,0.14,-0.21,-0.21,0.09,0.09,-0.1,-0.16,-0.25,-0.35,-0.51,-0.43,-0.43],
  [0.6,0.5,0.64,0.24,-0.19,-0.2,0.03,0.12,0.01,-0.1,-0.25,-0.34,-0.41,-0.44,-0.42],
  [0.78,0.81,0.81,0.05,-0.19,-0.13,0.06,0.22,0.22,0.05,-0.02,-0.23,-0.34,-0.29,-0.29],
  [0.78,0.6,0.23,-0.02,-0.14,-0.14,0.3,0.4,0.34,0.27,0.22,0.01,-0.11,-0.12,-0.12],
  [0.11,0.11,0.04,-0.1,-0.18,-0.16,0.35,0.39,0.28,0.03,0.06,-0.14,-0.11,-0.08,-0.08],
  [0.14,0.15,0.2,-0.18,-0.21,-0.16,0.17,0.17,0.03,-0.02,-0.05,-0.2,-0.16,-0.25,-0.22],
  [0.14,0.27,0.27,-0.2,-0.22,-0.16,0.18,0.12,-0.05,-0.19,-0.23,-0.23,-0.18,-0.22,-0.22],
  [0.05,0.03,-0.12,-0.19,-0.16,-0.01,0.21,0.04,-0.04,-0.2,-0.26,-0.3,-0.22,-0.15,-0.22],
  [0.05,0.05,0.01,-0.15,-0.12,0.08,0.13,0.04,-0.01,-0.2,-0.25,-0.29,-0.24,-0.22,-0.22],
  [0.05,0.01,-0.1,-0.14,-0.14,0,0.29,0.21,0.06,-0.14,-0.29,-0.32,-0.33,-0.28,-0.26],
  [0.27,0.51,0.52,-0.04,-0.16,-0.04,0.32,0.23,-0.03,-0.25,-0.39,-0.32,-0.31,-0.32,-0.26],
  [0.76,0.78,0.73,0.11,-0.15,0.34,0.31,0.16,-0.09,-0.25,-0.36,-0.25,-0.27,-0.11,-0.11],
  [0.51,0.55,0.44,-0,-0.12,0.09,0.39,0.29,0.36,0.22,0.2,0.18,0.11,0.18,0.11],
  [0.5,0.44,0.33,-0.01,-0,0.09,0.63,0.69,0.83,0.69,0.69,0.34,0.34,0.46,0.31],
  [0.5,0.5,0.33,-0.03,-0.08,0.2,0.33,0.33,0.46,0.62,0.4,0.28,-0.03,-0.03,-0.02],
  [0.5,0.5,0.15,-0.14,-0.15,-0.11,0.32,-0.09,-0.03,-0.03,-0.13,-0.17,-0.33,-0.35,-0.35],
  [-0.08,0.32,0.32,-0.16,-0.19,-0.18,0.18,-0.36,-0.34,-0.26,-0.29,-0.4,-0.44,-0.35,-0.35],
  [-0.1,-0.1,-0.1,-0.16,-0.2,-0.18,-0.12,-0.37,-0.41,-0.35,-0.26,-0.38,-0.32,-0.32,-0.31],
  [-0.1,-0.11,-0.13,-0.18,-0.22,-0.23,-0.3,-0.36,-0.43,-0.39,-0.32,-0.32,-0.32,-0.31,-0.31],
  [-0.06,-0.06,0.03,-0.2,-0.22,-0.19,-0.23,-0.35,-0.42,-0.37,-0.37,-0.42,-0.51,-0.5,-0.48],
  [0.13,0.22,0.22,-0.2,-0.23,-0.23,-0.29,-0.35,-0.12,-0.09,-0.34,-0.44,-0.48,-0.46,-0.48],
  [0.15,0.15,0.17,-0.18,-0.21,-0.21,-0.3,-0.31,-0.31,-0.23,-0.25,-0.32,-0.43,-0.4,-0.4],
  [0.12,0.12,0.13,0,-0.1,-0.16,-0.29,-0.25,-0.2,-0.12,-0.02,-0.18,-0.21,-0.23,-0.4]
];
// Grass in the west entrance in commons-117846688. Allow for the
// tufted surface above the sampled floor, tapering to zero by the walls.
function sod(x,y) = 0.15*max(0,min(1,3-abs(y),(x+7)/1.5,(-x-0.5)/1.5));
function turf(x,y) = let(u = x+7,v = y+14,i = min(13,floor(u)),j = min(27,floor(v)),a = u-i,b = v-j)
  sod(x,y)+(1-b)*((1-a)*floor_levels[j][i]+a*floor_levels[j][i+1])+b*((1-a)*floor_levels[j+1][i]+a*floor_levels[j+1][i+1]);
module floors() {
  top = [for (j = [0:28],i = [0:14]) [i-7,j-14,turf(i-7,j-14)]];
  path = concat([for (i = [0:13]) i], [for (j = [1:28]) 15*j-1],
    [for (i = [0:13]) 434-i], [for (j = [28:-1:1]) 15*j]);
  material("rough-turf") polyhedron(points = concat(top,[for (p = top) [p.x,p.y,BASE]]),
    faces = concat([for (j = [0:27],i = [0:13]) let(a = 15*j+i)
      each [[a,a+15,a+16],[a,a+16,a+1],[a+435,a+436,a+451],[a+435,a+451,a+450]]],
      [for (k = [0:len(path)-1]) let(a = path[k],b = path[(k+1)%len(path)])
        each [[a,b,435+b],[a,435+b,435+a]]]));
}
floors();
for (i = [0:134]) {
  x = 6.34*sin(i*117.37+18);
  y = 13.31*cos(i*71.64+62);
  length = 0.56+0.24*cos(i*17);
  if (x > -3 || abs(y) > 1.7)
  material(i%3 == 1 ? "lichened-stone" : "pale-granite")
    translate([x,y,turf(x,y)-0.035]) rotate(37*i) rough_stone([length,0.4+0.12*sin(16*i),0.14+0.09*cos(i*43)],i+719,sunk = 0.14);
}
for (s = [-1,1], i = [0:53]) material(i%2 == 0 ? ROCK : "lichened-stone") {
  y = i*0.51-13.62+0.16*cos(127*i);
  if (abs(y) > 1.67)
    translate([s*(6.43+0.27*sin(i*61)),y,turf(s*6.62,y)]) rough_stone([0.86,0.66,0.17+0.08*cos(121*i)],i+245,sunk = 0.13);
}

// The photograph through the west doorway shows scattered rubble across
// the floor near the opposite openings. The line of the threshold stays open.
for (i = [0:103]) {
  x = 1.83+3.92*sin(i*81.19+23*sin(i*47));
  y = 3.48*cos(i*134.73);
  material(i%4 ? "lichened-stone" : "pale-granite")
    translate([x,y,turf(x,y)-0.03]) rotate(137*i) rough_stone([0.5+0.2*sin(i*72.3),0.39,0.17+0.09*cos(i*29)],i+917,sunk = 0.12);
}

// Splayed jambs and a long granite lintel in commons-117846718.
// The underside and inner faces are in deep shade in the photograph.
material("darkened-stone") {
  box([5.12,-14.745,-0.14],[5.17,-14.1,2.25]);
  box([6.19,-14.745,-0.14],[6.25,-14.1,2.25]);
  box([5.12,-14.745,2.19],[6.25,-14.09,2.26]);
}
material("pale-granite") {
  box([4.86,-14.83,2.24],[6.54,-14.01,2.49]);
  box([5.08,-14.83,-0.36],[6.31,-14.01,-0.11]);
  for (j = [0:5], x = [5.04,6.34]) {
    a = (j%2)*0.056;
    translate([x,-14.72,0.066+j*0.397]) cube([0.24+a,0.32,0.38],center = true);
  }
}
// Broken cap stones interrupt the silhouette of the long western wall.
for (pt = [[2,2.32],[6.89,2.34],[8.21,2.35],[16.44,2.47],[22.23,1.89],[26.44,2.45]])
  material("granite-rubble") translate([-7.46,-14.4+pt[0],pt[1]-0.12])
    rough_stone([0.74,0.84,0.25],floor(pt[0]*89),sunk = 0.15);

// Looking into the west doorway in commons-117846688, small and large
// stones run right through the jambs. Build this stretch in courses, with
// a narrow bevel at each joint. The wall face stays within 3 cm of the
// 0.62 m wall thickness. The irregular bedding and colour are estimates.
function joint(j,k,n) = k == 0 ? 0.96 : k == n ? 3.02 :
  0.96+2.06*(k+0.34*sin(141*k+77*j))/n;
module block(y0,y1,z0,z1,id) {
  v = rands(-1,1,12,id);
  x = -7.82+v[0]*0.015;
  // Short packing stones fit between the larger pale blocks.
  // Keep the chamfer smaller than the thinnest piece of rubble.
  seam = 0.006;
  w = min(0.045,(y1-y0)*0.22);
  h = min(0.042,(z1-z0)*0.24);
  face = [[y0,z0+h],[y0+w,z0],[y1-w,z0],[y1,z0+0.82*h],
          [y1,z1-h],[y1-0.8*w,z1],[y0+0.7*w,z1],[y0,z1-0.81*h]];
  // The joints dip and then rise along the jamb in commons-117846688.
  function bed(y,z) = z+0.029*sin(238*y+121*z)+0.014*sin(397*y-179*z);
  back = [for (p = face) [-7.2,p[0],p[1]]];
  rim = [for (p = face) [x+0.017,p[0],bed(p[0],p[1])]];
  front = [for (i = [0:7]) let(p = face[i])
    [x+0.006*v[i+1],p[0]+(p[0] < (y0+y1)/2 ? seam : -seam),bed(p[0],p[1])+(i < 4 ? seam : -seam)]];
  material(v[9] < -0.72 ? "pale-granite" : ROCK)
    polyhedron(points = concat(back,rim,front,[[x-0.004,(y0+y1)/2,bed((y0+y1)/2,(z0+z1)/2)]]),
      faces = concat([[7,6,5,4,3,2,1,0]],
        [for (i = [0:7]) let(n = (i+1)%8) each
          [[i,n,n+8],[i,n+8,i+8],[i+8,n+8,n+16],[i+8,n+16,i+16],[i+16,n+16,24]]]));
}
for (side = [-1,1]) scale([1,side,1]) {
  // A recessed core fills the joints. The passage is clear across both faces.
  course = side < 0 ? [-0.28,0.12,0.39,0.66,0.87,1.05,1.38,1.62,1.85,2.03,2.22] :
    [-0.28,0.09,0.35,0.59,0.89,1.08,1.34,1.58,1.81,2.09,2.29];
  material("granite") box([-7.736,0.99,-1.1],[-7.27,3.02,course[10]-0.07]);
  for (j = [0:9]) {
    count = 6+((j*3+side+2)%5);
    key = 107+side*29+j;
    for (k = [0:count-1]) {
      extra = j == 9 ? 0.044*sin(k*77+side*58) : 0;
      y0 = joint(key,k,count);
      y1 = joint(key,k+1,count);
      id = 20*key+k;
      if ((id%5 < 3 && j != 9) && course[j+1]-course[j] > 0.2) {
        split = course[j]+(0.47+0.08*sin(73*id))*(course[j+1]-course[j]);
        block(y0,y1,course[j],split,id);
        block(y0,y1,split,course[j+1],id+4000);
      } else block(y0,y1,course[j],course[j+1]+extra,id);
    }
  }
}
// A small remnant of the wall rises above the right jamb.
scale([1,-1,1]) {
  block(1.04,1.67,2.18,2.41,2);
  block(1.68,2.09,2.17,2.36,3);
  block(1.06,1.46,2.4,2.59,4);
}
for (y = [-2.65,2.61])
  material("granite-courses") translate([6.58,y,0.05]) cube([0.74,1.21,0.17],center = true);
