# Espresso Cup Holder

A two-piece printed stand that holds a glass espresso cup under the spouts of a
Rancilio Silvia Pro X. It clips onto the cup tray, locks with a twist, and
needs no screws, glue, or supports.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/hero-dark.png">
  <img src="docs/img/hero-light.png" alt="The assembled cup holder with a glass cup in the cradle" width="640">
</picture>

The build guide with an interactive 3D view of each step is at
[beetlebug.org/projects/espresso-cup-holder](https://beetlebug.org/projects/espresso-cup-holder/).
The parameter guide is at
[beetlebug.org/espresso-cup-holder](https://beetlebug.org/espresso-cup-holder/) and in
`docs/parameter_guide.pdf`.

## How it works

A short glass espresso cup sits far below the spouts on the Silvia Pro X. The
espresso splashes, and the cup slides around on the tray. This stand lifts the
cup so the rim is 8 mm below the spouts.

- The **legs piece** spans the cup tray and clips over its sides.
- The **cup piece** is a cradle on a pedestal. A twist lock joins the two
  pieces: drop the pedestal in, turn it 40°, and it clicks.
- A fin on the back of the cup piece touches the front panel of the machine.
  Slide the stand back until the fin stops, and the cup is centered under the
  spouts.

Every size is a named value in `silvia_cup_holder.scad`, so you can fit the
stand to a different cup or machine. `docs/parameter_guide.pdf` explains each
value.

## Files

| Path | What it is |
|---|---|
| `silvia_cup_holder.scad` | The design. Set `part` to `legs`, `cup`, `core`, `fit_legs`, or `fit_cup` to export one piece. |
| `silvia_pro_x.scad` | A simple model of the machine, for the previews |
| `preview.scad`, `animate.scad` | The assembly preview and its animation |
| `make_3mf.py` | Makes `stl/silvia_cup_holder_cup.3mf` from the cup and core STL files |
| `stl/` | The print files |
| `freecad/` | The same design as a FreeCAD document, and the script that makes it |
| `docs/` | The parameter guide, its web page in `docs/site/`, and the images |
| `docs/guide/` | The generator of the parameter guide |

## What you need

| Part | Qty | Notes |
|---|---|---|
| Legs piece, `stl/silvia_cup_holder_legs.stl` | 1 | 266 × 58 × 13 mm |
| Cup piece, `stl/silvia_cup_holder_cup.3mf` | 1 | Slice the 3MF in Cura |
| Fit-test pair, `stl/silvia_cup_holder_fit_legs.stl` and `stl/silvia_cup_holder_fit_cup.stl` | 1 | Optional. Hub and pedestal only, about 20 minutes. |
| PLA or PETG filament | | PETG handles hot drips better |
| Glass espresso cup | 1 | 60 mm base, 53 mm tall, side handle |

The printer bed must be at least 270 mm long, or print the legs piece on a
diagonal. Use calipers to measure your cup and tray.

## Print settings

| Setting | Value |
|---|---|
| Material | PETG or PLA |
| Layer height | 0.2 mm (suggested) |
| Supports | None. Every overhang is 35° or less. |
| Legs piece | Upside down, top face on the bed. The STL is already turned. |
| Cup piece | Upright. Open the 3MF, so the core prints as open infill. |
| Walls | Cup piece: 1 wall line, set in the 3MF |

## Build it

### 1. Print the fit test (optional)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/step1-dark.png">
  <img src="docs/img/step1-light.png" alt="The fit-test pedestal above the fit-test hub" width="420">
</picture>

1. Print `stl/silvia_cup_holder_fit_legs.stl` and `stl/silvia_cup_holder_fit_cup.stl`.
2. Put the small pedestal into the hub with the two lugs over the two notches.
3. Turn it 40° clockwise until it clicks.
4. If the click is too stiff or too weak, see [Fit it to your machine](#fit-it-to-your-machine). Change one value and print again.

### 2. Print the two pieces

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/step2-dark.png">
  <img src="docs/img/step2-light.png" alt="The legs piece and the cup piece" width="420">
</picture>

1. Slice `stl/silvia_cup_holder_legs.stl` as it is. It is already upside down, with the top face on the bed.
2. Open `stl/silvia_cup_holder_cup.3mf` in Cura. It loads the cup piece with a core modifier.
3. Use your normal infill. The core prints as open infill with no walls, so drips drain through.
4. Print both pieces with no supports.

Slice the cup piece from the 3MF. A bare STL prints a solid floor, and water
collects in the cradle.

### 3. Drop the cup piece into the hub

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/step3-dark.png">
  <img src="docs/img/step3-light.png" alt="The cup piece above the hub of the legs piece" width="420">
</picture>

1. Hold the cup piece above the round hub at the center of the legs piece.
2. Line up the two lugs on the pedestal with the two notches in the hub.
3. Lower the pedestal into the hub. The cone on the pedestal seats in the hub.

The lock has two lugs, so the legs piece can go on either way round.

### 4. Turn to lock

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/step4-dark.png">
  <img src="docs/img/step4-light.png" alt="The cup piece in the hub, turned to lock" width="420">
</picture>

1. Turn the cup piece 40° clockwise, seen from above.
2. Stop when you hear the click. Two spring arms in the hub drop into grooves on the pedestal.
3. The fin now points straight back, 90° to the bar.

To take it apart, turn the cup piece counterclockwise and lift it out.

### 5. Clip the stand onto the cup tray

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/step5-dark.png">
  <img src="docs/img/step5-light.png" alt="The stand above the cup tray of the machine" width="420">
</picture>

1. Set the grid of the drip tray to the 100 mm position.
2. Hold the stand over the cup tray with the fin toward the machine.
3. Push the legs down over the left and right sides of the tray. The small bumps inside the legs clip under the tray edge.

### 6. Slide it back to the panel

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/step6-dark.png">
  <img src="docs/img/step6-light.png" alt="The stand on the tray, in front of the machine panel" width="420">
</picture>

1. Slide the stand toward the machine.
2. Stop when the pad on the end of the fin touches the lower front panel.
3. The cup cradle is now centered under the spouts.

### 7. Set the cup and pull a shot

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/img/step7-dark.png">
  <img src="docs/img/step7-light.png" alt="The glass cup in the cradle under the spouts" width="420">
</picture>

1. Put the glass cup into the cradle with the handle over the low side.
2. Lock in the portafilter. It clears the rim by about 8 mm.
3. Pull a shot.

To clean the tray, lift the cup out and slide the stand forward. The stand
comes off with the tray.

## Fit it to your machine

Open `silvia_cup_holder.scad` in OpenSCAD and use the Customizer. Change one
value at a time, then print the fit-test pair to check it.

| Problem | Change |
|---|---|
| The stand slides on the tray | Raise `grip_interference` by 0.2 |
| The legs are too hard to put on | Lower `grip_interference` by 0.2 |
| The click is too stiff | Set `preload` to 0.1, or `arm_t` to 1.4 |
| The click is too weak | Set `click_depth` to 0.7 |
| The cup is not under the spouts | Change `panel_dist`. A larger value moves the cup forward. |
| The portafilter hits the cup | Raise `spout_gap`, or set `spout_height` to your grid setting |

To make the print files again, export each part from `silvia_cup_holder.scad`
into `stl/`, then run `python3 make_3mf.py` from the top folder.

## Make the parameter guide again

The guide reads the parameters and their comments from `silvia_cup_holder.scad`,
and its text from this README. Its figures are line-art renders of meshes that
OpenSCAD exports. After a change to the design, run:

```sh
npm install      # once
npm run guide
```

It writes `docs/parameter_guide.pdf`, the web page in `docs/site/`, and the
figures in `docs/img/guide/`. It needs OpenSCAD and Chromium. Set `OPENSCAD` or
`CHROMIUM` if they are not on the `PATH`. Commit the output. A push to `main`
publishes `docs/site/` with the figures and the print files to GitHub Pages.

## License

The code is MIT. The designs and documents are CC BY 4.0. See
[LICENSE.md](LICENSE.md).
