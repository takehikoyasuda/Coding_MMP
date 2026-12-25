# Roadmap

The implementation order follows dependency order in the paper.

## Milestone 1: synchronize Stein factorization with the paper

Completed:

1. Replaced the old `directSteinGraph` construction.
2. Implemented the kernel map `B tensor C^[k] -> R_gamma` from the pinned paper.
3. Added dimension assertions that fail on the old identity, square, and cube
   outputs, and extended them to weighted and higher-dimensional examples.
4. Rebuilt the package manual and technical note with the revised construction.
5. Added elimination checks for both graph projections and substitution checks
   for `g o h = f`.
6. Verified independence from three admissible localization elements in the
   cubic example.

The old component-based construction is not currently retained: the direct
kernel construction is the algorithm in the pinned paper and the tested path.

## Milestone 2: stabilize the flip package

Completed:

1. Located the weighted test 11 failure: it asserted a particular canonical
   divisor representative returned by the legacy `Divisor` package.
2. Migrated the package and examples to `WeilDivisors`.
3. Replaced the representative-dependent assertion with the invariant
   least-degree canonical embedding used by the current paper and code.
4. Reconciled `computeFlip` with the pinned paper's three-step
   relative-canonical-model algorithm. Its multiplier schedule contains the
   factorial sequence required in the paper while trying smaller divisors first.
   (Both have since changed: the entry point is `computeRelativeCanonicalModel`,
   and the schedule is the paper's own consecutive `m = 1, 2, 3, ...`, the
   revision having dropped the divisibility condition that the factorial
   sequence existed to satisfy.)
5. Preserved the genuine toric, projective, and index-two regressions; all 13
   package tests and four worked examples pass on M2 1.26.06.

## Milestone 3: implement contractions

1. **Implemented:** represent public contraction and relative-model graphs
   uniformly as `GraphMorphism`, with an adapter for legacy integration and
   Stein graph tables.
2. **Implemented:** construct the weighted ample Cartier divisor and decide
   canonical-divisor nefness by the paper's parallel base-point-free searches.
3. **Implemented:** compute the nef threshold by dyadic bracketing and the
   finite rational candidate search.  Scaled threefold nef tests now use the
   improved Proposition 3.1 guaranteed test directly: multiplier 7 for `N=1`
   and 6 for `N>=2`.  The negative-curve shortcut remains only for older
   high-dimensional fallback bounds.
4. **Implemented:** construct the complete-linear-system graph and pass it
   through corrected Stein factorization to obtain the contraction.

## Milestone 4: implement the MMP driver

1. **Implemented:** distinguish fibre type from birational contractions by
   source and connected-fibre target dimensions.
2. **Implemented:** compute the relative canonical model for birational steps,
   returning the target itself in the Cartier case and otherwise using the
   relative canonical algebra / flip computation.
3. **Implemented:** test whether the relative canonical model is an
   isomorphism using invertibility of its canonical blow-up ideal.
4. **Implemented:** recover explicit homogeneous coordinates for the rational
   inverse of a nonidentity relative-model projection by substituting its Rees
   generators into the Segre coordinates, and certify the graph equations and
   indeterminacy locus.
5. **Implemented:** extend the Segre graph bridge to skew Rees fibre degrees by
   choosing an interior integral diagonal with positive transformed weights;
   the weighted toric flip now passes through graph and inverse construction.
6. **Implemented:** compute the exceptional-locus codimension from the support
   of the second exterior power of relative differentials and record
   divisorial, flipping, and mixed steps without losing either graph.
7. **Implemented:** the top-level driver iterates birational models and stops
   at a nef canonical divisor or a K-negative fibration.  A certified
   `Bl_L(P3) -> P3` divisorial prefix is retained while the continued driver
   reaches the contraction `P3 -> point`.

Every milestone should add worked examples whose expected geometry is known
independently of the implementation.

## Milestone 5: the relative setting, over an affine base

The paper's Definition 2.1 has `R_0 = k`, so `X = Proj R` is projective over a
point.  Giving some ambient variables degree zero puts their coordinates in
`R_0` and makes `X` projective over the affine `Spec R_0`.  This is where the
standard three-fold flips live without being compactified first, and it removes
both of the walls the compact search ran into: no compactification has to be
found, and no Segre flattening is needed to raise the dimension.
`RELATIVE-SETTING-AUDIT.md`, a working note kept with the paper's sources and
not public, audits what the paper's statements need there; this milestone is
what the code needs.

1. **Implemented:** decide canonical nefness over an affine base.  A
   degree-zero variable is a coordinate on the base, not a malformed input:
   `weightedAmpleDivisorData` takes the lcm of the positive weights only, and
   `multigradedBlockData` assigns such a variable to no block.
2. **Implemented:** contract to the affine base.  In the one-section case the
   morphism is the structure morphism `X -> Spec R_0`, whose target has
   dimension `dim R_0` and not zero.
3. **Implemented:** normalize divisors by the irrelevant ideal.  Over an affine
   base `ht(B)` can be one, and then a divisor of `Spec R` can have components
   inside `V(B)` that are not on `X` but do change the graded module and every
   section count taken from it (section 9.1 of the audit).
4. **Implemented:** the Cartier test, the canonical index, and the
   canonical-ideal seed over an affine base.  The Cartier test is exact when
   the fibre variables have degree one and over-reports on a weighted
   presentation (an earlier account here, which blamed the ideal `isCartier`
   saturates against, was wrong); the seed embeds `omega_R`, which is the
   unnormalized divisor's module.
5. **Implemented:** smallness of the structure morphism, from the relative
   differentials of `Spec R` over `Spec R_0`, and the relative canonical model
   over an affine base, re-graded from FlipComputation's Rees presentation into
   the form the driver reads.
6. **Implemented:** a negative-curve certificate for the relative setting.
   Every curve proper over `k` lies in a fibre, and for a birational structure
   morphism the positive-dimensional fibres are its exceptional locus, so the
   search range is that locus; the two intersection numbers with `a*K` and `H`
   are computed once and every threshold candidate is then decided by
   arithmetic.  Without it the threshold search does not finish.
7. **Implemented for the birational case:** a contraction whose target is
   neither the base nor a point.  The relative target is `Proj` over
   `Spec R_0` of the `R_0`-algebra the section representatives generate, which
   is again a presentation of the shape the driver reads.  Stein factorization
   is skipped only on a certificate: the morphism is certified birational onto
   its image, from an explicit ratio of sections for each coordinate, and the
   image is checked normal, so Zariski's main theorem applies.  This is what
   makes a relative MMP more than one birational step long; before it, the only
   contraction the code could build was the one to the base, and Algorithm 4
   returns the whole relative canonical model there in one go.
8. **Not implemented:** the fibre-type case of item 7, where connected fibres
   need the `A`-module version of `lem:section-ring-over-k` (sections 5 and 6
   of the audit); it is refused with a warning naming that lemma.  The cost of
   item 7 is also open: `isNormal` on the target of the toric two-step input
   ran for four hours and seventeen minutes at 6 GB without finishing.  The cost
   is intrinsic and not a redundant presentation -- none of that target's eight
   fibre variables is removable by a unit-coefficient relation, so the
   thirteen-variable presentation is already minimal and `R1` needs size-nine
   minors of a 13 by 49 Jacobian.  `R1` cannot simply be dropped either:
   birationality only makes the codimension-one points of the image have finite
   fibres, which does not stop the image from being singular there.  This is
   what keeps that input's two-step program that contains a *flip*
   (`X --divisorial--> Y --flip--> Z` on the same toric circuit) out of reach,
   while the two-step program in the worked example, whose target is
   `A^2 x P^1` and so needs no work to normalize, runs in eighteen seconds.
   Programs with a flip in them were reached on other inputs: three steps
   ending in a flip (`examples/09-three-step-flip.m2`), and item 11.
9. **Not implemented:** an exact Cartier test for weighted gradings.  On a
   weighted presentation `Spec R - V(B)` is not a torsor over `X`, so a divisor
   can be locally free on the punctured cone without being invertible on `X`,
   and the test over-reports.  A Veronese presentation avoids it; see
   `examples/07-affine-base-flip.m2`.
10. **Checked on inputs that are not toric, with one fix.**  Every regression
    of items 1 to 9 runs on a toric variety.  The same driver carries out a
    family of flips that are `G_m`-quotients of a hypersurface in `A^5` --
    weights `(1,1,-1,-b,0)` and `x1*y1 = x2^b*y2 + t^k`, whose flipping side has
    a `cA/b` point that for `k >= 2` is not a quotient singularity -- and the
    divisorial contraction of the quadric cone over `xy = z^2 + w^3`, with each
    output certified against a model built independently
    (`tests/nontoric-relative-mmp.m2`, `examples/10-nontoric-flips.m2`).  The
    one change they needed: the relative canonical model could come back with a
    redundant degree-one generator, since `trim` is not minimal over the
    ungraded coordinate ring of the base, and that generator is now dropped.
11. **Implemented:** a flip that is not the last step.  Until this item a
    flipping contraction could only be the structure morphism
    `X -> Spec R_0`, so a flip ended the program.  When the relative Picard
    rank is two or more at the flip, the contraction goes onto an intermediate
    target `T = Proj W` that is not Q-Gorenstein, and Algorithm 4 has to be
    run over `T`.  It is: the canonical blow-up ideal is blown up over the
    cone `Spec W` and tested there with FlipComputation's two tests, against
    the product irrelevant ideal, and the model is handed on as `Proj` of the
    `R_0`-algebra one graded piece of the ideal generates, with a certificate
    when the smallest slope is used and a normality test of the ring.  The
    Q-Gorenstein test is interleaved with the blow-up, two multiples ahead,
    instead of being run to index twelve first, which on a target that is not
    Q-Gorenstein cost five minutes and decided nothing.  The example is over
    the ordinary double point: `X` of relative Picard rank two with a
    `1/2(1,1,1)` point flips, a divisorial contraction follows, and the
    program stops on a small resolution of the node; with a second
    polarization it takes the other flip and stops on the other small
    resolution (`tests/flip-then-divisorial-mmp.m2`,
    `examples/11-flip-then-divisorial.m2`).  It also brought out an error in
    the smallness test onto an intermediate target, where section
    representatives with a common factor made a small contraction look
    divisorial; the test now works chart by chart.  A separate review pass
    then found a second error, in that repair: a chart taken from
    representatives of degree zero reported the whole of `X`, and only the
    order of Macaulay2's generators had kept it out of sight on the example.
    Such a chart is now replaced by charts of degree one.  Open: a second
    example.  The one candidate tried in which a second flip follows the first
    did not get through its first contraction in thirty minutes.
12. **Worked around; not being reported upstream:** Macaulay2's `saturate` in a
    polynomial ring without a heft vector, which is what the ambient ring of
    every input of this milestone is.  For a homogeneous ideal and a
    homogeneous element of nonzero degree it can return an ideal that is not
    saturated; `docs/IMPLEMENTATION-STATUS.md` has the mechanism and what was
    measured.  No recorded result depended on it.  The package installs a
    strategy that answers those calls by iterated quotients
    (`tests/saturation-without-heft.m2`).  A report to Macaulay2 was the open
    item here and is not going to be made (decided 2026-12-25), so nothing is
    open and the strategy stays in the package.
