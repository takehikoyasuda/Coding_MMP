-- The statements relativeCanonicalModelOverAffineBaseInternal relies on when
-- it hands a blow-up on as Proj of R' = R_0[J_e], checked on ten ideals: for
-- d the largest generator degree of J,
--
--   (1) (J^k)_{ke} = (J_e)^k for e >= d;
--   (2) at the slopes d+1 and d+2 the certificate that Proj R' - - > T is a
--       morphism holds whatever J is, while at the slope d it holds for some
--       ideals and fails for others;
--   (3) when the blow-up is normal, S_2 of the ring R' (coneIsS2Internal)
--       agrees with Macaulay2's isNormal.
--
-- Run from the repository root; about three minutes, nearly all of it
-- isNormal; the last line printed should be ALL DIAGONAL CHECKS PASS.
--
--     M2 --no-readline --stop -q research-log/scripts/flip-over-target-diagonal-checks.m2 < /dev/null
needsPackage("MMPComputation",FileName=>"MMPComputation.m2");
needsPackage("WeilDivisors");
needsPackage("FlipComputation",
    FileName=>"third_party/flip-computation/FlipComputation.m2");
privateOf = name -> value(MMPComputation#"private dictionary"#name);
sectionsOf = privateOf "diagonalSectionsInternal";
subalgebra = privateOf "affineSectionSubalgebraInternal";
recovers = privateOf "diagonalRecoversTargetInternal";
ringS2 = privateOf "coneIsS2Internal";
coneRees = privateOf "coneReesProjectionInternal";
allOK = true;
checkDiagonal = (name,W,J) -> (
    gensJ := select(flatten entries gens J, f -> f != 0);
    d := max apply(gensJ, f -> (degree f)#0);
    powerOK := all({(2,max(d,1)),(2,d+1),(3,d+1)}, ke -> (
        (k,e) := ke;
        ideal sectionsOf(W,J^k,k*e) == (ideal sectionsOf(W,J,e))^k));
    aboveOK := all({d+1,d+2}, e -> (
        secs := sectionsOf(W,J,e);
        recovers(W,secs,subalgebra(W,secs,"dg"))));
    atD := if d >= 1 then (
        secs := sectionsOf(W,J,d);
        recovers(W,secs,subalgebra(W,secs,"dg"))) else "n/a";
    P := coneRees(W,J);
    normalBlowup := isSmallProjection P and isS2Source P;
    normalityNote := if not normalBlowup then "blow-up not normal, skipped" else (
        slopes := select({d,d+1}, e -> e >= 1 and (e > d or atD === true));
        concatenate apply(slopes, e -> (
            secs := sectionsOf(W,J,e);
            R1 := subalgebra(W,secs,"dg");
            a := ringS2 R1;
            b := if numgens R1 <= 9 then isNormal R1 else "skipped";
            if b =!= "skipped" and a =!= b then allOK = false;
            " e=" | toString e | ": S2 " | toString a | ", isNormal " | toString b | ";")));
    if not (powerOK and aboveOK) then allOK = false;
    << name << ": d = " << d << "; (J^k)_{ke} = (J_e)^k: " << powerOK
       << "; certificate at d+1, d+2: " << aboveOK << "; at d: " << toString atD
       << "; ring normality:" << normalityNote << endl << flush;
    );
cox = QQ[x,y,z,t];
baseGenerators = {y, y^2*z, x, x*y*z};
relativeModel = (fibreGenerators,letter) -> (
    n := #fibreGenerators;
    S := QQ[p_1 .. p_4, (getSymbol letter)_1 .. (getSymbol letter)_n,
        Degrees => join(toList(4:0),toList(n:1))];
    S/ker map(cox,S,baseGenerators | fibreGenerators));
T = relativeModel({t, x^2*z*t, x^4*z^2*t},"w");
use T;
checkDiagonal("T, I(E)", T, ideal(w_3,w_2,p_4));
checkDiagonal("T, I(2E)", T, ideal(w_3,p_4*w_2,p_2*w_2,p_4^2));
checkDiagonal("T, (w_2,w_3)", T, ideal(w_2,w_3));
checkDiagonal("T, (w_3,w_2,p_4,p_3)", T, ideal(w_3,w_2,p_4,p_3));
checkDiagonal("T, (w_3^2,w_2^2,p_4^2)", T, ideal(w_3^2,w_2^2,p_4^2));
checkDiagonal("T, (w_1*p_1,w_3*p_3,w_2)", T, ideal(w_1*p_1,w_3*p_3,w_2));
mirrorT = relativeModel({t, z*t, z^2*t},"w");
use mirrorT;
checkDiagonal("mirror T, (w_2,w_1,p_1)", mirrorT, ideal(w_2,w_1,p_1));
N = QQ[a,b,c,d,w_1,w_2,Degrees=>{0,0,0,0,1,1}]/ideal(a*b-c*d);
use N;
checkDiagonal("node x P1, (a,c)", N, ideal(a,c));
checkDiagonal("node x P1, (a*w_1,c*w_2)", N, ideal(a*w_1,c*w_2));
checkDiagonal("node x P1, (a^2*w_1,c^2*w_2,a*c)", N, ideal(a^2*w_1,c^2*w_2,a*c));
<< (if allOK then "ALL DIAGONAL CHECKS PASS" else "SOME DIAGONAL CHECK FAILED") << endl << flush;
