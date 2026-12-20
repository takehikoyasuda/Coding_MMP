needsPackage("MMPComputation", FileName => "MMPComputation.m2")
A5 = QQ[x1,x2,y1,y2,t]
invariantsV = {x2*y1, x1^2*y2, x1*x2*y2, x2^2*y2, t}
V = A5/(x1*y1 - x2^2*y2 - t^2)
dim V
dim(V/ideal(y1, y2))
dim(V/ideal(x1, x2))
radical ideal singularLocus V
quotientModel = (T, baseGenerators, fibreGenerators, letter) -> (
    nb := #baseGenerators; nf := #fibreGenerators;
    S := QQ[p_1 .. p_nb, (getSymbol letter)_1 .. (getSymbol letter)_nf,
        Degrees => join(toList(nb:0), toList(nf:1))];
    S/ker map(T, S, apply(baseGenerators | fibreGenerators, g -> sub(g, T))))
Y = quotientModel(V, invariantsV, {y2, y1^2}, "q")
ideal Y
dim Y - 1
isNormal Y
singularPoints = R -> saturate(ideal singularLocus R,
    ideal select(gens ambient R, v -> (degree v)#0 > 0))
radical singularPoints Y
(canonicalIndexData Y)#"index"
(canonicalNefData(Y, 2))#"nef"
mmp = threefoldMMPData(Y, 2);
mmp#"terminationType"
mmp#"numberOfSteps"
apply(mmp#"steps", r -> r#"stepType")
flipContraction = mmp#"steps"#0#"contractionData";
flipContraction#"threshold"
flipContraction#"contractionType"
flipContraction#"steinFactorizationType"
(mmp#"steps"#0#"contractionSmallnessData")#"isSmall"
(mmp#"steps"#0#"contractionSmallnessData")#"exceptionalDimension"
(mmp#"steps"#0#"contractionSmallnessData")#"fibreCurves"
Z = mmp#"finalRing";
flatten degrees Z
ideal Z
(canonicalIndexData Z)#"index"
(canonicalNefData(Z, 1))#"nef"
(mmp#"finalNefData")#"witnessType"
singularPoints Z == 1
groundTruthZ = quotientModel(V, invariantsV, {x1, x2}, "r")
ideal groundTruthZ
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
sameOverBase(Z, groundTruthZ)
sameOverBase(Y, groundTruthZ)
use A5
invariantsV3 = {x2*y1, x1^3*y2, x1^2*x2*y2, x1*x2^2*y2, x2^3*y2, t}
V3 = A5/(x1*y1 - x2^3*y2 - t^2)
Y3 = quotientModel(V3, invariantsV3, {y2, y1^3}, "q")
radical singularPoints Y3
(canonicalIndexData Y3)#"index"
mmp3 = threefoldMMPData(Y3, 3);
mmp3#"terminationType"
apply(mmp3#"steps", r -> r#"stepType")
(mmp3#"steps"#0#"contractionData")#"threshold"
(mmp3#"steps"#0#"contractionSmallnessData")#"exceptionalDimension"
Z3 = mmp3#"finalRing";
flatten degrees Z3
(canonicalIndexData Z3)#"index"
(canonicalNefData(Z3, 1))#"nef"
groundTruthZ3 = quotientModel(V3, invariantsV3, {x1^2, x1*x2, x2^2}, "r")
sameOverBase(Z3, groundTruthZ3)
X0 = QQ[x,y,z,w,s]/(x*y - z^2 - w^3)
blowup = quotientModel(X0, {x,y,z,w}, {x*s,y*s,z*s,w*s}, "q")
dim blowup - 1
singularPoints blowup == 1
trim sub(ideal blowup, apply(4, i -> (ambient blowup)_i => 0))
(canonicalIndexData blowup)#"index"
(canonicalNefData(blowup, 1))#"nef"
blowupMMP = threefoldMMPData(blowup, 1);
blowupMMP#"terminationType"
apply(blowupMMP#"steps", r -> r#"stepType")
(blowupMMP#"steps"#0#"contractionData")#"threshold"
(blowupMMP#"steps"#0#"contractionSmallnessData")#"exceptionalDimension"
blowupTarget = blowupMMP#"finalRing";
flatten degrees blowupTarget
ideal blowupTarget
(canonicalIndexData blowupTarget)#"index"
radical singularPoints blowupTarget
