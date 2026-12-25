needsPackage("MMPComputation",FileName=>"MMPComputation.m2");
needsPackage("WeilDivisors");
needsPackage("FlipComputation",
    FileName=>"third_party/flip-computation/FlipComputation.m2");

-- A relative MMP that goes on after a flip.
--
-- Runs in about a minute and a half.
--
-- Every flip in the other regressions is the last step of its program, and for
-- a reason that used to be structural: the only flipping contraction the code
-- could finish was the structure morphism X -> Spec R_0.  Here the relative
-- Picard rank is two, the flipping contraction is a morphism X -> T onto an
-- intermediate target T = Proj W that is projective over Spec R_0, and T is
-- not Q-Gorenstein.  The flip is Algorithm 4 carried out over T
-- (relativeCanonicalModelOverAffineBaseInternal), and it hands the driver a
-- ring to continue from: the program is
--
--     X  - - flip - - >  X+  --- divisorial contraction --->  A,
--
-- and A is a minimal model.
--
-- The threefolds.  In N = Z^3 let
--
--     v1 = (1,0,0),  v2 = (0,1,0),  v3 = (0,0,1),
--     v4 = (0,1,-1), v5 = (1,1,-2).
--
-- The cone sigma = cone(v1,v3,v4,v5) is the cone over a square -- its one
-- circuit is v1 + v4 = v3 + v5 -- so the base Spec R_0 = Spec k[sigma^v cap M]
-- is the ordinary double point p_2 p_3 = p_1 p_4, with its two small
-- resolutions
--
--     A  : {v1,v3,v5}, {v3,v4,v5}      A' : {v1,v3,v4}, {v1,v4,v5}.
--
-- v2 = v3 + v4 lies on the facet <v3,v4> of sigma, and X is the fan
--
--     X  : {v1,v2,v3}, {v1,v2,v5}, {v2,v4,v5}
--
-- of multiplicities 1, 2, 1: one 1/2(1,1,1) point, so X is terminal of index
-- two, and it is projective over Spec R_0 of relative Picard rank two.  Its
-- two interior walls carry the two complete curves of the fibre over the node,
--
--     C1 = <v1,v2>,  2 v3 + v5 = v1 + v2,     K.C1 = -1/2,
--     C2 = <v2,v5>,  v1 + 2 v4 = v2 + v5,     K.C2 = -1/2,
--
-- and each relation has two rays on either side, so *both* extremal rays of X
-- are flipping.  Which one the program takes is decided by the polarization:
-- the first step is that of the MMP with scaling of H, and it contracts the
-- curve on which -K.C / H.C is largest.  (Every later step is taken with the
-- polarization its ring carries.  For the flip that is K plus the pull-back of
-- the polarization of the target, 5K + 2H in terms of the transform of H, so
-- the steps are still those of the MMP with scaling of H and only the
-- thresholds are measured differently: the second one below is 1 against
-- 5K + 2H, which is 1/3 against H.)
--
--     H  = 3 D_4 + 2 D_5:   H.C1 = 1,  H.C2 = 2,   so C1 flips, at t = 1/2;
--     H' = 3 D_4 + 4 D_5:   H'.C1 = 2, H'.C2 = 1,  so C2 flips, at t = 1/2.
--
-- The flip of C1 is the smooth threefold
--
--     X+ : {v2,v4,v5}, {v1,v3,v5}, {v2,v3,v5},
--
-- which is the blow-up of A along the curve of the cone <v3,v4> -- a smooth
-- curve meeting the exceptional curve of A in one point -- since v2 = v3 + v4.
-- So the second step contracts the divisor D_2 back onto that curve, and the
-- program ends on A, where K is trivial.  Read backwards: blow up a small
-- resolution of the node along a line through its exceptional curve, and
-- antiflip the strict transform of that curve; the result is X.
--
-- X has an involution -- v1 <-> v5, v3 <-> v4, v2 fixed -- which exchanges C1
-- and C2, carries H to a divisor linearly equivalent to H', and covers the
-- involution of the node that exchanges A and A'.  So the program of (X,H')
-- is the mirror image: it flips C2 and ends on the other small resolution A'.
-- The two minimal models of X differ by the flop of the node, and both are
-- computed below, each from the ring of X alone.
--
-- All the models are subrings of k[x,y,z,t] sharing the degree-zero part
--
--     R_0 = k[y, y^2*z, x, x*y*z] = k[sigma^v cap M],
--
-- each generated over it by the Hilbert basis of the sections of one divisor,
-- all of whose elements have degree zero or one.
cox = QQ[x,y,z,t];
baseGenerators = {y, y^2*z, x, x*y*z};
relativeModel = (fibreGenerators,letter) -> (
    n := #fibreGenerators;
    S := QQ[p_1 .. p_4, (getSymbol letter)_1 .. (getSymbol letter)_n,
        Degrees => join(toList(4:0),toList(n:1))];
    S/ker map(cox,S,baseGenerators | fibreGenerators));

-- X twice: polarized by H, and by H'.
X = relativeModel({t, z*t, x^2*z^2*t, x^4*z^3*t},"q");
mirrorX = relativeModel({t, z*t, z^2*t, x^2*z^3*t},"q");

-- The models the two programs pass through, each at the polarization the
-- driver arrives with.  The flipping targets are the images of X under
-- 2(2K + H) and 2(2K + H'), that is 2 D_4 and 2 D_3 up to linear equivalence;
-- the flips are polarized by D_4 - D_5 and D_3 - D_1; the minimal models by
-- 2 D_4 on A and 2 D_3 on A'.
groundTruthTarget = relativeModel({t, x^2*z*t, x^4*z^2*t},"w");
groundTruthFlip = relativeModel({y*t, x*t, x^3*z*t},"f");
groundTruthMinimal = relativeModel({y^2*t, x*y*t, x^2*t},"m");
mirrorTarget = relativeModel({t, z*t, z^2*t},"w");
mirrorFlip = relativeModel({x*t, x*z*t, x*y*z^2*t},"f");
mirrorMinimal = relativeModel({y^2*t, y^3*z*t, y^4*z^2*t},"m");

assert(dim X - 1 == 3);
assert(sort flatten degrees X == {0,0,0,0,1,1,1,1});
assert(all({groundTruthTarget,groundTruthFlip,groundTruthMinimal,
    mirrorX,mirrorTarget,mirrorFlip,mirrorMinimal}, R -> dim R - 1 == 3));

irrelevantOf = R -> ideal select(flatten entries vars R, q -> (degree q)#0 > 0);
isSmoothOver = R -> (
    singular := saturate(sub(ideal singularLocus R,R),irrelevantOf R);
    singular == ideal 1_R);
curveDegreeData = value(
    MMPComputation#"private dictionary"#"affineCurveDegreeDataInternal");
canonicalDivisorOf = value(
    MMPComputation#"private dictionary"#"mmpCanonicalDivisorInternal");
curveDegrees = (R,a) -> sort apply(
    curveDegreeData(R,canonicalDivisorOf R,
        (weightedAmpleDivisorData R)#"divisor",a),
    entry -> {entry#"canonicalDegree",entry#"ampleDegree"});

-- X is terminal of index two and K is not nef.  The search finds both
-- complete curves of the fibre, with (2K.C, H.C) = (-1,1) on C1 and (-1,2) on
-- C2: two K-negative curves, and the threshold picks C1.
assert((canonicalIndexData X)#"index" == 2);
assert(not isSmoothOver X);
assert(not (canonicalNefData(X,2))#"nef");
assert(curveDegrees(X,2) == {{-1,1},{-1,2}});
assert(canonicalNefThreshold(X,2) == 1/2);

<< "OK flip then divisorial: X has canonical index 2 over the node, two "
   << "K-negative fibre curves, and threshold 1/2." << endl;

-- The same ring up to a relabelling of the fibre variables.  The base
-- coordinates are held fixed, and here that is the point: A and A' are
-- isomorphic as varieties -- the involution of the node exchanges them -- but
-- not over Spec R_0, and a comparison free to permute p_1,...,p_4 could not
-- tell which of the two a program has reached.
matchesOverBase = (A1,B1) -> (
    ambA := ambient A1;
    ambB := ambient B1;
    if numgens ambA != numgens ambB then return false;
    srcOne := select(flatten entries vars ambA, v -> (degree v)#0 == 1);
    srcZero := select(flatten entries vars ambA, v -> (degree v)#0 == 0);
    tgtOne := select(flatten entries vars ambB, v -> (degree v)#0 == 1);
    tgtZero := select(flatten entries vars ambB, v -> (degree v)#0 == 0);
    if #srcOne != #tgtOne or #srcZero != #tgtZero then return false;
    found := false;
    scan(permutations tgtOne, p1 -> if not found then (
        images := new MutableList from toList(numgens ambA : null);
        scan(#srcOne, i -> images#(index srcOne#i) = p1#i);
        scan(#srcZero, i -> images#(index srcZero#i) = tgtZero#i);
        if (map(ambB,ambA,toList images))(ideal A1) == ideal B1 then
            found = true;
        ));
    found);
assert(not matchesOverBase(groundTruthMinimal,mirrorMinimal));

-- The whole program, from the ring alone.
mmp = threefoldMMPData(X,2);
assert(mmp#"conclusive");
assert(mmp#"terminationType" == "minimal model");
assert(mmp#"numberOfSteps" == 2);
steps = mmp#"steps";
assert(apply(steps, r -> r#"stepType") == {"flipping","divisorial"});
assert(all(steps, r -> r#"stepTypeConclusive"));

-- The first step is the flip, and it is not the structure morphism: the
-- contraction goes to an intermediate target the driver builds, which is the
-- toric T.  It is small -- its exceptional locus is the one curve C1.  (The
-- three section representatives that define it vanish together on a surface,
-- and before affineTargetSmallnessInternal used more than one set of
-- representatives that surface was reported as the exceptional locus.)
flipStep = steps#0;
assert(flipStep#"contractionToRelativeTarget");
assert(not flipStep#"contractionIsStructureMorphism");
assert((flipStep#"contractionData")#"threshold" == 1/2);
assert(flipStep#"contractionIsSmall");
assert((flipStep#"contractionSmallnessData")#"exceptionalDimension" == 1);
flipTarget = (flipStep#"contractionData")#"relativeTargetRing";
assert(matchesOverBase(flipTarget,groundTruthTarget));

-- T is not Q-Gorenstein, so its relative canonical model is constructed and
-- not recognized: the blow-up of T along the canonical ideal itself, m = 1.
-- The target is Proj over the affine base, which is what baseIsProjective
-- records, and K_T fails to be Q-Cartier at exactly one point of T, the image
-- of C1.
flipModel = flipStep#"relativeModelData";
assert(not flipModel#"isIdentity");
assert(flipModel#"baseIsProjective");
assert(flipModel#"baseRing" === flipTarget);
assert(flipModel#"relativeModelMultiplier" == 1);
assert(flipModel#"relativeModelGraph" === null);
assert(dim(flipTarget/flipModel#"nonInvertibleLocus") - 1 == 0);
assert(not (canonicalIndexData(flipTarget,CanonicalIndexSearchLimit=>3))#"conclusive");
flipRing = flipStep#"nextRing";
assert(flipRing === flipModel#"relativeModelRing");
assert(matchesOverBase(flipRing,groundTruthFlip));

-- The inverse rational map T - - > X+ comes with the model: its coordinates
-- are elements of one degree of T's own ring, they satisfy the equations of
-- X+, and they vanish together exactly along the canonical ideal.
inverseMap = flipStep#"inverseRelativeModelData";
assert(flipStep#"inverseRelativeModelRequired");
assert(inverseMap#"sourceRing" === flipTarget);
assert(inverseMap#"targetRing" === flipRing);
assert(inverseMap#"modelRelationsVanish");
assert(inverseMap#"baseLocusCertified");
assert(inverseMap#"degreeScale" == flipModel#"relativeModelDiagonalDegree");

<< "OK flip then divisorial: the first step is a flip over an intermediate "
   << "target that is not Q-Gorenstein, and the flipped model is the "
   << "expected toric X+." << endl;

-- X+ is smooth, K is Cartier on it, and the flipped curve has changed sign:
-- with L = 5K + 2H ~ D_4 - D_5 the polarization of the flipped ring,
-- (K.C, L.C) is (1,1) on it and (-1,1) on the fibre of the divisor D_2.
assert((canonicalIndexData flipRing)#"index" == 1);
assert(isSmoothOver flipRing);
assert(curveDegrees(flipRing,1) == {{-1,1},{1,1}});

-- The second step starts from the ring the flip produced.  It contracts D_2
-- onto a curve of A: not small, exceptional locus a surface, and the target is
-- Q-Gorenstein, so it is its own relative canonical model.
divisorialStep = steps#1;
assert(divisorialStep#"contractionToRelativeTarget");
assert(not divisorialStep#"contractionIsSmall");
assert((divisorialStep#"contractionSmallnessData")#"exceptionalDimension" == 2);
assert((divisorialStep#"relativeModelData")#"isIdentity");
assert((divisorialStep#"contractionData")#"sourceRing" === flipRing);

-- And the program ends on A: the small resolution with exceptional curve
-- <v3,v5>, not the other one.  K is trivial there -- nef, checked the
-- driver's way and again from outside -- and A is smooth.
finalRing = mmp#"finalRing";
assert(finalRing === divisorialStep#"nextRing");
assert(matchesOverBase(finalRing,groundTruthMinimal));
assert(not matchesOverBase(finalRing,mirrorMinimal));
assert((mmp#"finalNefData")#"conclusive");
assert((mmp#"finalNefData")#"nef");
assert((canonicalIndexData finalRing)#"index" == 1);
assert((canonicalNefData(finalRing,1))#"nef");
assert(isSmoothOver finalRing);
assert(curveDegrees(finalRing,1) == {{0,2}});

<< "OK flip then divisorial: threefoldMMPData flips C1, contracts D_2, and "
   << "stops at the small resolution A of the node, a smooth minimal model."
   << endl;

-- The other polarization, the other flip, the other minimal model.
assert((canonicalIndexData mirrorX)#"index" == 2);
assert(curveDegrees(mirrorX,2) == {{-1,1},{-1,2}});
mirrorMMP = threefoldMMPData(mirrorX,2);
assert(mirrorMMP#"conclusive");
assert(mirrorMMP#"terminationType" == "minimal model");
mirrorSteps = mirrorMMP#"steps";
assert(apply(mirrorSteps, r -> r#"stepType") == {"flipping","divisorial"});
assert(mirrorSteps#0#"contractionIsSmall");
assert(not mirrorSteps#1#"contractionIsSmall");
assert(matchesOverBase(
    (mirrorSteps#0#"contractionData")#"relativeTargetRing",mirrorTarget));
assert(matchesOverBase(mirrorSteps#0#"nextRing",mirrorFlip));
assert(matchesOverBase(mirrorMMP#"finalRing",mirrorMinimal));
assert(not matchesOverBase(mirrorMMP#"finalRing",groundTruthMinimal));
assert(isSmoothOver mirrorMMP#"finalRing");
assert((mirrorMMP#"finalNefData")#"nef");

<< "OK flip then divisorial: with the polarization H' the program flips the "
   << "other curve and stops at the other small resolution A' -- the two "
   << "minimal models of X, a flop apart." << endl;

-- The flip does not depend on the canonical divisor the target is given.
--
-- What Algorithm 4 blows up is the ideal of an effective divisor E with
-- O_T(-E) equal to omega_T up to a twist
-- (effectiveAnticanonicalDivisorInternal).  The canonical divisor the package
-- computes on T is anti-effective, so in the program above E = -K and the
-- other case never ran: a K with a positive part, where E = div(g) - K for a
-- homogeneous g vanishing on that part.  It is reached here by moving K in its
-- class up to a twist, K' = K + div(h) for a section h of O_T(1).  Then
-- E' = E + div(g) - div(h), and what follows is forced:
--
--   * the two ideal sheaves differ by a line bundle, so the blow-ups are the
--     same and both of the paper's tests have to pass again;
--
--   * multiplication by h/g carries the degree-e' part of the ideal J' of E'
--     onto the degree-e part of the ideal J of E, e = e' + deg h - deg g.  (A
--     homogeneous element of the fraction field, of degree e >= 0, whose
--     divisor on T is at least E lies in the ring: the ring is normal, and at
--     the one height-one prime that is not on T, the irrelevant ideal, its
--     order is its degree.)  So h * J'_e' = g * J_e as R_0-modules, which is
--     an equality of the ideals the two sides generate, each being generated
--     in a single degree; and the diagonal rings R_0[J'_e'] and R_0[J_e] are
--     the same ring.
--
-- g has degree zero each time, so J'_1 is J_2 up to the factor, and two is one
-- above the largest generator degree of J: the slope that always presents the
-- blow-up, where the program above was able to use the slope one.
privateOf = name -> value(MMPComputation#"private dictionary"#name);
effectiveAnticanonical = privateOf "effectiveAnticanonicalDivisorInternal";
withoutGhostComponents = privateOf "dropIrrelevantComponentsInternal";
coneReesProjection = privateOf "coneReesProjectionInternal";
diagonalSections = privateOf "diagonalSectionsInternal";
targetIrrelevant = (privateOf "affineBaseIrrelevantIdealInternal") flipTarget;
assert(targetIrrelevant == irrelevantOf flipTarget);
targetK = canonicalDivisorOf flipTarget;
assert(all(coefficients targetK, c -> c < 0));
plainAnticanonical = effectiveAnticanonical(targetK,targetIrrelevant);
assert(plainAnticanonical#"twistElement" === null);
assert(plainAnticanonical#"divisor" == -targetK);
plainIdeal = trim ideal plainAnticanonical#"divisor";
assert(plainIdeal == flipModel#"canonicalBlowupIdeal");
assert(max apply(flatten entries gens plainIdeal, f -> (degree f)#0) == 1);
assert(flipModel#"relativeModelDiagonalDegree" == 1);
hyperplaneSections = select(flatten entries vars flipTarget,
    v -> (degree v)#0 == 1);
assert(#hyperplaneSections == 3);
scan(append(hyperplaneSections,hyperplaneSections#0 + hyperplaneSections#2),
    h -> (
    shiftedK := targetK + withoutGhostComponents(divisor h,targetIrrelevant);
    assert(any(coefficients shiftedK, c -> c > 0));
    shifted := effectiveAnticanonical(shiftedK,targetIrrelevant);
    assert(shifted =!= null);
    g := shifted#"twistElement";
    assert(g =!= null and isHomogeneous g and (degree g)#0 == 0);
    shiftedE := shifted#"divisor";
    assert(isEffective shiftedE);
    assert(withoutGhostComponents(divisor g,targetIrrelevant) - shiftedK
        == shiftedE);
    shiftedIdeal := trim ideal shiftedE;
    assert(shiftedIdeal != plainIdeal);
    projection := coneReesProjection(flipTarget,shiftedIdeal);
    assert(isSmallProjection projection);
    assert(isS2Source projection);
    assert(ideal apply(diagonalSections(flipTarget,shiftedIdeal,1), f -> h*f)
        == ideal apply(diagonalSections(flipTarget,plainIdeal,2), f -> g*f));
    ));

<< "OK flip then divisorial: a canonical divisor of the target with a "
   << "positive part gives the same blow-up and the same diagonal ring."
   << endl;

-- The two places where this departs from the affine-base algorithm are both
-- conditions, and this target shows it.
--
-- The irrelevant ideal.  The Rees algebra is formed over the cone Spec W, and
-- with the affine-base irrelevant ideal (u_i) the smallness test is a test of
-- the blow-up of the cone.  That blow-up is not small: over the vertex locus
-- V(W_+), which is a divisor of the cone, it has an exceptional divisor of
-- its own.  With the product ideal (u_i w_j) that component is discarded and
-- the test is the one for the blow-up of T, which is small.
plainProjection = coneReesProjection(flipTarget,plainIdeal);
assert(isSmallProjection plainProjection);
coneBlowup = new B2MProjection from join(
    select(pairs plainProjection, entry -> entry#0 =!= irrelevantIdeal),
    {irrelevantIdeal => ideal plainProjection#fiberVariables});
assert(not isSmallProjection coneBlowup);

-- The slope of the diagonal.  The model is handed on as Proj of R_0[J_e], and
-- for e the largest generator degree d of J the ring is used only with a
-- certificate that its Proj still maps to T.  At m = 1 the certificate holds,
-- which is how the program above came by three coordinates, and the ring is
-- the flip.  At m = 2 the largest degree is again one and the certificate
-- fails, rightly: the three sections of degree one are x^2, x*y and y^2 times
-- a common factor, the ring they generate is normal, and its Proj is not the
-- flip but the small resolution A -- they contract the divisor that the next
-- step of the program contracts.  Normality of the ring cannot tell the two
-- apart.  The model at m = 2 is taken at the slope two instead, one above d,
-- which always embeds the blow-up.
sectionSubalgebra = privateOf "affineSectionSubalgebraInternal";
recoversTarget = privateOf "diagonalRecoversTargetInternal";
ringIsS2 = privateOf "coneIsS2Internal";
plainSections = diagonalSections(flipTarget,plainIdeal,1);
assert(#plainSections == 3);
plainRing = sectionSubalgebra(flipTarget,plainSections,"diagonalCoordinate");
assert(recoversTarget(flipTarget,plainSections,plainRing));
assert(ringIsS2 plainRing);
assert(matchesOverBase(plainRing,groundTruthFlip));
doubledIdeal = trim ideal(2*plainAnticanonical#"divisor");
assert(max apply(flatten entries gens doubledIdeal, f -> (degree f)#0) == 1);
doubledProjection = coneReesProjection(flipTarget,doubledIdeal);
assert(isSmallProjection doubledProjection and isS2Source doubledProjection);
doubledSections = diagonalSections(flipTarget,doubledIdeal,1);
assert(#doubledSections == 3);
doubledRing = sectionSubalgebra(flipTarget,doubledSections,"diagonalCoordinate");
assert(not recoversTarget(flipTarget,doubledSections,doubledRing));
assert(ringIsS2 doubledRing);
assert(matchesOverBase(doubledRing,groundTruthMinimal));
assert(not matchesOverBase(doubledRing,groundTruthFlip));
doubledModel = relativeCanonicalModelFromBaseData(flipTarget,
    RelativeCanonicalMultipliers=>{2});
assert(doubledModel#"conclusive" and not doubledModel#"isIdentity");
assert(doubledModel#"relativeModelMultiplier" == 2);
assert(doubledModel#"relativeModelDiagonalDegree" == 2);
assert(#(doubledModel#"relativeModelSections") == 5);

<< "OK flip then divisorial: the product irrelevant ideal and the "
   << "certificate for the smallest slope are both needed on this target."
   << endl;

-- A verdict on smallness cannot depend on how the morphism is written down:
-- on the order of the sections, on which sections of which multiple are used,
-- or on the presentation of the base.  It did.  The charts of
-- affineTargetSmallnessInternal come from the generators of a colon ideal,
-- and when X is birational to its base some of those have degree zero.  The
-- representatives such a generator gives lie in R_0, the differentials they
-- leave have rank one, and the whole of X came back as the exceptional locus.
-- Whether such a generator was reached before the charts covered X was a
-- matter of the order Macaulay2 listed them in.  For the three sections of the
-- flipping contraction above it was not reached, which is all that made the
-- first step a flip.  Generators of degree zero are now replaced by their
-- products with the fibre coordinates, and every case below failed before.
targetSmallness = privateOf "affineTargetSmallnessInternal";
structureExceptional = privateOf "affineExceptionalIdealInternal";
fibreOf = R -> select(gens R, g -> (degree g)#0 > 0);
flipLocus = radical (flipStep#"contractionSmallnessData")#"exceptionalIdeal";
assert(ring flipLocus === X);

-- The same contraction by two sections instead of three.  q_4 and q_3 have
-- the ratio x^2*z, and the ratios of q_4, q_3, q_2 are its powers, so the two
-- define the same morphism onto the same T, embedded by half the
-- polarization.  In the order q_4, q_3 two of the charts came from degree
-- zero.  The mirror image behaves the same.
qX = fibreOf X;
scan({{qX#3,qX#2},{qX#2,qX#3}}, pair -> (
    answer := targetSmallness(X,pair,3);
    assert(answer#"isSmall");
    assert(answer#"exceptionalDimension" == 1);
    assert(radical answer#"exceptionalIdeal" == flipLocus);
    ));
qMirror = fibreOf mirrorX;
scan({{qMirror#0,qMirror#1},{qMirror#1,qMirror#0}}, pair -> (
    answer := targetSmallness(mirrorX,pair,3);
    assert(answer#"isSmall");
    assert(answer#"exceptionalDimension" == 1);
    ));

-- One section alone maps X onto Spec R_0, and the only multipliers are the
-- section itself and 1, so a chart of degree zero cannot be avoided.  The
-- exceptional locus must be that of the structure morphism, the surface D_2,
-- which affineExceptionalIdealInternal finds by a different criterion.
oneSection = targetSmallness(X,{qX#0},3);
assert(not oneSection#"isSmall");
assert(oneSection#"exceptionalDimension" == 2);
assert(radical oneSection#"exceptionalIdeal" == radical structureExceptional X);

-- The same X with its base presented by five generators, the fifth being the
-- square of the fourth.  The driver finds the same three sections, and with
-- Macaulay2 1.26.06 a generator of degree zero then comes second: the
-- contraction was reported not small, and the program called its first step
-- "mixed".
use cox;
redundantAmbient = QQ[p_1 .. p_5, q_1 .. q_4,
    Degrees => {0,0,0,0,0,1,1,1,1}];
redundantX = redundantAmbient/ker map(cox,redundantAmbient,
    join(baseGenerators,{x^2*y^2*z^2, t, z*t, x^2*z^2*t, x^4*z^3*t}));
redundantContraction = canonicalContractionData(redundantX,2);
assert(redundantContraction#"conclusive");
assert(redundantContraction#"threshold" == 1/2);
assert(#(redundantContraction#"relativeTargetSections") == 3);
redundantSmallness = contractionSmallnessData redundantContraction;
assert(redundantSmallness#"isSmall");
assert(redundantSmallness#"exceptionalDimension" == 1);

-- The smallest instance.  The blow-up of the plane at the origin is Proj of
-- the Rees algebra of (c_1,c_2).  The sections u_1^2, u_1*u_2 map it to
-- itself, so nothing is exceptional; the one section u_1 maps it to the
-- plane, and the exceptional curve is.
blowupOfPlane = QQ[u_1,u_2,c_1,c_2,Degrees=>{1,1,0,0}]/(c_1*u_2-c_2*u_1);
identityOfBlowup = targetSmallness(blowupOfPlane,{u_1^2,u_1*u_2},2);
assert(identityOfBlowup#"exceptionalLocusEmpty");
assert(identityOfBlowup#"exceptionalDimension" == -1);
blowdownOfPlane = targetSmallness(blowupOfPlane,{u_1},2);
assert(not blowdownOfPlane#"isSmall");
assert(blowdownOfPlane#"exceptionalDimension" == 1);

<< "OK flip then divisorial: the smallness verdict is the same for other "
   << "sections of the same contraction and for a redundant presentation of "
   << "the base." << endl;
