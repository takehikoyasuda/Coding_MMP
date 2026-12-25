# Implementation status

Baseline recorded on 2026-08-12 with Macaulay2 1.26.06.

## Pinned sources

| Component | Commit at import | Upstream branch at import | Pinned now |
| --- | --- | --- | --- |
| `SteinFactorizationM2` | `321135a` | `fix/paper-stein-graph` | `1bd65c4` on `main` |
| `flip-computation` | `ddfe5b9` | `fix/m2-1.26-weil-divisors` | `e4e9ac1` on `main` |

Both import branches have since been merged into their repository's `main`,
which is what the submodules follow.  The last column is as of 2026-12-20;
`make status` prints the commits a checkout actually has.

The paper itself (Takehiko Yasuda, *An algorithm for the minimal model
program in dimension three*, [arXiv:2603.13703](https://arxiv.org/abs/2603.13703))
is developed in a separate, private repository and is not pinned here as a
submodule.

The source repositories had the following local state at import time:

- the imported Stein and flip source trees had no uncommitted files;
- the original Stein source was on `codex/manual-revision-independent`; the
  corrected graph implementation was developed on `fix/paper-stein-graph` and
  has since been merged into `main`.

## Paper-to-code map

| Paper construction | Current implementation | Status |
| --- | --- | --- |
| Bigraded global Hom | `bigradedGlobalHomData` | prototype; standard tests pass |
| Stein coordinate algebra | `steinHomData`, `steinCoordinateAlgebra` | prototype; standard tests pass |
| Graph of the connected-fibre map | `directSteinGraph` | corrected kernel construction; standard tests pass |
| Relative canonical model / flip | `computeRelativeCanonicalModel` | prototype; all 13 tests and four examples pass |
| Canonical divisor and canonical ideal | `mmpCanonicalDivisorInternal`, `canonicalIdealSeedDataInternal`, `noetherCanonicalIdealSeedInternal` | `canonicalDivisor` from `WeilDivisors` by default; past codimension 12 a Noether-normalization route with a fallback to it (see below) |
| Cartier index of the canonical divisor | `canonicalIndexData` | searches `m` up to `CanonicalIndexSearchLimit`; the cheap certificates are read as sufficient conditions only (see below) |
| Nefness of the canonical divisor | `canonicalNefData`, `isCanonicalNef` | initial implementation; P3 and quintic regressions pass |
| Nef threshold | `canonicalNefThresholdData`, `canonicalNefThreshold` | small-multiple BPF and negative-curve fast paths plus effective fallback; P3 regression passes |
| Extremal contraction | `canonicalContractionAtThresholdData`, `canonicalContractionData` | initial implementation; P3 point and Segre P1xP2 fibre contractions pass |
| Contraction type | `contractionTypeData` and classification fields on contraction results | P3/point and Segre are fibre type; blow-up of a line is birational |
| Graph representation | `mmpGraphMorphism`, `GraphMorphism` | complete-linear-system, Stein contraction, and relative-model graphs share one representation |
| Relative canonical model | `relativeCanonicalModelFromBaseData`, `relativeCanonicalModelData` | P3 identity and projective toric flip regressions pass; over a target that is itself projective over an affine base the model is a certified diagonal of the canonical blow-up (see below) |
| Relative-model isomorphism | `relativeCanonicalModelIsomorphismData` | certified by the saturated non-locally-free locus of the canonical blow-up ideal |
| Inverse relative-model rational map | `relativeModelInverseRationalMapData` | explicit Segre/Rees coordinates; toric flip equations and base locus certified; over a target projective over an affine base, the model's own generating sections with the same base-locus certificate |
| Weighted relative-model graph | `b2mDiagonalData`, `b2mToGraphMorphism` | skew Rees degrees use an interior positive diagonal; weighted toric flip passes end to end |
| Contraction smallness | `contractionGraphSmallnessData`, `contractionSmallnessData` | exterior-power criterion audited; blow-up divisor, ODP small resolution, and identity regressions pass; onto an intermediate target over an affine base the relative differentials are read chart by chart (see below) |
| MMP step records | `mmpStepRecordData` | graph-preserving divisorial/flipping/mixed records with automatic smallness |
| Top-level threefold MMP loop | `threefoldMMPData` | P3 K-negative-fibration, quintic minimal-model, and certified Bl_L(P3) birational-continuation regressions pass; over an affine base it finds and carries out a flip from the ring alone, runs a three-step program of divisorial contractions through two intermediate targets it builds itself, runs a three-step program whose last step is a flip, carries out flips and a divisorial contraction of threefolds that are not toric, and carries out a flip onto an intermediate target and goes on to the step after it |
| Affine base, `R_0` not a field | `affineBaseRingInternal`, `affineBaseIrrelevantIdealInternal`, `dropIrrelevantComponentsInternal`, `mmpIsCartierInternal`, `affineContractionSmallnessInternal`, `affineExceptionalIdealInternal`, `affineFibreCurvesInternal`, `affineNegativeCurveShortcutInternal`, `affineTargetPresentationInternal`, `affineRelativeModelRingInternal`, `dropRedundantFibreVariablesInternal`, `affineTargetSmallnessInternal`, `relativeCanonicalModelOverAffineBaseInternal`, `effectiveAnticanonicalDivisorInternal`, `coneReesProjectionInternal`, `diagonalSectionsInternal`, `diagonalRecoversTargetInternal`, `coneIsS2Internal` | see below |

## The relative setting: `X = Proj R` over the affine `Spec R_0`

Giving an ambient variable degree zero puts its coordinate in `R_0`, and
`X = Proj R` becomes projective over the affine `Spec R_0` rather than over a
point.  The standard three-fold flips live there without being compactified
first.  This setting goes beyond the paper and is experimental;
[BEYOND-THE-PAPER.md](BEYOND-THE-PAPER.md) lists, in one place, every
difference from the paper that the items below introduce.  What the paper's
statements need there is audited in
`RELATIVE-SETTING-AUDIT.md`, a working note kept with the paper's sources; that
repository is private, so the note cannot be read from this one.  What follows
is what the code needed.  Every item is inert when `R_0 = k`.

- **Ghost components.**  Classically the irrelevant ideal `B` is the
  homogeneous maximal ideal, of height `dim R >= 2`, so `V(B)` carries no
  divisor.  Over an affine base `ht(B)` is one exactly when `X -> Spec R_0` is
  birational, and then a Weil divisor of `Spec R` can have prime components
  inside `V(B)`.  Those are not on `X`, but they change the graded module and
  every section count taken from it.  In degree zero dropping them is exact:
  `ht(B) = 1` makes `K(X) = Frac(R_0)`, so `ord_P` vanishes on `K(X)` for a
  ghost prime `P` and the condition the component imposes reads `c_P >= 0`.
  Measured on `Bl_0(A^3)`: the degree-zero sections of `K + 2H` are 4 with the
  ghost and 1 without, and `K + 2H` is trivial there.
- **Cartier tests.**  `isCartier(D, IsGraded => true)` saturates the
  non-Cartier locus against `getIrrelevantIdeal(R)`, the ideal of the
  variables of positive degree, which over an affine base is `B`.
  `mmpIsCartierInternal` saturates against the same ideal after dropping the
  components of the divisor inside `V(B)`, and gives the same verdict.  This
  paragraph used to say that `getIrrelevantIdeal` is the homogeneous maximal
  ideal and that saturating against it made the canonical index of the toric
  flip's source come back 1.  That was wrong, as a review pass in December 2026
  showed by running both tests side by side.  The index 1 belongs to the
  weighted presentation of that source: with a fibre variable of degree two
  the punctured cone is not a torsor over `X`, and the test, which is a test
  on the punctured cone, over-reports.  The second Veronese is what fixed it.
- **The canonical-ideal seed is refused.**  It embeds `omega_R`, which is
  `O_{Spec R}(K)` for the unnormalized divisor, so its degree bookkeeping
  answers about the wrong module.
- **Contraction and smallness.**  In the one-section case the contraction is
  the structure morphism `X -> Spec R_0`; its target ring and an affine-base
  flag are recorded on the result.  Smallness cannot be read off the linear
  system's graph there, since that graph is the absolute morphism to `P^0`;
  `affineContractionSmallnessInternal` applies the same exterior-power
  criterion to `Spec R` over `Spec R_0`.  Its rank assertion is
  `dim R - dim R_0 = 1` rather than a module rank, because over an affine base
  no heft vector exists and `rank`, `prune` and `hilbertFunction` all fail.
- **Negative curves.**  Every curve proper over `k` lies in a fibre, and for a
  birational structure morphism the positive-dimensional fibres are the
  exceptional locus, so the search range is narrower than in the absolute
  setting.  `(a*K).C` and `H.C` are computed once and every threshold candidate
  `p/q` is decided by `q*(a*K).C + a*p*(H.C)`.  Without this the threshold
  search does not finish: on the flip's source the bracket is `(1/4, 1/2]`,
  whose candidates have denominators up to 31, and a base-point-free test at
  denominator 8 runs for more than fifteen minutes.  The `t = 1/4` test drops
  from 51 seconds to 0.48.  The degrees are read with `basis` rather than
  `hilbertFunction`, since `R/Q` keeps `R`'s degree-zero variables and so has
  no heft vector either.

- **Targets that are neither the base nor a point.**  The relative target is
  `Proj` over `Spec R_0` of the `R_0`-algebra the section representatives
  generate -- again a presentation of the shape the driver reads, so the next
  step starts from it directly.  Building it costs 0.19 s on the toric input
  measured.  Stein factorization is skipped only on a certificate: the morphism
  is certified birational onto its image (0.33 s; with `R` generated in degree
  one over `R_0`, `K(X)` is generated over `Frac(R_0)` by the ratios of the
  degree-one variables, and a degree-zero syzygy exhibiting `u_1 A = u B` puts
  `u/u_1 = A/B` in `Frac(T)`), and the image is checked normal, so Zariski's
  main theorem gives `Phi_* O_X = O` of the image.  Smallness there uses
  `Omega_{X/T}` rather than the graph, and needs no exterior power: with `R`
  generated in degree one and representatives of positive degree `e`, the cone
  map is, where the representatives do not all vanish, an etale `mu_e`-cover
  followed by a base change of the morphism, and the extension is algebraic,
  so `Omega` is generically zero and its annihilator cuts out the support.
  This is what makes a relative program more than one birational step long.

- **Programs three steps long.**  Two steps is the shortest length at which a
  sequence exists at all, and in the two-step input each step is also an end:
  the first contracts to an intermediate target, the second is the fibration
  that stops it.  `S3 x A^1` over `A^3` -- the toric surface obtained from `A^2`
  by three successive point blow-ups, times a line -- gives a program with a
  middle.  Its three exceptional curves have `K.E = 0, 0, -1`, and the same
  holds again after each contraction, so the program is forced to contract them
  one at a time and reaches `A^3` in three divisorial steps, the second of which
  both starts from a ring the first step built and hands one on to the third.
  Multiplying by `A^1` rather than by `P^1` keeps the structure morphism
  birational, so `dim R - dim R_0 = 1` and the negative-curve certificate
  applies.  The `P^1` version has the same program on paper, but there the
  fibre has a threshold of its own and it must stay under both surface ones or
  the fibration comes first and the program is over in one step; that forces
  `H.F >= 5`, hence eighteen degree-one generators instead of four, and that
  input was not carried through -- its canonical index alone had not returned
  after eight minutes and ten gigabytes.
- **A program with a flip in it.**  The three divisorial steps above never ask
  Algorithm 4 for anything: a Q-Gorenstein target is its own relative canonical
  model, so each step's model is the identity.  A program that flips has to be
  built differently.  When this one was built, the only flipping contraction
  the code could carry out over an affine base was the structure morphism
  `X -> Spec R_0`, and that is the contraction at the threshold only at
  relative Picard rank one; a flip onto an intermediate target asks for the
  relative canonical model of a base that is itself a `Proj` over `Spec R_0`,
  where FlipComputation's Rees construction has degree-zero fibre variables
  and no heft vector exists.  So here the flip is the last step and the Picard
  rank is spent on divisorial contractions first.  The item "A flip that is
  not the last step" below removes that restriction.
  Over the base of example 7 -- the circuit `v1 + v2 = 2v3 + v4`, whose flipping
  side `Y` carries a `1/2(1,1,1)` point -- add two rays above `Y`: `w = (1,1,-1)`
  interior to that cone, which resolves it, and `w2 = v2 + v4` on a facet of
  `sigma`.  The result is smooth of relative Picard rank three, and the program
  contracts `D_{w2}`, then `D_w`, then flips, reaching `Z` as a minimal model.
  What makes it work is that the circuit wall is K-trivial on both upper models
  and turns K-negative only on `Y`: the flip is invisible until the two divisors
  are gone.  Measured: the regression runs in two and a half minutes.  The first
  step's nef-threshold search and the contraction after it are 69 s and 129 s of
  cpu time when timed on their own; everything after that first step is under
  twenty seconds together.
- **Variable order in the target presentation.**  The base coordinates go ahead
  of the section variables in `affineRelativeTargetRingInternal`.  Nothing
  downstream reads a variable by position, but the order is the tie-break of the
  monomial order, and over an affine base the degree-zero variables make whole
  strata of monomials equal in degree, so graded reverse lexicographic falls
  through to position on all of them.  Measured on the second model of the
  three-step program, the same ring presented both ways:
  `canonicalNefThreshold` takes 0.68 s with the base coordinates first and
  203.5 s with the section variables first, and the whole three-step program
  goes from about 230 s to about 8.  Only a presentation the driver builds for
  its own next iteration was ever the slow one -- every presentation written by
  hand in this repository is the fast one -- which is why the cost appeared only
  once a step had to start from a ring an earlier step had built.
- **Inputs that are not toric.**  Everything above was measured on toric
  varieties, and none of it uses that.  The check is a family of flips that are
  quotients of a hypersurface: `G_m` acts on `A^5` with weights
  `(1,1,-1,-b,0)`, `V` is `x1*y1 = x2^b*y2 + t^k`, and `Y` and `Z` are `Proj` of
  the nonpositive and of the nonnegative part of `k[V]`, both over
  `Spec k[V]_0`.  `Y` has one singular point, `{x1*y1 = x2^b + t^k}/mu_b` with
  weights `(1,-1,1,0)`: a terminal point of type `cA/b`, which for `k >= 2` is
  not a quotient singularity, its index-one cover being singular.  `k = 1` is
  the toric flip with weights `(1,1,-1,-b)` of the items above.  The driver
  finds the flipping contraction and returns the flip for
  `(b,k) = (2,2), (2,3), (3,2)`, in about 1.5, 1.5 and 17 seconds, and each
  output is certified to be the independently built `Z` by a relabelling of its
  degree-one variables over the same base.  A divisorial step was checked the
  same way: the blow-up of `xy = z^2 + w^3` at the origin, Mori's contraction
  of type E4, contracts its quadric cone and stops on the singular Gorenstein
  point, in about a second.  Computed and asserted: the singular loci, the
  indices, the thresholds `(b-1)/b`, the intersection numbers `-(b-1)/b` and
  `b-1` of `K` with the two curves, smoothness of the outputs.  By hand and not
  computed: that the singular point is the quotient just displayed, and that it
  is not toric.

  Two things these inputs brought out.  The model to compare with is `Z` in
  the polarization the relative canonical model comes in, `K_Z = O(b-1)`; for
  `b = 3` that ring is generated by `x1^2, x1*x2, x2^2`, not by `x1, x2`.  And
  the relative canonical model came back with a redundant degree-one generator.
  FlipComputation builds the Rees algebra on the generators `trim` leaves the
  canonical blow-up ideal, and `trim` is minimal only for a homogeneous ideal
  of a graded ring, which the coordinate ring of the affine base is not: on
  `(2,2)` the ideal came back with three generators, one of them
  `(p_4 + p_5^2)` times another.  The ring was the right one, with a variable
  too many.  `dropRedundantFibreVariablesInternal` now removes such a variable
  before the ring is handed on.  On the toric inputs there was none to remove,
  and their outputs are unchanged.

- **A flip that is not the last step.**  A flip onto an intermediate target:
  the contraction is `X -> T` with `T = Proj W`, `W_0 = R_0`, `T` is not
  Q-Gorenstein, and Algorithm 4 has to be run over `T`.  FlipComputation cannot
  be handed `W` either way.  As a projective base its Rees algebra is bigraded
  with the base coordinates in bidegree zero, where no heft vector exists; as
  an affine base it would compute the canonical model of the cone `Spec W` and
  not of `T`.  `relativeCanonicalModelOverAffineBaseInternal` carries out the
  same algorithm for `T` and reuses FlipComputation's two tests unchanged.
  For `m = 1, 2, ...`:

  - `J` is the divisorial ideal of `m*E`, where `E` is effective and
    `O_T(-E)` is `omega_T` up to a twist by `O_T(1)`.
  - The Rees algebra of `J` is formed over the cone `Spec W`, with the grading
    of `W` forgotten, and the irrelevant ideal given to `isSmallProjection`
    and `isS2Source` is the product ideal `(u_i w_j)` in place of `(u_i)`.
    The complement of its zero locus is a `G_m^2`-torsor over `Bl_J(T)`, so
    with that ideal the two tests are Lemma 6.7 and Lemma 6.6 of the paper for
    `Bl_J(T)`, and their dimension counts come out right untouched.  The
    replacement decides the answer on the example: at `m = 1` the blow-up of
    the cone has an exceptional divisor over the vertex locus `V(W_+)`, so
    with `(u_i)` the test reports "not small", and with the product ideal,
    which discards that component, "small".
  - If the blow-up is small and `S_2`, it is the relative canonical model:
    Lemma 6.6, whose proof needs nothing changed, and the uniqueness of
    Lemma 6.2.
  - It is handed on as `Proj` of `R' = R_0[J_e]`, the subalgebra of `W`
    generated by one graded piece of `J`.  There is no Segre product to take,
    `R_0` being in degree zero on both sides.  With `d` the largest degree of
    a generator of `J`, the slope `e = d+1` always embeds the blow-up, since
    `J_{d+1} = W_1 J_d`.  The slope `e = d` gives a smaller ring -- three
    fibre coordinates instead of five on the example, and a next step of 3 s
    instead of 23 s -- and is used only with a certificate that
    `Proj R' - - > T` is a morphism: the `R'`-module the coordinates of `T`
    generate is locally cyclic, read off its second exterior power.  The
    certificate is a condition and not a formality.  On the same target at
    `m = 2` it fails for the slope `d`, and rightly: the three sections there
    generate a normal ring whose `Proj` is not the flip but the small
    resolution `A`, so normality alone would not have caught it.  The slope
    `d+1` is the one accepted.  The regression asserts both this and the
    effect of the irrelevant ideal.
  - `R'` has to be a normal ring and not only have a normal `Proj`, because
    the package reads sections off the ring.  That is `S_2` on the whole
    spectrum; `R_1` is free, since `Proj R'` is normal and the localization at
    `R'_+` is a discrete valuation ring.  `isNormal` would also do, and its
    Jacobian half costs 25.8 s on the nine-variable presentation where the
    `S_2` half costs 0.015 s.

  The Q-Gorenstein test is interleaved with these instead of being run first.
  The driver used to ask `canonicalIndexData` for the index up to 12 before
  anything else.  On a target none of whose multiples is Cartier that is all
  cost and no information -- the Cartier test took 0.10, 0.13, 0.17, 0.56, 1.3
  and 2.7 s at `m = 1, ..., 6` on the example's target, doubling from there,
  299 s in all -- while the model is the blow-up at `m = 1`.  The test is now
  kept two multiples ahead of the blow-up, which is enough for the targets of
  divisorial steps to return before any blow-up is formed, and the model of
  the example takes 3.5 s.

  The example is over the ordinary double point `p_2 p_3 = p_1 p_4`, the cone
  `sigma` on `v1 = (1,0,0)`, `v3 = (0,0,1)`, `v4 = (0,1,-1)`,
  `v5 = (1,1,-2)`.  `X` has the extra ray `v2 = v3 + v4` and the cones
  `<v1,v2,v3>`, `<v1,v2,v5>`, `<v2,v4,v5>`: one `1/2(1,1,1)` point, index two,
  relative Picard rank two, and two curves `C1 = <v1,v2>` and `C2 = <v2,v5>`
  with `K.C = -1/2`, each spanning a flipping ray.  With `H = 3D_4 + 2D_5`
  the program flips `C1` at `t = 1/2`, contracts `D_2` at `t = 1` and stops on
  the small resolution `A` of the node; with `H' = 3D_4 + 4D_5` it flips `C2`
  and stops on the other small resolution.  The second threshold is measured
  against the polarization the flipped ring carries, `K` plus the pull-back of
  that of the target, which is `5K + 2H ~ D_4 - D_5`; `K + (5K + 2H)` is
  `6(K + H/3)`, so it is the threshold `1/3` of the MMP with scaling of `H`,
  on the same curve.  Every ring the driver produces is
  compared with the toric answer by a relabelling that fixes the coordinates
  of the base -- which is what separates the two small resolutions, a symmetry
  of the node exchanging them.  Measured: 34 s for the first program and 7.5 s
  for the second.

  One error this input brought out, in the smallness of a contraction onto an
  intermediate target.  `affineTargetSmallnessInternal` took the support of
  the relative differentials from one set of section representatives.  Here
  the representatives came with a common factor: all of them vanish on a
  divisor where the morphism is perfectly well defined, the differentials
  computed from them are supported there, and the flipping contraction was
  reported with a two-dimensional exceptional locus.  The representatives are
  determined only up to a common multiplier, so several sets are now taken,
  one for each generator of the colon ideal `(pivot) : (sections)`; the
  support is computed on the chart where a set has no common zero, the charts
  are checked to cover `X`, and the answers are intersected.  Every earlier
  regression gives the verdict it gave before.

  That repair had an error of its own, which a separate review pass over this
  work found after it was first committed.  When `X` is birational to its
  base the colon ideal has generators of degree zero, and the representatives
  such a generator gives lie in `R_0`.  They do not see the cone direction:
  the differentials they leave have rank one everywhere, and the chart came
  back as the whole of `X`.  Whether such a generator was reached before the
  charts covered `X` depended on the order in which Macaulay2 listed them.
  On the example it was not reached.  It was with the same contraction given
  by two sections in one order and not in the other, and with the base of the
  same `X` presented by one redundant generator, where the driver called the
  flip "mixed" with a three-dimensional exceptional locus; and at the second
  step of `tests/three-step-relative-mmp.m2` the record said dimension three
  for a surface, the verdict "divisorial" being right all the same.  The
  error went one way only: a small contraction could be reported not small,
  and a contraction that is not small could not be reported small, since the
  charts used always covered `X`.  A generator of degree zero is now replaced
  by its products with the fibre coordinates, which lie in the colon ideal,
  give representatives of degree one, and have between them the chart it had.
  Both regressions assert the cases that failed, among them the one-section
  case, where the image is the base and the answer has to be the exceptional
  locus of the structure morphism, which is computed by another criterion.
  The function also refuses a ring with a fibre coordinate of degree other
  than one, for which its argument does not hold; the driver never passed it
  one.

  The ideal that is blown up is that of an effective divisor `E` with
  `O(-E)` equal to `omega_T` up to a twist.  The canonical divisor the package
  computes on the example's target is anti-effective, so there `E = -K`; when
  `K` has a positive part the code takes `E = div(g) - K` for a homogeneous
  `g` vanishing on that part.  No program reaches that case by itself, so the
  regression forces it: it replaces `K` by `K + div(h)` for four sections `h`
  of `O_T(1)` and checks that the blow-up passes both tests again and that the
  degree-one sections of the new ideal are `g/h` times the degree-two sections
  of the old one -- the same diagonal ring, at the slope that always presents
  the blow-up.

  The arguments above are by hand, and three scripts check what they claim by
  computation, outside the regressions
  (`research-log/scripts/flip-over-target-*.m2`).  The toric rings the
  regression compares against are recomputed with `Polyhedra` alone:
  generators, fans and divisor classes.  The two tests on the cone are
  compared with a chart-by-chart computation on the blow-up, on 17 ideals
  over three targets, where "small and `S_2`", "not small" and "small but not
  `S_2`" all occur, and they agree every time.  And on 10 ideals,
  `(J^k)_{ke} = (J_e)^k`; the certificate holds at the slopes `d+1` and `d+2`
  every time and at the slope `d` only for some; and `S_2` of the ring agrees
  with `isNormal`.

  Three separate review passes then went through the code and its comments
  claim by claim, each given the code and not the conclusions, with
  experiments of their own.  One found the error in the smallness test
  described above.  The other two found no way for the new algorithm to
  return a wrong model or a false "Cartier" on a normal target generated in
  degree one: the two tests on the cone agreed with a chart-by-chart
  computation on about 200 ideals, three of them over a target that is not
  toric; the certificate for the smallest slope agreed with an independent
  one in 549 cases; and the Cartier test agreed with the toric criterion on
  120 divisors.  They corrected comments, the one on the Cartier test above
  among them, and they marked one thing as not proved: that some multiplier
  gives a diagonal ring that is normal at one of the three slopes tried.
  The paper's Proposition 6.8 covers the two tests on the blow-up and not
  this.  It holds when the fibres of the blow-up over the base have dimension
  at most one and `H^1(O) = 0`, which is the case of the example, and a
  failure makes the function give up, not return a wrong model.

  What is not covered.  The target has to be generated in degree one over the
  base, which the targets the driver builds are.  And one example is one
  example: a second input, in which a second flip follows the first, did not
  get through the contraction of its first step in thirty minutes.

- **Saturation without a heft vector.**  Checking the example above turned up
  one more thing, and this one is in Macaulay2.  In a polynomial ring that has
  no heft vector -- which every ambient ring over an affine base is, a variable
  of degree zero admitting no positive weight -- `saturate` can return an ideal
  that is not saturated.  The smallest case found: in `QQ[a,x,y]` with degrees
  `0,1,1` and `I = (a*x-y, x-a*y)`, the product `(a^2-1)*y` lies in `I`, so
  `a^2-1` lies in `I : y^infinity`, and `saturate(I,y)` comes back as `I`,
  which has no element of degree zero.

  The cause is one strategy.  For a homogeneous ideal and a homogeneous
  element of nonzero degree, `saturate` uses Bayer's method: a Groebner basis
  for a reverse lexicographic order with the element last, each basis element
  divided by the power of it that divides the element.  That is the saturation
  when the ideal is homogeneous for the weights the order compares first.
  Macaulay2 takes those weights from the heft vector, and with none it takes
  them all to be one, so the order ignores the degrees while the strategy
  still checks its hypothesis with `isHomogeneous`.  The answer is always
  contained in the saturation and can be strictly smaller.  Seen on Macaulay2
  1.26.06; the strategy reads the same in the development sources of December
  2026, which were read and not run.

  What it touched here was measured by computing both answers at every such
  call during the regressions: 175 calls in four of the eighteen files, 11
  with a wrong answer.  Eight of the eleven are inside `minimalPrimes`,
  reached through WeilDivisors' divisor of an ideal and so through every
  canonical divisor, and `minimalPrimes` returned the same primes either way.
  Three are a test's own singular locus, computed in the ambient ring, whose
  radical was right all the same.  No assertion depended on the difference,
  and there is a reason for most of that: a quotient ring is not affected at
  all, every strategy that applies there computing syzygies; and a verdict of
  the form `saturate(I,B) == 1` comes out right in a polynomial ring too when
  the positive degrees are all one, the answer never being too large and a
  power of the element, once in the ideal, being found.  What is exposed is
  whatever reads the saturated ideal itself -- a dimension, a radical, an
  equality of two saturations -- in a polynomial ring.  That is how it was
  noticed: the singular locus of the example's `X`, saturated in the ambient
  ring, came back with a second component inside `V(B)`.

  The package now installs a strategy of its own for
  `saturate(Ideal,RingElement)`, ahead of Macaulay2's, which takes over in
  exactly that case -- polynomial ring, no heft vector, homogeneous ideal,
  homogeneous element of nonzero degree -- and computes the saturation by
  iterated quotients, the strategy `saturate` itself ends on in a quotient
  ring.  It is installed for the whole session, because most of the calls to
  protect are made by other packages.  Of the three strategies that apply,
  iterated quotients were also the fastest on those calls, and the four files
  run in the time they did: 95, 145, 34 and 41 s before, 94, 144, 32 and 40 s
  after.  `tests/saturation-without-heft.m2` asserts the answers, each
  certified without `saturate`, and fails on a Macaulay2 that does not consult
  the strategy.  Two things the strategy cannot do: a call that asks for
  Bayer's method by name gets it, and `saturate` caches its answer on the
  ideal, so one saturated before the package was loaded keeps the answer it
  was given.  The problem has not been reported upstream, and no report is
  planned (decided 2026-12-25); the strategy stays in the package.

Three things are not done.  The fibre-type case of the above is refused:
certifying connected fibres there needs the `A`-module version of
`lem:section-ring-over-k`, and the refusal names it.  The cost of the
birational case has no bound in advance: the normality check on the image is a
normality check on whatever ring the sections happen to generate, and that is
cheap when the ring is small.  The two intermediate targets of the three-step
program above are a six- and a five-variable ring, the contraction that builds
the first of them costs 2.5 s with its certificate inside it, and the whole
three-step program through both of them is about eight seconds.  On the
thirteen-variable target of one toric two-step input, the same `isNormal` ran
for four hours and seventeen minutes at 6 GB without finishing.  That cost is
intrinsic there, not a redundant presentation
-- none of the eight fibre variables is removable, so the presentation is
already minimal, and `R1` needs size-nine minors of a 13 by 49 Jacobian.  `R1`
cannot simply be dropped -- birationality only makes the codimension-one points of the
image have finite fibres, which does not stop the image from being singular
there.  And the Cartier test is not exact for weighted gradings: on a weighted
presentation `Spec R - V(B)` is not a torsor over `X`, so a divisor can be
locally free on the punctured cone without being invertible on `X` -- the same
thing that happens to `O(1)` on `P(1,1,2)` -- and the test over-reports.  A
Veronese presentation, where every positive-degree generator has degree one,
avoids it.

Regressions: `tests/relative-affine-flip-mmp.m2`,
`tests/three-step-relative-mmp.m2`, `tests/three-step-flip-mmp.m2`,
`tests/nontoric-relative-mmp.m2`, `tests/flip-then-divisorial-mmp.m2`,
`tests/saturation-without-heft.m2`.
Worked examples:
`examples/07-affine-base-flip.m2`, `examples/08-three-step-program.m2`,
`examples/09-three-step-flip.m2`, `examples/10-nontoric-flips.m2`,
`examples/11-flip-then-divisorial.m2`.

## WeilDivisors' graded canonical divisor, where its degree read fails

`canonicalDivisor(R,IsGraded=>true)` stops with

```text
error: no method for binary operator - applied to objects:
    -infinity (of class InfiniteNumber) - {0} (of class List)
```

on some ordinary rings.  `internalModuleToIdeal` embeds `omega` as an ideal by
walking the columns of `syz transpose presentation omega`, each a homogeneous
map `omega -> R`, until one is injective, and then reads the degree of the
embedding as `degree(t#0) - (degrees omega)#0` (WeilDivisors.m2:1808).  That
difference is the right one only when the section's *first* component is
nonzero.  The map is homogeneous, so every index `j` with `t#j != 0` gives the
same answer and any one of them will do -- but with `t#0 = 0` the degree of the
zero element is `-infinity` and the subtraction is meaningless.

It is not a corner case.  On `S3 x A^1` over `A^3`, `omega` has four generators
and all three candidate sections start with a zero, so the first candidate
crashes it.  `gradedCanonicalDivisorRetryInternal` is the same construction with
the shift read off the first nonzero component, and `mmpCanonicalDivisorInternal`
uses it only where WeilDivisors' own function fails, so nothing that works today
changes answer.  Checked against `canonicalDivisor` on rings where that one does
return: the identical divisor, not merely a linearly equivalent one.

## Canonical ideal past codimension 12

`canonicalIdealSeedDataInternal` and `mmpCanonicalDivisorInternal` compute the
canonical ideal from a free resolution of `R` over its ambient polynomial ring,
as `Ext^c(R, omega_S)`.  That resolution is out of reach at high codimension:
on `v_3(P^3)` (codimension 16) the `Ext` did not return in 887s, and on the
cyclic cover's flip target (29 variables, codimension 25) it exceeded 8GB.

Past `mmpNoetherCodimThreshold = 12`, measured as `dim ambient R - dim R`, both
functions first try `noetherCanonicalIdealSeedInternal`, which computes

```text
omega_R = Hom_A(R, omega_A)
```

for a Noether normalization `A = k[theta] -> R`, taking the `A`-basis as a lift
of a `k`-basis of the Artinian reduction `R/(theta)` rather than via `pushFwd`.
The multiplication matrices are batched by degree and solved over `k`, with the
`A`-coefficients kept in `A` rather than in `R`; doing this elementwise, or in
`R`, is what makes it intractable.

This is an attempt, not a replacement.  The route returns `null` -- and both
callers then fall through to the `Ext` computation unchanged -- when the ring is
multigraded, when the ambient variables do not all have degree 1, when the
random linear forms `theta` are not a system of parameters, or when the
`k`-basis length differs from `degree R`, which detects that `R` is not
Cohen-Macaulay.  Below the threshold the execution path is the original one
apart from the gate test itself.

Measured: `v_3(P^3)` about eight seconds against the 887s non-return above; the
cyclic cover's flip target gives its canonical divisor in 782s, about thirteen
minutes, and its canonical index, 2, in a further 659s, on a ring where this
path previously died at 15.6GB.

Regression: `tests/noether-canonical-ideal.m2`.

## Canonical index certificates are sufficient only

`canonicalIndexData` tests `m*K` for Cartier-ness with two cheap certificates
before the general `isCartier` call.  `canonicalIdealSeedInvertibleInternal`
reports whether the reflexive power is a *principal* ideal.  Principal certifies
Cartier but is strictly stronger than it -- principal means generated by one
element globally, Cartier only locally -- and the two part company as soon as
`Pic(X)` is bigger than `Z*H`.  Taking the certificate's negative as a verdict
therefore computes

```text
min{ m : m*K lies in Z*H }   rather than   min{ m : m*K is Cartier }.
```

That defect was live until 2026-08-31.  It is not a corner case: on the Segre
threefold `P1xP2`, which is smooth, so every divisor is Cartier and the index is
1, `canonicalIndexData` returned "inconclusive"; on `v_3(P^3)`, equally smooth,
it returned 3.  Only a positive may be taken from either certificate.

Regression: `tests/cartier-index-fastpath.m2`.

## Stein graph correction

The pinned paper computes the graph of `h : Y -> Z` from the kernel of

```text
Psi : B tensor C^[k] -> R_gamma,
```

using the maps from `B` and the embedding `iota` of the Stein coordinate
algebra. The implementation now constructs a joint ring from the source-block
variables and the Stein variables only, maps it to `R_gamma`, and takes the
kernel. The original target coordinates remain internal to `R_gamma`.

The previous code retained the original target and Stein coordinates in one
second grading block, leaving an extra projective scaling parameter. New
identity, square, cube, weighted, fibre-type, and divisorial regressions assert
that the corrected output graph ring has the same Krull dimension as the input
graph ring. Primeness and bihomogeneity are also checked. In the identity,
square, cube, and positive-dimensional-fibre examples, eliminating each graph
block recovers the expected source and Stein intermediate, and substitution
verifies `g o h = f`. Three admissible localization elements in the cubic
example give identical coordinate and graph ideals after renaming variables.

## Baseline test results

- `SteinFactorizationM2`: its standard suite passes with dimension assertions
  that fail for the previous `directSteinGraph`. Package documentation examples
  and the LaTeX technical note also build successfully.
- `flip-computation`: all 13 package tests pass on Macaulay2 1.26.06 after
  migrating the package import from the legacy `Divisor` name to
  `WeilDivisors`. The weighted toric test now checks the invariant
  least-degree canonical embedding rather than a package-dependent canonical
  divisor representative. All four worked examples, the package manual
  examples, and the LaTeX technical note also build successfully.

Run the same baseline with:

```sh
make test-upstreams
```

The integration-layer suite is `make test-core`; `make test` runs it together
with both upstream suites.

Since 2026-12-20 the `Tests` workflow runs both in CI on every push, to any
branch, and builds the manual and the worked examples as well.  CI does not pin
Macaulay2: it installs what the Ubuntu PPA ships, which was 1.26.06 until
November 2026 and is 1.26.11 at that date.  On 1.26.11 the upstream suites,
the sixteen files `make test-core` then had, the manual, and the nine worked
examples of that date pass, with the same `OK` lines as on 1.26.06.  The example transcripts differ
in two lines, and only in how a ring is displayed: 1.26.11 prints a two-element
range of indexed variables as `z_1, z_2` where 1.26.06 printed `z_1..z_2`.

The assumptions and justification for automatic contraction-smallness
classification are recorded in [SMALLNESS-CRITERION.md](SMALLNESS-CRITERION.md).
