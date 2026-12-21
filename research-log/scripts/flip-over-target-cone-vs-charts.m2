-- coneReesProjectionInternal runs FlipComputation's two tests on the Rees
-- algebra over the cone Spec W with the product irrelevant ideal (u_i w_j).
-- The claim is that they then decide smallness of Bl_J(T) --> T and S_2 of
-- Bl_J(T), T = Proj W.  This script decides the same two questions without
-- the cone -- on the affine charts w_j = 1, u_i = 1 of the blow-up -- and
-- compares, on 17 ideals over three targets.  All of "small and S_2", "not
-- small" and "small but not S_2" occur.
--
-- Run from the repository root; about ten seconds; the last line printed
-- should be ALL AGREE.
--
--     M2 --no-readline --stop -q research-log/scripts/flip-over-target-cone-vs-charts.m2 < /dev/null
needsPackage("MMPComputation",FileName=>"MMPComputation.m2");
needsPackage("WeilDivisors");
needsPackage("FlipComputation",
    FileName=>"third_party/flip-computation/FlipComputation.m2");
privateOf = name -> value(MMPComputation#"private dictionary"#name);
coneRees = privateOf "coneReesProjectionInternal";

-- S_2 of an affine domain S/I, on the whole spectrum
affineS2 = (S,I) -> (
    n := codim I;
    M := cokernel generators I;
    all(toList(n+1 .. dim S-1), j -> codim Ext^j(M,S) >= j+2));

-- (small, S2) of Bl_J(T) computed on its affine charts
chartwise = (W,J) -> (
    A := ambient W;
    kk := coefficientRing A;
    vs := flatten entries vars A;
    n := #vs;
    fibreIdx := select(n, i -> (degree vs#i)#0 == 1);
    fs := select(flatten entries gens J, f -> f != 0);
    r := #fs;
    cc := getSymbol "cc"; uu := getSymbol "uu"; tt := getSymbol "tt";
    small := true; s2 := true; charts := 0;
    scan(fibreIdx, j -> (
        T1 := kk(monoid [tt, uu_1 .. uu_r, cc_1 .. cc_n, MonomialOrder => Eliminate 1]);
        S := kk(monoid [uu_1 .. uu_r, cc_1 .. cc_n]);
        cT := take(gens T1,{r+1,r+n});
        phi := map(T1,A,cT);
        IC := phi(ideal W) + ideal(cT#j - 1);
        L := IC + ideal apply(r, i -> (gens T1)#(i+1) - (gens T1)#0 * phi lift(fs#i,A));
        G := selectInSubring(1,gens gb L);
        psi := map(S,T1,{0_S} | gens S);
        rees := ideal psi G;
        us := take(gens S,r); cs := take(gens S,{r,r+n-1});
        Jext := ideal apply(fs, f -> (map(S,A,cs)) lift(f,A));
        scan(r, i -> (
            ID := rees + ideal(us#i - 1);
            if ID != ideal 1_S then (
                charts = charts+1;
                if not affineS2(S,ID) then s2 = false;
                scan(minimalPrimes(ID + Jext), q -> (
                    dq := dim(S/q);
                    img := eliminate(us,q);
                    di := dim(S/(img + ideal us)) ;
                    if di < dq then small = false;
                    ));
                );
            ));
        ));
    (small,s2,charts));

compare = (name,W,J) -> (
    P := coneRees(W,J);
    cone := (isSmallProjection P, isS2Source P);
    ch := chartwise(W,J);
    agree := cone == (ch#0,ch#1);
    << name << ": cone (small,S2) = " << toString cone
       << "; charts (small,S2) = " << toString (ch#0,ch#1)
       << " on " << ch#2 << " charts; " << (if agree then "AGREE" else "DISAGREE") << endl << flush;
    agree);

cox = QQ[x,y,z,t];
baseGenerators = {y, y^2*z, x, x*y*z};
relativeModel = (fibreGenerators,letter) -> (
    n := #fibreGenerators;
    S := QQ[p_1 .. p_4, (getSymbol letter)_1 .. (getSymbol letter)_n,
        Degrees => join(toList(4:0),toList(n:1))];
    S/ker map(cox,S,baseGenerators | fibreGenerators));
results = {};
T = relativeModel({t, x^2*z*t, x^4*z^2*t},"w");
use T;
results = join(results, {
    compare("T, J = I(E) = (w_3,w_2,p_4)", T, ideal(w_3,w_2,p_4)),
    compare("T, J = (w_3,p_4*w_2,p_2*w_2,p_4^2) = I(2E)", T, ideal(w_3,p_4*w_2,p_2*w_2,p_4^2)),
    compare("T, J = (w_3,w_2,p_4,p_3) (prime divisor D_a)", T, ideal(w_3,w_2,p_4,p_3)),
    compare("T, J = (p_1,p_2,p_3,p_4) (fibre over the node)", T, ideal(p_1,p_2,p_3,p_4)),
    compare("T, J = (w_3^2,w_2^2,p_4^2)", T, ideal(w_3^2,w_2^2,p_4^2)),
    compare("T, J = (w_2,w_3)", T, ideal(w_2,w_3)),
    compare("T, J = (w_1,p_1,p_3)", T, ideal(w_1,p_1,p_3)),
    compare("T, J = (w_1*p_1, w_3*p_3, w_2)", T, ideal(w_1*p_1,w_3*p_3,w_2))});
mirrorT = relativeModel({t, z*t, z^2*t},"w");
use mirrorT;
results = join(results, {
    compare("mirror T, J = (w_2,w_1,p_1)", mirrorT, ideal(w_2,w_1,p_1)),
    compare("mirror T, J = (w_1,w_3)", mirrorT, ideal(w_1,w_3))});
-- node x P^1: every combination of outcomes is available here
N = QQ[a,b,c,d,w_1,w_2,Degrees=>{0,0,0,0,1,1}]/ideal(a*b-c*d);
use N;
results = join(results, {
    compare("node x P1, J = (a,c)", N, ideal(a,c)),
    compare("node x P1, J = (a^2,c^2)", N, ideal(a^2,c^2)),
    compare("node x P1, J = (a,b,c,d)", N, ideal(a,b,c,d)),
    compare("node x P1, J = (a^2,b^2,c^2,d^2)", N, ideal(a^2,b^2,c^2,d^2)),
    compare("node x P1, J = (a*w_1,c*w_2)", N, ideal(a*w_1,c*w_2)),
    compare("node x P1, J = (a*w_1,c*w_1,a*w_2^2*b,c*w_2)", N, ideal(a*w_1,c*w_1,a*b*w_2^2,c*w_2)),
    compare("node x P1, J = (a^2*w_1,c^2*w_2,a*c)", N, ideal(a^2*w_1,c^2*w_2,a*c))});
<< #select(results, identity) << " of " << #results << " agree" << endl;
<< (if all(results, identity) then "ALL AGREE" else "SOME DISAGREE") << endl << flush;
