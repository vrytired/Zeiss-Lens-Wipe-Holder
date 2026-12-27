# Parametric Zeiss Lens Wipe Holder

A fully parametric OpenSCAD reconstruction of a desktop dispenser/organizer for individually wrapped Zeiss lens wipes (`Zeiss_Wipes_Holder_Parametric.scad`), inspired by [Junior_Barnes's Zeiss Lens Wipe Holder on Thingiverse](https://www.thingiverse.com/thing:5236982). Features smooth rolling-ball fillets on all top, bottom, and rib edges, tangent two-arc U-shaped end cradles for easy wipe grabbing, and automatic bay/rib layout that scales cleanly with overall length.

![Isometric Render](images/render-isometric.png)

## Gallery

| Top-Down View (4 Bays / 3 Rib Pairs) | End Cradle & Rolling-Ball Fillets |
| :---: | :---: |
| ![Top View](images/render-top.png) | ![End Cradle View](images/render-end-cradle.png) |

### Parametric Length Scaling (`overall_length = 156`)

Increasing `overall_length` automatically divides the clear cavity span into the nearest whole number of equal bays matching `rib_spacing` (e.g., `156 mm` → 6 equal `25 mm` bays with 5 rib pairs):

![Extended 156 mm Variant](images/render-extended-156mm.png)

## Features

- **Exact rolling-ball fillets:** Continuous perimeter roundovers (`bottom_fillet`, `outer_top_fillet`, `inner_top_fillet`) and smooth rounded-crown internal ribs (`rib_top_radius`, `rib_edge_radius`).
- **Tangent two-arc U-cradle:** Smooth lower (`cradle_lower_radius`) and shoulder (`cradle_upper_radius`) transition arcs at both ends for effortless packet retrieval.
- **Automatic rib spacing:** Divides the interior cavity length into equal bays close to `rib_spacing`, placing ribs along interior bay boundaries (supports zero-rib short trays as well as extended multi-bay trays).
- **Customizer-ready & self-validating:** Includes OpenSCAD Customizer tabs (`Primary Dimensions`, `End-Wall Cradle`, `Internal Ribs`, `Quality`, `Preview`) plus built-in `assert()` geometric invariant checks to catch invalid parameter combinations immediately.
- **Manifold mesh output:** Built from lofted polyhedra and triangulated surface grids for clean STL export without non-planar face warnings.

## Getting Started

### Requirements

- [OpenSCAD](https://openscad.org/) (`2019.05` or newer; tested with OpenSCAD `2021.01`)

### Interactive Customization (GUI)

1. Open `Zeiss_Wipes_Holder_Parametric.scad` in OpenSCAD.
2. Enable **Window → Customizer** to adjust dimensions, cradle geometry, rib layout, or quality settings.
3. Press **F5** to preview, **F6** to render the final CGAL mesh, and **File → Export → Export as STL/3MF**.

### Command-Line Export

Export the default `106 × 62 × 53 mm` holder to STL:

```bash
openscad -o Zeiss_Wipes_Holder.stl Zeiss_Wipes_Holder_Parametric.scad
```

Export a custom-length variant (for example, `156 mm` long with `25 mm` target rib spacing):

```bash
openscad -D "overall_length=156" -o Zeiss_Wipes_Holder_156mm.stl Zeiss_Wipes_Holder_Parametric.scad
```

## Parameters

All dimensions are in **millimetres** (`X` = length, `Y` = width, `Z` = height; centered on X/Y with `Z = 0` on the bottom face).

### Primary Dimensions

| Parameter | Default | Range | Description |
| :--- | :---: | :---: | :--- |
| `overall_length` | `106` | `60–400` | Outer X length; automatically adds/removes ribs |
| `overall_width` | `62` | `40–120` | Outer Y width |
| `overall_height` | `53` | `30–90` | Top height of long walls and end shoulders |
| `base_thickness` | `3` | `1.5–8` | Floor thickness |
| `wall_thickness` | `3` | `1.5–8` | Perimeter wall thickness |
| `corner_radius` | `4` | `0–12` | Outer vertical corner radius (`0` for sharp corners) |
| `bottom_fillet` | `1` | `0.5–4` | Outer bottom-edge roundover |
| `outer_top_fillet` | `2` | `0.5–5` | Outer top-edge roundover (`inner_top_fillet = wall_thickness - outer_top_fillet`) |

### End-Wall Cradle

| Parameter | Default | Range | Description |
| :--- | :---: | :---: | :--- |
| `cradle_bottom_z` | `30` | `10–50` | Lowest Z point of the U-cut at each end wall |
| `cradle_lower_radius` | `15` | `5–30` | Central U-arc radius |
| `cradle_upper_radius` | `10` | `5–20` | Shoulder transition arc radius |
| `end_dip_half_width` | `27` | `15–29` | Requested Y half-span; clipped to straight end wall |

### Internal Ribs

| Parameter | Default | Range | Description |
| :--- | :---: | :---: | :--- |
| `rib_spacing` | `25` | `10–45` | Target bay pitch (equalised across cavity length) |
| `rib_thickness` | `2` | `1–5` | Rib wall thickness |
| `rib_protrusion` | `12` | `4–20` | Rib reach inward from the long-wall inner face |
| `rib_top_radius` | `10` | `3–20` | Curved top crown profile radius |

### Preview & Quality

- `preview_mode`: `"all"` (full assembly), `"outer"` (shell + end cradles), `"end"` (end cradles only), or `"ribs"` (internal ribs only).
- `force_cgal_preview`: Set `true` only if your OpenCSG preview shows visual artefacts.
- `verbose_echo`: Set `true` to print derived dimensions and bay counts to the OpenSCAD console.
- `$fn` (`64`), `end_y_segments` (`144`), and the per-feature segment controls tune curve smoothness vs. render time.

## Printing Recommendations

- **Material:** PLA, PETG, or ASA/ABS
- **Orientation:** Flat on the bottom face (`Z = 0`) — no supports required
- **Layer height:** `0.16–0.20 mm` (for smooth top/cradle fillets)
- **Perimeters / Infill:** `3` perimeters (ensures solid `3 mm` walls with default `wall_thickness = 3`), `15–20%` infill

## Acknowledgments

- Design inspired by [Junior_Barnes's project on Thingiverse](https://www.thingiverse.com/thing:5236982).

## License

Released under the [BSD Zero Clause License](LICENSE.md).
