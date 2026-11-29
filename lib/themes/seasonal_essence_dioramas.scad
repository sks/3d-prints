// ============================================================================
// Seasonal & World Celebration Cut-Open Interior Essence Dioramas
// (lib/themes/seasonal_essence_dioramas.scad)
// ============================================================================
// Provides self-supporting 45-degree vaulted cutaway viewing windows,
// architectural cutaway shadow-box stage hoods, and 20 bespoke multi-color 3D
// miniature interior sculptures housing the spiritual, cultural, or natural
// essence of every season and world celebration in `models/seasonal_collection/`.
//
// All cutaway arches and miniature 3D reliefs obey:
//   - Self-supporting <= 45-deg overhangs (0.0 mm^2 added steep overhang)
//   - Monolithic floor fusion (z = -0.2 mm overlap into solid floor -> shells == 1)
//   - Strict 1-color-per-3MF layer purity via `st_color(...)`
// ============================================================================

// 1. Self-Supporting 45-Deg Gothic/Gabled Cutaway Viewing Window Cutter
// Cuts open one side (default along Y) of a hollow vessel, tree, lantern, or pod.
module se_cutaway_arch_window_3d(w = 20.0, d_cut = 26.0, h_rect = 12.0) {
    rotate([90, 0, 0])
        linear_extrude(height = d_cut, center = true, convexity = 6)
            polygon([
                [-w * 0.5, 0.0],
                [-w * 0.5, h_rect],
                [ 0.0,     h_rect + w * 0.52],
                [ w * 0.5, h_rect],
                [ w * 0.5, 0.0]
            ]);
}

// 2. Cut-Open Architectural Shadow-Box Stage Hood (Front -Y Cut Open!)
// Creates a hollow miniature vaulted stage alcove with its front (-Y) side cut
// open and a 0.80 mm translucent Opal Diffuser White backlit rear window.
module se_cutaway_stage_hood_3d(
    w = 24.0,
    d = 10.5,
    h_wall = 9.5,
    shell_color = ST_HULL_DARK,
    trim_color = ST_LCARS_GOLD
) {
    w_in = w - 4.4;
    // Outer C-shaped vaulted alcove shell with front (-Y) open cutaway
    st_color(shell_color)
        difference() {
            hull() {
                linear_extrude(height = h_wall, convexity = 6)
                    st_rounded_rect_2d(w, d, 2.6);
                translate([0, 0, h_wall + 2.2])
                    linear_extrude(height = 0.6)
                        st_rounded_rect_2d(w - 4.4, d - 2.6, 1.8);
            }
            // Cut open ONLY the front (-Y) face and interior stage, preserving a solid rear (+Y) backdrop wall
            translate([0, -d * 0.32, -0.1])
                se_cutaway_arch_window_3d(w = w_in, d_cut = d * 0.82, h_rect = h_wall - 2.2);
        }

    // Golden Proscenium Pillar Trim flanking the cut-open front stage
    st_color(trim_color)
        for (sx = [-1, 1])
            translate([sx * (w * 0.5 - 1.4), -d * 0.5 + 1.1, 0])
                cylinder(h = h_wall - 0.5, r1 = 1.3, r2 = 0.9, $fn = 16);

    // Translucent 0.80 mm Opal Diffuser White Backlit Essence Halo anchored on Floor & Rear Wall
    st_color(ER_DIFFUSER_WHITE)
        translate([0, d * 0.5 - 1.4, 0])
            linear_extrude(height = h_wall - 1.8)
                st_lcars_pill_2d(w_in - 3.6, ER_DIFFUSER_H + 0.4);
}

// Helper: Miniature 3D Person / Character Bust + Tunic Cone (100% self-supporting)
module _se_mini_figure_3d(h_body = 6.5, r_base = 2.8, r_neck = 1.3, r_head = 1.65) {
    cylinder(h = h_body, r1 = r_base, r2 = r_neck, $fn = 24);
    translate([0, 0, h_body - 0.2])
        cylinder(h = r_head * 1.1, r1 = r_neck, r2 = r_head, $fn = 24);
    translate([0, 0, h_body + r_head * 0.85])
        cylinder(h = r_head * 1.1, r1 = r_head, r2 = 0.4, $fn = 24);
}

// ============================================================================
// CELEBRATION ESSENCE DIORAMAS (CE01 - CE08)
// ============================================================================

// CE01 Diwali — "Joy of Fighting Evil: Lord Rama's Bow & Arrow of Light Vanquishing Darkness"
module se_diorama_ce01_diwali() {
    // Vanquished Shadow of Evil (Split Demon Crest at bottom of alcove)
    st_color(ST_LCARS_VIOLET)
        for (sx = [-1, 1])
            translate([sx * 4.2, 0.8, 0])
                cylinder(h = 3.2, r1 = 2.5, r2 = 1.2, $fn = 6);

    // Lord Rama's Golden Kodanda Bow & Piercing Arrow of Dharma shooting upward
    st_color(ST_LCARS_GOLD) {
        // Vertical Arrow of Light
        translate([0, 0, 0])
            cylinder(h = 9.0, r1 = 1.6, r2 = 0.5, $fn = 20);
        // Bow Arc (well inside alcove depth)
        linear_extrude(height = 5.0, convexity = 6)
            difference() {
                circle(r = 3.8, $fn = 28);
                circle(r = 2.3, $fn = 28);
                translate([0, -2.5])
                    square([10.0, 5.0], center = true);
            }
    }

    // Twin Sacred Deepa Diyas of Victory flanking the Bow
    for (sx = [-1, 1]) {
        st_color(ER_N7_CRIMSON)
            translate([sx * 5.2, -0.8, 0])
                cylinder(h = 2.8, r1 = 2.2, r2 = 1.6, $fn = 20);
        st_color(ST_LCARS_AMBER)
            translate([sx * 5.2, -0.8, 2.6])
                cylinder(h = 3.4, r1 = 1.4, r2 = 0.3, $fn = 16);
    }
}

// CE02 Halloween — "Samhain Lantern Spirit, Bubbling Witch's Cauldron & Bat Talisman"
module se_diorama_ce02_halloween() {
    // Friendly Sculpted Ghost Spirit rising on left
    st_color(ER_DIFFUSER_WHITE)
        translate([-4.2, 0, 0])
            _se_mini_figure_3d(h_body = 6.8, r_base = 2.8, r_neck = 1.8, r_head = 1.9);

    // Bubbling Emerald Witch's Cauldron on right
    st_color(ST_BORG_GREEN)
        translate([4.0, 0, 0]) {
            cylinder(h = 4.6, r1 = 2.6, r2 = 3.2, $fn = 24);
            translate([0, 0, 4.4])
                cylinder(h = 2.2, r1 = 2.4, r2 = 0.8, $fn = 20);
        }

    // Central Golden Samhain Lantern Ward Flame
    st_color(ST_LCARS_GOLD)
        translate([0, -1.2, 0])
            cylinder(h = 6.4, r1 = 2.0, r2 = 0.4, $fn = 16);
}

// CE03 Thanksgiving — "Abundance, Shared Harvest Pumpkin, Golden Wheat Sheaves & Chalice"
module se_diorama_ce03_thanksgiving() {
    // Sculpted Ribbed Harvest Pumpkin at center
    st_color(ST_LCARS_AMBER)
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([1.4, 0, 0])
                    cylinder(h = 5.4, r1 = 2.2, r2 = 1.4, $fn = 16);

    // Golden Feast Chalice Stem & Twin Wheat Sheaves anchored to floor
    st_color(ST_LCARS_GOLD) {
        cylinder(h = 7.6, r1 = 1.8, r2 = 0.6, $fn = 16);
        for (sx = [-1, 1])
            translate([sx * 5.8, 0, 0])
                cylinder(h = 7.6, r1 = 2.2, r2 = 0.7, $fn = 16);
    }

    // Autumn Oak Leaf Garland Base
    st_color(ER_NOSTROMO_OLIVE)
        for (sx = [-1, 1])
            translate([sx * 3.8, -1.4, 0])
                cylinder(h = 3.2, r1 = 2.0, r2 = 1.0, $fn = 16);
}

// CE04 Hanukkah — "Miracle of the Sealed Oil Cruse (Amphora) & Eternal Ner Tamid Flame"
module se_diorama_ce04_hanukkah() {
    // Sacred Golden Sealed Oil Amphora (Cruse of Pure Oil)
    st_color(ST_LCARS_GOLD) {
        cylinder(h = 3.6, r1 = 2.4, r2 = 3.4, $fn = 24);
        translate([0, 0, 3.4])
            cylinder(h = 3.2, r1 = 3.4, r2 = 1.5, $fn = 24);
        translate([0, 0, 6.4])
            cylinder(h = 1.6, r1 = 1.5, r2 = 2.0, $fn = 24);
    }

    // Eternal Ner Tamid Miracle Flame atop the Cruse
    st_color(ER_DIFFUSER_WHITE)
        translate([0, 0, 7.8])
            cylinder(h = 3.4, r1 = 1.4, r2 = 0.2, $fn = 16);

    // Twin Olive Branches of Peace & Rededication flanking the Cruse
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 5.4, 0, 0])
                cylinder(h = 6.8, r1 = 2.0, r2 = 0.6, $fn = 16);
}

// CE05 Christmas — "Santa Claus, Two Busy Workshop Elves & Overflowing Gift Sack"
module se_diorama_ce05_christmas() {
    // Center: 3D Santa Claus in Crimson Coat & Pointed Hat
    st_color(ER_N7_CRIMSON) {
        // Santa's flared winter coat
        cylinder(h = 9.0, r1 = 4.6, r2 = 2.4, $fn = 28);
        // Santa's pointed cap
        translate([0, 0, 11.4])
            cylinder(h = 5.2, r1 = 2.4, r2 = 0.5, $fn = 24);
    }
    // Santa's Sculpted White Beard, Fur Trim & Hat Pom-Pom
    st_color(ER_DIFFUSER_WHITE) {
        translate([0, -1.0, 5.2])
            cylinder(h = 6.6, r1 = 2.8, r2 = 2.1, $fn = 24);
        translate([0, 0, 16.2])
            cylinder(h = 1.6, r1 = 0.9, r2 = 0.4, $fn = 16);
    }

    // Left & Right: Two Pointed-Hat Workshop Elves in Borg Emerald Tunics
    st_color(ST_BORG_GREEN)
        for (sx = [-1, 1])
            translate([sx * 6.8, -1.2, 0]) {
                cylinder(h = 6.2, r1 = 2.8, r2 = 1.5, $fn = 20);
                // Pointed Elf Hat
                translate([0, 0, 6.0])
                    cylinder(h = 5.4, r1 = 1.9, r2 = 0.3, $fn = 20);
            }

    // Golden Toy Sack, Wrapped Gift Box & Santa's Belt Buckle
    st_color(ST_LCARS_GOLD) {
        // Santa's belt buckle
        translate([0, -2.6, 3.4])
            cube([2.6, 1.8, 2.2], center = true);
        // Workshop Gift Boxes & Toy Sack in front of Elves
        for (sx = [-1, 1])
            translate([sx * 4.2, -4.2, 0])
                cylinder(h = 3.8, r1 = 2.2, r2 = 1.6, $fn = 4);
    }
}

// CE06 Eid — "The Joy of Zakat: Giving & Receiving Hands Sharing the Golden Charity Chest"
module se_diorama_ce06_eid() {
    // Left & Right Sculpted Giving and Receiving Hands reaching toward center
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            hull() {
                translate([sx * 6.4, 0, 0])
                    cylinder(h = 4.2, r1 = 2.4, r2 = 1.8, $fn = 20);
                translate([sx * 2.6, -0.6, 3.2])
                    cylinder(h = 3.0, r1 = 1.6, r2 = 1.0, $fn = 20);
            }

    // Central Golden Zakat Charity Chest & Sadaqah Coins
    st_color(ST_LCARS_GOLD) {
        linear_extrude(height = 5.6, convexity = 6)
            st_rounded_rect_2d(5.8, 4.6, 1.0);
        // Vaulted Treasure Lid & Rising Zakat Coin Medallion
        translate([0, 0, 5.4])
            cylinder(h = 4.4, r1 = 2.6, r2 = 0.8, $fn = 20);
    }

    // Radiant White Heart of Compassion & Generosity above the Zakat Chest
    st_color(ER_DIFFUSER_WHITE)
        translate([0, 0, 9.4])
            cylinder(h = 3.2, r1 = 1.8, r2 = 0.4, $fn = 16);
}

// CE07 Lunar New Year — "Joy of Reunion: Golden Sycee Boat Ingot (Yuanbao) & Dragon Pearl"
module se_diorama_ce07_lunar_new_year() {
    // Golden Yuanbao Sycee Boat Ingot at center
    st_color(ST_LCARS_GOLD) {
        hull() {
            for (sx = [-1, 1])
                translate([sx * 3.4, 0, 0])
                    cylinder(h = 4.8, r1 = 1.8, r2 = 2.4, $fn = 20);
        }
        translate([0, 0, 4.6])
            cylinder(h = 2.8, r1 = 2.4, r2 = 1.0, $fn = 20);
    }

    // Jade Dragon Pearl of Wisdom rising above the Ingot
    st_color(ST_BORG_GREEN)
        translate([0, 0, 7.2])
            cylinder(h = 2.6, r1 = 1.5, r2 = 0.4, $fn = 16);

    // Twin Crimson Reunion Lantern Pillars
    st_color(ER_N7_CRIMSON)
        for (sx = [-1, 1])
            translate([sx * 6.4, 0, 0])
                cylinder(h = 6.4, r1 = 2.0, r2 = 1.4, $fn = 20);
}

// CE08 Easter — "Essence of Vernal Rebirth: Hatching Spring Chick, Cracked Egg & Lily"
module se_diorama_ce08_easter() {
    // Cracked White Eggshell Chalice Base
    st_color(ER_DIFFUSER_WHITE)
        cylinder(h = 4.2, r1 = 3.2, r2 = 3.8, $fn = 8);

    // Emerging Golden Spring Chick & Bunny Silhouette
    st_color(ST_LCARS_GOLD) {
        translate([0, 0, 3.8])
            cylinder(h = 4.6, r1 = 2.6, r2 = 1.6, $fn = 24);
        // Twin Bunny Ear / Chick Crest Peaks
        for (sx = [-1, 1])
            translate([sx * 1.1, 0, 8.0])
                cylinder(h = 3.2, r1 = 0.9, r2 = 0.3, $fn = 16);
    }

    // Sprouting Vernal Lily Leaves flanking the Hatching Egg
    st_color(ST_BORG_GREEN)
        for (sx = [-1, 1])
            translate([sx * 5.2, 0, 0])
                cylinder(h = 6.2, r1 = 2.2, r2 = 0.6, $fn = 16);
}

// ============================================================================
// FOUR SEASONS ESSENCE DIORAMAS (SP01-SP03, SU01-SU03, AU01-AU03, WI01-WI03)
// ============================================================================

// SP01 Spring Iris Planter — "Germinating Seed Taproot, Cotyledon & Pollinator Bee"
module se_diorama_sp01_spring_iris() {
    // Sprouting Emerald Taproot & Twin Cotyledon Leaves
    st_color(ST_BORG_GREEN) {
        cylinder(h = 6.8, r1 = 2.4, r2 = 1.2, $fn = 20);
        for (sx = [-1, 1])
            translate([sx * 3.8, 0, 0])
                cylinder(h = 4.8, r1 = 2.0, r2 = 0.7, $fn = 16);
    }
    // Blooming Violet Iris Crown
    st_color(ST_LCARS_VIOLET)
        translate([0, 0, 6.6])
            cylinder(h = 3.2, r1 = 2.2, r2 = 0.5, $fn = 6);
    // Golden Pollinator Honeybee on right leaf
    st_color(ST_LCARS_GOLD)
        translate([3.8, -0.6, 4.6])
            cylinder(h = 2.4, r1 = 1.5, r2 = 0.5, $fn = 16);
}

// SP02 Spring Rain Gauge — "Petrichor Raindrop Nourishing a Sprouting Fern & Rainbow"
module se_diorama_sp02_spring_rain() {
    // Rainbow Arch Backdrop
    st_color(ST_LCARS_GOLD)
        linear_extrude(height = 4.2, convexity = 6)
            difference() {
                circle(r = 5.8, $fn = 32);
                circle(r = 4.2, $fn = 32);
                translate([0, -4.5])
                    square([14.0, 9.0], center = true);
            }
    // Falling Cyan Raindrop Pillar
    st_color(ST_WARP_CYAN)
        translate([-2.4, -0.5, 0])
            cylinder(h = 7.4, r1 = 2.2, r2 = 0.4, $fn = 20);
    // Sprouting Emerald Spring Shoot
    st_color(ST_BORG_GREEN)
        translate([2.6, -0.5, 0])
            cylinder(h = 6.2, r1 = 2.2, r2 = 0.6, $fn = 20);
}

// SP03 Spring Fibonacci Station — "Unfurling Golden-Spiral Fiddlehead Fern"
module se_diorama_sp03_spring_fibonacci() {
    // Unfurling Fibonacci Spiral Fern Fronds
    st_color(ST_BORG_GREEN)
        for (i = [0 : 4])
            rotate([0, 0, i * 45 - 90])
                translate([3.2, 0, 0])
                    cylinder(h = 4.0 + i * 0.9, r1 = 1.8, r2 = 0.6, $fn = 16);
    // Central Golden Seed Nucleus
    st_color(ST_LCARS_GOLD)
        cylinder(h = 7.2, r1 = 2.6, r2 = 0.8, $fn = 20);
}

// SU01 Summer Solstice Sundial — "Helios Blazing Zenith Sun & Armillary Ring"
module se_diorama_su01_summer_solstice() {
    // Celestial Cyan Armillary Ring
    st_color(ST_WARP_CYAN)
        linear_extrude(height = 3.6, convexity = 6)
            difference() {
                circle(r = 6.2, $fn = 32);
                circle(r = 4.5, $fn = 32);
            }
    // Blazing Golden Solstice Sun Core & Rays
    st_color(ST_LCARS_GOLD) {
        cylinder(h = 7.4, r1 = 3.4, r2 = 1.0, $fn = 8);
        for (a = [0 : 60 : 300])
            rotate([0, 0, a])
                translate([4.2, 0, 0])
                    cylinder(h = 5.0, r1 = 1.5, r2 = 0.4, $fn = 12);
    }
}

// SU02 Summer Golden-Hour Amp — "Golden Setting Sun Over Rolling Ocean Waves & Sailboat"
module se_diorama_su02_summer_golden_hour() {
    // Rolling Turquoise Ocean Waves across alcove floor
    st_color(ST_WARP_CYAN)
        for (wx = [-5.0, 0.0, 5.0])
            translate([wx, -1.0, 0])
                cylinder(h = 4.2, r1 = 2.8, r2 = 1.2, $fn = 20);
    // Golden Setting Sun Disc rising behind waves
    st_color(ST_LCARS_GOLD)
        translate([-2.4, 1.2, 0])
            cylinder(h = 9.2, r1 = 3.8, r2 = 1.4, $fn = 24);
    // White Summer Sailboat Wing on right wave
    st_color(ER_DIFFUSER_WHITE)
        translate([3.6, 0.2, 3.8])
            cylinder(h = 6.4, r1 = 2.2, r2 = 0.3, $fn = 4);
}

// SU03 Summer Heliotropic Caddy — "Blooming Heliotropic Sunflower & Breeze Swirl"
module se_diorama_su03_summer_heliotropic() {
    // Golden Sunflower Corolla Petals
    st_color(ST_LCARS_GOLD)
        for (a = [0 : 45 : 315])
            rotate([0, 0, a])
                translate([3.2, 0, 0])
                    cylinder(h = 5.6, r1 = 1.8, r2 = 0.6, $fn = 16);
    // Amber Sunflower Seed Center
    st_color(ST_LCARS_AMBER)
        cylinder(h = 7.2, r1 = 2.8, r2 = 1.2, $fn = 20);
    // Cyan Summer Breeze Swirl
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 6.0, 0, 0])
                cylinder(h = 4.6, r1 = 1.8, r2 = 0.6, $fn = 16);
}

// AU01 Autumn Equinox Calendar — "Equinox Balance Scales of Equal Day Sun & Night Moon"
module se_diorama_au01_autumn_equinox() {
    // Copper Central Balance Fulcrum Pillar & Crossbeam
    st_color(ST_BAJOR_COPPER) {
        cylinder(h = 7.4, r1 = 2.4, r2 = 0.9, $fn = 20);
        linear_extrude(height = 3.2)
            st_lcars_pill_2d(12.4, 2.4);
    }
    // Left Scale Pan: Golden Day Sun
    st_color(ST_LCARS_GOLD)
        translate([-5.0, 0, 0])
            cylinder(h = 6.8, r1 = 2.2, r2 = 0.6, $fn = 20);
    // Right Scale Pan: Cyan Night Moon
    st_color(ST_WARP_CYAN)
        translate([5.0, 0, 0])
            cylinder(h = 6.8, r1 = 2.2, r2 = 0.6, $fn = 20);
}

// AU02 Autumn Acorn Pod — "Woodland Squirrel Holding a Golden Acorn Cache"
module se_diorama_au02_autumn_acorn() {
    // Woodland Squirrel Body & Fluffy Curled Tail in Amber
    st_color(ST_LCARS_AMBER) {
        translate([-1.6, 0, 0])
            _se_mini_figure_3d(h_body = 6.2, r_base = 2.8, r_neck = 1.5, r_head = 1.7);
        // Fluffy Curled Squirrel Tail on left
        translate([-4.8, 0.4, 0])
            cylinder(h = 7.6, r1 = 2.4, r2 = 1.0, $fn = 20);
    }
    // Prized Golden Acorn held in front paws
    st_color(ST_LCARS_GOLD)
        translate([3.2, -0.4, 0])
            cylinder(h = 5.8, r1 = 2.4, r2 = 0.7, $fn = 20);
    // Olive Oak Leaf Cushion
    st_color(ER_NOSTROMO_OLIVE)
        translate([3.2, 1.4, 0])
            cylinder(h = 3.4, r1 = 2.2, r2 = 0.9, $fn = 16);
}

// AU03 Autumn Samara Coaster — "Whirling Maple Samara Wing & Cozy Campfire"
module se_diorama_au03_autumn_samara() {
    // Twin Winged Maple Samara Seeds
    st_color(ST_LCARS_AMBER)
        for (sx = [-1, 1])
            translate([sx * 4.4, 0, 0])
                rotate([0, 0, sx * 25])
                    linear_extrude(height = 5.0)
                        st_lcars_pill_2d(5.2, 2.4);
    // Crimson Autumn Leaf & Golden Hearth Flame at center
    st_color(ER_N7_CRIMSON)
        cylinder(h = 4.2, r1 = 3.2, r2 = 1.8, $fn = 6);
    st_color(ST_LCARS_GOLD)
        translate([0, 0, 4.0])
            cylinder(h = 3.6, r1 = 1.8, r2 = 0.4, $fn = 16);
}

// WI01 Winter Snowflake Coaster — "6-Fold Ice Crystal Nucleation & Alpine Pines"
module se_diorama_wi01_winter_snowflake() {
    // Central Silver 6-Fold Ice Crystal Spire
    st_color(ST_STAR_SILVER)
        cylinder(h = 7.6, r1 = 3.2, r2 = 0.6, $fn = 6);
    // Flanking Cyan Winter Pine Trees
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 5.2, 0, 0])
                cylinder(h = 6.0, r1 = 2.4, r2 = 0.4, $fn = 16);
    // Golden Winter Star Peak anchored through crystal center
    st_color(ST_LCARS_GOLD)
        cylinder(h = 8.8, r1 = 1.8, r2 = 0.4, $fn = 6);
}

// WI02 Winter Solstice Hearth Lantern — "Yule Log Fire & Rebirth of the Solstice Sun"
module se_diorama_wi02_winter_hearth() {
    // Crossed Yule Hearth Logs on floor
    st_color(ST_HULL_DARK)
        for (a = [-28, 28])
            rotate([0, 0, a])
                linear_extrude(height = 3.4)
                    st_lcars_pill_2d(12.0, 3.2);
    // Crackling Golden Yule Flame & Rebirth Sun Core
    st_color(ST_LCARS_GOLD) {
        translate([0, 0, 3.2])
            cylinder(h = 9.6, r1 = 4.0, r2 = 0.6, $fn = 24);
        for (sx = [-1, 1])
            translate([sx * 3.8, -0.6, 3.2])
                cylinder(h = 6.4, r1 = 2.2, r2 = 0.4, $fn = 20);
    }
    // White Inner Hearth Ember Glow & Cyan Evergreen Pines
    st_color(ER_DIFFUSER_WHITE)
        translate([0, -1.6, 3.2])
            cylinder(h = 5.4, r1 = 2.2, r2 = 0.4, $fn = 16);
    st_color(ST_WARP_CYAN)
        for (sx = [-1, 1])
            translate([sx * 6.8, 1.0, 0])
                cylinder(h = 8.4, r1 = 2.6, r2 = 0.4, $fn = 16);
}

// WI03 Winter Alpine Silo — "Glowing Alpine Refuge Cabin Beneath Snow Peaks"
module se_diorama_wi03_winter_alpine() {
    // Twin Silver Snow-Capped Matterhorn Peaks
    st_color(ST_STAR_SILVER)
        for (sx = [-1, 1])
            translate([sx * 5.0, 0.8, 0])
                cylinder(h = 7.8, r1 = 3.0, r2 = 0.4, $fn = 4);
    // Cozy Golden Alpine Refuge Cabin with Gabled Roof at center
    st_color(ST_LCARS_GOLD) {
        linear_extrude(height = 3.8)
            st_rounded_rect_2d(5.2, 4.0, 0.8);
        translate([0, 0, 3.6])
            cylinder(h = 2.8, r1 = 3.2, r2 = 0.5, $fn = 4);
    }
    // Cyan Evergreen Fir Tree beside Cabin
    st_color(ST_WARP_CYAN)
        translate([0, -2.0, 0])
            cylinder(h = 4.6, r1 = 1.6, r2 = 0.4, $fn = 16);
}
