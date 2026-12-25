needsPackage("MMPComputation", FileName => "MMPComputation.m2")
monomials4 = QQ[x,y,z,t]
baseGenerators = {y, y^2*z, x, x*y*z}
relativeModel = (fibreGenerators, letter) -> (
    n := #fibreGenerators;
    S := QQ[p_1 .. p_4, (getSymbol letter)_1 .. (getSymbol letter)_n,
        Degrees => join(toList(4:0), toList(n:1))];
    S/ker map(monomials4, S, baseGenerators | fibreGenerators))
X = relativeModel({t, z*t, x^2*z^2*t, x^4*z^3*t}, "q")
ideal X
dim X - 1
singularPoints = R -> saturate(ideal singularLocus R,
    ideal select(gens ambient R, v -> (degree v)#0 > 0))
radical singularPoints X
(canonicalIndexData X)#"index"
(canonicalNefData(X, 2))#"nef"
mmp = threefoldMMPData(X, 2);
mmp#"terminationType"
mmp#"numberOfSteps"
apply(mmp#"steps", r -> r#"stepType")
apply(mmp#"steps", r -> r#"contractionIsSmall")
apply(mmp#"steps", r -> (r#"relativeModelData")#"isIdentity")
flipStep = mmp#"steps"#0;
flipContraction = flipStep#"contractionData";
flipContraction#"threshold"
flipContraction#"contractionType"
flipContraction#"steinFactorizationType"
flipStep#"contractionIsStructureMorphism"
(flipStep#"contractionSmallnessData")#"exceptionalDimension"
T = flipContraction#"relativeTargetRing";
flatten degrees T
sameOverBase = (A, B) -> (
    ambA := ambient A; ambB := ambient B;
    byDegree := amb -> (
        vs := flatten entries vars amb;
        {select(vs, v -> (degree v)#0 == 1), select(vs, v -> (degree v)#0 == 0)});
    src := byDegree ambA; tgt := byDegree ambB;
    #(src#0) == #(tgt#0) and #(src#1) == #(tgt#1) and any(permutations tgt#0,
        relabelled -> (
            images := new MutableList from toList(numgens ambA : null);
            scan(#(src#0), i -> images#(index (src#0)#i) = relabelled#i);
            scan(#(src#1), i -> images#(index (src#1)#i) = (tgt#1)#i);
            (map(ambB, ambA, toList images))(ideal A) == ideal B)))
groundTruthT = relativeModel({t, x^2*z*t, x^4*z^2*t}, "w")
ideal groundTruthT
sameOverBase(T, groundTruthT)
(canonicalIndexData(T, CanonicalIndexSearchLimit => 3))#"conclusive"
flipModel = flipStep#"relativeModelData";
flipModel#"relativeModelType"
flipModel#"relativeModelMultiplier"
flipModel#"canonicalBlowupIdeal"
flipModel#"nonInvertibleLocus"
flipModel#"relativeModelSections"
flipModel#"relativeModelDiagonalCertificate"
(flipStep#"inverseRelativeModelData")#"baseLocusCertified"
flipped = flipStep#"nextRing";
flatten degrees flipped
(canonicalIndexData flipped)#"index"
singularPoints flipped == 1
groundTruthFlip = relativeModel({y*t, x*t, x^3*z*t}, "f")
ideal groundTruthFlip
sameOverBase(flipped, groundTruthFlip)
secondStep = mmp#"steps"#1;
(secondStep#"contractionData")#"threshold"
(secondStep#"contractionSmallnessData")#"exceptionalDimension"
finalRing = mmp#"finalRing";
flatten degrees finalRing
(canonicalIndexData finalRing)#"index"
(canonicalNefData(finalRing, 1))#"nef"
(mmp#"finalNefData")#"witnessType"
singularPoints finalRing == 1
smallResolution = relativeModel({y^2*t, x*y*t, x^2*t}, "m")
ideal smallResolution
otherSmallResolution = relativeModel({y^2*t, y^3*z*t, y^4*z^2*t}, "m")
ideal otherSmallResolution
sameOverBase(finalRing, smallResolution)
sameOverBase(finalRing, otherSmallResolution)
mirrorX = relativeModel({t, z*t, z^2*t, x^2*z^3*t}, "q")
mirrorMMP = threefoldMMPData(mirrorX, 2);
mirrorMMP#"terminationType"
apply(mirrorMMP#"steps", r -> r#"stepType")
(mirrorMMP#"steps"#0#"contractionData")#"threshold"
mirrorT = (mirrorMMP#"steps"#0#"contractionData")#"relativeTargetRing";
(mirrorMMP#"steps"#0#"relativeModelData")#"canonicalBlowupIdeal"
sameOverBase(mirrorMMP#"finalRing", otherSmallResolution)
sameOverBase(mirrorMMP#"finalRing", smallResolution)
