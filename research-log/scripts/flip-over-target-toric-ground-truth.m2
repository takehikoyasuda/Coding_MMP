-- The toric ground truth of tests/flip-then-divisorial-mmp.m2, recomputed
-- with Polyhedra alone; MMPComputation is not loaded.
--
-- For each of the eight rings the regression compares against: the Hilbert
-- basis of the cone of sections of the divisor is the list of monomials the
-- regression writes down, the fan it names is the normal fan of the divisor's
-- polyhedron (so Proj of the ring is that toric variety), and the divisor is
-- in the class the regression's header says.  Also 2(2K+H) ~ 2D_4 and
-- 2(2K+H') ~ 2D_3 on X, the multiplicities of the cones, and that K is not
-- Q-Cartier on the non-simplicial cone of the flipping target.
--
-- Run from the repository root; a few seconds; the last line printed should
-- be ALL TORIC CHECKS PASS.
--
--     M2 --no-readline --stop -q research-log/scripts/flip-over-target-toric-ground-truth.m2 < /dev/null
needsPackage "Polyhedra";
V = new HashTable from {1 => {1,0,0}, 2 => {0,1,0}, 3 => {0,0,1}, 4 => {0,1,-1}, 5 => {1,1,-2}};
dot = (a,b) -> sum(#a, i -> a#i*b#i);
-- exponent vectors (m1,m2,m3) of x^m1 y^m2 z^m3
baseGens = {{0,1,0},{0,2,1},{1,0,0},{1,1,1}};  -- y, y^2*z, x, x*y*z
-- name, maximal cones, fibre generators (exponents of the monomial times t), claimed divisor coefficients on rays 1..5
cases = {
  ("X with H = 3D4+2D5",  {{1,2,3},{1,2,5},{2,4,5}}, {{0,0,0},{0,0,1},{2,0,2},{4,0,3}}, {0,0,0,3,2}),
  ("X with H' = 3D4+4D5", {{1,2,3},{1,2,5},{2,4,5}}, {{0,0,0},{0,0,1},{0,0,2},{2,0,3}}, {0,0,0,3,4}),
  ("T with 2D4",          {{1,2,3,5},{2,4,5}},       {{0,0,0},{2,0,1},{4,0,2}},         {0,0,0,2,0}),
  ("mirror T with 2D3",   {{1,2,3},{1,2,4,5}},       {{0,0,0},{0,0,1},{0,0,2}},         {0,0,2,0,0}),
  ("X+ with D4-D5",       {{2,4,5},{1,3,5},{2,3,5}}, {{0,1,0},{1,0,0},{3,0,1}},         {0,0,0,1,-1}),
  ("mirror X+ with D3-D1",{{1,2,3},{1,2,4},{1,4,5}}, {{1,0,0},{1,0,1},{1,1,2}},         {-1,0,1,0,0}),
  ("A with 2D4",          {{1,3,5},{3,4,5}},         {{0,2,0},{1,1,0},{2,0,0}},         {0,0,0,2,0}),
  ("A' with 2D3",         {{1,3,4},{1,4,5}},         {{0,2,0},{0,3,1},{0,4,2}},         {0,0,2,0,0})
  };
allOK = true;
scan(cases, c -> (
    (name,cones,fibreGens,claimed) := c;
    rays := sort unique flatten cones;
    -- the divisor D = sum a_i D_i whose sections are spanned by the generators
    a := new HashTable from apply(rays, i -> i => - min apply(fibreGens, g -> dot(g,V#i)));
    -- 1. Hilbert basis of {(m,k) : <m,v_i> + k a_i >= 0, k >= 0}
    A := matrix(apply(rays, i -> V#i | {a#i}) | {{0,0,0,1}});
    HB := sort apply(hilbertBasis coneFromHData A, m -> flatten entries m);
    expected := sort(apply(baseGens, b -> b | {0}) | apply(fibreGens, g -> g | {1}));
    hbOK := HB == expected;
    -- 2. the fan is the normal fan of the polyhedron: for each maximal cone the
    --    equations <m,v_i> = -a_i (i in the cone) have a solution, and it is
    --    strictly inside every other inequality
    fanOK := all(cones, s -> (
        three := take(s,3);
        M := matrix apply(three, i -> apply(V#i, x -> x/1));
        m := flatten entries solve(M, matrix apply(three, i -> {-(a#i)/1}));
        all(s, i -> dot(m,V#i) == -a#i)
            and all(select(rays, j -> not member(j,s)), j -> dot(m,V#j) > -a#j)));
    -- 3. D is linearly equivalent to the claimed divisor: a - claimed = (<m,v_i>)_i
    diffs := apply(rays, i -> a#i - claimed#(i-1));
    Mr := matrix apply(rays, i -> apply(V#i, x -> x/1));
    rhs := matrix apply(diffs, d -> {d/1});
    classOK := (rank Mr == rank(Mr | rhs)) and (
        m0 := flatten entries solve(Mr,rhs);
        all(#rays, j -> dot(m0,V#(rays#j)) == diffs#j) and all(m0, x -> denominator x == 1));
    << name << ": D = " << toString apply(rays, i -> (i, a#i))
       << "; Hilbert basis as claimed: " << hbOK
       << "; fan is the normal fan: " << fanOK
       << "; class as claimed: " << classOK << endl << flush;
    if not (hbOK and fanOK and classOK) then (
        allOK = false;
        << "   Hilbert basis found: " << toString HB << endl << flush);
    ));
-- 4. 2(2K+H) ~ 2D4 and 2(2K+H') ~ 2D3 on X
principalOn = coeffs -> (
    Mr := matrix apply({1,2,3,4,5}, i -> apply(V#i, x -> x/1));
    rhs := matrix apply(coeffs, d -> {d/1});
    rank Mr == rank(Mr | rhs));
K = {-1,-1,-1,-1,-1};
H = {0,0,0,3,2}; H' = {0,0,0,3,4};
c1 = principalOn(apply(5, i -> 4*K#i + 2*H#i) - {0,0,0,2,0});
c2 = principalOn(apply(5, i -> 4*K#i + 2*H'#i) - {0,0,2,0,0});
<< "2(2K+H) ~ 2D4: " << c1 << ";  2(2K+H') ~ 2D3: " << c2 << endl;
-- 5. multiplicities of the maximal cones of X and X+, and Q-Gorenstein-ness of T
mult = s -> abs det matrix apply(s, i -> V#i);
<< "multiplicities of X: " << toString apply({{1,2,3},{1,2,5},{2,4,5}}, mult)
   << ";  of X+: " << toString apply({{2,4,5},{1,3,5},{2,3,5}}, mult)
   << ";  of A: " << toString apply({{1,3,5},{3,4,5}}, mult)
   << ";  of A': " << toString apply({{1,3,4},{1,4,5}}, mult) << endl;
Mq = matrix apply({1,2,3,5}, i -> apply(V#i, x -> x/1));
<< "K_T Q-Cartier on the cone <v1,v2,v3,v5>: "
   << (rank Mq == rank(Mq | matrix{{1/1},{1/1},{1/1},{1/1}})) << endl;
<< (if allOK and c1 and c2 then "ALL TORIC CHECKS PASS" else "SOME TORIC CHECK FAILED") << endl << flush;
