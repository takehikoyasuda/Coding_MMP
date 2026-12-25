# What implements the paper and what goes beyond it

The paper is Takehiko Yasuda, *An algorithm for the minimal model program in
dimension three* ([arXiv:2603.13703](https://arxiv.org/abs/2603.13703)).  Its
algorithms, and the proofs that they are correct and terminate, are for a
normal log terminal threefold `X = Proj R` that is projective over a field:
`R_0 = k`.

Part of this repository implements those algorithms.  Part of it goes beyond
them.  This file says which is which, and lists every place where the code
does something the paper does not say.

| Part | Input | Where the mathematics is | Worked examples | Status |
| --- | --- | --- | --- | --- |
| **The paper's setting** | `X` projective over a field | Algorithms 1 to 5 of the paper, proved there | 1 to 6 | implementation of the paper; section 1 lists where it takes another route to the same answer |
| **Beyond the paper: the relative setting** | `X` projective over an affine variety `Spec R_0` | the paper's algorithms, carried over with the changes of section 2; not in the paper | 7 to 10 | experimental |
| **Beyond the paper: a flip that is not the last step** | the same, with a flipping contraction onto a target that is not the base | section 3; one construction is not in the paper and its termination is not proved | 11 | experimental |
| **Beyond the paper: multigraded input** | `X` given by a multigraded ring | section 4 | none; regression tests only | experimental |

## What "experimental" means here

All the code in this repository was written by AI systems, including the part
that implements the paper; see "Use of AI" in the [README](../README.md).  The
difference between the two parts is whether the algorithm is the paper's.

- **The paper's setting.**  What is computed, and why it is the right thing
  to compute, is in the paper.  The code is an implementation of it.  The
  worked examples themselves are not in the paper, which has none.
- **Beyond the paper.**  The code still follows the paper's algorithms in
  outline.  The input is allowed to be projective over an affine base, which
  is what makes flips feasible to compute, and some steps of the algorithms
  were changed or replaced for that; sections 2 and 3 list them.  Those
  changes were made by AI systems, and the author has not checked them.  The
  reasons for them are written in the comments of `MMPComputation.m2` and in
  [IMPLEMENTATION-STATUS.md](IMPLEMENTATION-STATUS.md).  They are checked by
  computation: the regression tests compare the models the driver returns
  with ones built independently, and separate scripts and review passes
  compared the new tests with chart-by-chart computations.  They are not in
  the paper and have not been refereed.

A result marked experimental can still be checked on its own terms.  The
worked examples beyond the paper compare their outputs with varieties that
are known in advance, and the sessions show the comparisons.

## 1. In the paper's setting: the same answer by another route

For `R_0 = k` the driver follows Algorithm 5, and each stage follows the
algorithm of the paper that it implements.  In the places below it reaches the
paper's answer by a different computation.

- **Nefness of `K_X + tH`** (Proposition 3.1).  The paper tests whether
  `|mN(K_X + tH)|` is base point free, with `m = 6` or `7`.  The code tests the
  multiples `1, ..., m` in turn and stops at the first that is base point free.
  The verdict is the same: a base point free multiple proves nefness, and if
  the divisor is nef then the `m`-th multiple is base point free by the
  proposition.
- **Nef threshold** (Algorithm 1).  The bracket `(alpha, beta]` and the finite
  list of candidates are the paper's.  The paper tests the candidates in
  increasing order.  The code tests them in order of cost, smallest
  denominator first, and narrows the list by bisection.  This finds the same
  threshold because nefness of `K_X + tH` is monotone in `t`.
- **Contraction** (Algorithm 3).  The code takes for `M` the first multiple it
  finds base point free, not `mN`.  When the linear system has a single
  section the target is a point and Algorithm 2 is not run.
- **Cartier index.**  Two cheaper sufficient tests are tried before the
  general Cartier test of the `WeilDivisors` package.
- **Canonical module.**  Past codimension 12 a route through a Noether
  normalization is tried before the `Ext` computation, which remains the
  fallback.
- **Whether the relative canonical model is an isomorphism** (Algorithm 5,
  Step 5).  The paper applies the graph-morphism test of
  \[Yasuda 2023, Lemma 3.3\].  The code decides it from the ideal that is blown
  up: the model is the identity when that ideal is locally free of rank one
  away from the irrelevant locus, which a Fitting ideal decides.
- **A bound on Algorithm 4.**  The paper lets `m` run over all positive
  integers.  By default the code stops at `m = 24`
  (`RelativeCanonicalMaxMultiplier`) and then reports that the search was not
  settled, with `"conclusive" => false`.  The other search limits are optional
  and off by default.
- **Step labels.**  The code labels each birational step divisorial, flipping
  or mixed, and for that it decides whether the contraction is small
  ([SMALLNESS-CRITERION.md](SMALLNESS-CRITERION.md)).  The paper's algorithm
  does not need to know.

As in the paper, the input is assumed to be normal and log terminal.  The code
does not check this.

## 2. The relative setting: `X` projective over an affine base

*Experimental.  Examples 7 to 10, and 11.*

Giving an ambient variable degree zero puts its coordinate in `R_0`, and
`X = Proj R` is then projective over the affine `Spec R_0`.  The standard
flips of threefolds live there.  The paper does not treat this setting.
Everything in this section is inert when `R_0 = k`.

1. **The paper's statements are used outside the generality in which the paper
   states them.**  Proposition 3.1, with its multiples 6 and 7, is stated for a
   projective variety; the code uses the same multiples for `X` projective
   over an affine base.  The same goes for the bound on the numerator of the
   threshold (Lemma 3.3), for the nefness test of Proposition 3.8, and for
   termination (Proposition 6.11).  A working note kept with the paper's
   sources, which is not public, goes through what each statement needs in the
   relative setting.  No proof of the relative forms has been written up.
2. **Stein factorization (Algorithm 2) is not run.**  Sections 4 and 5 of the
   paper use `R_0 = k`.  Over an affine base the target of the contraction is
   obtained in one of two ways.
   - If the linear system at the threshold has one generator over `R_0`, the
     contraction is the structure morphism `X -> Spec R_0`.
   - Otherwise the target is taken to be `T = Proj` of the `R_0`-algebra that
     the sections generate.  This is accepted only with two certificates: that
     `X -> T` is birational, shown by writing each coordinate as a ratio of
     sections, and that `T` is normal.  Zariski's main theorem then says that
     the morphism is its own Stein factorization.
   - A contraction of fibre type onto such a `T`, and a `T` that is not
     normal, are refused.
3. **Non-nefness can be read from curves in the fibres.**  Before any base
   point free test, the degrees of `aK_X` and of `H` are computed on the
   complete curves in the exceptional locus of `X -> Spec R_0`.  A candidate
   `t` for which `K_X + tH` has negative degree on one of them is not nef.
   This is used only in that direction; otherwise the test of Proposition 3.1
   runs.
4. **Components of a divisor that are not on `X` are dropped.**  When
   `X -> Spec R_0` is birational the irrelevant ideal `B` has height one, and
   a Weil divisor of `Spec R` can have components inside `V(B)`.
5. **Algorithm 4 over an affine target.**  When the contraction is the
   structure morphism, the relative canonical model is `Proj` over
   `Spec R_0` of the Rees algebra, with the paper's two tests.  It is handed
   on as that ring, graded by the fibre degree, and not as a graph morphism.
6. **The steps are returned as graded rings and sections**, not as graph
   morphisms, which is what the paper's Algorithm 5 returns.
7. **Smaller things.**  A degree-one generator that is an `R_0`-combination
   of the others is removed from a model before it is handed on.  Whether a
   contraction is small is read from the relative differentials.  And every
   generator of positive degree has to have degree one, since on a weighted
   presentation the Cartier test over-reports.

## 3. A flip that is not the last step

*Experimental.  Example 11.  Contains one construction that is not in the
paper, whose termination is not proved.*

In Examples 7 to 10 a flipping contraction is always the structure morphism
`X -> Spec R_0`, so a flip ends the program.  When the relative Picard number
is two or more, the flipping contraction goes onto a target `T = Proj W` with
`W_0 = R_0` that is not `Q`-Gorenstein, and Algorithm 4 has to be run over
`T`.  The code does the following for `m = 1, 2, ...`.

1. `J` is the ideal of `mE`, where `E` is an effective divisor on `T` with
   `O_T(-E)` isomorphic to `omega_T` up to a twist.  This is the paper's
   `I^(m)`.
2. If a multiple of `K_T` up to `m + 2` is Cartier, `T` is its own relative
   canonical model.  This is the paper's test in a different order.
3. The blow-up of `J` is formed over the cone `Spec W`.  The paper's two tests
   are applied there: that the blow-up is small (Lemma 6.7) and that it
   satisfies `S_2`.  The irrelevant ideal handed to them is the product
   `(u_i w_j)` of the two sets of variables.  That these are then the paper's
   tests for the blow-up of `T` is argued in the comments of the code, and was
   compared with a chart-by-chart computation on about 200 ideals.
4. A blow-up that passes is the relative canonical model.  This is Lemma 6.6
   of the paper with the uniqueness of Lemma 6.2, and it is all that the
   correctness of the answer rests on.
5. **Not in the paper.**  The model is handed on as `Proj R'`, where
   `R' = R_0[J_e]` is the `R_0`-algebra generated by one graded piece of `J`.
   This replaces the diagonal construction of Section 2.4 of the paper.  With
   `d` the largest degree of a generator of `J`, the slopes `e = d`, `d + 1`
   and `d + 2` are tried.  The slope `d` is used only with a certificate that
   `Proj R' - -> T` is a morphism.  A slope is accepted only if `R'` is also a
   normal ring, which is a third test that the paper does not have.
6. **Not proved.**  That some `m` and one of the three slopes passes the third
   test.  Proposition 6.8 of the paper proves that a sufficiently divisible
   `m` passes the first two tests, and says nothing about the third.  The
   comments of the code give two cases in which it does pass; Example 11 is
   in one of them.  A failure makes the function report
   `"conclusive" => false`.  It cannot make it return a wrong model.

In Example 11 the model is found at `m = 1` with the slope `e = d`.

## 4. Multigraded input

*Experimental.  No worked example.*

Section 3 of the paper takes a monograded `X`, and a bigraded variety reaches
it through the diagonal of Section 2.4.  The package also has entry points
that take a multigraded ring directly, with an ample class `H` and the
variable blocks or the irrelevant ideal supplied by the caller
(`VariableBlocks`, `IrrelevantIdeal`).  They were added because the diagonal
makes the presentation much larger in practice.  They exist only on the
functions whose names end in `Data`; [PAPER-SYNC.md](PAPER-SYNC.md) says where
the line is drawn.

## 5. One thing that is not an algorithm

Loading the package installs a strategy for Macaulay2's `saturate` that stays
for the whole session.  In a polynomial ring without a heft vector, which is
what the ambient ring of every input of section 2 is, `saturate` can return
an ideal that is not saturated.  The strategy takes over in exactly that case.
[IMPLEMENTATION-STATUS.md](IMPLEMENTATION-STATUS.md) has the details.

## Where to read more

- [IMPLEMENTATION-STATUS.md](IMPLEMENTATION-STATUS.md): what was measured,
  what the arguments are, and what is not done.
- [ROADMAP.md](ROADMAP.md): the order in which the relative setting was built.
- [PAPER-SYNC.md](PAPER-SYNC.md): how the code follows the paper's revision.
- The [worked examples](https://takehikoyasuda.github.io/Coding_MMP/examples.html),
  which are grouped the same way as the table above.
