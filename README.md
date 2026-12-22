# Name snowflake

![AI-generated illustration: white snowflake ornaments hanging on a Christmas tree](images/cover_ai_generated.jpg)

*Cover image: AI-generated illustration (Google Gemini), not a photo of a real print.*

A flat, printable snowflake ornament grown from a name. Type a name, a date or any word:
it is hashed into a seed, and the seed decides every arm tip, branch, twig, plate and centre.
The same name always gives the same snowflake, and different names give different ones.

![Twelve snowflakes, one per name](images/gallery.png)

- Prints flat in a few minutes, without supports.
- Six-fold symmetric, with a hanging loop, about 80 mm across by default.
- Chamfered edges all round, so it feels smooth and catches the light.
- Works for any text, including spaces, accents and numbers. Upper and lower case count
  (`anna` and `Anna` are different snowflakes).
- Optional: a rounded name tag below the snowflake, with the name engraved or raised.
- Optional: the name engraved into the centre (only on snowflakes with a solid centre plate),
  or a 2D outline (SVG or DXF) for laser or vinyl cutting.

![A snowflake in 3D](images/snowflake_3d.png)

With `name_tag=true` (left to right: engraved, raised, a long name, a short name):

![Snowflakes with name tags](images/name_tag.png)

## Make your own

1. Open `snowflake.scad` in [OpenSCAD](https://openscad.org) (2021.01 or newer).
2. Open the Customizer (*Window → Customizer*), type a name into **name**, and press F6 to render.
3. Export as STL or 3MF (F7) and print.

From the command line:

```sh
openscad -D 'name="Anna"' -o anna.stl snowflake.scad
openscad -D 'name="Anna"' -D 'dimension="2d"' -o anna.svg snowflake.scad
```

The seed is printed in the console (`Snowflake for "Anna": seed …`). To try numbers instead of
names, set `seed_override` to anything above 0.

To browse random snowflakes, set `random_seed=true` and render a few times. Each render picks a
new one and prints `Random snowflake: seed 522448. To keep it, set seed_override=522448`.
If you like one, copy that number into `seed_override` before exporting, because the export
renders again and would pick another one.

## Settings

| Setting | Default | What it does |
|---|---|---|
| `name` | `Snowflake` | The text the snowflake is grown from |
| `seed_override` | 0 | Use this number instead of the name (0 = use the name) |
| `random_seed` | false | Pick a random snowflake on every render; the console shows its seed, put it into `seed_override` to keep it |
| `diameter` | 80 | Tip-to-tip size in mm, without the loop |
| `thickness` | 3 | Height of the print in mm |
| `arm_width` | 3.2 | Width of the main arms at the centre |
| `min_width` | 1.6 | Narrowest line anywhere (keep it at 3-4 nozzle widths) |
| `min_segment` | 1.5 | Smallest feature: lines that would stick out less than this past the line they grow from are left out (with anything on them), diamond tips bulge at least this much, and hexagon holes smaller than this are filled |
| `chamfer_top` | 0.5 | 45° chamfer along every top edge, holes included (0 = sharp) |
| `chamfer_bottom` | 0.2 | Small bottom chamfer: thin lines still grip the bed, and it hides elephant's foot |
| `hanger` | `loop` | `loop` at one tip, `hole` through one tip, or `none` |
| `engrave_name` | false | Engrave the name into the centre plate, if there is one |
| `name_tag` | false | Add a rounded tag with the name below the snowflake, opposite the loop |
| `tag_text` | (name) | Text on the tag, if it should differ from the name |
| `tag_text_style` | `engraved` | `engraved` into the tag, or `raised` 0.6 mm (pause for a colour change) |
| `tag_text_size`, `tag_max_width` | 7, 70 | Letter size; long names shrink to fit the maximum tag width |
| `dimension` | `3d` | `2d` for a flat outline to export as SVG or DXF |

## How a name becomes a snowflake

1. **Hash.** Each character code is mixed into a running number
   (`h = (h·48271 + c·7919 + 1) mod (2³¹−1)`), plus two final rounds. All steps stay below
   2⁵³, so OpenSCAD computes it exactly and every computer gets the same seed.
2. **Random numbers.** The seed starts OpenSCAD's `rands()`, which gives a fixed list of numbers
   for that seed.
3. **Choices.** Those numbers pick the centre (plate, ring, star or hub with ring), 2-4 side
   branches per side with their lengths and pattern, the arm tip (plain, diamond, hexagon,
   fork), the branch tips, twigs, an optional plate on each arm and an optional outer ring.
4. **Symmetry.** One half arm is drawn, mirrored, and repeated six times. Branches leave the
   arm at 60°, like real snowflakes, and are kept short enough never to cross the neighbouring
   arm's branches or stick out past the tips.

## Transparent renders

`images/transparent/` has the twelve gallery snowflakes as tilted 3D renders on a transparent
background (PNG with alpha), ready to place on your own background.

## Files

| File | What it is |
|---|---|
| `snowflake.scad` | The design. All settings are at the top. |
| `models/` | The default snowflake as STL and 3MF. |
| `models/names/` | Ready-made STLs for one name per letter, Anna to Zoe (same snowflakes as typing those names). |
| `tools/check_names.py` | Renders many names (or random seeds with `--random 50`) and checks each snowflake prints as one piece. |
| `tools/stl_check.py` | Volume, bounding box and body count of an ASCII STL. |

## License

[Creative Commons Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/).
You may share and adapt this design, including commercially, as long as you give
appropriate credit (**"Name snowflake" by AlessioM**, with a link to this repository), link to
the license and say whether you made changes. See [LICENSE](LICENSE).
