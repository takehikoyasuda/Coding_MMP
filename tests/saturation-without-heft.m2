needsPackage("MMPComputation",FileName=>"MMPComputation.m2");

-- Saturation in a polynomial ring that has no heft vector.
--
-- Runs in a few seconds.
--
-- Over an affine base the ambient ring of X = Proj R has variables of degree
-- zero, the coordinates of the base, and then no heft vector exists.  In such
-- a ring Macaulay2's saturate can return an ideal that is not saturated: for a
-- homogeneous ideal and a homogeneous element of nonzero degree it uses
-- Bayer's strategy, which divides a Groebner basis by the last variable of a
-- reverse lexicographic order, and that is the saturation only for an ideal
-- that is homogeneous in the weights the order compares first.  With a heft
-- vector those weights are the heft-weighted degrees.  Without one they are
-- all one, whatever the degrees are.  MMPComputation.m2 installs a strategy
-- that takes over in exactly that case; the comment where it does so has the
-- details.
--
-- What is asserted here is the answer and not the mechanism, so this file
-- fails in the same way whether the strategy is missing, is no longer
-- consulted by a later Macaulay2, or is wrong.  Every expected value is
-- certified without calling saturate: S is I : f^infinity exactly when S
-- contains I, a power of f carries each generator of S into I, and S : f = S.
-- The first two say S lies between I and the saturation, and the third then
-- makes it the whole of it.  Quotients are computed from syzygies and do not
-- pass through the strategy in question.

isSaturationOf = (S,I,f,k) -> (
    isSubset(I,S)
    and all(flatten entries gens S, g -> (g*f^k) % I == 0)
    and (S : f) == S);

-- 1. The smallest case found.  (a^2-1)*y = (a*x-y) - a*(x-a*y) lies in I, so
-- a^2-1 lies in I : y^infinity; and I, being generated in positive degree,
-- contains no element of degree zero.  Macaulay2 1.26.06 returns I itself.
smallRing = QQ[a,x,y,Degrees=>{0,1,1}];
assert(heft smallRing === null);
smallIdeal = ideal(a*x-y,x-a*y);
assert(isHomogeneous smallIdeal);
assert(((a^2-1)*y) % smallIdeal == 0);
assert((a^2-1) % smallIdeal != 0);
expected = ideal(x-a*y,a^2-1);
assert(isSaturationOf(expected,smallIdeal,y,1));
assert(saturate(smallIdeal,y) == expected);
-- Against an ideal, saturate takes the generators one at a time and intersects.
assert(isSaturationOf(expected,smallIdeal,x,1));
assert(saturate(ideal(a*x-y,x-a*y),ideal(x,y)) == expected);
-- Asking for the generators as they come changes nothing.
assert(saturate(ideal(a*x-y,x-a*y),y,MinimalGenerators=>false) == expected);
print "OK saturation without a heft vector: in QQ[a,x,y] with degrees 0,1,1 the saturation of (a*x-y, x-a*y) by y contains a^2-1.";

-- 2. A ring with a heft vector is left to Macaulay2, and so is an element of
-- degree zero, for which Bayer's strategy was never used.
standardRing = QQ[x0,x1,x2];
assert(saturate(ideal(x0^2*x2,x0*x1*x2),x2) == ideal(x0^2,x0*x1));
weightedRing = QQ[y0,y1,y2,Degrees=>{{0,1},{1,0},{1,1}}];
assert(heft weightedRing =!= null);
assert(saturate(ideal(y0*y1-y2,y1*y2),y1) == ideal(y0,y2));
baseElementIdeal = ideal(a*x,a*y);
assert(saturate(baseElementIdeal,a) == ideal(x,y));
print "OK saturation without a heft vector: rings with a heft vector and elements of degree zero are unchanged.";

-- 3. Where it was noticed: the singular locus of the X of
-- tests/flip-then-divisorial-mmp.m2, taken in the ambient ring.  X has one
-- singular point, the 1/2(1,1,1) point, and Macaulay2 1.26.06 returns an ideal
-- whose radical has a second component, inside V(B).
monomialRing = QQ[u,v,w,s];
ambientX = QQ[p_1 .. p_4, q_1 .. q_4, Degrees => {0,0,0,0,1,1,1,1}];
baseCoordinates = select(gens ambientX, g -> (degree g)#0 == 0);
fibreCoordinates = select(gens ambientX, g -> (degree g)#0 > 0);
X = ambientX/ker map(monomialRing,ambientX,
    {v, v^2*w, u, u*v*w, s, w*s, u^2*w^2*s, u^4*w^3*s});
B = ideal fibreCoordinates;
singularCone = trim ideal singularLocus X;
assert(isHomogeneous singularCone);
singularX = saturate(singularCone,B);
assert(isSubset(singularCone,singularX));
assert(all(flatten entries gens singularX, g -> all(fibreCoordinates,
    f -> any(1..12, k -> (g*f^k) % singularCone == 0))));
assert((singularX : B) == singularX);
assert((baseCoordinates#2)^3 % singularX == 0);
assert(radical singularX == ideal join(baseCoordinates,
    {fibreCoordinates#0,fibreCoordinates#2,fibreCoordinates#3}));
-- A quotient ring was never exposed: the strategies that apply there compute
-- syzygies.  The two answers agree.
assert(sub(singularX,X) == saturate(sub(singularCone,X),sub(B,X)));
print "OK saturation without a heft vector: the singular locus of the flip example's X, saturated in the ambient ring, is the one 1/2(1,1,1) point.";
