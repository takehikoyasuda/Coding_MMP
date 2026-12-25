# MMP computation in Macaulay2

Macaulay2 implementation project for the algorithms in Takehiko Yasuda,
*An algorithm for the minimal model program in dimension three*.

This repository is the integration layer. It pins the two existing prototype
implementations as Git submodules, and contains the remaining algorithms and
the top-level MMP driver. The paper itself is available on arXiv
([arXiv:2603.13703](https://arxiv.org/abs/2603.13703)) and is not part of this
repository. Numbered results are cited by their v3 numbering; earlier versions
number some of them differently.

### What implements the paper and what goes beyond it

Part of this repository implements the paper.  Part of it goes beyond the
paper and is experimental.

| Worked examples | Input | Status |
| --- | --- | --- |
| 1 to 6 | `X` projective over a field | **The paper's setting.**  Computed by Algorithms 1 to 5 of the paper.  The examples themselves are not in the paper. |
| 7 to 10 | `X` projective over an affine base | **Beyond the paper, experimental.**  The paper's algorithms, with some steps changed, in a setting the paper does not treat. |
| 11 | the same, with a flip that is not the last step | **Beyond the paper, experimental.**  Uses one construction that is not in the paper and whose termination is not proved. |

The experimental part follows the paper's algorithms in outline.  Some steps
are changed or replaced, mainly to make the computations feasible.  Those
changes were made by AI systems, and the author has not checked them.  They
are checked by computation and have not been refereed.
[docs/BEYOND-THE-PAPER.md](docs/BEYOND-THE-PAPER.md) lists every difference
from the paper.

### 📖 Read the manuals

| package | what it does |
| --- | --- |
| **[MMPComputation](https://takehikoyasuda.github.io/Coding_MMP/)** | nefness of the canonical divisor, nef thresholds, contractions, and the top-level three-dimensional MMP driver |
| **[SteinFactorization](https://takehikoyasuda.github.io/SteinFactorizationM2/)** | Stein factorization of a projective morphism given by its graph |
| **[FlipComputation](https://takehikoyasuda.github.io/flip-computation/)** | relative canonical models, which are flips when the contraction is small |

Every function is documented with a worked example, run by Macaulay2 with its
real output shown, so what these packages compute can be read without
installing anything.  The pages are rebuilt from source on every push, and a
build fails if any example stops working.

### 🧮 See the computations

**[Worked examples](https://takehikoyasuda.github.io/Coding_MMP/examples.html)**
is the page to start from if the question is what has actually been computed
rather than what each function does.  It walks through eleven examples: the nef
threshold and contraction of `P3`, a quintic threefold as a minimal model, the
Segre threefold's fibre-type contraction, a Stein factorization whose finite
part has degree two, the blow-up of a line and the two-step program
`Bl_L(P3) -> P3 -> point`, a toric flip, a minimal model program that finds a
flipping contraction by itself and flips it, a program three steps long, a
program three steps long that ends in a flip, flips and a divisorial
contraction of threefolds that are not toric, and a program that goes on after
a flip.  Each has a brief mathematical
account and the Macaulay2 session that produces it.  The page is in two parts.
Part I, the first six, stays inside
the paper's setting, with monograded varieties and bigraded rings only as
graphs of morphisms.  Part II, the last five, goes beyond the paper and is
experimental: it keeps the single grading and drops
`R_0 = k`, so that `X` is projective over an affine base, which is where the
standard three-fold flips live and where a program can run for more than one
birational step.  The sources are in [`examples/`](examples/README.md).

## Checkout

```sh
git clone --recurse-submodules <repository-url>
cd Coding_MMP
make test-upstreams
```

For an existing checkout:

```sh
git submodule update --init --recursive
```

Development is on Macaulay2 1.26.06.  CI installs whatever the Macaulay2
Ubuntu PPA currently ships -- 1.26.11 as of 2026-12-20 -- and the regression
suites, the manual, and the worked examples all pass there too.

## Repository layout

| Path | Role |
| --- | --- |
| `third_party/SteinFactorizationM2` | bigraded Hom and Stein-factorization prototype |
| `third_party/flip-computation` | relative canonical model / flip prototype |
| `MMPComputation.m2` | integration package for nefness and contraction algorithms |
| `tests/` | integration-layer regression tests |
| `docs/IMPLEMENTATION-STATUS.md` | trusted scope, known failures, and paper-to-code map |
| `docs/ROADMAP.md` | implementation order for the full MMP |
| `docs/PAPER-SYNC.md` | what the paper's revision changed, what has been followed, and what is outstanding |
| [`docs/BEYOND-THE-PAPER.md`](docs/BEYOND-THE-PAPER.md) | which parts implement the paper, which go beyond it, and every difference from the paper |
| `scripts/test-upstreams.sh` | reproducible baseline test runner |
| [`examples/`](examples/README.md) | the worked-examples page: example sources, captured Macaulay2 transcripts, and the page builder |
| [`research-log/`](research-log/README.md) | archived cost measurements, root-cause investigations, and negative results from performance work; not required reading to use the package |

## Stein graph status

`SteinFactorization` implements the graph construction in the paper as the
kernel of

```text
B tensor C^[k]  -->  R_gamma.
```

The output ring contains the source and Stein coordinates, but not the original
target coordinates. Dimension regressions detect the extra scaling parameter
that an earlier construction produced. See `docs/IMPLEMENTATION-STATUS.md` for
the verification scope and remaining review items.

## MMP integration package

The integration API is implemented in `MMPComputation.m2`.  In most cases,
start with the top-level driver:

```m2
needsPackage("MMPComputation", FileName => "MMPComputation.m2");
R = QQ[x0,x1,x2,x3];
result = threefoldMMPData(R,1);
result#"terminationType"
```

Here `R` is the homogeneous coordinate ring of the projective threefold and
`1` means that `K_X` itself is Cartier.  More generally, the second argument
is a known positive integer `a` such that `a*K_X` is Cartier.  If it is not
known, compute it with `canonicalIndexData R` first.

The lower-level entry points are useful when only one stage is needed or when
inspecting an intermediate certificate:

```m2
needsPackage("MMPComputation", FileName => "MMPComputation.m2");
result = canonicalNefData(R, a)
answer = isCanonicalNef(R, a)
thresholdData = canonicalNefThresholdData(R, a)
lambda = canonicalNefThreshold(R, a)
contraction = canonicalContractionData(R, a)
```

Choose an entry point by the answer you need:

| Question | Function | Result to read |
| --- | --- | --- |
| Run the complete program | `threefoldMMPData(R,a)` | `result#"terminationType"` and `result#"numberOfSteps"` |
| Is `K_X` nef? | `isCanonicalNef(R,a)` | a Boolean |
| What is the nef threshold? | `canonicalNefThreshold(R,a)` | a rational number; call only after `K_X` is known not to be nef |
| What is the Cartier index? | `canonicalIndexData R` | `result#"index"` |
| How was an answer certified? | the corresponding function ending in `Data` | the returned `HashTable` fields |

As a naming convention, functions ending in `Data` expose detailed
intermediate objects and certificates.  They are mainly for diagnosis and
mathematical inspection; the shorter functions are the clearer starting
point.

These functions assume that `R` presents a normal log terminal projective
threefold.  They do not verify normality or log terminality.  The
implementation follows the paper's parallel search using reflexive
pluricanonical divisors and effective base-point-free tests of positive
perturbations.  When the canonical divisor is not nef, the threshold API
implements the paper's dyadic bracketing and finite rational candidate search.
The contraction API constructs the complete-linear-system graph at the
threshold and computes its connected-fibre part with Stein factorization.  Its
result records source and target dimensions, dimension drop, and whether the
contraction is birational or of fibre type.  All public contraction and
relative-model graphs use the common `GraphMorphism` representation;
`mmpGraphMorphism` adapts legacy integration or Stein graph tables.
For a birational result, `relativeCanonicalModelData(contraction)` computes the
next model over the contraction target, using the identity model when the
canonical algebra is already trivial and `FlipComputation` otherwise.
`relativeCanonicalModelIsomorphismData(model)` records whether that model is
the identity, certified by the locally-free locus of its blow-up ideal.
`mmpStepRecordData` retains both morphism graphs and records fibre, divisorial,
flipping, or mixed step metadata.  The original contraction's smallness is
computed from the codimension of the support of the second exterior power of
relative differentials; an explicit certificate can also be supplied.  The
[smallness criterion](docs/SMALLNESS-CRITERION.md) records its assumptions,
justification, and independent regressions.
For a nonidentity relative model,
`relativeModelInverseRationalMapData(model)` gives explicit homogeneous
coordinates for the rational inverse of its projection, and certifies them
against both the model and graph equations and the Rees-center base locus.
When Rees generators have different weighted degrees, `b2mDiagonalData`
chooses an interior integral diagonal and converts the skew fibre grading to
positive weights before constructing the same graph and inverse certificates.
The end-to-end entry point is `threefoldMMPData(R,a)`.  It returns the recorded
graph sequence and terminates at either a minimal model or a K-negative
fibration.
`threefoldMMPData(R,a,steps)` resumes from a current model while preserving an
independently certified nonterminal prefix, which is useful for long computed
birational steps and checkpointed runs.

Every top-level result has a Boolean `"conclusive"` field.  If it is `true`,
read `"terminationType"` (`"minimal model"` or `"K-negative fibration"`) and
`"steps"`.  If it is `false`, `"phase"` identifies the bounded search that
stopped; the partial data and completed steps are retained in the result.

The package does not compute the relative Picard number.  The fibration result
certifies a connected-fibre morphism to a lower-dimensional target for which
`-K_X` is relatively ample, but makes no relative-Picard-number-one claim.

## Documentation

`MMPComputation.m2` carries a standard Macaulay2 package manual (`doc ///...///`
blocks after `beginDocumentation()`) describing each public function's usage,
inputs, and outputs, with runnable examples for the top-level API. It also has
one topic page rather than a function page, *the relative setting over an
affine base*, which explains how to present `X = Proj R` as projective over the
affine `Spec R_0` — the setting where the standard three-fold flips live and
where a program can run for several birational steps, which goes beyond the
paper and is experimental — what the contraction
results then report, and the four things worth knowing before presenting an
input that way. Build and browse it with

```sh
make install
```

The install target installs the pinned `SteinFactorization` and
`FlipComputation` dependencies before installing `MMPComputation`; this is
required because documentation examples are checked in fresh Macaulay2
processes whose working directory is not the repository.  Then browse the
manual in Macaulay2 with

```m2
needsPackage "MMPComputation";
viewHelp "MMPComputation";
```

`installPackage` also runs and validates every documented example as part of
building the manual.

The two dependencies carry their own manuals, built in place without installing
by `make docs` in `third_party/SteinFactorizationM2` and
`third_party/flip-computation`.

All three manuals are also published, rebuilt from source on every push:

- [MMPComputation](https://takehikoyasuda.github.io/Coding_MMP/)
- [SteinFactorization](https://takehikoyasuda.github.io/SteinFactorizationM2/)
- [FlipComputation](https://takehikoyasuda.github.io/flip-computation/)

The generated html cannot simply be uploaded: Macaulay2 writes these pages for
a local installation, with the stylesheet, the KaTeX scripts that render the
mathematics, and every link to a core Macaulay2 node given as absolute paths
into the M2 installation directory, so served from anywhere else they come out
unstyled with the mathematics as raw TeX and those links dead.  Each
repository's `.github/make-site.sh` repairs that -- copying the style assets in
beside the pages, repointing them, and sending the core-documentation links to
macaulay2.com -- and adds a banner saying the package is not part of the
Macaulay2 distribution, which is where a package's documentation would
otherwise become browsable online.

Regression tests in `tests/` are run with `make test-core`; a separate slow
capstone test (a two-step MMP computed end to end, `~15` minutes of cpu time)
is run on demand with `make test-slow`.  The `Tests` workflow runs
`make test-core` and `make test-upstreams` on every push, to any branch, and
builds the manual and the worked examples without publishing them; only a
push to `main` redeploys the site.  The slow test is not run in CI.

## Use of AI

The integration-layer code, tests, and documentation in this repository were
written essentially by an AI system (Claude), with edits by the author.
ChatGPT was also used during development, mainly for design and algorithm
discussion.  The author has read the AI-written material and believes it to be
correct, but has not checked every detail.  For an input in the paper's
setting the underlying algorithms are the ones in the paper above.  The parts
that go beyond the paper -- the relative setting over an affine base and the
multigraded entry points -- are experimental: there the algorithms follow the
paper's in outline, with changes that were made by AI systems and that the
author has not checked;
[docs/BEYOND-THE-PAPER.md](docs/BEYOND-THE-PAPER.md) says what differs.
Everything added here is checked against the regression suite in
`tests/`, so large errors are unlikely, but this is a research prototype, not
verified software.

## License

This repository's integration-layer code (`MMPComputation.m2`, `tests/`,
`scripts/`, `research-log/`) is dedicated to the public domain under CC0 1.0,
the same license as both pinned implementation submodules; see
[LICENSE](LICENSE).
