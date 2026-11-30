/**
 * Technical 3D-Printing & Parametric OpenSCAD Blog Guides + 52-Term Engineering Glossary Data.
 *
 * Synchronized with `docs/blogs/*.md` and compiled into `build/site/data/guides.json`
 * and standalone SEO pages `build/site/guides/<slug>.html` by `scripts/build_pages.py`.
 */

export const GUIDE_TRACKS = [
  {
    id: "starter",
    label: "Track 1: Absolute Starter Essentials",
    badge: "Starter",
    description:
      "Start here if you are brand-new to 3D printing: learn how FDM nozzles build objects layer-by-layer on Z = 0, how .SCAD / .STL / .3MF files work, and how to print overhangs without supports.",
  },
  {
    id: "structural",
    label: "Track 2: Structural Mechanics & Multi-Mode Lightweighting",
    badge: "Intermediate",
    description:
      "Why solid plastic bricks warp and waste filament: master Gibson–Ashby cellular solids, continuous perimeter wall loops, 5-mode 45°-vaulted cores (honeycomb, isogrid, ortho_rib, diamond_truss, radial_web), and real-world tolerances.",
  },
  {
    id: "mechanisms",
    label: "Track 3: Compliant Mechanisms, Multi-Color .3MF & Optical CAD",
    badge: "Advanced",
    description:
      "Engineer snap-fit split-fork axles, tangential J-loop click pawls, captive 45° dovetail sliders, zero-bleed 1-color-per-.3MF Bambu Studio AMS packs, 3D ambigrams, and planetary gear trains.",
  },
];

export const GLOSSARY_CATEGORIES = [
  { id: "all", label: "All Terms" },
  { id: "fdm_slicing", label: "FDM & Slicing" },
  { id: "geometry_overhangs", label: "Geometry & Overhangs" },
  { id: "structural_mechanics", label: "Structural Lightweighting" },
  { id: "mechanisms_hardware", label: "Mechanisms & Hardware Fit" },
];

export const GLOSSARY_TERMS = [
  // --- 1. FDM & Slicing Fundamentals ---
  {
    id: "fdm",
    term: "FDM (Fused Deposition Modeling)",
    aliases: ["FDM", "FFF"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "Additive manufacturing process that melts thermoplastic filament and extrudes it layer-by-layer onto a build plate.",
    eli5: "Think of an automated hot-glue gun mounted on robot rails that draws your object on a warm plate one thin flat pancake layer at a time from the bottom up.",
    technical_explanation:
      "Also called FFF (Fused Filament Fabrication). A 1.75 mm filament strand is fed into a 200–250 °C hotend and extruded through a 0.40 mm nozzle in horizontal Z-slices (typically 0.20 mm thick), fusing each new bead onto the layer below.",
    scad_primitive: "FDM_NOZZLE_D = 0.40; FDM_LAYER_H = 0.20;",
    example_models: ["st01_combadge_mag_cable_clip", "st31_earl_grey_hot_tea_coaster"],
  },
  {
    id: "build_plate_z0",
    term: "Build Plate Datum (Z = 0 Plane)",
    aliases: ["Z = 0", "Z=0", "min_z", "build plate"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "The flat heated print bed surface at z = 0.00 mm where Layer 1 must rest firmly.",
    eli5: "The flat heated kitchen griddle (at height zero) where the very first layer of plastic has to stick down flat so your print does not wobble or tip over.",
    technical_explanation:
      "Every printable part must rest flat on the Z = 0 plane (|min_z| <= 0.05 mm) with downward-facing bed contact area bed_area_mm2 >= 15.0 mm² so Layer 1 adheres to the textured PEI sheet without detaching mid-print.",
    scad_primitive: "min_z == 0.00 mm",
    example_models: ["golden_snitch", "er01_lcars_wall_header_tile"],
  },
  {
    id: "nozzle_diameter",
    term: "Nozzle Diameter (0.40 mm Standard)",
    aliases: ["0.4 mm nozzle", "0.40 mm nozzle", "FDM_NOZZLE_D"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "The orifice diameter of the printer's extrusion tip (0.40 mm default on Bambu Lab printers).",
    eli5: "The size of the tiny metal tip (0.40 mm—about 4 sheets of paper thick) that squeezes out melted plastic, just like the tip on a cake-frosting piping bag.",
    technical_explanation:
      "Determines the minimum resolvable XY wall thickness. Structural walls should be integer multiples of the 0.40 mm nozzle width: 1.20 mm (3 wall loops) for light walls and 1.60 mm (4 wall loops) for structural load-bearing ribs.",
    scad_primitive: "FDM_NOZZLE_D = 0.40; FDM_MIN_WALL_STRUCTURAL = 1.60;",
    example_models: ["st04_padd_desk_organizer", "er23_chief_engineer_6key_cherry_mx_macro_console"],
  },
  {
    id: "layer_height",
    term: "Layer Height (0.20 mm Standard)",
    aliases: ["layer height", "0.20 mm layer", "FDM_LAYER_H"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "The vertical Z thickness of each horizontal slice deposited by the printer (0.20 mm standard).",
    eli5: "How thick each horizontal pancake slice of plastic is (0.20 mm—meaning it takes 5 stacked layers to build 1 millimeter upward).",
    technical_explanation:
      "Controls vertical Z resolution and overhang step-out. At 0.20 mm layer height and a 45° slope, each layer steps outward by 0.20 mm, overlapping exactly 50% of the previous 0.40 mm perimeter bead.",
    scad_primitive: "FDM_LAYER_H = 0.20;",
    example_models: ["er05_hex_isolator_acoustic_wall_tile", "ambigram"],
  },
  {
    id: "perimeter_wall_loops",
    term: "Perimeter Wall Loops (Shell Perimeters)",
    aliases: ["perimeter", "wall loops", "perimeters", "shell loops"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "Continuous closed outlines traced by the nozzle around every outer boundary and internal hole on a layer.",
    eli5: "The solid outer racetrack outlines the nozzle draws around every edge and hole before filling the middle—these continuous loops give a 3D print almost all of its strength.",
    technical_explanation:
      "In FDM printing, continuous perimeter wall loops carry the vast majority of tensile, compressive, and flexural loads. Carving 3D honeycomb or isogrid cells into a CAD model forces the slicer to generate continuous 4-loop (1.60 mm) vertical rib walls inside the part.",
    scad_primitive: "FDM_MIN_WALL_LIGHT = 1.20; FDM_MIN_WALL_STRUCTURAL = 1.60;",
    example_models: ["er01_lcars_wall_header_tile", "gt01_binoculars_eyeglass_pen_dock"],
  },
  {
    id: "infill",
    term: "Slicer Infill (Gyroid vs. Rectilinear)",
    aliases: ["infill", "gyroid", "rectilinear infill"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "Sparse internal grid generated by the slicer inside enclosed solid volumes (typically 10–15%).",
    eli5: "The criss-cross waffle grid printed inside solid blocks so you do not waste a whole spool of plastic—though carving real 3D honeycomb rooms into the model is even stronger!",
    technical_explanation:
      "Generic rectilinear slicer infill has weak single-point crossovers and places plastic near the neutral bending axis. Modeling explicit 45°-vaulted structural cores (fdm_structural_core_cutter) replaces weak sparse infill with continuous multi-loop perimeter ribs.",
    scad_primitive: "fdm_structural_core_cutter(...)",
    example_models: ["er02_msd_starship_cutaway_plaque", "rf01_pocket_brick_handheld_fidget_pad"],
  },
  {
    id: "arachne",
    term: "Arachne Variable-Width Wall Generator",
    aliases: ["Arachne", "variable wall width"],
    category: "fdm_slicing",
    level: "Intermediate",
    short_def: "Bambu Studio / PrusaSlicer engine that dynamically varies extrusion width (0.25–0.65 mm) to resolve fine text and thin tapered ribs.",
    eli5: "A smart slicer brain that squeezes the plastic line thinner or wider on the fly (like pressing harder or softer on a paintbrush) so tiny letters and sharp corners never disappear.",
    technical_explanation:
      "Classic slicers drop features narrower than 2 nozzle widths. Arachne adjusts flow rate continuously along tapered calligraphic ambigram strokes, gear teeth, and 0.7 mm embossed LCARS telemetry text.",
    scad_primitive: 'text("47104 // EPS-01", size = 6.2)',
    example_models: ["ambigram", "er01_lcars_wall_header_tile", "kinetic_sign"],
  },
  {
    id: "elephants_foot",
    term: "Elephant's Foot & First-Layer Chamfer",
    aliases: ["elephant's foot", "FDM_ELEPHANT_CHAMFER", "first-layer squish"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "Outward bulge of Layer 1 caused by pressing molten plastic against the heated build plate.",
    eli5: "The first layer of hot plastic gets squished extra hard onto the bed so it sticks, making the bottom edge flare out slightly like an elephant's foot—so we shave a tiny 45° bevel to cancel it out.",
    technical_explanation:
      "Without compensation, Layer 1 squish narrows bottom bores and widens outer edges by ~0.15 mm. Adding a 0.45–0.50 mm 45° bottom chamfer (fdm_chamfer_cylinder or '+' cross chamfer on er_cherry_mx_keycap) prevents first-layer pinch.",
    scad_primitive: "fdm_chamfer_cylinder(h, d); FDM_ELEPHANT_CHAMFER = 0.50;",
    example_models: ["er23_chief_engineer_6key_cherry_mx_macro_console", "rf01_pocket_brick_handheld_fidget_pad"],
  },
  {
    id: "stl_format",
    term: ".STL (Stereolithography Mesh Format)",
    aliases: [".STL", "STL", "binary STL"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "Universal 3D printing file format encoding an object's surface as an unstructured list of 3D triangles.",
    eli5: "A digital 3D blueprint made entirely out of thousands of tiny connected triangles—it tells the printer the exact shape, but carries zero color information.",
    technical_explanation:
      "A binary STL has an 80-byte header, a 4-byte uint32 triangle count, and 50 bytes per triangle (normal vector + 3 vertices + 2-byte attribute). Carries geometry only (no filament color metadata).",
    scad_primitive: "--export-format=binstl",
    example_models: ["ambigram", "golden_snitch"],
  },
  {
    id: "threemf_format",
    term: ".3MF (3D Manufacturing Format) & 1-Color Purity",
    aliases: [".3MF", "3MF", "basematerials", "normalize_single_color_3mf"],
    category: "fdm_slicing",
    level: "Intermediate",
    short_def: "Modern ZIP+XML mesh container format supporting units, object names, and multi-color AMS material assignments.",
    eli5: "The modern upgraded 3D print file (like a smart ZIP folder) that remembers both the 3D triangle shape AND which filament color goes on every part.",
    technical_explanation:
      "OpenSCAD's raw .3MF exporter leaks #9DCB51 green into <basematerials> when uncolored cutters subtract from colored solids. Our pipeline normalizes every .3MF via normalize_single_color_3mf() so each file has strictly 1 <base> color and 0 per-triangle overrides.",
    scad_primitive: "st_color(TOKEN); normalize_single_color_3mf()",
    example_models: ["st07_universal_translator_pen_dock", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "ams_prime_tower",
    term: "AMS (Automatic Material System) & Prime Tower",
    aliases: ["AMS", "Prime Tower", "multi-color"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "Bambu Lab's automated multi-spool filament switcher and the disposable purge tower used to stabilize nozzle pressure after color swaps.",
    eli5: "A robot spool-changer that swaps up to 4 filament colors into one nozzle, plus a small scrap block (Prime Tower) on the corner of the bed where the nozzle wipes its tip after each color change.",
    technical_explanation:
      "Designing models in horizontal Z-tiers (e.g. dark hull base at z = 0..6.4 mm, colored accents at z = 6.2..9.2 mm) confines AMS filament swaps to the top few millimeters, cutting print time and purge waste by up to 80%.",
    scad_primitive: "st_color(ST_LCARS_GOLD)",
    example_models: ["na01_india_bengal_tiger_tricolor_face", "er01_lcars_wall_header_tile"],
  },
  {
    id: "pla_silk_petg",
    term: "PLA, Silk PLA & PETG Thermoplastics",
    aliases: ["PLA", "Silk PLA", "PETG", "filament"],
    category: "fdm_slicing",
    level: "Starter",
    short_def: "The three primary desktop FDM filaments: PLA for stiffness and detail, Silk PLA for metallic luster, and PETG for toughness and heat resistance.",
    eli5: "The Big Three printer plastics: PLA is stiff and super easy to print; Silk PLA looks like shiny metal treasure; PETG is bendy and tough enough for spring clips and hot coffee mugs.",
    technical_explanation:
      "PLA (density 1.24 g/cm³, E ≈ 2.8 GPa) prints crisply with minimal warping. Silk PLA adds elastomeric modifiers for metallic sheen (print outer walls at 50–60 mm/s). PETG offers higher fracture strain for compliant clips and hot drink coasters.",
    scad_primitive: "BAMBU_FILAMENT_SUGGESTIONS",
    example_models: ["golden_snitch", "st33_klingon_bathleth_bag_clip", "st31_earl_grey_hot_tea_coaster"],
  },

  // --- 2. Geometry, Topology & Overhang Physics ---
  {
    id: "watertight_manifold",
    term: "Watertight 2-Manifold Mesh",
    aliases: ["2-manifold", "watertight", "is_watertight", "non-manifold"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "A closed 3D surface mesh with zero holes (open_edges == 0) and zero self-intersecting or knife-edge seams (non_manifold_edges == 0).",
    eli5: "If you filled your 3D mesh with water, zero drops could leak out—every triangle edge connects cleanly to a neighbor with no missing faces or inside-out walls.",
    technical_explanation:
      "In a valid 2-manifold triangle mesh, every undirected edge is shared by exactly 2 triangles with opposite half-edge directions ((a,b) once and (b,a) once), enclosing a positive signed volume via the divergence theorem.",
    scad_primitive: "eps = 0.02; analyze_mesh()",
    example_models: ["ambigram", "kinetic_sign", "golden_snitch"],
  },
  {
    id: "connected_shell",
    term: "Connected Component Shell (shells == 1)",
    aliases: ["shells", "shells == 1", "connected shell"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "A single continuous 3D solid where every vertex is reachable from every other vertex along triangle edges.",
    eli5: "Every piece of the print touches on the build plate as one single connected island so nothing floats in mid-air.",
    technical_explanation:
      "Computed via Union-Find (disjoint-set) over mesh vertices. Every printable export must have shells == 1 so no detached islands float in mid-air. Multi-part gadgets join Part A and Part B on Z = 0 via st_breakaway_sprue.",
    scad_primitive: "st_breakaway_sprue(p1, p2, w = 2.2, h = 1.0);",
    example_models: ["gt01_binoculars_eyeglass_pen_dock", "rf01_pocket_brick_handheld_fidget_pad"],
  },
  {
    id: "overhang_45_rule",
    term: "45° Overhang Law & Surface Normal (nz)",
    aliases: ["45° overhang", "overhang", "steep_overhang_mm2", "nz"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "Design rule keeping downward-facing slopes within 45–50° of vertical so each layer rests on at least 50% of the layer below.",
    eli5: "Like building a staircase out of LEGO bricks without glue: each new brick can step outward halfway (45°) over the brick below it, but if you step out into empty air, it falls down!",
    technical_explanation:
      "A triangle with unit outward normal (nx, ny, nz) at z > 0.60 mm is flagged as a steep overhang if nz < -sin(90° - overhang_deg) = -0.6428 (for 50°). Keeping steep_overhang_mm2 < 25 mm² eliminates external supports.",
    scad_primitive: "h_cone = 1.23 * r_in; // 50.9° slope -> nz = -0.631",
    example_models: ["golden_snitch", "er08_warp_core_led_column_tower"],
  },
  {
    id: "bridging",
    term: "Linear Bridging vs. Curved Mid-Air Overhangs",
    aliases: ["bridging", "bridge", "straight-bridged"],
    category: "geometry_overhangs",
    level: "Intermediate",
    short_def: "Pulling a straight strand of molten plastic under tension between two solid pillars across a short horizontal gap (< 10–15 mm).",
    eli5: "A 3D printer can pull a tight straight string of plastic between two pillars like a clothesline, but if you try to curve that string in mid-air, it pulls tight into a shortcut and droops.",
    technical_explanation:
      "Nozzles can bridge straight lines cleanly because tension holds the strand taut between anchor walls. Never use a circular cylinder undercut in mid-air—curved mid-air perimeters pull inward into a chord that blocks screw slots.",
    scad_primitive: "er_keyhole_thru(...)",
    example_models: ["er01_lcars_wall_header_tile", "er02_msd_starship_cutaway_plaque"],
  },
  {
    id: "conical_vault_roof",
    term: "45° Conical & Pyramidal Vault Roof",
    aliases: ["45° vault", "conical roof", "pyramidal vault", "vaulted"],
    category: "geometry_overhangs",
    level: "Intermediate",
    short_def: "Self-supporting tapered ceiling (cone, pyramid, or gable) placed over internal pockets so they close without supports.",
    eli5: "Instead of a flat ceiling inside a hollow cave (which sags in mid-air), we put a pointy 45° wizard-hat cone or pyramid roof on top so each layer leans safely on the layer below.",
    technical_explanation:
      "Used on underside magnet pockets (st_mag_pocket_bottom), Cherry MX stem mortises (er_cherry_mx_keycap), secret chambers (golden_snitch), and every cell in fdm_structural_core_cutter (r2 = 0.0 point apex).",
    scad_primitive: "st_mag_pocket_bottom(8.28, 3.2); _fdm_vaulted_cell_3d()",
    example_models: ["st01_combadge_mag_cable_clip", "golden_snitch"],
  },
  {
    id: "teardrop_bore",
    term: "NopSCADlib 45° Teardrop Horizontal Bore",
    aliases: ["teardrop", "fdm_teardrop_2d", "fdm_teardrop_bore_y"],
    category: "geometry_overhangs",
    level: "Intermediate",
    short_def: "Horizontal hole profile topped with a 45° tangent gable peak so the crown prints true-to-diameter without sagging.",
    eli5: "A sideways round tunnel shaped like an upside-down water drop with a pointy 45° tent roof on top so the ceiling of the hole never sags onto your axle pin.",
    technical_explanation:
      "Circular horizontal bores sag at the top 90° tangent crown. fdm_teardrop_2d(d, truncate = true) uses BOSL2 teardrop2d(ang = 45, cap_h = 0.575 * d) to replace the steep crown with self-supporting 45° flanks.",
    scad_primitive: "fdm_teardrop_2d(d); fdm_teardrop_bore_y(len, d);",
    example_models: ["golden_snitch", "st45_phoenix_warp_toothpaste_squeezer"],
  },
  {
    id: "boolean_epsilon",
    term: "Boolean Cutter Overlap Epsilon (eps = 0.02 mm)",
    aliases: ["eps", "z-fighting", "coplanar"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "Small 0.02 mm extension added to subtracted cutters so they penetrate cleanly past target faces instead of sharing coplanar surfaces.",
    eli5: "When punching a hole through a block in 3D software, we make the hole-punch stick out by a hair (0.02 mm) so the computer never leaves behind a paper-thin ghost skin.",
    technical_explanation:
      "In CSG difference(), if a hole starts at z = 0.00 inside a plate starting at z = 0.00, floating-point rounding can leave a zero-thickness membrane. Translating cutters by -eps and adding 2*eps to height guarantees clean manifold cuts.",
    scad_primitive: "eps = 0.02; down(eps) cylinder(h = depth + eps * 2, ...);",
    example_models: ["st01_combadge_mag_cable_clip", "er01_lcars_wall_header_tile"],
  },
  {
    id: "csg_operations",
    term: "CSG (Constructive Solid Geometry: Union, Difference, Intersection, Hull)",
    aliases: ["CSG", "union()", "difference()", "intersection()", "hull()"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "Boolean set algebra combining simple primitives (cylinders, polygons, spheres) into complex 3D mechanical parts.",
    eli5: "Building complex 3D toys out of simple shapes using four magic rules: glue together (union), scoop out a hole (difference), keep only the overlap (intersection), or shrink-wrap (hull).",
    technical_explanation:
      "Combining 2D profiles with union(), difference(), and offset() before a single linear_extrude() and joining convex prism+pyramid cells with hull() keeps OpenSCAD Manifold compilation under 1 second per model.",
    scad_primitive: "union() / difference() / intersection() / hull()",
    example_models: ["ambigram", "kinetic_sign"],
  },

  // --- 3. Structural Mechanics & Multi-Mode Lightweighting ---
  {
    id: "gibson_ashby_cellular",
    term: "Gibson–Ashby Cellular Solid Mechanics",
    aliases: ["Gibson-Ashby", "cellular solids", "specific stiffness"],
    category: "structural_mechanics",
    level: "Intermediate",
    short_def: "Materials-science framework relating the relative density (ρ*/ρs) and cell topology of lattices to their elastic modulus and buckling strength.",
    eli5: "The science of why bee honeycombs and bird bones are super stiff yet feather-light: vertical cell walls carry weight straight down like columns instead of bending.",
    technical_explanation:
      "Stretch-dominated 2D/3D lattices (like triangular isogrids and continuous vertical honeycomb prism ribs loaded axially along Z) scale stiffness linearly with relative density (E* / Es ∝ ρ* / ρs), outperforming bending-dominated sparse slicer infill.",
    scad_primitive: "fdm_structural_core_cutter(..., mode = core_pattern)",
    example_models: ["er01_lcars_wall_header_tile", "er02_msd_starship_cutaway_plaque"],
  },
  {
    id: "sandwich_beam_rigidity",
    term: "Sandwich Panel & Flexural Rigidity (EI = E·b(H³ - hc³)/12)",
    aliases: ["flexural rigidity", "moment of inertia", "sandwich panel", "neutral axis"],
    category: "structural_mechanics",
    level: "Intermediate",
    short_def: "Structural principle that bending stiffness scales with the cube of thickness (H³) and is concentrated in outer skins and vertical shear webs.",
    eli5: "Like a cardboard shipping box or a skateboard deck: the flat top and bottom skins plus the vertical ribs in between do 90% of the work stopping it from bending, so the middle can be hollow!",
    technical_explanation:
      "Removing 25–45% of core plastic from the lower/neutral zone while keeping a >= 1.2 mm solid top deck, a >= 3.0 mm outer perimeter rim, and 1.6 mm vertical ribs retains > 88% of flexural stiffness while eliminating first-layer thermal warp curl.",
    scad_primitive: "fdm_structural_core_cutter(w, d, h, mode, cell_size, rib_t, rim_w)",
    example_models: ["er07_nostromo_expanse_bulkhead_rib_tile", "gt18_scoop_container_ps5_game_disc_rack"],
  },
  {
    id: "core_mode_honeycomb",
    term: 'Honeycomb Core Mode (core_pattern = "honeycomb")',
    aliases: ["honeycomb", '"honeycomb"', "hexagonal core"],
    category: "structural_mechanics",
    level: "Starter",
    short_def: "Staggered hexagonal cell lattice ($fn = 6) with 51° 6-sided pyramidal vault roofs for isotropic planar stiffness.",
    eli5: "A 6-sided bee-honeycomb grid carved into the base—equally strong in every flat direction, perfect for desk trays, coasters, and wall tiles.",
    technical_explanation:
      "Hexagonal honeycomb partitions a 2D plane with the minimum perimeter per unit area, providing equal in-plane stiffness along X and Y (Ex = Ey) and high vertical compressive strength under trays, tiles, and desk organizers.",
    scad_primitive: 'core_pattern = "honeycomb";',
    example_models: ["st01_combadge_mag_cable_clip", "er01_lcars_wall_header_tile", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "core_mode_isogrid",
    term: 'Aerospace Isogrid Truss Mode (core_pattern = "isogrid")',
    aliases: ["isogrid", '"isogrid"', "triangular truss"],
    category: "structural_mechanics",
    level: "Intermediate",
    short_def: "Equilateral triangular truss ($fn = 3, column-alternating ±90°) forming continuous 0° / +60° / -60° ribs with 51° tetrahedral vault roofs.",
    eli5: "A grid of 3-sided triangles used inside NASA rockets—because triangles cannot squish into a different shape without stretching their sides, it refuses to twist or buckle under heavy headphones or brackets.",
    technical_explanation:
      "Developed by NASA (CR-124075) for rocket stages. Because a triangle cannot deform without stretching its sides, an isogrid provides the highest buckling and torsional stiffness for wall brackets, headphone hangers, bollards, and plaques.",
    scad_primitive: 'core_pattern = "isogrid";',
    example_models: ["er02_msd_starship_cutaway_plaque", "er34_starfleet_heavy_headset_vr_wall_bollard", "ambigram"],
  },
  {
    id: "core_mode_ortho_rib",
    term: 'Orthogonal Box-Girder Mode (core_pattern = "ortho_rib")',
    aliases: ["ortho_rib", '"ortho_rib"', "box-girder", "I-beam core"],
    category: "structural_mechanics",
    level: "Intermediate",
    short_def: "Axis-aligned square box-girder pockets ($fn = 4 rotated 45°) separated by continuous 0° / 90° I-beam webs and 51° hipped pyramid roofs.",
    eli5: "A crisscross grid of straight 90° box-beams running lengthwise and crosswise—like floor joists in a house—ideal for long sliding tracks and rulers.",
    technical_explanation:
      "Aligns continuous vertical shear webs directly with the X and Y principal bending axes (Ixx, Iyy). Optimal for linear sliders, caliper gauges, door status signs, 4-slider EQ consoles, and card dispensers.",
    scad_primitive: 'core_pattern = "ortho_rib";',
    example_models: ["st15_scotty_caliper_gauge", "st25_bridge_status_door_slider", "er27_transporter_pad_4slider_eq_console"],
  },
  {
    id: "core_mode_diamond_truss",
    term: '45° Diamond Shear-Truss Mode (core_pattern = "diamond_truss")',
    aliases: ["diamond_truss", '"diamond_truss"', "rhombic truss"],
    category: "structural_mechanics",
    level: "Intermediate",
    short_def: "Diagonal ±45° rhombic shear-web lattice ($fn = 4 on a checkerboard diagonal grid) with 51° diamond pyramid roofs.",
    eli5: "A 45° diagonal X-brace lattice—like the crisscrossed steel beams on a bridge or crane tower—that stops angled phone stands and button pads from twisting.",
    technical_explanation:
      "Places continuous X-bracing webs along the ±45° principal shear planes (τxy), maximizing torsional rigidity and button-press impact damping in cantilevered MagSafe stands, Cherry MX macro pads, and handheld game consoles.",
    scad_primitive: 'core_pattern = "diamond_truss";',
    example_models: ["st02_tricorder_magsafe_stand", "gt01_binoculars_eyeglass_pen_dock", "rf01_pocket_brick_handheld_fidget_pad"],
  },
  {
    id: "core_mode_radial_web",
    term: 'Polar Radial-Web Mode (core_pattern = "radial_web")',
    aliases: ["radial_web", '"radial_web"', "polar web"],
    category: "structural_mechanics",
    level: "Intermediate",
    short_def: "Concentric rings and radial spokes (6–16 spokes) of 51°-vaulted cells arranged around a solid central bearing/axle hub.",
    eli5: "A spiderweb of concentric rings and wheel spokes radiating out from a solid center hub—built for round coasters, spinning carousels, and domes.",
    technical_explanation:
      "Matches the polar stress tensor (radial σr and hoop σθ) of circular coasters, rotary tool/spice/pill carousels, domes, round pods, gyro tops, and pedestal bases while keeping the central axle foundation solid.",
    scad_primitive: 'core_pattern = "radial_web";',
    example_models: ["st31_earl_grey_hot_tea_coaster", "st12_warp_core_screwdriver_carousel", "golden_snitch"],
  },
  {
    id: "whole_cell_placement",
    term: "Whole-Cell Analytic Lattice Placement (_fdm_cell_allowed)",
    aliases: ["whole-cell", "_fdm_cell_allowed", "safe zones"],
    category: "structural_mechanics",
    level: "Advanced",
    short_def: "Analytical bounds-checking algorithm that places only 100% complete, unclipped 3D lattice cells inside verified solid zones.",
    eli5: "Only stamping 100% complete honeycomb rooms that fit safely inside the base—never slicing rooms in half at the border where they would leave tiny fragile slivers.",
    technical_explanation:
      "Avoids 3D CSG intersection() clipping, which slices perimeter cells into tiny 0.2 mm slivers and slows OpenSCAD by 10x. Tests 13 compass-rose points on each cell against verified safe zones and hardware keep-outs in O(1) arithmetic.",
    scad_primitive: "_fdm_cell_allowed(cx, cy, r_bound, ...)",
    example_models: ["ambigram", "er01_lcars_wall_header_tile"],
  },

  // --- 4. Mechanical Assembly, Compliant Mechanisms & Hardware Fit ---
  {
    id: "polyhole_compensation",
    term: "Nophead Circumscribed Polyhole Compensation (r_poly)",
    aliases: ["polyhole", "r_poly", "st_poly_r", "fdm_poly_cylinder"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Formula r_poly(d, n) = (d/2) / cos(180°/n) that circumscribes polygonal holes around the true circle so internal bores never print undersized.",
    eli5: "Computer circles are actually polygons (like an octagon) whose flat sides lean inward and shrink holes—so this formula nudges the corners outward just enough that a real round peg fits on try #1.",
    technical_explanation:
      "OpenSCAD's default cylinder() inscribes polygons inside radius r, shrinking flat chord midpoints by cos(180°/n). Using r_poly(d, n) ensures metric screws, 1.75 mm filament hinge pins, and magnets fit true-to-gauge.",
    scad_primitive: "r_poly(d, n); fdm_poly_cylinder(h, d);",
    example_models: ["golden_snitch", "st01_combadge_mag_cable_clip"],
  },
  {
    id: "calibrated_clearances",
    term: "Calibrated Per-Side Fit Clearances ($slop = 0.15 mm)",
    aliases: ["clearance", "$slop", "press fit", "slip fit", "FDM_CLEARANCE_SNUG"],
    category: "mechanisms_hardware",
    level: "Starter",
    short_def: "Intentional radial air gap between mating 3D-printed parts: 0.12 mm press fit, 0.20 mm snug tenon, 0.25 mm sliding fit, 0.38 mm hinge gap.",
    eli5: "Two 3D-printed parts cannot be the exact same size or they will jam—we leave a tiny breathing-room gap (0.12 mm for a tight press, 0.25 mm for a spinning wheel).",
    technical_explanation:
      "Accounts for extrusion bead width tolerances and surface roughness on a 0.40 mm nozzle. Diametral clearance is 2× the per-side radial clearance.",
    scad_primitive: "FDM_CLEARANCE_PRESS = 0.12; FDM_CLEARANCE_SNUG = 0.20; FDM_CLEARANCE_SLIP = 0.25;",
    example_models: ["golden_snitch", "kinetic_sign", "st49_Borg_cube_modular_drawer_box"],
  },
  {
    id: "breakaway_sprue",
    term: "First-Layer Breakaway Print Sprue (st_breakaway_sprue)",
    aliases: ["breakaway sprue", "st_breakaway_sprue", "virtual sprue-snip"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "A 1.0 mm tall Z = 0 bridge with necked-down score joints (w_neck = 0.56*w) connecting side-by-side moving parts into 1 print-plate shell.",
    eli5: "Like the thin plastic strip holding model airplane pieces together in the box: it keeps a wheel and its base connected during printing, and you snip it off afterward so the wheel can spin.",
    technical_explanation:
      "Prevents rotary dials from fusing to stationary bases on Z = 0 while satisfying shells == 1 on the build plate. Verified automatically by verify_virtual_sprue_snip(), which checks that all parts separate cleanly onto Z = 0 when snipped.",
    scad_primitive: "st_breakaway_sprue(p1, p2, w = 2.2, h = 1.0);",
    example_models: ["gt01_binoculars_eyeglass_pen_dock", "rf01_pocket_brick_handheld_fidget_pad", "st31_earl_grey_hot_tea_coaster"],
  },
  {
    id: "split_fork_axle",
    term: "Compliant Split-Fork Snap-Fit Axle (st_rotary_axle_post)",
    aliases: ["split-fork axle", "st_rotary_axle_post", "snap-fit axle"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Snap-fit pivot post with a vertical compression slot (45° V-root) and a +0.34 mm radial retention barb that locks into a mating rotor bore.",
    eli5: "A peg with a vertical slit cut down the middle like a clothespin: the two prongs pinch together when you push a wheel on, then spring back out to lock the wheel in place.",
    technical_explanation:
      "Solid PLA posts cannot compress radially and shear off during assembly. The split-fork slot allows the two prongs to flex inward as the +0.34 mm barb passes through the bore and snaps into the top 45° catch counterbore. Pass flange_h = 0 on elevated shelves.",
    scad_primitive: "st_rotary_axle_post(base_z, post_r, post_h, flange_r, flange_h);",
    example_models: ["gt01_binoculars_eyeglass_pen_dock", "er33_magnetic_secret_hatch_inspection_vault"],
  },
  {
    id: "tangential_click_pawl",
    term: "Tangential J-Loop Compliant Click Pawl (st_click_pawl_2d)",
    aliases: ["click pawl", "st_click_pawl_2d", "tangential J-loop"],
    category: "mechanisms_hardware",
    level: "Advanced",
    short_def: "Cantilever ratchet spring arm that steps outside the rotor hub and runs tangentially with an open radial air gap behind the beam.",
    eli5: "Like holding a flexible plastic card sideways against spinning bicycle spokes: because the spring arm runs alongside the hub with an air gap behind it, it bends smoothly to make a crisp click instead of jamming.",
    technical_explanation:
      "Short radial stubs jam in axial compression against internal ratchet teeth. Running the 1.25–1.35 mm flexure beam tangentially along -Y at x_beam = arm_len - 0.75 mm allows smooth transverse bending across thousands of clicks.",
    scad_primitive: "st_click_pawl_2d(arm_len, arm_w, tip_r, tip_drop);",
    example_models: ["st31_earl_grey_hot_tea_coaster", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "detent_relief_slit",
    term: "Flush Rotary Socket & Detent Flexure Relief Slits (st_rotary_ratchet_socket)",
    aliases: ["flexure relief slit", "st_rotary_ratchet_socket", "st_rotary_ratchet_nubs"],
    category: "mechanisms_hardware",
    level: "Advanced",
    short_def: "Underside rotary lid socket featuring a 45° axle transition, top snap-catch counterbore, and 3 arched 1.3 × 8.2 mm relief slits behind inward detent nubs.",
    eli5: "Curved air slots cut behind the click-bumps inside a solid spinning lid so the stiff plastic wall can flex like a tiny trampoline when clicking over gear teeth.",
    technical_explanation:
      "Turns the solid plastic wall behind each inward detent nub into a compliant double-clamped leaf spring. Always call st_rotary_ratchet_nubs() outside difference() after subtracting st_rotary_ratchet_socket().",
    scad_primitive: "st_rotary_ratchet_socket(...); st_rotary_ratchet_nubs(...);",
    example_models: ["st05_uhura_earpiece_pod_case", "st13_jefferies_tube_cable_winder", "er04_jefferies_elbow_junction_hub"],
  },
  {
    id: "captive_dovetail_slider",
    term: "Captive 45° Dovetail Guide Rails & Shutter (st_dovetail_rail_pair)",
    aliases: ["dovetail slider", "st_dovetail_rail_pair", "st_dovetail_shutter_plate"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Matched 45° overhanging guide rails and 45°-beveled sliding shutter with compliant leaf-spring detent slots.",
    eli5: "A sliding track with slanted 45° walls (wider at the bottom, narrower at the top) so the slider glides back and forth smoothly but can never fall out the front.",
    technical_explanation:
      "Retains linear sliders in ±Z without supports so door status signs, webcam covers, and EQ faders never fall out when mounted vertically.",
    scad_primitive: "st_dovetail_rail_pair(...); st_dovetail_shutter_plate(...);",
    example_models: ["st25_bridge_status_door_slider", "st28_vulcan_idic_webcam_slider", "er27_transporter_pad_4slider_eq_console"],
  },
  {
    id: "magnet_floor_septum",
    term: "Underside Magnet Pocket Floor Septum (>= 0.60 mm)",
    aliases: ["magnet septum", "min_cavity_roof_mm", "floor septum"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Solid plastic floor thickness separating the 45° conical apex of an underside magnet pocket from any overhead tray bowl or socket.",
    eli5: "Making sure there are at least 3 solid layers of plastic (0.60 mm) between the pointy top of a bottom magnet hole and the bottom of a top screw tray so you never poke a hole through the floor.",
    technical_explanation:
      "st_mag_pocket_bottom(8.28, 3.2) reaches z = 5.08 mm (z = 3.63 mm for 6×2 mm magnets). Any top cavity floor directly overhead must sit at z >= 5.80 mm (z >= 4.60 mm for 6×2 mm) to leave >= 0.60 mm (3+ solid layers) of unbroken septum.",
    scad_primitive: "st_mag_pocket_bottom(8.28, 3.2); // peak z = 5.08 mm",
    example_models: ["st14_borg_alcove_mag_parts_tray", "gt01_binoculars_eyeglass_pen_dock"],
  },
  {
    id: "keyhole_t_slot",
    term: "Straight-Bridged Rectangular T-Slot Keyhole (er_keyhole_thru)",
    aliases: ["keyhole", "er_keyhole_thru", "verify_keyhole_lip_mesh"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Support-free rear wall-mount keyhole using a straight-bridged rectangular screw-head undercut (z = 1.4..3.6 mm) and 45° gabled roof.",
    eli5: "The screw slot on the back of a wall plaque—built with straight parallel walls inside so the printer can string flat straight lines across the gap without drooping.",
    technical_explanation:
      "Eliminates curved mid-air overhang stringing and never punctures the front decorative face. Must be kept strictly disjoint in (X, Y) from rear WLED channels and 3M Command-strip recesses (valid_lip_area >= 12.0 mm², eroded_lip_area == 0.0 mm²).",
    scad_primitive: "er_keyhole_thru(total_h = base_h);",
    example_models: ["er01_lcars_wall_header_tile", "gt06_heist_mask_controller_key_plaque", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "cherry_mx_socket",
    term: "Cherry MX Mechanical Switch Socket & 5.5 mm Keycap Stem",
    aliases: ["Cherry MX", "er_cherry_mx_socket", "er_cherry_mx_keycap", "key_pitch"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Precision 14.05 × 14.05 mm switch mount on 19.05 mm centers with 360° vertical post support and a 5.5 mm OD '+' keycap stem boss.",
    eli5: "The exact square pocket and 5.5 mm cross-post needed to snap a real clicky mechanical keyboard switch and custom 3D-printed keycap onto a gadget.",
    technical_explanation:
      "Switch plates must have 360° solid vertical walls down to Z = 0 around every socket (interconnected by 45°-vaulted wire tunnels), and keycap stem bosses must use d = 5.5 mm OD (never >= 6.0 mm, which binds against the switch top housing).",
    scad_primitive: "er_cherry_mx_socket(...); er_cherry_mx_keycap(17.4, 17.4, 7.6);",
    example_models: ["er23_chief_engineer_6key_cherry_mx_macro_console", "gt23_snap_gun_cherry_mx_stream_macro_pad", "rf01_pocket_brick_handheld_fidget_pad"],
  },
  {
    id: "planetary_epicyclic_gears",
    term: "Planetary Epicyclic Gear Train (1:1 & 3:2 Ratios)",
    aliases: ["planetary gears", "epicyclic", "sun gear", "planet_3to2"],
    category: "mechanisms_hardware",
    level: "Advanced",
    short_def: "Gear mechanism where planet gears orbit on a rotating carrier around a stationary sun gear to produce 0°, ±90°, or 180° letter rotation.",
    eli5: "Gears that orbit around a center sun gear like planets—letting one 180° turn of a dial keep some letters upright while flipping other letters 90° or 180° to spell a brand-new word!",
    technical_explanation:
      "In kinetic_sign.scad, a 20T planet on a 20T sun (1:1) keeps upright shared letters (O↔O) at 0° world rotation during a 180° carrier turn, while a 16T planet on a 24T sun (3:2) rotates 90°-dual glyphs (S↔n, N↔Z) by exactly ±90°.",
    scad_primitive: "ks_carrier_gear(); ks_sun_gear(); ks_planet_gear();",
    example_models: ["kinetic_sign"],
  },
  {
    id: "heatset_insert",
    term: "CNC Kitchen / Voron Heat-Set Threaded Insert Boss (fdm_heatset_hole)",
    aliases: ["heat-set insert", "fdm_heatset_hole", "fdm_heatset_boss"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Tapered polyhole pocket sized for melting knurled brass M2–M5 threads into 3D-printed plastic with a soldering iron.",
    eli5: "A specially sized hole where you press a hot soldering iron onto a tiny brass threaded ring so it melts into the plastic and gives you indestructible metal screw threads.",
    technical_explanation:
      "Includes a top lead-in chamfer to align the brass insert and a relief well below the insert to absorb displaced molten plastic.",
    scad_primitive: 'fdm_heatset_hole(m = "M3", z_top = 8.0); fdm_heatset_boss(m = "M3");',
    example_models: ["er15_daystrom_raspberry_pi_lcars_server_bay"],
  },
  {
    id: "wled_diffuser_window",
    term: "0.80 mm Translucent WLED Diffuser Window (ER_DIFFUSER_WHITE)",
    aliases: ["ER_DIFFUSER_WHITE", "ER_DIFFUSER_H", "WLED diffuser", "diffuser_white"],
    category: "fdm_slicing",
    level: "Intermediate",
    short_def: "4-layer (0.80 mm) solid rectilinear translucent PLA/PETG light-diffuser membrane exported to its own 1-color .3MF layer (#f8fafc).",
    eli5: "A thin 4-layer milky-white plastic window that acts like a frosted lampshade—blending bright LED dots into a smooth neon glow with zero criss-cross infill shadows.",
    technical_explanation:
      "At 0.20 mm layer height with 4 bottom/top shell layers in Bambu Studio, a 0.80 mm window slices as 100% solid cross-ply rectilinear shells with zero sparse infill lines blocking WS2812B/SK6812 LEDs.",
    scad_primitive: "ER_DIFFUSER_WHITE = \"#f8fafc\"; ER_DIFFUSER_H = 0.8;",
    example_models: ["ecb01_lcars_desktop_control_deck", "ecb02_mini_warp_core_telemetry_lamp", "er08_warp_core_led_column_tower"],
  },
  {
    id: "iot_sensor_pocket",
    term: "Vented 48° DIY IoT & NFC Sensor Bay (st_iot_sensor_pocket_vaulted)",
    aliases: ["st_iot_sensor_pocket_vaulted", "st_ntag215_sticker_recess", "ESPHome sensor", "NTAG215"],
    category: "mechanisms_hardware",
    level: "Intermediate",
    short_def: "Self-supporting 48°-vaulted electronics bay or 0.55 mm NTAG215 NFC recess externally vented so the mesh stays 1 connected watertight shell.",
    eli5: "A built-in garage with a pointy 48° tent roof and wire exit tunnel so tiny smart-home sensors, OLED screens, and tap-to-pay NFC stickers fit right inside your 3D print.",
    technical_explanation:
      "Houses ESP32-C3 SuperMini, 0.96\" SSD1306 I2C OLED, NTAG215 NFC coins, BME280, INMP441 MEMS mics, TTP223 touch pads, KW12-3 microswitches, and KY-003 Hall sensors with 0.0 mm² overhang and external wire venting (shells == 1).",
    scad_primitive: "st_iot_sensor_pocket_vaulted(16.5, 3.8, 1.2); st_ntag215_sticker_recess(19.0, 0.55);",
    example_models: ["ecb08_magnetic_lcars_marker_sprint_caddy", "er15_daystrom_raspberry_pi_lcars_server_bay", "st09_hailing_frequency_mute_button"],
  },
  {
    id: "multi_tier_core_zones",
    term: "Multi-Tier Per-Zone Deep Ribbed Core ([zx, zy, zw, zd, zh])",
    aliases: ["_fdm_cell_zone_h", "_fdm_max_zone_h", "multi-tier core", "slim ribbed base"],
    category: "structural_mechanics",
    level: "Advanced",
    short_def: "5-element per-zone height overrides in fdm_structural_core_cutter carving 4.8–10.5 mm deep shear ribs in thick plinths and 1.7 mm vaults in thin rotors.",
    eli5: "Carving tall cathedral-ceiling honeycomb rooms under thick towers and short rooms under thin flat porches in the same model—slimming heavy bottoms by up to 30% without losing strength.",
    technical_explanation:
      "Pairs slimmed exterior bottom plates (4.4–4.8 mm non-magnet; 5.8 mm over 8×3 mm magnets) with variable-depth vaulted ribs evaluated via _fdm_cell_zone_h() so thick bases shed dead plastic mass while retaining >90% flexural stiffness.",
    scad_primitive: "zones = [[0, 0, 60, 40, 8.0], [75, 0, 32, 32, 1.7]]",
    example_models: ["ecb01_lcars_desktop_control_deck", "ecb09_wall_mounted_tablet_telemetry_frame", "st14_borg_alcove_mag_parts_tray"],
  },
  {
    id: "gielis_superformula",
    term: "Johan Gielis's Botanical Superformula (dom_superformula_2d)",
    aliases: ["superformula", "Gielis superformula", "dom_superformula_2d"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "A generalization of the circle equation that generates flowers, pumpkins, acorns, snowflakes, and scalloped shells using symmetry m and curvature exponents n1, n2, n3.",
    eli5: "A magic circle formula with three dials: one dial picks how many petals or pumpkin ribs you want, and the other dials puff the lobes outward or pinch them into a star.",
    technical_explanation:
      "Proposed by botanist Johan Gielis in 2003: rho(theta) = (|cos(m*theta/4)/a|^n2 + |sin(m*theta/4)/b|^n3)^(-1/n1). When n1 = n2 = n3 = 2, it reduces to a circle; varying m and n1..n3 produces smooth, curvature-continuous organic cross-sections.",
    scad_primitive: "dom_superformula_2d(r = 36, m = 8, n1 = 3.5, n2 = 5.0, n3 = 5.0);",
    example_models: ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "ce02_halloween_jack_o_lantern_planetary_treat_vault", "ce06_eid_crescent_fanous_charity_coin_lantern"],
  },
  {
    id: "cubic_bezier_curve",
    term: "Cubic Bézier & Ogee Petal Curve (dom_bezier_petal_2d)",
    aliases: ["Bezier curve", "cubic bezier", "dom_bezier_petal_2d", "ogee curve"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "A smooth S-curved line steered by 4 points (start, end, and two invisible magnet control handles) evaluated via De Casteljau's string-art algorithm.",
    eli5: "Like pinning both ends of a thin wooden ruler and placing two magnets beside it to bend it into a smooth lotus petal or swaying blade of wheat.",
    technical_explanation:
      "Evaluated as B(t) = (1-t)^3*P0 + 3*(1-t)^2*t*P1 + 3*(1-t)*t^2*P2 + t^3*P3 for t in [0..1]. Pulling P1 outward and P2 inward creates a double-inflection ogee curve ideal for lotus petals, maple samara wings, and ocean waves.",
    scad_primitive: "dom_bezier_petal_2d(len = 28, w = 13, sway = 3.5, tip_pinch = 0.24);",
    example_models: ["ce01_diwali_rangoli_floating_lotus_diya_coaster", "sp01_vernal_bloom_seed_starter", "au03_autumn_maple_samara_coaster_set"],
  },
  {
    id: "logarithmic_spiral",
    term: "Logarithmic / Golden Growth Spiral (dom_logarithmic_spiral_2d)",
    aliases: ["logarithmic spiral", "golden spiral", "dom_logarithmic_spiral_2d", "nautilus spiral"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "Nature's self-similar growth spiral r(theta) = r0 * e^(b*theta) where each turn expands by a percentage rather than a fixed tape gap.",
    eli5: "Unlike a roll of masking tape where every loop adds the same gap, a fern sprout or snail shell grows by a percentage on every turn so it sweeps open gracefully.",
    technical_explanation:
      "In an equiangular logarithmic spiral r(theta) = r0 * exp(b*theta), the tangent angle stays constant and each turn scales self-similarly (at b ~ 0.17, matching the Golden Ratio Fibonacci spiral).",
    scad_primitive: "dom_logarithmic_spiral_2d(r_start = 1.6, growth = 0.17, max_ang = 540, thickness = 1.6);",
    example_models: ["sp01_vernal_bloom_seed_starter", "au02_autumn_harvest_acorn_seed_bird_feeder", "su03_summer_tide_clock_lunar_coaster"],
  },
  {
    id: "catenary_arch",
    term: "Self-Supporting Catenary / Cosine-Ogee Arch (dom_catenary_arch_2d)",
    aliases: ["catenary arch", "dom_catenary_arch_2d", "dom_catenary_arch_window_3d", "hanging chain arch"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "An upside-down hanging-chain archway whose crown slope stays <= 44° from vertical so cut-open diorama windows print in mid-air with zero supports.",
    eli5: "Hold a necklace by both ends, freeze the curve, and flip it upside down—that natural stone-cave arch lets a 3D printer close an open front window in mid-air without sagging!",
    technical_explanation:
      "Shapes the arch crown via z = h_rect + 0.54*w*(0.62*sin(ang) + 0.38*sin^2(ang)), keeping every facet normal above the 45° FDM overhang threshold (0.0 mm² steep overhang) across all 20 cut-open seasonal dioramas.",
    scad_primitive: "dom_catenary_arch_window_3d(w = 52, d_cut = 38, h_rect = 8.0);",
    example_models: ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "ce05_christmas_hearth_advent_countdown_tea_light_carousel", "ce01_diwali_lotus_diya_rangoli_wled_turret"],
  },
  {
    id: "phyllotaxis_golden_angle",
    term: "Sunflower Golden-Angle Phyllotaxis (137.508° · dom_phyllotaxis_acupressure_pad_3d)",
    aliases: ["phyllotaxis", "golden angle", "137.508", "dom_phyllotaxis_acupressure_pad_3d", "dom_phyllotaxis_layout"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "Helmut Vogel's sunflower seed-packing law r_n = c*sqrt(n), theta_n = n * 137.508° that fills a round disc with evenly spaced thumb bumps and zero empty spokes.",
    eli5: "How a sunflower packs hundreds of seeds without leaving bald spots: turning by 137.5 degrees after every seed guarantees no new bump ever lands behind an old one!",
    technical_explanation:
      "Because 137.50776° = 360° / phi^2 is derived from the irrational Golden Ratio, successive bumps never align onto radial spokes and automatically weave 8, 13, and 21 intersecting Fibonacci spirals.",
    scad_primitive: "dom_phyllotaxis_acupressure_pad_3d(count = 34, r_max = 31.0, bump_r = 2.3, bump_h = 1.8);",
    example_models: ["bf02_phyllotaxis_sunflower_acupressure_gyro_caddy", "sp03_fibonacci_seed_propagation_station"],
  },
  {
    id: "spiral_torsion_spring",
    term: "Nautilus Logarithmic Spiral Return Spring (mech_spiral_torsion_spring_2d)",
    aliases: ["spiral torsion spring", "mech_spiral_torsion_spring_2d", "nautilus spring", "dom_nautilus_chamber_tray_2d"],
    category: "mechanisms_hardware",
    level: "Starter",
    short_def: "Multi-arm logarithmic spiral flexure that connects a center hub to an outer thumb wheel so twisting the wheel bends the entire spiral arm evenly and springs it back to center.",
    eli5: "Three curved seashell arms that act like a watch hairspring—when you twist the fidget wheel and let go, the curved arms flex gently and bounce right back without snapping.",
    technical_explanation:
      "Distributes bending strain evenly over a 235° logarithmic spiral arc r(theta) = r_inner * exp(b*theta), avoiding the root stress concentration that snaps straight plastic beams.",
    scad_primitive: "mech_spiral_torsion_spring_2d(r_inner = 7.0, r_outer = 32.0, arms = 3, turns = 0.65, arm_w = 2.0);",
    example_models: ["bf03_nautilus_golden_spiral_torsion_vault"],
  },
  {
    id: "turing_cymatic_ridges",
    term: "Brain-Coral & Cymatic Sound-Wave Tactile Ridges (dom_turing_coral_labyrinth_2d / dom_cymatic_wave_pad_3d)",
    aliases: ["Turing coral", "cymatic wave", "dom_turing_coral_labyrinth_2d", "dom_cymatic_wave_pad_3d"],
    category: "geometry_overhangs",
    level: "Starter",
    short_def: "Continuous Turing reaction-diffusion coral labyrinths and Chladni standing-wave coaster surfaces designed for fingertip tracing and anti-suction mug support.",
    eli5: "Winding brain-coral grooves for your thumb to trace like a worry stone, and frozen sound-wave ripples on a drink coaster so a wet glass never sticks to the bottom.",
    technical_explanation:
      "Combines phase-coupled harmonic meanders (dom_turing_coral_labyrinth_2d) with polar standing-wave height fields z = A * cos(n*pi*r/R) * cos(m*theta) (dom_cymatic_wave_pad_3d).",
    scad_primitive: "dom_cymatic_wave_pad_3d(r = 36, h_base = 1.4, wave_amp = 1.1, n_radial = 3, m_angular = 6);",
    example_models: ["bf04_turing_coral_labyrinth_worry_slider_pad", "bf06_cymatic_lotus_harmonic_throttle_coaster"],
  },
];

export const UTILITY_FUNCTION_ANNOTATIONS = [
  {
    id: "st_click_pawl_2d",
    name: "st_click_pawl_2d",
    kind: "OpenSCAD 2D Compliant Mechanism Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning:
      "st_ = Star Trek Library Computer Access and Retrieval System (LCARS) Shared Library; _2d = Two-Dimensional profile for linear_extrude()",
    signature:
      "module st_click_pawl_2d(arm_len = 12, root_w = 2.0, tip_w = 1.3, tooth_h = 1.1)",
    short_summary:
      "Tangential J-loop compliant cantilever click-pawl flexure arm with an open radial air gap behind the beam so rotary dials click smoothly for thousands of cycles without radial jamming.",
    eli5:
      "Like holding a flexible playing card sideways against spinning bicycle spokes: curving the spring arm in a J shape with an air gap behind it lets it bend like a diving board to make a crisp click instead of jamming like a stiff stick.",
    detailed_explanation:
      "If a click pawl is drawn as a straight radial beam along +X and unioned with a central rotor hub disc, 80% of the beam is buried inside the solid disc and the protruding stub loads in axial/radial compression against ratchet teeth and seizes solid. st_click_pawl_2d solves this by emerging from the hub perimeter at y = +y_top (max(3.6, arm_len * 0.38)), stepping outside the hub radius to x_beam = arm_len - 0.75 mm, running a 1.25–1.35 mm cantilever flexure beam tangentially along -Y with an open radial air gap behind it, and placing a rounded detent tooth at [arm_len, y_tip]. As the rotor turns inside st_internal_ratchet_2d, each tooth bends the tangential cantilever beam transversely into the open air gap like a watch escapement spring.",
    parameters: [
      {
        name: "arm_len",
        default_val: "12.0 mm",
        purpose:
          "Radial distance from the rotor center [0, 0] to the outer rounded click-tooth tip (matched to the mating st_internal_ratchet_2d pitch radius r_pitch).",
      },
      {
        name: "root_w",
        default_val: "2.0 mm",
        purpose:
          "Width of the radial anchor root where the J-loop emerges from the central rotor hub perimeter.",
      },
      {
        name: "tip_w",
        default_val: "1.3 mm",
        purpose:
          "Radial wall thickness of the tangential cantilever flexure beam (~3 nozzle perimeters at 0.40 mm nozzle).",
      },
      {
        name: "tooth_h",
        default_val: "1.1 mm",
        purpose:
          "Radial engagement height of the rounded detent tooth tip.",
      },
    ],
    code_example: `// Extrude 3 tangential J-loop click pawls around a central rotor hub:
linear_extrude(height = 3.6, convexity = 6) {
    difference() {
        circle(r = arm_len - 2.2);
        circle(r = post_r + 0.25);
    }
    for (a = [0, 120, 240])
        rotate(a)
            st_click_pawl_2d(arm_len = 11.5, root_w = 2.0, tip_w = 1.3, tooth_h = 1.0);
}`,
    example_models: [
      "st07_universal_translator_pen_dock",
      "st21_red_alert_pomodoro_dial",
      "gt01_binoculars_eyeglass_pen_dock",
      "na01_india_bengal_tiger_tricolor_face",
    ],
  },
  {
    id: "st_internal_ratchet_2d",
    name: "st_internal_ratchet_2d",
    kind: "OpenSCAD 2D Ratchet Profile Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning:
      "st_ = Star Trek LCARS Shared Library; _2d = Two-Dimensional profile",
    signature:
      "module st_internal_ratchet_2d(r_outer = 18, r_pitch = 14, teeth = 12, tooth_depth = 1.1)",
    short_summary:
      "2D internal ratchet ring cavity with sinusoidal/triangular inward teeth that mate with st_click_pawl_2d rotors.",
    eli5:
      "A ring with bumpy teeth around its inside wall (like the inside of a clicky medicine bottle cap) that the spring arm bumps over to make each click.",
    detailed_explanation:
      "Generates an annular 2D ring with outer radius r_outer and an undulating inner bore of mean pitch radius r_pitch with teeth evenly spaced detents (30° per click for teeth = 12). Subtracted or extruded inside stationary Part A housings to surround a rotating st_click_pawl_2d rotor.",
    parameters: [
      { name: "r_outer", default_val: "18.0 mm", purpose: "Outer radius of the stationary ratchet ring wall." },
      { name: "r_pitch", default_val: "14.0 mm", purpose: "Pitch circle radius where st_click_pawl_2d teeth engage." },
      { name: "teeth", default_val: "12", purpose: "Number of tactile click detents per 360° revolution." },
      { name: "tooth_depth", default_val: "1.1 mm", purpose: "Radial crest-to-valley tooth engagement depth." },
    ],
    code_example: `linear_extrude(height = 4.0)
    st_internal_ratchet_2d(r_outer = 16.0, r_pitch = 11.5, teeth = 12, tooth_depth = 1.0);`,
    example_models: ["st07_universal_translator_pen_dock", "gt01_binoculars_eyeglass_pen_dock", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "st_ratchet_wheel_2d",
    name: "st_ratchet_wheel_2d",
    kind: "OpenSCAD 2D External Ratchet Gear Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library; _2d = Two-Dimensional profile",
    signature:
      "module st_ratchet_wheel_2d(r_outer = 14, teeth = 16, tooth_depth = 1.1, bore_d = 0)",
    short_summary:
      "2D external star-ratchet wheel profile placed on Part A decks to engage underside detent nubs (st_rotary_ratchet_nubs) on right-side-up rotary lids.",
    eli5:
      "A star-shaped gear wheel with bumpy teeth on the outside rim that hidden bumps under a spinning lid click against as you turn it.",
    detailed_explanation:
      "Generates an outward-toothed ratchet wheel on the upper deck of Part A around st_rotary_axle_post. Mates with st_rotary_ratchet_socket and st_rotary_ratchet_nubs carved into the underside of Part B so Part B can print right-side-up on Z = 0 with decorative top relief.",
    parameters: [
      { name: "r_outer", default_val: "14.0 mm", purpose: "Outer tip radius of the external ratchet teeth." },
      { name: "teeth", default_val: "16", purpose: "Number of external ratchet teeth (22.5° per click at 16T)." },
      { name: "tooth_depth", default_val: "1.1 mm", purpose: "Radial tooth depth." },
      { name: "bore_d", default_val: "0 mm", purpose: "Optional central bore cutout diameter." },
    ],
    code_example: `up(base_h)
    linear_extrude(height = 3.2)
        st_ratchet_wheel_2d(r_outer = 13.5, teeth = 16, tooth_depth = 1.0);`,
    example_models: ["st13_jefferies_tube_cable_winder", "st32_ds9_promenade_spice_carousel", "er04_jefferies_elbow_junction_hub"],
  },
  {
    id: "st_rotary_axle_post",
    name: "st_rotary_axle_post",
    kind: "OpenSCAD 3D Compliant Snap-Fit Axle Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature:
      "module st_rotary_axle_post(base_z = 0, post_r = 4.4, post_h = 7.0, flange_r = 6.2, flange_h = 1.6)",
    short_summary:
      "3D split-fork compliant snap-fit axle post with a vertical compression slot, 45° V-root, and +0.34 mm radial retention barb.",
    eli5:
      "A round pivot peg with a clothespin slit down the middle and a tiny locking lip at the top—the two halves pinch inward when you push a wheel on, then pop back out so the wheel never falls off.",
    detailed_explanation:
      "Solid PLA cylinders have zero radial compliance and either shear off during assembly or fail to retain the wheel. st_rotary_axle_post bisects the cylinder with a vertical compression slot (slot_w = max(1.1, post_r * 0.36)) ending in a 45° V-root, and adds a +0.34 mm top retention barb with a 45° lower shoulder and tapered upper lead-in cone. On elevated shelves (base_z >= 3.0 mm), pass flange_h = 0 so the rotating part sits flush on the shelf.",
    parameters: [
      { name: "base_z", default_val: "0.0 mm", purpose: "Z elevation where the axle post starts." },
      { name: "post_r", default_val: "4.4 mm", purpose: "Nominal journal radius of the cylindrical axle shaft." },
      { name: "post_h", default_val: "7.0 mm", purpose: "Vertical height of the bearing shaft above the base/flange." },
      { name: "flange_r", default_val: "6.2 mm", purpose: "Radius of the bottom reinforcing shoulder flange." },
      { name: "flange_h", default_val: "1.6 mm", purpose: "Height of the bottom flange (set to 0 on elevated shelves)." },
    ],
    code_example: `// Stationary axle post on Part A deck (z = 5.0 mm):
st_rotary_axle_post(base_z = 5.0, post_r = 4.4, post_h = 6.5, flange_r = 6.2, flange_h = 0);`,
    example_models: ["st07_universal_translator_pen_dock", "st21_red_alert_pomodoro_dial", "er33_magnetic_secret_hatch_inspection_vault"],
  },
  {
    id: "st_rotary_ratchet_socket",
    name: "st_rotary_ratchet_socket",
    kind: "OpenSCAD 3D Negative-Cutter Utility Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature:
      "module st_rotary_ratchet_socket(r_pitch = 13.5, h_ratchet = 3.5, post_r = 4.4, post_h = 6.5, total_h = 9.0, nub_count = 3)",
    short_summary:
      "3D underside ratchet pocket, 45° axle transition cone, top snap-barb catch counterbore, and 3 arched compliant flexure relief slits.",
    eli5:
      "The hollow socket carved under a spinning lid—with three thin curved air slots cut behind the wall so the plastic can flex like a tiny trampoline when clicking over gear teeth.",
    detailed_explanation:
      "Called inside difference() on Part B rotary lids and carousels. Carves the underside ratchet pocket (z = 0..h_ratchet), tapers at 45° into the central axle bore (post_r + 0.25 mm sliding clearance), adds a top 45° snap-catch counterbore for st_rotary_axle_post's barb, and cuts 3 arched 1.3 × 8.2 mm (45°-roofed) flexure relief slits 1.45 mm radially behind each detent nub position so the wall flexes like a double-clamped leaf spring.",
    parameters: [
      { name: "r_pitch", default_val: "13.5 mm", purpose: "Pitch radius of the mating st_ratchet_wheel_2d ring." },
      { name: "h_ratchet", default_val: "3.5 mm", purpose: "Vertical depth of the underside ratchet gear pocket." },
      { name: "post_r", default_val: "4.4 mm", purpose: "Nominal radius of the mating st_rotary_axle_post." },
      { name: "post_h", default_val: "6.5 mm", purpose: "Height of the mating axle shaft." },
      { name: "total_h", default_val: "9.0 mm", purpose: "Total thickness of the rotating lid/carousel." },
      { name: "nub_count", default_val: "3", purpose: "Number of compliant relief slits and detent nubs (3 or 4)." },
    ],
    code_example: `difference() {
    rotor_body();
    st_rotary_ratchet_socket(r_pitch = 13.5, h_ratchet = 3.5, post_r = 4.4, post_h = 6.5, total_h = 9.0, nub_count = 3);
}
st_rotary_ratchet_nubs(r_pitch = 13.5, h_ratchet = 3.5, nub_count = 3);`,
    example_models: ["st05_uhura_earpiece_pod_case", "st13_jefferies_tube_cable_winder", "st41_sickbay_7day_pill_carousel"],
  },
  {
    id: "st_rotary_ratchet_nubs",
    name: "st_rotary_ratchet_nubs",
    kind: "OpenSCAD 3D Positive-Detent Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature:
      "module st_rotary_ratchet_nubs(r_pitch = 13.5, h_ratchet = 3.5, nub_count = 3, nub_r = 0.85)",
    short_summary:
      "3D inward detent nub cylinders placed outside difference() around st_rotary_ratchet_socket to click against st_ratchet_wheel_2d.",
    eli5:
      "Three little rounded plastic bumps inside a spinning lid that ride over the gear teeth to give you a satisfying click on every turn.",
    detailed_explanation:
      "Must always be called outside difference() (after st_rotary_ratchet_socket) so the socket subtraction does not erase the detent nubs. Places nub_count rounded vertical cylinders aligned radially in front of the socket's arched flexure relief slits.",
    parameters: [
      { name: "r_pitch", default_val: "13.5 mm", purpose: "Pitch circle radius matching st_rotary_ratchet_socket." },
      { name: "h_ratchet", default_val: "3.5 mm", purpose: "Vertical height of the detent nubs." },
      { name: "nub_count", default_val: "3", purpose: "Number of equally spaced inward detent nubs." },
      { name: "nub_r", default_val: "0.85 mm", purpose: "Radius of each rounded detent cylinder." },
    ],
    code_example: `st_rotary_ratchet_nubs(r_pitch = 13.5, h_ratchet = 3.5, nub_count = 3, nub_r = 0.85);`,
    example_models: ["st13_jefferies_tube_cable_winder", "st32_ds9_promenade_spice_carousel", "er04_jefferies_elbow_junction_hub"],
  },
  {
    id: "st_breakaway_sprue",
    name: "st_breakaway_sprue",
    kind: "OpenSCAD 3D Print-Plate Runner Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature:
      "module st_breakaway_sprue(p1 = [0, 0], p2 = [10, 0], w = 2.2, h = 1.0)",
    short_summary:
      "First-layer (Z = 0) breakaway print sprue with necked-down score joints (w_neck = 0.56 * w >= 1.0 mm) joining multi-part assemblies into a single printable shell.",
    eli5:
      "Like the thin plastic tab holding model airplane parts on their frame—it keeps two moving parts connected on the printer bed during printing, and you snap it off with your fingers when done.",
    detailed_explanation:
      "Connects side-by-side Z = 0 components (Part A stator and Part B rotor/slider) with a 1.0 mm tall (5 layers at 0.20 mm) strap on the build plate so the model exports as shells == 1. Tapers at both ends to necked score joints so the user can snip or twist off the sprue cleanly after printing.",
    parameters: [
      { name: "p1", default_val: "[0, 0]", purpose: "2D [x, y] anchor point on Part A at Z = 0." },
      { name: "p2", default_val: "[10, 0]", purpose: "2D [x, y] anchor point on Part B at Z = 0." },
      { name: "w", default_val: "2.2 mm", purpose: "Mid-span width of the sprue runner." },
      { name: "h", default_val: "1.0 mm", purpose: "Vertical height of the sprue tab above Z = 0." },
    ],
    code_example: `st_breakaway_sprue([38.0, 0], [52.0, 0], w = 2.2, h = 1.0);`,
    example_models: ["st07_universal_translator_pen_dock", "st25_bridge_status_door_slider", "gt01_binoculars_eyeglass_pen_dock"],
  },
  {
    id: "st_dovetail_rail_pair",
    name: "st_dovetail_rail_pair",
    kind: "OpenSCAD 3D Captive Linear Guide Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature:
      "module st_dovetail_rail_pair(len = 60, track_w = 24, rail_h = 3.2, wall_w = 3.2)",
    short_summary:
      "3D pair of 45° overhanging dovetail guide rails that retain a linear sliding shutter in +Z while printing support-free on Z = 0.",
    eli5:
      "Two slanted 45° guide rails that hold a sliding door or fader knob down so it glides back and forth smoothly without ever falling out when hung on a wall.",
    detailed_explanation:
      "Extrudes two parallel longitudinal guide rails whose inner walls lean inward at 45° over the slider track floor. Because the overhang is exactly 45°, the rails print cleanly without supports and prevent the mating st_dovetail_shutter_plate from falling out when mounted vertically.",
    parameters: [
      { name: "len", default_val: "60.0 mm", purpose: "Longitudinal length of the dovetail guide rails." },
      { name: "track_w", default_val: "24.0 mm", purpose: "Bottom width of the sliding track floor between rails." },
      { name: "rail_h", default_val: "3.2 mm", purpose: "Vertical height of the 45° overhanging rail walls." },
      { name: "wall_w", default_val: "3.2 mm", purpose: "Outer structural thickness of each rail wall." },
    ],
    code_example: `up(base_h)
    st_dovetail_rail_pair(len = 74.0, track_w = 26.0, rail_h = 3.2, wall_w = 3.4);`,
    example_models: ["st25_bridge_status_door_slider", "st28_vulcan_idic_webcam_slider", "er27_transporter_pad_4slider_eq_console"],
  },
  {
    id: "st_dovetail_shutter_plate",
    name: "st_dovetail_shutter_plate",
    kind: "OpenSCAD 3D Captive Slider Shutter Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature:
      "module st_dovetail_shutter_plate(len = 36, w = 24, h = 2.8, clearance = 0.25)",
    short_summary:
      "3D 45°-beveled sliding shutter plate with calibrated sliding clearance that rides inside st_dovetail_rail_pair.",
    eli5:
      "The sliding plate with slanted 45° edges that rides inside the dovetail tracks like a drawer in a cabinet.",
    detailed_explanation:
      "Builds a trapezoidal prism resting flat on Z = 0 whose lateral flanks slope inward at 45°, inset by clearance = 0.25 mm per side and 0.35 mm vertically below st_dovetail_rail_pair.",
    parameters: [
      { name: "len", default_val: "36.0 mm", purpose: "Length of the sliding shutter along the track axis." },
      { name: "w", default_val: "24.0 mm", purpose: "Nominal track width (matched to st_dovetail_rail_pair track_w)." },
      { name: "h", default_val: "2.8 mm", purpose: "Vertical thickness of the sliding shutter plate." },
      { name: "clearance", default_val: "0.25 mm", purpose: "Per-side sliding clearance (FDM_CLEARANCE_SLIP)." },
    ],
    code_example: `st_dovetail_shutter_plate(len = 38.0, w = 26.0, h = 2.8, clearance = 0.25);`,
    example_models: ["st25_bridge_status_door_slider", "st28_vulcan_idic_webcam_slider", "gt03_duffel_bag_loot_valet_bank"],
  },
  {
    id: "st_lcars_pill_2d",
    name: "st_lcars_pill_2d",
    kind: "OpenSCAD 2D Geometric Primitive Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library; _2d = Two-Dimensional profile",
    signature: "module st_lcars_pill_2d(w = 20, h = 6)",
    short_summary:
      "2D stadium/capsule profile (semicircular ends of diameter min(w, h)) used for LCARS telemetry lozenges and compliant leaf-spring relief slits.",
    eli5:
      "A flat 2D band-aid or capsule shape (a rectangle with smooth half-circle ends) used for sci-fi status bars and springy relief slots.",
    detailed_explanation:
      "Constructs a 2D hull() of two circles to form a smooth capsule of total width w and height h. Frequently subtracted behind slider detent bumps (e.g. st_lcars_pill_2d(16.0, 1.35)) to create a compliant leaf-spring bridge.",
    parameters: [
      { name: "w", default_val: "20.0 mm", purpose: "Total horizontal width of the stadium capsule." },
      { name: "h", default_val: "6.0 mm", purpose: "Total vertical height of the stadium capsule." },
    ],
    code_example: `st_lcars_pill_2d(w = 16.0, h = 1.35);`,
    example_models: ["st25_bridge_status_door_slider", "er01_lcars_wall_header_tile"],
  },
  {
    id: "st_mag_pocket_bottom",
    name: "st_mag_pocket_bottom",
    kind: "OpenSCAD 3D Hardware Cutter Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature: "module st_mag_pocket_bottom(d = 8.28, h = 3.2)",
    short_summary:
      "Bottom-entry (Z = 0) press-fit neodymium disc magnet pocket topped with a 45° self-supporting conical vault roof.",
    eli5:
      "A hole on the bottom of a stand where you press in a round fridge magnet, topped with a pointy 45° wizard-hat cone roof so the printer can close the ceiling in mid-air without scaffolding.",
    detailed_explanation:
      "Carves a vertical cylindrical press-fit barrel from z = -eps to z = h (d = 8.28 mm for 8×3 mm magnets; d = 6.28 mm for 6×2 mm magnets) topped by a 45° conical vault roof reaching z = 5.08 mm (or z = 3.63 mm). Always maintain >= 0.60 mm (3 layers) of solid plastic septum between the cone apex and any overhead cavity.",
    parameters: [
      { name: "d", default_val: "8.28 mm", purpose: "Calibrated press-fit bore diameter (8.28 mm for 8 mm magnet, 6.28 mm for 6 mm magnet)." },
      { name: "h", default_val: "3.2 mm", purpose: "Vertical depth of the cylindrical magnet seat before the 45° conical roof begins." },
    ],
    code_example: `difference() {
    base_body();
    translate([20, 0, 0]) st_mag_pocket_bottom(d = 8.28, h = 3.2);
}`,
    example_models: ["st01_combadge_mag_cable_clip", "st14_borg_alcove_mag_parts_tray", "gt07_metal_detector_mag_screw_sweeper"],
  },
  {
    id: "st_hex_2d",
    name: "st_hex_2d",
    kind: "OpenSCAD 2D Hex Socket Profile Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library; _2d = Two-Dimensional profile",
    signature: "module st_hex_2d(af = 6.60)",
    short_summary:
      "2D regular hexagon profile sized by Across-Flats (af) distance (circumradius = af / cos(30°)), used for 1/4-inch (6.35 mm -> 6.60 mm) hex screwdriver bit sockets.",
    eli5:
      "A 6-sided honeycomb socket measured across its flat sides so a standard metal screwdriver bit slides right in without wobbling.",
    detailed_explanation:
      "Standard 1/4-inch hex screwdriver bits measure 6.35 mm Across Flats (AF). Because OpenSCAD's circle(r, $fn = 6) takes circumradius (across corners), st_hex_2d(af) converts Across-Flats directly via r = (af / 2) / cos(30°).",
    parameters: [
      { name: "af", default_val: "6.60 mm", purpose: "Across-Flats distance in millimeters (6.60 mm for 1/4-inch hex bits)." },
    ],
    code_example: `linear_extrude(height = 12.0) st_hex_2d(af = 6.60);`,
    example_models: ["st12_warp_core_screwdriver_carousel", "gt09_snap_gun_hex_driver_mx_clicker", "rf11_tobikage_cybertron_shuriken_gyro_bit_dock"],
  },
  {
    id: "st_color",
    name: "st_color",
    kind: "OpenSCAD Multi-Color Routing Module",
    library: "lib/fdm_std.scad & lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature: "module st_color(c)",
    short_summary:
      "Multi-color AMS layer router that renders its children when render_color == \"all\" or render_color == c.",
    eli5:
      "A color-label wrapper that lets us export all the gold parts into one file, all the blue parts into another file, and all the dark parts into a third file for multi-color printing.",
    detailed_explanation:
      "Wraps every colored solid in the catalog. During interactive preview (render_color == \"all\"), all colors display together. During automated multi-color .3MF export (scripts/render_scad.py), OpenSCAD is invoked once per discovered color token (-D 'render_color=\"#f59e0b\"'), isolating each filament color into a 100% single-color .3MF mesh.",
    parameters: [
      { name: "c", default_val: '"#1e293b"', purpose: "Hexadecimal color string or named palette constant (e.g. ST_HULL_DARK, ST_LCARS_GOLD)." },
    ],
    code_example: `st_color(ST_LCARS_GOLD)
    up(6.4) linear_extrude(height = 1.6) emblem_2d();`,
    example_models: ["er01_lcars_wall_header_tile", "st07_universal_translator_pen_dock", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "fdm_structural_core_cutter",
    name: "fdm_structural_core_cutter",
    kind: "OpenSCAD 3D Multi-Mode Structural Lightweighting Module",
    library: "lib/fdm_std.scad",
    prefix_meaning: "fdm_ = Fused Deposition Modeling Standard Library",
    signature:
      'module fdm_structural_core_cutter(w, d, h = 3.2, mode = "honeycomb", cell_size = 5.2, rib_t = 1.6, rim_w = 3.2, corner_r = 0, keepout_r = 0, target_color = "#1e293b", zones = [], keepouts = [], keepout_boxes = [])',
    short_summary:
      "Carves 51°-vaulted whole-cell structural cores (\"honeycomb\", \"isogrid\", \"ortho_rib\", \"diamond_truss\", \"radial_web\") into base plates to reduce filament by 10–35% while increasing specific stiffness.",
    eli5:
      "Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls.",
    detailed_explanation:
      "Evaluates candidate cell centers analytically against safe rectangular/circular zones and hardware keep-outs, emitting only 100% complete convex hull() prism+pyramid cells (_fdm_vaulted_cell_3d) with 0.0 mm² of steep overhang. Forces Bambu Studio to generate continuous 4-loop (1.60 mm) vertical perimeter ribs visible across layers 1..N in the slicer preview.",
    parameters: [
      { name: "w, d, h", default_val: "w, d, 3.2 mm", purpose: "Outer X width, Y depth, and total Z vault height of the structural core region." },
      { name: "mode", default_val: '"honeycomb"', purpose: 'Structural topology: "honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", or "solid".' },
      { name: "cell_size", default_val: "5.2 mm", purpose: "Characteristic cell circumdiameter / pitch parameter." },
      { name: "rib_t", default_val: "1.6 mm", purpose: "Solid rib web thickness between adjacent cells (4 nozzle widths at 0.40 mm nozzle)." },
      { name: "rim_w", default_val: "3.2 mm", purpose: "Solid outer perimeter frame margin preserved around the footprint." },
      { name: "zones", default_val: "[]", purpose: "Optional list of safe interior zones ([x0, x1, y0, y1] or [cx, cy, r_max])." },
      { name: "keepouts", default_val: "[]", purpose: "Optional list of circular hardware keep-outs ([kx, ky, kr]) around magnets, keyholes, and axles." },
    ],
    code_example: `difference() {
    base_plaque();
    fdm_structural_core_cutter(
        w = 140, d = 80, h = 3.6, mode = core_pattern,
        cell_size = 5.4, rib_t = 1.6, rim_w = 3.2
    );
}`,
    example_models: ["er01_lcars_wall_header_tile", "er02_msd_starship_cutaway_plaque", "ambigram", "kinetic_sign"],
  },
  {
    id: "fdm_shape_wall_t",
    name: "fdm_shape_wall_t",
    kind: "OpenSCAD Curvature-Adaptive Outer Wall Thickness Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "fdm_ = Fused Deposition Modeling Standard Library",
    signature:
      'function fdm_shape_wall_t(shape = "rect", span_mm = 70.0, load_class = "structural", base_t = undef)',
    short_summary:
      "Computes curvature- and span-adaptive outer shell wall thickness (1.05–1.60 mm) based on membrane hoop stress vs. flat-plate bending.",
    eli5:
      "Round domes and cylinders work like stone arches or eggshells, so this helper automatically makes curved walls slightly thinner and lighter than flat box walls without losing strength.",
    detailed_explanation:
      "Singly-curved cylinders ('circle' | 'cyl', 0.82x) and doubly-curved domes/spheres ('dome' | 'sphere', 0.76x) resist lateral pressure via membrane hoop stress (sigma = p*r/t, linear in t) rather than flat-plate Euler bending (D ~ t^3), allowing 15–24% thinner walls down to FDM_MIN_WALL_CURVED = 1.05 mm.",
    parameters: [
      { name: "shape", default_val: '"rect"', purpose: 'Shell geometry class: "rect", "hex", "octagon", "circle", "cyl", "dome", or "sphere".' },
      { name: "span_mm", default_val: "70.0 mm", purpose: "Characteristic outer span or diameter of the part in mm." },
      { name: "load_class", default_val: '"structural"', purpose: '"structural" (1.60 mm base) or "light" (1.20 mm base).' },
      { name: "base_t", default_val: "undef", purpose: "Optional explicit baseline flat-wall thickness override." },
    ],
    code_example: `wall_t = fdm_shape_wall_t(shape = "circle", span_mm = 80.0, load_class = "structural");`,
    example_models: ["st31_earl_grey_hot_tea_coaster", "er09_dilithium_chamber_rotary_dimmer_dome", "golden_snitch"],
  },
  {
    id: "fdm_shape_rib_t",
    name: "fdm_shape_rib_t",
    kind: "OpenSCAD Topology- & t/l-Adaptive Cellular Rib Thickness Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "fdm_ = Fused Deposition Modeling Standard Library",
    signature:
      'function fdm_shape_rib_t(mode = "honeycomb", cell_size = 5.2, shape = "rect", h_core = 3.2, base_rib_t = 1.6)',
    short_summary:
      "Scales internal cellular rib thickness (0.95–1.60 mm via Arachne) by stretch- vs. bending-dominated cell topology and cell-size t/l buckling ratio.",
    eli5:
      "Triangle trusses (like bicycle frames) and small cells don't bend like big square walls, so this helper trims internal rib thickness to 2–3 tight Arachne slicer loops so more cells fit inside.",
    detailed_explanation:
      "Applies Maxwell/Gibson-Ashby topology scaling ('isogrid' 0.78x stretch-dominated Z=6 truss; 'radial_web' 0.80x closed hoop rings; 'diamond_truss' 0.84x; 'honeycomb' 0.88x; 'ortho_rib' 0.94x) multiplied by cell-size t/l buckling and macro-shape factors, clamped to FDM_MIN_RIB_ARACHNE = 0.95 mm.",
    parameters: [
      { name: "mode", default_val: '"honeycomb"', purpose: 'Active structural core mode ("isogrid", "radial_web", "diamond_truss", "honeycomb", "ortho_rib").' },
      { name: "cell_size", default_val: "5.2 mm", purpose: "Characteristic cell pitch/diameter parameter." },
      { name: "shape", default_val: '"rect"', purpose: 'Macro footprint shape ("rect", "hex", "circle").' },
      { name: "h_core", default_val: "3.2 mm", purpose: "Maximum vertical depth of the vaulted core." },
      { name: "base_rib_t", default_val: "1.6 mm", purpose: "Nominal baseline rib thickness before topology scaling." },
    ],
    code_example: `rib_t_eff = fdm_shape_rib_t(mode = core_pattern, cell_size = 5.2, shape = "circle", h_core = 3.6);`,
    example_models: ["er02_msd_starship_cutaway_plaque", "st31_earl_grey_hot_tea_coaster", "ecb12_conduit_style_wall_filament_racks"],
  },
  {
    id: "fdm_shape_rim_w",
    name: "fdm_shape_rim_w",
    kind: "OpenSCAD Shape-Adaptive Perimeter Foundation Rim Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "fdm_ = Fused Deposition Modeling Standard Library",
    signature:
      'function fdm_shape_rim_w(shape = "rect", w = 70.0, d = 50.0, base_rim_w = 3.0)',
    short_summary:
      "Scales outer perimeter foundation rim width (1.80–3.00 mm) for circular and hexagonal hoop arches vs. rectangular corners.",
    eli5:
      "Circular coasters and hex tiles don't have sharp 90° corners that try to peel off the print bed, so this helper slims down their outer border ring to make room for more lightweighting cells.",
    detailed_explanation:
      "Closed circular footprints ('circle' 0.76x) and hexagonal tiles ('hex' 0.86x) distribute first-layer thermal contraction in hoop compression without 90-degree corner warping singularities, allowing a narrower outer rim and a wider lightweighted core.",
    parameters: [
      { name: "shape", default_val: '"rect"', purpose: 'Footprint shape ("rect", "hex", "circle").' },
      { name: "w, d", default_val: "70.0, 50.0 mm", purpose: "Footprint width and depth in mm." },
      { name: "base_rim_w", default_val: "3.0 mm", purpose: "Baseline rectangular foundation rim width." },
    ],
    code_example: `rim_w_eff = fdm_shape_rim_w(shape = "circle", w = 88.0, d = 88.0, base_rim_w = 3.0);`,
    example_models: ["st31_earl_grey_hot_tea_coaster", "er05_hex_isolator_acoustic_wall_tile"],
  },
  {
    id: "_fdm_radial_grade_scale",
    name: "_fdm_radial_grade_scale",
    kind: "OpenSCAD Functional Radial Cell-Wall Grading Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "_fdm_ = Internal Fused Deposition Modeling Standard Library helper",
    signature:
      "function _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, enabled = true)",
    short_summary:
      "Functionally grades cell cavities up to +8% wider near the low-shear neutral centroid (rho -> 0) while preserving 100% rib thickness at outer boundaries.",
    eli5:
      "Makes the little honeycomb rooms right in the middle of a base slightly wider (with slimmer walls) because the outer edges do the heavy lifting, saving extra plastic in the center.",
    detailed_explanation:
      "Implements radial thickness-gradient cellular mechanics (PMC11206172 / Sukia et al. 2026): expands cell radius near the centroid where bending/torsional shear is lowest while scaling h_cone identically so the 50.9° zero-overhang pyramid roof slope remains invariant.",
    parameters: [
      { name: "cx, cy", default_val: "0, 0", purpose: "Cell center coordinates relative to the core centroid." },
      { name: "w_in, d_in", default_val: "w_in, d_in", purpose: "Interior core span dimensions." },
      { name: "r_in, rib_t_eff", default_val: "r_in, rib_t_eff", purpose: "Cell apothem and effective rib wall thickness." },
    ],
    code_example: `g_sc = _fdm_radial_grade_scale(cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone, true);`,
    example_models: ["er01_lcars_wall_header_tile", "ecb01_lcars_desktop_control_deck"],
  },
  {
    id: "FDM_MIN_WALL_CURVED",
    name: "FDM_MIN_WALL_CURVED",
    kind: "OpenSCAD Curved Shell Wall Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_MIN_WALL_CURVED = 1.05;",
    short_summary: "Minimum curved/hoop shell wall thickness (1.05 mm) for circular cylinders, domes, and spheres.",
    eli5:
      "The safe minimum wall thickness (1.05 mm) for round tubes and domes whose curved eggshell shape naturally resists bending.",
    detailed_explanation: "Used by fdm_shape_wall_t() and fdm_assert_wall() when shape is 'circle', 'cyl', 'dome', or 'sphere'.",
    parameters: [{ name: "FDM_MIN_WALL_CURVED", default_val: "1.05 mm", purpose: "Minimum curved shell wall thickness." }],
    code_example: `fdm_assert_wall(wall_t, name = "wall_t", shape = "dome");`,
    example_models: ["er09_dilithium_chamber_rotary_dimmer_dome", "golden_snitch"],
  },
  {
    id: "FDM_MIN_RIB_ARACHNE",
    name: "FDM_MIN_RIB_ARACHNE",
    kind: "OpenSCAD Arachne Cellular Rib Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_MIN_RIB_ARACHNE = 0.95;",
    short_summary: "Minimum internal cellular rib thickness (0.95 mm = 2 adaptive Arachne perimeter loops at 0.40 mm nozzle).",
    eli5:
      "The slimmest internal honeycomb rib (0.95 mm) that Bambu Studio's smart Arachne wall generator can print as 2 solid, gap-free plastic lines.",
    detailed_explanation: "Lower bound for fdm_shape_rib_t() and _fdm_radial_grade_scale() based on Kuipers et al. (2020) Arachne adaptive width control.",
    parameters: [{ name: "FDM_MIN_RIB_ARACHNE", default_val: "0.95 mm", purpose: "2-loop Arachne minimum rib thickness." }],
    code_example: `rib_t = max(FDM_MIN_RIB_ARACHNE, fdm_shape_rib_t(core_pattern, 4.8));`,
    example_models: ["er02_msd_starship_cutaway_plaque", "st31_earl_grey_hot_tea_coaster"],
  },
  {
    id: "_fdm_vaulted_cell_3d",
    name: "_fdm_vaulted_cell_3d",
    kind: "OpenSCAD 3D Zero-Overhang Cell Primitive",
    library: "lib/fdm_std.scad",
    prefix_meaning: "_fdm_ = Internal Fused Deposition Modeling Standard Library helper",
    signature:
      "module _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, fn_cell = 6, rot_deg = 0, h_override = undef)",
    short_summary:
      "Constructs a single 3D structural cell via convex hull() of a vertical polygonal prism and a 50.9° point-apex pyramid roof (0.0 mm² steep overhang).",
    eli5:
      "One single honeycomb or triangle room with straight vertical walls and a pointy 51° pyramid roof on top—so the printer can seal the roof of every little room with zero support scaffolding.",
    detailed_explanation:
      "Wrapping the vertical prism (z = -eps .. h_wall) and the 50.9° cone/pyramid (h_cone = 1.23 * r_in, r2 = 0.0) in a single convex hull() eliminates any horizontal seam ledge at z = h_wall and ensures every roof facet has outward normal nz = -0.631 > -0.6428.",
    parameters: [
      { name: "r_cell", default_val: "2.6 mm", purpose: "Polygon circumradius of the cell." },
      { name: "h_wall", default_val: "0.8 mm", purpose: "Vertical prism wall height at the build plate before the pyramid taper starts." },
      { name: "h_cone", default_val: "2.4 mm", purpose: "50.9° pyramid roof height (1.23 * r_in)." },
      { name: "fn_cell", default_val: "6", purpose: "Polygon sides: 6 for honeycomb/radial_web, 3 for isogrid, 4 for ortho_rib/diamond_truss." },
      { name: "rot_deg", default_val: "0°", purpose: "In-plane Z rotation angle of the polygonal cell." },
    ],
    code_example: `_fdm_vaulted_cell_3d(r_cell = 2.8, h_wall = 0.8, h_cone = 2.9, fn_cell = 6, rot_deg = 0);`,
    example_models: ["er01_lcars_wall_header_tile", "ambigram"],
  },
  {
    id: "_fdm_cell_allowed",
    name: "_fdm_cell_allowed",
    kind: "OpenSCAD Pure Analytic Bounds Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "_fdm_ = Internal Fused Deposition Modeling Standard Library helper",
    signature:
      "function _fdm_cell_allowed(cx, cy, r_bound, x_lim, y_lim, corner_r, keepout_r, zones, keepouts, keepout_boxes)",
    short_summary:
      "Analytic 9-point cell boundary predicate ensuring only 100% complete, unclipped cells are emitted inside safe zones and clear of hardware keep-outs.",
    eli5:
      "A smart cookie-cutter rule that checks if a whole honeycomb cell fits safely inside the base before stamping it—so we never cut half-cells or poke into screw holes or magnets.",
    detailed_explanation:
      "Tests the cell center (cx, cy) plus 8 compass perimeter points at radius r_bound against _fdm_xy_in_zone and _fdm_xy_clear_of_keepouts. Eliminates slow 3D CSG intersection() clipping and prevents tiny boundary sliver pockets.",
    parameters: [
      { name: "cx, cy", default_val: "0, 0", purpose: "Candidate cell center coordinates in the XY plane." },
      { name: "r_bound", default_val: "r_cell", purpose: "Bounding radius of the candidate cell." },
      { name: "zones, keepouts", default_val: "[]", purpose: "Safe zones and circular/box hardware keep-out lists." },
    ],
    code_example: `if (_fdm_cell_allowed(cx, cy, r_cell, x_lim, y_lim, corner_r, keepout_r, zones, keepouts, keepout_boxes))
    translate([cx, cy, 0]) _fdm_vaulted_cell_3d(...);`,
    example_models: ["ambigram", "kinetic_sign", "golden_snitch"],
  },
  {
    id: "_fdm_xy_in_zone",
    name: "_fdm_xy_in_zone",
    kind: "OpenSCAD Analytic Zone Helper Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "_fdm_ = Internal Fused Deposition Modeling Standard Library helper",
    signature: "function _fdm_xy_in_zone(x, y, z)",
    short_summary:
      "Tests whether point (x, y) lies inside either a 4-element rectangular zone [x0, x1, y0, y1] or a 3-element circular zone [cx, cy, r].",
    eli5:
      "An inside-the-lines check that asks: is this point safely inside the allowed rectangle or circle area of the base?",
    detailed_explanation:
      "Supports both axis-aligned rectangular bounding zones and circular capsule/disc zones (used by dual_view_3d ambigram bases and round coasters).",
    parameters: [
      { name: "x, y", default_val: "0, 0", purpose: "2D coordinate to test." },
      { name: "z", default_val: "[x0, x1, y0, y1]", purpose: "4-element rectangle or 3-element circle [cx, cy, r]." },
    ],
    code_example: `_fdm_xy_in_zone(10, 5, [-40, 40, -20, 20])`,
    example_models: ["ambigram"],
  },
  {
    id: "_fdm_xy_clear_of_keepouts",
    name: "_fdm_xy_clear_of_keepouts",
    kind: "OpenSCAD Analytic Keep-Out Helper Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "_fdm_ = Internal Fused Deposition Modeling Standard Library helper",
    signature: "function _fdm_xy_clear_of_keepouts(x, y, r_bound, keepouts, keepout_boxes)",
    short_summary:
      "Verifies that a candidate cell at (x, y) of radius r_bound does not overlap any circular ([kx, ky, kr]) or rectangular hardware keep-out zone.",
    eli5:
      "A keep-away check that makes sure honeycomb holes stay a safe distance away from screw holes, magnets, and spinning axles.",
    detailed_explanation:
      "Protects rear keyhole retaining lips, underside magnet barrels, 3M Command-strip recesses, WLED channels, and rotary axle posts from being breached by structural core cells.",
    parameters: [
      { name: "x, y, r_bound", default_val: "0, 0, 2.5", purpose: "Candidate cell center and bounding radius." },
      { name: "keepouts", default_val: "[]", purpose: "List of [kx, ky, kr] circular keep-outs." },
    ],
    code_example: `_fdm_xy_clear_of_keepouts(cx, cy, r_cell, [[0, 35, 9.5]], [])`,
    example_models: ["er01_lcars_wall_header_tile", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "fdm_teardrop_2d",
    name: "fdm_teardrop_2d",
    kind: "OpenSCAD 2D Support-Free Bore Module",
    library: "lib/fdm_std.scad",
    prefix_meaning: "fdm_ = Fused Deposition Modeling Standard Library",
    signature: "module fdm_teardrop_2d(d, truncate = true)",
    short_summary:
      "2D NopSCADlib/BOSL2 horizontal bore profile topped with a 45° tangent gable roof (truncated at cap_h = 0.575 * d) so horizontal holes print round without supports.",
    eli5:
      "A 2D hole stencil shaped like an upside-down water drop (with a pointy 45° tent roof on top of a circle) so sideways holes print round without the ceiling drooping.",
    detailed_explanation:
      "Replaces the top 45°..135° crown of a horizontal circular hole with self-supporting 45° flanks and a short flat bridge cap via BOSL2 teardrop2d.",
    parameters: [
      { name: "d", default_val: "5.0 mm", purpose: "Nominal diameter of the horizontal bore." },
      { name: "truncate", default_val: "true", purpose: "Truncates the sharp apex at cap_h = 0.575 * d for compact vertical clearance." },
    ],
    code_example: `rotate([90, 0, 0]) linear_extrude(height = 20, center = true) fdm_teardrop_2d(d = 4.5);`,
    example_models: ["golden_snitch", "st45_phoenix_warp_toothpaste_squeezer"],
  },
  {
    id: "fdm_teardrop_bore_y",
    name: "fdm_teardrop_bore_y",
    kind: "OpenSCAD 3D Horizontal Bore Cutter Module",
    library: "lib/fdm_std.scad",
    prefix_meaning: "fdm_ = Fused Deposition Modeling Standard Library",
    signature: "module fdm_teardrop_bore_y(len, d, truncate = true)",
    short_summary:
      "3D horizontal teardrop hole extruded along the Y-axis for support-free hinge pins, winding shafts, and cable pass-throughs.",
    eli5:
      "When you dig a sideways tunnel through soft plastic, a flat round ceiling caves in—so this punches a sideways tunnel with a pointy 45° tent roof on top so hinge pins and cables slide through smoothly without supports!",
    detailed_explanation:
      "Wraps fdm_teardrop_2d(d, truncate) in a centered Y-axis extrusion so horizontal pin and shaft bores print with zero crown sag.",
    parameters: [
      { name: "len", default_val: "20.0 mm", purpose: "Total extrusion length along the Y-axis." },
      { name: "d", default_val: "4.0 mm", purpose: "Nominal bore diameter." },
    ],
    code_example: `fdm_teardrop_bore_y(len = 24.0, d = 3.4);`,
    example_models: ["golden_snitch", "st45_phoenix_warp_toothpaste_squeezer"],
  },
  {
    id: "r_poly",
    name: "r_poly",
    kind: "OpenSCAD Metrology Compensation Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "r_poly = Nophead Circumscribed Polyhole Radius",
    signature: "function r_poly(d, n = 32) = (d * 0.5) / cos(180 / n);",
    short_summary:
      "Chris Palmer's (nophead / NopSCADlib) circumscribed polyhole radius formula expanding an n-sided polygon so its flat chord midpoints touch diameter d.",
    eli5:
      "Computer circles are actually polygons (like a stop sign) whose flat sides lean inward and make holes slightly too tight—this formula nudges the corners outward just enough so a real round peg fits on the first try.",
    detailed_explanation:
      "Eliminates polygonal chord undersizing (r * cos(180°/n)) on internal holes so M3/M4 screws, dowels, and magnets fit true-to-gauge.",
    parameters: [
      { name: "d", default_val: "3.2 mm", purpose: "Desired inscribed clear bore diameter in millimeters." },
      { name: "n", default_val: "32", purpose: "Polygon facet count ($fn)." },
    ],
    code_example: `cylinder(h = 10, r = r_poly(8.28, 32), $fn = 32);`,
    example_models: ["st02_tricorder_magsafe_stand", "er15_daystrom_raspberry_pi_lcars_server_bay"],
  },
  {
    id: "fdm_poly_cylinder",
    name: "fdm_poly_cylinder",
    kind: "OpenSCAD 3D Polyhole Cylinder Module",
    library: "lib/fdm_std.scad",
    prefix_meaning: "fdm_ = Fused Deposition Modeling Standard Library",
    signature: "module fdm_poly_cylinder(h, d, n = undef, center = false)",
    short_summary:
      "3D cylinder module that automatically computes optimal facet count n and circumscribed radius r_poly(d, n) for accurate internal bores.",
    eli5:
      "A smart round hole punch that automatically uses r_poly so any screw, magnet, or pin you push into the printed hole fits without drilling or sanding.",
    detailed_explanation:
      "Selects fn_eff = fdm_poly_n(d) and extrudes a cylinder of radius r_poly(d, fn_eff) so internal holes never print undersized.",
    parameters: [
      { name: "h", default_val: "10.0 mm", purpose: "Cylinder height." },
      { name: "d", default_val: "5.0 mm", purpose: "Target clear internal diameter." },
    ],
    code_example: `fdm_poly_cylinder(h = 8.0, d = 6.28);`,
    example_models: ["st14_borg_alcove_mag_parts_tray"],
  },
  {
    id: "er_keyhole_thru",
    name: "er_keyhole_thru",
    kind: "OpenSCAD 3D Wall-Mount Keyhole Cutter Module",
    library: "lib/engineering_decor_lib.scad",
    prefix_meaning: "er_ = Engineering Room Decor Shared Library",
    signature:
      "module er_keyhole_thru(total_h = 8.0, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0)",
    short_summary:
      "Straight-bridged rectangular T-slot wall-mount keyhole hanger with a 1.4 mm Z=0 retaining lip and 45° gabled ceiling.",
    eli5:
      "The keyhole slot on the back of a wall plaque that hooks onto a wall screw—built with straight flat walls inside so the printer can string tight straight lines across the gap like a suspension bridge.",
    detailed_explanation:
      "Avoids circular mid-air overhang stringing by carving a rectangular T-slot screw-head undercut (z = 1.4..3.6 mm, width = head_d + 0.4 mm) topped by a 45° gabled roof (z = 3.6..5.6 mm). Forces the slicer to bridge straight across X over the narrow shaft_d slot, leaving >= 12.0 mm² of intact retaining-lip shelf.",
    parameters: [
      { name: "total_h", default_val: "8.0 mm", purpose: "Total plaque thickness." },
      { name: "head_d", default_val: "8.8 mm", purpose: "Screw-head entry bore diameter (fits #6/#8/M4 pan-head screws)." },
      { name: "shaft_d", default_val: "4.6 mm", purpose: "Upper vertical sliding slot width for the screw shank." },
      { name: "slot_len", default_val: "8.0 mm", purpose: "Center-to-center vertical travel length of the keyhole slot." },
    ],
    code_example: `translate([0, 45, 0])
    er_keyhole_thru(total_h = 8.0, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0);`,
    example_models: ["er01_lcars_wall_header_tile", "er02_msd_starship_cutaway_plaque", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "er_cherry_mx_keycap",
    name: "er_cherry_mx_keycap",
    kind: "OpenSCAD 3D Mechanical Switch Keycap Module",
    library: "lib/engineering_decor_lib.scad",
    prefix_meaning: "er_ = Engineering Room Decor Shared Library",
    signature:
      "module er_cherry_mx_keycap(w = 17.2, d = 17.2, h = 8.5, stem_h = 3.8)",
    short_summary:
      "Generates a Cherry MX keycap with a calibrated d = 5.50 mm stem boss, 4.22 × 1.36 mm cross mortise, 45° internal pyramid roof, and +-shaped Z=0 elephant's-foot chamfer.",
    eli5:
      "Builds a custom mechanical keyboard keycap with a +-shaped stem underneath that clicks right onto a real clicky keyboard switch.",
    detailed_explanation:
      "Keeps the outer stem boss strictly at d = 5.50 mm (so it never binds against the Cherry MX switch top housing during a 4.0 mm keystroke) and adds a +-shaped 45° bottom chamfer at z = 0..0.45 mm so Layer-1 squish never pinches the switch cross stem.",
    parameters: [
      { name: "w, d", default_val: "17.2 × 17.2 mm", purpose: "Outer keycap skirt base width and depth (fits 19.05 mm pitch)." },
      { name: "h", default_val: "8.5 mm", purpose: "Keycap crown height." },
      { name: "stem_h", default_val: "3.8 mm", purpose: "Internal d = 5.50 mm cross-stem boss depth." },
    ],
    code_example: `translate([45, 0, 0]) er_cherry_mx_keycap(w = 17.2, d = 17.2, h = 8.5);`,
    example_models: ["er23_chief_engineer_6key_cherry_mx_macro_console", "gt09_snap_gun_hex_driver_mx_clicker", "gt23_snap_gun_cherry_mx_stream_macro_pad"],
  },
  {
    id: "er_cherry_mx_socket",
    name: "er_cherry_mx_socket",
    kind: "OpenSCAD 3D Switch Plate Socket Cutter",
    library: "lib/engineering_decor_lib.scad",
    prefix_meaning: "er_ = Engineering Room Decor Shared Library",
    signature: "module er_cherry_mx_socket(plate_t = 5.0, frame_t = 1.5)",
    short_summary:
      "Carves a 14.05 × 14.05 mm Cherry MX mechanical switch socket with a 1.5 mm top latch lip and 45° under-plate clip relief.",
    eli5:
      "Cuts the exact square pocket in a control panel so a real mechanical keyboard switch snaps in and clicks solidly.",
    detailed_explanation:
      "Allows standard Cherry MX, Gateron, and Kailh mechanical switches to snap-lock into a 3D-printed switch plate while supporting the switch 360° with solid vertical walls down to Z = 0.",
    parameters: [
      { name: "plate_t", default_val: "5.0 mm", purpose: "Total depth of the switch mounting pocket." },
      { name: "frame_t", default_val: "1.5 mm", purpose: "Thickness of the top snap-latch bezel lip (standard Cherry MX spec = 1.50 mm)." },
    ],
    code_example: `er_cherry_mx_socket(plate_t = 6.0, frame_t = 1.5);`,
    example_models: ["er23_chief_engineer_6key_cherry_mx_macro_console", "gt12_dye_pack_jammer_macro_media_box"],
  },
  {
    id: "cal_glyph_def",
    name: "cal_glyph_def",
    kind: "OpenSCAD Calligraphic Ambigram Glyph Function",
    library: "models/ambigram/ambigram.scad",
    prefix_meaning: "cal_ = Calligraphic 180° Ambigram Engine",
    signature: "function cal_glyph_def(ch, stems)",
    short_summary:
      "Decomposes letter ch ('a'..'z') into 1-, 2-, or 3-stem calligraphic stroke descriptors (arch, cup, crossbar, loop) for stem-matched 180° rotational ambigrams.",
    eli5:
      "Breaks every alphabet letter (a to z) into 1, 2, or 3 vertical legs and arches—like LEGO blocks for letters—so one word's legs can morph into a different word when turned upside-down.",
    detailed_explanation:
      "Returns a tuple detailing how each vertical stem of letter ch connects at the top (arch), bottom (cup), and mid-height so forward strokes of Word 1 and 180°-rotated strokes of Word 2 fuse seamlessly across the shared stem grid.",
    parameters: [
      { name: "ch", default_val: '"a"', purpose: "Lowercase character ('a'..'z') to decompose." },
      { name: "stems", default_val: "2", purpose: "Requested number of vertical calligraphic stems (1, 2, or 3)." },
    ],
    code_example: `g1 = cal_glyph_def("d", 2);`,
    example_models: ["ambigram"],
  },
  {
    id: "cal_solve_word_plan",
    name: "cal_solve_word_plan",
    kind: "OpenSCAD Calligraphic Ambigram Solver Function",
    library: "models/ambigram/ambigram.scad",
    prefix_meaning: "cal_ = Calligraphic 180° Ambigram Engine",
    signature: "function cal_solve_word_plan(w1, w2)",
    short_summary:
      "Greedy stem-matching solver that assigns 1-, 2-, or 3-stem glyph variants to every character of Word 1 and Word 2 so their total stem counts match.",
    eli5:
      "A puzzle solver that makes sure Word 1 and Word 2 use the exact same total number of vertical letter-legs so they line up 1-for-1 when flipped 180°.",
    detailed_explanation:
      "Ensures sum(stems(w1)) == sum(stems(w2)) so every vertical stem in Word 1 pairs 1-to-1 with an inverted vertical stem in Word 2 when rotated 180°.",
    parameters: [
      { name: "w1, w2", default_val: '"hope", "faith"', purpose: "Input strings for the 0° and 180° ambigram readings." },
    ],
    code_example: `plan = cal_solve_word_plan("dream", "magic");`,
    example_models: ["ambigram"],
  },
  {
    id: "ks_s_n_dual_2d",
    name: "ks_s_n_dual_2d",
    kind: "OpenSCAD 2D Kinetic Dual-Letter Glyph Module",
    library: "models/kinetic_sign/kinetic_sign.scad",
    prefix_meaning: "ks_ = Planetary Kinetic Sign Engine",
    signature: "module ks_s_n_dual_2d(sz = 22.0)",
    short_summary:
      "Point-symmetric 2D glyph profile that reads as uppercase 'S' at 0° and transforms into lowercase 'n' when rotated 90° by the 3:2 planetary gear stage.",
    eli5:
      "A clever single letter shape that looks like a capital S upright, and turns into a lowercase n when a planetary gear rotates it sideways by 90°!",
    detailed_explanation:
      "Engineered with 180° point symmetry and a horizontal central spine so a -90° world rotation imparted by the 24T-sun / 16T-planet epicyclic gear train rotates the S-spine into the top arch of a lowercase 'n'.",
    parameters: [
      { name: "sz", default_val: "22.0 mm", purpose: "Bounding box height/width of the dual-reading glyph." },
    ],
    code_example: `linear_extrude(height = 2.4) ks_s_n_dual_2d(sz = 22.0);`,
    example_models: ["kinetic_sign"],
  },
  {
    id: "isPointInVaultedCoreCell",
    name: "isPointInVaultedCoreCell",
    kind: "Browser JavaScript 3D Mesh Builder Function",
    library: "site/js/mesh-builder.js",
    prefix_meaning: "Browser WebGL / Binary .STL Generator Utility",
    signature: "function isPointInVaultedCoreCell(x, y, z, coreSpec)",
    short_summary:
      "Analytic 3D point-in-cell predicate that carves 50.9°-vaulted honeycomb, isogrid, ortho_rib, diamond_truss, and radial_web cells into browser-generated .STL meshes.",
    eli5:
      "The web browser's built-in honeycomb carver—as your browser builds a custom 3D ambigram .STL file, this function scoops out pyramid-roofed cells from the base to save filament.",
    detailed_explanation:
      "Mirrors fdm_structural_core_cutter in pure JavaScript so custom 3D ambigrams exported directly from the browser include the exact same support-free 51° pyramidal structural core as OpenSCAD CLI exports.",
    parameters: [
      { name: "x, y, z", default_val: "0, 0, 1.2", purpose: "3D voxel/vertex coordinate inside the base plinth." },
      { name: "coreSpec", default_val: '{ mode: "isogrid", ... }', purpose: "Precomputed whole-cell centers, radii, prism wall height, and cone slope." },
    ],
    code_example: `if (isPointInVaultedCoreCell(px, py, pz, coreSpec)) continue;`,
    example_models: ["ambigram"],
  },
  {
    id: "analyze_mesh",
    name: "analyze_mesh",
    kind: "Python 3D Triangle Mesh & DFM Validator Function",
    library: "scripts/scad_utils.py",
    prefix_meaning: "Python Automated DFM & Topology Inspector",
    signature: "def analyze_mesh(triangles: Sequence[Triangle], overhang_deg: float = 50.0) -> MeshMetrics",
    short_summary:
      "Inspects binary/ASCII .STL triangle meshes to compute watertight 2-manifold topology, connected shell count, Z=0 bed area, steep overhang area, and magnet floor septum thickness.",
    eli5:
      "An automated X-ray inspector that checks a 3D model file to make sure it has no leaks, sits flat on the print bed, needs no messy support scaffolding, and won't poke holes through thin floors.",
    detailed_explanation:
      "Counts directed half-edges to verify open_edges == 0 and non_manifold_edges == 0, runs Union-Find over vertices to verify shells == 1, integrates signed tetrahedron volumes for volume_cm3, sums triangles with nz < -0.6428 for steep_overhang_mm2, and ray-casts upward from underside magnet cones to verify min_cavity_roof_mm >= 0.60 mm.",
    parameters: [
      { name: "triangles", default_val: "parse_stl(path)", purpose: "List of 3D Triangle(normal, v1, v2, v3) tuples." },
      { name: "overhang_deg", default_val: "50.0°", purpose: "Threshold angle from vertical beyond which downward triangles count as steep overhang." },
    ],
    code_example: `metrics = analyze_mesh(parse_stl(stl_path))
assert metrics.is_watertight and metrics.shells == 1`,
    example_models: ["golden_snitch", "ambigram", "kinetic_sign"],
  },
  {
    id: "verify_keyhole_lip_mesh",
    name: "verify_keyhole_lip_mesh",
    kind: "Python 3D Keyhole Retaining-Lip Auditor",
    library: "scripts/scad_utils.py",
    prefix_meaning: "Python 3D Hardware Mount Verification Utility",
    signature: "def verify_keyhole_lip_mesh(triangles: Sequence[Triangle]) -> tuple[bool, float, float, str]",
    short_summary:
      "Inspects compiled 3D triangles around er_keyhole_thru slots to verify >= 12.0 mm² of retaining-lip shelf at z = 1.3..1.75 mm and 0.0 mm² of eroded Z=0 floor.",
    eli5:
      "A safety inspector that checks the 3D keyhole slot on the back of a wall plaque to make sure the plastic ledge holding the wall screw wasn't accidentally cut away.",
    detailed_explanation:
      "Prevents rear WLED channels, 3M Command-strip pockets, or structural core cells from overlapping a keyhole and erasing its Z = 0 screw-retaining lip.",
    parameters: [
      { name: "triangles", default_val: "parse_stl(path)", purpose: "Compiled 3D mesh triangles of the plaque or bracket." },
    ],
    code_example: `ok, lip_area, eroded_area, msg = verify_keyhole_lip_mesh(parse_stl(stl_path))`,
    example_models: ["er01_lcars_wall_header_tile", "er02_msd_starship_cutaway_plaque"],
  },
  {
    id: "verify_virtual_sprue_snip",
    name: "verify_virtual_sprue_snip",
    kind: "Python Multi-Part Assembly Auditor",
    library: "scripts/audit_gadget_usability.py",
    prefix_meaning: "Python Virtual Post-Print Sprue-Snip Simulator",
    signature: "def verify_virtual_sprue_snip(runner, scad_path, out_dir)",
    short_summary:
      "Recompiles sprue-connected models with st_breakaway_sprue neutralized and verifies every separated component is watertight and rests flat on Z = 0.",
    eli5:
      "A computer test that virtually snips the breakaway tab between moving parts to prove the dial or slider is truly separate and won't print glued together.",
    detailed_explanation:
      "Proves that Part A (stationary base) and Part B (rotary dial or dovetail slider) are genuinely separate moving components that will not fuse together or float above the build plate once the user snips the sprue.",
    parameters: [
      { name: "runner, scad_path", default_val: "OpenSCADRunner, Path", purpose: "OpenSCAD runner and target .scad model file." },
    ],
    code_example: `ok, num_parts, msg = verify_virtual_sprue_snip(runner, scad_path, tmp_dir)`,
    example_models: ["st07_universal_translator_pen_dock", "st25_bridge_status_door_slider"],
  },
  {
    id: "normalize_single_color_3mf",
    name: "normalize_single_color_3mf",
    kind: "Python .3MF Single-Color XML Normalizer",
    library: "scripts/scad_utils.py",
    prefix_meaning: "Python Bambu Studio .3MF Purity Utility",
    signature:
      "def normalize_single_color_3mf(threemf_path: Path, color_name: str, color_hex: str, object_name: str) -> bool",
    short_summary:
      "Rewrites 3D/3dmodel.model inside a .3MF archive so <basematerials id=\"1\"> contains strictly 1 filament color and zero per-triangle material overrides.",
    eli5:
      "A file scrubber that cleans up hidden leftover color tags inside a .3MF file so your 3D printer knows each file is 100% one single color and doesn't waste plastic printing a purge tower.",
    detailed_explanation:
      "Eliminates OpenSCAD's default #9DCB51 negative-CSG green bleed on cut faces so single-color .3MF files never trigger an unwanted AMS Prime Tower in Bambu Studio.",
    parameters: [
      { name: "threemf_path", default_val: "Path", purpose: "Path to the exported .3mf file." },
      { name: "color_name, color_hex", default_val: '"LCARS Gold", "#f59e0b"', purpose: "Exact filament display label and #RRGGBB hex code." },
    ],
    code_example: `normalize_single_color_3mf(path, "LCARS Gold", "#f59e0b", "st07 - LCARS Gold")`,
    example_models: ["st07_universal_translator_pen_dock", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "inspect_3mf_colors",
    name: "inspect_3mf_colors",
    kind: "Python .3MF Color Purity Inspector",
    library: "scripts/scad_utils.py",
    prefix_meaning: "Python .3MF Material Table Verifier",
    signature: "def inspect_3mf_colors(threemf_path: Path) -> list[tuple[str, str]]",
    short_summary:
      "Parses a .3MF archive and verifies that it contains strictly 1 <base> material and zero per-triangle p1/p2/p3 color overrides.",
    eli5:
      "A color detector that opens a .3MF file and double-checks that strictly 1 filament color is inside.",
    eli5:
      "A file scrubber that cleans up hidden leftover color tags inside a .3MF file so your 3D printer knows each file is 100% one single color and doesn't waste plastic printing a purge tower.",
    detailed_explanation:
      "Used by test_validators.py and audit_and_fix_mechanisms.py to guarantee 100% single-color purity across all 600+ .3MF files in output/3mf/.",
    parameters: [
      { name: "threemf_path", default_val: "Path", purpose: "Path to the .3mf file to inspect." },
    ],
    code_example: `colors = inspect_3mf_colors(threemf_path)
assert len(colors) == 1`,
    example_models: ["st07_universal_translator_pen_dock", "golden_snitch"],
  },
  {
    id: "discover_scad_colors",
    name: "discover_scad_colors",
    kind: "Python Multi-Color Palette Discovery Utility",
    library: "scripts/scad_utils.py",
    prefix_meaning: "Python OpenSCAD Color Token Scanner",
    signature: "def discover_scad_colors(scad_path: Path) -> list[tuple[str, str, str]]",
    short_summary:
      "Parses all st_color(...) calls in a .scad model and returns ordered (slug, label, hex) filament color specs for automated per-color .3MF export.",
    eli5:
      "Scans an OpenSCAD design file to make a shopping list of every filament color used in the model.",
    detailed_explanation:
      "Resolves named palette constants (ST_HULL_DARK, ST_LCARS_GOLD, etc.) and literal hex strings so render_scad.py and build_pages.py can export and package every color layer automatically.",
    parameters: [
      { name: "scad_path", default_val: "Path", purpose: "Path to the .scad source file." },
    ],
    code_example: `for slug, label, hex_code in discover_scad_colors(scad_path): ...`,
    example_models: ["er01_lcars_wall_header_tile", "na01_india_bengal_tiger_tricolor_face"],
  },
  {
    id: "lint_scad_source",
    name: "lint_scad_source",
    kind: "Python Static OpenSCAD Linter Utility",
    library: "scripts/scad_utils.py",
    prefix_meaning: "Python Static Code & Mechanism Linter",
    signature: "def lint_scad_source(scad_path: Path) -> list[str]",
    short_summary:
      "Statically checks .scad files for header banners, Customizer annotations, preview-aware $fa/$fs, co-extruded fused ratchets, and detent nub placement.",
    eli5:
      "A fast spell-checker for 3D CAD code that catches common mechanical mistakes (like glued-together gears or missing slider ranges) in less than a second.",
    detailed_explanation:
      "Runs in < 0.2 seconds across all 133 models via make lint to catch mechanical and Customizer regressions before 3D compilation.",
    parameters: [
      { name: "scad_path", default_val: "Path", purpose: "Path to the .scad file to lint." },
    ],
    code_example: `issues = lint_scad_source(scad_path)`,
    example_models: ["st01_combadge_mag_cable_clip", "er01_lcars_wall_header_tile"],
  },
  {
    id: "audit_and_fix_ring_bore_vs_center_cap",
    name: "audit_and_fix_ring_bore_vs_center_cap",
    kind: "Python Coaxial Bore De-confliction Auditor",
    library: "scripts/audit_and_fix_mechanisms.py",
    prefix_meaning: "Python Multi-Color Coaxial Grazing Auto-Fixer",
    signature: "def audit_and_fix_ring_bore_vs_center_cap(scad_text: str, apply_fix: bool = False)",
    short_summary:
      "Detects and auto-fixes polar rings of vertical through-bores that graze the outer base radius r1 of a central colored emitter crown.",
    eli5:
      "Makes sure a circle of pen-holder holes doesn't accidentally nip the edge of a colored center cap and mix two colors together.",
    detailed_explanation:
      "Ensures r1 <= r_ring - bore_d / 2 - 0.30 mm so vertical silo cutters never nick a secondary accent-color cap.",
    parameters: [
      { name: "scad_text, apply_fix", default_val: "str, False", purpose: "OpenSCAD source text and auto-repair flag." },
    ],
    code_example: `issues, fixes, new_text = audit_and_fix_ring_bore_vs_center_cap(text, apply_fix=True)`,
    example_models: ["st07_universal_translator_pen_dock"],
  },
  {
    id: "build_3mf_zip_bundle",
    name: "build_3mf_zip_bundle",
    kind: "Python All-.3MF + README.md ZIP Packager",
    library: "scripts/scad_utils.py",
    prefix_meaning: "Python 1-Click Bambu Studio Print Pack Builder",
    signature:
      "def build_3mf_zip_bundle(zip_out_path, guide_md_text, single_threemf_path, color_threemf_entries, guide_out_path=None)",
    short_summary:
      "Packages per-color .3MF files at the ZIP root, isolates the monolithic 1-color .3MF inside single_color/, and embeds README.md.",
    eli5:
      "Packs all the individual color .3MF files and an illustrated README.md instruction sheet into one neat .ZIP folder ready to drag-and-drop into Bambu Studio.",
    detailed_explanation:
      "Isolating the full 1-color .3MF inside single_color/<stem>.3mf ensures that selecting all .3MF files in the root folder and dragging them into Bambu Studio never creates duplicate overlapping meshes.",
    parameters: [
      { name: "zip_out_path", default_val: "Path", purpose: "Output <stem>_all_3mf.zip path." },
    ],
    code_example: `build_3mf_zip_bundle(zip_out, guide_md, full_3mf, color_entries)`,
    example_models: ["st07_universal_translator_pen_dock", "golden_snitch"],
  },
  {
    id: "FDM_NOZZLE_D",
    name: "FDM_NOZZLE_D",
    kind: "OpenSCAD Calibrated Printer Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_NOZZLE_D = 0.40;",
    short_summary: "Standard Bambu Lab brass/hardened-steel nozzle orifice diameter (0.40 mm).",
    eli5:
      "The width of the tiny metal tip (0.40 mm, about 4 sheets of paper thick) that squeezes out melted plastic—like the tip size on a frosting piping bag.",
    detailed_explanation:
      "Base unit for sizing structural perimeter walls as integer multiples of nozzle line width (1.20 mm = 3 loops; 1.60 mm = 4 loops).",
    parameters: [{ name: "FDM_NOZZLE_D", default_val: "0.40 mm", purpose: "Standard nozzle diameter." }],
    code_example: `wall_t = 4 * FDM_NOZZLE_D; // 1.60 mm`,
    example_models: ["st01_combadge_mag_cable_clip"],
  },
  {
    id: "FDM_LAYER_H",
    name: "FDM_LAYER_H",
    kind: "OpenSCAD Calibrated Printer Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_LAYER_H = 0.20;",
    short_summary: "Standard vertical Z layer thickness (0.20 mm per slice on Bambu 0.20 mm Standard profile).",
    eli5:
      "How thick each horizontal pancake slice of plastic is (0.20 mm—so 5 stacked layers equal 1 millimeter tall).",
    detailed_explanation:
      "Horizontal floors, magnet septums (>= 0.60 mm = 3 layers), and breakaway sprues (1.00 mm = 5 layers) are quantized to exact multiples of FDM_LAYER_H = 0.20 mm.",
    parameters: [{ name: "FDM_LAYER_H", default_val: "0.20 mm", purpose: "Standard Z layer height." }],
    code_example: `septum_h = 3 * FDM_LAYER_H; // 0.60 mm`,
    example_models: ["st01_combadge_mag_cable_clip", "er05_hex_isolator_acoustic_wall_tile"],
  },
  {
    id: "FDM_MIN_WALL_LIGHT",
    name: "FDM_MIN_WALL_LIGHT",
    kind: "OpenSCAD Wall Thickness Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_MIN_WALL_LIGHT = 1.20;",
    short_summary: "Minimum light decorative wall or compliant flexure thickness (1.20 mm = 3 × 0.40 mm nozzle loops).",
    eli5:
      "A thin-but-sturdy plastic wall made of 3 side-by-side lines of melted plastic (1.20 mm total).",
    detailed_explanation: "Used for thin buoyancy cups (gt13), filigree wings (golden_snitch), and compliant spring jaws.",
    parameters: [{ name: "FDM_MIN_WALL_LIGHT", default_val: "1.20 mm", purpose: "3-perimeter light wall thickness." }],
    code_example: `jaw_t = FDM_MIN_WALL_LIGHT;`,
    example_models: ["gt13_vice_flamingo_buoyancy_planter", "golden_snitch"],
  },
  {
    id: "FDM_MIN_WALL_STRUCTURAL",
    name: "FDM_MIN_WALL_STRUCTURAL",
    kind: "OpenSCAD Wall Thickness Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_MIN_WALL_STRUCTURAL = 1.60;",
    short_summary: "Minimum structural load-bearing wall & lattice rib thickness (1.60 mm = 4 × 0.40 mm nozzle loops).",
    eli5:
      "A strong load-bearing wall or honeycomb rib made of 4 side-by-side lines of melted plastic (1.60 mm total).",
    detailed_explanation: "Default rib thickness (rib_t = 1.60 mm) used by fdm_structural_core_cutter across all 5 lightweighting modes.",
    parameters: [{ name: "FDM_MIN_WALL_STRUCTURAL", default_val: "1.60 mm", purpose: "4-perimeter structural rib thickness." }],
    code_example: `rib_t = FDM_MIN_WALL_STRUCTURAL;`,
    example_models: ["er01_lcars_wall_header_tile", "st10_starfleet_headphone_hanger"],
  },
  {
    id: "FDM_ELEPHANT_CHAMFER",
    name: "FDM_ELEPHANT_CHAMFER",
    kind: "OpenSCAD First-Layer Relief Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_ELEPHANT_CHAMFER = 0.50;",
    short_summary: "Standard 0.50 mm 45° bottom chamfer height relieving Layer-1 elephant's-foot squish on Z = 0 bores.",
    eli5:
      "A tiny 45° bevel shaved around the bottom edge of a hole so the squished first layer of plastic ('elephant's foot') doesn't make the hole entrance too tight.",
    detailed_explanation: "Prevents first-layer squish from pinching precision Z = 0 bores, gears, and Cherry MX keycap cross stems.",
    parameters: [{ name: "FDM_ELEPHANT_CHAMFER", default_val: "0.50 mm", purpose: "Bottom 45° chamfer height." }],
    code_example: `chamfer_h = FDM_ELEPHANT_CHAMFER;`,
    example_models: ["er23_chief_engineer_6key_cherry_mx_macro_console", "kinetic_sign"],
  },
  {
    id: "FDM_CLEARANCE_PRESS",
    name: "FDM_CLEARANCE_PRESS",
    kind: "OpenSCAD Fit Clearance Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_CLEARANCE_PRESS = 0.12;",
    short_summary: "Calibrated per-side radial press-fit clearance (0.12 mm per side = 0.24 mm diametral) for permanent splines and dowels.",
    eli5:
      "A super-snug 0.12 mm gap where you push two parts together firmly with your thumb so they stay locked without glue.",
    detailed_explanation: "Used for carrier-fixed hex splines in kinetic_sign.scad and permanent alignment pins.",
    parameters: [{ name: "FDM_CLEARANCE_PRESS", default_val: "0.12 mm", purpose: "Per-side radial press-fit offset." }],
    code_example: `spline_r = nom_r - FDM_CLEARANCE_PRESS;`,
    example_models: ["kinetic_sign"],
  },
  {
    id: "FDM_CLEARANCE_SNUG",
    name: "FDM_CLEARANCE_SNUG",
    kind: "OpenSCAD Fit Clearance Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_CLEARANCE_SNUG = 0.20;",
    short_summary: "Calibrated per-side snug push-fit clearance (0.20 mm per side = 0.40 mm diametral) for removable tenons and dovetail couplers.",
    eli5:
      "A Goldilocks 0.20 mm gap—like two LEGO bricks—where parts slide together smoothly by hand and hold themselves in place by friction.",
    detailed_explanation: "Holds mating parts together by smooth friction without glue (e.g. Golden Snitch wing tenons).",
    parameters: [{ name: "FDM_CLEARANCE_SNUG", default_val: "0.20 mm", purpose: "Per-side snug slip-fit offset." }],
    code_example: `socket_w = tenon_w + 2 * FDM_CLEARANCE_SNUG;`,
    example_models: ["golden_snitch", "er01_lcars_wall_header_tile"],
  },
  {
    id: "FDM_CLEARANCE_SLIP",
    name: "FDM_CLEARANCE_SLIP",
    kind: "OpenSCAD Fit Clearance Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_CLEARANCE_SLIP = 0.25;",
    short_summary: "Calibrated per-side free-running rotary/sliding clearance (0.25 mm per side = 0.50 mm diametral) for axles, gears, and drawers.",
    eli5:
      "A loose 0.25 mm breathing-room gap around spinning axles and sliding drawers so they spin and glide freely without sticking.",
    detailed_explanation: "Used on st_rotary_ratchet_socket axle bores, st_dovetail_shutter_plate sliders, and planetary gear journals.",
    parameters: [{ name: "FDM_CLEARANCE_SLIP", default_val: "0.25 mm", purpose: "Per-side running/sliding clearance." }],
    code_example: `bore_r = post_r + FDM_CLEARANCE_SLIP;`,
    example_models: ["st07_universal_translator_pen_dock", "st25_bridge_status_door_slider", "kinetic_sign"],
  },
  {
    id: "FDM_CLEARANCE_HINGE",
    name: "FDM_CLEARANCE_HINGE",
    kind: "OpenSCAD Fit Clearance Constant",
    library: "lib/fdm_std.scad",
    prefix_meaning: "FDM_ = Fused Deposition Modeling Standard Library Constant",
    signature: "FDM_CLEARANCE_HINGE = 0.38;",
    short_summary: "Calibrated per-side print-in-place hinge gap (0.38 mm per side) preventing adjacent walls from fusing across layer lines.",
    eli5:
      "A wider 0.38 mm safety gap used for print-in-place hinges so neighboring walls don't melt together while printing.",
    detailed_explanation: "Used on print-in-place hinged doors (golden_snitch.scad) and hinged safety flip-covers (er24).",
    parameters: [{ name: "FDM_CLEARANCE_HINGE", default_val: "0.38 mm", purpose: "Per-side print-in-place hinge clearance." }],
    code_example: `door_gap = FDM_CLEARANCE_HINGE;`,
    example_models: ["golden_snitch", "er24_warp_core_ejection_prod_deploy_flip_cover"],
  },
  {
    id: "st_rounded_rect_2d",
    name: "st_rounded_rect_2d",
    kind: "OpenSCAD 2D BOSL2 Rounded Rectangle Module",
    library: "lib/startrek_lcars.scad (backed by BOSL2 rect())",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library; _2d = Two-Dimensional profile",
    signature: "module st_rounded_rect_2d(w, h, r = 3.0)",
    short_summary:
      "Centered 2D rectangle of width w and height h with corner fillet radius r clamped safely via BOSL2 rect([w, h], rounding = cr).",
    eli5:
      "Draws a flat 2D rectangle with smooth rounded corners using the BOSL2 library so sharp corners don't snag or peel up from the print bed.",
    detailed_explanation:
      "Delegates directly to BOSL2 rect([max(0.2, w), max(0.2, h)], rounding = min(r, min(w, h) * 0.48), $fn = 28) for fast 2D-first boolean extrusions.",
    parameters: [
      { name: "w, h", default_val: "80.0, 50.0 mm", purpose: "Outer X width and Y height of the 2D rectangle." },
      { name: "r", default_val: "3.0 mm", purpose: "Corner fillet radius in millimeters." },
    ],
    code_example: `linear_extrude(height = 6.0) st_rounded_rect_2d(80, 50, r = 4.0);`,
    example_models: ["st01_combadge_mag_cable_clip", "er01_lcars_wall_header_tile", "ecb10_gridfinity_starship_drawer_organizers"],
  },
  {
    id: "lint_scad_source",
    name: "lint_scad_source",
    kind: "Python Static OpenSCAD Code Linter Utility",
    library: "scripts/scad_utils.py",
    prefix_meaning: "lint_ = Static Source-Code Analysis & Standards Verification",
    signature: "def lint_scad_source(scad_path: Path) -> list[str]",
    short_summary:
      "Static source-code linter checking .scad files in <0.1s for header banners, preview-aware $fa/$fs, // [min:step:max] Customizer slider ranges, /* [Hidden] */ isolation, zero #/!/% debug modifiers, and registered st_color() tokens.",
    eli5:
      "A spell-checker for 3D CAD code that reads every .scad file in a blink to catch missing slider ranges, leftover debug flags, or slow settings before you even press render.",
    detailed_explanation:
      "Invoked via make lint (python3 scripts/validate_scad.py --lint-only). Enforces repository OpenSCAD coding, BOSL2, and MakerWorld/Customizer standards across all 145+ models without spawning an OpenSCAD process.",
    parameters: [
      { name: "scad_path", default_val: "Path('models/.../*.scad')", purpose: "Path to the .scad source file to inspect." },
    ],
    code_example: `issues = lint_scad_source(Path("models/startrek_gadgets/st10_starfleet_headphone_hanger.scad"))`,
    example_models: ["st10_starfleet_headphone_hanger", "ecb10_gridfinity_starship_drawer_organizers"],
  },
  {
    id: "discover_customizer_params",
    name: "discover_customizer_params",
    kind: "Python OpenSCAD Customizer Parser Utility",
    library: "scripts/scad_utils.py",
    prefix_meaning: "discover_ = Static AST / Metadata Discovery Utility",
    signature: "def discover_customizer_params(scad_path: Path) -> list[dict]",
    short_summary:
      "Extracts top-level OpenSCAD Customizer parameters grouped by /* [Section] */ tabs (excluding /* [Hidden] */) with default values, // [min:step:max] range options, and descriptions.",
    eli5:
      "Reads the special comments at the top of an OpenSCAD file and turns them into a neat table of user-adjustable sliders and dropdowns on the website.",
    detailed_explanation:
      "Implements the official OpenSCAD Customizer and Bambu MakerWorld comment grammar, stopping at the first module/function/geometry statement and omitting variables inside /* [Hidden] */.",
    parameters: [
      { name: "scad_path", default_val: "Path('models/.../*.scad')", purpose: "Path to the .scad file." },
    ],
    code_example: `params = discover_customizer_params(Path("models/ambigram/ambigram.scad"))`,
    example_models: ["ambigram", "kinetic_sign", "golden_snitch"],
  },
  {
    id: "parse_scad_header",
    name: "parse_scad_header",
    kind: "Python OpenSCAD Banner Metadata Parser",
    library: "scripts/scad_utils.py",
    prefix_meaning: "parse_ = Metadata Extraction Utility",
    signature: "def parse_scad_header(scad_path: Path) -> tuple[str, str]",
    short_summary:
      "Extracts (title, description) from the leading // ===... banner comment block of a .scad file for catalog cards and SEO metadata.",
    eli5:
      "Reads the title sign at the very top of a .scad file so the website and search engines know what the 3D model is called and what it does.",
    detailed_explanation:
      "Used by scripts/build_pages.py and lint_scad_source() to populate HTML <title>, Open Graph descriptions, Schema.org 3DModel JSON-LD, and catalog search indexes.",
    parameters: [
      { name: "scad_path", default_val: "Path('models/.../*.scad')", purpose: "Path to the .scad file." },
    ],
    code_example: `title, summary = parse_scad_header(Path("models/golden_snitch/golden_snitch.scad"))`,
    example_models: ["golden_snitch", "er01_lcars_wall_header_tile"],
  },
  {
    id: "discover_printable_variants",
    name: "discover_printable_variants",
    kind: "Python OpenSCAD Variant & Part Router Parser",
    library: "scripts/scad_utils.py",
    prefix_meaning: "discover_ = Static AST / Metadata Discovery Utility",
    signature: "def discover_printable_variants(scad_path: Path, explicit_parts = None, discover_modes: bool = False) -> list[tuple[str, list[str]]]",
    short_summary:
      "Discovers all printable part enum options (skipping part=\"assembly\") and *_mode generator variants from OpenSCAD Customizer comments.",
    eli5:
      "Automatically finds every separate printable piece (like a box's body, door, and wings) inside a single .scad file so the build script can export and test each piece on its own.",
    detailed_explanation:
      "Powers automated multi-part STL/3MF export and per-part Z = 0 DFM validation in scripts/render_scad.py and scripts/validate_scad.py.",
    parameters: [
      { name: "scad_path", default_val: "Path('models/.../*.scad')", purpose: "Path to the .scad file." },
      { name: "discover_modes", default_val: "True", purpose: "Expand *_mode enum parameters (such as ambigram_mode)." },
    ],
    code_example: `variants = discover_printable_variants(Path("models/golden_snitch/golden_snitch.scad"), discover_modes=True)`,
    example_models: ["golden_snitch", "kinetic_sign", "ambigram"],
  },
  {
    id: "ER_DIFFUSER_WHITE",
    name: "ER_DIFFUSER_WHITE",
    kind: "OpenSCAD Translucent WLED Diffuser Filament Constant",
    library: "lib/engineering_decor_lib.scad & lib/startrek_lcars.scad",
    prefix_meaning: "ER_ = Engineering Room Decor Constant",
    signature: 'ER_DIFFUSER_WHITE = "#f8fafc"; ER_DIFFUSER_H = 0.8;',
    short_summary:
      "Translucent filament layer color constant (#f8fafc) exported to <stem>_diffuser_white.3mf at 0.80 mm (4 solid rectilinear layers, 0% infill).",
    eli5:
      "A special milky-white color tag (0.8 mm = 4 thin layers) that prints like a frosted lampshade so LED lights glow smoothly instead of showing bright dots.",
    detailed_explanation:
      "At 0.20 mm layer height with 4 bottom/top shell layers in Bambu Studio, a 0.80 mm ER_DIFFUSER_WHITE window slices as 100% solid cross-ply rectilinear translucent shells with zero sparse infill lines blocking WS2812B/SK6812 pixels.",
    parameters: [
      { name: "ER_DIFFUSER_WHITE", default_val: '"#f8fafc"', purpose: "Hex color routed to <stem>_diffuser_white.3mf." },
      { name: "ER_DIFFUSER_H", default_val: "0.80 mm", purpose: "4-layer zero-infill translucent diffuser membrane thickness." },
    ],
    code_example: `st_color(ER_DIFFUSER_WHITE)
    linear_extrude(height = ER_DIFFUSER_H) st_lcars_pill_2d(48.0, 4.5);`,
    example_models: ["ecb01_lcars_desktop_control_deck", "ecb02_mini_warp_core_telemetry_lamp", "er08_warp_core_led_column_tower"],
  },
  {
    id: "er_led_strip_channel",
    name: "er_led_strip_channel",
    kind: "OpenSCAD 3D WLED Strip Trench Cutter Module",
    library: "lib/engineering_decor_lib.scad",
    prefix_meaning: "er_ = Engineering Room Decor Shared Library",
    signature: "module er_led_strip_channel(len = 100.0, strip_w = 12.4, depth = 3.0)",
    short_summary:
      "Carves a 12.4 mm wide × 3.0 mm deep trench for 5V WS2812B / SK6812 / COB addressable LED strips (10 mm PCB or 12 mm IP65).",
    eli5:
      "Cuts a neat recessed track on the back or bottom of a model where a standard peel-and-stick smart RGB LED strip presses right in.",
    detailed_explanation:
      "Subtracted on Z = 0 or rear bulkhead faces behind 0.80 mm ER_DIFFUSER_WHITE windows, kept strictly disjoint from er_keyhole_thru retaining lips.",
    parameters: [
      { name: "len", default_val: "100.0 mm", purpose: "Total length of the LED strip channel." },
      { name: "strip_w", default_val: "12.4 mm", purpose: "Width clearing both 10 mm bare PCBs and 12 mm IP65 silicone sleeves." },
      { name: "depth", default_val: "3.0 mm", purpose: "Recess depth housing LED packages and solder pads." },
    ],
    code_example: `er_led_strip_channel(len = 170.0, strip_w = 12.4, depth = 3.2);`,
    example_models: ["er01_lcars_wall_header_tile", "er12_deflector_dish_ambient_wall_lamp", "er17_computer_core_mac_mini_pedestal"],
  },
  {
    id: "st_wled_channel_vaulted",
    name: "st_wled_channel_vaulted",
    kind: "OpenSCAD 3D Zero-Overhang WLED Tunnel Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature: "module st_wled_channel_vaulted(len = 48.0, w = 4.2, h_wall = 1.2)",
    short_summary:
      "Self-supporting 48°-vaulted WLED wire and pixel channel on Z = 0 adding 0.0 mm² of steep overhang.",
    eli5:
      "Digs a hidden wire tunnel with a pointy 48° tent roof on the bottom of a gadget so LED wires hide cleanly underneath with zero saggy plastic.",
    detailed_explanation:
      "Uses a convex hull() of a vertical stadium prism and a 48° gabled apex so internal WLED wire channels print support-free and vent cleanly to the exterior.",
    parameters: [
      { name: "len, w", default_val: "48.0, 4.2 mm", purpose: "Channel length and width on Z = 0." },
      { name: "h_wall", default_val: "1.2 mm", purpose: "Vertical sidewall height before the 48° vault taper begins." },
    ],
    code_example: `st_wled_channel_vaulted(len = 56.0, w = 4.5, h_wall = 1.2);`,
    example_models: ["st09_hailing_frequency_mute_button", "st21_red_alert_pomodoro_dial"],
  },
  {
    id: "st_ntag215_sticker_recess",
    name: "st_ntag215_sticker_recess",
    kind: "OpenSCAD 3D NFC Tag Recess Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature: "module st_ntag215_sticker_recess(d = 19.0, depth = 0.55)",
    short_summary:
      "Shallow 0.55 mm × Ø19.0 mm underside recess on Z = 0 for NTAG215/NTAG213 NFC coin stickers (0.0 mm² steep overhang).",
    eli5:
      "A shallow coin-shaped dimple underneath a stand or badge where you stick a tap-to-pay style smart NFC sticker to trigger phone shortcuts with one tap.",
    detailed_explanation:
      "Because depth = 0.55 mm lies below the 0.60 mm first-bridge threshold in analyze_mesh(), it prints cleanly across 19–25 mm spans with zero support and instant smartphone NFC read range.",
    parameters: [
      { name: "d", default_val: "19.0 mm", purpose: "Sticker recess diameter (19.0 mm for 18 mm tag; 26.0 mm for 25 mm tag)." },
      { name: "depth", default_val: "0.55 mm", purpose: "Flush adhesive sticker recess depth." },
    ],
    code_example: `st_ntag215_sticker_recess(d = 19.0, depth = 0.55);`,
    example_models: ["ecb08_magnetic_lcars_marker_sprint_caddy", "er32_nfc_smart_home_engineering_tap_plaque", "st02_tricorder_magsafe_stand"],
  },
  {
    id: "st_iot_sensor_pocket_vaulted",
    name: "st_iot_sensor_pocket_vaulted",
    kind: "OpenSCAD 3D Support-Free IoT Sensor Bay Module",
    library: "lib/startrek_lcars.scad",
    prefix_meaning: "st_ = Star Trek LCARS Shared Library",
    signature: "module st_iot_sensor_pocket_vaulted(len = 16.5, w = 3.8, h_wall = 1.2)",
    short_summary:
      "Self-supporting 48°-vaulted underside/rear pocket for KY-003 Hall-effect sensors, reed switches, DS18B20 probes, and microswitches.",
    eli5:
      "A support-free sensor garage with a 48° tent roof where tiny magnetic, temperature, or click switches tuck inside your 3D print.",
    detailed_explanation:
      "Carves an externally vented 48°-roofed sensor bay (0.0 mm² overhang, shells == 1) aligned with embedded magnets or mechanical levers for ESPHome / Home Assistant telemetry.",
    parameters: [
      { name: "len, w, h_wall", default_val: "16.5, 3.8, 1.2 mm", purpose: "Sensor body envelope and vertical wall height." },
    ],
    code_example: `st_iot_sensor_pocket_vaulted(len = 18.0, w = 4.2, h_wall = 1.4);`,
    example_models: ["er33_magnetic_secret_hatch_inspection_vault", "st21_red_alert_pomodoro_dial", "st24_warp_factor_fidget_throttle"],
  },
  {
    id: "_fdm_cell_zone_h",
    name: "_fdm_cell_zone_h",
    kind: "OpenSCAD Multi-Tier Zone Depth Function",
    library: "lib/fdm_std.scad",
    prefix_meaning: "_fdm_ = Internal Fused Deposition Modeling Standard Library helper",
    signature: "function _fdm_cell_zone_h(cx, cy, r_bound, zones, default_h)",
    short_summary:
      "Evaluates 5-element per-zone vertical height overrides [zx, zy, zw, zd, zh] so thick plinths carve deep 4.8–10.5 mm ribs while thin rotors carve 1.7 mm vaults.",
    eli5:
      "Checks how tall the plastic is right above each honeycomb room so thick pedestals get extra-deep rooms (up to 10.5 mm) while thin dials get shallow rooms (1.7 mm).",
    detailed_explanation:
      "Samples all 9 boundary points of a candidate cell against zones = [..., [zx, zy, zw, zd, zh]] and returns the safe minimum vault height across the cell footprint, eliminating heavy solid bottom bricks without piercing shallow cavities.",
    parameters: [
      { name: "cx, cy, r_bound", default_val: "0, 0, r_cell", purpose: "Candidate cell center and circumradius." },
      { name: "zones, default_h", default_val: "[], 3.4 mm", purpose: "Zone list (with optional 5th height element zh) and fallback height." },
    ],
    code_example: `h_cell = _fdm_cell_zone_h(cx, cy, r_cell, zones, h);`,
    example_models: ["ecb01_lcars_desktop_control_deck", "ecb09_wall_mounted_tablet_telemetry_frame", "st14_borg_alcove_mag_parts_tray"],
  },
  {
    id: "generate_3mf_guide_markdown",
    name: "generate_3mf_guide_markdown",
    kind: "Python .3MF Print-Pack & IoT Wiring Guide Generator",
    library: "scripts/scad_utils.py",
    prefix_meaning: "generate_ = Automated Documentation Builder",
    signature: "def generate_3mf_guide_markdown(scad_path, model_id, title, description, ...) -> str",
    short_summary:
      "Generates the tailored README.md inside every <stem>_all_3mf.zip with AMS slot tables, mechanical assembly steps, and WLED/OLED/NFC/ESPHome GPIO pinouts.",
    eli5:
      "Automatically writes a custom instruction booklet inside every download ZIP—including which wire goes to which ESP32 pin when a model has LEDs or smart sensors!",
    detailed_explanation:
      "Inspects .scad source keywords (ER_DIFFUSER_WHITE, SSD1306 OLED, NTAG215 NFC, BME280, INMP441, TTP223, KW12-3, KY-003, DS18B20, VL53L0X, EC11) and emits step-by-step Bambu Studio import and DIY electronics wiring guides.",
    parameters: [
      { name: "scad_path, model_id", default_val: "Path, str", purpose: "Source .scad file and catalog model identifier." },
    ],
    code_example: `md = generate_3mf_guide_markdown(scad_path, model_id, title, desc, "default", "Default", ...)`,
    example_models: ["ecb01_lcars_desktop_control_deck", "er15_daystrom_raspberry_pi_lcars_server_bay", "st09_hailing_frequency_mute_button"],
  },
  {
    id: "dom_superformula_2d",
    name: "dom_superformula_2d",
    kind: "OpenSCAD 2D Botanical Superformula Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: "module dom_superformula_2d(r = 20.0, m = 6, n1 = 2.5, n2 = 4.0, n3 = 4.0, a = 1.0, b = 1.0, steps = 96)",
    short_summary:
      "Evaluates Johan Gielis's Botanical Superformula to draw smooth flowers, pumpkins, acorns, snowflakes, and scalloped grotto shells.",
    eli5:
      "A circle recipe with three simple knobs: m picks how many petals or pumpkin ribs you want, n1 pinches or puffs the sides, and n2/n3 rounds or sharpens the tips.",
    detailed_explanation:
      "Computes polar radius rho(theta) = r * (|cos(m*theta/4)/a|^n2 + |sin(m*theta/4)/b|^n3)^(-1/n1) around 360 degrees. Used directly for 2D medallions and stacked in 3D inside dom_organic_ribbed_vessel_3d.",
    parameters: [
      { name: "r", default_val: "20.0 mm", purpose: "Nominal base radius of the botanical shape." },
      { name: "m", default_val: "6", purpose: "Rotational symmetry / number of petals, lobes, or ribs." },
      { name: "n1", default_val: "2.5", purpose: "Pinch vs. puff exponent (small = spiky star, large = plump gourd)." },
      { name: "n2, n3", default_val: "4.0, 4.0", purpose: "Cosine/sine tip fullness exponents." },
    ],
    code_example: `linear_extrude(height = 3.0)\n    dom_superformula_2d(r = 36.0, m = 8, n1 = 3.5, n2 = 5.0, n3 = 5.0);`,
    example_models: ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "ce02_halloween_jack_o_lantern_planetary_treat_vault", "ce06_eid_crescent_fanous_charity_coin_lantern"],
  },
  {
    id: "dom_bezier_petal_2d",
    name: "dom_bezier_petal_2d",
    kind: "OpenSCAD 2D Cubic Bézier Petal & Leaf Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: "module dom_bezier_petal_2d(len = 24.0, w = 12.0, sway = 0.0, tip_pinch = 0.25, steps = 20)",
    short_summary:
      "Draws a closed 2D botanical petal, leaf, maple samara wing, or swaying wheat blade using paired 4-point Cubic Bézier S-curves.",
    eli5:
      "Bends two smooth lines from a wide leaf base to a pointed tip using invisible magnet handles—and adds optional wind sway so leaves curve gracefully.",
    detailed_explanation:
      "Constructs left and right Cubic Bézier splines from [0, 0] to [sway, len] with wide belly control points and narrow tip-pinch handles.",
    parameters: [
      { name: "len, w", default_val: "24.0, 12.0 mm", purpose: "Total petal length and maximum belly width." },
      { name: "sway", default_val: "0.0 mm", purpose: "Lateral tip deflection for wind-blown S-curves." },
      { name: "tip_pinch", default_val: "0.25", purpose: "Upper control-handle narrowing ratio." },
    ],
    code_example: `linear_extrude(height = 2.4)\n    dom_bezier_petal_2d(len = 28.0, w = 13.0, sway = 3.5, tip_pinch = 0.24);`,
    example_models: ["ce01_diwali_rangoli_floating_lotus_diya_coaster", "sp01_vernal_bloom_seed_starter", "au03_autumn_maple_samara_coaster_set"],
  },
  {
    id: "dom_bezier_wave_ribbon_2d",
    name: "dom_bezier_wave_ribbon_2d",
    kind: "OpenSCAD 2D Sinusoidal Ogee Wave Ribbon Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: "module dom_bezier_wave_ribbon_2d(span = 40.0, thickness = 3.2, amp = 3.5, waves = 1.5, steps = 36)",
    short_summary:
      "Generates an undulating 2D wave, vine, or aurora ribbon with rounded endcaps.",
    eli5:
      "Draws a smooth, wavy ribbon—like a rippling river current, aurora borealis curtain, or woven basket vine—instead of a stiff straight bar.",
    detailed_explanation:
      "Hulls consecutive circles along a sinusoidal centerline y(x) = amp * sin(u * waves * 360) for smooth constant-thickness curves.",
    parameters: [
      { name: "span, thickness", default_val: "40.0, 3.2 mm", purpose: "Horizontal span and ribbon stroke width." },
      { name: "amp, waves", default_val: "3.5 mm, 1.5", purpose: "Wave crest amplitude and number of full wave cycles." },
    ],
    code_example: `linear_extrude(height = 2.2)\n    dom_bezier_wave_ribbon_2d(span = 46.0, thickness = 3.0, amp = 3.2, waves = 1.5);`,
    example_models: ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "wi01_winter_solstice_aurora_tea_light_luminary", "su03_summer_tide_clock_lunar_coaster"],
  },
  {
    id: "dom_logarithmic_spiral_2d",
    name: "dom_logarithmic_spiral_2d",
    kind: "OpenSCAD 2D Golden / Logarithmic Growth Spiral Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: "module dom_logarithmic_spiral_2d(r_start = 1.5, growth = 0.17, max_ang = 540, thickness = 1.6, steps = 42)",
    short_summary:
      "Draws nature's self-similar exponential growth spiral r(theta) = r0 * e^(b*theta) for fern fiddleheads, nautilus shells, and curling squirrel tails.",
    eli5:
      "Grows a spiral by a percentage on every turn (instead of a fixed roll-of-tape gap) so inner coils nest tightly and outer turns sweep wide open.",
    detailed_explanation:
      "Converts growth factor b to base-10 pow(10, b * 0.434294 * rad) with tapering stroke width from core to outer tip.",
    parameters: [
      { name: "r_start", default_val: "1.5 mm", purpose: "Inner starting radius at theta = 0." },
      { name: "growth", default_val: "0.17", purpose: "Exponential growth rate b (0.17 ≈ Golden Ratio Fibonacci spiral)." },
      { name: "max_ang", default_val: "540°", purpose: "Total angular sweep in degrees." },
    ],
    code_example: `linear_extrude(height = 3.0)\n    dom_logarithmic_spiral_2d(r_start = 1.6, growth = 0.17, max_ang = 540, thickness = 1.6);`,
    example_models: ["sp01_vernal_bloom_seed_starter", "au02_autumn_harvest_acorn_seed_bird_feeder", "su03_summer_tide_clock_lunar_coaster"],
  },
  {
    id: "dom_catenary_arch_2d",
    name: "dom_catenary_arch_2d",
    kind: "OpenSCAD 2D Self-Supporting Catenary Arch Profile",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: "module dom_catenary_arch_2d(w = 40.0, h_rect = 8.0, steps = 28)",
    short_summary:
      "2D upside-down hanging-chain / cosine-ogee archway profile whose local crown overhang stays <= 44° from vertical.",
    eli5:
      "A natural cave archway shaped like an upside-down hanging necklace chain so a 3D printer can build the roof in mid-air without any support pillars.",
    detailed_explanation:
      "Shapes the arch crown via z = h_rect + 0.54*w*(0.62*sin(ang) + 0.38*sin^2(ang)), guaranteeing 0.0 mm² of steep overhang.",
    parameters: [
      { name: "w", default_val: "40.0 mm", purpose: "Horizontal opening width of the archway." },
      { name: "h_rect", default_val: "8.0 mm", purpose: "Vertical sidewall height before the catenary arch curves inward." },
    ],
    code_example: `dom_catenary_arch_2d(w = 48.0, h_rect = 8.0);`,
    example_models: ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "ce01_diwali_rangoli_floating_lotus_diya_coaster"],
  },
  {
    id: "dom_catenary_arch_window_3d",
    name: "dom_catenary_arch_window_3d",
    kind: "OpenSCAD 3D Support-Free Cutaway Window Cutter",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _3d = Three-Dimensional solid/cutter",
    signature: "module dom_catenary_arch_window_3d(w = 44.0, d_cut = 40.0, h_rect = 8.0, flare = 1.08)",
    short_summary:
      "3D negative boolean cutter that opens the front (-Y) wall of a hollow vessel with a flared catenary archway to reveal an internal diorama.",
    eli5:
      "Carves a curved cave window into the front of a hollow seasonal print so you can see the miniature story inside—with zero sagging plastic at the top.",
    detailed_explanation:
      "Extrudes dom_catenary_arch_2d along the Y axis with an optional outward entrance flare so light reaches the interior miniature sculpture.",
    parameters: [
      { name: "w, d_cut", default_val: "44.0, 40.0 mm", purpose: "Archway width and Y-axis cut depth." },
      { name: "h_rect", default_val: "8.0 mm", purpose: "Vertical lower wall height before the catenary crown." },
    ],
    code_example: `difference() {\n    outer_vessel();\n    translate([0, -30, 4.8]) dom_catenary_arch_window_3d(w = 52, d_cut = 38, h_rect = 8.0);\n}`,
    example_models: ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy", "ce02_halloween_jack_o_lantern_planetary_treat_vault", "ce05_christmas_hearth_advent_countdown_tea_light_carousel"],
  },
  {
    id: "dom_organic_ribbed_vessel_3d",
    name: "dom_organic_ribbed_vessel_3d",
    kind: "OpenSCAD 3D Doubly-Curved Gourd / Egg / Chalice Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _3d = Three-Dimensional solid",
    signature: "module dom_organic_ribbed_vessel_3d(r = 36.0, h = 28.0, lobes = 12, n1 = 3.0, n2 = 4.5, belly_bulge = 5.0, flare = 0.78, twist = 18.0, bands = 6)",
    short_summary:
      "Constructs a 3D doubly-curved ribbed vessel by stacking Gielis superformula bands along a sinusoidal vertical meridian bulge with helical twist.",
    eli5:
      "Stacks and twists flower-shaped rings from bottom to top while puffing out the middle belly—turning flat code into a real ribbed pumpkin, acorn, lantern dome, or Easter egg.",
    detailed_explanation:
      "Overlaps bands of linear_extrude(..., twist, scale) over dom_superformula_2d where radius follows r - belly_bulge*(1 - sin(u*165 + 15)), yielding a single watertight 2-manifold shell (shells == 1) with zero steep overhang.",
    parameters: [
      { name: "r, h", default_val: "36.0, 28.0 mm", purpose: "Maximum equator radius and total vertical height." },
      { name: "lobes", default_val: "12", purpose: "Number of Gielis ribs/flutes around the perimeter." },
      { name: "belly_bulge", default_val: "5.0 mm", purpose: "Radial sinusoidal meridian swell from base to waist." },
      { name: "twist", default_val: "18.0°", purpose: "Total helical twist angle from Z = 0 to z = h." },
    ],
    code_example: `dom_organic_ribbed_vessel_3d(r = 52.0, h = 38.0, lobes = 12, n1 = 3.2, n2 = 4.8, belly_bulge = 6.5, flare = 0.68, twist = 10.0);`,
    example_models: ["ce02_halloween_jack_o_lantern_planetary_treat_vault", "ce06_eid_crescent_fanous_charity_coin_lantern", "ce08_easter_blooming_egg_petal_planter_vault", "au02_autumn_harvest_acorn_seed_bird_feeder"],
  },
  {
    id: "dom_organic_cornucopia_wall_3d",
    name: "dom_organic_cornucopia_wall_3d",
    kind: "OpenSCAD 3D S-Curved Horn-of-Plenty Wall Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _3d = Three-Dimensional solid",
    signature: "module dom_organic_cornucopia_wall_3d(len = 96.0, h = 42.0, wall_t = 7.8, arch_rise = 14.0, sway = 5.5, twist = 10.0, lobes = 10)",
    short_summary:
      "Sculpts a curved Horn-of-Plenty side wall by sweeping Gielis-ribbed ovoid arches along a rising, swaying S-curve spline.",
    eli5:
      "Sweeps ribbed oval rings along a rising S-curve to form a natural woven Horn-of-Plenty wall instead of a flat rectangular napkin slab.",
    detailed_explanation:
      "Replaces boxy rectangular caddy walls with 5 hulled Gielis superformula segments that rise in Z and sway in Y while tapering toward the horn tail.",
    parameters: [
      { name: "len, h, wall_t", default_val: "96.0, 42.0, 7.8 mm", purpose: "Wall span, base height, and woven rib thickness." },
      { name: "arch_rise, sway", default_val: "14.0, 5.5 mm", purpose: "Central vertical arch rise and lateral S-curve sway." },
    ],
    code_example: `dom_organic_cornucopia_wall_3d(len = 100.0, h = 40.0, wall_t = 7.8, arch_rise = 14.0, sway = 5.6, twist = 10.0);`,
    example_models: ["ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy"],
  },
  {
    id: "dom_organic_flame_spire_3d",
    name: "dom_organic_flame_spire_3d",
    kind: "OpenSCAD 3D Helical Flame & Botanical Sprout Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _3d = Three-Dimensional solid",
    signature: "module dom_organic_flame_spire_3d(r_base = 5.5, h = 16.0, twist = 54.0, lobes = 4)",
    short_summary:
      "Extrudes a 4-lobed Gielis superformula profile with a 54° helical twist and tapered tip to form a flickering candle flame or curling leaf sprout.",
    eli5:
      "Twists a 4-petal flower profile as it climbs to a point so a 3D-printed candle flame or plant sprout looks like it's flickering in the breeze instead of sitting like a traffic cone.",
    detailed_explanation:
      "Stacks a flared base cushion and a twisted linear_extrude(..., twist = twist, scale = 0.12) over dom_superformula_2d(m = lobes).",
    parameters: [
      { name: "r_base, h", default_val: "5.5, 16.0 mm", purpose: "Flame base radius and vertical height." },
      { name: "twist, lobes", default_val: "54.0°, 4", purpose: "Helical twist angle and flame tongue count." },
    ],
    code_example: `dom_organic_flame_spire_3d(r_base = 5.5, h = 17.5, twist = 58.0, lobes = 4);`,
    example_models: ["ce01_diwali_lotus_diya_rangoli_wled_turret", "ce04_hanukkah_menorah_dreidel_carousel_luminary", "sp01_vernal_blooming_iris_planter"],
  },
  {
    id: "dom_superformula_preset_2d",
    name: "dom_superformula_preset_2d",
    kind: "OpenSCAD Named Superformula Preset Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: 'module dom_superformula_preset_2d(preset = "starfish", r = 24.0, steps = 96)',
    short_summary:
      "Draws a 2D Johan Gielis Superformula profile by human-friendly preset name ('starfish', 'diatom', 'orchid', 'lotus', 'scallop', 'pumpkin', 'snowflake').",
    eli5:
      "Instead of memorizing math exponents, you just type a word like 'starfish' or 'orchid' and it draws that exact natural curve at your chosen size.",
    detailed_explanation:
      "Looks up calibrated (m, n1, n2, n3, a, b) tuples via dom_superformula_spec(preset) and delegates to dom_superformula_2d.",
    parameters: [
      { name: "preset", default_val: '"starfish"', purpose: "Named botanical or marine preset ID." },
      { name: "r", default_val: "24.0 mm", purpose: "Outer scaling radius in millimeters." },
    ],
    code_example: `linear_extrude(height = 4.0)\n    dom_superformula_preset_2d(preset = "starfish", r = 34.0);`,
    example_models: ["bf01_gielis_starfish_planetary_spinner_bit_dock", "bf04_turing_coral_labyrinth_worry_slider_pad", "bf05_radiolarian_diatom_superformula_macro_dial"],
  },
  {
    id: "mech_superformula_dial_pair",
    name: "mech_superformula_dial_pair",
    kind: "OpenSCAD 2-Part Snap-Fit Superformula Click-Wheel Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "mech_ = Layer-3 Compliant Mechanism Composite",
    signature: "module mech_superformula_dial_pair(rotor_cx = 80.0, base_z = 5.8, rotor_r = 35.0, rotor_h = 4.6, ratchet_teeth = 18, m = 5, n1 = 0.72, n2 = 1.7, n3 = 1.7)",
    short_summary:
      "Generates a complete 2-part snap-fit Gielis Superformula click-wheel assembly: stationary split-fork axle + J-loop click pawls at (0,0), breakaway sprue, and side-by-side superformula rotor at (rotor_cx, 0, 0).",
    eli5:
      "A 1-line click-wheel builder: it prints the base axle and the starfish/flower thumb wheel side-by-side on the bed with a tiny breakaway tab so you just snip, snap together, and spin!",
    detailed_explanation:
      "Follows Law #1 of Functional Gadget Verification: Part A houses st_rotary_axle_post and 3 tangential st_click_pawl_2d flexures, while Part B sits on Z = 0 at x = rotor_cx with an internal ratchet ring and 45° snap-catch counterbore.",
    parameters: [
      { name: "rotor_cx", default_val: "80.0 mm", purpose: "X coordinate of the side-by-side Part B rotor on Z = 0." },
      { name: "rotor_r, ratchet_teeth", default_val: "35.0 mm, 18", purpose: "Outer superformula wheel radius and click teeth per revolution." },
      { name: "m, n1, n2, n3", default_val: "5, 0.72, 1.7, 1.7", purpose: "Johan Gielis Superformula lobe count and pinch/puff exponents." },
    ],
    code_example: `mech_superformula_dial_pair(rotor_cx = 84.0, base_z = 5.8, rotor_r = 35.0, ratchet_teeth = 18, m = 5, n1 = 0.72);`,
    example_models: ["bf01_gielis_starfish_planetary_spinner_bit_dock", "bf05_radiolarian_diatom_superformula_macro_dial", "rf05_hero_morph_dial_desk_spinner"],
  },
  {
    id: "dom_phyllotaxis_layout",
    name: "dom_phyllotaxis_layout",
    kind: "OpenSCAD 137.5° Sunflower Golden-Angle Layout Operator",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Layout Operator",
    signature: "module dom_phyllotaxis_layout(count = 34, r_max = 30.0, r_start = 4.0, divergence_deg = 137.50776)",
    short_summary:
      "Places child geometry at Helmut Vogel's 137.508° Golden-Angle sunflower spiral coordinates (r_n = c * sqrt(n), theta_n = n * 137.508°).",
    eli5:
      "Arranges any shape (like seed cups, air vents, or massage bumps) in the exact spiral pattern of a sunflower so everything packs evenly with zero empty spokes.",
    detailed_explanation:
      "Iterates i = 0..count-1 and translates child modules to dom_phyllotaxis_pts(count, r_max, r_start, divergence_deg).",
    parameters: [
      { name: "count, r_max", default_val: "34, 30.0 mm", purpose: "Total number of spiral nodes and outer boundary radius." },
      { name: "divergence_deg", default_val: "137.50776°", purpose: "Golden Angle (360° / phi^2) turn step between nodes." },
    ],
    code_example: `dom_phyllotaxis_layout(count = 21, r_max = 28.0) sphere(r = 2.0, $fn = 20);`,
    example_models: ["bf02_phyllotaxis_sunflower_acupressure_gyro_caddy", "sp03_fibonacci_seed_propagation_station"],
  },
  {
    id: "dom_phyllotaxis_acupressure_pad_3d",
    name: "dom_phyllotaxis_acupressure_pad_3d",
    kind: "OpenSCAD 3D Sunflower Acupressure Thumb Pad Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _3d = Three-Dimensional solid",
    signature: "module dom_phyllotaxis_acupressure_pad_3d(count = 34, r_max = 31.0, bump_r = 2.3, bump_h = 1.8, divergence_deg = 137.50776)",
    short_summary:
      "Builds a 3D sunflower acupressure massage array of self-supporting rounded domes arranged along the 137.508° Golden-Angle spiral.",
    eli5:
      "Covers a thumb wheel with 34 smooth, rounded massage bumps packed like sunflower seeds—giving your thumb a soothing textured roller with zero sharp points.",
    detailed_explanation:
      "Places truncated conical/domed bosses at Vogel phyllotaxis coordinates with <=45° flank slopes so every bump prints cleanly without supports.",
    parameters: [
      { name: "count, r_max", default_val: "34, 31.0 mm", purpose: "Number of acupressure domes and outer array radius." },
      { name: "bump_r, bump_h", default_val: "2.3, 1.8 mm", purpose: "Base radius and height of each tactile massage dome." },
    ],
    code_example: `dom_phyllotaxis_acupressure_pad_3d(count = 34, r_max = 31.0, bump_r = 2.3, bump_h = 1.8);`,
    example_models: ["bf02_phyllotaxis_sunflower_acupressure_gyro_caddy"],
  },
  {
    id: "dom_nautilus_chamber_tray_2d",
    name: "dom_nautilus_chamber_tray_2d",
    kind: "OpenSCAD 2D Nautilus Golden-Spiral Chamber Tray Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: "module dom_nautilus_chamber_tray_2d(r_outer = 38.0, chambers = 7, wall_t = 1.8)",
    short_summary:
      "Partitions a circular or spiral tray into Golden-Ratio chambered nautilus pockets separated by curved septa walls.",
    eli5:
      "Divides a round storage tray into curved seashell rooms that grow progressively bigger—perfect for sorting tiny screws in the small rooms and SD cards in the big rooms.",
    detailed_explanation:
      "Generates logarithmic spiral outer walls and curved radial septa walls for biomimetic parts vaults and desk organizers.",
    parameters: [
      { name: "r_outer, chambers", default_val: "38.0 mm, 7", purpose: "Outer tray radius and number of proportional shell chambers." },
    ],
    code_example: `linear_extrude(height = 8.0) dom_nautilus_chamber_tray_2d(r_outer = 38.0, chambers = 7);`,
    example_models: ["bf03_nautilus_golden_spiral_torsion_vault"],
  },
  {
    id: "mech_spiral_torsion_spring_2d",
    name: "mech_spiral_torsion_spring_2d",
    kind: "OpenSCAD 2D Logarithmic Spiral Return-Spring Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "mech_ = Layer-3 Compliant Mechanism Component",
    signature: "module mech_spiral_torsion_spring_2d(r_inner = 7.0, r_outer = 32.0, arms = 3, turns = 0.65, arm_w = 2.0)",
    short_summary:
      "Draws a multi-arm logarithmic spiral flexure spring that twists smoothly and returns a thumb wheel to its center rest position.",
    eli5:
      "Three curved seashell arms that connect the center hub to the outer wheel—when you twist the wheel and let go, the curved arms bend gently and bounce right back like a watch spring.",
    detailed_explanation:
      "Spreads flexural strain evenly along a 235° logarithmic spiral arc per arm so PLA/PETG can twist repeatedly without yielding or snapping at the root.",
    parameters: [
      { name: "r_inner, r_outer", default_val: "7.0, 32.0 mm", purpose: "Inner anchor hub radius and outer rim attachment radius." },
      { name: "arms, arm_w", default_val: "3, 2.0 mm", purpose: "Number of spiral spring arms and Arachne flexure beam width." },
    ],
    code_example: `linear_extrude(height = 4.2) mech_spiral_torsion_spring_2d(r_inner = 7.0, r_outer = 32.0, arms = 3);`,
    example_models: ["bf03_nautilus_golden_spiral_torsion_vault"],
  },
  {
    id: "dom_turing_coral_labyrinth_2d",
    name: "dom_turing_coral_labyrinth_2d",
    kind: "OpenSCAD 2D Brain-Coral Finger Maze Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _2d = Two-Dimensional profile",
    signature: "module dom_turing_coral_labyrinth_2d(w = 68.0, d = 44.0, ridge_w = 2.2, freq = 3)",
    short_summary:
      "Generates continuous Turing reaction-diffusion brain-coral meandering ridges for silent fingertip tracing and worry stones.",
    eli5:
      "Draws smooth, winding brain-coral ridges across a palm pebble so your thumb can trace a continuous wavy path during meetings without making a sound.",
    detailed_explanation:
      "Evaluates phase-coupled harmonic meanders across a rounded footprint to mimic biological Turing reaction-diffusion stripes.",
    parameters: [
      { name: "w, d", default_val: "68.0, 44.0 mm", purpose: "Width and depth of the coral ridge field." },
      { name: "ridge_w, freq", default_val: "2.2 mm, 3", purpose: "Tactile ridge stroke width and wave fold frequency." },
    ],
    code_example: `linear_extrude(height = 1.5, scale = 0.92) dom_turing_coral_labyrinth_2d(w = 68.0, d = 44.0, ridge_w = 2.2, freq = 3);`,
    example_models: ["bf04_turing_coral_labyrinth_worry_slider_pad"],
  },
  {
    id: "dom_cymatic_wave_pad_3d",
    name: "dom_cymatic_wave_pad_3d",
    kind: "OpenSCAD 3D Chladni Standing-Wave Surface Module",
    library: "lib/domains/organic_curves.scad",
    prefix_meaning: "dom_ = Layer-3 Domain Component; _3d = Three-Dimensional solid",
    signature: "module dom_cymatic_wave_pad_3d(r = 36.0, h_base = 1.4, wave_amp = 1.1, n_radial = 3, m_angular = 6)",
    short_summary:
      "Sculpts a 3D Chladni cymatic standing-wave surface z = A * cos(n*pi*r/R) * cos(m*theta) for tactile fingertip ripples and anti-suction drink coasters.",
    eli5:
      "Freezes a vibrating sound-wave ripple pattern into 3D plastic—giving your fingers smooth wave hills to trace and keeping wet drink glasses from sticking to the coaster.",
    detailed_explanation:
      "Combines concentric radial standing-wave rings with angular harmonic petal nodes at <38° slope for support-free printing.",
    parameters: [
      { name: "r, wave_amp", default_val: "36.0, 1.1 mm", purpose: "Pad radius and peak-to-valley standing-wave height." },
      { name: "n_radial, m_angular", default_val: "3, 6", purpose: "Number of radial node rings and angular wave petals." },
    ],
    code_example: `dom_cymatic_wave_pad_3d(r = 36.0, h_base = 1.4, wave_amp = 1.1, n_radial = 3, m_angular = 6);`,
    example_models: ["bf06_cymatic_lotus_harmonic_throttle_coaster"],
  },
];

export const BLOG_GUIDES = [
  {
    slug: "01-3d-printing-101-from-mesh-to-plastic",
    number: 1,
    track_id: "starter",
    level: "Starter",
    reading_minutes: 8,
    title: "3D Printing 101 for Absolute Starters: From Digital Mesh to Physical Plastic",
    subtitle:
      "How FDM nozzles build objects layer-by-layer on Z = 0, why first-layer bed adhesion matters, .SCAD vs. .STL vs. .3MF files, and choosing PLA, Silk PLA, or PETG.",
    doc_path: "docs/blogs/01-3d-printing-101-from-mesh-to-plastic.md",
    example_models: ["st01_combadge_mag_cable_clip", "st31_earl_grey_hot_tea_coaster", "golden_snitch"],
    glossary_ids: [
      "fdm",
      "build_plate_z0",
      "nozzle_diameter",
      "layer_height",
      "perimeter_wall_loops",
      "infill",
      "arachne",
      "stl_format",
      "threemf_format",
      "pla_silk_petg",
      "watertight_manifold",
      "connected_shell",
    ],
    markdown: `# 3D Printing 101 for Absolute Starters: From Digital Mesh to Physical Plastic

- **Track**: Track 1 — Absolute Starter Essentials
- **Difficulty**: Starter (Zero prior Three-Dimensional (3D) printing experience required)
- **Reading Pace**: ~8 minutes
- **Real-World Catalog Examples**: \`st01_combadge_mag_cable_clip\` (**Star Trek Library Computer Access and Retrieval System (\`st\`) Series #01**), \`st31_earl_grey_hot_tea_coaster\` (**Star Trek (\`st\`) Series #31**), \`golden_snitch\`

> **Interactive Utility & Acronym Annotations**: Throughout these guides, every short form is written in full on its first appearance, and every OpenSCAD utility function or constant (such as \`FDM_NOZZLE_D\`, \`fdm_structural_core_cutter\`, or \`st_click_pawl_2d\`) is highlighted as an interactive annotation—**hover with your mouse or focus with your keyboard (\`Tab\`)** to preview its helper tooltip, or **click / press \`Enter\`** to open its full parameter and code reference modal.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. What Actually Happens Inside a 3D Printer?</strong></summary>

If you have never used a **Three-Dimensional (3D)** printer before, think of a **Fused Deposition Modeling (FDM)** printer—also known as **Fused Filament Fabrication (FFF)**, such as a **Bambu Lab (BBL) P1S, X1C, A1, or A1 Mini**—as a computer-controlled hot-glue gun with sub-millimeter precision measured in **millimeters (\`mm\`)**:

1. **Spool & Extruder**: Solid thermoplastic thread called **filament** (standardized at **\`1.75 mm\` Outer Diameter (OD)**) is pulled from a spool into a heated metal block called the **hotend** (\`200–220 °C\` degrees Celsius for **Polylactic Acid (PLA)**, or \`235–250 °C\` for **Polyethylene Terephthalate Glycol-modified (PETG)**).
2. **The \`0.4 mm\` Nozzle (\`FDM_NOZZLE_D\`)**: The molten plastic is pushed through a tiny brass or hardened-steel orifice. In our shared **Fused Deposition Modeling Standard Library (\`lib/fdm_std.scad\`, utility prefix \`fdm_\` / \`FDM_\`)**, this standard orifice diameter is defined by the utility constant **\`FDM_NOZZLE_D = 0.40 mm\`**.
3. **Layer-by-Layer Stacking (\`Z = 0\` Upward)**:
   - The printer lowers the nozzle onto a flat heated spring-steel sheet coated with **Polyetherimide (PEI)** (**the build plate**, defined mathematically in **Three-Dimensional Cartesian Coordinates (\`X, Y, Z\`)** as the horizontal datum plane **\`Z = 0.00 mm\`**).
   - It draws a **Two-Dimensional (2D)** horizontal cross-section of your object at height \`z = 0.20 mm\` (**Layer 1**): first tracing the outer boundary walls (**perimeter wall loops**), then filling the interior (**infill** or solid floor).
   - The nozzle steps upward by the utility constant **\`FDM_LAYER_H = 0.20 mm\`** (our standard \`lib/fdm_std.scad\` vertical layer height constant) to \`z = 0.40 mm\` (**Layer 2**), fusing new molten plastic directly onto the layer below until the 3D object is complete.

\`\`\`text
      +Z (Upward Layer Stacking: 0.20 mm per layer)
       ▲
       │      ┌─────────────────────┐  ← Layer N (Top skin)
       │     ┌┴─────────────────────┴┐
       │    ┌┴───────────────────────┴┐ ← Continuous Perimeter Wall Loops (0.40 mm each)
       │    │  ░░░░░ Interior ░░░░░░  │
  Z=0 ─┴────┴─────────────────────────┴────► +X / +Y (256 × 256 mm Heated PEI Build Plate)
\`\`\`

\`\`\`mermaid
flowchart LR
  SCAD["Step 1: Parametric CAD (.SCAD)<br/>OpenSCAD + BOSL2 + fdm_std.scad"] --> MESH["Step 2: Watertight 2-Manifold Mesh<br/>.STL (1-Color) or .3MF (Multi-Color)"]
  MESH --> AUDIT["Step 3: Automated DFM Audit<br/>analyze_mesh(): min_z == 0, shells == 1"]
  AUDIT --> SLICER["Step 4: Bambu Studio Slicer<br/>0.20 mm Z-Layers + Arachne Wall Loops"]
  SLICER --> GCODE["Step 5: G-Code Toolpaths<br/>205-245°C Nozzle -> Z = 0 PEI Plate"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. The Two Golden Rules of Layer 1 (<code>Z = 0</code>)</strong></summary>

Because a 3D printer builds from the bottom up, **Layer 1 (\`z = 0.00 .. 0.20 mm\`) is the foundation of the entire print**. If Layer 1 detaches from the build plate mid-print, the nozzle will push the loose plastic around and turn the job into a tangle of plastic "spaghetti."

Every model in this repository enforces three mathematical **Design for Manufacturability (DFM)** invariants via our automated validation utility \`analyze_mesh()\` (a Python mesh-inspection utility function in \`scripts/scad_utils.py\` that parses binary triangle meshes and computes watertightness, shell count, bed contact area, and overhang normals):

| Invariant | Engineering Rule | Why It Matters to Starters |
| :--- | :--- | :--- |
| **Flat Datum Plane (\`min_z == 0.00 mm\`)** | The lowest vertices (\`min_z\`, minimum Z coordinate) of every printable part must sit within \`[-0.05, +0.05] mm\` of \`Z = 0\` | If a sub-part sits at \`z = +0.40 mm\`, the nozzle extrudes Layer 1 and Layer 2 into thin air with zero bed contact |
| **First-Layer Footprint (\`bed_area_mm2 >= 15.0 mm²\`)** | Downward-facing triangles whose unit normal Z-component satisfies \`nz < -0.95\` resting on \`Z = 0\` must have at least \`15.0\` square millimeters (\`mm²\`) of contact area | Provides mechanical grip against the textured PEI build plate so tall towers and stands never tip over |
| **Single Connected Shell (\`shells == 1\`)** | All triangles of a printable export must form \`1\` continuous connected component (\`shells == 1\`) | Prevents floating badges or detached parts from collapsing when lifted off the bed |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. File Formats Demystified: <code>.SCAD</code> vs. <code>.STL</code> vs. <code>.3MF</code></strong></summary>

When browsing a model in **3D Prints Studio**, you will see three **Computer-Aided Design (CAD)** and manufacturing download formats. Here is what each one does and when to use it:

1. **\`.SCAD\` (OpenSCAD Parametric Source Code Script)**:
   - Unlike sculptural modeling tools where meshes are dragged by hand, **OpenSCAD** describes 3D geometry as human-readable **Constructive Solid Geometry (CSG)** code (\`cylinder(h = 5.8, r = 49.0);\`).
   - Need a cable clip for a thicker \`6.0 mm\` braided cord instead of a \`4.4 mm\` **Universal Serial Bus Type-C (USB-C)** cable? Open \`st01_combadge_mag_cable_clip.scad\` in OpenSCAD, drag the \`cable_slot_d\` Customizer slider from \`4.4\` to \`6.0\`, and re-export—every clearance and spring jaw scales automatically.
2. **\`.STL\` (Stereolithography / Standard Triangle Language Mesh)**:
   - The universal 3D printing geometry format. It stores a closed surface of 3D triangles (**a watertight 2-manifold mesh** where every triangle edge is shared by exactly 2 triangles: \`open_edges == 0\`, \`non_manifold_edges == 0\`).
   - \`.STL\` files carry **geometry only (no color information)**. Best when printing a design in a single filament spool.
3. **\`.3MF\` (3D Manufacturing Format) & \`<stem>_all_3mf.zip\` Bundles**:
   - The modern **Extensible Markup Language (XML)** inside a **ZIP Archive (\`.ZIP\`)** container standard native to **Bambu Studio, OrcaSlicer, and PrusaSlicer** (software applications called **slicers** that convert 3D meshes into **Geometric Code (\`G-code\`)** machine toolpaths).
   - In our catalog, multi-color designs are packaged into a \`<stem>_all_3mf.zip\` archive containing **one strictly single-color \`.3MF\` file per filament color** (e.g., \`Hull Charcoal #1E293B\`, \`LCARS Gold #F59E0B\`, \`Warp Cyan #22D3EE\`, normalized by our Python utility \`normalize_single_color_3mf()\`) plus a step-by-step **Markdown (\`.MD\`)** \`README.md\` assembly guide.
   - Dragging all root \`.3MF\` files into Bambu Studio at once and clicking **"Yes"** on *"Load these files as a single object with multiple parts?"* aligns all colors in 3D space with zero manual painting.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Choosing Your First Filament: PLA vs. Silk PLA vs. PETG</strong></summary>

| Filament Type | Nozzle / Bed Temp | Mechanical Behavior | Best Use Cases in This Catalog |
| :--- | :---: | :--- | :--- |
| **Matte / Basic Polylactic Acid (PLA)** | \`205–215 °C\` / \`55–60 °C\` | High elastic stiffness (Young's modulus $E \\approx 2.8\\text{ Gigapascals (GPa)}$), crisp bridges, low warping, easiest to print | Structural hulls (\`ST_HULL_DARK\`), **Engineering Room Decor (\`er\`)** wall tiles (\`er01..er35\`), desk organizers (\`st04\`, **Grand Theft Auto VI (\`gt\`) Series** \`gt01\`), ambigrams |
| **Silk PLA (Gold / Silver / Copper)** | \`215–225 °C\` / \`55–60 °C\` | Mirror-like metallic sheen; slightly lower layer-to-layer toughness if printed too fast (print outer walls at \`50–60\` millimeters per second (\`mm/s\`)) | Golden Snitch (\`golden_snitch.scad\`), Starfleet Combadge deltas (\`st01\`, \`st08\`), trophy medallions (\`er35\`) |
| **Translucent / Natural PLA** | \`210–220 °C\` / \`55–60 °C\` | Transmits and scatters **Light-Emitting Diode (LED)** photons cleanly through \`0.8 mm\` (\`4\`-layer) diffuser membranes | **Web-enabled LED firmware (WLED)** backlit room decor windows (\`er05\`, \`er08\`, \`er10\`, \`gt22\`) |
| **Polyethylene Terephthalate Glycol-modified (PETG)** | \`235–245 °C\` / \`70–75 °C\` | Higher elastic strain-to-yield and thermal resistance (\`~75 °C\` vs. \`~55 °C\` for PLA) | Heavy-duty compliant spring clips (\`st33\`, \`st46\`), hot mug coasters (\`st31\`, \`gt24\`), car/window mounts |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Wall Thickness, Shape Curvature &amp; the <code>0.4 mm</code> Nozzle + Arachne Rule</strong></summary>

A \`0.4 mm\` nozzle cannot print a \`0.15 mm\` wide wall cleanly—features narrower than a single extrusion bead either vanish in the slicer or delaminate under finger pressure. At the same time, **curved domes and cylinders do not need walls as thick as flat rectangular boxes**:

- **Flat Rectangular Structural Walls (\`FDM_MIN_WALL_STRUCTURAL = 1.60 mm\`)**: Equal to **\`4\` perimeter wall loops** (\`4 × 0.40 mm = 1.60 mm\`). Used for flat-sided outer housings, switch posts (\`er23\`), and unbraced orthogonal box webs (\`"ortho_rib"\`).
- **Light Decorative & Faceted Polygonal Walls (\`FDM_MIN_WALL_LIGHT = 1.20 mm\`)**: Equal to **\`3\` perimeter wall loops** (\`3 × 0.40 mm = 1.20 mm\`). Used for hexagonal tiles, thin float cups (\`gt13\`), filigree wings (\`golden_snitch\`), and cable flexure jaws.
- **Curved Cylindrical & Domed Shells (\`FDM_MIN_WALL_CURVED = 1.05 mm\` via \`fdm_shape_wall_t\`)**: Because circular cylinders (\`shape = "circle"\`) and domes (\`shape = "dome"\`) resist forces through arch-like **membrane hoop stress** ($\\sigma_\\theta = p r / t$) rather than flat-plate bending ($t^3$), \`fdm_shape_wall_t\` safely slims curved shells by **15–24%** (\`1.05–1.30 mm\`).
- **Shape-Adaptive Lattice Ribs (\`FDM_MIN_RIB_ARACHNE = 0.95 mm\` via \`fdm_shape_rib_t\`)**: Modern slicers (**Bambu Studio / OrcaSlicer Arachne** engine) dynamically vary single-line extrusion width between \`0.30 mm\` and \`0.60 mm\`, allowing internal triangulated \`"isogrid"\` and \`"radial_web"\` ribs in \`fdm_structural_core_cutter\` to slim down to \`0.95–1.25 mm\` (\`2–3\` dense Arachne loops) with zero hollow gap-fill.
- **Engraved Text & Raised LCARS Telemetry Pills**: At least \`>= 0.70 mm\` stroke width and \`0.8–1.8 mm\` Z-relief so **Bambu Studio's Arachne variable-width wall generator** resolves every character with zero gaps.

> **💡 ELI5 (Explain Like I'm 5) — Why Round Walls Can Be Thinner**: Try pushing on a flat sheet of paper—it bends right away. Now roll that same sheet of paper into a round tube or think of a thin curved eggshell: the curve locks against itself like an arch bridge! Plus, Bambu Studio's **Arachne** mode acts like a smart frosting piping bag that squeezes slightly wider or narrower lines (\`0.30–0.60 mm\`) so even a \`1.05 mm\` curved wall prints 100% solid.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Hands-On Starter Walkthrough: Your First Print</strong></summary>

1. **Pick a Starter Model**: Open **[\`st01_combadge_mag_cable_clip\`](#-)** (Starfleet Combadge Magnetic Cable Dock) or **[\`st31_earl_grey_hot_tea_coaster\`](#-)** (Replicator Clicky Coaster) in the 3D Viewer.
2. **Inspect the Z-Section Slicer**: Drag the **Z-Section slider** at the bottom of the 3D viewport down to \`15%\` (\`z ≈ 0.8–1.2 mm\`). Notice the internal **honeycomb** or **radial web** cells carved into the underside base by \`fdm_structural_core_cutter\`—these save filament while strengthening the floor.
3. **Slice in Bambu Studio**:
   - Download the \`.STL\` (for a 1-color print) or the **All \`.3MF\` + Guide (\`.ZIP\`)** (for multi-color **Automatic Material System (AMS)** printing).
   - Select **\`0.20 mm Standard @BBL\`** (Bambu Lab default \`0.20 mm\` layer profile), **\`Arachne\`** wall generator, **\`3\` wall loops**, and **\`15% Gyroid\`** infill.
   - Because all underside cavities use \`45°\` self-supporting pyramidal/conical roofs, **leave Supports disabled (\`None\`)** and click **Slice Plate**.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>7. Utility Functions &amp; Constants Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`FDM_NOZZLE_D\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Standard brass/hardened-steel nozzle orifice diameter (\`0.40 mm\`) | The width of the tiny metal tip (0.40 mm, about 4 sheets of paper thick) that squeezes out melted plastic—like the tip size on a frosting piping bag. |
| \`FDM_LAYER_H\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Standard vertical slice thickness (\`0.20 mm\` per Z-layer) | How thick each horizontal pancake slice of plastic is (0.20 mm—so 5 stacked layers equal 1 millimeter tall). |
| \`FDM_MIN_WALL_CURVED\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Minimum curved/hoop shell wall thickness (\`1.05 mm\` for circular cylinders, domes, and spheres) | The safe minimum wall thickness (1.05 mm) for round tubes and domes whose curved eggshell shape naturally resists bending. |
| \`FDM_MIN_WALL_LIGHT\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Minimum light/decorative wall thickness (\`1.20 mm\` = 3 nozzle wall loops) | A thin-but-sturdy plastic wall made of 3 side-by-side lines of melted plastic (1.20 mm total). |
| \`FDM_MIN_WALL_STRUCTURAL\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Minimum load-bearing flat structural wall thickness (\`1.60 mm\` = 4 nozzle wall loops) | A strong load-bearing flat wall made of 4 side-by-side lines of melted plastic (1.60 mm total). |
| \`fdm_shape_wall_t\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Computes curvature-adaptive outer shell wall thickness (\`shape, span_mm, load_class, base_t\`) | Automatically picks a slimmer wall for strong curved domes and cylinders and a thicker wall for flat rectangular boxes. |
| \`fdm_structural_core_cutter\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Carves 51°-vaulted 3D cellular cores (\`"honeycomb"\`, \`"isogrid"\`, \`"ortho_rib"\`, \`"diamond_truss"\`, \`"radial_web"\`) with shape-adaptive ribs into base plates | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 38% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| \`analyze_mesh\` | \`scripts/scad_utils.py\` (Python DFM validation utility) | Computes watertightness, connected shells, \`min_z\`, \`bed_area_mm2\`, \`steep_overhang_mm2\`, and \`min_cavity_roof_mm\` from binary \`.STL\` triangles | An automated X-ray inspector that checks a 3D model file to make sure it has no leaks, sits flat on the print bed, needs no messy support scaffolding, and won't poke holes through thin floors. |
| \`normalize_single_color_3mf\` | \`scripts/scad_utils.py\` (Python \`.3MF\` normalization utility) | Normalizes exported \`.3MF\` XML so each file contains strictly 1 \`<base>\` filament color with zero unwanted Prime Towers | A file scrubber that cleans up hidden leftover color tags inside a .3MF file so your 3D printer knows each file is 100% one single color and doesn't waste plastic printing a purge tower. |

</details>`,
  },
  {
    slug: "02-structural-lightweighting-honeycomb-isogrid-modes",
    number: 2,
    track_id: "structural",
    level: "Intermediate",
    reading_minutes: 10,
    title: "Less Plastic, Higher Strength: Honeycomb, Isogrid & 5-Mode Structural Lightweighting",
    subtitle:
      "Why continuous vertical perimeter wall loops beat sparse slicer infill, Gibson–Ashby sandwich-beam mechanics, 51° zero-overhang pyramidal cell vaults, and choosing among honeycomb, isogrid, ortho_rib, diamond_truss, and radial_web.",
    doc_path: "docs/blogs/02-structural-lightweighting-honeycomb-isogrid-modes.md",
    example_models: [
      "er01_lcars_wall_header_tile",
      "er02_msd_starship_cutaway_plaque",
      "st25_bridge_status_door_slider",
      "gt01_binoculars_eyeglass_pen_dock",
      "st31_earl_grey_hot_tea_coaster",
    ],
    glossary_ids: [
      "perimeter_wall_loops",
      "infill",
      "gibson_ashby_cellular",
      "sandwich_beam_rigidity",
      "core_mode_honeycomb",
      "core_mode_isogrid",
      "core_mode_ortho_rib",
      "core_mode_diamond_truss",
      "core_mode_radial_web",
      "whole_cell_placement",
      "conical_vault_roof",
    ],
    markdown: `# Less Plastic, Higher Strength: Honeycomb, Isogrid & 5-Mode Structural Lightweighting

- **Track**: Track 2 — Structural Mechanics & Multi-Mode Lightweighting
- **Difficulty**: Starter → Intermediate (Materials Science & Slicer Mechanics)
- **Reading Pace**: ~10 minutes
- **Real-World Catalog Examples**: \`er01_lcars_wall_header_tile\` (**Engineering Room Decor (\`er\`) Series #01 — Library Computer Access and Retrieval System (LCARS) Header**), \`er02_msd_starship_cutaway_plaque\` (**Engineering Room (\`er\`) Series #02 — Master Systems Display (MSD) Plaque**), \`st25_bridge_status_door_slider\` (**Star Trek (\`st\`) Series #25**), \`gt01_binoculars_eyeglass_pen_dock\` (**Grand Theft Auto VI (\`gt\`) Equipment Series #01**), \`st31_earl_grey_hot_tea_coaster\`, \`ambigram\`

> **Interactive Utility & Acronym Annotations**: Every short form is expanded on first appearance, and every OpenSCAD utility module or function (such as \`fdm_structural_core_cutter\`, \`_fdm_vaulted_cell_3d\`, or \`_fdm_cell_allowed\`) is interactive—**hover or press \`Tab\` to view its inline helper popover**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Counter-Intuitive Truth About 3D-Printed Strength</strong></summary>

Beginners often assume that making a **Three-Dimensional (3D)** model a **100% solid plastic block** in **Computer-Aided Design (CAD)** makes it stronger. In **Fused Deposition Modeling (FDM)** 3D printing, the opposite is frequently true:

1. **In FDM Printing, Strength Lives in Perimeter Walls, Not Slicer Infill**:
   - When you export a thick solid block (for example, a \`170 × 85 × 6.4\` millimeter (\`mm\`) wall plaque) as a plain solid **Stereolithography / Standard Triangle Language (\`.STL\`)** file, the slicer software prints \`2–3\` outer perimeter loops around the outside edge and fills the vast \`160 × 75 mm\` interior with sparse \`15%\` rectilinear grid infill.
   - Generic rectilinear infill crosses over itself at single point nodes with weak vertical bonding, and places plastic near the **neutral bending axis** where flexural stress is nearly zero.
   - Worse, a massive solid **Build Plate Datum (\`Z = 0\`)** bottom slab accumulates high thermal contraction stress as \`210 °C\` **Polylactic Acid (PLA)** cools to \`60 °C\` on the **Polyetherimide (PEI)** print bed, causing the corners of wide plaques and docks to curl upward off the build plate (**warping**).
2. **How Carved 3D Structural Cores (\`fdm_structural_core_cutter\`) Transform Slicer Behavior**:
   - When we carve **3D \`45°\`-vaulted structural lattice cells** using \`fdm_structural_core_cutter\` (our primary multi-mode structural lightweighting utility module in the **Fused Deposition Modeling Standard Library \`lib/fdm_std.scad\`**, where the \`fdm_\` prefix designates shared FDM printability utilities) directly into the CAD model's base, **every single cell boundary becomes a true CAD surface**.
   - When you slice the model in **Bambu Studio** (or **OrcaSlicer / PrusaSlicer**), the slicer wraps every honeycomb, isogrid, box-girder, diamond-truss, or radial-web cell in **continuous multi-loop vertical perimeter walls** (\`rib_t = 1.60 mm\` = \`4\` solid \`0.40 mm\` perimeters!), creating a genuine **3D composite sandwich structure** that is immediately visible in the **Slice Preview** layer slider.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Sandwich-Beam Mechanics &amp; Gibson–Ashby Cellular Solids</strong></summary>

Consider a base plate of total thickness $H$ (\`6.0 mm\`) subjected to bending moment load $M$ (such as a headphone hanger bracket, a controller stand, or a wide desk organizer).

By the Euler–Bernoulli beam theory and the **Gibson–Ashby Cellular Solids** model:
- Bending normal stress $\\sigma_x(z) = \\frac{M \\cdot z}{I}$ varies linearly with vertical distance $z$ from the mid-plane neutral axis: **the top and bottom skins carry the peak tensile and compressive stresses**, while the core carries vertical shear stress $\\tau_{xz}$.
- The second moment of area (area moment of inertia $I$) of a solid rectangular cross-section of width $b$ and height $H$ is:
  $$I_{\\text{solid}} = \\frac{b H^3}{12}$$
- When we carve self-supporting \`51°\` pyramidal cells of depth $h_c$ into the lower core while preserving:
  1. A continuous solid top deck skin (\`t_roof >= 1.2–1.6 mm\`),
  2. A continuous outer perimeter foundation rim (\`rim_w >= 3.0–3.6 mm\`), and
  3. Continuous vertical shear-web ribs (\`rib_t = 1.60 mm\`) connecting \`Z = 0\` all the way to the top deck,
  the structure acts as a **multi-webbed I-beam / aerospace sandwich panel**, retaining **\`> 88%\` of its flexural rigidity ($E I$, where $E$ is Young's elastic modulus)** while reducing printed plastic volume (\`volume_cm3\`, measured in cubic centimeters (\`cm³\`)) in the base by **\`15–35%\`**.

\`\`\`text
  VERTICAL CROSS-SECTION (Y = 0 mm) THROUGH A 45°-VAULTED HONEYCOMB BASE:
  ┌─────────────────────────────────────────────────────────────────────┐ ▲
  │                  SOLID TOP COMPRESSION / TENSION SKIN               │ │ t_roof >= 1.2 mm
  │         ╱╲             ╱╲             ╱╲             ╱╲             │ ▼
  │        ╱  ╲           ╱  ╲           ╱  ╲           ╱  ╲            │ ▲
  │       ╱51° ╲         ╱51° ╲         ╱51° ╲         ╱51° ╲           │ │ h_cone = 1.23 * r_in
  │      │      │       │      │       │      │       │      │          │ │ (0.0 mm² overhang!)
  │      │ CELL │       │ CELL │       │ CELL │       │ CELL │          │ │ h_wall >= 0.40 mm
  └──────┘      └───────┘      └───────┘      └───────┘      └──────────┘ ▼ Z = 0 Build Plate
  ◄──────►              ◄──────►
  rim_w >= 3.2 mm       rib_t >= 1.6 mm (4 continuous slicer perimeter loops)
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Honeycomb Is Not the Only Solution: Choose Your Structural Mode</strong></summary>

Different mechanical parts experience completely different load paths. A circular tea coaster under a vertical mug load has a polar stress field $(\\sigma_r, \\sigma_\\theta)$ (radial stress $\\sigma_r$ and hoop stress $\\sigma_\\theta$), whereas a linear caliper slider bends along its longitudinal X-axis, and a cantilevered headphone hanger resists multi-axis bending plus torsional shear ($G J$, where $G$ is shear modulus and $J$ is torsional constant).

Every model in our 133-design catalog exposes a \`core_pattern\` Customizer selector with **6 modes** driven by \`fdm_structural_core_cutter\` (\`lib/fdm_std.scad\`), defaulting to the engineering mode matched to its geometry and load path:

\`\`\`openscad
/* [Structural Lightweighting] */
// Structural lightweighting core pattern (visible in slicer layer preview & underside)
core_pattern = "honeycomb"; // ["honeycomb", "isogrid", "ortho_rib", "diamond_truss", "radial_web", "solid"]
\`\`\`

\`\`\`mermaid
flowchart TD
  START["Select Structural Core Mode (core_pattern)<br/>fdm_structural_core_cutter in lib/fdm_std.scad"] --> Q1{"What is the part's primary<br/>geometry & mechanical load?"}
  Q1 -->|"Planar Desk Tray, Tile, Planter"| HC["honeycomb ($fn = 6)<br/>Isotropic in-plane stiffness (Ex = Ey)"]
  Q1 -->|"Wall Bracket, Hanger, Plaque, Bollard"| ISO["isogrid ($fn = 3, +/-90°)<br/>NASA stretch-dominated triangular truss"]
  Q1 -->|"Linear Slider, Caliper, EQ Fader, Box"| ORTHO["ortho_rib ($fn = 4, 45°)<br/>0°/90° longitudinal I-beam box girders"]
  Q1 -->|"Angled Phone Dock, Macro Pad, Tower"| DIA["diamond_truss ($fn = 4, 0°)<br/>+/-45° diagonal shear X-bracing"]
  Q1 -->|"Round Coaster, Rotary Carousel, Dome"| RAD["radial_web (Polar Rings + Spokes)<br/>Axisymmetric radial & hoop stiffness"]
  HC & ISO & ORTHO & DIA & RAD --> VAULT["Convex hull() Prism + 50.9° Pyramid Roof<br/>_fdm_vaulted_cell_3d -> 0.0 mm² Steep Overhang"]
\`\`\`

| Mode (\`core_pattern\`) | Cell Polygon (\`$fn\`, Facet Number) & Lattice Topology | Structural Mechanics & Primary Load Path | Real-World Catalog Examples |
| :--- | :--- | :--- | :--- |
| **\`"honeycomb"\`** | \`$fn = 6\` staggered hexagonal cells (\`pitch_y = pitch_x * cos(30°)\`) + \`51°\` hex-pyramid vault | **Isotropic in-plane stiffness ($E_x = E_y$)** and uniform biaxial compression/shear; lowest surface-to-volume ratio | \`st01_combadge_mag_cable_clip\`, \`er01_lcars_wall_header_tile\`, \`er05_hex_isolator_acoustic_wall_tile\`, **National Animal Faces (\`na\`) Series** \`na01_india_bengal_tiger_tricolor_face\` |
| **\`"isogrid"\`** | \`$fn = 3\` column-alternating (\`±90°\`) equilateral triangles forming unbroken \`0° / +60° / -60°\` truss webs + \`51°\` tetrahedral vault | **Stretch-dominated triangular truss (National Aeronautics and Space Administration (NASA) Contractor Report CR-124075)**; maximum specific buckling & torsional rigidity ($E/\\rho, G J$, where $\\rho$ is density) | \`er02_msd_starship_cutaway_plaque\`, \`st10_starfleet_headphone_hanger\`, \`er34_starfleet_heavy_headset_vr_wall_bollard\` (**Virtual Reality (VR)** headset bollard), \`gt17_dualsense_heist_mask_controller_dock\`, \`ambigram\` |
| **\`"ortho_rib"\`** | \`$fn = 4\` rotated \`45°\` Cartesian box-girder pockets forming continuous \`0° / 90°\` I-beam webs + \`51°\` hipped roof | **Principal-axis flexural rigidity ($I_{xx}, I_{yy}$)** along longitudinal guide tracks and orthogonal frames | \`st15_scotty_caliper_gauge\`, \`st25_bridge_status_door_slider\`, \`er27_transporter_pad_4slider_eq_console\` (**Equalizer (EQ)** fader console), **Retro 1990s/2000s Fidget (\`rf\`) Series** \`rf10_duel_deck_card_box_life_counter\`, \`kinetic_sign\` |
| **\`"diamond_truss"\`** | \`$fn = 4\` unrotated \`±45°\` rhombic cells on a checkerboard diagonal lattice + \`51°\` diamond pyramid roof | **Principal diagonal shear transfer ($\\tau_{xy}$)**, cantilever torsional stiffness, and mechanical switch impact damping | \`st02_tricorder_magsafe_stand\`, \`gt01_binoculars_eyeglass_pen_dock\`, \`er23_chief_engineer_6key_cherry_mx_macro_console\`, \`rf01_pocket_brick_handheld_fidget_pad\` |
| **\`"radial_web"\`** | Polar concentric rings & radial spokes (\`6–16\` spokes) around a central hub \`keepout_r\` + \`51°\` radially aligned hex-pyramid roofs | **Axisymmetric radial & hoop stress ($\\sigma_r, \\sigma_\\theta$)** around central rotary axles, bearings, and circular rims | \`st31_earl_grey_hot_tea_coaster\`, \`st12_warp_core_screwdriver_carousel\`, \`er09_dilithium_chamber_rotary_dimmer_dome\`, \`gt24_duffel_loot_game_room_drink_coaster\`, \`golden_snitch\` |
| **\`"solid"\`** | \`0\` cells subtracted (\`100%\` solid core) | Maximum ballast weight override | User-selectable Customizer override on all 133 models |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Two Critical Geometry Laws That Make Structural Cores Print Flawlessly</strong></summary>

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Law A: Convex <code>hull()</code> Prism+Pyramid Cells (<code>_fdm_vaulted_cell_3d</code> → <code>0.0 mm²</code> Steep Overhang)</strong></summary>

If you cut a flat-roofed pocket (\`linear_extrude(height = 3.2)\`) into the underside of a base, every ceiling triangle faces straight down (unit normal Z-component \`nz = -1.0\`), forcing the slicer to bridge across mid-air or generate supports.

Even more subtly: if you union a lower vertical cylinder (\`z = -eps .. h_wall\`, radius \`r_cell\`, where \`eps = 0.02 mm\` is our **Constructive Solid Geometry (CSG)** Boolean overlap epsilon) with an upper cone starting at \`z = h_wall - eps\` (\`r1 = r_cell, r2 = 0\`), then at \`z = h_wall\` the cone has already tapered inward by \`r_cell * eps / h_cone\`, leaving a microscopic flat horizontal ring ledge (\`nz = -1.0\`) around every cell!

In \`lib/fdm_std.scad\`, the internal utility module \`_fdm_vaulted_cell_3d\` (which constructs a single 3D lightweighting cell from a vertical polygonal prism and a 50.9° pyramidal roof) joins the prism and pyramid (\`h_cone = 1.23 * r_in\`, \`r2 = 0.0\`) inside a single **3D convex \`hull()\`**:
\`\`\`openscad
module _fdm_vaulted_cell_3d(r_cell, h_wall, h_cone, fn_cell = 6, rot_deg = 0) {
    rotate([0, 0, rot_deg])
        hull() {
            down(eps)
                cylinder(h = h_wall + eps, r = r_cell, $fn = fn_cell);
            up(h_wall)
                cylinder(h = h_cone, r1 = r_cell, r2 = 0.0, $fn = fn_cell);
        }
}
\`\`\`
Because \`atan(1.23) = 50.9°\` from horizontal (\`39.1°\` from vertical), every roof facet has outward normal **\`nz = -0.631 > -0.6428\`** and meets at a point apex (\`r2 = 0.0\`). This adds **\`0.0\` square millimeters (\`mm²\`) of steep overhang** across all 5 modes.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Law B: Whole-Cell Analytic Placement (<code>_fdm_cell_allowed</code>) vs. Clipped Boundary Slivers</strong></summary>

Never intersect a huge 3D lattice grid with a **Two-Dimensional (2D)** boundary mask (\`intersection() { grid(); linear_extrude() offset() footprint(); }\`). Clipping cells along the boundary slices perimeter hexagons or triangles in half, creating tiny \`0.1–0.3 mm\` sliver pockets and slowing OpenSCAD Manifold compilation by \`10×\`.

Instead, \`fdm_structural_core_cutter\` calls the analytic bounds-checking utility function \`_fdm_cell_allowed\` (and helper functions \`_fdm_xy_in_zone\` and \`_fdm_xy_clear_of_keepouts\` in \`lib/fdm_std.scad\`) for each candidate cell center \`(cx, cy)\` with circumradius \`r_cell\`, and **only emits 100% complete, unclipped whole cells** that are at least \`rim_w\` (\`>= 1.8–3.4 mm\`) clear of outer walls and hardware mounts (magnets, keyholes, 3M Command adhesive strips, **Web-enabled Light-Emitting Diode (WLED)** channels, and snap-fit axles).

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Shape- &amp; Topology-Adaptive Wall Thickness: The What, the Why &amp; the How</strong></summary>

Early 3D-printing guides treated wall thickness as a rigid, one-size-fits-all constant (\`1.60 mm\` structural walls, \`1.60 mm\` lattice ribs, and \`3.00 mm\` outer foundation rims everywhere). In reality, **how thick a wall needs to be depends strongly on its geometric shape and lattice topology**.

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>A. WHAT Is Shape- &amp; Topology-Adaptive Wall Thickness?</strong></summary>

Instead of forcing every shape to carry the same heavy wall thickness as a flat rectangular box, \`lib/fdm_std.scad\` (and its JavaScript mirror in \`site/js/mesh-builder.js\`) dynamically scales wall thickness across four geometric dimensions:

1. **Curvature-Adaptive Outer Shell Walls (\`fdm_shape_wall_t\`)**:
   - Adjusts outer housing wall thickness based on whether the shell is a **flat rectangular plate** (\`shape = "rect"\`, \`1.00×\`), a **faceted polygon** (\`"hex" | "octagon"\`, \`0.88×\`), a **singly-curved cylinder/circle** (\`"circle" | "cyl"\`, \`0.82×\`), or a **doubly-curved dome/sphere** (\`"dome" | "sphere"\`, \`0.76×\`, down to \`FDM_MIN_WALL_CURVED = 1.05 mm\`).
2. **Topology- & Aspect-Adaptive Internal Lattice Ribs (\`fdm_shape_rib_t\`)**:
   - Scales internal cellular rib walls (\`rib_t_eff\`) from \`1.60 mm\` down to \`FDM_MIN_RIB_ARACHNE = 0.95 mm\` (\`2–3\` dense variable-width **Arachne** perimeter loops) according to the chosen \`core_pattern\` topology (\`"isogrid"\` \`0.78×\`, \`"radial_web"\` \`0.80×\`, \`"diamond_truss"\` \`0.84×\`, \`"honeycomb"\` \`0.88×\`, \`"ortho_rib"\` \`0.94×\`) and the cell-wall buckling ratio $t/l$ (\`rib_t / cell_size\`).
3. **Hoop-Arch Outer Foundation Rims (\`fdm_shape_rim_w\`)**:
   - Narrows the solid outer perimeter foundation ring (\`rim_w_eff\`) on circular (\`0.76×\`) and hexagonal (\`0.86×\`) footprints so the interior lightweighted core can expand outward and often fit an entire additional ring of cells.
4. **Functionally Graded Radial Cell Walls (\`_fdm_radial_grade_scale\`)**:
   - Expands cell cavities near the low-stress neutral center of a base plate ($\\rho \\to 0$) by up to **\`+8%\`** (thinning central ribs toward \`0.95 mm\`) while preserving **\`100%\` full rib thickness** along the high-shear outer boundary ($\\rho \\to 1$).

\`\`\`text
  TOP-DOWN SLICER VIEW (Z = 0.80 mm) — FUNCTIONALLY GRADED & SHAPE-ADAPTIVE CORE:
  ┌─────────────────────────────────────────────────────────────────────┐
  │  Outer Boundary Zone (rho -> 1.0): Full rib_t_eff (1.25–1.50 mm)    │
  │   ┌─────────┐   ┌─────────┐   ┌─────────┐   ┌─────────┐             │
  │   │ Edge    │   │  ┌───────────┐  ┌───────────┐       │             │
  │   │ Cell    │   │  │  Central  │  │  Central  │       │             │
  │   └─────────┘   │  │   Cell    │  │   Cell    │       │             │
  │                 │  │ (+8% r_in │  │ -> 0.95mm │       │             │
  │                 │  │   cavity) │  │  Arachne) │       │             │
  │                 │  └───────────┘  └───────────┘       │             │
  └─────────────────────────────────────────────────────────────────────┘
  ◄───► rim_w_eff = fdm_shape_rim_w(shape, w, d) (2.1 mm circle .. 3.0 mm rect)
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>B. WHY It Works: Materials Science &amp; Recent Additive Manufacturing Research</strong></summary>

Four peer-reviewed mechanics principles explain why reducing wall thickness on curved shells and triangulated lattices preserves—or even improves—strength-to-weight ratio ($E/\\rho$):

1. **Curved Shell Membrane Hoop Stress ($t^1$) vs. Flat-Plate Bending ($t^3$)**
   *(Ahmed et al. 2026, Int. J. Adv. Manuf. Technol., DOI \`10.1007/s00170-026-18078-6\`; Progress in Additive Manufacturing 2025, DOI \`10.1007/s40964-025-01329-5\`)*:
   - A **flat rectangular wall (\`shape = "rect"\`)** resists side loads purely through **Euler–Bernoulli plate bending rigidity**:
     $$D = \\frac{E \\, t^3}{12(1 - \\nu^2)}$$
     Because $D$ scales with the **cube of wall thickness ($t^3$)**, thinning a flat wall by \`22%\` loses more than half (\`53%\`) of its bending stiffness.
   - A **singly-curved cylinder (\`shape = "circle"\`)** or **doubly-curved dome (\`shape = "dome"\`, Gaussian curvature $K = \\kappa_1 \\kappa_2 > 0$)** converts external pressure and radial loads into **in-plane membrane hoop stress**:
     $$\\sigma_\\theta = \\frac{p \\cdot r}{t}$$
     Here stiffness scales **linearly with $t^1$**, and by Gauss's *Theorema Egregium*, a doubly-curved dome cannot bend locally without stretching its surface. Moreover, closed circular rings have no \`90°\` corners where first-layer thermal contraction vectors concentrate to cause bed-curl warping.
2. **Stretch-Dominated ($t/l$) vs. Bending-Dominated ($(t/l)^3$) Cellular Lattices**
   *(Deshpande, Ashby & Fleck 2001, Acta Materialia; Springer Discover Mechanical Engineering 2026, DOI \`10.1007/s44245-026-00218-7\`; Discover Materials 2025, DOI \`10.1007/s43939-025-00285-9\`)*:
   - By **Maxwell's stability criterion** in 2D ($M = b - 2j + 3$), polygons where fewer than 6 struts meet at a vertex node—such as squares (\`"ortho_rib"\`, nodal connectivity $Z = 4$) or hexagons (\`"honeycomb"\`, $Z = 3$)—deform under off-axis shear by **cell-wall bending**, where effective stiffness scales cubically:
     $$\\frac{E^*}{E_s} \\propto \\left(\\frac{t}{l}\\right)^3$$
   - In contrast, equilateral triangles (\`"isogrid"\`, nodal connectivity $Z = 6$) are **kinematically rigid trusses**: their walls carry load in pure **axial tension and compression (stretch-dominated)**:
     $$\\frac{E^*}{E_s} \\propto \\left(\\frac{t}{l}\\right)^1$$
   - Furthermore, because **6 ribs meet at every \`"isogrid"\` vertex node**, a thick \`1.60 mm\` rib creates an oversized \`~3.0 mm\` solid plastic blob at every triangle corner. Scaling \`"isogrid"\` ribs down by \`22%\` (\`k_mode = 0.78\`) and scaling \`rib_t\` proportionally to \`cell_size\` (preserving the critical buckling ratio $t/l \\approx 0.17\\text{–}0.22$) eliminates nodal mass bloat while keeping full truss buckling strength.
3. **Functionally Graded Cellular Cores**
   *(Polymers / PMC 2024 \`PMC11206172\`; Sukia et al. 2026, Composites Part C \`S2452213926000501\`)*:
   - Recent experimental compression and bending studies on 3D-printed gradient honeycombs prove that **uniform cell-wall thickness has the lowest specific load capacity**. Keeping thicker cell walls along the outer perimeter frame and top/bottom face sheets while thinning interior neutral-zone cell walls yields higher stiffness per gram of filament.
4. **Slicer Physics: The Arachne Variable-Width Perimeter Engine**
   *(Kuipers, Doubrovski, Wu & Wang 2020, Computer-Aided Design / \`arXiv:2004.13497\`)*:
   - Older classic slicers could only extrude fixed \`0.40 mm\` wide lines, so a \`1.10 mm\` or \`1.35 mm\` rib left hollow internal voids or triggered violent zig-zag gap-fill vibration.
   - **Bambu Studio, OrcaSlicer, PrusaSlicer, and Cura** now use the **Arachne medial-axis variable-width wall generator**, which continuously modulates nozzle flow and line width between \`0.30 mm\` and \`0.60 mm\` (\`75%–150%\` of \`FDM_NOZZLE_D\`). Any shape-adaptive rib thickness in \`0.95–1.60 mm\` slices into \`2\`, \`3\`, or \`4\` tightly fused, 100% solid contour loops with zero gap-fill waste.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>C. 💡 ELI5 (Explain Like I'm 5): The Eggshell, the Bicycle Wheel &amp; the Smart Piping Bag</strong></summary>

Imagine you are building a fort out of cardboard and frosting:
1. **Why Round Shapes Need Thinner Walls (The Eggshell Trick)**:
   - Hold a **flat sheet of cardboard** by its edges and push the middle—it bends easily unless you make it super thick.
   - Now roll that exact same thin cardboard into a **round tube** or shape it like an **eggshell dome**. Suddenly, when you push on it, the curve locks against itself like a stone arch bridge! That is why a round tea coaster (\`st31\`) or dome (\`er09\`) can use a slimmer wall (\`fdm_shape_wall_t\`) and a slimmer outer border ring (\`fdm_shape_rim_w\`) than a flat square box and still be rock-solid.
2. **Why Triangle Ribs Can Be Slimmer Than Square Ribs (The Bicycle Frame Trick)**:
   - If you tape four drinking straws into a **square** and push sideways on a corner, the square squishes flat into a diamond unless the corners are super thick and stiff.
   - If you tape three straws into a **triangle** (like a bicycle frame or bridge truss in \`"isogrid"\` mode), it **cannot squish** unless a straw actually stretches or snaps! Because triangles don't bend at the corners, each triangle wall (\`fdm_shape_rib_t\`) can be slimmer—letting us pack **more cells** inside the base and save even more plastic.
3. **Why Middle Walls Can Be Thinnest (The Beam Trick)**:
   - When you bend a ruler, the top and bottom edges do all the hard work while the very middle barely feels anything. So \`_fdm_radial_grade_scale\` makes the little rooms right in the middle of the base slightly bigger (\`+8%\`) with slimmer walls, while keeping the outer edge walls extra beefy.
4. **How the Printer Draws In-Between Wall Sizes (The Smart Piping Bag — Arachne)**:
   - Old 3D printer software was like a marker with only one fixed tip width (\`0.40 mm\`). If a wall was \`1.05 mm\` wide, two lines (\`0.80 mm\`) left a gap and three lines (\`1.20 mm\`) wouldn't fit. Modern slicers use **Arachne**, which squeezes the frosting piping bag slightly harder or softer so two \`0.525 mm\` lines fill a \`1.05 mm\` wall with zero gaps!

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>D. HOW It Works in Code (<code>lib/fdm_std.scad</code> &amp; <code>site/js/mesh-builder.js</code>)</strong></summary>

In \`lib/fdm_std.scad\`, \`fdm_structural_core_cutter\` has **\`shape_adaptive = true\` enabled by default**, so every existing and new model automatically benefits from shape-adaptive ribs, rims, and radial grading. You can also call the three helper functions directly when sizing outer shells and bosses:

\`\`\`openscad
include <fdm_std.scad>

// 1. Compute curvature-adaptive outer housing wall thickness:
//    - "rect"   (80 mm span, structural) -> 1.60 mm (4 loops)
//    - "hex"    (80 mm span, structural) -> 1.40 mm (3 Arachne loops)
//    - "circle" (80 mm span, structural) -> 1.30 mm (3 loops)
//    - "dome"   (60 mm span, light)      -> 1.05 mm (FDM_MIN_WALL_CURVED)
wall_t = fdm_shape_wall_t(shape = "circle", span_mm = 80.0, load_class = "structural");
fdm_assert_wall(wall_t, name = "wall_t", shape = "circle");

// 2. Carve a shape-adaptive 51°-vaulted core (shape_adaptive = true by default):
difference() {
    cylinder(h = 6.0, d = 80.0, $fn = 72);
    fdm_structural_core_cutter(
        w = 80.0, d = 80.0, h = 3.8,
        mode = core_pattern,   // e.g. "radial_web" or "isogrid"
        shape = "circle",      // slims rim_w (3.0 -> 2.35 mm) & rib_t (1.6 -> 1.15 mm)
        cell_size = 5.2,
        rib_t = 1.6,
        rim_w = 3.0,
        shape_adaptive = true  // enables fdm_shape_rib_t + fdm_shape_rim_w + radial grading
    );
}
\`\`\`

| Geometry / Mode Combination | Classic Fixed \`rib_t\` / \`rim_w\` | Shape-Adaptive \`rib_t_eff\` / \`rim_w_eff\` | Slicer Perimeter Loops (Arachne) | Physical Reason for Reduction |
| :--- | :---: | :---: | :---: | :--- |
| **\`"ortho_rib"\` in \`"rect"\` box** | \`1.60 mm\` / \`3.00 mm\` | **\`1.50 mm\` / \`2.90 mm\`** | \`4\` loops | Long unbraced \`0°/90°\` box webs + \`90°\` corners need maximum plate bending stiffness ($t^3$). |
| **\`"honeycomb"\` in \`"rect"\` tray** | \`1.60 mm\` / \`3.00 mm\` | **\`1.35–1.40 mm\` / \`2.90 mm\`** | \`3\` wide loops | $120^\\circ$ hex cell walls share biaxial compression and shorten unbraced cell-wall length $l$. |
| **\`"diamond_truss"\` in \`"rect"\` dock** | \`1.60 mm\` / \`3.00 mm\` | **\`1.30 mm\` / \`2.90 mm\`** | \`3\` loops | $\\pm 45^\\circ$ X-bracing aligns webs directly with principal diagonal shear trajectories ($\\tau_{xy}$). |
| **\`"isogrid"\` in \`"rect"\` plaque** | \`1.60 mm\` / \`3.00 mm\` | **\`1.20–1.25 mm\` / \`2.90 mm\`** | \`3\` loops | Stretch-dominated triangular truss ($Z=6$, $E^* \\propto t/l$); prevents heavy 6-way nodal blobs. |
| **\`"radial_web"\` in \`"circle"\` coaster** | \`1.60 mm\` / \`3.00 mm\` | **\`1.15 mm\` / \`2.20 mm\`** | \`2–3\` Arachne loops | Closed circular hoop rings ($\\sigma_\\theta = p r / t$) + zero corner warp; fits extra outer cell ring. |
| **Central Neutral Cells ($\\rho \\to 0$)** | \`100%\` \`rib_t\` | **\`~0.95–1.05 mm\`** (\`+8%\` cavity) | \`2\` wide Arachne loops | Bending shear vanishes near centroid (\`_fdm_radial_grade_scale\`); \`50.9°\` roof slope stays exact. |
| **Multi-Tier Deep Zones (\`[zx, zy, zw, zd, zh]\`)** | Uniform \`h = 3.4 mm\` | **\`zh = 4.8..10.5 mm\`** (deep) & **\`1.7 mm\`** (rotors) | \`2–4\` tall vertical shear webs | Eliminates heavy bottom bricks inside thick pedestals/wedges (\`_fdm_cell_zone_h\`) while slimming exterior plaques to \`4.4–5.8 mm\`. |

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Utility Functions &amp; Constants Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`fdm_structural_core_cutter\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Multi-mode 3D vaulted structural core cutter (\`w, d, h, mode, cell_size, rib_t, rim_w, zones, keepouts, shape_adaptive\`) | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 38% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| \`fdm_shape_wall_t\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Curvature-adaptive outer shell wall thickness (\`shape, span_mm, load_class, base_t\`) | Round domes and cylinders work like stone arches or eggshells, so this helper automatically makes curved walls slightly thinner and lighter than flat box walls without losing strength. |
| \`fdm_shape_rib_t\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Topology- and $t/l$-adaptive cellular rib wall thickness (\`mode, cell_size, shape, h_core, base_rib_t\`) | Triangle trusses (like bicycle frames) and small cells don't bend like big square walls, so this helper trims internal rib thickness to 2–3 tight Arachne slicer loops so more cells fit inside. |
| \`fdm_shape_rim_w\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Shape-adaptive outer perimeter foundation rim width (\`shape, w, d, base_rim_w\`) | Circular coasters and hex tiles don't have sharp 90° corners that try to peel off the print bed, so this helper slims down their outer border ring to make room for more lightweighting cells. |
| \`_fdm_radial_grade_scale\` | \`lib/fdm_std.scad\` (\`_fdm_\` = Internal Fused Deposition Modeling Standard Library helper) | Radial functional grading multiplier expanding central low-shear cell cavities up to \`+8%\` (\`cx, cy, w_in, d_in, r_in, rib_t_eff, h_cell, h_cone\`) | Makes the little honeycomb rooms right in the middle of a base slightly wider (with slimmer walls) because the outer edges do the heavy lifting, saving extra plastic in the center. |
| \`FDM_MIN_WALL_CURVED\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Minimum curved/hoop shell wall thickness (\`1.05 mm\`) for circular cylinders, domes, and spheres | The safe minimum wall thickness (1.05 mm) for round tubes and domes whose curved arch shape naturally resists squishing. |
| \`FDM_MIN_RIB_ARACHNE\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Minimum internal cellular rib thickness (\`0.95 mm\` = 2 adaptive Arachne perimeter loops) | The slimmest internal honeycomb rib (0.95 mm) that Bambu Studio's smart Arachne wall generator can print as 2 solid, gap-free plastic lines. |
| \`_fdm_vaulted_cell_3d\` | \`lib/fdm_std.scad\` (\`_fdm_\` = Internal Fused Deposition Modeling Standard Library helper) | Single convex \`hull()\` prism + 50.9° point-apex pyramid cell (\`r_cell, h_wall, h_cone, fn_cell, rot_deg, h_override\`) | One single honeycomb or triangle room with straight vertical walls and a pointy 51° pyramid roof on top—so the printer can seal the roof of every little room with zero support scaffolding. |
| \`_fdm_cell_allowed\` | \`lib/fdm_std.scad\` (\`_fdm_\` = Internal Fused Deposition Modeling Standard Library helper) | Analytic predicate verifying that all boundary sample points of a candidate cell lie inside safe zones and clear of keep-outs | A smart cookie-cutter rule that checks if a whole honeycomb cell fits safely inside the base before stamping it—so we never cut half-cells or poke into screw holes or magnets. |
| \`_fdm_xy_in_zone\` | \`lib/fdm_std.scad\` (\`_fdm_\` = Internal Fused Deposition Modeling Standard Library helper) | Tests whether point \`(x, y)\` lies inside a safe \`[x_min, x_max, y_min, y_max]\` structural core zone | An inside-the-lines check that asks: is this point safely inside the allowed rectangle or circle area of the base? |
| \`_fdm_xy_clear_of_keepouts\` | \`lib/fdm_std.scad\` (\`_fdm_\` = Internal Fused Deposition Modeling Standard Library helper) | Tests whether point \`(x, y)\` clears all circular (\`[kx, ky, kr]\`) and rectangular hardware keep-out zones | A keep-away check that makes sure honeycomb holes stay a safe distance away from screw holes, magnets, and spinning axles. |

</details>`,
  },
  {
    slug: "03-overhangs-bridging-and-support-free-vaults",
    number: 3,
    track_id: "starter",
    level: "Starter",
    reading_minutes: 9,
    title: "Defying Gravity: The 45° Overhang Law, Self-Supporting Vaults & Zero-Support Design",
    subtitle:
      "Why molten plastic droops beyond 45–50° from vertical (nz < -0.6428), straight bridging vs. curved mid-air arcs, 45° conical magnet domes, NopSCADlib teardrop bores, and straight-bridged T-slot keyholes.",
    doc_path: "docs/blogs/03-overhangs-bridging-and-support-free-vaults.md",
    example_models: [
      "golden_snitch",
      "er05_hex_isolator_acoustic_wall_tile",
      "er01_lcars_wall_header_tile",
      "er12_deflector_dish_ambient_wall_lamp",
    ],
    glossary_ids: [
      "overhang_45_rule",
      "bridging",
      "conical_vault_roof",
      "teardrop_bore",
      "keyhole_t_slot",
      "layer_height",
    ],
    markdown: `# Defying Gravity: The 45° Overhang Law, Self-Supporting Vaults & Zero-Support Design

- **Track**: Track 1 — Absolute Starter Essentials
- **Difficulty**: Starter → Intermediate (**Computer-Aided Design (CAD)**, **Design for Manufacturability (DFM)** & Overhang Physics)
- **Reading Pace**: ~9 minutes
- **Real-World Catalog Examples**: \`golden_snitch\`, \`er05_hex_isolator_acoustic_wall_tile\` (**Engineering Room Decor (\`er\`) Series #05**), \`er01_lcars_wall_header_tile\` (**Library Computer Access and Retrieval System (LCARS)** Header Tile), \`st38_ferengi_latinum_coin_sorter\` (**Star Trek (\`st\`) Series #38**)

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function (such as \`st_mag_pocket_bottom\`, \`fdm_teardrop_2d\`, \`er_keyhole_thru\`, \`analyze_mesh\`, or \`verify_keyhole_lip_mesh\`) is an interactive annotation—**hover or press \`Tab\` for an instant tooltip**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why 3D Printers Struggle With Mid-Air Overhangs</strong></summary>

Because a **Fused Deposition Modeling (FDM)** **Three-Dimensional (3D)** printer nozzle deposits molten thermoplastic onto the layer below it, each new perimeter bead must overlap at least **50% of the width of the previous layer's bead** (measured in **millimeters (\`mm\`)**).

- When a wall leans outward at **\`45°\` from vertical** (\`45°\` from horizontal) with a \`0.20 mm\` layer height (\`FDM_LAYER_H\`) and \`0.40 mm\` extrusion width (\`FDM_NOZZLE_D\`), each new layer steps outward by \`0.20 mm\`—resting squarely on \`50%\` (\`0.20 mm\`) of the \`0.40 mm\` bead below it.
- Beyond **\`50–55°\` from vertical** (where the triangle outward unit normal vector's Z-component drops below **\`nz < -sin(40°) = -0.6428\`**), the outer half of the nozzle extrudes over empty air, causing filament loops to droop downward.
- At **\`90°\` from vertical (\`nz = -1.0\`, a flat horizontal ceiling)**, plastic extruded over a wide open chamber collapses unless supported by disposable scaffolding (**supports**) or anchored as a straight two-point **bridge**.

\`\`\`text
  SAFE 45° OVERHANG (50% Bead Overlap)      UNSUPPORTED 70° OVERHANG (Droops!)
           ┌────────┐                                    ┌────────┐
         ┌─┴──────┐ │ 0.20 mm layer                   ┌──┴─────┐  │ (Over empty air!)
       ┌─┴──────┐ └─┘                               ┌─┴──────┐ └──┘
     ┌─┴──────┐ └─┘                               ┌─┴──────┐ └──┘
     └────────┘                                   └────────┘
     ◄─ 0.40 ─►                                   ◄─ 0.40 ─►
\`\`\`

In our automated **Design for Manufacturability (DFM)** validator (\`scripts/scad_utils.py\`), the mesh-analysis utility function \`analyze_mesh()\` sums the surface area (in **square millimeters (\`mm²\`)**) of all downward-facing triangles at elevation \`z > 0.60 mm\` whose normal vector satisfies \`nz < -0.6428\` (\`> 50°\` from vertical) into **\`steep_overhang_mm2\`**. Whenever \`steep_overhang_mm2 < 25.0 mm²\`, the part prints with **\`Supports: None needed\`**.

\`\`\`mermaid
flowchart TD
  FEAT["Internal Cavity or Overhanging Feature<br/>at Elevation z > 0.60 mm"] --> ANGLE{"Downward Surface Normal<br/>Z-Component (nz)"}
  ANGLE -->|"0°..45° from Vertical<br/>(nz >= -0.6428)"| SAFE["Self-Supporting (>= 50% Bead Overlap)<br/>0.0 mm² Steep Overhang — Zero Supports"]
  ANGLE -->|"Horizontal Bore<br/>Along X or Y"| TEAR["Use 45° Truncated Teardrop<br/>fdm_teardrop_2d / fdm_teardrop_bore_y"]
  ANGLE -->|"Underside Magnet or<br/>Structural Core Cell"| CONE["Use 45°..51° Conical/Pyramidal Vault Roof<br/>st_mag_pocket_bottom / _fdm_vaulted_cell_3d"]
  ANGLE -->|"Rear Wall-Mount<br/>Screw Keyhole"| TSLOT["Use Straight-Bridged Rectangular T-Slot<br/>er_keyhole_thru + 45° Gabled Ceiling"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Five Engineering Techniques to Eliminate Supports Forever</strong></summary>

Disposable supports waste filament, add post-print cleanup, and leave rough scars on shiny **Silk Polylactic Acid (Silk PLA)** or mating mechanical surfaces. Here are the 5 geometric patterns and utility modules used across our 133 models to eliminate supports:

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Technique 1: <code>45°</code> Conical &amp; Pyramidal Vault Roofs (<code>st_mag_pocket_bottom</code>)</strong></summary>

When cutting a press-fit pocket on the underside (**Build Plate Datum \`Z = 0\`**) of a dock or coaster for an \`8 × 3 mm\` neodymium disc magnet (\`d = 8.28 mm, h = 3.20 mm\`), a simple cylinder (\`cylinder(h = 3.2, d = 8.28)\`) leaves an \`8.28 mm\` wide flat ceiling at \`z = 3.20 mm\`.
Instead, we call \`st_mag_pocket_bottom(8.28, 3.2)\`—a shared utility module in our **Star Trek LCARS Shared Library (\`lib/startrek_lcars.scad\`, prefix \`st_\`)** that carves a bottom-entry neodymium magnet press-fit barrel topped with a self-supporting **\`45°\` conical vault roof** tapering from radius \`r1 = 4.14 mm\` down to \`r2 = 1.49 mm\` at \`z = 5.08 mm\`. The magnet seats flush against the \`z = 3.20 mm\` perimeter shoulder while the conical roof closes inward layer-by-layer with **zero supports**.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 2: NopSCADlib <code>45°</code> Teardrop Horizontal Bores (<code>fdm_teardrop_2d</code> &amp; <code>fdm_teardrop_bore_y</code>)</strong></summary>

A horizontal circular hole drilled through a vertical wall (along the X or Y axis) has a tangent top arch whose slope approaches \`90°\` overhang at its crown, causing the top of the bore to sag into an oval that binds shafts or screws.
In our **Fused Deposition Modeling Standard Library (\`lib/fdm_std.scad\`, prefix \`fdm_\`)**, the **Two-Dimensional (2D)** profile utility module \`fdm_teardrop_2d(d, truncate = true)\` (and its 3D horizontal extrusion wrapper \`fdm_teardrop_bore_y(len, d)\`, patterned after Chris Palmer's **NopSCADlib** library and **Belfry OpenSCAD Library v2 (BOSL2)** \`teardrop2d\`) replaces the top \`45°..135°\` arc of a horizontal circle with a **\`45°\` tangent gable roof** (truncated slightly at height \`cap_h = 0.575 * d\`), printing true-to-gauge without support material.

\`\`\`text
  STANDARD HORIZONTAL CIRCLE        45° TRUNCATED TEARDROP (fdm_teardrop_2d)
         ╭──────╮ (Sags at crown!)            ┌────┐  ← Short 1.5 mm flat bridge
       ╱          ╲                          ╱ 45°  ╲
      │     ＋     │                        │   ＋   │ ← True circular lower journal
       ╲          ╱                          ╲      ╱
         ╰──────╯                              ╰──╯
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 3: Straight-Bridged Rectangular T-Slot Keyholes (<code>er_keyhole_thru</code>)</strong></summary>

Wall-mounted plaques (\`er01\`, \`er02\`, **Grand Theft Auto VI (\`gt\`) Series** \`gt06\`, **National Animal Faces (\`na\`) Series** \`na01..na05\`) need a rear keyhole slot on \`Z = 0\` that accepts an \`8.8 mm\` screw head and slides down onto a \`4.6 mm\` screw shaft behind a \`1.4 mm\` retaining lip.
- **Anti-Pattern (Broken)**: Cutting the inner screw-head undercut with a circular cylinder (\`d = 9.2 mm\`) at \`z = 1.4 mm\` forces the slicer to print a **curved semicircular overhang in mid-air** over the narrow slot. Because a nozzle pulling filament around a curve in mid-air pulls the strand inward like a bowstring, the cord blocks the screw head!
- **Proven Pattern (\`er_keyhole_thru\` in \`lib/engineering_decor_lib.scad\`)**:
  - \`er_keyhole_thru(total_h, head_d, shaft_d, slot_len)\` is a shared wall-mount utility module in our **Engineering Room Decor Shared Library (\`lib/engineering_decor_lib.scad\`, prefix \`er_\`)**.
  - It carves a **rectangular T-slot undercut (\`z = 1.4 .. 3.6 mm\`, width \`uc_w = head_d + 0.4 mm\`) topped by a \`45°\` gabled ceiling (\`z = 3.6 .. 5.6 mm\`)**.
  - Because the undercut walls are parallel to the Y-axis, the slicer bridges **in straight horizontal lines across X** from one solid wall to the other (\`~4.6 mm\` span), producing a razor-sharp retaining lip (\`z = 0..1.4 mm\`) verified in 3D by \`verify_keyhole_lip_mesh()\` (our Python 3D triangle mesh auditor in \`scripts/scad_utils.py\` that checks for \`>= 12.0 mm²\` of intact retaining-lip shelf area and \`0.0 mm²\` of eroded \`Z = 0\` bed floor).

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 4: Flared Pedestal Collars for Spheres (<code>golden_snitch.scad</code>)</strong></summary>

A free-standing sphere resting on a flat table has overhangs from \`90°\` down to \`45°\` across its entire lower polar cap (\`z = 0 .. r_outer * (1 - cos(45°))\`).
In \`models/golden_snitch/golden_snitch.scad\`, the ornate chalice pedestal flares upward to meet the \`r = 58.0 mm\` sphere tangentially at the \`45°\` south latitude circle (\`pedestal_h = 29.5 mm\`, \`sphere_z = 70.0 mm\`). The steep lower polar overhang is completely absorbed inside the pedestal, allowing the outer gold sphere to print with **zero external supports**.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 5: Enclosed <code>45°</code> Conical Chambers &amp; Safety Hoods (<code>er24</code>, <code>golden_snitch</code>)</strong></summary>

Any hollow interior cavity—such as the secret keepsake chamber inside \`golden_snitch.scad\` or the hinged Cherry MX mechanical switch safety flip-cover hood in \`er24_warp_core_ejection_prod_deploy_flip_cover.scad\`—is roofed with a \`45°\` conical or arched vault rather than a flat ceiling. That allows you to enable **"On build plate only"** in Bambu Studio so supports are never generated inside enclosed chambers where they would be trapped.

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`st_mag_pocket_bottom\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | Underside press-fit neodymium magnet barrel (\`d = 8.28\` or \`6.28 mm\`) topped with a 45° self-supporting conical vault roof | A hole on the bottom of a stand where you press in a round fridge magnet, topped with a pointy 45° wizard-hat cone roof so the printer can close the ceiling in mid-air without scaffolding. |
| \`fdm_teardrop_2d\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | 2D NopSCADlib/BOSL2 teardrop profile (\`d, truncate = true\`) replacing the top 90° crown with a 45° tangent gable | A 2D hole stencil shaped like an upside-down water drop (with a pointy 45° tent roof on top of a circle) so sideways holes print round without the ceiling drooping. |
| \`fdm_teardrop_bore_y\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | 3D horizontal teardrop bore extruded along the Y-axis (\`len, d, truncate = true\`) | When you dig a sideways tunnel through soft plastic, a flat round ceiling caves in—so this punches a sideways tunnel with a pointy 45° tent roof on top so hinge pins and cables slide through smoothly without supports! |
| \`er_keyhole_thru\` | \`lib/engineering_decor_lib.scad\` (\`er_\` = Engineering Room Decor Shared Library) | Straight-bridged rectangular T-slot wall-mount keyhole cutter (\`total_h = 8.0, head_d = 8.8, shaft_d = 4.6, slot_len = 8.0\`) | The keyhole slot on the back of a wall plaque that hooks onto a wall screw—built with straight flat walls inside so the printer can string tight straight lines across the gap like a suspension bridge. |
| \`verify_keyhole_lip_mesh\` | \`scripts/scad_utils.py\` (Python 3D mesh verification utility) | Inspects compiled \`.STL\` triangles to verify \`>= 12.0 mm²\` of keyhole retaining-lip shelf at \`z = 1.3..1.75 mm\` and \`0.0 mm²\` of eroded \`Z = 0\` floor | A safety inspector that checks the 3D keyhole slot on the back of a wall plaque to make sure the plastic ledge holding the wall screw wasn't accidentally cut away. |
| \`analyze_mesh\` | \`scripts/scad_utils.py\` (Python DFM validation utility) | Measures \`steep_overhang_mm2\` across all downward-facing triangles (\`nz < -0.6428\`) at \`z > 0.60 mm\` | An automated X-ray inspector that checks a 3D model file to make sure it has no leaks, sits flat on the print bed, needs no messy support scaffolding, and won't poke holes through thin floors. |

</details>`,
  },
  {
    slug: "04-dimensional-accuracy-clearances-and-hardware-fit",
    number: 4,
    track_id: "structural",
    level: "Intermediate",
    reading_minutes: 10,
    title: "Why a 3 mm Peg Won't Fit a 3 mm Hole: Clearances, Polyholes & Real-World Hardware Fit",
    subtitle:
      "Polygonal chord undersizing (cos(180°/n)), nophead circumscribed polyholes (r_poly), first-layer elephant's-foot chamfers, calibrated Bambu fit classes, magnet floor septums (>= 0.60 mm), and sourced everyday object dimensions.",
    doc_path: "docs/blogs/04-dimensional-accuracy-clearances-and-hardware-fit.md",
    example_models: [
      "st02_tricorder_magsafe_stand",
      "er23_chief_engineer_6key_cherry_mx_macro_console",
      "rf01_pocket_brick_handheld_fidget_pad",
      "st14_borg_alcove_mag_parts_tray",
    ],
    glossary_ids: [
      "polyhole_compensation",
      "calibrated_clearances",
      "elephants_foot",
      "magnet_floor_septum",
      "cherry_mx_socket",
      "heatset_insert",
    ],
    markdown: `# Why a 3 mm Peg Won't Fit a 3 mm Hole: Clearances, Polyholes & Real-World Hardware Fit

- **Track**: Track 2 — Structural Mechanics & Multi-Mode Lightweighting
- **Difficulty**: Intermediate (Metrology, Tolerances & Hardware Integration)
- **Reading Pace**: ~10 minutes
- **Real-World Catalog Examples**: \`st02_tricorder_magsafe_stand\` (**Star Trek Library Computer Access and Retrieval System (\`st\`) Series #02**), \`er23_chief_engineer_6key_cherry_mx_macro_console\` (**Engineering Room Decor (\`er\`) Series #23**), \`rf01_pocket_brick_handheld_fidget_pad\` (**Retro 1990s/2000s Fidget (\`rf\`) Series #01**), \`st14_borg_alcove_mag_parts_tray\`

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function/constant (such as \`r_poly\`, \`fdm_poly_cylinder\`, \`er_cherry_mx_keycap\`, \`st_mag_pocket_bottom\`, \`st_hex_2d\`, or \`analyze_mesh\`) is interactive—**hover or press \`Tab\` to view its inline helper tooltip**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Beginner's First Mechanical Surprise</strong></summary>

Every new **Three-Dimensional (3D)** printing enthusiast eventually designs a \`10.0\` millimeter (\`mm\`) cylindrical peg and a \`10.0 mm\` cylindrical hole in **Computer-Aided Design (CAD)**, prints both on a **Fused Deposition Modeling (FDM)** printer, and discovers that **the peg refuses to enter the hole**—often measuring \`10.15 mm\` on the peg and \`9.65 mm\` inside the bore!

Three physical phenomena cause this \`0.40–0.50 mm\` interference:

1. **Polygonal Chord Undersizing (\`cos(180° / n)\`)**:
   - OpenSCAD approximates a cylinder of radius $r$ with an inscribed regular $n$-sided polygon (controlled by the special OpenSCAD facet-count variable \`$fn\`) whose vertices lie on the circle of radius $r$.
   - The flat midpoint (apothem) of each polygon chord lies closer to the center at:
     $$r_{\\text{inscribed}} = r \\cdot \\cos\\left(\\frac{180^\\circ}{n}\\right)$$
   - For a small hole with \`$fn = 16\`, $\\cos(11.25^\\circ) = 0.9808$, immediately shrinking the hole diameter by \`~2%\` before slicing even begins!
2. **Inward Centripetal Filament Pull & Corner Die Swell**:
   - As the nozzle traces a small concave circular perimeter, viscous tension in the molten **Polylactic Acid (PLA)** or **Polyethylene Terephthalate Glycol-modified (PETG)** strand pulls the bead slightly toward the center of curvature, shrinking internal holes by an additional \`0.10–0.15 mm\`.
3. **First-Layer Elephant's Foot (\`Z = 0\` Squish)**:
   - To guarantee bed adhesion, Layer 1 (\`z = 0.00..0.20 mm\`) is pressed firmly against the heated **Polyetherimide (PEI)** build plate (**Build Plate Datum \`Z = 0\`**), flaring the bottom \`0.2–0.4 mm\` of outer walls outward and inner bores inward by \`~0.15 mm\`.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. The Solution: Nophead Circumscribed Polyholes (<code>r_poly</code> &amp; <code>fdm_poly_cylinder</code>) &amp; Bottom Chamfers</strong></summary>

In our **Fused Deposition Modeling Standard Library (\`lib/fdm_std.scad\`, prefix \`fdm_\`)**, we eliminate polygonal undersizing using **Chris Palmer's (nophead / NopSCADlib) circumscribed polyhole formula**, implemented by the utility function \`r_poly(d, n)\` and the 3D cylinder utility module \`fdm_poly_cylinder(h, d, n, center)\`. These expand the polygon radius so the flat midpoints of the facets touch the nominal circle diameter $d$:

$$r_{\\text{poly}}(d, n) = \\frac{d / 2}{\\cos(180^\\circ / n)}, \\quad n = \\max\\left(12, \\min\\left(64, \\left\\lceil \\frac{\\pi \\cdot d}{0.4} \\right\\rceil\\right)\\right)$$

\`\`\`openscad
// From lib/fdm_std.scad:
function r_poly(d, n = 32) = (d * 0.5) / cos(180 / n);
module fdm_poly_cylinder(h, d, n = undef, center = false) {
    fn_eff = is_undef(n) ? fdm_poly_n(d) : n;
    cylinder(h = h, r = r_poly(d, fn_eff), center = center, $fn = fn_eff);
}
\`\`\`
And on tight \`Z = 0\` sockets—such as the \`+\`-shaped Cherry MX mechanical keyboard switch cross-stem mortise (\`4.22 × 1.36 mm\`) inside \`er_cherry_mx_keycap()\` (a shared keycap generator utility module in our **Engineering Room Decor Shared Library \`lib/engineering_decor_lib.scad\`, prefix \`er_\`**)—we add a **\`45°\` first-layer lead-in chamfer (\`z = 0.00..0.45 mm\`, controlled by the \`lib/fdm_std.scad\` constant \`FDM_ELEPHANT_CHAMFER = 0.50 mm\`)** so first-layer squish never pinches the switch stem.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Calibrated Bambu Lab Fit Classes (<code>0.4 mm</code> Nozzle, PLA / Silk PLA / PETG)</strong></summary>

Even with circumscribed polyholes, mating 3D-printed parts require intentional **per-side radial clearance** defined by standard utility constants in \`lib/fdm_std.scad\`:

| Fit Class | Utility Constant in \`fdm_std.scad\` | Per-Side Clearance | Diametral Gap ($2c$) | Mechanical Feel & Typical Application |
| :--- | :--- | :---: | :---: | :--- |
| **Permanent Press Fit** | \`FDM_CLEARANCE_PRESS\` | **\`0.12 mm\`** | \`0.24 mm\` | Tight interference fit; requires firm thumb pressure. Used for hex splines (\`kinetic_sign\`), alignment dowels, and neodymium magnet pockets (\`8.00 mm\` magnet → \`8.28 mm\` polyhole) |
| **Belfry OpenSCAD Library v2 (BOSL2) \`$slop\`** | \`$slop\` | **\`0.15 mm\`** | \`0.30 mm\` | Calibrated printer allowance driving BOSL2 \`get_slop()\` joiners and threads |
| **Snug Tenon / Slip Fit** | \`FDM_CLEARANCE_SNUG\` | **\`0.20 mm\`** | \`0.40 mm\` | Smooth push-together fit that holds by friction without glue. Used for Golden Snitch wing tenons (\`golden_snitch.scad\`) and interlocking tile dovetails (\`er01\`) |
| **Sliding Drawer / Rotary Journal** | \`FDM_CLEARANCE_SLIP\` | **\`0.25 mm\`** | \`0.50 mm\` | Free-running linear or rotary motion without wobble. Used for rotary axle bores (\`st_rotary_ratchet_socket\` in \`lib/startrek_lcars.scad\`), Borg drawer boxes (\`st49\`), and planetary gear journals |
| **Hinged Door / Print-in-Place** | \`FDM_CLEARANCE_HINGE\` | **\`0.38 mm\`** | \`0.76 mm\` | Prevents adjacent walls from fusing across layer lines. Used for hinged Snitch doors (\`door_gap = 0.38 mm\`) and safety flip-covers (\`er24\`) |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. The Underside Magnet Septum Law (<code>min_cavity_roof_mm &gt;= 0.60 mm</code>)</strong></summary>

One of the most insidious beginner CAD bugs happens when a designer places an \`8 × 3 mm\` magnet pocket using \`st_mag_pocket_bottom(8.28, 3.2)\` (our underside magnet-pocket utility module in \`lib/startrek_lcars.scad\`) on the underside (\`Z = 0\`) of a parts tray or planter, and then carves a screw bowl or reservoir from the top face down to \`z = 4.5 mm\`.

- Why does that fail even though OpenSCAD reports \`is_watertight = True\`?
- Because \`st_mag_pocket_bottom(8.28, 3.2)\` includes a \`3.20 mm\` vertical cylinder **plus** a \`1.88 mm\` tall \`45°\` self-supporting conical roof whose apex reaches **\`z = 5.08 mm\`** (\`z = 3.63 mm\` for \`6 × 2 mm\` magnets)!
- If an overhead bowl floor sits at \`z = 4.50 mm\`, the magnet cone **punches a hole straight through the bowl floor** (or leaves a paper-thin \`1\`-layer \`< 0.20 mm\` skin that tears when the magnet is pressed in).

\`\`\`text
  BROKEN: Bowl Floor at z = 4.8 mm          CORRECT: Bowl Floor at z >= 5.8 mm
   (Magnet cone pierces floor!)              (>= 0.72 mm = 4 solid layers of septum!)
  ─────┐                     ┌─────         ─────┐                     ┌─────
       └─────────────────────┘ z = 4.8           └─────────────────────┘ z = 5.80 mm
                 ╱▲╲ z = 5.08 peak               ░░░░░ >= 0.72 mm ░░░░░  ▲ Solid Septum
                ╱   ╲                                      ╱▲╲ z = 5.08  ▼
               │ MAG │                                    │MAG│
  ─────────────┘     └───────────── Z=0     ──────────────┘   └────────────── Z=0
\`\`\`

In \`scripts/scad_utils.py\`, the mesh-inspection utility function \`analyze_mesh()\` automatically detects every underside cavity cap at \`z ∈ [3.50, 3.68] mm\` (\`6×2 mm\` magnet) and \`z ∈ [5.00, 5.15] mm\` (\`8×3 mm\` magnet) and **ray-casts upward in 3D** to measure \`min_cavity_roof_mm\`, failing any design with \`< 0.60 mm\` (\`3\` solid FDM layers) of floor septum.

\`\`\`mermaid
flowchart LR
  NOM["Target Nominal Diameter d"] --> POLY["(1) Circumscribed Polyhole<br/>r_poly(d, n) = (d/2) / cos(180°/n)"]
  POLY --> CHAM["(2) Z = 0 Elephant's-Foot Relief<br/>45° Bottom Chamfer (0.45..0.50 mm)"]
  CHAM --> FIT{"(3) Select Radial Fit Class"}
  FIT -->|"Permanent Spline / Magnet"| PRESS["FDM_CLEARANCE_PRESS<br/>+0.12 mm per side (+0.24 mm dia)"]
  FIT -->|"Friction Tenon / Dovetail"| SNUG["FDM_CLEARANCE_SNUG<br/>+0.20 mm per side (+0.40 mm dia)"]
  FIT -->|"Rotary Axle / Sliding Drawer"| SLIP["FDM_CLEARANCE_SLIP<br/>+0.25 mm per side (+0.50 mm dia)"]
  FIT -->|"Print-in-Place Hinge"| HINGE["FDM_CLEARANCE_HINGE<br/>+0.38 mm per side (+0.76 mm dia)"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Quick Reference: Sourced Real-World Everyday Object Dimensions</strong></summary>

Whenever you design a functional holder for a real-world object, never guess its dimensions. Use these sourced tolerances enforced by \`scripts/audit_gadget_usability.py\`:

| Real-World Item | Nominal Dimensions | Calibrated Printable Cavity Parameter | Engineering Notes |
| :--- | :--- | :--- | :--- |
| **Apple MagSafe Charger Puck** | \`56.0 × 4.0 mm\` | \`magsafe_puck_d = 56.4 mm\`, depth \`4.2 mm\` | Rotate cavity normal (\`rotate([90 - tilt_deg, 0, 0])\`) onto the backrest slope (\`st02\`, **Grand Theft Auto VI (\`gt\`) Series** \`gt11\`) |
| **Apple AirTag** | \`31.9 × 8.0 mm\` | \`airtag_d = 32.35 mm\` | Pair with 3 radial cantilever snap claws (\`±14°\` relief slits, \`st08\`) |
| **Credit / Identification (ID) Card (International Organization for Standardization / International Electrotechnical Commission (ISO/IEC) 7810)** | \`85.60 × 53.98 × 0.76 mm\` | \`card_inner_l = 86.8 mm\`, \`card_inner_w = 55.2 mm\` | Add \`45°\` overhanging retaining rails (\`st06\`, \`rf16\`) |
| **Cherry MX Mechanical Switch** | \`13.95 × 13.95 mm\` | \`14.05 × 14.05 mm\` square socket (\`er_cherry_mx_socket\`), \`key_pitch = 19.05 mm\` | Surround 360° with solid vertical walls to \`Z = 0\`; keycap stem boss Outer Diameter (\`OD\`) \`d = 5.5 mm\` (\`er23\`, \`gt23\`, \`rf01\`) |
| **Full-Size Secure Digital (SD) & Micro Secure Digital (MicroSD) Cards** | \`24.0 × 2.1 mm\` / \`11.0 × 1.0 mm\` | SD: \`25.0 × 2.65 mm\`; MicroSD: \`11.8 × 1.65 mm\` | Depth \`>= 11 mm\` (SD) / \`>= 7 mm\` (MicroSD) (\`st11\`, \`rf01\`) |
| **1/4-Inch (\`1/4"\`) Hex Screwdriver Bit** | \`6.35 mm\` Across Flats (\`AF\`) | \`hex_bit_af = 6.60 mm\` (\`st_hex_2d(6.60)\`, our 2D hex-socket utility in \`lib/startrek_lcars.scad\`) | Place \`8×3 mm\` magnet under base to magnetize bits (\`st12\`, \`gt09\`, \`rf11\`) |
| **AA & AAA Cylindrical Batteries** | \`14.2 mm\` / \`10.5 mm\` Outer Diameter (\`OD\`) | \`aa_bore_d = 14.8 mm\`; \`aaa_bore_d = 11.0 mm\` | Add vertical flexure relief slits inside divider posts (\`st17\`, \`gt02\`) |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Utility Functions, Modules &amp; Constants Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`r_poly\` | \`lib/fdm_std.scad\` (\`fdm_std\` = Fused Deposition Modeling Standard Library) | Circumscribed Nophead polyhole radius function \`(d * 0.5) / cos(180 / n)\` | Computer circles are actually polygons (like a stop sign) whose flat sides lean inward and make holes slightly too tight—this formula nudges the corners outward just enough so a real round peg fits on the first try. |
| \`fdm_poly_cylinder\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | 3D cylinder module using \`r_poly(d, n)\` so internal bores print true-to-diameter | A smart round hole punch that automatically uses r_poly so any screw, magnet, or pin you push into the printed hole fits without drilling or sanding. |
| \`FDM_ELEPHANT_CHAMFER\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Standard \`0.50 mm\` 45° bottom chamfer height relieving Layer-1 elephant's-foot squish | A tiny 45° bevel shaved around the bottom edge of a hole so the squished first layer of plastic (elephant's foot) doesn't make the hole entrance too tight. |
| \`FDM_CLEARANCE_PRESS\` / \`SNUG\` / \`SLIP\` / \`HINGE\` | \`lib/fdm_std.scad\` (\`FDM_\` = Fused Deposition Modeling Standard Library) | Calibrated per-side radial fit clearances (\`0.12 mm\`, \`0.20 mm\`, \`0.25 mm\`, \`0.38 mm\`) | Calibrated breathing-room gaps (0.12 mm tight press fit, 0.20 mm LEGO-like snug fit, 0.25 mm free-spinning axle fit, 0.38 mm print-in-place hinge gap) so parts fit together without jamming. |
| \`er_cherry_mx_keycap\` | \`lib/engineering_decor_lib.scad\` (\`er_\` = Engineering Room Decor Shared Library) | Generates a Cherry MX keycap with a \`d = 5.50 mm\` stem boss, 45° roof, and \`+\`-shaped Z=0 elephant's-foot chamfer | Builds a custom mechanical keyboard keycap with a +-shaped stem underneath that clicks right onto a real clicky keyboard switch. |
| \`er_cherry_mx_socket\` | \`lib/engineering_decor_lib.scad\` (\`er_\` = Engineering Room Decor Shared Library) | Carves a \`14.05 × 14.05 mm\` Cherry MX switch socket with 1.5 mm top latch lips and 45° under-plate clip undercuts | Cuts the exact square pocket in a control panel so a real mechanical keyboard switch snaps in and clicks solidly. |
| \`st_hex_2d\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 2D regular hexagon profile specified by Across-Flats (\`af\`) dimension (\`af / cos(30°)\`) | A 6-sided honeycomb socket measured across its flat sides so a standard metal screwdriver bit slides right in without wobbling. |
| \`st_mag_pocket_bottom\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | Underside press-fit magnet barrel + 45° conical roof (requires \`>= 0.60 mm\` solid top septum) | A hole on the bottom of a stand where you press in a round fridge magnet, topped with a pointy 45° wizard-hat cone roof so the printer can close the ceiling in mid-air without scaffolding. |

</details>`,
  },
  {
    slug: "05-compliant-mechanisms-rotary-dials-and-sliders",
    number: 5,
    track_id: "mechanisms",
    level: "Advanced",
    reading_minutes: 11,
    title: "Making Plastic Click, Spin & Flex: Rotary Ratchets, Split-Fork Axles & Captive Dovetail Sliders",
    subtitle:
      "How to prevent fused Z = 0 rotary dials using breakaway print sprues, split-fork snap-fit axles (+0.34 mm barb), tangential J-loop click pawls, flush underside ratchet sockets with relief slits, and captive 45° dovetail sliders.",
    doc_path: "docs/blogs/05-compliant-mechanisms-rotary-dials-and-sliders.md",
    example_models: [
      "st07_universal_translator_pen_dock",
      "st13_jefferies_tube_cable_winder",
      "st25_bridge_status_door_slider",
      "er27_transporter_pad_4slider_eq_console",
      "na01_india_bengal_tiger_tricolor_face",
    ],
    glossary_ids: [
      "breakaway_sprue",
      "split_fork_axle",
      "tangential_click_pawl",
      "detent_relief_slit",
      "captive_dovetail_slider",
      "connected_shell",
    ],
    markdown: `# Making Plastic Click, Spin & Flex: Rotary Ratchets, Split-Fork Axles & Captive Dovetail Sliders

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate → Advanced (Mechanical Design & Compliant Flexures)
- **Reading Pace**: ~11 minutes
- **Real-World Catalog Examples**: \`st07_universal_translator_pen_dock\` (**Star Trek Library Computer Access and Retrieval System (\`st\`) Series #07**), \`st13_jefferies_tube_cable_winder\` (**Star Trek (\`st\`) Series #13**), \`st25_bridge_status_door_slider\` (**Star Trek (\`st\`) Series #25**), \`er27_transporter_pad_4slider_eq_console\` (**Engineering Room Decor (\`er\`) Series #27 — Equalizer (EQ) Console**), \`na01_india_bengal_tiger_tricolor_face\` (**National Animal Faces (\`na\`) Series #01**)

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function (such as \`st_click_pawl_2d\`, \`st_internal_ratchet_2d\`, \`st_rotary_axle_post\`, \`st_breakaway_sprue\`, \`st_rotary_ratchet_socket\`, \`st_rotary_ratchet_nubs\`, \`st_dovetail_rail_pair\`, or \`st_dovetail_shutter_plate\`) is an interactive annotation—**hover with your mouse or focus with your keyboard (\`Tab\`)** to see its helper popover, or **click / press \`Enter\`** to open its full parameter & code reference modal.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why Beginner Rotary Dials Print Fused Solid (And How to Fix It)</strong></summary>

Suppose you want to design a tactile clicky Pomodoro timer dial (\`st21\`), a binocular focus wheel (**Grand Theft Auto VI (\`gt\`) Series** \`gt01\`), or a rotary forehead chakra dial (\`na01\`).
- **The Beginner Mistake**: Extruding the stationary outer ratchet ring using \`st_internal_ratchet_2d\` (a **Two-Dimensional (2D)** internal ratchet-tooth ring utility module in our **Star Trek LCARS Shared Library \`lib/startrek_lcars.scad\`, prefix \`st_\`**) AND the inner click-pawl rotor using \`st_click_pawl_2d\` (a 2D tangential J-loop compliant cantilever click-pawl utility module in \`lib/startrek_lcars.scad\`) from the **Build Plate Datum (\`Z = 0\`)** at the same horizontal \`(X, Y)\` center. Because both sit on the solid base plate floor at \`z = 0..5.8\` millimeters (\`mm\`), OpenSCAD unions them into **one immovable block of plastic**.
- **The Proven Engineering Solution (Side-by-Side \`Z = 0\` Layout + Breakaway Sprue)**:
  1. **Part A (Stationary Stator + Split-Fork Snap Axle)**: Prints on \`Z = 0\` at \`[0, 0]\` with the internal ratchet ring (\`st_internal_ratchet_2d\`) and a central compliant snap-fit axle post generated by \`st_rotary_axle_post\` (our 3D split-fork snap-fit axle utility module in \`lib/startrek_lcars.scad\`).
  2. **Part B (Click-Pawl Rotor / Thumb Wheel / Lid)**: Translated side-by-side onto \`Z = 0\` (\`translate([rotor_cx, 0, 0])\`) so both Part A and Part B rest flat on the build plate with zero mid-air overhangs.
  3. **First-Layer Breakaway Print Sprue (\`st_breakaway_sprue\`)**: Created by calling \`st_breakaway_sprue(p1, p2, w, h)\` (a \`lib/startrek_lcars.scad\` utility module that bridges two \`Z = 0\` components with a \`1.0 mm\` tall removable runner strap featuring necked-down score joints \`w_neck = 0.56 * w >= 1.0 mm\`). This joins Part A and Part B so the file exports as a single connected component (\`shells = 1\`), and snaps off cleanly with finger pressure or flush cutters after printing.

In \`scripts/audit_gadget_usability.py\`, the Python verification utility function \`verify_virtual_sprue_snip()\` automatically recompiles every sprue-connected model with \`st_breakaway_sprue\` neutralized and verifies that **every separated moving part is a watertight 2-manifold, rests flat on \`Z = 0\`, and has \`>= 8.0\` square millimeters (\`mm²\`) of bed contact**.

\`\`\`mermaid
flowchart LR
  PLATE["Z = 0 Print Plate (shells == 1)<br/>Part A (Stator + st_rotary_axle_post)<br/>• st_breakaway_sprue (1.0 mm Runner)<br/>• Part B (Rotor + st_click_pawl_2d)"] --> SNIP["(1) Post-Print Sprue Snip<br/>verify_virtual_sprue_snip()<br/>2 Watertight Z = 0 Components"]
  SNIP --> SNAP["(2) Split-Fork Snap Assembly<br/>Prongs Compress -> +0.34 mm Barb<br/>Locks Into Top 45° Catch Counterbore"]
  SNAP --> CLICK["(3) Tactile Ratchet Click<br/>Tangential J-Loop st_click_pawl_2d<br/>Flexes Into Open Radial Air Gap"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Split-Fork Snap-Fit Axles (<code>st_rotary_axle_post</code>)</strong></summary>

Why can't you just use a solid **Three-Dimensional (3D)** cylinder with a top lip as a snap-fit axle?
- Solid **Polylactic Acid (PLA)** has a high Young's elastic modulus ($E \\approx 2.8\\text{ Gigapascals (GPa)}$) and low tensile elongation (\`~2–3%\` across **Fused Deposition Modeling (FDM)** layer lines; **Polyethylene Terephthalate Glycol-modified (PETG)** is slightly more flexible but still rigid in solid cross-sections).
- A solid cylinder post (\`cylinder(r = 4.4)\`) has **zero radial compliance**: if its top retention barb is \`r + 0.34 mm\` while the mating rotor bore is \`r + 0.25 mm\`, forcing the rotor onto a solid post shears the layer lines right off. Conversely, if the barb is smaller than the bore, the wheel falls off when inverted.

Look at how the utility module \`st_rotary_axle_post(base_z, post_r, post_h, flange_r, flange_h)\` (\`lib/startrek_lcars.scad\`) solves this using a **split-fork cantilever flexure**:

\`\`\`text
      +Z   ╭──╮   ╭──╮  ← 45° Top Lead-In Cone (Guides rotor bore onto post)
       ▲  ╱   │   │   ╲ ← +0.34 mm Radial Snap Barb (Locks into rotor's top 45° catch!)
       │  └──┐│   │┌──┘
       │     ││   ││    ← Vertical Split-Fork Compression Slot (slot_w = 1.1..1.5 mm)
       │     │╲   ╱│      Allows both prongs to bend inward elastically during assembly!
       │     │ ╲ ╱ │    ← 45° Self-Supporting V-Root (Eliminates stress concentration)
       │   ┌─┴─────┴─┐  ← Bottom Shoulder Flange (flange_h; set flange_h=0 on elevated shelves)
  Z=base_z─┴─────────┴──
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. What Is <code>st_click_pawl_2d</code>? Tangential J-Loop Click Pawls vs. Radial Stub Jamming</strong></summary>

What is \`st_click_pawl_2d\`, and how does it create a crisp, repeatable mechanical "click" (**Autonomous Sensory Meridian Response (ASMR)** tactile feedback) that lasts for thousands of rotations without wearing out or seizing?

- **Utility Definition (\`st_click_pawl_2d\` in \`lib/startrek_lcars.scad\`)**:
  - \`st_click_pawl_2d(arm_len = 12, root_w = 2.0, tip_w = 1.3, tooth_h = 1.1)\` is a shared **2D compliant flexure profile utility module** in our **Star Trek LCARS Shared Library (\`lib/startrek_lcars.scad\`, prefix \`st_\`, suffix \`_2d\` indicating a 2D profile meant to be extruded with \`linear_extrude()\`)**.
- **The Radial Stub Failure Mode (What \`st_click_pawl_2d\` Avoids)**:
  - If you draw a straight radial beam along \`+X\` (\`x = 0..arm_len\`) and union it with a central rotor hub disc of radius \`R_hub = arm_len - 2.2 mm\`, 80% of the beam is buried inside the solid disc. Only a \`2.2 mm\` stub sticks out, which loads in **pure radial compression** against the ratchet teeth and jams solid.
- **How \`st_click_pawl_2d\` Works (The Tangential J-Loop Solution)**:
  1. The anchor root emerges from the rotor hub perimeter at \`y = +y_top\` (\`y_top = max(3.6, arm_len * 0.38)\`) and steps outside the hub radius to \`x_beam = arm_len - 0.75 mm\`.
  2. A slender \`1.25–1.35 mm\` wide cantilever flexure beam runs **tangentially** along \`-Y\` outside the rotor hub perimeter (\`R_hub <= arm_len - 2.2 mm\`), leaving an **open radial air gap** behind the beam.
  3. The rounded detent tooth at \`[arm_len, y_tip]\` rides over the internal ratchet teeth (\`st_internal_ratchet_2d\`), deflecting the long tangential beam transversely into the open air gap like a watch escapement spring.

\`\`\`text
         Rotor Hub Perimeter (R_hub)
             │    ╭──────╮  ← Anchor Root Steps Outside Hub at y = +y_top
             │    │  ╭───┴──╮
             │    │  │      │ ← Tangential Cantilever Beam (x_beam = arm_len - 0.75)
             │    │  │ OPEN │
             │    │  │ AIR  │ (Bends radially inward into open air gap!)
             │    │  │ GAP  │
             │    │  ╰───┬──╯
             │           ╰──● ← Rounded Detent Tooth Tip at r = arm_len
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Flush-Seated Rotary Lids &amp; Detent Flexure Relief Slits (<code>st_rotary_ratchet_socket</code> &amp; <code>st_rotary_ratchet_nubs</code>)</strong></summary>

For large rotary lids, cable winders, and pill carousels (\`st05\`, \`st13\`, \`st21\`, \`st32\`, \`st41\`, \`er04\`), Part B is a wide solid disc (\`35–90 mm\` diameter) printed right-side-up on \`Z = 0\` so its top decorative artwork or embossed labels face upward.

If you simply union 3 inward detent nubs (\`r = 0.85 mm\`) onto the inner bore of a \`40 mm\` wide solid disc, the solid disc has zero radial elasticity and cannot expand over Part A's external ratchet wheel (\`st_ratchet_wheel_2d\`, our 2D external ratchet gear profile utility in \`lib/startrek_lcars.scad\`).

Our shared library solves this with two paired 3D utility modules in \`lib/startrek_lcars.scad\`:
1. **\`st_rotary_ratchet_socket(...)\` (called *inside* \`difference()\`)**:
   - A 3D negative-cutter utility module that carves the underside cylindrical ratchet pocket (\`z = 0..h_ratchet\`), tapers at \`45°\` into the central axle bore (zero unsupported overhang!), cuts a top \`45°\` snap-barb catch counterbore, and carves **3 arched \`1.3 × 8.2 mm\` compliant flexure relief slits (\`45°\`-roofed)** \`1.45 mm\` radially behind each detent nub position.
   - Those 3 relief slits turn the plastic wall behind each detent nub into a double-clamped leaf-spring bridge!
2. **\`st_rotary_ratchet_nubs(...)\` (called *outside* \`difference()\`)**:
   - A 3D positive-geometry utility module that adds the 3 inward rounded detent nubs *after* subtracting the socket so the socket cutter never erases the nubs (enforced statically by our Python source-code linter utility \`lint_scad_source()\` in \`scripts/scad_utils.py\`).

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Captive <code>45°</code> Dovetail Sliders &amp; Relief Slots (<code>st_dovetail_rail_pair</code> &amp; <code>st_dovetail_shutter_plate</code>)</strong></summary>

Linear sliding mechanisms—such as the Ready Room Door Status Slider (\`st25\`), the Vulcan **Infinite Diversity in Infinite Combinations (IDIC)** Webcam Cover (\`st28\`), the 4-Slider Transporter Equalizer (\`EQ\`) Console (\`er27\`), and the Scotty Caliper Gauge (\`st15\`)—must stay captive even when mounted vertically on a door or monitor:

- **Vertical Captivity Without Supports**: The utility module \`st_dovetail_rail_pair(len, track_w, rail_h, wall_w)\` (\`lib/startrek_lcars.scad\`) extrudes parallel guide rails whose inner walls overhang inward at **\`45°\`**, while the paired utility module \`st_dovetail_shutter_plate(len, w, h, clearance)\` bevels the sliding shutter's edges at **\`45°\`**. Both print flat on \`Z = 0\` with zero supports and cannot pull apart in \`+Z\`.
- **Leaf-Spring Detent Clicks (\`st_lcars_pill_2d\`)**: Behind every semicircular detent bump on the sliding shutter, a \`1.35 × 16.0 mm\` through-slot cut with \`st_lcars_pill_2d(16.0, 1.35)\` (our 2D stadium/capsule pill utility module in \`lib/startrek_lcars.scad\`) allows the shutter edge to flex inward by \`0.5 mm\` as it clicks across each detent notch.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`st_click_pawl_2d\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library, \`_2d\` = 2D profile) | 2D tangential J-loop compliant cantilever click-pawl arm with open radial air-gap relief (\`arm_len = 12, root_w = 2.0, tip_w = 1.3, tooth_h = 1.1\`) | Like holding a flexible playing card sideways against spinning bicycle spokes: curving the spring arm in a J-shape with an air gap behind it lets it bend like a diving board to make a crisp click instead of jamming like a stiff stick. |
| \`st_internal_ratchet_2d\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 2D internal ratchet ring cavity profile (\`r_outer = 18, r_pitch = 14, teeth = 12, tooth_depth = 1.1\`) | A ring with bumpy teeth around its inside wall (like the inside of a clicky medicine bottle cap) that the spring arm bumps over to make each click. |
| \`st_ratchet_wheel_2d\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 2D external ratchet gear wheel profile (\`r_outer = 14, teeth = 16, tooth_depth = 1.1, bore_d = 0\`) | A star-shaped gear wheel with bumpy teeth on the outside rim that hidden bumps under a spinning lid click against as you turn it. |
| \`st_rotary_axle_post\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D split-fork compliant snap-fit axle post with +0.34 mm retention barb and 45° V-root (\`base_z, post_r, post_h, flange_r, flange_h\`) | A round pivot peg with a clothespin slit down the middle and a tiny locking lip at the top—the two halves pinch inward when you push a wheel on, then pop back out so the wheel never falls off. |
| \`st_rotary_ratchet_socket\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D underside ratchet pocket, 45° axle counterbore, and 3 arched compliant flexure relief slits (\`r_pitch, h_ratchet, post_r, post_h, total_h, nub_count\`) | The hollow socket carved under a spinning lid—with three thin curved air slots cut behind the wall so the plastic can flex like a tiny trampoline when clicking over gear teeth. |
| \`st_rotary_ratchet_nubs\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D inward detent nub cylinders placed outside \`difference()\` around \`st_rotary_ratchet_socket\` (\`r_pitch, h_ratchet, nub_count, nub_r\`) | Three little rounded plastic bumps inside a spinning lid that ride over the gear teeth to give you a satisfying click on every turn. |
| \`st_breakaway_sprue\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D first-layer (\`Z = 0\`) breakaway print sprue with necked score joints joining multi-part plates (\`p1, p2, w = 2.2, h = 1.0\`) | Like the thin plastic tab holding model airplane parts on their frame—it keeps two moving parts connected on the printer bed during printing, and you snap it off with your fingers when done. |
| \`st_dovetail_rail_pair\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D pair of 45° overhanging dovetail guide rails for captive linear sliders (\`len, track_w, rail_h, wall_w\`) | Two slanted 45° guide rails that hold a sliding door or fader knob down so it glides back and forth smoothly without ever falling out when hung on a wall. |
| \`st_dovetail_shutter_plate\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D 45°-beveled sliding shutter plate that rides inside \`st_dovetail_rail_pair\` (\`len, w, h, clearance = 0.25\`) | The sliding plate with slanted 45° edges that rides inside the dovetail tracks like a drawer in a cabinet. |
| \`st_lcars_pill_2d\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 2D rounded capsule/stadium profile used for LCARS lozenges and leaf-spring relief slits (\`w, h\`) | A flat 2D band-aid or capsule shape (a rectangle with smooth half-circle ends) used for sci-fi status bars and springy relief slots. |
| \`verify_virtual_sprue_snip\` | \`scripts/audit_gadget_usability.py\` (Python mechanical audit utility) | Recompiles sprue-joined models with \`st_breakaway_sprue\` disabled to verify every moving component rests flat on \`Z = 0\` | A computer test that virtually snips the breakaway tab between moving parts to prove the dial or slider is truly separate and won't print glued together. |
| \`lint_scad_source\` | \`scripts/scad_utils.py\` (Python static SCAD linter utility) | Statically checks \`.scad\` files for fused ratchets, erased detent nubs, \`$fn\` misuse, and Customizer standards | A fast spell-checker for 3D CAD code that catches common mechanical mistakes (like glued-together gears or missing slider ranges) in less than a second. |

</details>`,
  },
  {
    slug: "06-multicolor-3mf-bambu-studio-and-ams-guides",
    number: 6,
    track_id: "mechanisms",
    level: "Intermediate",
    reading_minutes: 8,
    title: "Multi-Color 3D Printing Demystified: AMS Filament Layers, Zero-Bleed .3MF Files & Slicer Workflows",
    subtitle:
      "How Z-tiered multi-color relief minimizes AMS filament swaps, why uncolored CSG cutters leak #9DCB51 green into .3MF <basematerials>, strict 1-color-per-.3MF normalization, and 1-click .ZIP import into Bambu Studio.",
    doc_path: "docs/blogs/06-multicolor-3mf-bambu-studio-and-ams-guides.md",
    example_models: [
      "na01_india_bengal_tiger_tricolor_face",
      "st07_universal_translator_pen_dock",
      "gt17_dualsense_heist_mask_controller_dock",
      "er01_lcars_wall_header_tile",
    ],
    glossary_ids: [
      "threemf_format",
      "ams_prime_tower",
      "pla_silk_petg",
      "boolean_epsilon",
    ],
    markdown: `# Multi-Color 3D Printing Demystified: AMS Filament Layers, Zero-Bleed \`.3MF\` Files & Slicer Workflows

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate (Multi-Material Slicing & \`.3MF\` **Extensible Markup Language (XML)** Architecture)
- **Reading Pace**: ~8 minutes
- **Real-World Catalog Examples**: \`na01_india_bengal_tiger_tricolor_face\` (**National Animal Faces (\`na\`) Series #01**), \`st07_universal_translator_pen_dock\` (**Star Trek Library Computer Access and Retrieval System (\`st\`) Series #07**), \`gt17_dualsense_heist_mask_controller_dock\` (**Grand Theft Auto VI (\`gt\`) Series #17**), \`er01_lcars_wall_header_tile\` (**Engineering Room Decor (\`er\`) Series #01**)

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function (such as \`st_color\`, \`fdm_structural_core_cutter\`, \`discover_scad_colors\`, \`normalize_single_color_3mf\`, \`inspect_3mf_colors\`, or \`audit_and_fix_ring_bore_vs_center_cap\`) is an interactive annotation—**hover or press \`Tab\` for an instant helper popover**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. How Single-Nozzle Multi-Color Printing (Bambu Lab AMS) Works</strong></summary>

A **Bambu Lab (BBL)** P1S, X1C, or A1 **Fused Deposition Modeling (FDM)** **Three-Dimensional (3D)** printer equipped with an **Automatic Material System (AMS)** prints up to 4 (or 16 with cascaded units) filament colors through a **single \`0.4\` millimeter (\`mm\`) nozzle**:

1. Whenever a single horizontal Z-layer (\`0.20 mm\` thick) contains more than one filament color, the printer finishes extruding Color A on that layer, cuts the filament, retracts Color A back into the AMS, feeds Color B into the hotend, purges the molten transition mix, wipes nozzle pressure on a **Prime Tower**, and extrudes Color B.
2. **Design Implication (Z-Tiered Relief Architecture)**:
   - If two colors overlap across 200 vertical layers, the printer performs 200 filament swaps.
   - By designing plaques, tiles, and docks in **stepped horizontal Z-tiers**—for example, in \`er01_lcars_wall_header_tile.scad\` or \`na01_india_bengal_tiger_tricolor_face.scad\`, where the \`ST_HULL_DARK\` (Star Trek Hull Dark Charcoal \`#1E293B\`) structural base occupies \`z = 0.0..6.4 mm\` (\`32\` layers of pure 1-color printing with zero swaps!) and the multi-color **Library Computer Access and Retrieval System (LCARS)** / flag relief bands occupy only the top \`z = 6.2..9.2 mm\` (\`15\` layers)—**80% of the print runs at full single-color speed with zero purge waste!**
   - Better yet: even users **without an AMS** can print Z-tiered plaques in multiple colors by adding a simple **Pause / Filament Change (\`M600\` Geometric Code (\`G-code\`) command)** at the Z-tier transition layer in **Bambu Studio**.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. How OpenSCAD Multi-Color Routing (<code>st_color</code>) Works</strong></summary>

OpenSCAD's built-in \`color("#f59e0b")\` statement colors previews on screen, but when exporting **Stereolithography (\`.STL\`)** or **3D Manufacturing Format (\`.3MF\`)** files from the **Command-Line Interface (CLI)**, how do we separate each filament color into its own collision-free mesh part for Bambu Studio?

In our **Fused Deposition Modeling Standard Library (\`lib/fdm_std.scad\`)** and **Star Trek LCARS Shared Library (\`lib/startrek_lcars.scad\`, prefix \`st_\`)**, every colored component is wrapped in the multi-color routing utility module \`st_color(c)\`:

\`\`\`openscad
render_color = "all"; // Override via CLI: -D 'render_color="#f59e0b"'

module st_color(c) {
    if (render_color == "all" || render_color == c) {
        color(c) children();
    }
}
\`\`\`
- When \`render_color == "all"\`, OpenSCAD renders the complete assembled model.
- When \`scripts/render_scad.py\` exports the multi-color \`.3MF\` pack, it calls the Python color-discovery utility function \`discover_scad_colors(scad_path)\` (\`scripts/scad_utils.py\`, which parses all \`st_color(...)\` tokens used in a \`.scad\` file) and invokes OpenSCAD once per color token (\`-D 'render_color="#1e293b"'\`, \`-D 'render_color="#f59e0b"'\`, etc.), producing one dedicated \`.3MF\` mesh per filament color!

\`\`\`mermaid
flowchart LR
  SCAD["OpenSCAD Source (.SCAD)<br/>st_color(TOKEN) + target_color Core Gate"] --> DISC["discover_scad_colors()<br/>Extract Ordered (slug, label, hex) Palette"]
  DISC --> EXPORT["Per-Color CLI Export<br/>openscad -D render_color=HEX"]
  EXPORT --> NORM["normalize_single_color_3mf()<br/>Strip #9DCB51 CSG Bleed -> 1 <base> Color"]
  NORM --> VERIFY["inspect_3mf_colors()<br/>Assert Strictly 1 Filament Color"]
  VERIFY --> ZIP["build_3mf_zip_bundle()<br/>Per-Color .3MFs at Root + single_color/ + README.md"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. The Hidden OpenSCAD <code>.3MF</code> Trap: Why Uncolored Cutters Spawn Bogus Prime Towers</strong></summary>

If you have ever exported a \`.3MF\` file directly from OpenSCAD and opened it in Bambu Studio, you may have noticed a baffling bug: **a file that should be 100% single-color imports with 2 or 3 filament colors** (\`#9DCB51\` green and \`#F9D72C\` yellow) and forces Bambu Studio to generate an unnecessary **Prime Tower**!

Here is why that happens inside OpenSCAD's **Constructive Solid Geometry (CSG)** exporter:
- Whenever an **uncolored negative cutter** inside \`difference()\` (such as a screw hole, magnet pocket, or pen silo bore) subtracts faces from a colored \`st_color(...)\` solid, OpenSCAD assigns its default negative-CSG green (\`#9DCB51\`) to every newly cut internal triangle.
- In the exported \`.3MF\` **Extensible Markup Language (XML)** payload (\`3D/3dmodel.model\`), OpenSCAD writes multiple \`<base>\` entries into \`<basematerials id="1">\` and attaches per-triangle \`p1="1" p2="1" p3="1"\` material index overrides.
- Even worse: on a coaxial turret like \`st07_universal_translator_pen_dock.scad\`, if a ring of vertical through-bores (\`r_inner = 8.9 mm\`) slightly grazes the bottom edge of a top gold crown (\`r1 = 9.0 mm\`), the grazed triangles leak a second color into the gold \`.3MF\` layer.

### Our Two-Layer Defense (\`color(target_color)\` + \`normalize_single_color_3mf\`)
1. **Geometric De-confliction & Cutter Coloring**:
   - In our 3D lattice lightweighting utility module \`fdm_structural_core_cutter\` (\`lib/fdm_std.scad\`), all 3D lattice cells are gated on \`render_color == "all" || render_color == target_color\` and wrapped in \`color(target_color)\` so cut faces match the base color.
   - In \`scripts/audit_and_fix_mechanisms.py\`, the automated audit utility function \`audit_and_fix_ring_bore_vs_center_cap()\` automatically verifies that polar rings of vertical bores never graze coaxial color caps.
2. **Strict XML Normalization (\`normalize_single_color_3mf\` & \`inspect_3mf_colors\` in \`scripts/scad_utils.py\`)**:
   - Every \`.3MF\` file exported by \`render_scad.py\` or packaged by \`build_pages.py\` is cleaned by the Python utility \`normalize_single_color_3mf()\` so \`<basematerials id="1">\` contains **strictly 1 \`<base>\` material** with the exact filament name and hexadecimal (\`hex\`) color, and **zero per-triangle \`pid\`/\`p1\`/\`p2\`/\`p3\` overrides** (verified by the Python audit utility \`inspect_3mf_colors()\`).

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. How to Import <code>&lt;stem&gt;_all_3mf.zip</code> Into Bambu Studio in 10 Seconds</strong></summary>

Every model in our web catalog offers a **📦 Download All \`.3MF\` + Guide (\`.ZIP\` Archive)** button (packaged by \`build_3mf_zip_bundle()\` in \`scripts/scad_utils.py\`). Inside the \`.ZIP\` archive:

\`\`\`text
<model>_all_3mf.zip
├── README.md                          ← Tailored AMS slot table, 4-color consolidation & assembly guide
├── <model>_hull_dark.3mf              ← Slot 1: Hull Charcoal (#1E293B) — 100% 1-color mesh
├── <model>_lcars_gold.3mf             ← Slot 2: LCARS Gold (#F59E0B)    — 100% 1-color mesh
├── <model>_warp_cyan.3mf              ← Slot 3: Warp Cyan (#22D3EE)     — 100% 1-color mesh
└── single_color/
    └── <model>.3mf                    ← Full monolithic 1-color .3MF (isolated in subfolder!)
\`\`\`

1. **Unzip** \`<model>_all_3mf.zip\`.
2. Select **all \`.3MF\` files in the root folder** (because the monolithic 1-color \`.3MF\` is isolated inside \`single_color/\`, pressing \`Ctrl+A\` / \`⌘+A\` on the root \`.3MF\` files never creates overlapping duplicate geometry!).
3. Drag them together onto the **Bambu Studio** build plate.
4. When Bambu Studio asks:
   > *"Load these files as a single object with multiple parts?"*
   Click **"Yes"**.
5. Assign each named sub-part in the Object List to its matching AMS filament slot listed in \`README.md\` and click **Slice Plate**.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`st_color\` | \`lib/fdm_std.scad\` & \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | Multi-color layer filter module (\`st_color(c)\`) that renders children when \`render_color == "all" \\|\\| render_color == c\` |
| \`fdm_structural_core_cutter\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Multi-mode 3D vaulted core cutter gated on \`target_color\` so it never contaminates secondary accent \`.3MF\` files | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| \`discover_scad_colors\` | \`scripts/scad_utils.py\` (Python color discovery utility) | Scans a \`.scad\` file and its included libraries to return ordered \`(slug, label, hex)\` filament color tuples | Scans an OpenSCAD design file to make a shopping list of every filament color used in the model. |
| \`normalize_single_color_3mf\` | \`scripts/scad_utils.py\` (Python \`.3MF\` XML normalizer) | Rewrites \`3D/3dmodel.model\` inside a \`.3MF\` archive to strictly 1 \`<base>\` color with zero triangle material overrides | A file scrubber that cleans up hidden leftover color tags inside a .3MF file so your 3D printer knows each file is 100% one single color and doesn't waste plastic printing a purge tower. |
| \`inspect_3mf_colors\` | \`scripts/scad_utils.py\` (Python \`.3MF\` purity verifier) | Parses a \`.3MF\` archive and raises \`ValueError\` if more than 1 material color or any triangle override exists | A color detector that opens a .3MF file and double-checks that strictly 1 filament color is inside. |
| \`audit_and_fix_ring_bore_vs_center_cap\` | \`scripts/audit_and_fix_mechanisms.py\` (Python geometric de-confliction auditor) | Ensures polar rings of vertical bores never graze coaxial accent-color caps | Makes sure a circle of pen-holder holes doesn't accidentally nip the edge of a colored center cap and mix two colors together. |
| \`build_3mf_zip_bundle\` | \`scripts/scad_utils.py\` (Python \`.ZIP\` packager) | Packages per-color \`.3MF\` files at root, \`single_color/<stem>.3mf\` in a subfolder, and \`README.md\` into \`<stem>_all_3mf.zip\` | Packs all the individual color .3MF files and an illustrated README.md instruction sheet into one neat .ZIP folder ready to drag-and-drop into Bambu Studio. |

</details>`,
  },
  {
    slug: "07-parametric-openscad-ambigrams-and-kinetic-gears",
    number: 7,
    track_id: "mechanisms",
    level: "Advanced",
    reading_minutes: 12,
    title: "Code as CAD: How Parametric OpenSCAD, 3D Ambigrams & Planetary Kinetic Gears Work",
    subtitle:
      "Constructive Solid Geometry (CSG), 2D-first extrusions, whole-cell analytic lattice placement, the 4-mode 3D Ambigram Generator, and meshed 1:1 / 3:2 planetary epicyclic gear trains.",
    doc_path: "docs/blogs/07-parametric-openscad-ambigrams-and-kinetic-gears.md",
    example_models: ["ambigram", "kinetic_sign", "golden_snitch"],
    glossary_ids: [
      "csg_operations",
      "whole_cell_placement",
      "planetary_epicyclic_gears",
      "arachne",
      "watertight_manifold",
    ],
    markdown: `# Code as CAD: How Parametric OpenSCAD, 3D Ambigrams & Planetary Kinetic Gears Work

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Advanced Engineering (Computational Geometry, **Constructive Solid Geometry (CSG)** & Kinematics)
- **Reading Pace**: ~12 minutes
- **Real-World Catalog Examples**: \`ambigram\`, \`kinetic_sign\`, \`golden_snitch\`

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or JavaScript utility function (such as \`fdm_structural_core_cutter\`, \`cal_glyph_def\`, \`cal_solve_word_plan\`, \`ks_s_n_dual_2d\`, or \`isPointInVaultedCoreCell\`) is an interactive annotation—**hover or press \`Tab\` for an instant helper popover**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Constructive Solid Geometry (CSG) &amp; 2D-First Manifold Performance</strong></summary>

Every model in this repository is written in **OpenSCAD** powered by the **Manifold Three-Dimensional (3D) kernel** and the **Belfry OpenSCAD Library v2 (BOSL2, \`BelfrySCAD/BOSL2\`)** engineering library. Instead of manually dragging vertices in a **Graphical User Interface (GUI)**, OpenSCAD constructs solids from four Boolean set operations:

- **\`union()\` ($A \\cup B$)**: Welds overlapping solids into a single watertight mesh.
- **\`difference()\` ($A \\setminus B$)**: Subtracts negative cutters (bores, keyholes, magnet pockets, and our multi-mode lattice lightweighting utility module \`fdm_structural_core_cutter\` in \`lib/fdm_std.scad\`) from the first child solid.
- **\`intersection()\` ($A \\cap B$)**: Retains only the volume where two or more solids overlap in 3D space (the foundation of dual-view 3D ambigrams!).
- **\`hull()\` ($\\text{Conv}(A, B)$)**: Computes the 3D convex hull enclosing its children (used to create zero-overhang \`45°\` pyramidal vaults, dovetail rails, and smooth aerodynamic transitions).

### Three High-Speed OpenSCAD Performance Rules
1. **Preview-Aware Tessellation (\`$fa\` Minimum Facet Angle, \`$fs\` Minimum Facet Size & \`$fn\` Fixed Facet Number)**:
   Never hardcode \`$fn = 96;\` at file scope, which forces OpenSCAD to generate 96 facets even on a \`1.5\` millimeter (\`mm\`) fillet. Our **Fused Deposition Modeling Standard Library (\`lib/fdm_std.scad\`)** gates facet resolution on OpenSCAD's built-in preview flag \`$preview\`:
   \`\`\`openscad
   $fa = $preview ? 8 : 3;
   $fs = $preview ? 1.0 : 0.35;
   \`\`\`
2. **Two-Dimensional (2D)-First Booleans Before \`linear_extrude()\`**:
   Performing \`union()\`, \`difference()\`, and \`offset(r = ...)\` on 2D polygons in the horizontal **X-Y (\`XY\`)** plane and calling \`linear_extrude(height = h, convexity = 6)\` once is **10–50× faster** than extruding dozens of 3D solids inside a \`for()\` loop.
3. **Boolean Cutter Epsilon (\`eps = 0.02 mm\`)**:
   Whenever subtracting a hole from a face at the **Build Plate Datum (\`Z = 0\`)**, start the cutter at \`z = -eps\` (\`-0.02 mm\`) with height \`h + 2 * eps\`. Exact coplanar faces (\`z = 0.00\` subtracting from \`z = 0.00\`) cause floating-point z-fighting and zero-thickness non-manifold skins.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Inside the 4-Mode 3D Ambigram Generator (<code>models/ambigram/ambigram.scad</code>)</strong></summary>

An **ambigram** is a typographical sculpture that reads as **Word 1** from one viewpoint or orientation and transforms into **Word 2** (or the same word again!) when rotated or viewed from a second angle. Our generator (\`models/ambigram/ambigram.scad\` and the client-side browser studio \`site/js/mesh-builder.js\`, which uses the JavaScript utility function \`isPointInVaultedCoreCell()\` to carve 51°-vaulted structural cells directly into browser-generated **Stereolithography (\`.STL\`)** meshes) implements four distinct optical architectures:

| Ambigram Mode | Optical Principle | How the 3D Geometry & Utility Functions Work |
| :--- | :--- | :--- |
| **1. \`calligraphic_180\`** | **180° In-Plane Stem-Matched Rotational Symmetry** | Decomposes every letter \`a..z\` into \`1-\`, \`2-\`, or \`3-stem\` calligraphic glyph variants via the glyph-lookup utility function \`cal_glyph_def(ch, stems)\` (\`models/ambigram/ambigram.scad\`, prefix \`cal_\` = Calligraphic Ambigram Engine). A greedy solver utility function \`cal_solve_word_plan(w1, w2)\` matches total stem counts $\\sum \\text{stems}(W_1) = \\sum \\text{stems}(W_2)$ so the forward half-arches of Word 1 and the \`180°\`-rotated half-arches of Word 2 weld seamlessly across a shared stem lattice. Printable as a \`plaque\` (\`core_pattern = "isogrid"\`), \`keychain\`, or freestanding \`upright_framed\` desk sign (\`core_pattern = "ortho_rib"\`) |
| **2. \`dual_view_3d\`** | **90° Orthogonal Perspective Intersection (\`-45°\` ↔ \`+45°\`)** | Extrudes normalized 2D glyph $A_k$ along the \`-45°\` sightline and glyph $B_k$ along the \`+45°\` sightline, then computes their 3D \`intersection()\` at world coordinate $(x_k, y_k) = \\frac{1}{\\sqrt{2}}(u_2 + u_1, u_2 - u_1)$ on top of an analytical capsule-chain base plate lightweighted with whole-cell \`isogrid\` pockets via \`fdm_structural_core_cutter\` |
| **3. \`rotational_180\`** | **180° Table-Spin V-Intersection (\`45°\` Gaze)** | Intersects glyph $A_k$ tilted at \`+45°\` toward the front-above viewer with glyph $B_{N-1-k}$ rotated \`180°\` around Z and tilted \`+45°\`. A shared baseline underline \`u_bar\` guarantees \`1\` connected shell even for narrow letters (\`I\`, \`J\`, \`T\`), while its lower keel is clipped at \`z0 - 0.35 mm\` so it never collides with the base plate's \`45°\`-vaulted structural core |
| **4. \`lenticular_180\`** | **45° Sawtooth Baffle Occlusion Plaque** | Extrudes a field of \`45°\` triangular baffle ridges (\`p = 2.0 mm\`, \`h_ridge = 1.0 mm\`) above a \`2.59 mm\` base plate lightweighted with 333 micro-isogrid cells. Word 1 is carved exclusively into the front-facing \`-Y\` slopes (leaving a \`0.06 * p\` unbroken crest guard) and Word 2 into the rear \`+Y\` slopes—rotating the coaster \`180°\` makes Word 1 vanish and Word 2 appear! |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Inside the Planetary Kinetic Two-Word Sign (<code>models/kinetic_sign/kinetic_sign.scad</code>)</strong></summary>

How can a purely mechanical 3D-printed desk sign transform **OPEN** into **CLOSED** (or **WORK** into **PLAY**) simply by turning a gear wheel by \`180°\`?

In \`models/kinetic_sign/kinetic_sign.scad\` (and \`site/js/kinetic-builder.js\`), four letter tiles are mounted at orbital radius \`orbit_r = 25.0 mm\` on two meshed \`50\`-tooth carrier turntables (\`main_pitch_r = 50.0 mm\`, center-to-center distance \`100.0 mm\`).

When the Left Carrier rotates by $\\Delta \\theta = +180^\\circ$ and the meshed Right Carrier counter-rotates by $-180^\\circ$, each orbital slot swaps position (\`L0 ↔ L1\`, \`R0 ↔ R1\`). An automatic **Kinematic Pair Classifier** chooses one of three drive mechanisms for each slot pair $(a, b)$:

1. **Shared Upright Letters (\`O ↔ O\`, \`E ↔ E\`) → \`1:1\` Epicyclic Planet Gear (\`planet_1to1\`)**:
   - A \`20\`-tooth planet gear (\`z_pla_1to1 = 20\`, gear tooth module \`1.25 mm\`) orbits around a stationary \`20\`-tooth sun gear (\`z_sun_1to1 = 20\`) fixed to the base frame axle.
   - As the carrier turns by $180^\\circ$, the planet gear counter-rotates by $-180^\\circ$ relative to the carrier, resulting in **$0^\\circ$ net world rotation**—the upright letter translates smoothly across the sign without turning upside-down!
2. **90° Geometric Duals (\`S ↔ n\`, \`N ↔ Z\`, \`M ↔ E\`, \`W ↔ E\`, \`U ↔ C\`) → \`3:2\` Epicyclic Planet Gear (\`planet_3to2\`)**:
   - A \`16\`-tooth planet gear (\`z_pla_3to2 = 16\`) meshes with the stationary \`24\`-tooth upper tier of the stepped sun gear (\`z_sun_3to2 = 24\`, maintaining the exact same center distance $\\frac{1.25 \\times (24 + 16)}{2} = 25.0\\text{ mm}$!).
   - A $180^\\circ$ carrier turn imparts a net world rotation of:
     $$\\theta_{\\text{world}} = 180^\\circ \\cdot \\left(1 - \\frac{z_{\\text{sun}}}{z_{\\text{planet}}}\\right) = 180^\\circ \\cdot \\left(1 - \\frac{24}{16}\\right) = -90^\\circ$$
   - Because our custom 2D dual-glyph utility module \`ks_s_n_dual_2d\` (\`models/kinetic_sign/kinetic_sign.scad\`, prefix \`ks_\` = Kinetic Sign Engine) has \`180°\` point symmetry, rotating an upright **\`S\`** by $+90^\\circ$ **Counter-Clockwise (CCW)** turns its central S-spine into the top arch of a lowercase **\`n\`**!
3. **180° Rotational Duals (\`p ↔ cl\`, \`d ↔ p\`, \`b ↔ q\`, \`u ↔ n\`, \`m ↔ w\`) & General Pairs → Carrier-Fixed Hex Spline (\`fixed_dual\`)**:
   - Rigidly keyed to the carrier via a \`6.2 mm\` hexagonal spline (\`press_clearance = 0.12 mm\`), rotating a full $180^\\circ$ in world space with the carrier—turning a single lowercase **\`p\`** (with a bottom-bowl notch) into **\`c l\`** at $180^\\circ$!

\`\`\`mermaid
flowchart TD
  WORDS["Input Word Pair (WORD 1 ↔ WORD 2)"] --> GEN{"Select Parametric CSG Generator"}
  GEN -->|"models/ambigram/ambigram.scad"| AMB["4-Mode 3D Ambigram Engine<br/>(1) calligraphic_180 (cal_solve_word_plan)<br/>(2) dual_view_3d (-45°/+45° Intersection)<br/>(3) rotational_180 (V-Keel Table-Spin)<br/>(4) lenticular_180 (45° Sawtooth Baffles)"]
  GEN -->|"models/kinetic_sign/kinetic_sign.scad"| KIN["Planetary Kinetic Gear Classifier<br/>(1) Shared Letter (O↔O): 1:1 Planet (20T/20T -> 0°)<br/>(2) 90° Dual (S↔n): 3:2 Planet (24T/16T -> -90°)<br/>(3) 180° Dual (p↔cl): Carrier Hex Spline (-> 180°)"]
  AMB & KIN --> CORE["Whole-Cell Analytic Structural Core<br/>fdm_structural_core_cutter / isPointInVaultedCoreCell"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`fdm_structural_core_cutter\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Carves whole-cell 51°-vaulted structural cores (\`"isogrid"\`, \`"ortho_rib"\`, \`"honeycomb"\`, \`"diamond_truss"\`, \`"radial_web"\`) without slow 3D \`intersection()\` clipping | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| \`cal_glyph_def\` | \`models/ambigram/ambigram.scad\` (\`cal_\` = Calligraphic Ambigram Engine) | Returns 1-, 2-, or 3-stem calligraphic stroke descriptors for letter \`ch\` so Word 1 and Word 2 share an identical stem lattice | Breaks every alphabet letter (a to z) into 1, 2, or 3 vertical legs and arches—like LEGO blocks for letters—so one word's legs can morph into a different word when turned upside-down. |
| \`cal_solve_word_plan\` | \`models/ambigram/ambigram.scad\` (\`cal_\` = Calligraphic Ambigram Engine) | Solves stem decomposition across two words so $\\sum \\text{stems}(W_1) = \\sum \\text{stems}(W_2)$ for 180° rotational symmetry | A puzzle solver that makes sure Word 1 and Word 2 use the exact same total number of vertical letter-legs so they line up 1-for-1 when flipped 180°. |
| \`isPointInVaultedCoreCell\` | \`site/js/mesh-builder.js\` (Browser JavaScript 3D Mesh Builder utility) | Analytic 3D voxel predicate that carves 51° pyramidal-roofed core cells (\`honeycomb\`, \`isogrid\`, \`ortho_rib\`, \`diamond_truss\`, \`radial_web\`) into browser-generated \`.STL\` meshes | The web browser's built-in honeycomb carver—as your browser builds a custom 3D ambigram .STL file, this function scoops out pyramid-roofed cells from the base to save filament. |
| \`ks_s_n_dual_2d\` | \`models/kinetic_sign/kinetic_sign.scad\` (\`ks_\` = Kinetic Sign Engine) | 2D point-symmetric glyph utility profile that reads as uppercase \`S\` at $0^\\circ$ and lowercase \`n\` when rotated $90^\\circ$ by the \`3:2\` planetary gear stage | A clever single letter shape that looks like a capital S upright, and turns into a lowercase n when a planetary gear rotates it sideways by 90°! |

</details>`,
  },
  {
    slug: "08-svg-to-3d-relief-kawaii-and-multicolor-plaques",
    number: 8,
    track_id: "mechanisms",
    level: "Advanced",
    reading_minutes: 8,
    title: "From 2D SVG to 3D-Printable Relief: Kawaii Multi-Color Plaques & Browser STL/SCAD Generation",
    subtitle:
      "How to convert any 2D SVG into a contoured 5-tier 3D OpenSCAD relief plaque with cloisonné outlines, flush rotary dials, and Bambu AMS multi-color layers.",
    doc_path: "docs/blogs/08-svg-to-3d-relief-kawaii-and-multicolor-plaques.md",
    example_models: [
      "na01_india_bengal_tiger_tricolor_face",
      "na02_america_bald_eagle_stars_stripes_face",
      "na03_australia_red_kangaroo_southern_cross_face",
      "na04_england_royal_lion_st_george_face",
      "na05_uganda_crowned_crane_flag_crest_face",
    ],
    glossary_ids: [
      "threemf_format",
      "ams_prime_tower",
      "detent_relief_slit",
      "captive_dovetail_slider",
      "keyhole_t_slot",
      "core_mode_honeycomb",
    ],
    markdown: `# From 2D SVG to 3D-Printable Relief: Kawaii Multi-Color Plaques & Browser STL/SCAD Generation

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate → Advanced (**Scalable Vector Graphics (\`.SVG\`)** to **Three-Dimensional (3D)** Relief Compilation)
- **Reading Pace**: ~8 minutes
- **Real-World Catalog Examples**: \`na01_india_bengal_tiger_tricolor_face\` (**National Animal & Bird Transforming Face (\`na\`) Series #01 — India Royal Bengal Tiger**), \`na02_america_bald_eagle_stars_stripes_face\` (**National Animal (\`na\`) Series #02 — America Bald Eagle**), \`na03_australia_red_kangaroo_southern_cross_face\` (**National Animal (\`na\`) Series #03 — Australia Red Kangaroo**), \`na04_england_royal_lion_st_george_face\` (**National Animal (\`na\`) Series #04 — England Royal Lion**), \`na05_uganda_crowned_crane_flag_crest_face\` (**National Animal (\`na\`) Series #05 — Uganda Grey Crowned Crane**)

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function (such as \`fdm_structural_core_cutter\`, \`st_rotary_ratchet_socket\`, \`st_rotary_ratchet_nubs\`, \`st_rotary_axle_post\`, \`st_breakaway_sprue\`, \`er_keyhole_thru\`, or \`st_mag_pocket_bottom\`) is an interactive annotation—**hover or press \`Tab\` for an instant helper popover**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why Flat 2D Vector Artwork Needs a 5-Tier Z-Axis 3D Relief Profile</strong></summary>

When converting a **Two-Dimensional (2D)** **Scalable Vector Graphics (\`.SVG\`)** illustration into a **Fused Deposition Modeling (FDM)** 3D print, simply extruding every 2D shape to the exact same height (\`z = 2.0\` millimeters (\`mm\`)) produces two classic failures:

1. **Coplanar Z-Fighting & Lost Outlines**: Overlapping SVG paths extruded to identical Z heights share the same top face, causing floating-point boolean flicker in OpenSCAD and erasing internal comic/cloisonné borders when printed in a single color.
2. **Flat "Cookie-Cutter" Appearance**: Without vertical depth hierarchy, eyes, muzzles, fangs, and national flag crests blend into a flat slab.

Our **2D-SVG-to-3D-OpenSCAD Relief Compiler (\`scripts/svg_to_scad.py\`)** and the browser **🎨 SVG to 3D Studio** map SVG Painter's rendering order and color luminance into **5 distinct Z-axis relief tiers** above a contoured die-cut sticker base (\`z = 0.0 .. 7.2 mm\`):

| Z-Axis Relief Tier | Elevation Range (\`mm\`) | Physical & Visual Role | Slicer & Multi-Color Automatic Material System (\`AMS\`) Advantage |
| :--- | :---: | :--- | :--- |
| **Tier 0: Contoured Die-Cut Base** | \`z = 0.0 .. 7.2 mm\` | Stepped outer silhouette bezel resting flat on the **Build Plate Datum (\`Z = 0\`)** | Carves a 51°-vaulted structural core (\`fdm_structural_core_cutter\`) + rear keyholes (\`er_keyhole_thru\`) + \`8 × 3 mm\` magnet pockets (\`st_mag_pocket_bottom\`) with zero supports |
| **Tier 1: Background Plumes & Ears** | \`z = 7.2 .. 9.4 mm\` | Outer ears, lion mane ruff, and crane crown feather plumes | Establishes the first relief step (\`+2.2 mm\` above the dark hull bezel) |
| **Tier 2: Domed Cranium & Cloisonné Outline** | \`z = 7.2 .. 11.2 mm\` | 3D domed main head silhouette + raised \`#1E293B\` obsidian comic outline walls | Raised cloisonné walls physically separate adjacent color pools to prevent visual color bleed |
| **Tier 3: National Flag Bands & Cheeks** | \`z = 7.2 .. 12.4 mm\` | Forehead caps, tricolor flag stripes, Southern Cross stars, and St. George crosses | Concentrates multi-color filament swaps in the upper \`5 mm\` of the print |
| **Tier 4: Pillowed Muzzles, Irises & Blush** | \`z = 7.2 .. 13.6 mm\` | Rounded cheek puffs, roaring mouths, kawaii blush pads, and predator eye irises | Adds tactile 3D cushion curvature across facial features |
| **Tier 5: Protruding Beaks, Fangs & Catchlights** | \`z = 7.2 .. 15.0 mm\` | Tapered 3D noses, eagle/crane beaks, saber fangs, furrowed brows, and pure-white starry eye catchlights | Highest Z-relief (\`15.0 mm\`) catches overhead room lighting and casts dramatic shadows |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. How the Generic SVG-to-3D Compiler (<code>scripts/svg_to_scad.py</code>) Works</strong></summary>

Any 2D \`.svg\` file (\`<path>\`, \`<polygon>\`, \`<rect>\`, \`<circle>\`, \`<ellipse>\`, \`<line>\`, and nested \`<g transform="...">\` groups) can be compiled into a watertight **Stereolithography (\`.STL\`)** mesh and a parametric **OpenSCAD (\`.SCAD\`)** source file from either the **Command-Line Interface (CLI)** or directly in the browser:

1. **Adaptive Cubic & Quadratic Bézier Flattening**:
   - Parses SVG path commands (\`M, L, H, V, C, S, Q, T, A, Z\`) and recursively subdivides cubic/quadratic Bézier curves and elliptical arcs until chordal deviation is \`< 0.15 mm\`.
2. **Even-Odd Winding & Compound Hole Subtraction**:
   - Computes signed polygon area via the Shoelace formula to classify outer boundary contours vs. inner holes (such as the hollow center of an \`O\` or the 24-spoke Ashoka Chakra wheel), grouping holes inside their enclosing parent polygon for clean 2D \`difference()\` before \`linear_extrude()\`.
3. **Browser 🎨 SVG to 3D Relief Studio (\`site/js/domains/svg/svg-studio.js\`)**:
   - Click **🎨 SVG to 3D** in the top navigation bar of **3D Prints Studio** to upload any local \`.svg\` file (or paste raw SVG **Extensible Markup Language (XML)** markup), adjust **Base Thickness (\`mm\`)** and **Max Z-Relief (\`mm\`)**, preview the multi-tier 3D mesh live on the virtual \`256 × 256 mm\` **Polyetherimide (PEI)** build plate, and download print-ready binary \`.STL\` or parametric \`.SCAD\` files.

\`\`\`mermaid
flowchart LR
  SVG["2D Vector Artwork (.SVG)<br/>Paths, Cubic/Quadratic Béziers & Groups"] --> FLAT["(1) Adaptive Curve Flattening<br/>Chordal Tolerance < 0.15 mm"]
  FLAT --> WIND["(2) Shoelace Signed Area & Winding<br/>Group Inner Holes Inside Parent Polygons"]
  WIND --> TIERS["(3) 5-Tier Z-Axis Relief Mapping<br/>Tier 0 Base (0..7.2 mm) -> Tier 5 Beaks/Fangs (15.0 mm)"]
  TIERS --> CORE["(4) Hardware & Structural Core<br/>fdm_structural_core_cutter + er_keyhole_thru + st_mag_pocket_bottom"]
  CORE --> OUT["(5) Watertight .STL & Multi-Color .3MF<br/>Ready for Bambu Studio AMS"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Dual-Expression Mascot Plaques (<code>na01</code>–<code>na05</code>) &amp; Flush Underside Rotary Mechanisms</strong></summary>

In our **World National Animal & Bird Transforming Face Series (\`models/national_animal_faces/na01..na05.scad\`)**, each plaque combines two 100% symmetric high-detail SVG sculptures generated by \`scripts/generate_national_animal_faces.py\`:
- **Cute Kawaii Expression (\`expression_style = "cute"\`)**: Big round kawaii eyes with dual pure-white starry catchlights, rosy pastel cheek blush, and a cheerful smile.
- **Ferocious Battle Expression (\`expression_style = "ferocious"\`)**: Glowing golden predator irises, pinpoint/slit pupils, heavy furrowed V-scowl brows, and bared saber fangs or a sharp striker beak.
- **Interactive Dual-Transform Mode (\`expression_style = "dual_transform"\`, Default)**:
  - Pairs the sculpted face (**Part A**) with a tactile moving forehead emblem or brow visor (**Part B**) printed side-by-side on \`Z = 0\` and joined by a necked-down first-layer breakaway print sprue (\`st_breakaway_sprue\`).
  - On rotary medallion models (\`na01\` Ashoka Chakra dial and \`na04\` Tudor Rose mane medallion), the ratchet teeth are hidden completely underneath the medallion using \`st_rotary_ratchet_socket\` and \`st_rotary_ratchet_nubs\` mating with a split-fork axle post (\`st_rotary_axle_post\`), so the top artwork sits flush against the forehead.
  - On linear visor models (\`na02\`, \`na03\`, \`na05\`), a captive \`45°\` dovetail slider clicks across 3 indexed detents without falling out when mounted vertically on a wall or refrigerator.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`fdm_structural_core_cutter\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Carves 51°-vaulted whole-cell structural cores (\`"honeycomb"\`, \`"isogrid"\`, \`"ortho_rib"\`, \`"diamond_truss"\`, \`"radial_web"\`) into the \`z = 0..4.2 mm\` plaque base | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| \`st_rotary_axle_post\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D split-fork compliant snap-fit axle post with +0.34 mm retention barb and \`flange_h = 0\` on elevated forehead decks | A round pivot peg with a clothespin slit down the middle and a tiny locking lip at the top—the two halves pinch inward when you push a wheel on, then pop back out so the wheel never falls off. |
| \`st_rotary_ratchet_socket\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D underside ratchet pocket, 45° axle counterbore, and 3 arched compliant flexure relief slits on flush rotary medallions | The hollow socket carved under a spinning lid—with three thin curved air slots cut behind the wall so the plastic can flex like a tiny trampoline when clicking over gear teeth. |
| \`st_rotary_ratchet_nubs\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | 3D inward detent nub cylinders placed outside \`difference()\` around \`st_rotary_ratchet_socket\` | Three little rounded plastic bumps inside a spinning lid that ride over the gear teeth to give you a satisfying click on every turn. |
| \`st_breakaway_sprue\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | First-layer (\`Z = 0\`) breakaway print sprue joining Part A (face plaque) and Part B (rotary dial or dovetail visor) | Like the thin plastic tab holding model airplane parts on their frame—it keeps two moving parts connected on the printer bed during printing, and you snap it off with your fingers when done. |
| \`er_keyhole_thru\` | \`lib/engineering_decor_lib.scad\` (\`er_\` = Engineering Room Decor Shared Library) | Straight-bridged rectangular T-slot wall-mount keyhole cutter on the rear of the plaque | The keyhole slot on the back of a wall plaque that hooks onto a wall screw—built with straight flat walls inside so the printer can string tight straight lines across the gap like a suspension bridge. |
| \`st_mag_pocket_bottom\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | Underside press-fit \`8 × 3 mm\` neodymium magnet barrel (\`d = 8.28 mm, h = 3.2 mm\`) with 45° conical vault roof | A hole on the bottom of a stand where you press in a round fridge magnet, topped with a pointy 45° wizard-hat cone roof so the printer can close the ceiling in mid-air without scaffolding. |

</details>`,
  },
  {
    slug: "09-openscad-coding-standards-bosl2-and-ci-linting",
    number: 9,
    track_id: "mechanisms",
    level: "Starter → Advanced",
    reading_minutes: 10,
    title: "OpenSCAD Coding Standards, Open-Source Libraries (BOSL2 & NopSCADlib) & Automated CI Linting",
    subtitle:
      "How to write clean, maintainable, parametric OpenSCAD (.scad) files using BOSL2, NopSCADlib, MakerWorld/Customizer slider standards, and automated DFM linters—explained simply with direct GitHub links.",
    doc_path: "docs/blogs/09-openscad-coding-standards-bosl2-and-ci-linting.md",
    example_models: [
      "ecb10_gridfinity_starship_drawer_organizers",
      "st10_starfleet_headphone_hanger",
      "er15_daystrom_raspberry_pi_lcars_server_bay",
      "golden_snitch",
    ],
    glossary_ids: [
      "csg_operations",
      "polyhole_compensation",
      "teardrop_bore",
      "boolean_epsilon",
      "watertight_manifold",
      "connected_shell",
    ],
    markdown: `# OpenSCAD Coding Standards, Open-Source Libraries (BOSL2 & NopSCADlib) & Automated CI Linting

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Starter → Advanced (Software Engineering for **Three-Dimensional (3D)** Parametric CAD)
- **Reading Pace**: ~10 minutes
- **Real-World Catalog Examples**: \`ecb10_gridfinity_starship_drawer_organizers\` (**Engineering Command Bay (\`ecb\`) Series #10 — Gridfinity Drawer Organizers**), \`st10_starfleet_headphone_hanger\` (**Star Trek Library Computer Access and Retrieval System (\`st\`) Series #10**), \`er15_daystrom_raspberry_pi_lcars_server_bay\` (**Engineering Room Decor (\`er\`) Series #15**), \`golden_snitch\`

> **Interactive Utility & Acronym Annotations**: Every short form is written out in full on first mention, and every OpenSCAD or Python utility function (such as \`lint_scad_source\`, \`discover_customizer_params\`, \`fdm_structural_core_cutter\`, \`r_poly\`, \`fdm_teardrop_2d\`, \`st_rounded_rect_2d\`, \`st_color\`, or \`analyze_mesh\`) is an interactive annotation—**hover or press \`Tab\` for an instant helper popover**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why OpenSCAD Code Needs a Coding Standard (Simple Explanation)</strong></summary>

**OpenSCAD** is often called *"The Programmer's Solid Three-Dimensional (3D) Computer-Aided Design (CAD) Modeller"* because you build physical objects using text scripts (\`.scad\` files) instead of dragging shapes with a mouse.

However, without clear coding standards and shared open-source libraries, raw \`.scad\` files quickly turn into hard-to-maintain "spaghetti code":
- **Unreadable Coordinate Math ("Magic Numbers")**: Writing \`translate([0, 0, 14.2 - 3.6 + 0.02]) cylinder(h = 8.4, r = 4.14);\` leaves future readers guessing what \`14.2\`, \`3.6\`, or \`4.14\` mean or whether the units are millimeters (\`mm\`) or inches.
- **Broken Customizer Sliders**: Leaving off range comments (\`// [10:0.5:50]\`) or mixing internal math variables with user settings breaks the interactive parameter sliders in the OpenSCAD desktop app, Thingiverse, and **Bambu Lab MakerWorld Parametric Model Maker**.
- **Slow Renders**: Hardcoding a high global facet count like \`$fn = 96;\` at the top of a file forces OpenSCAD to calculate 96 polygon sides on every tiny \`1 mm\` rounded corner, slowing previews from \`0.2\` seconds to several minutes.
- **Silent Geometry Bugs**: Leaving a debug highlight modifier (\`#\` or \`%\`) in a file or forgetting a \`0.02 mm\` boolean overlap (\`eps = 0.02\`) can create non-manifold zero-thickness skins or detached floating parts that fail on the **Fused Deposition Modeling (FDM)** print bed.

By adopting community-proven open-source libraries and automated **Continuous Integration (CI)** linters, every \`.scad\` file in a repository reads like clean, self-documenting code that compiles in \`< 0.3\` seconds and prints reliably on the first try.

\`\`\`mermaid
flowchart LR
  LIBS["Step 1: Open-Source GitHub Libraries<br/>BelfrySCAD/BOSL2 (Git Submodule)<br/>• NopSCADlib Polyholes + fdm_std.scad"] --> CODE["Step 2: Standardized .SCAD Model<br/>Header Banner + // [min:step:max] Sliders<br/>• /* [Hidden] */ + BOSL2 up()/zrot_copies()"]
  CODE --> LINT["Step 3: Static Source Linter (make lint)<br/>lint_scad_source() in < 0.1s<br/>Checks Banners, Ranges, No #/% Debug, Colors"]
  LINT --> DFM["Step 4: Manifold & DFM Gate (make validate)<br/>analyze_mesh(): Watertight, shells == 1,<br/>min_z == 0.00 mm, 0.0 mm² Overhang"]
  DFM --> PAGES["Step 5: SEO GitHub Pages & .3MF Pack<br/>build_pages.py -> 3D Viewer, Static HTML,<br/>sitemap.xml, llms.txt & <stem>_all_3mf.zip"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. The Open-Source OpenSCAD Ecosystem (With Direct GitHub Repository Links)</strong></summary>

Instead of reinventing geometry primitives, screw tables, or gear math from scratch, modern OpenSCAD projects stand on the shoulders of six flagship open-source repositories on GitHub and GitLab:

| Open-Source Project & Repository Link | License & Role | Simple Explanation of What It Gives You |
| :--- | :--- | :--- |
| **[\`BelfrySCAD/BOSL2\` — The Belfry OpenSCAD Library v2.0](https://github.com/BelfrySCAD/BOSL2)** ([Wiki & Docs](https://github.com/BelfrySCAD/BOSL2/wiki)) | \`BSD-2-Clause\` · Standard Library (Tracked as a Git submodule at \`lib/BOSL2\`) | The gold-standard modern library for OpenSCAD. Replaces nested \`translate([0,0,z])\` and trig loops with readable moves (\`up(z)\`, \`down(z)\`, \`left(x)\`, \`right(x)\`, \`fwd(y)\`, \`back(y)\`), radial copiers (\`zrot_copies(n = 6)\`), rounded/chamfered shapes (\`rect()\`, \`hexagon()\`, \`octagon()\`, \`teardrop2d()\`, \`cyl()\`, \`cuboid()\`), attachments (\`anchor = BOT\`), joiners, threads, and \`$slop\` printer-fit calibration |
| **[\`nophead/NopSCADlib\` — Chris Palmer's Vitamin & Polyhole Library](https://github.com/nophead/NopSCADlib)** | \`GPL-3.0\` · Dimensional Accuracy & Hardware Reference | Created by Reprap pioneer Chris Palmer (\`nophead\`). Introduced **circumscribed polyholes** (\`r_poly(d, n) = (d/2) / cos(180/n)\`) so polygon holes never print undersized, plus **45° truncated teardrop bores** (\`fdm_teardrop_2d\`) for support-free horizontal holes |
| **[\`openscad/openscad\` — Official OpenSCAD Engine & Manifold Kernel](https://github.com/openscad/openscad)** ([Customizer Spec](https://en.wikibooks.org/wiki/OpenSCAD_User_Manual/Customizer)) | \`GPL-2.0\` · Core Compiler & Container (\`openscad/openscad:dev\`) | Provides the modern C++ **Manifold** boolean geometry kernel (\`--backend=Manifold\`, rendering complex 3D intersections 100× faster than legacy CGAL) and the comment-driven **Customizer UI** standard |
| **[\`openscad/MCAD\` — Official OpenSCAD Mechanical CAD Library](https://github.com/openscad/MCAD)** | \`LGPL-2.1\` · Classic Mechanical Components | Classic community library for involute gears, rounded boxes, stepper motor mounts, and standard metric hardware |
| **[\`JulianStirling/sca2d\` — SCA2D OpenSCAD Static Analyzer & Linter](https://gitlab.com/JulianStirling/sca2d)** ([PyPI \`sca2d\`](https://pypi.org/project/sca2d/)) | \`GPL-3.0\` · Static Code Linter | Parses \`.scad\` abstract syntax trees to catch compile-time variable redefinition bugs, shadowed parameters, and scoping mistakes before rendering geometry |
| **[\`kennetek/gridfinity-rebuilt-openscad\`](https://github.com/kennetek/gridfinity-rebuilt-openscad)** & **[\`mrWheel/YAPP_Box\`](https://github.com/mrWheel/YAPP_Box)** | \`MIT\` · Parametric Community Benchmarks | Exemplary open-source repositories showing how modular \`42 × 42 mm\` Gridfinity storage bins (used in our [\`ecb10_gridfinity_starship_drawer_organizers.scad\`](https://github.com/sks/3d-prints/blob/main/models/engineering_command_bay/ecb10_gridfinity_starship_drawer_organizers.scad)) and snap-fit electronics enclosures are structured for Customizer users |
| **[\`sks/3d-prints\` — 3D Prints Studio Repository](https://github.com/sks/3d-prints)** ([Standards Doc](https://github.com/sks/3d-prints/blob/main/docs/scad-standards.md)) | \`MIT\` · This Repository & Shared FDM Stack | Combines \`lib/BOSL2\` (Git submodule) with [\`lib/fdm_std.scad\`](https://github.com/sks/3d-prints/blob/main/lib/fdm_std.scad), [\`lib/startrek_lcars.scad\`](https://github.com/sks/3d-prints/blob/main/lib/startrek_lcars.scad), [\`lib/engineering_decor_lib.scad\`](https://github.com/sks/3d-prints/blob/main/lib/engineering_decor_lib.scad), and [\`scripts/validate_scad.py\`](https://github.com/sks/3d-prints/blob/main/scripts/validate_scad.py) |

### How We Integrate \`BOSL2\` via Git Submodule & \`OPENSCADPATH\`

In [\`sks/3d-prints\`](https://github.com/sks/3d-prints), [\`BelfrySCAD/BOSL2\`](https://github.com/BelfrySCAD/BOSL2) is pinned as an official Git submodule at \`lib/BOSL2\` (in [\`.gitmodules\`](https://github.com/sks/3d-prints/blob/main/.gitmodules)), and our build runner (\`OpenSCADRunner\` in \`scripts/scad_utils.py\` and \`scripts/openscad_container.sh\`) automatically sets \`OPENSCADPATH=<repo_root>/lib\`.

Because our foundational library [\`lib/fdm_std.scad\`](https://github.com/sks/3d-prints/blob/main/lib/fdm_std.scad) begins with \`include <BOSL2/std.scad>\`, every model in the repository gets all of **BOSL2** plus our Bambu Lab FDM standards with a single import line:

\`\`\`bash
# Clone the repo with the pinned BOSL2 submodule
git clone --recurse-submodules https://github.com/sks/3d-prints.git

# Or initialize/update BOSL2 & MCAD anytime via Makefile
make libs
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Before vs. After: Writing Clean OpenSCAD with <code>BOSL2</code> &amp; <code>fdm_std.scad</code></strong></summary>

Compare how the exact same magnetic desk bracket looks in raw legacy OpenSCAD versus our standardized \`BOSL2\` + \`fdm_std.scad\` pattern:

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>❌ Before (Legacy Raw OpenSCAD — Hard to Read, Slow &amp; Fragile)</strong></summary>

\`\`\`openscad
$fn = 96; // Slow! Forces 96 facets on every tiny fillet
w = 80;
d = 50;
h = 6;

difference() {
    // Manual offset math just to draw a rounded rectangle
    linear_extrude(height = h)
        offset(r = 4)
            square([w - 8, d - 8], center = true);

    // Manual trig loop + uncompensated hole that prints 0.25 mm too tight!
    for (i = [0 : 2])
        rotate([0, 0, i * 120])
            translate([18, 0, 0])
                cylinder(h = 3.2, d = 8.0); // Coplanar at Z=0 -> z-fighting skin!
}
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>✅ After (Standardized <code>BOSL2</code> + <code>fdm_std.scad</code> — Fast, Self-Documenting &amp; Print-Ready)</strong></summary>

\`\`\`openscad
// ============================================================================
// Starfleet Magnetic Cable Bracket
// ============================================================================
// Support-free desk bracket with 3x underside 8x3 mm neodymium magnet pockets
// and 51-degree vaulted honeycomb core resting flat on Z = 0.
// ============================================================================

include <fdm_std.scad>
include <startrek_lcars.scad>

/* [Bracket Dimensions] */
// Overall bracket width in mm
bracket_w = 80.0; // [50.0:2.0:160.0]
// Overall bracket depth in mm
bracket_d = 50.0; // [35.0:2.0:110.0]
// Structural base height in mm
base_h = 6.0;     // [4.8:0.2:10.0]

/* [Hidden] */
mag_orbit_r = 18.0;

module starfleet_mag_bracket() {
    fdm_assert_wall(base_h, FDM_MIN_WALL_STRUCTURAL, "base_h");

    difference() {
        // 1. BOSL2 rounded rectangle extruded in 1 fast 2D-first operation
        st_color(ST_HULL_DARK)
            linear_extrude(height = base_h, convexity = 6)
                st_rounded_rect_2d(bracket_w, bracket_d, r = 4.0);

        // 2. BOSL2 zrot_copies() + polyhole-compensated 45°-vaulted magnet pockets
        zrot_copies(n = 3, r = mag_orbit_r)
            st_mag_pocket_bottom(d = 8.28, h = 3.2);
    }
}

starfleet_mag_bracket();
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Why the Standardized Version Is Easier to Reason With:</strong></summary>

1. **\`st_rounded_rect_2d(w, h, r)\` (backed by BOSL2 \`rect([w, h], rounding = r)\`)** states your exact intent without manual \`w - 2*r\` subtraction.
2. **\`zrot_copies(n = 3, r = mag_orbit_r)\`** from [\`BelfrySCAD/BOSL2\`](https://github.com/BelfrySCAD/BOSL2) replaces manual \`for (i = [0 : N-1]) rotate([0, 0, i * 360 / N]) translate([r, 0, 0])\` loops (and exposes \`$idx\` and \`$ang\` when you need the current index or angle!).
3. **\`up(z)\`, \`down(z)\`, \`left(x)\`, \`right(x)\`, \`fwd(y)\`, \`back(y)\`** from BOSL2 make single-axis movements unmistakable at a glance instead of counting zeros inside \`translate([0, 0, z])\`.
4. **\`st_mag_pocket_bottom(8.28, 3.2)\`** automatically applies Nophead polyhole compensation (\`st_poly_r\` / \`r_poly\`), extends \`-eps\` (\`-0.02 mm\`) below \`Z = 0\` via \`down(eps)\` to eliminate coplanar z-fighting, and roofs the pocket with a \`45°\` self-supporting cone.

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. The 5 Customizer &amp; MakerWorld Rules Every <code>.scad</code> File Must Follow</strong></summary>

Both the OpenSCAD desktop **Customizer** panel, **Bambu Lab MakerWorld's Parametric Model Maker**, and our repository's static parser utility function \`discover_customizer_params(scad_path)\` (\`scripts/scad_utils.py\`) read special comments at the top of your \`.scad\` file to build an interactive form automatically:

1. **Start with a \`// ===...\` Header Banner**:
   The utility function \`parse_scad_header(scad_path)\` (\`scripts/scad_utils.py\`) extracts the first non-border comment line as the model's showcase title and subsequent lines as its summary description for GitHub Pages and SEO metadata.
2. **Use \`/* [Tab Name] */\` Section Headers & Simple Literal Values**:
   Customizer parsers only recognize simple literals (\`number\`, \`true\`/\`false\`, \`"string"\`, or \`[n1, n2, n3]\`) assigned **before the first \`{\` or \`module\`/\`function\` declaration**. Never put calculated formulas (\`inner_w = outer_w - 4;\`) in a visible Customizer tab.
3. **Always Annotate Numeric Parameters with \`// [min:step:max]\` Slider Ranges**:
   Every numeric parameter must have a range comment (\`desk_thickness = 26.0; // [12.0:0.5:50.0]\`) and state its physical unit (\`mm\` or \`deg\` degrees) in the preceding \`//\` description line. This prevents users from entering negative or non-manifold numbers and populates the allowed range column in the web showcase.
4. **Isolate Internal Constants After \`/* [Hidden] */\`**:
   Variables placed after \`/* [Hidden] */\` (such as \`$fa\`, \`$fs\`, \`$slop\`, \`eps\`, \`render_color\`, hex color constants \`ST_*\` / \`ER_*\`, and derived geometry math) are hidden from the Customizer UI so end-users only see clean, meaningful sliders.
5. **Standardize Multi-Part Routing (\`part = "assembly"\`)**:
   Multi-part models expose \`part = "assembly"; // ["assembly", "body", "door"]\` (auto-discovered by \`discover_printable_variants()\` in \`scripts/scad_utils.py\`). While \`"assembly"\` poses parts in 3D space for visual inspection, **every printable part option must render flat on \`Z = 0\` (\`min_z == 0.00 mm\`)**.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Automated Static Linting (<code>make lint</code>) &amp; CI DFM Validation (<code>make validate</code>)</strong></summary>

Documentation alone drifts unless enforced by automation. In [\`sks/3d-prints\`](https://github.com/sks/3d-prints/blob/main/scripts/validate_scad.py), every pull request and local build runs a two-stage verification pipeline:

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Stage 1: Instant Static Source Linter (<code>make lint</code> -&gt; <code>lint_scad_source()</code>)</strong></summary>

Running \`make lint\` invokes \`python3 scripts/validate_scad.py --lint-only\`, which executes the Python static analysis utility function \`lint_scad_source(scad_path)\` (\`scripts/scad_utils.py\`) across all \`145+\` \`.scad\` files in **under \`0.15\` seconds** without launching OpenSCAD:

| Static Lint Rule | What \`lint_scad_source()\` Checks | Why It Prevents Bugs |
| :--- | :--- | :--- |
| **1. Header Banner** | \`parse_scad_header(scad_path)\` returns a non-empty \`title\` and \`description\` | Guarantees every model has rich SEO titles, descriptions, and catalog cards |
| **2. Preview-Aware Tessellation** | File includes \`fdm_std.scad\` / \`startrek_lcars.scad\` / \`engineering_decor_lib.scad\` / \`BOSL2/std.scad\` or gates \`$fa\`/\`$fs\` on \`$preview\`, with no unconditional global \`$fn > 32\` | Keeps F5 previews interactive and F6 Manifold exports smooth |
| **3. Zero Debug Modifiers** | Scans active geometry statements outside string literals for leftover \`#\`, \`!\`, or \`%\` modifiers | Prevents accidentally exporting a debug subtree (\`!\`) or missing background modifier (\`%\`) |
| **4. Customizer Hygiene & Slider Ranges** | Verifies no internal constants (\`eps\`, \`render_color\`, \`UPPER_SNAKE_CASE\`) leak before \`/* [Hidden] */\` and every numeric Customizer variable has a \`// [min:step:max]\` range | Ensures 100% compatibility with OpenSCAD Customizer and Bambu MakerWorld |
| **5. Registered Multi-Color Tokens** | Verifies every \`st_color(...)\` argument is a valid \`#RRGGBB\` hex string or registered in \`KNOWN_SCAD_COLORS\` | Guarantees \`discover_scad_colors()\` exports every filament color layer into \`<stem>_all_3mf.zip\` |

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Stage 2: 2-Manifold Topology &amp; Bambu Lab DFM Gate (<code>make validate</code> -&gt; <code>analyze_mesh()</code>)</strong></summary>

After static linting passes, \`python3 scripts/validate_scad.py --discover-modes\` compiles every printable variant into a binary **Stereolithography (\`.STL\`)** mesh via the **Manifold** kernel (\`--summary=all --export-format=binstl\`) and verifies via \`analyze_mesh()\` and \`evaluate_dfm()\`:
- **Zero OpenSCAD Warnings/Errors**: Any \`WARNING:\`, \`DEPRECATED:\`, or \`ERROR:\` message fails the build.
- **2-Manifold Watertightness**: \`open_edges == 0\`, \`non_manifold_edges == 0\`, positive volume.
- **Single Connected Shell**: \`shells == 1\` (multi-part print-in-place designs connect adjacent \`Z = 0\` pieces via \`st_breakaway_sprue\`).
- **Build Plate Contact & Fit**: \`|min_z| <= 0.05 mm\`, \`bed_area_mm2 >= 15.0 mm²\`, and bounding box within the \`256 × 256 × 256 mm\` Bambu Lab P1S / X1C / A1 build volume.

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Utility Functions &amp; Modules Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`lint_scad_source\` | \`scripts/scad_utils.py\` (Python static \`.scad\` code linter) | Statically checks \`.scad\` files in \`< 0.1s\` for header banners, preview-aware \`$fa\`/\`$fs\`, \`// [min:step:max]\` slider ranges, \`/* [Hidden] */\` isolation, zero \`#\`/\`!\`/\`%\` debug modifiers, and registered \`st_color()\` tokens | A spell-checker for 3D CAD code that reads every \`.scad\` file in a blink to catch missing slider ranges, leftover debug flags, or slow settings before you even press render. |
| \`discover_customizer_params\` | \`scripts/scad_utils.py\` (Python Customizer metadata parser) | Extracts top-level OpenSCAD Customizer variables grouped by \`/* [Section] */\` tabs (excluding \`/* [Hidden] */\`) with defaults, \`// [min:step:max]\` options, and descriptions | Reads the special comments at the top of an OpenSCAD file and turns them into a neat table of user-adjustable sliders and dropdowns on the website. |
| \`parse_scad_header\` | \`scripts/scad_utils.py\` (Python header banner parser) | Parses the leading \`// ===...\` comment block of a \`.scad\` file into \`(title, description)\` | Reads the title sign at the very top of a \`.scad\` file so the website and search engines know what the 3D model is called and what it does. |
| \`discover_printable_variants\` | \`scripts/scad_utils.py\` (Python variant/mode router parser) | Discovers all printable \`part\` options (skipping \`"assembly"\`) and \`*_mode\` generator enums from Customizer comments | Automatically finds every separate printable piece (like a box's body, door, and wings) inside a single \`.scad\` file so the build script can export and test each piece on its own. |
| \`st_rounded_rect_2d\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library; backed by BOSL2 \`rect()\`) | Centered 2D rectangle of width \`w\`, height \`h\`, and clamped corner fillet radius \`r\` (\`rect([w, h], rounding = cr)\`) | Draws a flat 2D rectangle with smooth rounded corners using BOSL2 so sharp corners don't snag or peel up from the print bed. |
| \`r_poly\` | \`lib/fdm_std.scad\` (NopSCADlib circumscribed polyhole radius formula) | \`r_poly(d, n = 32) = (d * 0.5) / cos(180 / n)\` expanding an \`n\`-sided polygon to circumscribe diameter \`d\` | Computer circles are actually polygons whose flat sides lean inward and make holes slightly too tight—this formula nudges the corners outward just enough so a real round screw or peg fits on the first try. |
| \`fdm_teardrop_2d\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library; backed by BOSL2 \`teardrop2d()\`) | 2D horizontal hole profile topped with a \`45°\` truncated tent roof (\`cap_h = 0.575 * d\`) for support-free horizontal bores | A 2D hole stencil shaped like an upside-down water drop with a 45° tent roof on top so sideways tunnels print round without the ceiling caving in. |
| \`fdm_structural_core_cutter\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Carves whole-cell 51°-vaulted structural cores (\`"honeycomb"\`, \`"isogrid"\`, \`"ortho_rib"\`, \`"diamond_truss"\`, \`"radial_web"\`) into base plates | Carves a honeycomb, triangle, or waffle grid with pointy pyramid roofs into the bottom of a heavy plastic base—saving up to 35% plastic, stopping corners from curling up, and making the part stronger with vertical rib walls. |
| \`analyze_mesh\` | \`scripts/scad_utils.py\` (Python binary \`.STL\` topology & DFM analyzer) | Computes watertightness, connected shells, \`min_z\`, \`bed_area_mm2\`, \`steep_overhang_mm2\`, and \`min_cavity_roof_mm\` | An automated X-ray inspector that checks a 3D model file to make sure it has no leaks, sits flat on the print bed, needs no messy support scaffolding, and won't poke holes through thin floors. |

</details>`,
  },
  {
    slug: "10-interactive-wled-diffusers-iot-sensors-and-slim-ribbed-bases",
    number: 10,
    track_id: "mechanisms",
    level: "Intermediate → Advanced",
    reading_minutes: 11,
    title: "Interactive WLED Diffusers, DIY ESP32/ESPHome IoT Sensors & Multi-Tier Slim Ribbed Bases",
    subtitle:
      "Why 0.80 mm (4-layer) Opal Diffuser White windows eliminate infill shadows, how to integrate ESP32/OLED/NFC/MEMS/ToF sensors without trapped mesh shells, and how multi-tier deep vaulted ribs slim heavy bottoms by up to 30%.",
    doc_path: "docs/blogs/10-interactive-wled-diffusers-iot-sensors-and-slim-ribbed-bases.md",
    example_models: [
      "ecb01_lcars_desktop_control_deck",
      "ecb02_mini_warp_core_telemetry_lamp",
      "er15_daystrom_raspberry_pi_lcars_server_bay",
      "st09_hailing_frequency_mute_button",
      "st14_borg_alcove_mag_parts_tray",
    ],
    glossary_ids: [
      "wled_diffuser_window",
      "iot_sensor_pocket",
      "multi_tier_core_zones",
      "magnet_floor_septum",
      "connected_shell",
    ],
    markdown: `# Interactive WLED Diffusers, DIY ESP32/ESPHome IoT Sensors & Multi-Tier Slim Ribbed Bases

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate → Advanced (Embedded Electronics Integration, Optical Diffusion & Structural Slimming)
- **Reading Pace**: ~11 minutes
- **Real-World Catalog Examples**: \`ecb01_lcars_desktop_control_deck\` (**Engineering Command Bay (\`ecb\`) Series #01 — Library Computer Access and Retrieval System (LCARS) Control Deck**), \`ecb02_mini_warp_core_telemetry_lamp\` (**\`ecb\` Series #02 — Enterprise-D Warp Core Lamp**), \`er15_daystrom_raspberry_pi_lcars_server_bay\` (**Engineering Room Decor (\`er\`) Series #15**), \`st09_hailing_frequency_mute_button\` (**Star Trek (\`st\`) Series #09**), \`st14_borg_alcove_mag_parts_tray\`, \`st42_biobed_monitor_plant_pot\`

> **Interactive Utility & Acronym Annotations**: Every short form is expanded on first appearance, and every OpenSCAD or Python utility module, function, or constant (such as \`ER_DIFFUSER_WHITE\`, \`er_led_strip_channel\`, \`st_wled_channel_vaulted\`, \`st_ntag215_sticker_recess\`, \`st_iot_sensor_pocket_vaulted\`, \`fdm_structural_core_cutter\`, \`_fdm_cell_zone_h\`, or \`generate_3mf_guide_markdown\`) is interactive—**hover or press \`Tab\` to view its inline helper popover**, or **click / press \`Enter\` to open the full Utility Function Reference Modal**.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The <code>0.80 mm</code> (<code>4</code>-Layer) Translucent WLED Diffuser Law</strong></summary>

Turning a static **Three-Dimensional (3D)** print into an interactive smart-home or homelab device starts with clean optical diffusion for **Web-enabled Light-Emitting Diode (WLED)** strips (\`5\` Volt (\`V\`) addressable **Worldsemi \`WS2812B\`** or **\`SK6812\`** **Light-Emitting Diode (LED)** strips).

If you print a diffuser window that is \`2.0\` millimeters (\`mm\`) thick using standard slicer settings, **Bambu Studio** prints \`4\` bottom layers (\`0.80 mm\`), \`4\` top layers (\`0.80 mm\`), and \`0.40 mm\` of **sparse rectilinear or gyroid infill** in between—casting an ugly cross-hatched shadow grid directly across your glowing LCARS light bar! Conversely, a single \`0.20 mm\` or \`0.40 mm\` layer is fragile, sags over \`10–12 mm\` LED channels, and shows harsh pinpoint LED hotspots.

### Why \`ER_DIFFUSER_H = 0.80 mm\` (\`4 × 0.20 mm\` Layers) Is the Optical Sweet Spot
In both \`lib/engineering_decor_lib.scad\` (prefix \`er_\` / \`ER_\`, our **Engineering Room Decor Shared Library**) and \`lib/startrek_lcars.scad\` (prefix \`st_\` / \`ST_\`, our **Star Trek LCARS Shared Library**), every printable diffuser lens uses:
- **\`ER_DIFFUSER_WHITE = "#f8fafc"\`** (exported automatically as \`<stem>_diffuser_white.3mf\` for **Bambu Basic Jade White Polylactic Acid (PLA)** or **Translucent Polyethylene Terephthalate Glycol-modified (PETG)**), and
- **\`ER_DIFFUSER_H = 0.80 mm\`** (\`4\` exact \`0.20 mm\` **Fused Deposition Modeling (FDM)** layers).

Because standard Bambu Studio profiles default to \`4\` bottom shell layers and \`4\` top shell layers, an \`0.80 mm\` window slices as **100% solid, cross-ply rectilinear translucent shells with zero sparse infill lines**, blending adjacent \`WS2812B\` pixels into a smooth neon glow while remaining stiff enough to bridge cleanly across a \`12.4 mm\` LED track (\`er_led_strip_channel\` or \`st_wled_channel_vaulted\`).

\`\`\`mermaid
flowchart LR
  HUB["Orange Pi / Home Assistant Hub<br/>Mosquitto MQTT + Node-RED + Webhooks"] -->|"Wi-Fi / MQTT JSON"| MCU["ESP32 / ESP32-C3 SuperMini<br/>WLED v0.14+ or ESPHome Firmware"]
  MCU -->|"GPIO Data (5V WS2812B)"| LED["12.4 mm LED Channel + 48° Vault<br/>er_led_strip_channel / st_wled_channel_vaulted"]
  LED -->|"Smooth Neon Glow"| DIFF["0.80 mm Opal Diffuser White Lens<br/>ER_DIFFUSER_WHITE (4 Solid Layers, 0% Infill)"]
  SENS["DIY IoT Sensors & Inputs<br/>SSD1306 OLED, NTAG215 NFC, BME280, INMP441, Cherry MX"] -->|"I2C / GPIO / ADC"| MCU
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Three CSG Mesh Laws for Embedded WLED Channels &amp; IoT Cavities</strong></summary>

When subtracting internal wiring tunnels, **Near-Field Communication (NFC)** reader bays, or LED channels inside **Constructive Solid Geometry (CSG)** \`difference()\` blocks, three non-obvious geometry traps can break **Design for Manufacturability (DFM)** validation (\`scripts/validate_scad.py\` and \`scripts/audit_gadget_usability.py\`):

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Law 1: Always Vent Internal WLED &amp; NFC Chambers (<code>shells == 1</code>)</strong></summary>

- **The Trap**: If you subtract a completely sealed internal box inside \`difference()\` (for example, an under-eraser \`PN532 / RC522\` NFC reader cavity or a buried LED pocket with no wire exit hole), OpenSCAD creates an **enclosed inward-facing air bubble**. When \`split_mesh_shells()\` (\`scripts/scad_utils.py\`) counts connected triangle components, that trapped void registers as **\`shells = 2\`**, failing DFM validation and trapping air/resin.
- **The Fix**: Every internal LED or sensor cavity must connect directly to the exterior mesh surface—either by opening along an outer lip (\`ecb01_lcars_desktop_control_deck.scad\` front \`-Y\` desk-underglow channel at \`z = 6.5 mm\`) or by piercing the rear wall with a \`45°\` teardrop wire exit bore (\`fdm_teardrop_2d\`, \`Ø6.5 mm\` in \`ecb08_magnetic_lcars_marker_sprint_caddy.scad\`).

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Law 2: Use Raised Bulkhead Light-Bar Rails Above Thin Honeycomb Floors (<code>septum &gt;= 0.60 mm</code>)</strong></summary>

- **The Trap**: On open server sleds with a \`3.0 mm\` floor (\`ecb03_under_desk_orange_pi_sled.scad\`) whose underside already has a \`1.7 mm\` deep honeycomb core, subtracting a \`1.0 mm\` deep LED channel from the top face leaves a **\`0.40 mm\` (\`2\`-layer) paper-thin septum** (\`< 0.60 mm\` minimum).
- **The Fix**: Extrude **raised \`3.2 mm\` WLED light-bar bulkhead rails (\`z = 3.0..6.2 mm\`)** on top of the floor plate and cap them with \`0.80 mm\` \`ER_DIFFUSER_WHITE\` lenses. The floor septum stays \`100%\` solid while the LED strip sits inside a dedicated glare-shielded channel.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Law 3: Center Sensor Through-Bores on Multi-Color LCARS Accent Pads</strong></summary>

- **The Trap**: Cutting a sensor aperture (\`Ø8.0 mm\` \`LD2410C\` millimeter-wave (\`mmWave\`) human-presence sensor or \`Ø5.2 mm\` \`VEML7700\` ambient-light sensor in \`ecb09_wall_mounted_tablet_telemetry_frame.scad\`) across the edge of a \`0.60 mm\` multi-color \`st_lcars_pill_2d\` inlay can slice that accent color into tiny disconnected islands or create razor-thin color slivers.
- **The Fix**: Coaxially center each through-bore on its parent LCARS pill pad (leaving \`>= 2.0 mm\` annular collar width all around) so every \`.3MF\` **Automatic Material System (AMS)** color layer remains clean and continuous.

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Sourced DIY Home Electronics, ESP32/ESPHome &amp; Smart-Sensor Cavities</strong></summary>

Across \`models/engineering_command_bay/\` (\`ecb01\`–\`ecb12\`), \`models/engineering_room_decor/\` (\`er01\`–\`er35\`), and \`models/startrek_gadgets/\` (\`st02\`–\`st42\`), every electronics mount is sized to real off-the-shelf maker breakout boards with support-free \`45°–48°\` roofs (\`st_iot_sensor_pocket_vaulted\`, \`st_wled_channel_vaulted\`, \`st_ntag215_sticker_recess\`):

| DIY Electronics Module | Nominal Board / Package Size | Calibrated OpenSCAD Cavity / Bore | Example Models & Smart-Home Role |
| :--- | :--- | :--- | :--- |
| **\`WS2812B / SK6812\` 5V LED Strip** | \`10.0 mm\` bare **Printed Circuit Board (PCB)** / \`12.0 mm\` **Ingress Protection (IP65)** | \`12.4 × 3.0 mm\` (\`er_led_strip_channel\`) or \`48°\` \`st_wled_channel_vaulted\` + \`0.80 mm\` \`ER_DIFFUSER_WHITE\` | \`ecb01\`–\`ecb12\`, \`er01\`, \`er08\`, \`er13\`, \`st09\`, \`st21\` — **Message Queuing Telemetry Transport (MQTT)** build-status & Red Alert lighting |
| **\`ESP32\` DevKit / \`ESP32-C3 SuperMini\`** | \`51 × 28 mm\` (\`48 × 25.4 mm\` holes) / \`22.5 × 18.0 mm\` | \`48.0 × 25.4 mm\` M2.5 standoffs (\`ecb01\`) or \`23.5 × 18.8 × 3.2 mm\` pocket (\`er02\`, \`er12\`, \`er17\`, \`st09\`) | Runs **WLED (\`v0.14+\`)** or **ESPHome** over Wi-Fi / Bluetooth Low Energy (\`BLE\`) |
| **\`Raspberry Pi 4/5\` & \`Orange Pi 5\`** | \`85 × 56 mm\` (\`58.0 × 49.0 mm\` M2.5 holes) | \`58.0 × 49.0 mm\` polyhole standoffs (\`r_poly(2.35, 20)\`) + unobstructed port bays | \`er15_daystrom_raspberry_pi_lcars_server_bay\`, \`ecb03_under_desk_orange_pi_sled\` |
| **\`0.96"\` \`SSD1306\` Inter-Integrated Circuit (\`I2C\`) Organic LED (\`OLED\`)** | \`27.3 × 27.8 mm\` PCB (\`16 × 26 mm\` active glass) | \`16.0 × 26.0 mm\` viewport bezel + vaulted rear wiring bay | \`ecb01\`, \`er15\`, \`er23\` — Live **Central Processing Unit (CPU)** temp, Git branch, or Stardate |
| **\`EC11\` Rotary Encoder + Push Switch** | \`Ø6.8 mm\` threaded bushing, \`12 × 12 mm\` body | \`Ø7.2 mm\` panel bore (\`r_poly\`) | \`ecb01\` — Physical WLED brightness, effect speed, or desktop audio volume knob |
| **\`INMP441\` / \`MAX4466\` Micro-Electro-Mechanical Systems (\`MEMS\`) Mic** | \`Ø14 mm\` / \`15 × 10 mm\` breakout | Front \`Ø3.2 mm\` \`45°\` teardrop acoustic port (\`fdm_teardrop_2d\`) into base bay | \`ecb02\`, \`er08\`, \`er14\` — Sound-reactive WLED Warp Core plasma pulsing |
| **\`NTAG215\` NFC Tag & \`PN532 / RC522\` Reader** | \`Ø18–25 mm\` coin sticker (\`0.4 mm\` thick) | \`st_ntag215_sticker_recess(19.0, 0.55)\` (\`0.0 mm²\` overhang) or \`Ø27.2 mm\` coin pocket (\`2.4 mm\` thin read wall) | \`ecb08\`, \`ecb12\`, \`er01\`, \`er28\`, \`er31\`, \`er32\`, \`st02\`, \`st04\`, \`st14\` — Tap phone or dock Sprint Badge to trigger Home Assistant scenes |
| **\`TTP223\` Touch, \`KW12-3\` Microswitch & \`KY-003\` Hall Sensor** | \`15 × 11.5 mm\` / \`20 × 6.5 × 10.5 mm\` / \`18 × 15 mm\` | \`12 × 15 mm\` touch pocket (\`ecb05\`); \`20 × 6.5 × 10.5 mm\` switch bay (\`ecb06\`, \`er24\`); \`st_iot_sensor_pocket_vaulted\` (\`er09\`, \`er27\`, \`er33\`, \`st21\`, \`st24\`) | Touch-to-mute mic shroud, auto-KVM laptop dock switch, safety flip-cover \`"ARMED"\` trigger, and magnetic vault tamper alert |
| **\`BME280\` Env, \`DS18B20\` Thermal, \`VL53L0X\` Time-of-Flight (\`ToF\`), \`LD2410C\` & Soil Probe** | Standard maker sensor breakouts | Louvered \`BME280\` frame (\`er01\`, \`st02\`); \`DS18B20\` exhaust/mug well (\`er17\`, \`st31\`); \`Ø5.2\` / \`Ø8.0 mm\` optical/mmWave bores (\`ecb09\`, \`ecb11\`); \`22.5 × 2.8 mm\` soil slot (\`st42\`) | Room climate telemetry, thermal halo color shift, \`"Purge-Bin Full"\` optical alert, auto-wake wall tablet, and live plant moisture **Analog-to-Digital Converter (\`ADC\`)** telemetry |

Every \`.3MF\` \`.ZIP\` bundle generated by \`generate_3mf_guide_markdown()\` (\`scripts/scad_utils.py\`) automatically inspects the \`.scad\` source for these hardware keywords and injects tailored **General-Purpose Input/Output (\`GPIO\`)** pinouts and assembly instructions directly into the download's \`README.md\`.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Slimming Heavy Bottoms Without Losing Strength: Multi-Tier Per-Zone Deep Vaulted Ribs</strong></summary>

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Why Uniform Shallow Pockets Leave Heavy Bottoms</strong></summary>

In an initial single-depth lightweighting pass, capping underside pocket height at \`h = 3.4 mm\` keeps thin plaques safe—but inside thicker \`6.0–14.0 mm\` pedestals (\`er17\`, \`st19\`, \`st20\`), \`11.8 mm\` magnetic parts trays (\`st14\`), and \`78 mm\` angled control wedges (\`ecb01\`), a \`3.4 mm\` pocket leaves **\`3–10 mm\` of solid plastic brick** above the cell roofs! Conversely, raising \`h\` globally to \`8.0 mm\` would punch straight through \`4.8 mm\` wall plaques and \`3.0 mm\` side-by-side \`Part B\` rotary dials.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>The Two-Part Engineering Solution (<code>[zx, zy, zw, zd, zh]</code>)</strong></summary>

1. **Slim Exterior Bottom Plates to Minimum Structural Septum Height**:
   - **Wall plaques, split frames, and NFC badges without \`8×3 mm\` magnets** (or with \`6×2 mm\` magnets whose \`45°\` cone apex is \`z = 3.63 mm\`): slim \`base_h\` from \`6.2–7.2 mm\` down to **\`4.4–4.8 mm\`** (\`ecb08\`, \`ecb09\`, \`er01\`, \`er02\`, \`er07\`, \`er29\`, \`er32\`), cutting \`20–30%\` of dead bottom mass immediately.
   - **Bases with \`8×3 mm\` underside magnets (\`st_mag_pocket_bottom(8.28, 3.2)\`, cone apex at \`z = 5.08 mm\`)**: slim \`base_h\` to **\`5.8 mm\`** (\`st04\`, \`st09\`, \`st24\`, \`st36\`, \`st39\`), preserving an exact **\`>= 0.72 mm\` (\`4\`-layer) solid septum** above every magnet pocket.
2. **Multi-Tier Per-Zone Deep Ribbed Cores (\`_fdm_cell_zone_h\` & \`_fdm_max_zone_h\` in \`lib/fdm_std.scad\`)**:
   - \`fdm_structural_core_cutter\` accepts an optional **5th element \`zh\`** on any zone \`[zx, zy, zw, zd, zh]\`, and \`solve_model_core_params()\` (\`scripts/audit_and_apply_lightweighting.py\`) automatically computes multi-tier safe depth maps across \`z = 1.7 .. 10.5 mm\`:
     - Under shallow magnet/WLED regions, cells carve to \`h = 2.8–3.4 mm\`.
     - Under thick pedestals, angled wedges, and between hex screw bowls (\`ecb01\`, \`er23\`, \`st02\`, \`st14\`, \`st20\`), upgrade zones carve **\`zh = 4.8..10.5 mm\` deep vertical shear-web ribs** while preserving \`>= 0.95 mm\` solid top floor skin!
     - Under thin side-by-side \`Part B\` rotors and sliders, shallow zones simultaneously carve **\`zh = 1.7 mm\`** mini-vaults in the exact same pass.
   - Because bending stiffness scales cubically with total section depth ($I = \\frac{b(H^3 - h_c^3)}{12}$), replacing a solid \`10 mm\` bottom block with \`8.5 mm\` deep continuous Arachne perimeter ribs + a \`1.5 mm\` top skin retains **\`> 90%\` of flexural stiffness** while slashing filament usage (\`-27.7\` cubic centimeters (\`cm³\`) on \`ecb01\`, \`-32.2 cm³\` on \`ecb09\`, and \`-20%\` to \`-30%\` across \`er01\`, \`er02\`, \`er31\`, \`st09\`, \`st14\`, and \`st20\`).

\`\`\`text
  MULTI-TIER PER-ZONE DEEP RIBBED CORE ([zx, zy, zw, zd, zh] in lib/fdm_std.scad):
                   ┌──────────────────────────────┐
                   │   THICK PEDESTAL / WEDGE     │
                   │    ╱╲        ╱╲        ╱╲    │ ▲
  ┌────────────────┤   ╱51°      ╱51°      ╱51°   │ │ zh = 8.0..10.5 mm
  │ SHALLOW PLAQUE │  │    │    │    │    │    │  │ │ Deep Vertical Shear Ribs!
  │   ╱╲      ╱╲   │  │    │    │    │    │    │  │ │
  │  │  │    │  │  │  │    │    │    │    │    │  │ │  ┌───────────────┐
  └──┘  └────┘  └──┴──┘    └────┘    └────┘    └──┴─┘  │ PART B ROTOR  │
  ◄── h = 3.4 mm ──►◄─────── zh = 8.0 mm ─────────►    └──┘ ╲──╱ ╲──┘──┘ zh = 1.7 mm
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>💡 ELI5 (Explain Like I'm 5): Cathedral Ceilings Under the Tall Towers</strong></summary>

Imagine carving rooms underneath a LEGO castle that has a low front porch (\`4.8 mm\` tall) and a tall back tower (\`12 mm\` tall). If every room underneath is only \`3 mm\` tall, the tall back tower still has a giant heavy brick of solid plastic sitting above the ceiling! With **multi-tier zones (\`[zx, zy, zw, zd, zh]\`)**, the rooms under the low porch get \`3.4 mm\` ceilings, tiny spinning wheels next door get \`1.7 mm\` mini-ceilings, and the rooms under the tall tower stretch all the way up to \`10.5 mm\` tall **cathedral ceilings** with pointy \`51°\` roofs—making the tall tower super light while tall vertical walls hold everything up like castle pillars!

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Utility Functions, Modules &amp; Constants Referenced in This Guide</strong></summary>

| Utility Function / Constant | Library File & Prefix Meaning | Technical Purpose & Default Signature | 💡 ELI5 (Explain Like I'm 5) |
| :--- | :--- | :--- | :--- |
| \`ER_DIFFUSER_WHITE\` | \`lib/engineering_decor_lib.scad\` & \`lib/startrek_lcars.scad\` (\`ER_\` = Engineering Room Decor Constant) | Translucent filament layer color constant (\`"#f8fafc"\`, exported to \`<stem>_diffuser_white.3mf\` at \`ER_DIFFUSER_H = 0.80 mm\`) | A special milky-white color tag (\`0.8 mm\` = 4 thin layers) that prints like a frosted lampshade so LED lights glow smoothly instead of showing bright dots. |
| \`er_led_strip_channel\` | \`lib/engineering_decor_lib.scad\` (\`er_\` = Engineering Room Decor Shared Library) | Carves a \`12.4 mm\` wide × \`3.0 mm\` deep \`WS2812B / SK6812\` addressable LED strip trench (\`len = 100.0, strip_w = 12.4, depth = 3.0\`) | Cuts a neat recessed track on the back or bottom of a model where a standard peel-and-stick smart RGB LED strip presses right in. |
| \`st_wled_channel_vaulted\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | Self-supporting \`48°\`-vaulted WLED wire & pixel routing tunnel on \`Z = 0\` (\`len = 48.0, w = 4.2, h_wall = 1.2\`, \`0.0 mm²\` overhang) | Digs a hidden wire tunnel with a pointy \`48°\` tent roof on the bottom of a gadget so LED wires hide cleanly underneath with zero saggy plastic. |
| \`st_ntag215_sticker_recess\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | Shallow \`0.55 mm\` × \`Ø19.0 mm\` underside recess on \`Z = 0\` for \`NTAG215 / NTAG213\` NFC stickers (\`0.0 mm²\` steep overhang) | A shallow coin-shaped dimple underneath a stand or badge where you stick a tap-to-pay style smart NFC sticker to trigger phone shortcuts with one tap. |
| \`st_iot_sensor_pocket_vaulted\` | \`lib/startrek_lcars.scad\` (\`st_\` = Star Trek LCARS Shared Library) | Self-supporting \`48°\`-vaulted pocket (\`len = 16.5, w = 3.8, h_wall = 1.2\`) for \`KY-003\` Hall sensors, reed switches, \`DS18B20\` probes & microswitches | A support-free sensor garage with a \`48°\` tent roof where tiny magnetic, temperature, or click switches tuck inside your 3D print. |
| \`_fdm_cell_zone_h\` | \`lib/fdm_std.scad\` (\`_fdm_\` = Internal Fused Deposition Modeling Standard Library helper) | Evaluates per-zone vertical height overrides \`[zx, zy, zw, zd, zh]\` across all 9 cell boundary points (\`cx, cy, r_bound, zones, default_h\`) | Checks how tall the plastic is right above each honeycomb room so thick pedestals get extra-deep rooms (\`up to 10.5 mm\`) while thin dials get shallow rooms (\`1.7 mm\`). |
| \`fdm_structural_core_cutter\` | \`lib/fdm_std.scad\` (\`fdm_\` = Fused Deposition Modeling Standard Library) | Multi-mode, shape-adaptive, multi-tier \`51°\`-vaulted structural core cutter (\`w, d, h, mode, zones, shape_adaptive\`) | Carves deep vertical-walled honeycomb, triangle, or diamond rooms into the bottom of a part so it uses way less plastic without losing strength. |
| \`generate_3mf_guide_markdown\` | \`scripts/scad_utils.py\` (Python \`.3MF\` print-pack documentation generator) | Generates tailored \`README.md\` print, AMS slot, mechanical assembly, and WLED/OLED/NFC/ESPHome GPIO wiring guides inside every \`<stem>_all_3mf.zip\` | Automatically writes a custom instruction booklet inside every download ZIP—including which wire goes to which ESP32 pin when a model has LEDs or smart sensors! |

</details>`,
  },
  {
    slug: "11-domain-driven-openscad-architecture-and-reusable-widgets",
    number: 11,
    track_id: "mechanisms",
    level: "Intermediate → Advanced",
    reading_minutes: 12,
    title: "Domain-Driven OpenSCAD Architecture, BOSL2 Attachables & Reusable Hardware Widgets",
    subtitle:
      "How to structure large parametric CAD repositories into 5 clean DDD layers: validated BOSL2 struct Value Objects, hybrid attachable() + Z=0 composite widgets, decoupled theme palettes, and 1-command CLI scaffolding.",
    doc_path: "docs/blogs/11-domain-driven-openscad-architecture-and-reusable-widgets.md",
    example_models: [
      "ecb01_lcars_desktop_control_deck",
      "gt01_binoculars_eyeglass_pen_dock",
      "rf01_pocket_brick_handheld_fidget_pad",
    ],
    glossary_ids: [
      "fdm",
      "build_plate_z0",
      "magnet_floor_septum",
      "connected_shell",
    ],
    markdown: `# Domain-Driven OpenSCAD Architecture, BOSL2 Attachables & Reusable Hardware Widgets

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate → Advanced (Software Engineering for Parametric Hardware, **Domain-Driven Design (DDD)**, **Belfry OpenSCAD Library v2 (\`BOSL2\`)** Attachments & CLI Scaffolding)
- **Reading Pace**: ~12 minutes
- **Real-World Catalog Examples**: [\`ecb01_lcars_desktop_control_deck\`](../../models/engineering_command_bay/ecb01_lcars_desktop_control_deck.scad), [\`gt01_binoculars_eyeglass_pen_dock\`](../../models/gta6_equipment/gt01_binoculars_eyeglass_pen_dock.scad), [\`rf01_pocket_brick_handheld_fidget_pad\`](../../models/retro_90s_2000s_fidgets/rf01_pocket_brick_handheld_fidget_pad.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why Parametric OpenSCAD Codebases Need Domain-Driven Design (DDD)</strong></summary>

**OpenSCAD (\`.scad\`)** is a pure-functional, immutable **Constructive Solid Geometry (CSG)** language with a flat symbol table, dynamic \`$special\` variables, and two distinct import statements (\`include <...>\` vs. \`use <...>\`). As a 3D-printing repository grows past dozens of models, three classic anti-patterns emerge:

1. **Entangled Theme & Engineering Contexts**: Generic mechanisms (clicky ratchets, snap-fit axles, captive dovetail sliders) and off-the-shelf hardware cutters (Cherry MX switches, USB Type-C ports, wall keyholes) end up coupled to a specific visual theme (such as sci-fi emblems or Starfleet color names).
2. **Repeated Boolean-Order Boilerplate**: Authors copy-paste 40 lines of delicate CSG wiring—manually aligning a stationary axle post on Part A, a breakaway print sprue on the **Build Plate Datum (\`Z = 0\`)**, a ratchet socket *inside* \`difference()\`, and inward detent nubs *outside* \`difference()\`.
3. **Magic Numbers Instead of Validated Value Objects**: Hardcoding \`8.28\`, \`5.8\`, \`14.05\`, or \`56.4\` in dozens of files invites subtle tolerance drift or thin magnet floor septums (\`< 0.60\` millimeters (\`mm\`)).

Leading open-source ecosystems—**[\`nophead/NopSCADlib\`](https://github.com/nophead/NopSCADlib)**, **[\`BelfrySCAD/BOSL2\`](https://github.com/BelfrySCAD/BOSL2)**, and **[\`ostat/gridfinity_extended_openscad\`](https://github.com/ostat/gridfinity_extended_openscad)**—solve these challenges by applying **Domain-Driven Design (DDD)** principles directly in pure OpenSCAD, preserving 100% compatibility with **OpenSCAD Customizer** and **MakerWorld Parametric Model Maker**.

\`\`\`mermaid
flowchart TB
  L5["Layer 5: Product Aggregates & Print Plates<br/>models/&lt;collection&gt;/*.scad + scripts/new_model.py"] --> L4["Layer 4: Aesthetic Theme Contexts & Legacy Facades<br/>lib/themes/*.scad + startrek_lcars.scad + engineering_decor_lib.scad"]
  L4 --> L3["Layer 3: Bounded-Context Domain Libraries<br/>lib/domains/{shapes_2d, mechanisms, electronics_io, mounting_ergonomics}.scad"]
  L3 --> L2["Layer 2: FDM Physics, 5-Mode Structural Cores & Vitamin Value Objects<br/>lib/fdm_std.scad + lib/domains/vitamins_specs.scad"]
  L2 --> L1["Layer 1: Geometry, Attachment & Struct Kernel<br/>lib/BOSL2/std.scad + structs.scad"]
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Mapping Core DDD Tactical Patterns to OpenSCAD</strong></summary>

| DDD Pattern | Parametric OpenSCAD Realization in \`sks/3d-prints\` | Concrete Modules & Functions |
| :--- | :--- | :--- |
| **Ubiquitous Language** | Modules express *mechanical and manufacturing intent* rather than raw \`cylinder()\` / \`cube()\` calls. | \`mnt_keyhole_thru()\`, \`io_cherry_mx_socket()\`, \`mnt_pen_silo_bore()\`, \`io_vaulted_wire_tunnel()\` |
| **Value Objects** | Immutable **BOSL2** key-value structs (\`struct_set\`, \`struct_val\`) + \`assert()\` range validators encoding sourced **Commercial Off-The-Shelf (COTS)** hardware dimensions and septum rules. | \`vit_spec("mag_8x3")\`, \`vit_val("oled_096_ssd1306", "viewport_w")\`, \`vit_min_septum_z("mag_8x3")\`, \`vit_assert_range()\` |
| **Entities & Synchronized \`mount() + mask()\` Contracts** | Reusable components exposing a shared coordinate frame and optional BOSL2 \`attachable()\` anchors (\`TOP\`, \`BOTTOM\`, \`"bearing-seat"\`, \`"snap-tip"\`). | \`io_cherry_mx_cluster_mount()\` + \`io_cherry_mx_cluster_mask()\`, \`io_oled_096_bezel()\` + \`io_oled_096_mask()\`, \`mech_rotary_axle_attachable()\` |
| **Composite Sub-Aggregates** | One-call multi-part widgets that lay out Part A + Part B flat on \`Z = 0\` linked by a breakaway sprue (\`disable_sprues\`-aware) with boolean ordering guaranteed by construction. | \`mech_rotary_click_dial_pair()\`, \`mech_captive_slider_pair()\`, \`io_cherry_mx_keycap_bank_z0()\` |
| **Bounded Contexts & Anti-Corruption Facades** | Theme-neutral engineering (\`lib/domains/std_domains.scad\` + \`CLR_*\` colors) cleanly separated from visual palettes (\`lib/themes/\`), while \`startrek_lcars.scad\` and \`engineering_decor_lib.scad\` re-export legacy \`st_*\` / \`er_*\` aliases with zero breaking changes. | \`include <domains/std_domains.scad>\`, \`include <themes/vice_and_retro_palettes.scad>\` |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Critical Rule: Why BOSL2 &amp; Multi-Color Libraries Must Use <code>include &lt;&gt;</code> (Never <code>use &lt;&gt;</code>)</strong></summary>

In OpenSCAD, \`use <file.scad>\` compiles \`file.scad\` in an isolated lexical scope that hides top-level constants and prevents dynamic special variables (\`$parent_geom\`, \`$parent_size\`, \`$tag\`) and module-router variables (\`render_color\`, \`disable_sprues\`) from propagating cleanly across attachment boundaries:

- Calling \`attach(TOP, BOTTOM)\` on a module imported via \`use <>\` silently drops \`$parent_geom\` and places the child at \`[0, 0, 0]\`!
- Calling \`fdm_color(CLR_ACCENT_GOLD)\` across a \`use <>\` boundary ignores CLI \`-D render_color=...\` overrides during single-color \`.3MF\` layer export!

Therefore, \`lint_scad_source\` (\`make lint\`) enforces \`include <domains/std_domains.scad>\` (and \`include <themes/...>\`) and automatically flags any accidental \`use <>\` on BOSL2 or domain libraries.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Hybrid Component API: <code>Z = 0</code> Drop-In Aggregates + BOSL2 <code>attachable()</code></strong></summary>

Different parts of a 3D-printable gadget benefit from two complementary spatial styles:

1. **\`Z = 0\` Print-Plate Sub-Aggregates (Fast Multi-Part Layout)**:
   When placing a rotary dial, captive slider, or printable Cherry MX keycaps side-by-side on the heated bed, a single composite widget call handles both parts and the breakaway sprue:

   \`\`\`openscad
   include <domains/std_domains.scad>

   mech_rotary_click_dial_pair(
       dial_pos     = [0.0, 0.0],
       rotor_pos    = [64.0, 0.0],
       sprue_p1     = [38.0, 0.0],
       base_z       = vit_min_septum_z("mag_8x3"),
       wheel_r      = 14.0,
       body_color   = CLR_HULL_DARK,
       accent_color = CLR_ACCENT_GOLD
   );
   \`\`\`

2. **BOSL2 \`attachable()\` Hardware Modules (Sloped & Multi-Face Consoles)**:
   When mounting an OLED bezel, MagSafe puck recess, USB-C cutout, or Cherry MX socket onto a tilted surface, BOSL2 \`attach()\` aligns normals automatically without manual trigonometry:

   \`\`\`openscad
   cuboid([40, 28, 4], anchor = BOTTOM)
       attach(TOP, BOTTOM, overlap = 0.2)
           io_oled_096_bezel(wall = 2.2, h = 1.6);
   \`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. One-Command CLI Model &amp; Section Scaffolding (<code>make new-model</code>)</strong></summary>

Instead of copying boilerplate headers, Customizer annotations, and structural core wrappers by hand, scaffold a lint-clean, DFM-ready model or collection directly from the terminal:

\`\`\`bash
# Scaffold a rotary click-dial gadget with radial_web lightweighting:
make new-model \\
  SECTION=engineering_command_bay \\
  ID=ecb13_desk_telemetry_dial \\
  TITLE="ECB13: Desk Telemetry Rotary Dial" \\
  ARCHETYPE=rotary_dial \\
  THEME=startrek

# Validate 2-manifold geometry, septum thickness, and virtual sprue-snip separation:
python3 scripts/validate_scad.py models/engineering_command_bay/ecb13_desk_telemetry_dial.scad --discover-modes
\`\`\`

Supported \`ARCHETYPE\` presets (\`tray\`, \`rotary_dial\`, \`slider\`, \`cherry_mx_pad\`, \`wall_plaque\`) automatically select the optimal Gibson–Ashby \`core_pattern\` (\`honeycomb\`, \`radial_web\`, \`ortho_rib\`, \`diamond_truss\`, or \`isogrid\`) and wire \`vit_min_septum_z()\` hardware keep-outs out of the box.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Domain Modules &amp; Functions Reference</strong></summary>

| Symbol | Bounded Context File | Purpose |
| :--- | :--- | :--- |
| \`vit_spec\` / \`vit_val\` / \`vit_assert_range\` | \`lib/domains/vitamins_specs.scad\` | Immutable BOSL2 struct Value Objects & range assertions for 28 sourced COTS vitamins |
| \`vit_min_septum_z\` | \`lib/domains/vitamins_specs.scad\` | Returns minimum safe cavity floor height (\`5.80 mm\` over \`8×3 mm\` magnets; \`4.60 mm\` over \`6×2 mm\`) |
| \`dom_rounded_rect_2d\` / \`dom_pill_2d\` | \`lib/domains/shapes_2d.scad\` | Theme-neutral clamping-safe 2D BOSL2 rounded rectangles, pills, and chamfered profiles |
| \`mech_rotary_click_dial_pair\` | \`lib/domains/mechanisms.scad\` | One-call stationary axle + ratchet mount, \`Z = 0\` knurled click wheel, and breakaway sprue |
| \`mech_captive_slider_pair\` | \`lib/domains/mechanisms.scad\` | One-call 45° overhanging dovetail rails, beveled flexure-relieved shutter, and breakaway sprue |
| \`io_cherry_mx_cluster_mount\` / \`_mask\` | \`lib/domains/electronics_io.scad\` | Synchronized 360°-supported Cherry MX post block + switch latch sockets + 45°-vaulted wire tunnels |
| \`io_cherry_mx_keycap_bank_z0\` | \`lib/domains/electronics_io.scad\` | Printable \`Z = 0\` Cherry MX keycap array (\`d = 5.5 mm\` stem boss + \`+\` chamfer) with sprues |
| \`mnt_keyhole_thru\` / \`mnt_mag_pocket_bottom\` | \`lib/domains/mounting_ergonomics.scad\` | Zero-degenerate-triangle straight-bridged T-slot wall keyhole & septum-guarded magnet pocket |

</details>`,
  },
  {
    slug: "12-learning-from-web-frameworks-design-tokens-headless-cad-and-app-shells",
    number: 12,
    track_id: "mechanisms",
    level: "Intermediate → Advanced",
    reading_minutes: 15,
    title: "Learning from Web Frameworks in OpenSCAD: Design Tokens, Context Providers, Headless Primitives & CAD App Shells",
    subtitle:
      "Evaluating 5 code-CAD paradigms (pros & cons) and translating W3C Design Tokens, React Context Providers ($dom_theme), Radix/Shadcn Headless vs. Styled tiers, and Next.js/Vue App-Shell slots into pure OpenSCAD.",
    doc_path: "docs/blogs/12-learning-from-web-frameworks-design-tokens-headless-cad-and-app-shells.md",
    example_models: [
      "ecb01_lcars_desktop_control_deck",
      "gt01_binoculars_eyeglass_pen_dock",
      "rf01_pocket_brick_handheld_fidget_pad",
    ],
    glossary_ids: [
      "fdm",
      "build_plate_z0",
      "magnet_floor_septum",
      "connected_shell",
    ],
    markdown: `# Learning from Web Frameworks in OpenSCAD: Design Tokens, Context Providers, Headless Primitives & CAD App Shells

- **Track**: Track 3 — Compliant Mechanisms, Multi-Color **3D Manufacturing Format (\`.3MF\`)** & Optical **Computer-Aided Design (CAD)**
- **Difficulty**: Intermediate → Advanced (Design Systems Architecture, **Domain-Driven Design (DDD)** & Software Engineering for Physical Hardware)
- **Reading Pace**: ~15 minutes
- **Real-World Catalog & Library Examples**: [\`design_tokens.scad\`](../../lib/domains/design_tokens.scad), [\`layouts_shells.scad\`](../../lib/domains/layouts_shells.scad), [\`mechanisms.scad\`](../../lib/domains/mechanisms.scad), [\`ecb01_lcars_desktop_control_deck\`](../../models/engineering_command_bay/ecb01_lcars_desktop_control_deck.scad), [\`gt01_binoculars_eyeglass_pen_dock\`](../../models/gta6_equipment/gt01_binoculars_eyeglass_pen_dock.scad), [\`rf01_pocket_brick_handheld_fidget_pad\`](../../models/retro_90s_2000s_fidgets/rf01_pocket_brick_handheld_fidget_pad.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why Parametric CAD Hits the Same Scaling Wall as Early Web Development</strong></summary>

When an **OpenSCAD (\`.scad\`)** repository grows past \`150+\` multi-color, mechanically functional models, it runs into the exact same maintainability crisis that frontend engineering faced in the raw **Cascading Style Sheets (CSS)** and **jQuery** era:

1. **Hardcoded Magic Hex Codes & Prop-Drilling**: Passing \`body_color\`, \`accent_color\`, \`ring_color\`, \`sprue_color\`, and \`diffuser_color\` down five nested module layers mirrors pre-token React prop-drilling.
2. **Entangled Styling & Physics**: Mixing visual sci-fi motifs (\`ST_BORG_GREEN\`, Starfleet emblems) inside mechanical click-pawl or keyhole modules mirrors coupling business state machines to hardcoded CSS class names.
3. **Manual Coordinate Bookkeeping Across Disconnected Blocks**: Subtracting magnet pockets at \`[±28, 0]\` in one block while manually typing \`keepouts = [[-28, 0, 6.2], [28, 0, 6.2]]\` in a distant \`fdm_structural_core_cutter()\` call mirrors manually syncing pixel offsets between two absolute-positioned **Document Object Model (DOM)** divs.
4. **Copy-Pasted Root Boilerplate**: Rewriting the outer \`difference()\`, \`Z = 0\` floor thickness math, wall assertions, and breakaway print-sprue loops in every file mirrors building pages without a shared \`<AppShell>\` or layout router.

Modern web frameworks and design systems (**React**, **Vue**, **Next.js**, **World Wide Web Consortium (W3C) Design Tokens**, **Tailwind CSS**, **Radix Headless UI**, **Shadcn UI**, **TypeScript / Zod**, **ESLint**, and **Storybook**) spent fifteen years codifying solutions to these exact problems. Below is our engineering reasoning on **which web-framework patterns translate cleanly to OpenSCAD, which ones fail due to Constructive Solid Geometry (CSG) constraints, and the pros and cons of every approach**.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Evaluating Five Architectural Approaches: Pros, Cons &amp; Trade-Offs</strong></summary>

Before codifying our architecture in \`lib/domains/\`, we evaluated five candidate paradigms used across the code-CAD and web ecosystems:

| Approach | Core Idea | Pros | Cons & Failure Modes | Verdict |
| :--- | :--- | :--- | :--- | :--- |
| **1. Flat Self-Contained \`.scad\` Scripts** *(Inline CSS / jQuery Era)* | Every \`.scad\` file defines its own local helper modules, magic numbers, and \`translate()\` math. | Zero cross-file coupling; trivial to upload as a single standalone file. | Fixing a mechanical bug (e.g., stiffening a click pawl or widening a Cherry MX stem boss from \`6.2 mm\` to \`5.5 mm\`) requires editing 80+ files; high regression rate on magnet septums and keyhole lips. | **Reject** for multi-model repos |
| **2. Host-Language AST Transpilers** *(\`SolidPython2\`, \`scad-js\`, TypeScript wrappers)* | Write models in Python or TypeScript classes/packages that emit \`.scad\` or \`.stl\` files. | Native OOP namespaces, \`pytest\` / \`vitest\`, IDE autocomplete, real type-checkers, and full imperative loops. | **Breaks OpenSCAD Customizer & MakerWorld Parametric Model Maker**: emitted \`.scad\` unrolls loops and bakes variables into literal floats; two-step transpile loop obscures CGAL/Manifold stack traces. | **Reject** for \`.scad\` geometry; **Keep Python strictly for external CI/DFM verification** |
| **3. Monolithic "God Modules"** *(Legacy OOP Mega-Components)* | One giant \`master_enclosure(has_oled=true, has_mx=true, mx_rows=2, has_dial=true, ...)\` module with 45 flags. | Fast when a new model fits the exact pre-baked template. | Combinatorial explosion of boolean flags; impossible to sculpt custom silhouettes (e.g., binocular barrels or retro game pads) without forking the mega-module. | **Reject** in favor of composition |
| **4. Bottom-Up DOM Auto-Reflow Engine** *(Browser Flexbox / Auto-Sizing)* | Parent container automatically queries \`bbox(children())\` to shrink-wrap arbitrary 3D child CSG trees. | Effortless bottom-up sizing in HTML/CSS (\`width: fit-content\`). | **Violates OpenSCAD CSG Evaluation Semantics**: in OpenSCAD, \`children()\` is an opaque geometry node, not an inspectable vertex array—functions cannot read \`bbox(children())\` at compile time unless *every* module is rewritten as raw **Vertices-and-Faces (\`VNF\`)** arrays (sacrificing Manifold boolean speed and readability). | **Reject** bottom-up reflow; **Adopt Top-Down Container Queries (\`$shell_*\`) + Vitamin Specs (\`vit_val\`)** |
| **5. Hybrid DDD + Web-Framework Design System in Pure OpenSCAD** *(Tokens + \`$dom_theme\` Context + Headless/Styled + App Shells)* | Layer pure OpenSCAD into W3C Design Tokens, \`$\`-scoped Context Providers, Headless cutters vs. Styled composite widgets, and slotted App Shells. | **100% native OpenSCAD & MakerWorld Customizer support**; zero color prop-drilling via \`$dom_theme\`; co-located hardware & lattice keepouts; full freedom to mix 1-call composite widgets with custom sculpted hulls. | Requires \`include <...>\` (never \`use <...>\`) so \`$dom_theme\`, \`$parent_geom\`, and \`render_color\` cross boundaries; positional slots (\`children(0)\`, \`children(1)\`) must stay \`<= 2\` slots to remain intuitive. | **Adopted Architecture** |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. How Web-Framework Primitives Map Directly to OpenSCAD</strong></summary>

\`\`\`mermaid
flowchart LR
  subgraph Web["Modern Web Framework Stack"]
    W1["W3C Design Tokens & Tailwind<br/>--surface, --accent-primary, --radius"]
    W2["React ThemeContext.Provider<br/>useContext(ThemeContext)"]
    W3["Radix Headless UI vs. Shadcn UI<br/>Behavior Primitives vs. Styled Widgets"]
    W4["Next.js / Vue App Shell & Slots<br/>&lt;AppShell&gt; + @container queries"]
    W5["Zod + ESLint + CLI + Storybook<br/>Schema Validation & Component Explorer"]
  end

  subgraph CAD["OpenSCAD DDD Design System (lib/domains/)"]
    C1["dom_theme() Semantic Structs<br/>CLR_* -> surface, accent_primary, corner_r"]
    C2["with_theme('vice') & $dom_theme<br/>dom_token() & dom_theme_color()"]
    C3["Headless *_socket / *_mask Cutters<br/>vs. Composite *_pair / *_mount Widgets"]
    C4["dom_enclosure_tray_shell() & dom_grid_layout()<br/>children(0..1) + $shell_* + Auto-Keepouts"]
    C5["dom_props_schema() + make lint<br/>make new-model + 🧩 CAD Components Tab"]
  end

  W1 ==> C1
  W2 ==> C2
  W3 ==> C3
  W4 ==> C4
  W5 ==> C5
\`\`\`

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>A. Design Tokens &amp; React <code>Context.Provider</code> (<code>design_tokens.scad</code>)</strong></summary>

In OpenSCAD, normal variables (\`x = 5\`) are lexically scoped, **but \`$\`-prefixed special variables (\`$fn\`, \`$slop\`, \`$dom_theme\`) are dynamically scoped down the runtime call tree**—which is the exact execution model of **React's \`<Context.Provider>\`**!

In [\`lib/domains/design_tokens.scad\`](../../lib/domains/design_tokens.scad):

1. **Primitive Tokens (\`CLR_*\`)** define calibrated filament hex values in \`lib/fdm_std.scad\`.
2. **Semantic Theme Structs (\`dom_theme("vice" | "retro" | "startrek" | "scifi" | "neutral")\`)** map semantic roles (\`"surface"\`, \`"surface_alt"\`, \`"accent_primary"\`, \`"accent_secondary"\`, \`"highlight"\`, \`"danger"\`, \`"diffuser"\`, \`"corner_r"\`, \`"chamfer"\`, \`"inlay_h"\`) using BOSL2 structs.
3. **Context Provider (\`with_theme()\`) & Consumer (\`dom_theme_color()\`)** inject tokens into every nested child component without prop-drilling:

\`\`\`openscad
include <domains/std_domains.scad>

// Switching "vice" -> "retro" re-skins the shell, accent rim, rotary ratchet, and keycaps in 1 line:
with_theme("vice", overrides = ["corner_r", 9.0]) {
    mech_rotary_click_dial_pair(
        dial_pos  = [0, 0],
        rotor_pos = [64, 0],
        sprue_p1  = [38, 0],
        base_z    = vit_min_septum_z("mag_8x3")
    );
}
\`\`\`

- **Pros**: Eliminates 5–7 color parameters per module; supports scoped subtree overrides (\`overrides = ["corner_r", 9.0]\`) and per-widget prop overrides (\`accent_color = CLR_SIGNAL_RED\`); static color discovery (\`discover_scad_colors()\` in \`scripts/scad_lib/scad_parser.py\`) automatically resolves \`with_theme()\` + \`dom_theme_color()\` into distinct \`.3MF\` **Automatic Material System (AMS)** filament plates.
- **Cons & Mitigation**: Dynamic \`$dom_theme\` state can be silently dropped if a file imports a domain module via \`use <...>\` instead of \`include <...>\`. We mitigate this completely with a static linter rule in \`make lint\` that rejects \`use <...>\` on dynamic-scope libraries and validates theme/role names at lint time.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>B. Headless Primitives vs. Styled Composite Components (Radix vs. Shadcn)</strong></summary>

Web component libraries learned the hard way that bundling *behavior* and *visual chrome* into one inseparable widget forces authors to fight the library whenever they want a custom silhouette. We enforce a strict two-tier split across \`lib/domains/\`:

1. **Tier 1 — Headless Physics & Hardware Cutters (\`*_socket\`, \`*_mask\`, \`*_thru\`, \`*_2d\`)**:
   - Encode pure **Design for Additive Manufacturing (DFM)** physics—\`45°\` self-supporting roofs, \`0.34 mm\` split-fork snap barbs, tangential J-loop click pawls (\`mech_click_pawl_2d\`), straight-bridged T-slot keyholes (\`mnt_keyhole_thru\`), and \`d = 5.5 mm\` Cherry MX keycap stems—with **zero opinionated outer housing**.
   - Ideal when sculpting organic or prop-accurate hulls like [\`gt01_binoculars_eyeglass_pen_dock.scad\`](../../models/gta6_equipment/gt01_binoculars_eyeglass_pen_dock.scad).
2. **Tier 2 — Theme-Aware Composite Sub-Aggregates (\`*_pair\`, \`*_mount\`, \`*_bank_z0\`)**:
   - Combine Tier-1 headless primitives with \`$dom_theme\` tokens and \`Z = 0\` breakaway sprues (\`mech_rotary_click_dial_pair\`, \`mech_captive_slider_pair\`, \`io_cherry_mx_cluster_mount\` + \`io_cherry_mx_cluster_mask\`, \`io_cherry_mx_keycap_bank_z0\`).
   - Guarantee invariant boolean ordering by construction (for example, \`mech_rotary_click_dial_rotor\` *always* subtracts \`mech_rotary_ratchet_socket\` inside \`difference()\` and unions \`mech_rotary_ratchet_nubs\` outside \`difference()\`, making erased detent nubs impossible).

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>C. CAD App Shells, Indexed Slots &amp; CSS Container Queries (<code>layouts_shells.scad</code>)</strong></summary>

In Next.js or Vue, an \`<AppShell>\` owns navigation chrome, safe areas, and responsive grid tracks while exposing \`<slot>\` outlets for page content. In [\`lib/domains/layouts_shells.scad\`](../../lib/domains/layouts_shells.scad), \`dom_enclosure_tray_shell()\` brings the same inversion of control to 3D enclosures:

1. **Co-Located Hardware & Structural Keepouts**: When you pass \`magnets = 2, keyholes = true\`, the shell cuts the underside \`8×3 mm\` magnet pockets (\`floor_z = 5.80 mm\` septum guaranteed) and rear T-slot keyholes **and** automatically registers their exact \`(X, Y)\` envelopes inside \`fdm_structural_core_cutter()\`—eliminating keepout desynchronization bugs permanently.
2. **Top-Down Container Queries (\`$shell_*\`)**: Exposes \`$shell_deck_z\`, \`$shell_inner_w\`, \`$shell_inner_d\`, and \`$shell_wall_t\` dynamically to slotted children so interior dividers and standoffs adapt automatically when Customizer sliders change \`shell_w\` or \`shell_d\`.
3. **Indexed Child Slots (\`children(0)\` & \`children(1)\`)**:
   - \`children(0)\`: Positive interior bosses, PCB standoffs, or dividers unioned onto the deck.
   - \`children(1)\`: Negative port cutouts, silo bores, or switch masks subtracted cleanly before the structural lattice pass.
4. **CSS Grid & Print-Plate Flexbox (\`dom_grid_layout\` & \`dom_print_plate_sprue_row\`)**:
   - \`dom_grid_layout(cols, rows, pitch_x, pitch_y)\` centers a grid and exposes \`$grid_col\`, \`$grid_row\`, and \`$grid_idx\`.
   - \`dom_print_plate_sprue_row(...)\` lays out arbitrary \`Z = 0\` child parts in a side-by-side column and auto-generates \`disable_sprues\`-aware necked breakaway sprues.

\`\`\`openscad
include <domains/std_domains.scad>

with_theme("vice") {
    dom_enclosure_tray_shell(w = 104, d = 68, h = 22, magnets = 2, keyholes = true) {
        // Slot 0 (Positive): Interior divider sized via $shell_* container variables
        dom_theme_color("surface")
            up($shell_deck_z - 0.2)
                linear_extrude(height = 10.0)
                    dom_rounded_rect_2d($shell_wall_t, $shell_inner_d + 0.8, 0.8);

        // Slot 1 (Negative): Rear USB-C port + 2-column pen silo grid
        union() {
            translate([0, 34, $shell_deck_z + 4.5])
                io_usbc_port_mask(port_w = 14.0, port_h = 5.5, depth = 12.0);
            dom_grid_layout(cols = 2, rows = 1, pitch_x = 28.0)
                translate([0, -12, $shell_deck_z])
                    fdm_poly_cylinder(h = 20.0, d = 12.8);
        }
    }
}
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>D. Strict Schemas, CLI Generators, Boundary Linters &amp; "Storybook for CAD"</strong></summary>

| Web Tooling Pillar | OpenSCAD Realization in \`sks/3d-prints\` | Why It Matters |
| :--- | :--- | :--- |
| **TypeScript / Zod Strict Props** | \`dom_props_schema(defaults, overrides)\` (\`BOSL2 struct_set(..., grow=false)\`) + \`vit_assert_range()\` | Throws an immediate compile-time \`ASSERTION FAILED\` on misspelled prop keys or out-of-spec real-world dimensions instead of silently ignoring typos. |
| **\`eslint-plugin-react-hooks\`** | \`lint_scad_source()\` (\`make lint\`) | Catches \`use <...>\` on dynamic-scope libraries, invalid \`with_theme()\` / \`dom_theme_color()\` tokens, \`*_ratchet_nubs()\` called before \`*_ratchet_socket()\`, and elevated axles missing \`flange_h = 0\` in \`< 0.15s\`. |
| **\`create-next-app\` / \`shadcn add\`** | \`scripts/new_model.py\` (\`make new-model\` / \`make new-section\`) | Scaffolds lint-clean, DFM-verified \`.scad\` models across 6 archetypes (\`app_shell\`, \`tray\`, \`rotary_dial\`, \`slider\`, \`cherry_mx_pad\`, \`wall_plaque\`). |
| **Storybook UI Explorer** | **\`🧩 CAD Components\`** Tab (\`site/js/domains/components/\` + \`data/components.json\`) | Interactive component browser with \`Z = 0 Drop-In\` vs. \`BOSL2 attach()\` snippet toggles, tolerance badges, and 1-click links to catalog models using each component. |

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Decision Guide: Which Layer Should a New Model Use?</strong></summary>

1. **Standard Organizer, Caddy, Plaque, Macro Pad, or Desk Console**: Start with \`make new-model ... ARCHETYPE=app_shell\` (or \`cherry_mx_pad\` / \`rotary_dial\` / \`slider\` / \`wall_plaque\`), wrap in \`with_theme("<theme>")\`, and compose Tier-2 widgets inside \`dom_enclosure_tray_shell()\`.
2. **Sculpted Prop, Character Relief, or Custom Curved Hull**: Import \`include <domains/std_domains.scad>\`, wrap in \`with_theme("<theme>")\` (or theme palette constants under \`lib/themes/\`), sculpt the custom outer hull, and subtract Tier-1 headless hardware/mechanism masks (\`io_cherry_mx_socket\`, \`mnt_pen_silo_bore\`, \`mnt_mag_pocket_bottom\`, \`mech_rotary_ratchet_socket\`).
3. **Existing Legacy Models (\`st01..st50\`, \`er01..er35\`, etc.)**: Leave untouched until actively refactored—the anti-corruption facades in \`lib/startrek_lcars.scad\` and \`lib/engineering_decor_lib.scad\` guarantee 100% behavioral and geometric stability.

</details>`,
  },
  {
    slug: "13-cutting-filament-waste-by-60-percent-thin-shells-and-arches",
    number: 13,
    track_id: "structural",
    level: "Starter → Intermediate",
    reading_minutes: 8,
    title: "Cutting 3D-Print Filament Waste by 60%: Thin Walls, Open Arches & Localized Floor Thickness",
    subtitle:
      "How we trimmed Perunthachan's Bridge Doll from 137.59 cm³ (170.6 g PLA) down to 54.78 cm³ (67.9 g PLA) using everyday structural rules—with exact metrics, why, what, and how.",
    doc_path: "docs/blogs/13-cutting-filament-waste-by-60-percent-thin-shells-and-arches.md",
    example_models: ["perunthachan_bridge_spitting_doll"],
    glossary_ids: ["arachne", "perimeter_wall_loops", "build_plate_z0", "watertight_manifold"],
    markdown: `# Cutting 3D-Print Filament Waste by 60%: Thin Walls, Open Arches & Localized Floor Thickness

- **Track**: Track 2 — Structural Mechanics & Multi-Mode Lightweighting
- **Difficulty**: Starter → Intermediate (Practical **Computer-Aided Design (\`CAD\`)** & **Fused Deposition Modeling (\`FDM\`)** Cost Engineering)
- **Reading Pace**: ~8 minutes
- **Case Study Model**: [\`perunthachan_bridge_spitting_doll.scad\`](../../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Short Version: What Happened and Why It Matters</strong></summary>

Our first working version of **Perunthachan's Water-Spitting Bridge Doll** passed every mesh check and worked mechanically, but it used **\`137.59\` cubic centimeters (\`cm³\`)** of plastic—about **\`170.6\` grams (\`g\`)** of **Polylactic Acid (\`PLA\`)** filament (at \`1.24 g/cm³\`).

After auditing where the plastic actually went, we rebuilt the walls, floors, bridge deck, and doll interiors. The updated model uses **\`54.78 cm³\` (\`67.9 g\` of \`PLA\`)**:

| Part ID & Name | Before (\`cm³\`) | After (\`cm³\`) | Plastic Saved | Real-World Functional Change |
| :--- | ---: | ---: | ---: | :--- |
| **\`[A]\` Bridge & River Basin** (\`pbsd_bridge_and_basin\`) | \`125.09\` | \`47.85\` | **\`-77.24 cm³\` (\`-61.7%\`)** | Holds *more* water (\`~35\` milliliters (\`mL\`) vs. \`~18 mL\`); water flows under \`3\` open bridge arches |
| **\`[B]\` Perunthachan's Spitting Doll** (\`pbsd_spitting_doll\`) | \`5.68\` | \`3.13\` | **\`-2.55 cm³\` (\`-44.9%\`)** | Full human face/torso + \`3×\` larger internal water shot chamber |
| **\`[C]\` Son's Slapping Doll** (\`pbsd_sons_slapping_doll\`) | \`6.15\` | \`3.17\` | **\`-2.98 cm³\` (\`-48.5%\`)** | Full human head/body + \`5\`-finger hand; blind conical vault replaces solid core |
| **\`[D]\` Bridge Traveler + Sprues** (\`pbsd_traveler_slider\`) | \`0.67\` | \`0.63\` | **\`-0.04 cm³\` (\`-6.0%\`)** | Upgraded from a plain knob to a striding human figurine in a sun hat |
| **Full Print Plate (\`print_plate\`)** | **\`137.59\`** | **\`54.78\`** | **\`-82.81 cm³\` (\`-60.2%\`)** | **\`102.7 g\` less \`PLA\` per print, zero supports, faster print time** |

Notice the biggest lesson in that table: **\`90.9%\` of the plastic (\`125.09 cm³\` out of \`137.59 cm³\`) was sitting in Part \`[A]\`**. Before touching small details, always measure each part separately so you attack the biggest mass first.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Why "Just Lowering Infill to 10%" Doesn't Fix Thick CAD Walls</strong></summary>

A common question is: *"If the slicer fills thick blocks with \`15%\` grid infill anyway, why does a \`20\` millimeter (\`mm\`) thick border waste filament?"*

Think of a **corrugated cardboard shipping box** versus a **thick styrofoam block**:
1. Every time you model a thick solid block in CAD, the slicer has to print **\`4–5\` solid top layers (\`1.0 mm\`)**, **\`4\` solid bottom layers (\`0.8 mm\`)**, **\`2–3\` inner wall loops**, **\`2–3\` outer wall loops**, and **\`15%\` internal zig-zag infill** across the entire wide footprint.
2. Worse, zig-zag infill adds almost zero waterproofing—if water gets past one pin-hole in the inner wall, it seeps into the hollow infill grid and stays trapped forever.
3. When you instead model a **\`1.85 mm\` thin wall** in CAD for a \`0.40 mm\` nozzle, **Bambu Studio's Arachne wall generator** prints **\`4\` continuous, tightly fused perimeter loops side-by-side with \`0%\` infill gap**. Four solid plastic rings pressed together are completely waterproof, print without infill vibration, and use a fraction of the plastic.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Five Concrete Techniques That Removed <code>102.7 g</code> of Plastic</strong></summary>

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Technique 1: Shell the Container Instead of Carving a Small Hole in a Big Brick</strong></summary>

- **Real-world example**: A **kitchen Tupperware tub** holds soup with a \`1.8 mm\` wall. Nobody carves a soup bowl out of a solid cutting board and leaves \`25 mm\` thick borders on the left and right.
- **What was wrong**: Version 1 started with a \`136 × 58 × 14 mm\` solid block and subtracted an \`84 × 38 mm\` water pocket—leaving **\`26 mm\` wide solid plastic blocks** on both ends of the river.
- **Why it wasted filament**: Those side blocks carried zero load and stole space from the water reservoir.
- **How to do it in OpenSCAD**: Compute wall thickness from span using \`fdm_shape_wall_t("rect", bridge_span, "structural")\` (\`~1.85 mm\`), and extrude only the *ring* between outer and inner rounded rectangles (\`dom_rounded_rect_2d\`):

\`\`\`openscad
basin_wall_t = fdm_shape_wall_t("rect", bridge_span, "structural"); // 1.85 mm (4-5 Arachne loops)
inner_w = bridge_span - 2.0 * basin_wall_t;
inner_d = basin_depth - 2.0 * basin_wall_t;

up(floor_z - 0.2)
    linear_extrude(height = rim_top_z - floor_z + 0.2)
        difference() {
            dom_rounded_rect_2d(bridge_span, basin_depth, 9.0);
            dom_rounded_rect_2d(inner_w, inner_d, max(2.0, 9.0 - basin_wall_t));
        }
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 2: Make Round Cylinders Thinner Than Flat Walls (<code>1.60 mm</code> vs. <code>1.85 mm</code>)</strong></summary>

- **Real-world example**: Try squeezing an **empty aluminum soda can** radially, then try bending a **flat aluminum strip** of the same thickness. A flat wall resists side force by bending (stiffness scales with thickness cubed, $t^3$). A closed cylinder resists pressure by hoop tension around the ring (stiffness scales linearly with thickness, $t^1$) and has no \`90°\` corners that curl.
- **What changed**: The submerged water-pump cylinder (\`Ø16.4 mm\` bore), the left corner pen holder (\`Ø13.5 mm\` bore), and the right corner \`1/4"\` hex-bit pillar (\`6.60 mm\` across-flats) slimmed from \`3.2–5.6 mm\` walls down to **\`1.60 mm\`** (\`fdm_shape_wall_t("cyl", 24.0, "structural")\`).
- **How to check**: \`1.60 mm / 0.40 mm nozzle = 4 continuous circular loops\`—plenty strong for thumb-plunger water pressure and daily pen drops.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 3: Cut <code>45°</code> Pointed Arches Under Raised Bridges and Decks</strong></summary>

- **Real-world example**: **Roman stone aqueducts** and **Kerala arch bridges** span rivers on open arches instead of pouring a solid wall of stone across the water.
- **What was wrong**: The Uliyannoor bridge walkway (\`78 × 15.6 mm\`, deck at \`z = 15.4 mm\`) was extruded as a solid \`11.6 mm\` tall rectangular bar straight down to the riverbed—blocking water from flowing between the front and back of the basin and eating \`~14 cm³\` of plastic.
- **Why \`45°\` pointed arches work without supports**: An FDM printer can step inward by up to \`0.20 mm\` per \`0.20 mm\` layer (\`45°\` slope) in mid-air with zero support scaffolding. Meeting at a pointed peak (\`0.0 mm\` flat ceiling width) eliminates mid-air bridging sag completely.
- **How to do it in OpenSCAD**: Subtract \`3\` pointed \`45°\` arch polygons through the bridge span, leaving a \`2.0 mm\` (\`10\`-layer) solid walkway deck on top:

\`\`\`text
  SIDE VIEW OF BRIDGE DECK (z = 3.8 .. 15.4 mm):
  ┌───────────────────────────────────────────────────────────┐ ◄── 2.0 mm bridge deck
  │        ╱╲                  ╱╲                  ╱╲         │
  │       ╱45°╲               ╱45°╲               ╱45°╲       │ ◄── 0.0 mm² steep overhang!
  │______╱     ╲_____________╱     ╲_____________╱     ╲______│ ◄── z = 3.8 mm riverbed
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 4: Put Thick Magnet Floors <em>Only</em> Above the Magnets (<code>5.8 mm</code> Local vs. <code>3.8 mm</code> Global)</strong></summary>

- **Real-world example**: Builders pour **thick concrete footings** directly under steel columns, while keeping the rest of the garage floor a thin \`10 cm\` slab.
- **Why magnets force thick floors if you aren't careful**: Our standard \`8 × 3 mm\` underside magnet pocket (\`mnt_mag_pocket_bottom\`) is \`3.2 mm\` deep plus a \`45°\` self-supporting cone on top, putting its pointed roof at **\`z = 5.08 mm\`**. To keep at least \`4\` solid layers (\`0.72 mm\` septum) between the magnet pocket and any hole above it, the floor above a magnet must sit at **\`z >= 5.80 mm\`**.
- **What was wrong**: Version 1 made the *entire* \`128 × 54 mm\` riverbed \`6.2 mm\` thick just to clear two \`8 mm\` magnets.
- **How we fixed it**:
  1. Moved the \`2× 8 × 3 mm\` magnets directly underneath the two tall rear corner pillars (\`pen_pos\` and \`bit_pos\`), where the pen and hex-bit holes start at \`mag_floor_z = 5.8 mm\`.
  2. Dropped the rest of the \`128 × 54 mm\` riverbed floor to **\`floor_z = 3.8 mm\`**, and carved **\`2.45 mm\` deep \`51°\`-vaulted honeycomb cells** (\`fdm_structural_core_cutter\`) into the underside—leaving \`3.80 - 2.45 = 1.35 mm\` (\`~7\` solid layers) of waterproof riverbed skin!

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Technique 5: Hollow Out Figurines and Pedestals from Below with <code>51°</code> Cones</strong></summary>

- **Real-world example**: **Chocolate Easter bunnies** and **cast-bronze bells** look substantial from the outside, yet they are thin shells inside.
- **Critical FDM rule (\`shells == 1\`)**: Never put a sealed hollow bubble *inside* a 3D print—our validator (\`validate_scad.py\`) flags trapped internal cavities (\`shells > 1\`), and slicers still waste top/bottom skin around them. Instead, **connect every hollow vault to an existing bottom bore or nozzle opening** and cap its top with a **\`>= 48°–51°\` cone** so it prints with zero supports:
  1. **Son's Turret Island (\`[A]\`)**: Carved a \`r = 5.6 mm\` cylinder + \`51°\` cone open at the \`Z = 0\` build plate inside the \`r = 8.4 mm\` pedestal column.
  2. **Perunthachan's Plunger Doll (\`[B]\`)**: Widened the bottom-open water cylinder to \`d = piston_d - 3.8\` (\`1.9 mm\` skirt wall), tapering smoothly through a \`Ø4.0 mm\` neck riser to a pointed cone at \`z = 28.4 mm\`. Result: **\`44.9%\` less plastic** *and* \`3×\` more water stored per squirt.
  3. **Son's Slapping Doll (\`[C]\`)**: Capped the \`z = 0..8.0 mm\` underside axle bore with a \`51°\` cone reaching \`z = 15.1 mm\` inside his chest, and supported his outstretched \`5\`-finger slapping hand on a **\`1.8 mm\` thin \`43°\`-swept cloth sash arch** with a pointed window instead of a solid block (\`-48.5%\` plastic).

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Two Subtle Geometry Traps (Read Before Slimming Your Next Model)</strong></summary>

When you push walls and floors down to \`1.6–1.9 mm\`, two geometric bugs show up fast. Our automated CI scripts caught both:

1. **Trap 1 — Cutting Too Close to Ratchet Spring-Relief Slits (\`min_septum >= 0.60 mm\`)**:
   - \`mech_rotary_ratchet_socket(r_pitch = 6.8, tooth_h = 0.85, h_ratchet = 2.8)\` cuts \`3\` curved spring slits at radius \`9.37 mm\` (outer edge \`10.02 mm\`) whose roof reaches **\`z = 3.60 mm\`**.
   - When we first slimmed Part \`[C]\`'s lower collar height to \`3.80 mm\`, only **\`0.20 mm\` (\`1\` single \`0.20 mm\` layer!)** remained over those slits, which tears open when snapping the doll onto the axle.
   - **Rule**: Keep any outer skirt covering \`r <= r_pitch + tooth_h*0.55 + 2.8\` at least **\`h_ratchet + 1.7 mm\` tall** (\`4.5–4.6 mm\` for \`h_ratchet = 2.8 mm\`), giving **\`0.90–1.00 mm\` (\`5\` layers)** of solid roof.
2. **Trap 2 — Coplanar Cutters Creating Open Mesh Edges (\`open_edge_count > 0\`)**:
   - When cutting horizontal bridge arches starting right on top of \`floor_z = 3.80 mm\`, if the arch polygon bottom sits at exact \`z = 3.80 mm\` while the bridge block overlaps down to \`z = 3.60 mm\`, OpenSCAD leaves paper-thin coplanar faces with \`24\` open edges.
   - **Rule**: Always extend negative polygon bases by **\`-eps\` (\`-0.02 mm\`, e.g., \`floor_z - eps\`)** past the surface they cut.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Repeatable 5-Step Wastage Audit for Humans &amp; AI Agents</strong></summary>

Whenever a model looks chunky or uses more filament than expected, run this exact loop:

1. **Measure every part separately first** (don't guess from the whole-plate total):
   - Use \`openscad-measure(mode="parts", parts=[...])\` to get exact \`volume\` (\`mm³\`) per sub-module.
2. **Check outer walls against nozzle physics**:
   - Flat container walls: \`fdm_shape_wall_t("rect", span_mm, "structural")\` (\`1.60–1.90 mm\` = \`4\` Arachne loops).
   - Round cylinders & silos: \`fdm_shape_wall_t("cyl", d_mm, "structural")\` (\`1.20–1.60 mm\` = \`3–4\` loops).
3. **Check floor thickness & localize hardware keepouts**:
   - Keep \`5.8 mm\` thickness *only* under \`8 × 3 mm\` magnet bores (\`vit_min_septum_z("mag_8x3")\`); drop non-magnet floors to \`3.6–4.4 mm\` with \`fdm_structural_core_cutter\` vaults underneath.
4. **Replace solid risers and blocks with \`45°–51°\` arches or bottom-open cones**:
   - Verify \`Δr / Δz <= 0.93\` on every outward flare so \`steep_overhang_mm2\` stays \`0.0 mm²\`.
5. **Run the automated verification suite before finishing**:
   \`\`\`bash
   python3 scripts/validate_scad.py --discover-modes models/<section>/<model>.scad
   python3 scripts/audit_gadget_usability.py models/<section>/<model>.scad
   python3 scripts/audit_and_fix_mechanisms.py models/<section>/<model>.scad
   make lint
   \`\`\`

> **See the Thin-Walled Mechanism in Action**: Open [Guide 14: How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll](./14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.html) to try the live **Three.js 3D + Hydraulic X-Ray Contraption Simulator** and inspect the \`1.85 mm\` basin walls, \`3\` open \`45°\` arches, and \`83×\` mouth-nozzle squeeze in motion.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Agent Quick-Reference &amp; Design Invariants</strong></summary>

\`\`\`yaml
agent_rules:
  flat_watertight_wall_mm: [1.80, 1.95]      # fdm_shape_wall_t("rect", span, "structural") -> 4 Arachne loops
  cylindrical_hoop_wall_mm: [1.45, 1.65]     # fdm_shape_wall_t("cyl", d, "structural") -> hoop tension
  global_floor_slab_mm: [3.40, 3.80]         # paired with 2.2-2.5 mm fdm_structural_core_cutter (>=1.2 mm top skin)
  local_mag_8x3_boss_mm: 5.80                # vit_min_septum_z("mag_8x3") strictly over magnet XY centers
  open_arch_max_overhang_deg: 45.0           # pointed/catenary arch -> 0.0 mm^2 steep overhang
  hollow_figurine_cone_deg: 51.3             # h_cone >= 1.25 * r_cav, open to Z=0 or socket -> shells == 1
  ratchet_slit_skirt_min_h_expr: "h_ratchet + 1.7" # keeps >= 0.85 mm solid roof over z = h_ratchet + 0.85 slits
  verified_case_study:
    model: "models/kinetic_sign/perunthachan_bridge_spitting_doll.scad"
    volume_before_cm3: 137.59
    volume_after_cm3: 54.78
    reduction_pct: 60.2
\`\`\`

</details>`,
  },
  {
    slug: "14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll",
    number: 14,
    track_id: "starter",
    level: "🧪 Experimental Prototype Lab",
    reading_minutes: 11,
    title: "[Experimental] How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll",
    subtitle:
      "Work-in-progress bench prototype: interactive 3D [A→E→B→F→C→D] setup & cam-escapement X-ray simulator, coupled fluid/structural/double-pendulum physics verification math, and Kerala Thachu Shastra pawa-baluster provenance.",
    doc_path: "docs/blogs/14-printing-and-setting-up-perunthachans-water-spitting-bridge-doll.md",
    example_models: ["perunthachan_bridge_spitting_doll"],
    glossary_ids: ["fdm", "arachne", "threemf_format", "build_plate_z0"],
    markdown: `# 🧪 [Experimental] How to 3D Print, Assemble & Set Up Perunthachan's Water-Spitting Bridge Doll

> **⚠️ Experimental Prototype Notice (Pre-Sensor Cam-Escapement & Deep-Tank Iteration):**
> This model and guide document an **active, experimental hydro-mechanical prototype**. All \`6\` labeled parts (\`[A]\`–\`[F]\`) print flat on \`Z = 0\` (\`71.85 cm³\`, \`~89 g PLA\`, zero supports) and pass \`15/15\` assembled 3D part-pair interference checks plus our \`5\`-law coupled multi-physics ODE solver (\`117–147 kPa\` chamber pressure, Weber number $\\mathrm{We}_D = 1,485\\text{–}1,876 \\gg \\mathrm{We}_{\\text{crit}} = 3.06$, and \`~1.96–2.22 m/s\` centrifugal whip-slap speed). Because \`3D\`-printed \`PLA\` layer seams and water-film friction vary across printers, treat live wet water-spitting performance as **experimental** while bench testing continues!

- **Status**: \`🧪 Experimental Bench Prototype\` (Pre-Sensor Under-Bridge Cam-Cliff Escapement \`[E]\`, Deepened \`64 × 22 mm\` River Tank \`[A]\`, Triple-Labyrinth \`Ø12.4 mm\` Blind Barrel \`[B]\` & Centrifugal Whip-Slap Arm \`[F]\`)
- **Track**: Track 1 — Experimental Prototype Lab & Hands-On Builds
- **Difficulty**: Beginner-Friendly Print (Zero Supports, Zero Glue, \`60\`-Second Labeled \`[A → E → B → F → C → D]\` Assembly)
- **Print Time & Material**: \`~2 hr 05 min\` · \`~89\` grams (\`g\`) of **Polylactic Acid (\`PLA\`)** or **Polyethylene Terephthalate Glycol (\`PETG\`)** (\`71.85\` cubic centimeters (\`cm³\`))
- **Model File**: [\`perunthachan_bridge_spitting_doll.scad\`](../../models/kinetic_sign/perunthachan_bridge_spitting_doll.scad)

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The Folklore, Cultural Provenance &amp; Thachu Shastra Architecture</strong></summary>

In Kottarathil Sankunni's classic Malayalam folklore compendium *Aithihyamala* (*Garland of Legends*), the master carpenter (*Perunthachan*) of **Uliyannoor** built a timber bridge across the Periyar river with an underwater wooden automaton (*paava*). Before electronics or sensors existed, stepping onto the middle plank of the bridge released a hidden wooden linkage: Perunthachan's doll rose from the river and spat a stream of water toward the traveler. His prodigy son quietly inspected the under-bridge lever mechanism and added a second counter-doll on the bank—so the instant Perunthachan's doll spat water, the son's doll swung its arm across and **slapped Perunthachan's doll across the cheek**.

### Sourced Cultural & Architectural Details in the 3D Model

1. ***Aithihyamala* Uliyannoor Bridge Legend & Pre-Sensor Stepping-Plank Trigger**:
   - Historically, traditional Kerala temple and bridge automata (*yantrapaava*) were actuated by the weight or horizontal stride of a traveler depressing a balanced timber trick-plank or cam lever underneath the deck. In our model, sliding **Traveler \`[D]\`** from the left riverbank (\`X = -30 mm\`) toward mid-span (\`X = 0 mm\`) rides up an **\`11°\` under-bridge cam ramp** on **Rocker \`[E]\`**, lifting **Perunthachan \`[B]\`** (\`+4.65 mm\`) to prime river water while cocking **Son \`[C]\`** (\`58° → 18°\`). At **\`X = 0.0 mm\` (exact mid-span)**, \`[D]\`'s front stepping pad clears a **\`90°\` vertical cliff** into \`[D]\`'s rear leg arch—releasing \`[E]\` in \`~10–15 ms\` without ever touching either doll by hand!
2. **Modern Kerala *Achari* Wooden Recreations (K.C. Velayudhan Tradition)**:
   - Contemporary Kerala master carpenters (*Acharis*), notably **K.C. Velayudhan** of Thrissur, have recreated Perunthachan's water-spitting and cheek-slapping dolls in jackfruit wood (*plavu*) using coupled under-deck rocker levers, counterweights, and articulating shoulder joints. Our **Under-Bridge Cam Rocker \`[E]\`** and **Free-Pivoting Centrifugal Whip-Slap Forearm \`[F]\`** translate that traditional lever-and-hinge carpentry directly into a support-free \`Z = 0\` \`FDM\` print plate.
3. ***Thachu Shastra* Lathe-Turned *Pawa* (*Charupadi*) Balusters & Nail-Free Mortise-Peg Joinery**:
   - Following Kerala's classical timber architectural treatise *Thachu Shastra*, the \`3\`-arch Uliyannoor bridge parapet (\`pbsd_kerala_pawa_baluster()\`) features **\`6\` symmetrical lathe-turned *pawa* (*charupadi*) balusters** with traditional bulbous *kalasham*-and-*kumbham* profiles sculpted in teak/jackfruit style (all slopes \`<= 44°\` from vertical for \`100%\` support-free printing) plus \`4\` protruding nail-free interlocking timber mortise-peg tenons along the bridge beam.
   - The two corner river-abutment pillars echo traditional Kerala *Nilavilakku* oil-lamp columns while doubling as a **\`13.5 mm\` everyday pen/brush silo** and a **magnetized \`1/4"\` (\`6.60 mm\` across-flats) hex screwdriver bit pillar** anchored by \`2× 8 × 3 mm\` underside neodymium magnets.

</details>

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>2. Interactive 3D &amp; Hydraulic X-Ray Contraption Simulator: How It Works</strong></summary>

Before printing, test the full **\`6\`-part (\`[A]\`–\`[F]\`)** mechanism right here. Switch between **🔧 1. Setup & \`[A→E→B→F→C→D]\` Assembly** and **💧 2. Contraption Action & X-Ray**: **Three.js** loads and animates all \`6\` printable \`.STL\` meshes (\`part_a\`..\`part_f\`) in real time alongside a synchronized **Hydraulic & Cam-Escapement X-Ray Cutaway**:

\`\`\`contraption-sim
{
  "model": "perunthachan_bridge_spitting_doll",
  "title": "Perunthachan's Bridge Automaton — Live 6-Part Three.js 3D Mesh & Cam-Escapement X-Ray",
  "defaultMode": "wet",
  "xray": true,
  "autoplay": true
}
\`\`\`

### The 4-Stage Automatic Bridge-Triggered Sequence

1. **Stage 1 — Bridge Approach Cocks the \`11°\` Under-Bridge Cam (\`X = -26.3 → 0.0 mm\`)**: As Traveler \`[D]\` glides left-to-right inside the deep-captive \`45°\` dovetail bridge rails, \`[D]\`'s \`26°\` ski-tip front stepping pad depresses Rocker \`[E]\`'s rear \`11°\` cam ramp (\`0° → 24.5°\`). \`[E]\`'s left outside-straddling Scotch-yoke roller pins lift Perunthachan \`[B]\` by \`+4.65 mm\` (\`z = 6.80 → 11.45 mm\`), opening the \`360°\` upper priming gallery (\`4.5 mm\` below the waterline in the deepened \`64 × 22 mm\` tank) so water floods into the \`8.4 mm\` blind lower pressure barrel.
2. **Stage 2 — Crossbow Energy Storage & Whip-Arm Fold-Back**: At peak cocking just before mid-span (\`X = -0.1 mm\`), Rocker \`[E]\` bends its twin outer \`PLA\` cantilever leaf springs (\`3.15 mm\` tip deflection under the side hold-down catches) and twists its \`53.6 mm\` D-octagon trunnion torsion bar (plus an optional \`#16\`/\`#32\` household rubber band looped over the front underwater cleat)—while \`[E]\`'s right \`45°\` helical cam slot rotates Son \`[C]\` back to \`18°\` and his free-pivoting Whip Arm \`[F]\` lags back to \`-18°\`.
3. **Stage 3 — Mid-Span \`90°\` Cliff Snap & \`117–147 kPa\` Sharp-Lip Mouth Jet (\`X = 0.0 mm\`)**: The instant Traveler \`[D]\` reaches \`X = 0.0 mm\` (mid-span), the cam ramp drops off a **\`90°\` vertical cliff (\`X_cliff = +0.50 mm\`)** straight up into the open \`4.1 × 11.1 mm\` escape arch between \`[D]\`'s striding legs! Released in \`~10–15 ms\`, Rocker \`[E]\` slams Perunthachan \`[B]\`'s \`Ø12.14 mm\` triple-labyrinth piston down into the sealed \`Ø12.40 mm\` blind barrel (\`117.2 kPa\` on \`PLA\` springs, \`147.4 kPa\` with rubber band), launching a \`+22°\` water jet at \`8.23–9.25 m/s\` out of his sharp-lip \`Ø1.60 mm\` mouth spout onto mid-bridge.
4. **Stage 4 — Centrifugal Double-Pendulum Whip-Slap (\`[C]\` + \`[F]\`)**: Simultaneously, \`[E]\`'s right \`45°\` helical cam slot whips Son \`[C]\` counter-clockwise from \`18° → 58°\` on his zero-drag smooth journal post. When \`[C]\`'s torso arrests at \`58°\`, rotational deceleration flings the ultra-light (\`0.32 g\`) free-pivoting **Whip Arm \`[F]\`** forward (\`-18° → +32°\`) at **\`~1.96–2.22 m/s\`** palm tip speed so his open \`5\`-fingered hand slaps Perunthachan's puffed cheek!

</details>

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>3. Coupled Multi-Physics Verification Math (and Plain-English Explanations)</strong></summary>

Why did our first bench prototype (V1) dribble water down Perunthachan's chin when pressed slowly by hand, and how do the deepened tank, sharp-lip spout, triple-labyrinth \`Ø12.4 mm\` blind barrel, \`90°\` cam-cliff snap, and hinged whip arm solve it? Here are the **five physical laws** governing the mechanism—each explained in plain English followed by the exact verification equations built into \`perunthachan_bridge_spitting_doll.scad\`:

### Law 1 — Hydrostatic + Young–Laplace Capillary Threshold ($P_{\\min} = 362\\text{ Pa}$)

- **Plain-English Explanation**: Before a single drop of water can leave Perunthachan's mouth, the pump has to push water uphill from the river level to his lips (\`18.5 mm\` of gravity head) *and* pop the invisible "skin" of water surface tension stretched across his narrow \`1.60 mm\` mouth hole. If you push the doll down slowly with your finger, water leaks sideways past the piston gap faster than pressure can build up—so the pressure at the mouth never even reaches the \`362 Pa\` needed to break the water meniscus!
- **Engineering Equation**:
  $$P_{\\min} = \\rho g h + \\frac{2\\sigma}{R_i}$$
  where $\\rho = 998\\text{ kg/m}^3$ (water density), $g = 9.81\\text{ m/s}^2$, static lift head above waterline $h = 18.5\\text{ mm} = 0.0185\\text{ m}$ ($\\rho g h = 181\\text{ Pa}$), water-air surface tension $\\sigma = 0.0728\\text{ N/m}$, and inner nozzle radius $R_i = D_i / 2 = 0.80\\text{ mm} = 0.00080\\text{ m}$ ($\\frac{2\\sigma}{R_i} = 182\\text{ Pa}$):
  $$P_{\\min} = 181\\text{ Pa} + 182\\text{ Pa} = 363\\text{ Pa} \\approx 362\\text{ Pa}$$

### Law 2 — Clanet & Lasheras (1999) Dripping-to-Jetting Weber Law ($\\mathrm{We}_D > \\mathrm{We}_{\\text{crit}} = 3.06$)

- **Plain-English Explanation**: Even after water passes the lips, if it exits slower than \`0.37 m/s\`—or if the outside of the mouth is a wide, flat cheek surface—surface tension grabs the emerging water and pulls it downward along the doll's chin (the "teapot dribbling effect"). By giving Perunthachan a **sharp-edged protruding mouth spout** (\`R_e = 1.22 mm\` outer lip radius, so there is no flat cheek wall for water to cling to) and snapping the plunger down in **\`< 15 ms\`** via the \`90°\` cam cliff, the water exits at **\`8.23–9.25 m/s\`**—more than **\`22×\` faster** than the dripping-to-jetting transition speed!
- **Engineering Equation (*Clanet & Lasheras, J. Fluid Mech. 383, 1999, pp. 307–326*)**:
  $$\\mathrm{We}_D = \\frac{\\rho V_{\\text{jet}}^2 D_i}{\\sigma} > \\mathrm{We}_{\\text{crit}} = 4\\,\\frac{\\mathrm{Bo}_e}{\\mathrm{Bo}}\\left[1 + K\\,\\mathrm{Bo}\\,\\mathrm{Bo}_e - \\sqrt{(1 + K\\,\\mathrm{Bo}\\,\\mathrm{Bo}_e)^2 - 1}\\right]^2$$
  With inner orifice diameter $D_i = 1.60\\text{ mm}$ ($\\mathrm{Bo} = \\frac{\\rho g D_i^2}{8\\sigma} = 0.043$), sharp outer spout rim diameter $D_e = 2 R_e = 2.44\\text{ mm}$ ($\\mathrm{Bo}_e = \\frac{\\rho g D_e^2}{8\\sigma} = 0.20$, down from V1's flat-cheek $\\mathrm{Bo}_e = 1.38$), and $K = 0.37$ for water in air:
  $$\\mathrm{We}_{\\text{crit}} = 3.06 \\implies V_{\\text{crit}} = \\sqrt{\\frac{\\mathrm{We}_{\\text{crit}}\\,\\sigma}{\\rho D_i}} = 0.374\\text{ m/s}$$
  During our \`~12 ms\` cam-cliff snap, peak nozzle velocity reaches $V_{\\text{jet}} = 8.23\\text{ m/s}$ (\`PLA\` crossbow springs) to $9.25\\text{ m/s}$ (with \`#16\` rubber band), yielding:
  $$\\mathrm{We}_D = \\frac{998 \\times (8.23)^2 \\times 0.00160}{0.0728} = 1,485\\text{ to }1,876 \\gg \\mathrm{We}_{\\text{crit}} = 3.06$$

### Law 3 — Couette–Poiseuille Cubic Annular Seal Blow-By Law ($-76.5\\%$ Leakage)

- **Plain-English Explanation**: A \`3D\`-printed piston cannot use a rubber O-ring if we want zero extra hardware, so a thin microscopic gap ($c$) must exist between the piston and cylinder wall so it slides freely. Fluid mechanics shows that water leakage through a narrow gap grows with the **cube of the gap ($c^3$)** and shrinks as the overlapping seal skirt gets longer ($L_{\\text{seal}}$). By shrinking the bore from \`16.4 mm\` to \`12.4 mm\`, tightening the radial gap from \`0.225 mm\` to **\`0.13 mm/side\`**, deepening the river tank to \`22 mm\` so the piston seal land lengthens to **\`13.8–14.8 mm\`**, and carving **\`3\` labyrinth grooves** around the skirt (which trap rings of water and create turbulent eddy drag against blow-by), we cut water leakage by **\`76.5%\`** and raise chamber pressure to **\`117–147 kPa\`**!
- **Engineering Equation**:
  $$Q_{\\text{leak}} = \\frac{\\pi D_p c^3}{12 \\mu L_{\\text{seal}}}\\,\\Delta P = K_{\\text{leak}}\\,\\Delta P, \\qquad \\Delta P(t) = \\frac{A_p \\dot{z}_p(t)}{\\frac{\\pi D_p c^3}{12 \\mu L_{\\text{seal}}} + C_d A_{\\text{noz}}\\sqrt{\\frac{2}{\\rho\\,\\Delta P}}}$$
  Comparing hydraulic blow-by conductance $K_{\\text{leak}} \\propto \\frac{D_p c^3}{L_{\\text{seal}}}$ between V1 ($D_p = 15.95\\text{ mm}$, $c = 0.225\\text{ mm}$, $L_{\\text{seal}} = 6.8\\text{ mm}$) and our deep-tank triple-labyrinth design ($D_p = 12.14\\text{ mm}$, $c = 0.13\\text{ mm}$, $L_{\\text{seal}} = 13.8\\text{ mm}$):
  $$\\frac{K_{\\text{leak, V2}}}{K_{\\text{leak, V1}}} = \\frac{12.14 \\times (0.13)^3 / 13.8}{15.95 \\times (0.225)^3 / 6.8} = 0.235 \\implies \\mathbf{76.5\\%\\text{ reduction in annular seal blow-by}}$$

### Law 4 — Euler–Bernoulli Cantilever + Saint-Venant Torsion Crossbow Energy Storage ($k_{\\text{eff}} = 5.32\\text{ N/mm}$)

- **Plain-English Explanation**: Because Traveler \`[D]\` slides horizontally across a smooth bridge, we need to store up the energy of your finger pushing \`[D]\` over a long \`26.3 mm\` approach ramp (\`11°\` slope = \`5.1:1\` mechanical advantage) and release it all at once in \`12 milliseconds\`. Rocker \`[E]\` acts like a dual crossbow: its two outer \`PLA\` wing limbs bend downward under stationary catches while its \`53.6 mm\` D-octagon axle bar twists in torsion—storing \`57.5 mJ\` of snap energy (\`24.7 N\` peak plunger force) while keeping peak plastic stress at \`54.2 MPa\` (safely below \`PLA\`'s \`55 MPa\` yield limit so it doesn't permanently bend). Looping an everyday \`#16\` or \`#32\` rubber band over the front hooks boosts stored energy to \`87.7 mJ\` (\`31.2 N\` force, \`147.4 kPa\` pressure)!
- **Engineering Equation**:
  $$k_{\\text{eff}} = 2\\,\\frac{3 E I_{\\text{leaf}}}{L_{\\text{leaf}}^3}\\left(\\frac{r_{\\text{spring}}}{r_{\\text{pump}}}\\right)^2 + \\frac{G J_{\\text{bar}}}{L_{\\text{torsion}}\\,r_{\\text{pump}}^2} = 5.32\\text{ N/mm}$$
  $$\\sigma_{\\max} = \\frac{3 E\\,t_{\\text{leaf}}\\,\\delta_{\\max}}{2 L_{\\text{leaf}}^2} = 54.2\\text{ MPa} < \\sigma_{y,\\text{PLA}} = 55.0\\text{ MPa}$$
  $$E_{\\text{stored}} = \\tfrac{1}{2} k_{\\text{eff}} \\Delta z^2 = 57.5\\text{ mJ}\\quad (+30.2\\text{ mJ with optional }\\#16\\text{ rubber band} \\implies 87.7\\text{ mJ total})$$

### Law 5 — Euler–Lagrange Double-Pendulum Centrifugal Whip-Slap Equations (\`0.32 g\` Whip Arm \`[F]\`)

- **Plain-English Explanation**: In V1, the Son's slapping arm was printed rigidly fused to his torso, and his base had a \`12\`-tooth click ratchet that acted like a brake. Just like cracking a whip or throwing a baseball, a slap is much faster when the **shoulder rotates first and stops suddenly, letting the lightweight forearm pivot freely forward by inertia**. By putting Son \`[C]\` on a smooth zero-drag journal post and snapping the feather-light **\`0.32 g\` Whip Arm \`[F]\`** onto a vertical pin on his right shoulder (\`+0.21 mm/side\` clearance), \`[C]\`'s sudden stop at the end of \`[E]\`'s \`45°\` cam slot flings \`[F]\` forward from \`-18°\` to \`+32°\` at **\`~1.96–2.22 m/s\`** right into Perunthachan's cheek!
- **Engineering Equation**:
  Modeling Son \`[C]\`'s torso angle $\\theta_1(t)$ (shoulder pivot radius $R_s = \\sqrt{8.8^2 + 2.2^2} = 9.07\\text{ mm}$) and free-pivoting Whip Arm \`[F]\`'s relative shoulder angle $\\theta_2(t)$ (mass $m_2 = 0.32\\text{ g}$, center-of-mass distance $l_c = 11.2\\text{ mm}$, moment of inertia $I_2 = \\frac{1}{3}m_2 L_2^2$, palm tip radius $l_{\\text{tip}} = 23.6\\text{ mm}$) via the Euler–Lagrange equation:
  $$I_2 \\ddot{\\theta}_2 + m_2 R_s l_c \\left[\\ddot{\\theta}_1 \\cos(\\theta_2) + \\dot{\\theta}_1^2 \\sin(\\theta_2)\\right] + c_{\\text{pin}}\\dot{\\theta}_2 = 0$$
  When torso rotation $\\theta_1$ accelerates from $18^\\circ \\to 58^\\circ$ in $\\Delta t \\approx 12\\text{ ms}$ and arrests at the top of the $45^\\circ$ helical cam slot ($\\ddot{\\theta}_1 < 0$), the inertial coupling term $-m_2 R_s l_c \\ddot{\\theta}_1 \\cos(\\theta_2)$ drives $\\dot{\\theta}_2$ to \`~78–89 rad/s\`, giving a palm tip slap speed:
  $$V_{\\text{tip}} = R_s \\dot{\\theta}_1 + l_{\\text{tip}}(\\dot{\\theta}_1 + \\dot{\\theta}_2) \\approx \\mathbf{1.96\\text{ to }2.22\\text{ m/s}}$$

### Law 6 — Real-World 3D Insertion-Trajectory De-confliction, \`90°\` Bayonet Clevis Locks & Stepped Snap-Barb Journals (\`mech_rotary_journal_counterbore\`)

- **Plain-English Explanation**: A multi-part mechanism can pass static 3D collision checks at its \`cocked\` and \`fired\` poses and still be frustrating to assemble by hand if the **3D insertion path** is blocked or if snap-fit bores are over-widened:
  1. **Open-Top Vertical Drop-In Swan-Neck Slot & \`45°\` Diamond Spring-Catch Ramps (\`[E] → [A]\`)**: Because Rocker \`[E]\` is \`53.6 mm\` wide at the front trunnion bar and \`25.0 mm\` wide at the rear cam ramp, a closed archway under the front bridge rail would create a topological threading lock. Opening a \`4.30 mm\` (\`X = -2.15..+2.15 mm\`) top drop-in pass-through slot with \`45°\` rail chamfers (which Traveler \`[D]\`'s \`17.2 mm\` runners bridge across with \`76%\` continuous contact) and shaping the side spring catches (\`X = ±29.8 mm\`) with \`45°\` upper snap-in ramps lets \`[E]\` drop **straight down from above (\`-Z\`)** in one push.
  2. **Bayonet Quarter-Turn Drop-and-Twist Clevis Collar (\`[B] → [E] + [A]\`)**: When lowering Perunthachan \`[B]\` into the \`19.0 mm\` deep \`Ø12.40 mm\` pump bore, the lower \`12.9 mm\` of his \`Ø12.14 mm\` piston skirt is already guided coaxially inside the bore (\`±0.13 mm\` lateral play) when his waist clevis collar (\`z_B = 16.15 mm\`) reaches \`[E]\`'s roller pins (\`13.30 mm\` clear gap)—preventing sideways \`Y\` sliding. Flattening \`[B]\`'s lower clevis collar across \`±Y\` to \`12.40 mm\` (\`< 13.30 mm\` roller gap) while keeping \`14.30 mm\` \`45°\`-ramped wings across \`±X\` creates a **zero-force \`90°\` drop-and-twist bayonet lock** (\`+0.45 mm/side\` clearance when turned \`90°\`, then locked under the rollers when turned to face the bridge—or direct \`0.50 mm/side\` compliant fork snap when pushed straight down).
  3. **Stepped Snap-Barb Journal Counterbores (\`mech_rotary_journal_counterbore\`: $r_{\\text{bore}} < r_{\\text{lip}} < r_{\\text{catch}}$)**: Widening an entire rotary bore to $r_{\\text{bore}} > r_{\\text{lip}}$ merely to avoid static mesh overlap erases axial snap retention. Instead, \`mech_rotary_journal_counterbore\` steps a precision lower bearing journal ($r_{\\text{bore}} = r_{\\text{post}} + 0.20\\text{ mm} < r_{\\text{lip}} = r_{\\text{post}} + 0.34\\text{ mm}$, giving \`+0.20 mm/side\` low-friction spin and \`0.13–0.14 mm/side\` snap lock) into an upper \`45°\` counterbore ($r_{\\text{catch}} = r_{\\text{post}} + 0.64\\text{ mm} > r_{\\text{lip}}$, giving \`0\` 3D mesh overlap around the seated barb).

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. What You Need</strong></summary>

| Item | Specification | Required? |
| :--- | :--- | :--- |
| **3D Printer** | Any **Fused Deposition Modeling (\`FDM\`)** printer with at least a **\`130 × 126 × 45 mm\`** bed (fits Bambu Lab A1 Mini \`180×180\`, A1, P1S, X1C, Prusa Mini/MK4, Ender 3) | **Yes** |
| **Filament** | **\`~89 g\` of \`PLA\` or \`PETG\`** (\`71.85 cm³\` total across all \`6\` parts on \`1\` plate; \`0.40 mm\` standard nozzle) | **Yes** |
| **Flush Cutters** | Standard hobby side-cutters (or a fingernail file) to snip \`5\` thin first-layer print tabs | **Yes** |
| **Water** | \`60–70 mL\` (\`~4.5\` tablespoons) of clean tap water to fill the deepened \`64 × 22 mm\` Periyar river tank above the submerged priming ports | Optional (Wet Mode) |
| **Household Rubber Band** | \`1× #16\` or \`#32\` office rubber band looped over the front underwater cleat on \`[A]\` and front hook on \`[E]\` (\`+30 mJ\` snap booster) | Optional (Wet Booster) |
| **Magnets** | \`2× 8 × 3 mm\` round neodymium magnets (press-fit into the two rear underside corner pockets under the Pen & Hex-Bit pillars) | Optional |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Step 1 — Pick the Right Download File</strong></summary>

You have three ways to print the model:

1. **Single-Color All-in-One 6-Part Plate (Fastest — \`~2 hr 05 min\`, \`0\` filament swaps)**:
   - Open **\`perunthachan_bridge_spitting_doll_print_plate.3mf\`** (or \`.stl\` / \`_all_parts_plate.3mf\`) in **Bambu Studio**, **OrcaSlicer**, or **PrusaSlicer**.
   - All \`6\` labeled parts (\`[A]\`, \`[B]\`, \`[C]\`, \`[D]\`, \`[E]\`, \`[F]\`) sit flat on the build plate (\`Z = 0\`), joined by \`5\` tiny breakaway sprues anchored exclusively to non-sealing recessed rims so nothing tips over.
2. **Multi-Color Automatic Material System (\`AMS\`) Print**:
   - Download **\`perunthachan_bridge_spitting_doll_print_plate_all_3mf.zip\`** and unzip it.
   - Drag all root color \`.3mf\` files (\`hull_dark\`, \`lcars_gold\`, \`warp_cyan\`, \`star_silver\`, \`cmd_red\`, \`hull_grey\`) into Bambu Studio at once, and click **"Yes"** when asked: *"Load these files as a single object with multiple parts?"*
   - Assign your \`AMS\` slots (for example: Dark Charcoal/Teak Wood \`PLA\` for \`hull_dark\`, Brass/Gold Silk for \`lcars_gold\`, Ivory/Skin-Tone \`PLA\` for \`star_silver\`, Crimson Red for \`cmd_red\`, and River Aqua/Teal for \`warp_cyan\`).
3. **Printing Any Single Replacement Part (\`[A]\`–\`[F]\`) in OpenSCAD**:
   - Open \`models/kinetic_sign/perunthachan_bridge_spitting_doll.scad\` in OpenSCAD, open the **Customizer** panel, and set \`part\` to \`"part_a_bridge_basin"\`, \`"part_b_spitting_doll"\`, \`"part_c_sons_slapping_doll"\`, \`"part_d_traveler_slider"\`, \`"part_e_cam_rocker"\`, or \`"part_f_whip_arm"\`.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. Step 2 — Recommended Slicer Settings (For Waterproof Walls &amp; Triple-Labyrinth Seal)</strong></summary>

Every overhang on the bridge arches, *pawa* balusters, cam rocker, and sculpted dolls is \`45°\` or steeper, so **keep supports turned OFF**. Turning supports *on* can put unwanted support plastic inside Perunthachan's \`Ø2.6 mm\` internal capillary water riser or Rocker \`[E]\`'s \`45°\` helical cam slot!

| Slicer Setting (Bambu Studio / OrcaSlicer / PrusaSlicer) | Exact Value | Why This Setting Matters |
| :--- | :--- | :--- |
| **Nozzle & Layer Height** | \`0.40 mm\` nozzle · **\`0.20 mm\`** layer height | Matches the \`0.20 mm\`-multiple riverbed skin, triple-labyrinth piston grooves, and \`[A..F]\` raised letters |
| **Wall Generator** | **\`Arachne\`** | Prints the \`1.85 mm\` basin wall and \`1.75 mm\` pump barrel as \`4\` continuous, gap-free waterproof perimeter loops |
| **Wall Loops (Perimeters)** | **\`4\`** | Guarantees zero pin-hole water leaks and makes Rocker \`[E]\`'s twin \`1.45 mm\` crossbow leaf springs \`100%\` solid perimeter loops |
| **Top / Bottom Shell Layers** | **\`5\` Top · \`4\` Bottom** | Seals the \`1.35 mm\` (\`7\`-layer) riverbed floor above the \`2.45 mm\` underside \`51°\` honeycomb vault |
| **Sparse Infill** | \`15%\` Gyroid or Grid | Only used in small torso cores—walls, bridge arches, and Son \`[C]\`'s pedestal are already vaulted |
| **Seam Position** | **\`Back\`** (or \`Aligned\`) | Keeps the vertical Z-seam off the dolls' faces and prevents seam bumps inside the \`0.13 mm/side\` piston seal |
| **Supports & Brim** | **\`Supports: OFF\` · \`Brim: OFF\`** | \`100%\` self-supporting \`45°–51°\` geometry + \`5,828 mm²\` flat bed contact |

</details>

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>7. Step 3 — 60-Second 6-Part Assembly Guide (<code>[A → E → B → F → C → D]</code>)</strong></summary>

Wait **\`2–3\` minutes** after printing for the build plate to cool before flexing the print off. Every piece carries a raised **\`A\`**, **\`B\`**, **\`C\`**, **\`D\`**, **\`E\`**, or **\`F\`** badge, and Base **\`[A]\`** has matching **\`B\`**, **\`C\`**, **\`E\`**, and **\`D ➔\`** port markers right next to each socket:

\`\`\`text
      [B] Spitting Doll         [C] Son's Counter-Doll       [D] Bridge Traveler
    (Ø12.14 Labyrinth Piston)    (137° Pin + Shoulder [F])   (Front Pad + Leg Arch)
              │                            │                           │
              ✂ snip                       ✂ snip                      ✂ snip
   ┌──────────┴────────────────────────────┴───────────────────────────┴──────────┐
   │ (Pen)          [D ➔] ═══ ULIYANNOOR 3-ARCH PAWA-BALUSTER BRIDGE ═══  (Hex)   │
   │                                (E) Pivot Saddle                              │
   │                 (B) Ø12.4 Blind Barrel          (C) Smooth Journal Post      │
   │  [A]            ~~~~~~~~~~ DEEP 64×22 mm PERIYAR RIVER TANK ~~~~~~~~~~       │
   └────────────────────────┬──────────────────────────────┬──────────────────────┘
                            ✂ snip                         ✂ snip
                            │                              │
                 [E] Self-Cocking Cam Rocker      [F] Free-Pivoting Whip Arm
                (11° Ramp + 90° Cliff + Springs)   (0.32 g Open 5-Finger Palm)
\`\`\`

| Step | Badge & Part Name | OpenSCAD Module / \`part\` | Exact Assembly Action (\`[A → E → B → F → C → D]\`) |
| :---: | :--- | :--- | :--- |
| **0** | **Snip \`5\` Sprues** | \`mech_breakaway_sprue()\` | Use flush cutters to clip the \`5\` thin \`0.8 mm\` first-layer tabs connecting \`[B]\`, \`[C]\`, \`[D]\`, \`[E]\`, and \`[F]\` to Base \`[A]\`. *(Note: \`[B]\`'s sprue attaches to a recessed \`Ø10.74 mm\` bottom collar so it never leaves a burr on the \`Ø12.14 mm\` sealing skirt!)* |
| **1** | **\`[A]\` River Tank & Bridge** | \`pbsd_bridge_and_basin()\` (\`part_a_bridge_basin\`) | Place stationary Base **\`[A]\`** flat on your desk with the \`3\`-arch *pawa*-baluster bridge at the back and the open Periyar river trough in front. |
| **2** | **\`[E]\` Under-Bridge Cam Rocker** | \`pbsd_auto_rocker_linkage()\` (\`part_e_cam_rocker\`) | **Install \`[E]\` FIRST (Pure Vertical Drop-In)**: Lower \`[E]\` straight down from above (\`-Z\`) so its \`3.60 mm\` swan-neck drops through the \`4.30 mm\` open-top bridge pass-through slot, its D-octagon trunnion shaft clicks into the two **C-Clip Pivot Saddles (\`[E]\`)**, and its twin outer leaf-spring wingtips (\`X = ±26 mm\`) cam down the \`45°\` diamond upper ramps to lock *underneath* the side catches (\`X = ±29.8 mm\`). *(Optional: loop a \`#16\` rubber band over the front hook on \`[E]\` and the underwater cleat on \`[A]\`.)* |
| **3** | **\`[B]\` Perunthachan Spitting Doll** | \`pbsd_spitting_doll()\` (\`part_b_spitting_doll\`) | **Bayonet Drop-and-Twist (or Direct Snap)**: Lower Perunthachan **\`[B]\`**'s \`Ø12.14 mm\` triple-labyrinth piston skirt into **\`Ø12.4 mm\` Blind Barrel (\`[B]\`)** turned \`90°\` sideways so his \`12.40 mm\` flatted lower collar drops effortlessly between Rocker **\`[E]\`'s \`13.30 mm\` left roller pins**, then turn him \`90°\` to face the bridge (\`+Y\`) to lock his \`14.30 mm\` waist clevis wings under the rollers (or press him straight down facing the bridge). |
| **4** | **\`[F]\` Centrifugal Whip-Slap Arm** | \`pbsd_sons_whip_arm()\` (\`part_f_whip_arm\`) | Press the round shoulder boss of **Whip Arm (\`[F]\`)** straight down onto the vertical split-fork pin on **Son \`[C]\`'s right shoulder** until it snaps. Verify that \`[F]\` swings freely like a loose pendulum! |
| **5** | **\`[C]\` Son's Counter-Doll Rotor** | \`pbsd_sons_slapping_doll()\` (\`part_c_sons_slapping_doll\`) | Guide Son **\`[C]\`**'s bottom radial crank pin (\`137°\`) into Rocker **\`[E]\`'s right \`45°\` diagonal cam slot**, while pressing \`[C]\`'s bottom journal bore down onto **Smooth Journal Post (\`[C]\`)** until it snaps over the retention barb. |
| **6** | **\`[D]\` Bridge Traveler Figurine** | \`pbsd_traveler_slider()\` (\`part_d_traveler_slider\`) | Hold **Traveler (\`[D]\`)** at the **left bridge entrance marked \`[D ➔]\`** (facing right \`+X\`), align his beveled base shoe inside the deep-captive \`45°\` dovetail bridge rails, and slide him left-to-right toward mid-span! |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>8. Step 4 — Wet Testing: Automatic Mid-Span Priming, Spitting &amp; Whip-Slapping</strong></summary>

1. **Fill the Deepened Periyar River Tank (\`~65–70 mL\`)**:
   - Place Base **\`[A]\`** on a tray or waterproof mat and pour clean tap water into the river basin until the water level sits **\`~2–3 mm\` below the \`22.0 mm\` top rim** (\`~19–20 mm\` water depth).
   - At this depth, all \`4\` diamond intake ports (\`z = 14.3..17.3 mm\`) on Pump Barrel **\`[B]\`** are submerged **\`4.5 mm\` below the waterline**, preventing air from being sucked into the upper priming gallery.
2. **Slide Traveler \`[D]\` from the Left Bank (\`X = -30 mm\`) Toward Mid-Span (\`X = 0 mm\`)**:
   - As you slide **\`[D]\`** from left to right along \`[D ➔]\`, watch Rocker **\`[E]\`** tilt: Perunthachan **\`[B]\`** rises \`+4.65 mm\` (drawing river water through the submerged ports into the \`8.4 mm\` blind lower barrel) while Son **\`[C]\`** cocks back to \`18°\` and Whip Arm **\`[F]\`** folds back \`-18°\`.
3. **Cross \`X = 0.0 mm\` Mid-Span — Automatic Cliff Snap!**:
   - Right as Traveler **\`[D]\`** reaches the center of the bridge (\`X = 0.0 mm\`), the cam ramp drops off its **\`90°\` vertical cliff** into the arch between \`[D]\`'s legs!
   - Rocker **\`[E]\`** snaps down in \`~12 ms\`:
     - The first \`1\` crossing purges the tiny \`0.14 mL\` air column out of Perunthachan's \`Ø2.6 mm\` neck capillary riser (\`4.1×\` smaller than the \`0.58 mL\` displaced piston stroke).
     - On crossing **\`#2+\`**, Perunthachan **\`[B]\`** shoots a \`+22°\` airborne water jet from his sharp-lip \`Ø1.60 mm\` mouth spout toward mid-bridge while Son **\`[C]\`** spins to \`58°\` and flings Whip Arm **\`[F]\`** forward (\`+32°\`) to **slap Perunthachan's puffed cheek**!

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>9. Quick Troubleshooting, Tuning &amp; Drying</strong></summary>

| Symptom | Quick Fix |
| :--- | :--- |
| **Cam doesn't snap when sliding Traveler \`[D]\`** | Make sure you slide **\`[D]\` from Left to Right (\`[D ➔]\`, facing \`+X\`)** so \`[D]\`'s front stepping pad rides up the \`11°\` ramp first and drops into \`[D]\`'s rear leg arch at \`X = 0.0 mm\`. Also verify \`[E]\`'s twin outer leaf-spring wingtips (\`X = ±26 mm\`) are tucked *underneath* the two side catches (\`X = ±29.8 mm\`). |
| **Want an even harder water squirt?** | Loop a standard **\`#16\` or \`#32\` household rubber band** under the front underwater cleat (\`y = -23.8 mm\`) on Base \`[A]\` and over the front upper hook (\`y = -9.6 mm\`) on Rocker \`[E]\`. This adds \`+6.5 N\` preload and raises chamber pressure from \`117 kPa\` to \`147 kPa\`. |
| **Only air bubbles come out of \`[B]\`'s mouth** | Fill the deepened \`22 mm\` tank until the water level is \`2–3 mm\` below the top rim so the \`z = 15.8 mm\` upper priming ports stay \`100%\` submerged (\`4.5 mm\` underwater) when \`[B]\` lifts at peak cocking. |
| **Want to tune jet speed vs. clearance in OpenSCAD?** | Open \`perunthachan_bridge_spitting_doll.scad\` in Customizer: adjust \`nozzle_d\` (\`1.35..2.10 mm\`, default \`1.60 mm\`) or \`pump_bore_d\` (\`11.6..15.0 mm\`, default \`12.4 mm\`) and export only \`part_b_spitting_doll\` (\`4.92 cm³\`, \`~15\`-minute print). |
| **Cleaning & storing dry** | Unhook any rubber band, slide \`[B]\` off \`[E]\`'s left roller pins, pour the basin water into a sink, shake drops out of \`[B]\`'s bottom funnel, and let \`[A]\` and \`[B]\` air-dry. |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>10. Agent Quick-Reference &amp; Design Invariants</strong></summary>

\`\`\`yaml
model_id: "perunthachan_bridge_spitting_doll"
source_scad: "models/kinetic_sign/perunthachan_bridge_spitting_doll.scad"
print_profile:
  nozzle_mm: 0.40
  layer_height_mm: 0.20
  wall_generator: "Arachne"
  perimeters: 4
  top_bottom_layers: [5, 4]
  supports: false
  brim: false
  total_volume_cm3: 71.85
  estimated_pla_g: 89.1
physics_verification:
  young_laplace_hydrostatic_min_pa: 362.0
  clanet_lasheras_bo_inner: 0.043
  clanet_lasheras_bo_outer_spout: 0.20
  clanet_lasheras_we_crit: 3.06
  clanet_lasheras_v_crit_ms: 0.374
  peak_jet_velocity_ms: [8.23, 9.25]
  peak_jet_weber_number: [1485, 1876]
  couette_poiseuille_blowby_reduction_pct: 76.5
  peak_chamber_pressure_kpa: [117.2, 147.4]
  crossbow_effective_stiffness_n_per_mm: 5.32
  crossbow_max_bending_stress_mpa: 54.2
  whip_arm_mass_g: 0.32
  whip_palm_tip_speed_ms: [1.96, 2.22]
labeled_parts_assembly_order:
  1_A: { part_option: "part_a_bridge_basin", vol_cm3: 62.48, role: "Deep 64x22 mm (~70 mL) Periyar tank, 3-arch bridge with 6 Thachu Shastra pawa balusters, Ø12.4 mm blind barrel [B], smooth journal post [C], C-clip saddles [E], pen & 1/4-in hex pillars" }
  2_E: { part_option: "part_e_cam_rocker", vol_cm3: 1.87, role: "Under-bridge 11-deg self-cocking cam ramp + 90-deg mid-span cliff + 53.6 mm torsion bar + twin PLA crossbow leaf springs + left roller fork + right 45-deg helical slap slot" }
  3_B: { part_option: "part_b_spitting_doll", vol_cm3: 4.92, role: "Ø12.14 mm x 14.8 mm triple-labyrinth piston (0.13 mm/side seal) + waist clevis + Ø2.6 mm capillary riser (4.1x purge) + sharp-lip Ø1.60 mm (+22 deg) mouth spout" }
  4_F: { part_option: "part_f_whip_arm", vol_cm3: 0.24, role: "Free-pivoting 0.32 g centrifugal whip-slap forearm + open 5-finger palm (-18 deg cocked -> +32 deg whip at ~2.0 m/s)" }
  5_C: { part_option: "part_c_sons_slapping_doll", vol_cm3: 1.83, role: "Zero-drag smooth journal rotor + 137-deg bottom crank pin + vertical split-fork right shoulder hinge pin for Whip Arm [F]" }
  6_D: { part_option: "part_d_traveler_slider", vol_cm3: 0.43, role: "Deep-captive 45-deg dovetail traveler with 26-deg front cam-depressor ski-tip & rear 4.1x11.1 mm leg escape arch" }
\`\`\`

</details>`,
  },
  {
    slug: "15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves",
    number: 15,
    track_id: "starter",
    level: "Starter · Interactive Lab",
    reading_minutes: 9,
    title: "Why Nature Doesn't Build with Boxes: The What, Why, How & Simple Math of Natural 3D Prints",
    subtitle:
      "An interactive, plain-English playground exploring how we replaced stiff CAD boxes with Johan Gielis's flower & pumpkin formula, bent-ruler Bézier petals, growing shells, and upside-down hanging-chain arches.",
    doc_path: "docs/blogs/15-why-nature-doesnt-build-with-boxes-interactive-math-of-natural-curves.md",
    example_models: [
      "ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy",
      "ce01_diwali_rangoli_floating_lotus_diya_coaster",
      "ce02_halloween_jack_o_lantern_planetary_treat_vault",
      "ce06_eid_crescent_fanous_charity_coin_lantern",
      "ce08_easter_blooming_egg_petal_planter_vault",
      "sp01_vernal_bloom_seed_starter",
    ],
    glossary_ids: [
      "gielis_superformula",
      "cubic_bezier_curve",
      "logarithmic_spiral",
      "catenary_arch",
      "fdm",
      "build_plate_z0",
    ],
    markdown: `# Why Nature Doesn't Build with Boxes: The What, Why, How & Simple Math of Natural 3D Prints

- **Track**: Track 1 — Starter Essentials & Hands-On Interactive Math
- **Difficulty**: Starter-Friendly (Plain English + 5 Live Interactive JavaScript & 3D Playgrounds)
- **Reading Pace**: ~9 minutes
- **Real-World Catalog Examples**: \`ce03_thanksgiving_cornucopia_gratitude_wheel_napkin_caddy\`, \`ce01_diwali_rangoli_floating_lotus_diya_coaster\`, \`ce02_halloween_jack_o_lantern_planetary_treat_vault\`, \`ce06_eid_crescent_fanous_charity_coin_lantern\`, \`ce08_easter_blooming_egg_petal_planter_vault\`, \`sp01_vernal_bloom_seed_starter\`

> **Hands-On Interactive Guide**: Every section below has a **live interactive playground** where you can drag sliders, bend petals, coil spirals, and rotate a live **Three.js 3D mesh** right in your browser. Section 1 starts open below—expand each next section (or math recipe) whenever you are ready so you can explore at your own pace. Every OpenSCAD function name (like \`dom_superformula_2d\` or \`dom_bezier_petal_2d\`) is also clickable if you want to see its exact parameters.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. The What: What We Are Trying to Achieve</strong></summary>

When we first built our **20 Four-Seasons & World-Celebration 3D prints**—a Thanksgiving cornucopia napkin holder, a Diwali lotus lamp, a Halloween pumpkin candy vault, an Eid lantern, a spring seed planter—we hit a wall that almost every 3D designer runs into:

**Our models worked mechanically, but they looked like they were built out of LEGO bricks and plumbing pipes.**

Why? Because traditional CAD programs (including **OpenSCAD**) give you three basic building blocks:
- \`cube()\` — a flat-sided box
- \`cylinder()\` — a straight tube or cone
- \`sphere()\` — a plain ball

If you try to build a **Thanksgiving Horn of Plenty (\`ce03\`)** out of two straight rectangular walls, or a **Diwali Lotus Petal (\`ce01\`)** out of a pointed triangle, your brain immediately says: *"That's not a plant or a horn—that's a plastic box trying to dress up as one."*

Even worse, we wanted to **cut open the front side** of all 20 seasonal designs so you could peek inside the hollow interior and see a miniature 3D scene capturing the heart of that season (Santa and his elves in the Christmas wreath, Rama's arrow of light in the Diwali lotus, the charity coffer inside the Eid lantern, a pumpkin and swaying wheat inside the Thanksgiving cornucopia).

We needed a way to make code-driven 3D models bend, swell, twist, and arch the way real leaves, gourds, shells, and stone caves do—while still printing cleanly on a home 3D printer with **zero disposable support plastic**.

Drag the **Natural Curve Blend** slider below from \`0%\` to \`100%\` (and switch between the **Pumpkin Bowl**, **Lotus Petal**, and **Cut-Open Diorama Window**) to feel the difference immediately:

\`\`\`organic-lab
lab: morph-vs-boxy
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. The Why: Why Boxy Shapes Feel "Dead"—and Why Curves Print Stronger</strong></summary>

There are two reasons we replaced flat boxes and straight cylinders with natural curves: one is **visual**, and the other is **pure 3D-printing physics**.

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Why #1: Nature grows under tension, pressure, and wind—never with a straightedge</strong></summary>

Look closely at a pumpkin, an acorn, a flower petal, or a seashell on your kitchen table:
1. **Nothing has a single flat direction.** A pumpkin doesn't just curve around its waist like a tin can; it also swells out and tucks back in from bottom to top (**double curvature**), while 8 or 10 vertical ribs pull the skin inward like segments of an orange.
2. **Leaves and petals bend in an S-curve.** A lotus petal swells wide near the stem to catch sunlight, then pinches inward and curls at the tip.
3. **Growing things spiral outward by percentages, not fixed steps.** A fern sprout or snail shell gets wider with every turn because the creature growing inside it is getting bigger.

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Why #2: Curved shells and hanging-chain arches are stronger on a 3D printer</strong></summary>

In **Fused Deposition Modeling (FDM)** 3D printing, a nozzle squeezes out a \`0.40 mm\` thread of melted plastic layer by layer from the bottom plate (\`Z = 0\`) upward:
- **The Eggshell Effect (Hoop Strength)**: Push your thumb against the flat side of a thin plastic box and it flexes inward easily. Push against a curved gourd or dome of the exact same thickness and it barely budges—because a curved wall turns a sideways push into compression along the curve (just like an eggshell or a stone arch).
- **The 45° Gravity Limit on Cut-Open Windows**: If you cut a square doorway or a round circle into the side of a hollow 3D print, the top roof of that window is flat horizontal air (\`90°\` overhang). When the printer tries to lay melted plastic across empty air, it droops into spaghetti unless you fill the whole diorama with throwaway support pillars. By curving the window like an **upside-down hanging chain**, every layer steps inward at less than **\`44°\`**—so the printer builds the open cave roof in mid-air with **zero supports**.

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. The How: How We Built a 1-Line "Nature Curve Toolkit" (<code>lib/domains/organic_curves.scad</code>)</strong></summary>

In OpenSCAD, you shouldn't have to write 80 lines of trigonometry every time you want a petal or a pumpkin.

So we added a shared Layer-3 building-block file—**\`lib/domains/organic_curves.scad\`** (loaded automatically whenever a model writes \`include <domains/std_domains.scad>\`). It gives every model **four simple curve recipes** that can be mixed, extruded, and twisted like building blocks:

\`\`\`mermaid
flowchart LR
  SF["(1) Gielis Superformula<br/>dom_superformula_2d()<br/>Flowers, Pumpkins, Shells, Snowflakes"] --> V3D["3D Doubly-Curved Vessels<br/>dom_organic_ribbed_vessel_3d()<br/>dom_organic_cornucopia_wall_3d()"]
  BZ["(2) Cubic Bézier S-Curves<br/>dom_bezier_petal_2d()<br/>Lotus Petals, Maple Wings, Wheat"] --> V3D
  SP["(3) Logarithmic Growth Spiral<br/>dom_logarithmic_spiral_2d()<br/>Fern Sprouts, Squirrel Tails, Waves"] --> DIO["20 Cut-Open Seasonal Dioramas<br/>se_cutaway_stage_hood_3d()"]
  CA["(4) Catenary Hanging-Chain Arch<br/>dom_catenary_arch_window_3d()<br/>Support-Free ≤44° Cutaway Windows"] --> DIO
\`\`\`

Let's open the hood on each of the four math recipes—with zero dense textbook jargon—and play with them live.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. The Math Behind It (Explained Simply with Live Playgrounds)</strong></summary>

Open each recipe below one at a time to read the plain-English explanation and experiment with its live interactive playground:

<details class="guide-subsection-details" open>
<summary class="guide-subsection-summary"><strong>Recipe #1: The "One Circle Rule for Plants &amp; Shells" — Johan Gielis's Superformula (<code>dom_superformula_2d</code>)</strong></summary>

Everyone learns the equation of a circle in school: as you walk around \`360°\`, the distance from the center stays constant at radius $R$.

In 1997, a Belgian botanist named **Johan Gielis** asked a simple question:
> *"What if we let the radius pulse gently in and out $m$ times as we walk around the circle, and use two knobs to control how pinched or puffy each pulse is?"*

His formula—now called the **Gielis Superformula**—looks like this:

$$\\rho(\\theta) = R \\cdot \\left( \\left|\\cos\\left(\\frac{m \\cdot \\theta}{4}\\right)\\right|^{n_2} + \\left|\\sin\\left(\\frac{m \\cdot \\theta}{4}\\right)\\right|^{n_3} \\right)^{-1/n_1}$$

Forget the symbols for a second. Here is all those three knobs actually do:
1. **\`m\` (How many petals or ribs)**: Because the angle $\\theta$ is multiplied by $m/4$, setting \`m = 5\` gives you a 5-petal cherry blossom; \`m = 6\` gives you a 6-point snowflake; \`m = 8\` gives you an 8-ribbed pumpkin; \`m = 10\` gives you our scalloped diorama grotto shell.
2. **\`n1\` (Pinch vs. Puff)**:
   - Make \`n1\` **small** (like \`0.65\`) and the walls between the tips suck inward like a starfish or ice crystal.
   - Make \`n1\` **large** (like \`3.5\`) and the lobes puff outward like a plump pumpkin or acorn.
3. **\`n2\` and \`n3\` (Pointy vs. Rounded Tips)**: Controls whether each lobe ends in a sharp point or a soft, rounded curve. (And notice: when \`n1 = n2 = n3 = 2\`, the formula becomes $\\cos^2 + \\sin^2 = 1$—a plain circle!)

**Try it yourself below**—click the presets or drag the three sliders, and hit **🌱 Watch Polar Arm Draw** to watch the radius arm sweep around \`360°\`:

\`\`\`organic-lab
lab: superformula
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Recipe #2: The "Bent Wooden Ruler" — S-Curved Leaves &amp; Petals (<code>dom_bezier_petal_2d</code>)</strong></summary>

The Superformula is great for round things centered on a hub, but what about a single **Diwali lotus petal (\`ce01\`)**, an **autumn maple seed wing (\`au03\`)**, or a **blade of Thanksgiving wheat (\`ce03\`)** swaying in the breeze?

Before computers existed, wooden boatbuilders drew smooth hull curves by pinning a thin flexible strip of wood at two points and resting heavy lead "ducks" against the side of the strip to bend it into an S-curve.

In the 1960s, engineer **Pierre Bézier** turned that bent wooden ruler into a dead-simple 4-point recipe called a **Cubic Bézier Curve**:
- **Pin 0 (\`P0\`)** is the base of the petal, and **Pin 3 (\`P3\`)** is the tip.
- **Magnet 1 (\`P1\`)** and **Magnet 2 (\`P2\`)** are two invisible handles off to the sides that pull the line toward them.

And how does the computer actually draw the curve between those 4 points? Using **string art** (called *De Casteljau's algorithm*):
- Imagine a slider \`t\` that moves from \`0%\` (start) to \`100%\` (end).
- At \`t = 50%\`, you mark the halfway point on the three straight lines connecting the 4 pins, connect those dots, and mark the halfway point again. That moving dot traces a silk-smooth curve using nothing but basic multiplication!

$$B(t) = (1-t)^3 P_0 + 3(1-t)^2 t P_1 + 3(1-t) t^2 P_2 + t^3 P_3$$

**Try it below**—drag **Wind Sway** to bend the petal into an S-curve, and drag **Slide Along Curve (\`t\`)** to watch the orange and red string-art lines trace the exact leaf outline:

\`\`\`organic-lab
lab: bezier-petal
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Recipe #3: "Roll of Tape vs. Growing Shell" — The Logarithmic Spiral (<code>dom_logarithmic_spiral_2d</code>)</strong></summary>

If you ask someone to draw a spiral in CAD, they almost always draw what mathematicians call an **Archimedean spiral**: every loop around the center adds the exact same millimeter gap ($r = a + b\\theta$).

That is how a **roll of masking tape** or a coiled garden hose works—because the tape has a fixed thickness.

**Living things do not grow like a roll of tape.** When a spring fern fiddlehead (\`sp01\`), a nautilus shell, or a curling squirrel tail (\`au02\`) grows, each new chamber or section is a **percentage larger** than the one before it:

$$r(\\theta) = r_0 \\cdot e^{b \\cdot \\theta}$$

Because the radius multiplies by a growth factor $e^{b\\theta}$ instead of adding a flat number:
- Near the center, the coils nest tightly and delicately.
- On the final outer turn, the curve sweeps wide open into a graceful tail or wave crest.

Toggle the **Red Dashed "Roll-of-Tape" Spiral** against the **Teal Logarithmic Growth Spiral** below and adjust the **Growth Rate (\`b\`)** to see why one looks mechanical and the other looks alive:

\`\`\`organic-lab
lab: logarithmic-spiral
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Recipe #4: The Upside-Down Hanging Chain &amp; Live 3D Vessel Sculptor (<code>dom_catenary_arch_2d</code> &amp; <code>dom_organic_ribbed_vessel_3d</code>)</strong></summary>

Finally, how do we go from flat 2D curves to our **3D seasonal centerpieces with cut-open diorama windows**? We combine two tricks:

#### Trick A: The Upside-Down Hanging Chain (\`dom_catenary_arch_2d\` & \`dom_catenary_arch_window_3d\`)
Hold a metal chain or necklace by both ends and let gravity pull it down. The curve it makes is called a **catenary** ($y = a \\cosh(x/a)$). Every link in that hanging chain is under pure tension.

If you freeze that chain and **flip it upside down** (the trick architect Antoni Gaudí used to design the stone vaults of the Sagrada Família in Barcelona), gravity pushes straight down the curve in pure compression.

In \`dom_catenary_arch_pts()\`, we blend that catenary arch with a gentle cosine S-curve at the top crown:

$$z(u) = h_{\\text{wall}} + h_{\\text{crown}} \\cdot \\left(0.62 \\sin(\\alpha) + 0.38 \\sin^2(\\alpha)\\right), \\quad h_{\\text{crown}} = 0.54 \\cdot w$$

Why \`0.54 * w\`? Because that exact height-to-width ratio guarantees that the steepest slope anywhere along the arch ceiling is **\`43.8°\` from vertical**—staying safely inside a 3D printer's **\`45°\` support-free overhang limit**! That is how all 20 of our seasonal models cut open their front wall to reveal the miniature diorama inside while reporting **\`0.0 mm²\` of steep overhang**.

#### Trick B: Stacking & Twisting Superformula Rings into Doubly-Curved 3D Vessels (\`dom_organic_ribbed_vessel_3d\`)
To sculpt a 3D pumpkin (\`ce02\`), a Thanksgiving Horn of Plenty (\`ce03\`), an 8-lobed Eid Fanous lantern dome (\`ce06\`), or a twisted Easter Fabergé egg (\`ce08\`), \`dom_organic_ribbed_vessel_3d()\` stacks horizontal slices of \`dom_superformula_2d()\` from \`Z = 0\` upward while doing two things simultaneously:
1. **Sinusoidal Belly Swell**: The radius of each slice swells outward along a vertical sine wave $\\sin(u \\cdot 165^\\circ + 15^\\circ)$, giving the vessel a rounded belly that tucks smoothly into the base and neck.
2. **Helical Twist**: Each vertical band rotates by a few degrees (\`twist\`), sweeping the ribs into a natural spiral flute.

**Play with the live Three.js 3D Sculptor below**—drag across the 3D model to orbit, switch between the **Ribbed Gourd**, **Twisted Easter Egg**, **Moorish Fanous Dome**, **Cornucopia Horn**, and **Flame Spire**, and click **⬇ Download Custom \`.SCAD\`** to save your own parametric OpenSCAD file:

\`\`\`organic-lab
lab: catenary-3d-vessel
\`\`\`

</details>

<details class="guide-subsection-details">
<summary class="guide-subsection-summary"><strong>Recipe #5: Why Sunflowers Turn by Exactly <code>137.5°</code> — Packing Thumb Bumps &amp; Seeds Without Empty Spokes (<code>dom_phyllotaxis_acupressure_pad_3d</code>)</strong></summary>

Look at the center of a sunflower or a pinecone. How does a plant pack hundreds of seeds into a round disc so tightly that there are **zero empty pie slices** and **zero crowded spokes**?

Instead of turning by a simple fraction like \`90°\` (which stacks bumps into 4 straight lines), nature turns each new seed by the **Golden Angle**:

$$\\theta = \\frac{360^\\circ}{\\varphi^2} \\approx 137.508^\\circ$$

Every new seed (or acupressure massage dome on our \`bf02_phyllotaxis_sunflower_acupressure_gyro_caddy\` and \`sp03_fibonacci_seed_propagation_station\`) drops cleanly into the widest open gap, automatically weaving **8, 13, and 21 intersecting Fibonacci spirals**.

\`\`\`organic-lab
lab: phyllotaxis-fidget
\`\`\`

</details>

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. Quick Reference: Where Each Natural Curve Lives in Our Fidgets &amp; Seasonal Collection</strong></summary>

| OpenSCAD Module (\`lib/domains/organic_curves.scad\`) | Simple Math Recipe Inside | Where You Can See & Print It in the Catalog |
| :--- | :--- | :--- |
| \`dom_superformula_2d\` & \`mech_superformula_dial_pair\` | Johan Gielis's Botanical Superformula $\\rho(\\theta)$ with \`m\` lobes and \`n1, n2, n3\` pinch/puff dials + snap-fit click wheel | 5-arm starfish spinner (\`bf01_gielis_starfish_planetary_spinner_bit_dock\`), 12-spoke sea-diatom macro dial (\`bf05_radiolarian_diatom_superformula_macro_dial\`), 5-petal orchid slider (\`bf04_turing_coral_labyrinth_worry_slider_pad\`), Hero morph dial (\`rf05_hero_morph_dial_desk_spinner\`), scalloped grotto floor across all 20 seasonal dioramas |
| \`dom_phyllotaxis_layout\` & \`dom_phyllotaxis_acupressure_pad_3d\` | Helmut Vogel's $137.508^\\circ$ Golden-Angle sunflower spiral $r_n = c\\sqrt{n}$ | Sunflower acupressure thumb gyro (\`bf02_phyllotaxis_sunflower_acupressure_gyro_caddy\`) and Fibonacci seed propagation station (\`sp03_fibonacci_seed_propagation_station\`) |
| \`dom_bezier_petal_2d\` & \`dom_bezier_wave_ribbon_2d\` | 4-Point Cubic Bézier ogee curves & sinusoidal wave ribbons | Diwali floating lotus petals (\`ce01_diwali_lotus_diya_rangoli_wled_turret\`), Spring iris petals (\`sp01\`), Autumn maple samara wings (\`au03\`), swaying Thanksgiving wheat (\`ce03\`) |
| \`dom_logarithmic_spiral_2d\`, \`dom_nautilus_chamber_tray_2d\` & \`mech_spiral_torsion_spring_2d\` | Nature's exponential growth spiral $r(\\theta) = r_0 e^{b\\theta}$ & 3-arm spiral return spring | Nautilus golden-spiral torsion spring vault (\`bf03_nautilus_golden_spiral_torsion_vault\`), Spring unfurling fern fiddlehead (\`sp01\`), curled autumn squirrel tail (\`au02\`) |
| \`dom_turing_coral_labyrinth_2d\` & \`dom_cymatic_wave_pad_3d\` | Turing reaction-diffusion brain-coral ridges & Chladni standing sound-wave surfaces | Brain-coral finger maze & worry slider (\`bf04_turing_coral_labyrinth_worry_slider_pad\`), Cymatic lotus harmonic coaster (\`bf06_cymatic_lotus_harmonic_throttle_coaster\`), Battle-spin epicycloid gyro top (\`rf03_battle_spin_launcher_gyro_top\`) |
| \`dom_catenary_arch_2d\` & \`dom_catenary_arch_window_3d\` | Upside-down hanging-chain / cosine-ogee arch ($\\le 44^\\circ$ slope, \`0.0 mm²\` overhang) | Front cut-open diorama viewing windows on all 20 models in \`models/seasonal_collection/\` |
| \`dom_organic_ribbed_vessel_3d\`, \`dom_organic_cornucopia_wall_3d\` & \`dom_organic_flame_spire_3d\` | Stacked Gielis superformula slices with vertical sine belly swell and helical twist | Halloween Jack-O'-Lantern pumpkin gourd (\`ce02\`), Thanksgiving Horn-of-Plenty walls & mini pumpkin (\`ce03\`), Eid Moorish Fanous dome (\`ce06\`), Easter guilloché egg chalice (\`ce08\`), Autumn acorn nut (\`au02\`) |

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. What You Can Do Next: Print a Nature Fidget Tonight or Generate Your Own 10-Line <code>.SCAD</code> Recipe</strong></summary>

Ready to turn these natural curves into something you can hold on your desk? Pick a ready-to-print model below to inspect it in 3D, or use the **10-Line OpenSCAD Starter Generator** at the bottom of the card to copy or download your own custom \`.scad\` file (and check out **Guide #17** next for our full hands-on Nature Fidget Mechanism Sandbox!):

\`\`\`organic-lab
lab: nature-fidget-next-actions
\`\`\`

</details>`,
  },
  {
    slug: "16-reverse-engineering-3mf-files-and-cutting-filament-waste-in-browser",
    number: 16,
    track_id: "structural",
    level: "Starter → Advanced · WASM Lab",
    reading_minutes: 8,
    title: "Reverse-Engineering Any .3MF in Your Browser: Live OpenSCAD WASM Editing, Undo/Redo & Automated Filament Wastage Fixes",
    subtitle:
      "Upload any .3MF or .STL locally in your browser to unpack meshes inside a Dedicated Web Worker, edit OpenSCAD with IndexedDB Undo/Redo, and auto-fix wasted PLA via OpenSCAD Manifold WASM.",
    doc_path: "docs/blogs/16-reverse-engineering-3mf-files-and-cutting-filament-waste-in-browser.md",
    example_models: ["perunthachan_bridge_spitting_doll", "ecb11_slim_side_mount_purge_chute_caddy"],
    glossary_ids: ["threemf_format", "arachne", "perimeter_wall_loops", "watertight_manifold"],
    markdown: `# Reverse-Engineering Any \`.3MF\` in Your Browser: Live OpenSCAD WASM Editing, Undo/Redo & Automated Filament Wastage Fixes

- **Track**: Track 2 — Structural Mechanics, Filament Optimization & Browser **WebAssembly (\`WASM\`)** Tooling
- **Standalone Studio**: **[🔬 Launch the \`.3MF\` Reverse-Engineer & Filament Wastage Lab (\`3mf-lab.html\`)](../3mf-lab.html)**

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Non-Blocking Browser Architecture (<code>Web Worker</code> + <code>IndexedDB</code> + <code>openscad-wasm</code>)</strong></summary>

\`\`\`mermaid
flowchart LR
  UI["Main Thread (/3mf-lab.html)<br/>Three.js 256×256mm Viewport + Undo/Redo"] -->|"Zero-Copy Transferable ArrayBuffer"| WW["Dedicated ES Module Web Worker<br/>(openscad-worker.js + Manifold WASM)"]
  WW <-->|"Caches openscad.wasm (11 MB) + openscad-libs.zip (1.3 MB)<br/>• 50-Step Session Undo History"| IDB["IndexedDB<br/>(3d_prints_openscad_lab_v1)"]
\`\`\`

1. **Zero Blog Load**: Keeping the studio on \`/3mf-lab.html\` ensures blog pages download \`0 KB\` of WebAssembly.
2. **Direct \`.3MF\` Mesh Surgery vs. Pure Parametric Shell**: Either keep \`100%\` of your uploaded silhouette (\`import("/work/uploaded_mesh.stl")\` + \`fdm_structural_core_cutter\` + \`51.3°\` bottom-open hollow cones + \`45°\` side arches) or reconstruct standalone \`std_domains.scad\` thin-shell code.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Direct <code>.3MF</code> Mesh Surgery vs. Pure Parametric Shell</strong></summary>

1. **🔪 Direct \`.3MF\` Mesh Surgery** *(Default)*: Mounts \`/work/uploaded_mesh.stl\` inside \`openscad-worker.js\` and subtracts \`fdm_structural_core_cutter\`, bottom-open \`51.3°\` conical vaults, and \`45°\` pointed relief arches while keeping \`100%\` of the outer silhouette.
2. **📐 Pure Parametric Shell (\`.SCAD\`)**: Reconstructs clean standalone \`std_domains.scad\` code (\`1.85 mm\` Arachne walls, \`3.8 mm\` slim floor + \`5.8 mm\` local magnet bosses).

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. 1-Click Wastage Doctor &amp; 50-Step Undo/Redo</strong></summary>

Quantifies recoverable PLA grams and applies undoable fixes (\`core_pattern\`, \`1.85 mm\` Arachne walls, \`3.8 mm\` slim floor + \`5.8 mm\` local magnet bosses, hollow cones, and clean 1-color \`.3MF\` Prime-Tower bleed removal).

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Exporting Watertight <code>.STL</code>, Clean 1-Color <code>.3MF</code> &amp; <code>.SCAD</code></strong></summary>

Inspect underside \`Z = 0\` cells and internal cavities with the live Z-Section Cutaway slider on **[3mf-lab.html](../3mf-lab.html)**, then export watertight binary \`.STL\`, normalized 1-color \`.3MF\` (zero \`#9DCB51\` bleed), or parametric \`.SCAD\`.

</details>`,
  },
  {
    slug: "17-nature-fidget-playground-starfish-wheels-sunflower-spirals-and-coral-mazes",
    number: 17,
    track_id: "starter",
    level: "Starter-Friendly · Interactive Playground",
    reading_minutes: 10,
    title: "The Nature Fidget Playground: How Starfish, Sunflowers, Seashells & Sound Waves Turn into Clicky 3D-Printed Desk Toys",
    subtitle:
      "A hands-on, zero-jargon interactive playground where you can spin a Gielis starfish click wheel, nudge a 137.5° sunflower thumb disc, twist a Nautilus spiral return spring, and generate your own 10-line OpenSCAD fidget.",
    doc_path: "docs/blogs/17-nature-fidget-playground-starfish-wheels-sunflower-spirals-and-coral-mazes.md",
    example_models: [
      "bf01_gielis_starfish_planetary_spinner_bit_dock",
      "bf02_phyllotaxis_sunflower_acupressure_gyro_caddy",
      "bf03_nautilus_golden_spiral_torsion_vault",
      "bf04_turing_coral_labyrinth_worry_slider_pad",
      "bf05_radiolarian_diatom_superformula_macro_dial",
      "bf06_cymatic_lotus_harmonic_throttle_coaster",
    ],
    glossary_ids: [
      "gielis_superformula",
      "phyllotaxis_golden_angle",
      "spiral_torsion_spring",
      "turing_cymatic_ridges",
      "logarithmic_spiral",
    ],
    markdown: `# The Nature Fidget Playground: How Starfish, Sunflowers, Seashells & Sound Waves Turn into Clicky 3D-Printed Desk Toys

- **Track**: Track 1 — Starter Essentials & Hands-On Interactive Playgrounds
- **Difficulty**: Starter-Friendly (Zero Jargon + 4 Live Interactive Canvas Sandboxes)
- **Reading Pace**: ~10 minutes
- **Real-World Catalog Examples**: \`bf01_gielis_starfish_planetary_spinner_bit_dock\`, \`bf02_phyllotaxis_sunflower_acupressure_gyro_caddy\`, \`bf03_nautilus_golden_spiral_torsion_vault\`, \`bf04_turing_coral_labyrinth_worry_slider_pad\`, \`bf05_radiolarian_diatom_superformula_macro_dial\`, \`bf06_cymatic_lotus_harmonic_throttle_coaster\`, \`rf03_battle_spin_launcher_gyro_top\`, \`rf05_hero_morph_dial_desk_spinner\`, \`sp03_fibonacci_seed_propagation_station\`, \`ce01_diwali_lotus_diya_rangoli_wled_turret\`

> **How to Use This Page Like a Playground**: You do not need to know calculus or 3D CAD to enjoy this guide. Every section below has a **live interactive sandbox**—spin the starfish wheel, twist and release the nautilus spring, nudge the sunflower angle by \`0.5°\`, or generate a ready-to-print OpenSCAD file at the bottom. Every code block name (like \`mech_superformula_dial_pair\` or \`dom_phyllotaxis_acupressure_pad_3d\`) can also be clicked if you want to see its parameters.

---

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Why Nature Makes the Best Fidgets (Touch &amp; Test All 4 Mechanisms Live)</strong></summary>

Most 3D-printed fidget toys are built out of plain boxes and straight gear teeth because boxes and circles are easy to draw in CAD software. The problem? Sharp 90-degree corners dig into your fingers after two minutes, and straight plastic spring bars snap if you bend them too far.

Nature solved both problems millions of years ago:
1. **Curved lobes fit human fingertips** without sharp pressure points.
2. **Spiral arms spread bending force evenly** along their whole curve instead of concentrating stress at one corner and snapping.
3. **Golden-angle spirals pack massage bumps evenly** from center to edge with zero bald spots.

Before reading how the math works, **play with all four nature mechanisms in the sandbox below**—switch across the 4 tabs at the top of the card, drag the sliders, and click the action button to see each mechanism move:

\`\`\`organic-lab
lab: biomimetic-fidget-workshop
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Starfish Spinners &amp; Sea-Diatom Dials: Johan Gielis's "One Circle Rule" (<code>dom_superformula_2d</code>)</strong></summary>

How do you draw a **5-arm starfish spinner** (\`bf01_gielis_starfish_planetary_spinner_bit_dock\`), a **12-spoke microscopic sea-diatom wheel** (\`bf05_radiolarian_diatom_superformula_macro_dial\`), a **5-petal orchid slider puck** (\`bf04_turing_coral_labyrinth_worry_slider_pad\`), and a **6-point hero morph dial** (\`rf05_hero_morph_dial_desk_spinner\`) without drawing four separate shapes by hand?

You use one recipe discovered in 1997 by botanist **Johan Gielis**, called the **Superformula**:

$$\\rho(\\theta) = R \\cdot \\left( \\left|\\cos\\left(\\frac{m \\cdot \\theta}{4}\\right)\\right|^{n_2} + \\left|\\sin\\left(\\frac{m \\cdot \\theta}{4}\\right)\\right|^{n_3} \\right)^{-1/n_1}$$

- **Dial 1 — \`m\` (How many finger catches around the wheel)**: Set \`m = 5\` for **5 deep starfish coves** (\`bf01\`) or \`m = 12\` for **12 fine sea-diatom flutes** (\`bf05\`).
- **Dial 2 — \`n1\` (Deep Thumb Hook vs. Plump Pebble)**: Below \`1.0\` pulls the walls between arms inward into a grippy finger cove; above \`2.0\` puffs them outward.
- **Dial 3 — \`mech_superformula_dial_pair\`**: Automatically places Part A (split-fork axle \`st_rotary_axle_post\` + 3 J-loop leaf-spring click arms \`st_click_pawl_2d\`) at \`(0,0)\` and Part B (the Superformula wheel with internal ratchet teeth \`st_internal_ratchet_2d\`) side-by-side on \`Z = 0\` connected by a \`1.0 mm\` breakaway tab (\`st_breakaway_sprue\`).

\`\`\`organic-lab
lab: superformula
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Why Sunflowers Turn by Exactly <code>137.5°</code>: Acupressure Thumb Discs &amp; Seed Bowls (<code>dom_phyllotaxis_acupressure_pad_3d</code>)</strong></summary>

If you turn by \`90.0°\` (a quarter circle) between bumps, every 4th bump lands on the exact same line—creating 4 crowded spokes and 4 empty pie wedges. Only when you turn by **\`137.508°\`** (Nature's **Golden Angle**, $360^\\circ / \\varphi^2$) does **no bump ever line up behind an older one**, weaving **13 clockwise and 21 counter-clockwise spirals** across \`bf02_phyllotaxis_sunflower_acupressure_gyro_caddy\` and \`sp03_fibonacci_seed_propagation_station\`.

\`\`\`organic-lab
lab: phyllotaxis-fidget
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>4. Nautilus Spiral Springs, Brain-Coral Mazes &amp; Sound-Wave Coasters</strong></summary>

1. **Nautilus Shell Return Springs & Golden Chambers (\`mech_spiral_torsion_spring_2d\` & \`dom_nautilus_chamber_tray_2d\` in \`bf03_nautilus_golden_spiral_torsion_vault\`)**: Three logarithmic spiral arms ($r(\\theta) = r_0 e^{b\\theta}$) spread bending strain over \`235°\` of arc so you can twist the wheel and feel it spring smoothly back to center, above 7 Golden-Ratio storage chambers.
2. **Brain-Coral Finger Mazes & Captive Dovetail Sliders (\`dom_turing_coral_labyrinth_2d\` in \`bf04_turing_coral_labyrinth_worry_slider_pad\`)**: Continuous Turing reaction-diffusion coral ridges surround a captive \`45°\` dovetail track (\`st_dovetail_rail_pair\`) with a 5-petal orchid slider puck.
3. **Cymatic Sound-Wave Coasters (\`dom_cymatic_wave_pad_3d\` in \`bf06_cymatic_lotus_harmonic_throttle_coaster\`)**: Chladni standing-wave peaks ($z = A \\cos(n \\pi r / R) \\cos(m \\theta)$) support wet mugs without vacuum suction inside a 20-click rotating lotus bezel.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>5. How to Use These Building Blocks in OpenSCAD (Without Hitting a Blank Screen)</strong></summary>

\`\`\`mermaid
flowchart LR
  INC["(1) Relative Include (No Blank Screen!)<br/>include <../../lib/domains/std_domains.scad>"] --> THM["(2) Pick a Color Theme<br/>with_theme(\\"biophilic\\")"]
  THM --> PRIM["(3) Drop in Any Nature Fidget Block<br/>mech_superformula_dial_pair()<br/>dom_phyllotaxis_acupressure_pad_3d()<br/>mech_spiral_torsion_spring_2d()"]
  PRIM --> OUT["(4) Slice & Print Support-Free<br/>Watertight, Z = 0 Bed Contact,<br/>1-Color-Per-.3MF AMS Ready"]
\`\`\`

Always use the relative path \`include <../../lib/domains/std_domains.scad>\` inside \`models/<section>/*.scad\` so opening the file directly in the OpenSCAD Desktop app finds \`lib/\` immediately without showing a blank screen (enforced automatically by \`lint_scad_source\`).

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>6. What You Can Do Next: Print a Fidget Tonight, Tweak Sliders, or Generate a 10-Line <code>.SCAD</code> File</strong></summary>

Filter the 10 nature fidgets below to inspect or print one tonight, or use the **Interactive 10-Line OpenSCAD Starter Generator** at the bottom of the card to copy or download your own ready-to-run \`.scad\` file:

\`\`\`organic-lab
lab: nature-fidget-next-actions
\`\`\`

</details>`,
  },
  {
    slug: "18-interactive-scad-3mf-filament-wastage-analyzer",
    number: 18,
    track_id: "structural",
    level: "Starter → Advanced · Interactive Upload Lab",
    reading_minutes: 7,
    title: "Upload Your .SCAD or .3MF: Instant Browser Filament Wastage Analyzer & Thin-Wall Optimizer",
    subtitle:
      "Drop any OpenSCAD (.scad), 3D Manufacturing Format (.3mf), or .STL file right inside this blog to measure mean solid thickness (t̄ = 2V/A), inspect Z-layer plastic concentration, catch Prime Tower color leaks, and copy thin-wall OpenSCAD fixes.",
    doc_path: "docs/blogs/18-interactive-scad-3mf-filament-wastage-analyzer.md",
    example_models: [
      "ecb02_mini_warp_core_telemetry_lamp",
      "golden_snitch",
      "gt01_binoculars_eyeglass_pen_dock",
      "st49_Borg_cube_modular_drawer_box",
    ],
    glossary_ids: [
      "structural_lightweighting",
      "arachne_wall_generator",
      "perimeter_wall_loops",
      "overhang_45_deg",
      "magnet_septum",
    ],
    markdown: `# Upload Your \`.SCAD\` or \`.3MF\`: Instant Browser Filament Wastage Analyzer & Thin-Wall Optimizer

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Interactive <code>.SCAD</code> / <code>.3MF</code> / <code>.STL</code> Filament Wastage Analyzer</strong></summary>

Drop any \`.scad\`, \`.3mf\`, or \`.stl\` file below—or click one of the three built-in demo presets—to inspect **mean solid thickness** (\`t̄ = 2V/A\`), **PLA/PETG mass & cost**, **Z-layer plastic concentration**, **Prime Tower color leaks**, and **copy-ready OpenSCAD thin-wall fixes** (100% local in your browser):

\`\`\`wastage-lab
lab: scad-3mf-auditor
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. The One Number That Exposes Hidden Filament Waste: <code>t̄ = 2V / A</code></strong></summary>

Every thin wall of thickness \`t\` has two skins (inside + outside), so \`V ≈ 0.5 * A * t\` and \`t̄ = 2V / A\` immediately reveals average solid wall thickness in millimeters:
- **\`1.6 – 2.8 mm\` (Grade \`A / A+\`)**: Crisp 4-loop **Arachne** shells (\`fdm_shape_wall_t\`) + \`51°\` vaulted cellular cores.
- **\`2.9 – 4.2 mm\` (Grade \`B / C\`)**: Easy \`15–25%\` trim via localized \`5.8 mm\` magnet bosses over \`3.8 mm\` floors & deep cores.
- **\`4.3 – 7.5+ mm\` (Grade \`D / F\`)**: Solid plastic bricks—save \`30–60%\` via thin cylindrical hoops (\`1.60 mm\`), \`<= 45°\` open arches, localized side-magnet pilasters, and bottom-open \`>= 51°\` hollow cones.

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>3. Verified 172-Model Catalog Savings (&gt; 2.9 L / 3.6 kg PLA Saved)</strong></summary>

Applying these exact checks across all \`172\` models in this repository cut total filament from **\`17,519 cm³\`** down to **\`14,615 cm³\`** with **\`172/172\`** passing watertight manifold, magnet-septum (\`>= 0.60 mm\`), keyhole-lip, and sprue-snip audits—including \`gt01\` (\`-61.9%\`), \`rf13\` (\`-53.6%\`), \`gt18\` (\`-49.3%\`), \`st49\` (\`-49%\`), \`ecb02\` (\`-41.2%\`), \`ecb11\` (\`-41.0%\`), and \`golden_snitch\` (\`-33.1%\`).

</details>`,
  },
  {
    slug: "19-3d-mesh-compression-qem-nozzle-tolerance-and-3mf-vs-stl",
    number: 19,
    track_id: "structural",
    level: "Starter → Advanced · Interactive QEM Compressor Lab",
    reading_minutes: 8,
    title:
      "3D Model Compression Demystified: Quadric Error Metrics (QEM), 0.40 mm Nozzle Tolerance & Why .3MF Is 4× Smaller Than .STL",
    subtitle:
      "Compress any .STL, .3MF, .OBJ, or .PLY mesh in your browser using DFM-aware Quadric Error Metrics (QEM), compare surface deviation against a 0.40 mm FDM nozzle, lock Z=0 build-plate floors and sharp screw bores, strip <1% floating scan specks, and export 4× smaller DEFLATE .3MF files.",
    doc_path: "docs/blogs/19-3d-mesh-compression-qem-nozzle-tolerance-and-3mf-vs-stl.md",
    example_models: [
      "golden_snitch",
      "perunthachan_bridge_spitting_doll",
      "bf01_gielis_starfish_click_spinner",
      "ecb02_mini_warp_core_telemetry_lamp",
    ],
    glossary_ids: ["stl_format", "threemf_format", "nozzle_diameter", "build_plate_z0", "arachne"],
    markdown: `# 3D Model Compression Demystified: Quadric Error Metrics (\`QEM\`), \`0.40 mm\` Nozzle Tolerance & Why \`.3MF\` Is \`4×\` Smaller Than \`.STL\`

<details class="guide-section-details" open>
<summary class="guide-section-summary"><strong>1. Interactive <code>QEM</code> 3D Mesh Compressor, Nozzle Tolerance &amp; <code>.3MF</code> vs. <code>.STL</code> Lab</strong></summary>

Drop any \`.STL\`, \`.3MF\`, \`.OBJ\`, or \`.PLY\` file below—or click **▶ Replay QEM Collapse** (with **\`0.25×\` Slow-Mo**)—to watch how **Quadric Error Metric (\`QEM\`)** simplification removes redundant triangles while protecting the **Build Plate Datum (\`Z = 0\`)** floor, sharp mechanical creases (\`≥ 35°\`), and your **\`0.40 mm\`** nozzle's physical surface accuracy:

\`\`\`wastage-lab
lab: qem-mesh-compressor
\`\`\`

</details>

<details class="guide-section-details">
<summary class="guide-section-summary"><strong>2. Garland–Heckbert Quadrics (<code>Q_v = Σ A_p p·pᵀ</code>) &amp; <code>0.40 mm</code> Nozzle Sagitta Tolerance</strong></summary>

- **O(1) Plane Quadric Error**: Every vertex accumulates the area-weighted \`4 × 4\` plane matrices \`K_p = p·pᵀ\` of its incident triangles. Collapsing an interior edge on a flat wall gives \`ε(v*) = 0.000 mm\` (lossless), while curved domes stop collapsing when \`ε(v*) > Tolerance_mm\`.
- **Nozzle Resolution Threshold (\`0.05 mm\` / \`0.10%\`)**: Deviations \`≤ 0.05 mm\` sit below XY stepper micro-stepping and molten bead surface tension on a \`0.40 mm\` FDM nozzle, cutting \`55–80%\` of triangles with zero visible change on the printed part.
- **Why \`.3MF\` Beats Binary \`.STL\` by \`3.5× – 5×\`**: Binary \`.STL\` uses \`50 bytes/triangle\` (unindexed raw floats), whereas \`.3MF\` shares unique vertices (\`V ≈ T/2\`) inside a DEFLATE-compressed ZIP container (\`~12.5 bytes/triangle\`).

</details>`,
  },
];
