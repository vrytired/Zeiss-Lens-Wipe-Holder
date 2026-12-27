// Zeiss Wipes Holder - parametric reconstruction of Zeiss_Wipes_Holder.stl
// Datum: X/Y centred on the footprint, Z = 0 on the bottom face, Z up.
// Units: millimetres.

/* [Primary Dimensions] */
overall_length = 106;        // [60:1:400] outer X size; extra length adds ribs automatically
overall_width = 62;          // [40:1:120] outer Y size
overall_height = 53;         // [30:1:90] top of long walls / end-wall shoulders
base_thickness = 3;          // [1.5:0.5:8]
wall_thickness = 3;          // [1.5:0.25:8]
corner_radius = 4;           // [0:0.5:12] outer vertical corner radius
bottom_fillet = 1;           // [0.5:0.25:4] outer bottom-edge roundover
outer_top_fillet = 2;        // [0.5:0.25:5] outer top-edge roundover (long walls/corners)
// inner_top_fillet is derived as wall_thickness - outer_top_fillet.

/* [End-Wall Cradle] */
cradle_bottom_z = 30;        // [10:0.5:50] lowest point of U cut at each end wall
cradle_lower_radius = 15;    // [5:0.5:30] central U arc radius
cradle_upper_radius = 10;    // [5:0.5:20] shoulder transition arc radius
end_dip_half_width = 27;     // [15:0.5:29] requested Y half-span; clipped to straight end wall

/* [Internal Ribs] */
rib_spacing = 25;            // [10:1:45] target pitch; actual pitch is equalised across the cavity
rib_thickness = 2;           // [1:0.25:5]
rib_protrusion = 12;         // [4:0.5:20] reach from long-wall inner face into cavity
rib_top_radius = 10;         // [3:0.5:20] curved top profile arc radius
// rib_edge_radius and rib_tip_radius are derived from rib_thickness.

/* [Quality] */
$fn = 64;                    // [24:8:128]
bottom_fillet_segments = 16; // [4:2:32]
outer_top_segments = 48;     // [8:4:64]
inner_top_segments = 32;     // [8:4:48]
end_x_inner_segments = 16;   // [4:2:32]
end_x_outer_segments = 32;   // [6:2:48]
end_y_segments = 144;        // [48:12:360] Y segments across the curved cradle span
rib_tip_y_segments = 8;      // [2:1:12]
rib_body_y_segments = 32;    // [8:2:48]
rib_x_segments = 16;         // [4:2:24]

/* [Preview] */
preview_mode = "all";        // [all, outer, end, ribs]
force_cgal_preview = false;  // set true only if OpenCSG preview has artefacts
verbose_echo = false;        // print derived dimensions to console

/* [Hidden] */
// Derived relationships:
// - inner_top_fillet = wall_thickness - outer_top_fillet keeps the two top
//   roundovers meeting in a sharp crest line.
// - rib_edge_radius = rib_thickness / 2 gives the full-round rib crown, and
//   rib_tip_radius = rib_edge_radius keeps the rounded plan tip consistent.
// - The rib root ends on the long-wall crest line so it is fully swallowed by the
//   wall's inner lip before its top surface could emerge above the wall.
outer_half_x = overall_length / 2;
outer_half_y = overall_width / 2;
inner_top_fillet = wall_thickness - outer_top_fillet;
rib_edge_radius = rib_thickness / 2;
rib_tip_radius = rib_edge_radius;
inner_half_x = outer_half_x - wall_thickness;
inner_half_y = outer_half_y - wall_thickness;

cradle_upper_center_z = overall_height - cradle_upper_radius;
cradle_lower_center_z = cradle_bottom_z + cradle_lower_radius;
cradle_center_dz = cradle_upper_center_z - cradle_lower_center_z;
cradle_center_dist = cradle_lower_radius + cradle_upper_radius;
// Tangent external circles: centre separation = sum of the two radii.
cradle_y_sq = cradle_center_dist * cradle_center_dist
              - cradle_center_dz * cradle_center_dz;
cradle_upper_center_y = sqrt(max(0, cradle_y_sq));

rib_tip_y = inner_half_y - rib_protrusion;
rib_tip_center_y = rib_tip_y + rib_tip_radius;
rib_arc_center_y = rib_tip_y + rib_top_radius;
rib_arc_center_z = overall_height - rib_top_radius;
rib_tube_center_radius = rib_top_radius - rib_edge_radius;
rib_attach_y = inner_half_y + inner_top_fillet;

// Automatic equal rib layout: divide the clear span between the inner end-wall
// faces into the nearest whole number of equal bays to the target pitch. A rib
// sits on every interior bay line, so the wall-to-rib gap also equals the pitch.
// At overall_length = 106: 4 bays x 25 mm -> ribs at x = -25, 0, +25 (original).
rib_bay_count = max(1, round(2 * inner_half_x / rib_spacing));
rib_pitch = 2 * inner_half_x / rib_bay_count;
rib_count = rib_bay_count - 1;

eps = 0.01;                  // small CSG overshoot to avoid coplanar faces
end_wall_join_overlap = 0.1; // Y/Z overlap into flat shell and base
rib_base_overlap = 0.1;      // Z overlap into base floor
rib_tip_overlap = 0.02;      // trim exact tangent tip to prevent zero-width edge
removal_margin = 2;          // extra cut depth/height outside outer walls
min_fillet_corner_r = 0.001; // positive floor when corner_radius < edge fillet

// Keep the cradle cutout/polyhedron inside the straight end-wall span.
end_grid_half_y = min(
    end_dip_half_width,
    outer_half_y - max(corner_radius, outer_top_fillet)
);

if (verbose_echo) {
    echo("Outer half sizes:", outer_half_x, outer_half_y);
    echo("Cavity half sizes:", inner_half_x, inner_half_y);
    echo("Cradle upper-arc centre y:", cradle_upper_center_y);
    echo("Cradle lower/upper centre z:", cradle_lower_center_z, cradle_upper_center_z);
    echo("Rib tip y / tip-centre y / arc-centre y,z:",
         rib_tip_y, rib_tip_center_y, rib_arc_center_y, rib_arc_center_z);
    echo("Rib bays / actual equal pitch / rib count per long wall:",
         rib_bay_count, rib_pitch, rib_count);
}

// ---------------------------------------------------------------------------
// Input & geometric invariant validation
// ---------------------------------------------------------------------------
assert(overall_length > 0 && overall_width > 0 && overall_height > 0,
       "Overall dimensions must be positive");
assert(wall_thickness > 0 && corner_radius >= 0 &&
       bottom_fillet > 0 && outer_top_fillet > 0,
       "Wall thickness and edge fillets must be positive (corner_radius >= 0)");
assert(inner_half_x > 0 && inner_half_y > 0,
       "wall_thickness must leave a positive interior cavity");
assert(outer_half_x > corner_radius && outer_half_y > corner_radius,
       "corner_radius must fit within half the outer length and width");
assert(inner_top_fillet > 0 && rib_edge_radius > 0,
       "Derived inner_top_fillet and rib_edge_radius must be positive");
assert(base_thickness > 0 && overall_height > base_thickness + inner_top_fillet,
       "Base and cavity heights must be positive and ordered");
assert(overall_height > bottom_fillet + outer_top_fillet,
       "overall_height must exceed the sum of bottom and top outer fillets");
assert(end_wall_join_overlap > 0 && end_wall_join_overlap < base_thickness &&
       rib_base_overlap > 0 && rib_base_overlap < base_thickness,
       "Join overlaps must be positive and smaller than base_thickness");
assert(cradle_bottom_z > base_thickness && cradle_bottom_z < overall_height,
       "Cradle bottom must be above the base and below the top");
assert(cradle_lower_radius > 0 && cradle_upper_radius > 0,
       "Cradle arc radii must be positive");
assert(cradle_upper_radius >= max(inner_top_fillet, outer_top_fillet),
       "cradle_upper_radius must be >= top fillets to prevent inverted shoulders");
assert(cradle_lower_center_z < overall_height && cradle_upper_center_z > base_thickness,
       "Cradle arc centres must fit within the holder height");
assert(cradle_lower_center_z > cradle_upper_center_z &&
       cradle_y_sq > 0 && cradle_upper_center_y > 0,
       "Cradle tangent arcs must be nondegenerate and fit within the height");
assert(end_grid_half_y > end_wall_join_overlap &&
       cradle_upper_center_y <= end_grid_half_y - end_wall_join_overlap,
       "Cradle shoulders must fit inside the straight end-wall width with join overlap");
assert(rib_spacing > 0 && rib_protrusion > rib_tip_radius &&
       rib_tip_overlap > 0 && rib_tip_overlap < rib_tip_radius,
       "Rib spacing, protrusion, and tip overlap must be valid");
assert(rib_tip_y > 0,
       "rib_protrusion is too large for overall_width: opposing ribs would collide");
assert(rib_tube_center_radius >= 0 &&
       rib_arc_center_y < inner_half_y && rib_arc_center_y > rib_tip_center_y,
       "Rib top arc centre must lie between tip centre and inner wall face");
assert(rib_pitch > rib_thickness,
       "overall_length is too short for the rib count: ribs would overlap");

// ---------------------------------------------------------------------------
// Geometry & mesh helpers
// ---------------------------------------------------------------------------
function circle_fillet_inset(r, dz) =
    r - sqrt(max(0, r * r - dz * dz));

function gi_top(i, j, nx) = i * nx + j;
function gi_bot(i, j, nx, ntop) = ntop + i * nx + j;

// Rounded-rectangle 2D ring ordered counter-clockwise in XY.
// When corner_segs == 0, emits 4 sharp corners; otherwise emits 4*(corner_segs + 1) points.
function rrect_ring_3d(hx, hy, r, z, corner_segs) =
    (corner_segs == 0)
        ? [[ hx,  hy, z], [-hx,  hy, z], [-hx, -hy, z], [ hx, -hy, z]]
        : let (
            cx = [hx - r, -(hx - r), -(hx - r), hx - r],
            cy = [hy - r,   hy - r,  -(hy - r), -(hy - r)],
            a0 = [0, 90, 180, 270]
        )
        [for (c = [0 : 3])
            for (s = [0 : corner_segs])
                let (ang = a0[c] + 90 * s / corner_segs)
                    [cx[c] + r * cos(ang), cy[c] + r * sin(ang), z]];

// Closed polyhedron lofted through a list of identically sized CCW XY rings sorted by +Z.
module loft_rings_polyhedron(rings, convexity = 6) {
    nr = len(rings);
    m = len(rings[0]);
    points = [for (k = [0 : nr - 1]) for (j = [0 : m - 1]) rings[k][j]];

    bottom_cap = [[for (j = [0 : m - 1]) j]];
    top_base = (nr - 1) * m;
    top_cap = [[for (j = [m - 1 : -1 : 0]) top_base + j]];

    side_faces = [
        for (k = [0 : nr - 2])
            let (b0 = k * m, b1 = (k + 1) * m)
            for (j = [0 : m - 1])
                let (jn = (j + 1) % m)
                each [
                    [b0 + j, b1 + j, b1 + jn],
                    [b0 + j, b1 + jn, b0 + jn]
                ]
    ];

    polyhedron(
        points = points,
        faces = concat(bottom_cap, side_faces, top_cap),
        convexity = convexity
    );
}

// Closed triangulated polyhedron bounded by matching ny x nx top and bottom vertex grids.
module extruded_grid_solid(top_grid, bot_grid, convexity = 8) {
    ny = len(top_grid);
    nx = len(top_grid[0]);
    ntop = nx * ny;

    points = concat(
        [for (i = [0 : ny - 1]) for (j = [0 : nx - 1]) top_grid[i][j]],
        [for (i = [0 : ny - 1]) for (j = [0 : nx - 1]) bot_grid[i][j]]
    );

    top_faces = [for (i = [0 : ny - 2]) for (j = [0 : nx - 2]) each [
        [gi_top(i, j, nx), gi_top(i + 1, j, nx), gi_top(i + 1, j + 1, nx)],
        [gi_top(i, j, nx), gi_top(i + 1, j + 1, nx), gi_top(i, j + 1, nx)]
    ]];
    bottom_faces = [for (i = [0 : ny - 2]) for (j = [0 : nx - 2]) each [
        [gi_bot(i, j, nx, ntop), gi_bot(i, j + 1, nx, ntop), gi_bot(i + 1, j + 1, nx, ntop)],
        [gi_bot(i, j, nx, ntop), gi_bot(i + 1, j + 1, nx, ntop), gi_bot(i + 1, j, nx, ntop)]
    ]];
    side_0 = [for (i = [0 : ny - 2]) each [
        [gi_top(i, 0, nx), gi_bot(i, 0, nx, ntop), gi_bot(i + 1, 0, nx, ntop)],
        [gi_top(i, 0, nx), gi_bot(i + 1, 0, nx, ntop), gi_top(i + 1, 0, nx)]
    ]];
    side_1 = [for (i = [0 : ny - 2]) each [
        [gi_top(i, nx - 1, nx), gi_top(i + 1, nx - 1, nx), gi_bot(i + 1, nx - 1, nx, ntop)],
        [gi_top(i, nx - 1, nx), gi_bot(i + 1, nx - 1, nx, ntop), gi_bot(i, nx - 1, nx, ntop)]
    ]];
    cap_0 = [for (j = [0 : nx - 2]) each [
        [gi_top(0, j, nx), gi_top(0, j + 1, nx), gi_bot(0, j + 1, nx, ntop)],
        [gi_top(0, j, nx), gi_bot(0, j + 1, nx, ntop), gi_bot(0, j, nx, ntop)]
    ]];
    cap_1 = [for (j = [0 : nx - 2]) each [
        [gi_top(ny - 1, j, nx), gi_bot(ny - 1, j, nx, ntop), gi_bot(ny - 1, j + 1, nx, ntop)],
        [gi_top(ny - 1, j, nx), gi_bot(ny - 1, j + 1, nx, ntop), gi_top(ny - 1, j + 1, nx)]
    ]];

    polyhedron(
        points = points,
        faces = concat(top_faces, bottom_faces, side_0, side_1, cap_0, cap_1),
        convexity = convexity
    );
}

// ---------------------------------------------------------------------------
// Outer body and cavity cutter (single lofted polyhedron each)
// ---------------------------------------------------------------------------
module outer_solid(hx = outer_half_x, hy = outer_half_y, h = overall_height,
                   cr = corner_radius, bf = bottom_fillet, tf = outer_top_fillet) {
    c_segs = (cr == 0) ? 0 : max(1, ceil($fn / 4));
    bot_rings = [
        for (i = [0 : bottom_fillet_segments])
            let (
                z = bf * i / bottom_fillet_segments,
                d = circle_fillet_inset(bf, bf - z),
                r_eff = (cr == 0) ? 0 : max(min_fillet_corner_r, cr - d)
            )
            rrect_ring_3d(hx - d, hy - d, r_eff, z, c_segs)
    ];
    top_rings = [
        for (i = [0 : outer_top_segments])
            let (
                z = (h - tf) + tf * i / outer_top_segments,
                d = circle_fillet_inset(tf, z - (h - tf)),
                r_eff = (cr == 0) ? 0 : max(min_fillet_corner_r, cr - d)
            )
            rrect_ring_3d(hx - d, hy - d, r_eff, z, c_segs)
    ];
    loft_rings_polyhedron(concat(bot_rings, top_rings), convexity = 4);
}

module cavity_tool(hx = inner_half_x, hy = inner_half_y, z_bot = base_thickness,
                   h = overall_height, lip_r = inner_top_fillet) {
    flare_rings = [
        for (i = [0 : inner_top_segments])
            let (
                z = (h - lip_r) + lip_r * i / inner_top_segments,
                d = circle_fillet_inset(lip_r, z - (h - lip_r))
            )
            rrect_ring_3d(hx + d, hy + d, 0, z, 0)
    ];
    rings = concat(
        [rrect_ring_3d(hx, hy, 0, z_bot, 0)],
        flare_rings,
        [rrect_ring_3d(hx + lip_r, hy + lip_r, 0, h + eps, 0)]
    );
    loft_rings_polyhedron(rings, convexity = 4);
}

module flat_shell() {
    difference() {
        outer_solid();
        cavity_tool();
    }
}

// ---------------------------------------------------------------------------
// End-wall cradle: exact rolling-ball top fillets over the two-arc U
// ---------------------------------------------------------------------------
function end_x_values() =
    concat(
        [for (i = [0 : end_x_inner_segments])
            inner_half_x + inner_top_fillet * i / end_x_inner_segments],
        [for (i = [1 : end_x_outer_segments])
            inner_half_x + inner_top_fillet
            + outer_top_fillet * i / end_x_outer_segments]
    );

// Dense Y sampling across the curved cradle; single planar span on each flat shoulder.
function end_y_values() =
    concat(
        [-end_grid_half_y],
        [for (i = [0 : end_y_segments])
            -cradle_upper_center_y + 2 * cradle_upper_center_y * i / end_y_segments],
        [end_grid_half_y]
    );

// Top elevation of the +X end wall after inner and outer rolling top fillets.
function end_top_z(x, y) =
    let (
        crest_x = inner_half_x + inner_top_fillet,
        r = (x <= crest_x) ? inner_top_fillet : outer_top_fillet,
        q = sqrt(max(0, r * r - (x - crest_x) * (x - crest_x))),
        ya = abs(y)
    )
    (ya >= cradle_upper_center_y)
        ? (overall_height - r + q)
        : let (
            r_lo = cradle_lower_radius + r - q,
            r_up = cradle_upper_radius - r + q,
            y_join = cradle_upper_center_y * r_lo
                     / (cradle_lower_radius + cradle_upper_radius),
            dz_up = ya - cradle_upper_center_y
        )
        (ya <= y_join)
            ? (cradle_lower_center_z - sqrt(max(0, r_lo * r_lo - ya * ya)))
            : (cradle_upper_center_z + sqrt(max(0, r_up * r_up - dz_up * dz_up)));

// One dipped end wall on the +X side; mirror for the -X side.
module end_wall_dip() {
    xs = end_x_values();
    ys = end_y_values();
    zbot = base_thickness - end_wall_join_overlap;

    top_grid = [for (y = ys) [for (x = xs) [x, y, end_top_z(x, y)]]];
    bot_grid = [for (y = ys) [for (x = xs) [x, y, zbot]]];
    extruded_grid_solid(top_grid, bot_grid, convexity = 8);
}

module end_wall_removals() {
    cut_half_y = end_grid_half_y - end_wall_join_overlap;
    depth = wall_thickness + removal_margin;
    height = overall_height - base_thickness + removal_margin;
    for (sx = [-1, 1]) {
        x0 = (sx > 0) ? inner_half_x : -inner_half_x - depth;
        translate([x0, -cut_half_y, base_thickness])
            cube([depth, 2 * cut_half_y, height]);
    }
}

// ---------------------------------------------------------------------------
// Internal ribs: plan rounded tip, curved crown, rolling-ball edge roundover
// ---------------------------------------------------------------------------
function rib_y_values() =
    concat(
        [for (i = [0 : rib_tip_y_segments])
            (rib_tip_y + rib_tip_overlap)
            + (rib_tip_center_y - (rib_tip_y + rib_tip_overlap))
              * i / rib_tip_y_segments],
        [for (i = [1 : rib_body_y_segments])
            rib_tip_center_y + (rib_attach_y - rib_tip_center_y)
                               * i / rib_body_y_segments]
    );

function rib_halfwidth(y) =
    (y < rib_tip_center_y)
        ? sqrt(max(0, rib_tip_radius * rib_tip_radius
                      - (y - rib_tip_center_y) * (y - rib_tip_center_y)))
        : rib_thickness / 2;

// Exact rounded crown: tube of radius rib_edge_radius around the inset ridge curve.
function rib_top_z(x, y) =
    let (
        q = sqrt(max(0, rib_edge_radius * rib_edge_radius - x * x)),
        dz = y - rib_arc_center_y
    )
    (y <= rib_arc_center_y)
        ? (rib_arc_center_z
           + sqrt(max(0, (rib_tube_center_radius + q) * (rib_tube_center_radius + q)
                         - dz * dz)))
        : (overall_height - rib_edge_radius + q);

// One rib on the +Y wall, centred at local x = 0.
module rib_half() {
    ys = rib_y_values();
    nx = rib_x_segments + 1;
    zbot = base_thickness - rib_base_overlap;

    top_grid = [
        for (y = ys)
            let (w = rib_halfwidth(y))
            [for (j = [0 : nx - 1])
                let (x = -w + 2 * w * j / rib_x_segments)
                    [x, y, rib_top_z(x, y)]]
    ];
    bot_grid = [
        for (y = ys)
            let (w = rib_halfwidth(y))
            [for (j = [0 : nx - 1])
                let (x = -w + 2 * w * j / rib_x_segments)
                    [x, y, zbot]]
    ];
    extruded_grid_solid(top_grid, bot_grid, convexity = 8);
}

module all_ribs() {
    if (rib_count > 0) {
        // Interior bay lines only: k = 1 .. rib_count
        for (k = [1 : 1 : rib_count]) {
            x = -inner_half_x + k * rib_pitch;
            translate([x, 0, 0]) rib_half();
            mirror([0, 1, 0]) translate([x, 0, 0]) rib_half();
        }
    }
}

// ---------------------------------------------------------------------------
// Assembly
// ---------------------------------------------------------------------------
module outer_and_cradle() {
    union() {
        // Pre-render the cut shell so OpenCSG F5 preview displays the subtracted
        // lofted polyhedra reliably without forcing CGAL on the ribs/end-wall union.
        render(convexity = 8) difference() {
            flat_shell();
            end_wall_removals();
        }
        end_wall_dip();
        mirror([1, 0, 0]) end_wall_dip();
    }
}

module zeiss_wipes_holder() {
    union() {
        outer_and_cradle();
        all_ribs();
    }
}

if (preview_mode == "outer") {
    outer_and_cradle();
} else if (preview_mode == "end") {
    end_wall_dip();
    mirror([1, 0, 0]) end_wall_dip();
} else if (preview_mode == "ribs") {
    all_ribs();
} else if (force_cgal_preview) {
    render(convexity = 10) zeiss_wipes_holder();
} else {
    zeiss_wipes_holder();
}
