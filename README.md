# AA / AAA battery holder

Single-piece parametric OpenSCAD holder for 20 rechargeable AA and 20 rechargeable AAA batteries, stored upright in four stepped rows of ten. The two front rows hold AAA batteries and the two back rows hold AA batteries.

![Isometric view](renders/iso.png)
![With batteries](renders/iso_with_batteries.png)
![Side view](renders/side.png)

## Files

- `battery_holder.scad` — parametric design
- `battery_holder.stl` — the complete holder, ready to print
- `tools/build.sh` — regenerate the binary STL file

## Printer compatibility

Fits a build volume of 223 × 210 × 205 mm, which covers printers such as the Ultimaker 2+ and 2+ Connect, Prusa MK3S+, and Prusa Core One.

## Design

Overall size: **168.4 mm wide × 72.8 mm deep × 58.0 mm high**. With batteries inserted, the back batteries reach 81.7 mm. The holder prints as one piece.

| Row | Battery | Hole diameter | Tube depth | Floor height | Tube rim height | Top of battery |
|---|---|---|---|---|---|---|
| 1 (front) | AAA | 11.2 mm | 23.6 mm | 1.2 mm | 24.8 mm | 45.7 mm |
| 2 | AAA | 11.2 mm | 23.6 mm | 11.2 mm | 34.8 mm | 55.7 mm |
| 3 | AA | 15.2 mm | 26.8 mm | 21.2 mm | 48.0 mm | 71.7 mm |
| 4 (back) | AA | 15.2 mm | 26.8 mm | 31.2 mm | 58.0 mm | 81.7 mm |

Defaults:

- Batteries: NiMH AA 14.5 × 50.5 mm and AAA 10.5 × 44.5 mm. Holes are 0.7 mm wider than the batteries.
- Each tube holds 53% of the battery's length. AA batteries stick out 23.7 mm and AAA batteries stick out 20.9 mm, leaving plenty to grip.
- Each row is 10 mm higher than the one in front.
- Neighbouring tubes are fused, sharing 1.2 mm walls. This saves material and space. The tubes are in an aligned grid; set `stagger = true` to offset alternate rows.
- Base and raised tube floors are 1.2 mm thick. The raised tubes are open underneath to reduce plastic and print time. Their floors print as bridges.
- Every tube has a 5 mm hole through its floor to push a battery out from below, and a 0.4 mm chamfer at the entrance.
- Each tube has four vertical windows on the diagonals, between the fused joints. The windows have 45° pointed tops so they print without supports. Solid rings remain at the top, the bottom, and around each raised floor. Set `windows = false` for solid walls.
- Raised "AAA" and "AA" labels are on the front and back base strips.

## Parameters

All editable parameters are at the top of `battery_holder.scad`.

| Parameter | Default | Meaning |
|---|---|---|
| `aa_dia`, `aa_len` | 14.5, 50.5 | AA battery dimensions |
| `aaa_dia`, `aaa_len` | 10.5, 44.5 | AAA battery dimensions |
| `dia_clearance` | 0.7 | Extra hole diameter |
| `insertion_ratio` | 0.53 | Fraction of the battery length inside the tube |
| `cols`, `aaa_rows`, `aa_rows` | 10, 2, 2 | Number of batteries per row and number of rows |
| `row_step` | 10 | Height increase per row |
| `stagger` | false | Offset alternate rows within each battery type |
| `tube_gap` | 0 | Extra spacing between tubes |
| `trim_aaa_base` | true | Make the AAA base only as wide as its tubes |
| `margin`, `label_strip` | 1.6, 7 | Base borders |
| `wall` | 1.2 | Tube wall thickness, minimum 1.2 mm |
| `base_t`, `floor_t` | 1.2, 1.2 | Base and raised floor thickness |
| `poke_hole_d` | 5 | Push-out hole diameter; 0 removes the holes |
| `entry_chamfer` | 0.4 | Chamfer at the tube entrance |
| `labels`, `label_depth` | true, 0.6 | Raised labels |
| `windows` | true | Enable windows in the tube walls |
| `window_fraction` | 0.38 | Window width as a fraction of the tube's outer diameter |
| `top_ring`, `bottom_ring`, `floor_band` | 3.2, 3.0, 1.6 | Solid material left around the windows |
| `show_batteries` | false | Show batteries for preview only |

## Printing

Print base-down, as exported. Use PLA with no supports, 15% infill, and 2 perimeters. The model consists almost entirely of walls, so reducing infill does not change print time or filament use. The estimates below are from PrusaSlicer 2.9.2 using its bundled Prusa profiles and Prusament PLA.

| Printer and profile | Time | Filament |
|---|---|---|
| Prusa Core One, 0.20mm SPEED | 5 h 30 m | 70.9 g |
| Prusa MK3S+, 0.30mm DRAFT | 7 h 3 m | 68.1 g |

Both estimates fit within a roughly 12-hour print budget. Ultimaker printing time was not estimated.

## Regenerating

```sh
bash tools/build.sh

# Optional version without windows
openscad -o battery_holder_solid.stl -D windows=false battery_holder.scad
```
