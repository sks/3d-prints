// ============================================================================
// Seasonal & World Celebration Cut-Open Organic Essence Dioramas
// (lib/themes/seasonal_essence_dioramas.scad)
// ============================================================================
// Composes from Layer-3 `lib/domains/organic_curves.scad` (Johan Gielis
// Botanical Superformula, Cubic Bezier petals/ribbons, Logarithmic/Golden
// spirals, Catenary/Ogee self-supporting arches, doubly-curved gourd/egg
// vessels, and helically twisted flames) to house the natural, spiritual,
// and cultural essence of every season and world celebration inside a
// cut-open curved grotto alcove.
// ============================================================================

// 1. Self-Supporting Smooth Catenary / Cosine-Ogee Botanical Cutaway Window
module se_cutaway_arch_window_3d(w = 20.0, d_cut = 26.0, h_rect = 10.0) {
    dom_catenary_arch_window_3d(w = w, d_cut = d_cut, h_rect = h_rect, steps = 28);
}

// 2. Curved Shell-Fluted Botanical Grotto Stage Hood (Front -Y Cut Open!)
// Uses a Gielis Superformula 8-lobed organic shell contour and a smooth
// Catenary Botanical Arch opening framed by helically twisted vine pillars.
module se_cutaway_stage_hood_3d(
    w = 24.0,
    d = 10.5,
    h_wall = 9.5,
    shell_color = ST_HULL_DARK,
    trim_color = ST_LCARS_GOLD
) {
    w_in = w - 3.6;
    // Outer doubly-curved Gielis superformula shell grotto with front (-Y) catenary cutaway (1.80 mm Arachne shell walls)
    st_color(shell_color)
        difference() {
            hull() {
                linear_extrude(height = h_wall, convexity = 8)
                    scale([1.0, d / max(1.0, w)])
                        dom_superformula_2d(r = w * 0.5, m = 8, n1 = 1.9, n2 = 1.9, n3 = 1.9, steps = 64);
                translate([0, 0, h_wall + 2.0])
                    linear_extrude(height = 0.6)
                        scale([1.0, (d - 2.2) / max(1.0, w - 3.6)])
                            dom_superformula_2d(r = (w - 3.6) * 0.5, m = 8, n1 = 2.0, n2 = 2.0, n3 = 2.0, steps = 48);
            }
            // Cut open ONLY the front (-Y) face with a smooth Catenary Botanical Arch leaving a 1.85 mm rear wall
            translate([0, -d * 0.24, -0.1])
                se_cutaway_arch_window_3d(w = w_in, d_cut = d * 0.86, h_rect = h_wall - 1.8);
        }

    // Helically Sculpted Organic Vine Pillars flanking the cut-open Catenary Arch
    st_color(trim_color)
        for (sx = [-1, 1])
            translate([sx * (w * 0.5 - 1.6), -d * 0.5 + 1.3, 0])
                dom_organic_flame_spire_3d(r_base = 1.35, h = h_wall - 0.3, twist_deg = sx * 42.0, lobes = 5);

    // Gently Curved Sinusoidal Opal Diffuser White Backlit Essence Halo on Rear Wall
    st_color(ER_DIFFUSER_WHITE)
        translate([0, d * 0.5 - 1.45, 0])
            linear_extrude(height = h_wall - 1.8, convexity = 6)
                dom_bezier_wave_ribbon_2d(span = w_in - 3.8, thickness = ER_DIFFUSER_H + 0.35, amp = 0.45, waves = 1.0);
}

// 3. Swept-Path-Safe Outer Perimeter Diorama Stage Alcove Wrapper
// Asserts that `pos` lies strictly outside any rotary `rotor_r` around `rotor_xy` before
// mounting `se_cutaway_stage_hood_3d` + `children()` at `[pos[0], pos[1], base_h - 0.2]`.
module se_perimeter_stage_alcove_3d(
    pos = [0.0, -55.5],
    base_h = 5.8,
    w = 22.0,
    d = 9.5,
    h_wall = 9.0,
    rotor_xy = [0.0, 0.0],
    rotor_r = 0.0,
    shell_color = ST_HULL_DARK,
    trim_color = ST_LCARS_GOLD
) {
    if (rotor_r > 0) {
        mech_assert_rotary_clearance(
            axle_xy = rotor_xy,
            rotor_r = rotor_r,
            feature_xy = pos,
            feature_r = d * 0.5,
            clearance = 1.0,
            name = "se_cutaway_stage_hood_3d"
        );
    }
    translate([pos[0], pos[1], base_h - 0.2]) {
        se_cutaway_stage_hood_3d(
            w = w,
            d = d,
            h_wall = h_wall,
            shell_color = shell_color,
            trim_color = trim_color
        );
        children();
    }
}

// ============================================================================
// CELEBRATION ESSENCE DIORAMAS (CE01 - CE08) — Curved Organic Sculptures
// ============================================================================

// CE01 Diwali — "Joy of Fighting Evil: Lord Rama's Curved Kodanda Bow &Lotus Diyas"
module se_diorama_ce01_diwali() {
    // Split Vanquished Shadow Waves (Gielis organic fragments at base)
    st_color(ST_LCARS_VIOLET)
        for (sx = [-1, 1])
            translate([sx * 3.8, 0.7, 0])
                dom_organic_flame_spire_3d(r_base = 2.1, h = 3.4, twist_deg = sx * 35.0, lobes = 5);

    // Lord Rama's Curved Kodanda Recurve Bow & Helical Arrow of Dharma
    st_color(ST_LCARS_GOLD) {
        dom_organic_flame_spire_3d(r_base = 1.55, h = 9.0, twist_deg = 48.0, lobes = 4);
        translate([0, 0.3, 0])
            linear_extrude(height = 5.0, convexity = 6)
                dom_bezier_wave_ribbon_2d(span = 8.4, thickness = 1.4, amp = 1.5, waves = 1.0);
    }

    // Twin Blooming Gielis-Lotus Deepa Diyas with Helically Flickering Jyoti Flames
    for (sx = [-1, 1]) {
        st_color(ER_N7_CRIMSON)
            translate([sx * 5.1, -0.8, 0])
                dom_organic_ribbed_vessel_3d(r = 1.9, h = 2.8, lobes = 8, lobe_n1 = 1.5, belly_bulge = 0.35, bands = 3);
        st_color(ST_LCARS_AMBER)
            translate([sx * 5.1, -0.8, 2.5])
                dom_organic_flame_spire_3d(r_base = 1.35, h = 3.5, twist_deg = sx * 55.0, lobes = 3);
    }
}

// CE02 Halloween — "Samhain Flowing Ghost Spirit, Curved Cauldron & Flickering Flame"
module se_diorama_ce02_halloween() {
    // Flowing Bell-Cloaked Samhain Ghost with Wavy Hem
    st_color(ER_DIFFUSER_WHITE)
        translate([-4.2, 0, 0]) {
            linear_extrude(height = 3.2, scale = 0.72, twist = 25.0, slices = 6)
                dom_superformula_2d(r = 2.9, m = 6, n1 = 1.4, n2 = 1.4, n3 = 1.8, steps = 48);
            dom_organic_figure_3d(h_body = 6.6, r_base = 2.6, r_neck = 1.6, r_head = 1.85);
        }

    // Doubly-Curved Belly Witch's Cauldron with Swirling Potion Crest
    st_color(ST_BORG_GREEN)
        translate([4.0, 0, 0]) {
            dom_organic_ribbed_vessel_3d(r = 3.0, h = 4.6, lobes = 10, lobe_n1 = 2.4, belly_bulge = 0.55, bands = 4);
            translate([0, 0, 4.3])
                dom_organic_flame_spire_3d(r_base = 2.2, h = 2.4, twist_deg = 65.0, lobes = 5);
        }

    // Helically Flickering Golden Samhain Lantern Flame
    st_color(ST_LCARS_GOLD)
        translate([0, -1.2, 0])
            dom_organic_flame_spire_3d(r_base = 2.1, h = 6.5, twist_deg = 60.0, lobes = 3);
}

// CE03 Thanksgiving — "Doubly-Curved Harvest Pumpkin, Bezier Wheat Sheaves & Oak Leaves"
module se_diorama_ce03_thanksgiving() {
    // Doubly-Curved 8-Lobed Gielis-Superformula Harvest Pumpkin
    st_color(ST_LCARS_AMBER)
        dom_organic_ribbed_vessel_3d(r = 3.4, h = 5.4, lobes = 8, lobe_n1 = 1.6, lobe_n2 = 1.6, lobe_n3 = 1.6, belly_bulge = 0.65, bands = 4);

    // Curved Pumpkin Vine Stem & Twin Swaying Cubic-Bezier Golden Wheat Sheaves
    st_color(ST_LCARS_GOLD) {
        dom_organic_flame_spire_3d(r_base = 1.7, h = 7.6, twist_deg = 45.0, lobes = 4);
        for (sx = [-1, 1])
            translate([sx * 5.6, 0, 0])
                rotate([0, 0, 90 - sx * 12])
                    linear_extrude(height = 6.8, scale = 0.45, twist = sx * 22.0, slices = 6)
                        dom_bezier_petal_2d(len = 3.8, w = 2.4, sway = sx * 0.7);
    }

    // Curved Cubic-Bezier Autumn Oak Leaves at Base
    st_color(ER_NOSTROMO_OLIVE)
        for (sx = [-1, 1])
            translate([sx * 3.6, -1.3, 0])
                dom_organic_ribbed_vessel_3d(r = 1.9, h = 3.2, lobes = 6, lobe_n1 = 1.4, belly_bulge = 0.3, bands = 3);
}

// CE04 Hanukkah — "Doubly-Curved Sealed Oil Amphora, Twisted Miracle Flame & Bezier Olive Leaves"
module se_diorama_ce04_hanukkah() {
    // Doubly-Curved Classical Golden Olive-Oil Amphora (Cruse)
    st_color(ST_LCARS_GOLD)
        dom_organic_ribbed_vessel_3d(r = 3.2, h = 7.6, lobes = 10, lobe_n1 = 2.2, belly_bulge = 0.75, twist_deg = 18.0, bands = 5);

    // Helically Flickering 8-Day Ner Tamid Miracle Flame
    st_color(ER_DIFFUSER_WHITE)
        translate([0, 0, 7.3])
            dom_organic_flame_spire_3d(r_base = 1.45, h = 3.6, twist_deg = 55.0, lobes = 3);

    // Twin S-Curved Cubic-Bezier Olive Branches of Peace
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 5.2, 0, 0])
                dom_organic_flame_spire_3d(r_base = 2.0, h = 6.8, twist_deg = sx * 40.0, lobes = 4);
}

// CE05 Christmas — "Sculpted Santa Claus, Flowing Beard, Curved-Cap Elves & Plump Toy Sack"
module se_diorama_ce05_christmas() {
    // Center: Sculpted Bell-Coated Santa Claus with Curved Drooping Cap
    st_color(ER_N7_CRIMSON) {
        dom_organic_ribbed_vessel_3d(r = 4.4, h = 9.0, lobes = 8, lobe_n1 = 2.4, belly_bulge = 0.65, bands = 4);
        translate([0, 0, 11.2])
            dom_organic_flame_spire_3d(r_base = 2.45, h = 5.4, twist_deg = 48.0, lobes = 4);
    }
    // Santa's Flowing Wavy Gielis-Superformula Beard & Fluffy Pom-Pom
    st_color(ER_DIFFUSER_WHITE) {
        translate([0, -1.0, 5.0])
            dom_organic_ribbed_vessel_3d(r = 2.75, h = 6.6, lobes = 6, lobe_n1 = 1.5, belly_bulge = 0.45, bands = 4);
        translate([0, 0, 16.0])
            cylinder(h = 1.7, r1 = 0.95, r2 = 0.35, $fn = 20);
    }

    // Left & Right: Two Contoured Workshop Elves with Curved Pointed Elf Caps
    st_color(ST_BORG_GREEN)
        for (sx = [-1, 1])
            translate([sx * 6.8, -1.2, 0]) {
                dom_organic_figure_3d(h_body = 6.0, r_base = 2.75, r_neck = 1.45, r_head = 1.65);
                translate([0, 0, 5.8])
                    dom_organic_flame_spire_3d(r_base = 1.9, h = 5.5, twist_deg = sx * 52.0, lobes = 3);
            }

    // Plump Doubly-Curved Golden Toy Sack & Santa's Buckle
    st_color(ST_LCARS_GOLD) {
        translate([0, -2.6, 3.4])
            cube([2.6, 1.8, 2.2], center = true);
        for (sx = [-1, 1])
            translate([sx * 4.2, -4.2, 0])
                dom_organic_ribbed_vessel_3d(r = 2.1, h = 3.8, lobes = 6, lobe_n1 = 1.8, belly_bulge = 0.4, bands = 3);
    }
}

// CE06 Eid — "The Joy of Zakat: Curved Bezier Giving Hands, Sculpted Charity Vessel & Lotus Heart"
module se_diorama_ce06_eid() {
    // Left & Right Gracefully Curved Giving and Receiving Hands cupping inward
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            hull() {
                translate([sx * 6.2, 0, 0])
                    dom_organic_ribbed_vessel_3d(r = 2.3, h = 4.2, lobes = 6, lobe_n1 = 1.8, belly_bulge = 0.35, bands = 3);
                translate([sx * 2.5, -0.6, 3.0])
                    cylinder(h = 3.2, r1 = 1.65, r2 = 0.95, $fn = 24);
            }

    // Doubly-Curved Golden Zakat Charity Chalice & Rising Coin Medallion
    st_color(ST_LCARS_GOLD) {
        dom_organic_ribbed_vessel_3d(r = 3.2, h = 5.6, lobes = 8, lobe_n1 = 1.9, belly_bulge = 0.55, bands = 4);
        translate([0, 0, 5.3])
            dom_organic_flame_spire_3d(r_base = 2.5, h = 4.4, twist_deg = 40.0, lobes = 6);
    }

    // Blooming Radiant White Lotus Heart of Compassion above the Zakat Chalice
    st_color(ER_DIFFUSER_WHITE)
        translate([0, 0, 9.2])
            dom_organic_flame_spire_3d(r_base = 1.8, h = 3.3, twist_deg = 45.0, lobes = 4);
}

// CE07 Lunar New Year — "Curved Crescent Yuanbao Sycee Ingot, Flaming Dragon Pearl & Lanterns"
module se_diorama_ce07_lunar_new_year() {
    // Curved Crescent-Winged Golden Yuanbao Boat Ingot (Sycee)
    st_color(ST_LCARS_GOLD) {
        linear_extrude(height = 4.8, convexity = 6)
            dom_bezier_wave_ribbon_2d(span = 8.8, thickness = 3.8, amp = 1.2, waves = 1.0);
        translate([0, 0, 4.5])
            dom_organic_ribbed_vessel_3d(r = 2.3, h = 2.9, lobes = 8, lobe_n1 = 2.0, belly_bulge = 0.4, bands = 3);
    }

    // Helically Flaming Jade Dragon Pearl of Wisdom
    st_color(ST_BORG_GREEN)
        translate([0, 0, 7.1])
            dom_organic_flame_spire_3d(r_base = 1.5, h = 2.7, twist_deg = 60.0, lobes = 5);

    // Twin Doubly-Curved Crimson Reunion Lanterns
    st_color(ER_N7_CRIMSON)
        for (sx = [-1, 1])
            translate([sx * 6.2, 0, 0])
                dom_organic_ribbed_vessel_3d(r = 1.95, h = 6.2, lobes = 8, lobe_n1 = 1.7, belly_bulge = 0.45, bands = 4);
}

// CE08 Easter — "Doubly-Curved Eggshell Chalice, Contoured Chick & Bezier Lily Petals"
module se_diorama_ce08_easter() {
    // Doubly-Curved Gielis-Superformula Cracked White Eggshell Chalice
    st_color(ER_DIFFUSER_WHITE)
        dom_organic_ribbed_vessel_3d(r = 3.5, h = 4.2, lobes = 8, lobe_n1 = 1.6, belly_bulge = 0.55, bands = 3);

    // Contoured Emerging Golden Spring Chick & Curved Bunny Ears
    st_color(ST_LCARS_GOLD) {
        translate([0, 0, 3.7])
            dom_organic_figure_3d(h_body = 3.2, r_base = 2.55, r_neck = 1.5, r_head = 1.55);
        for (sx = [-1, 1])
            translate([sx * 1.1, 0, 7.8])
                dom_organic_flame_spire_3d(r_base = 0.9, h = 3.3, twist_deg = sx * 35.0, lobes = 3);
    }

    // S-Curved Cubic-Bezier Sprouting Vernal Lily Petals
    st_color(ST_BORG_GREEN)
        for (sx = [-1, 1])
            translate([sx * 5.2, 0, 0])
                dom_organic_flame_spire_3d(r_base = 2.15, h = 6.2, twist_deg = sx * 48.0, lobes = 3);
}

// ============================================================================
// FOUR SEASONS ESSENCE DIORAMAS (SP01-SP03, SU01-SU03, AU01-AU03, WI01-WI03)
// ============================================================================

// SP01 Spring Iris Planter — "Curved Cotyledon Leaves, Blooming Gielis Iris Bud & Honeybee"
module se_diorama_sp01_spring_iris() {
    st_color(ST_BORG_GREEN) {
        dom_organic_flame_spire_3d(r_base = 2.35, h = 6.8, twist_deg = 40.0, lobes = 4);
        for (sx = [-1, 1])
            translate([sx * 3.8, 0, 0])
                dom_organic_flame_spire_3d(r_base = 1.95, h = 4.8, twist_deg = sx * 50.0, lobes = 3);
    }
    st_color(ST_LCARS_VIOLET)
        translate([0, 0, 6.5])
            dom_organic_flame_spire_3d(r_base = 2.2, h = 3.3, twist_deg = 36.0, lobes = 6);
    st_color(ST_LCARS_GOLD)
        translate([3.8, -0.6, 4.5])
            dom_organic_ribbed_vessel_3d(r = 1.45, h = 2.4, lobes = 6, lobe_n1 = 2.0, belly_bulge = 0.3, bands = 3);
}

// SP02 Spring Rain Gauge — "Curved Rainbow Ribbon, Helical Raindrop & Unfurling Fern"
module se_diorama_sp02_spring_rain() {
    st_color(ST_LCARS_GOLD)
        translate([0, 0.4, 0])
            linear_extrude(height = 4.2, convexity = 6)
                dom_bezier_wave_ribbon_2d(span = 9.6, thickness = 1.5, amp = 1.6, waves = 1.0);
    st_color(ST_WARP_CYAN)
        translate([-2.4, -0.5, 0])
            dom_organic_flame_spire_3d(r_base = 2.15, h = 7.4, twist_deg = 45.0, lobes = 4);
    st_color(ST_BORG_GREEN)
        translate([2.6, -0.5, 0])
            dom_organic_flame_spire_3d(r_base = 2.15, h = 6.2, twist_deg = -55.0, lobes = 3);
}

// SP03 Spring Fibonacci Station — "True Logarithmic-Spiral Fiddlehead Fern & Gielis Seed"
module se_diorama_sp03_spring_fibonacci() {
    // True Golden Logarithmic-Spiral Fiddlehead Fern Coil + Fronds
    st_color(ST_BORG_GREEN) {
        linear_extrude(height = 4.4, convexity = 8)
            dom_logarithmic_spiral_2d(r_start = 1.8, growth = 0.0044, max_ang = 250.0, thickness = 1.8, steps = 32);
        for (i = [0 : 4])
            rotate([0, 0, i * 45 - 90])
                translate([3.2, 0, 0])
                    dom_organic_flame_spire_3d(r_base = 1.75, h = 4.0 + i * 0.9, twist_deg = 42.0, lobes = 3);
    }
    st_color(ST_LCARS_GOLD)
        dom_organic_ribbed_vessel_3d(r = 2.4, h = 7.0, lobes = 8, lobe_n1 = 1.8, belly_bulge = 0.45, bands = 4);
}

// SU01 Summer Solstice Sundial — "Wavy 8-Petal Gielis Helios Sun & Curved Armillary"
module se_diorama_su01_summer_solstice() {
    st_color(ST_WARP_CYAN)
        linear_extrude(height = 3.6, convexity = 6)
            difference() {
                dom_superformula_2d(r = 6.1, m = 8, n1 = 1.8, n2 = 1.8, n3 = 1.8, steps = 48);
                circle(r = 4.4, $fn = 36);
            }
    st_color(ST_LCARS_GOLD) {
        dom_organic_flame_spire_3d(r_base = 3.4, h = 7.4, twist_deg = 36.0, lobes = 8);
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([4.1, 0, 0])
                    dom_organic_flame_spire_3d(r_base = 1.45, h = 5.0, twist_deg = 30.0, lobes = 4);
    }
}

// SU02 Summer Golden-Hour Amp — "Sinusoidal Rolling Ocean Waves, Setting Sun & Billowed Sail"
module se_diorama_su02_summer_golden_hour() {
    // Flowing Sinusoidal Turquoise Ocean Wave Crest
    st_color(ST_WARP_CYAN)
        translate([0, -1.0, 0])
            linear_extrude(height = 4.2, convexity = 6)
                dom_bezier_wave_ribbon_2d(span = 12.6, thickness = 3.2, amp = 1.35, waves = 1.5);
    // Doubly-Curved Golden Setting Sun Dome
    st_color(ST_LCARS_GOLD)
        translate([-2.4, 1.2, 0])
            dom_organic_ribbed_vessel_3d(r = 3.6, h = 9.0, lobes = 10, lobe_n1 = 1.9, belly_bulge = 0.6, bands = 4);
    // Curved Billowing Summer Sailboat Wing
    st_color(ER_DIFFUSER_WHITE)
        translate([3.5, -0.4, 3.8])
            dom_organic_flame_spire_3d(r_base = 2.1, h = 6.2, twist_deg = 38.0, lobes = 3);
}

// SU03 Summer Heliotropic Caddy — "Gielis 12-Petal Blooming Sunflower & Logarithmic Breeze"
module se_diorama_su03_summer_heliotropic() {
    // Gielis-Superformula 12-Petal Golden Sunflower Corolla
    st_color(ST_LCARS_GOLD)
        linear_extrude(height = 5.4, scale = 0.45, twist = 24.0, slices = 8, convexity = 8)
            dom_superformula_2d(r = 5.0, m = 12, n1 = 0.9, n2 = 1.4, n3 = 1.8, steps = 72);
    // Doubly-Curved Amber Seed Disc Center
    st_color(ST_LCARS_AMBER)
        dom_organic_ribbed_vessel_3d(r = 2.6, h = 7.2, lobes = 8, lobe_n1 = 2.0, belly_bulge = 0.45, bands = 4);
    // Swirling Cyan Zephyr Breeze Spirals
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 5.8, 0, 0])
                dom_organic_flame_spire_3d(r_base = 1.75, h = 4.6, twist_deg = sx * 60.0, lobes = 4);
}

// AU01 Autumn Equinox Calendar — "S-Curved Balance Scale Weighing Golden Sun & Crescent Moon"
module se_diorama_au01_autumn_equinox() {
    st_color(ST_BAJOR_COPPER) {
        dom_organic_flame_spire_3d(r_base = 2.35, h = 7.4, twist_deg = 30.0, lobes = 6);
        linear_extrude(height = 3.2, convexity = 6)
            dom_bezier_wave_ribbon_2d(span = 12.2, thickness = 2.4, amp = 0.9, waves = 1.0);
    }
    st_color(ST_LCARS_GOLD)
        translate([-5.0, 0, 0])
            dom_organic_flame_spire_3d(r_base = 2.15, h = 6.8, twist_deg = 40.0, lobes = 8);
    st_color(ST_WARP_CYAN)
        translate([5.0, 0, 0])
            dom_organic_flame_spire_3d(r_base = 2.15, h = 6.8, twist_deg = -40.0, lobes = 4);
}

// AU02 Autumn Acorn Pod — "Contoured Woodland Squirrel with Logarithmic-Spiral Tail & Acorn"
module se_diorama_au02_autumn_acorn() {
    // Contoured Woodland Squirrel + Logarithmic-Spiral Curled Fluffy Tail
    st_color(ST_LCARS_AMBER) {
        translate([-1.6, 0, 0])
            dom_organic_figure_3d(h_body = 6.2, r_base = 2.75, r_neck = 1.45, r_head = 1.7);
        translate([-4.8, 0.4, 0])
            dom_organic_flame_spire_3d(r_base = 2.4, h = 7.6, twist_deg = 65.0, lobes = 5);
    }
    // Doubly-Curved Prized Golden Acorn Nut
    st_color(ST_LCARS_GOLD)
        translate([3.2, -0.4, 0])
            dom_organic_ribbed_vessel_3d(r = 2.3, h = 5.8, lobes = 8, lobe_n1 = 1.9, belly_bulge = 0.45, bands = 4);
    // Scalloped Olive Oak Leaf Cushion
    st_color(ER_NOSTROMO_OLIVE)
        translate([3.2, 1.4, 0])
            dom_organic_ribbed_vessel_3d(r = 2.1, h = 3.4, lobes = 6, lobe_n1 = 1.4, belly_bulge = 0.35, bands = 3);
}

// AU03 Autumn Samara Coaster — "S-Curved Cubic-Bezier Maple Samara Wings & Twisted Campfire"
module se_diorama_au03_autumn_samara() {
    // Twin S-Curved Cubic-Bezier Winged Maple Samara Seeds
    st_color(ST_LCARS_AMBER)
        for (sx = [-1, 1])
            translate([sx * 2.2, -0.4, 0])
                rotate([0, 0, 90 - sx * 28])
                    linear_extrude(height = 4.8, scale = 0.65, twist = sx * 25.0, slices = 6)
                        dom_bezier_petal_2d(len = 4.6, w = 2.4, sway = sx * 0.9);
    // Gielis-Superformula Crimson Maple Leaf & Helically Twisted Hearth Flame
    st_color(ER_N7_CRIMSON)
        dom_organic_ribbed_vessel_3d(r = 3.1, h = 4.2, lobes = 6, lobe_n1 = 1.3, belly_bulge = 0.4, bands = 3);
    st_color(ST_LCARS_GOLD)
        translate([0, 0, 3.9])
            dom_organic_flame_spire_3d(r_base = 1.85, h = 3.7, twist_deg = 58.0, lobes = 3);
}

// WI01 Winter Snowflake Coaster — "Gielis 6-Fold Dendritic Ice Crystal & Scalloped Pines"
module se_diorama_wi01_winter_snowflake() {
    // Gielis-Superformula 6-Fold Silver Ice Crystal Spire
    st_color(ST_STAR_SILVER)
        dom_organic_flame_spire_3d(r_base = 3.3, h = 7.6, twist_deg = 30.0, lobes = 6);
    // Scalloped Cyan Winter Pine Trees
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 5.2, 0, 0])
                dom_organic_flame_spire_3d(r_base = 2.35, h = 6.0, twist_deg = sx * 36.0, lobes = 6);
    // Golden Winter Star Core anchored through crystal center
    st_color(ST_LCARS_GOLD)
        dom_organic_flame_spire_3d(r_base = 1.8, h = 8.8, twist_deg = -30.0, lobes = 6);
}

// WI02 Winter Solstice Hearth Lantern — "Curved Yule Logs & 3 Helically Flickering Hearth Flames"
module se_diorama_wi02_winter_hearth() {
    // Curved Crossed Yule Hearth Logs
    st_color(ST_HULL_DARK)
        linear_extrude(height = 3.4, convexity = 6)
            for (a = [-26, 26])
                rotate([0, 0, a])
                    dom_bezier_wave_ribbon_2d(span = 11.8, thickness = 3.1, amp = 0.65, waves = 1.0);
    // 3 Helically Flickering Golden Yule Flames
    st_color(ST_LCARS_GOLD) {
        translate([0, 0, 3.1])
            dom_organic_flame_spire_3d(r_base = 3.9, h = 9.6, twist_deg = 65.0, lobes = 4);
        for (sx = [-1, 1])
            translate([sx * 3.7, -0.6, 3.1])
                dom_organic_flame_spire_3d(r_base = 2.2, h = 6.4, twist_deg = sx * 55.0, lobes = 3);
    }
    // Inner White Hearth Ember Spire & Scalloped Cyan Evergreen Pines
    st_color(ER_DIFFUSER_WHITE)
        translate([0, -1.5, 3.1])
            dom_organic_flame_spire_3d(r_base = 2.15, h = 5.4, twist_deg = -50.0, lobes = 3);
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 6.6, 1.0, 0])
                dom_organic_flame_spire_3d(r_base = 2.55, h = 8.4, twist_deg = sx * 42.0, lobes = 6);
}

// WI03 Winter Alpine Silo — "Curved Alpine Summits, Catenary-Roofed Refuge Cabin & Fir"
module se_diorama_wi03_winter_alpine() {
    // Twin Helically Fluted Silver Snow-Capped Alpine Peaks
    st_color(ST_STAR_SILVER)
        for (sx = [-1, 1])
            translate([sx * 4.9, 0.8, 0])
                dom_organic_flame_spire_3d(r_base = 2.95, h = 7.8, twist_deg = sx * 28.0, lobes = 5);
    // Cozy Golden Alpine Refuge Cabin with Curved Gielis Chalet Roof
    st_color(ST_LCARS_GOLD) {
        dom_organic_ribbed_vessel_3d(r = 2.6, h = 6.2, lobes = 6, lobe_n1 = 1.7, belly_bulge = 0.45, bands = 4);
    }
    // Scalloped Cyan Evergreen Fir Tree beside Cabin
    st_color(ST_WARP_CYAN)
        translate([0, -2.0, 0])
            dom_organic_flame_spire_3d(r_base = 1.65, h = 4.6, twist_deg = 45.0, lobes = 5);
}
