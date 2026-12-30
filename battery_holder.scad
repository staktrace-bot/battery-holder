// Stadium-style battery holder: 20 AAA (front) + 20 AA (back), vertical tubes.
// PLA, prints flat on the base without supports. Units: mm.

/* [Batteries] */
aa_dia        = 14.5;   // NiMH AA diameter
aa_len        = 50.5;   // NiMH AA length
aaa_dia       = 10.5;   // NiMH AAA diameter
aaa_len       = 44.5;   // NiMH AAA length
dia_clearance = 0.7;    // added to the battery diameter
insertion_ratio = 0.53; // fraction of battery length held inside the tube (0.50-0.55)

/* [Layout] */
cols          = 10;     // batteries per row
aaa_rows      = 2;
aa_rows       = 2;
row_step      = 10;     // each row's floor is this much higher than the one in front
stagger       = false;  // offset alternate rows within each battery type
trim_aaa_base = true;   // trim unused base beside the narrower AAA tubes
tube_gap      = 0;      // extra spacing between tubes; 0 fuses neighbouring tubes
margin        = 1.6;    // base border
label_strip   = 7;      // strip in front of AAA and behind AA for labels

/* [Structure] */
wall          = 1.2;    // tube wall; do not go below 1.2 mm
base_t        = 1.2;    // base plate
floor_t       = 1.2;    // floor of raised tubes; underside is open below it
poke_hole_d   = 5;      // hole to push a battery out from below; 0 disables
entry_chamfer = 0.4;    // 45-degree chamfer at tube entries
labels        = true;
label_depth   = 0.6;

/* [Wall windows] */
windows        = true;  // pointed windows between the fused joints
window_fraction = 0.38; // window width as a fraction of outer tube diameter
top_ring       = 3.2;   // solid ring left below each tube rim
bottom_ring    = 3.0;   // solid height left above the underside
floor_band     = 1.6;   // solid band left around raised floors

/* [Output] */
show_batteries = false;

$fn = 48;
eps = 0.01;
assert(wall >= 1.2, "wall must be at least 1.2 mm");

nrows = aaa_rows + aa_rows;
function is_aa(i) = i >= aaa_rows;
function dia(i) = is_aa(i) ? aa_dia : aaa_dia;
function blen(i) = is_aa(i) ? aa_len : aaa_len;
function hole_d(i) = dia(i) + dia_clearance;
function outer_d(i) = hole_d(i) + 2*wall;
function pitch(i) = hole_d(i) + wall + tube_gap;

function floor_z(i) = base_t + i*row_step;
function depth(i) = blen(i) * insertion_ratio;
function rim_z(i) = floor_z(i) + depth(i);

front_strip = labels ? label_strip : margin;

function row_dy(i) = stagger ? pitch(i)*sqrt(3)/2 : pitch(i);
function local_i(i) = is_aa(i) ? i-aaa_rows : i;

aaa_depth = front_strip + outer_d(0) + (aaa_rows-1)*row_dy(0) + margin;
// Distance from the last AAA row to the first AA row keeps at least one wall
// thickness between their bores.
transition_dy = hole_d(0)/2 + wall + tube_gap + hole_d(aaa_rows)/2;

function row_y(i) = is_aa(i)
    ? row_y(aaa_rows-1) + transition_dy + local_i(i)*row_dy(i)
    : front_strip + outer_d(i)/2 + local_i(i)*row_dy(i);

total_w = 2*margin + (cols-1)*pitch(aaa_rows) + outer_d(aaa_rows)
          + (stagger ? pitch(aaa_rows)/2 : 0);
total_d = row_y(nrows-1) + outer_d(nrows-1)/2 + front_strip;

function col_x(i,c) =
    total_w/2 + (c-(cols-1)/2)*pitch(i)
    + (stagger ? ((local_i(i) % 2 == 1) ? 0.5 : -0.5)*pitch(i)/2 : 0);

module vertical_bore(i) {
    translate([0,0,floor_z(i)]) cylinder(d=hole_d(i), h=rim_z(i));
    if (i > 0)
        translate([0,0,-1]) cylinder(d=hole_d(i), h=floor_z(i)-floor_t+1);
    if (poke_hole_d > 0)
        translate([0,0,-1]) cylinder(d=poke_hole_d, h=floor_z(i)+1);
}

// Linear extrude maps 2D [width, height] to [tangent, vertical].
module slot_cut(i, angle, z0, z1) {
  w = outer_d(i) * window_fraction;
  if (z1 - z0 > w/2 + 4)
    rotate([0,0,angle])
      multmatrix([
        [0, 0, 1, 0],
        [1, 0, 0, 0],
        [0, 1, 0, 0],
        [0, 0, 0, 1]
      ])
        linear_extrude(height=outer_d(i)/2 + 1)
          polygon([
            [-w/2, z0],
            [ w/2, z0],
            [ w/2, z1-w/2],
            [ 0,   z1],
            [-w/2, z1-w/2]
          ]);
}

// Cut the entry chamfer from each tube before joining, so it cannot cut into
// the taller tubes behind it.
module tube_body(i) {
  difference() {
    cylinder(d=outer_d(i),h=rim_z(i));
    if (windows)
      for (angle=[45,135,225,315]) {
        slot_cut(i, angle, i == 0 ? bottom_ring : floor_z(i)+floor_band, rim_z(i)-top_ring);
        if (i > 0)
          slot_cut(i, angle, bottom_ring, floor_z(i)-floor_t-floor_band);
      }
    if (entry_chamfer > 0)
      translate([0,0,rim_z(i)-entry_chamfer])
        cylinder(d1=hole_d(i), d2=hole_d(i)+2*entry_chamfer+2, h=entry_chamfer+1);
  }
}

module connect(i,c,j,d) {
  hull() {
    translate([col_x(i,c), row_y(i), 0]) cylinder(d=wall, h=min(rim_z(i),rim_z(j))-8, $fn=12);
    translate([col_x(j,d), row_y(j), 0]) cylinder(d=wall, h=min(rim_z(i),rim_z(j))-8, $fn=12);
  }
}

key_x = [total_w*0.25, total_w*0.75];
// The AAA section is narrower than the AA section and is centred between its ends.
trim_aaa = trim_aaa_base ? (total_w - (2*margin + (cols-1)*pitch(0) + outer_d(0)
             + (stagger ? pitch(0)/2 : 0)))/2 : 0;

module holder() {
  difference() {
    union() {
      translate([trim_aaa,0,0]) cube([total_w-2*trim_aaa, aaa_depth+eps, base_t]);
      translate([0,aaa_depth,0]) cube([total_w, total_d-aaa_depth, base_t]);
      for (i=[0:nrows-1], c=[0:cols-1])
        translate([col_x(i,c),row_y(i),0]) tube_body(i);
      if (tube_gap > 0) {
        for (i=[0:nrows-1], c=[0:cols-2]) connect(i,c,i,c+1);
        for (i=[0:nrows-2], c=[0:cols-1]) connect(i,c,i+1,c);
      }
      if (labels) {
        translate([total_w/2, label_strip/2, base_t-eps])
          linear_extrude(label_depth+eps)
          text("AAA", size=5.5, font="Liberation Sans:style=Bold",
               halign="center", valign="center");
        translate([total_w/2, total_d-label_strip/2, base_t-eps])
          linear_extrude(label_depth+eps)
          text("AA", size=5.5, font="Liberation Sans:style=Bold",
               halign="center", valign="center");
      }
    }
    for (i=[0:nrows-1], c=[0:cols-1])
      translate([col_x(i,c),row_y(i),0]) vertical_bore(i);
  }
}

module batteries() {
  for (i=[0:nrows-1], c=[0:cols-1])
    translate([col_x(i,c),row_y(i),floor_z(i)])
      color(is_aa(i) ? "SeaGreen" : "Goldenrod") cylinder(d=dia(i),h=blen(i));
}

color("SteelBlue") holder();
if (show_batteries) batteries();

echo(str("Overall: ",total_w," x ",total_d," x ",rim_z(nrows-1)," mm"));
for (i=[0:nrows-1])
 echo(str("Row ",i+1," ",is_aa(i)?"AA":"AAA",": hole d=",hole_d(i),
          " depth=",depth(i)," protrusion=",blen(i)-depth(i)," floor z=",floor_z(i)," rim z=",rim_z(i)," battery top z=",floor_z(i)+blen(i)));
