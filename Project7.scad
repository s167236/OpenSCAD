$fn = 40;


// =====================================================
// Deterministic noise helpers (seeded for stability)
// =====================================================
seed = 12345;

// small controlled variation
function noise(i) = rands(-1, 1, 1, seed + i)[0];

// controlled offset within a range
function offset(i, size, rough) =
    rands(-size * rough, size * rough, 1, seed + i)[0];


// =====================================================
// CORE ROCK GENERATOR (stable, deterministic)
// =====================================================
module rock(size = 20, roughness = 0.28, fn = 24, id = 0)
{
    rotate([
        noise(id * 3 + 1) * 10,
        noise(id * 3 + 2) * 10,
        noise(id * 3 + 3) * 10
    ])
    scale([
        1 + noise(id * 5 + 1) * 0.15,
        1 + noise(id * 5 + 2) * 0.15,
        1 + noise(id * 5 + 3) * 0.15
    ])
    hull()
    {
        for (i = [0:4])
        {
            translate([
                offset(id * 10 + i, size, roughness),
                offset(id * 10 + i + 1, size, roughness),
                offset(id * 10 + i + 2, size, roughness)
            ])
            sphere(r = size * (0.4 + noise(id * 20 + i) * 0.05), $fn = fn);
        }
    }
}


// =====================================================
// HEAD (structured rock skull)
// =====================================================
module head()
{
    translate([0, 12, 12])
    difference()
    {
        // -------------------------
        // Skull base (stable form)
        // -------------------------
        union()
        {
            // main cranium (rounded block)
            scale([1.05, 0.9, 1.0])
            hull()
            {
                cube([18, 14, 14], center = true);
                translate([0, 0, 4])
                    sphere(9, $fn = 40);
            }

            // jaw structure
            translate([0, 3, -7])
            hull()
            {
                cube([14, 12, 8], center = true);
                translate([0, 0, -2])
                    sphere(6, $fn = 40);
            }

            // cheek mass (gorilla-like structure)
            translate([-8, 2, -2])
            hull()
            {
                cube([6, 10, 10], center = true);
                sphere(5, $fn = 40);
            }

            translate([8, 2, -2])
            hull()
            {
                cube([6, 10, 10], center = true);
                sphere(5, $fn = 40);
            }
        }

        // -------------------------
        // Eye sockets (mirrored)
        // -------------------------
        for (side = [-1, 1])
        {
            translate([side * 4.5, 3, 2])
                sphere(2.6, $fn = 40);
        }

        // -------------------------
        // Brow ridge carve (soft)
        // -------------------------
        translate([0, 5, 4])
        scale([1.4, 0.9, 0.7])
            sphere(4.2, $fn = 40);

        // -------------------------
        // Mouth cavity (organic cut)
        // -------------------------
        translate([0, 8, -2])
        scale([1.3, 0.8, 0.6])
            sphere(4.2, $fn = 40);
    }
}


// =====================================================
// BODY (torso + structural fusion zones)
// =====================================================
module body()
{
    translate([0, 0, 6])
    union()
    {
        // main torso mass
        rock(18, 0.28, 40, 10);
        translate([2, 3, -2]) rock(15, 0.28, 40, 11);
        translate([-2, -3, 1]) rock(15, 0.28, 40, 12);

        // upper torso reinforcement
        translate([0, 5, 6]) rock(13, 0.30, 40, 13);

        // pelvis base
        translate([0, -4, -6]) rock(16, 0.30, 40, 14);

        // -------------------------
        // Neck fusion core (important)
        // -------------------------
        translate([0, 7, 10]) rock(18, 0.22, 40, 200);
        translate([0, 9, 12]) rock(14, 0.25, 40, 201);
        translate([0, 6, 14]) scale([1.2, 0.9, 1.0]) rock(16, 0.25, 40, 202);

        // -------------------------
        // Pelvis fusion core (legs anchor)
        // -------------------------
        translate([0, -4, -8]) rock(24, 0.20, 40, 210);
        translate([4, -4, -8]) rock(20, 0.22, 40, 211);
        translate([-4, -4, -8]) rock(20, 0.22, 40, 212);
    }
}


// =====================================================
// ARM (connected rock chain)
// =====================================================
module arm(side = 1)
{
    translate([side * 10, 6, 9]) rock(16, 0.25, 40, 30);

    translate([side * 14, 8, 7]) rock(12, 0.25, 40, 31);
    translate([side * 18, 10, 4]) rock(11, 0.25, 40, 32);
    translate([side * 22, 13, 0]) rock(11, 0.25, 40, 33);
    translate([side * 26, 16, -6]) rock(10, 0.25, 40, 34);
}


// =====================================================
// LEG (anchored into pelvis core)
// =====================================================
module leg(side = 1)
{
    translate([side * 4, -4, -8]) rock(22, 0.22, 40, 40);
    translate([side * 5, -6, -18]) rock(18, 0.22, 40, 41);
    translate([side * 5, -6, -32]) rock(14, 0.22, 40, 42);
}


// =====================================================
// FINAL CHARACTER ASSEMBLY
// =====================================================
union()
{
    // torso (slightly rotated for posture)
    translate([0, 0, 10])
        rotate([25, 0, 0])
            body();

    // head (embedded into neck fusion zone)
    translate([0, 7, 16])
        rotate([15, 0, 0])
            head();

    // arms (left + right)
    for (side = [-1, 1])
        arm(side);

    // legs (left + right)
    for (side = [-1, 1])
    {
        translate([side * 4, -4, -6])
            rotate([10, 0, 0])
                leg(side);
    }
}