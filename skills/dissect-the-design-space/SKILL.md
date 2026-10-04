---
name: dissect-the-design-space
description: >-
  When several systems share a name or keywords — async/await across
  languages, "serializable" across databases, "agent" across frameworks,
  "consensus" across protocols — and the shared vocabulary is being read as
  shared semantics, dissect them into a design space: find scenarios on which
  they disagree, derive one dimension per independent decision behind each
  disagreement, place every instance, then count the product and read its
  empty cells. The failure it prevents: a family taxonomy that fits by
  assertion — dimensions that change nothing observable, coordinates that do
  not predict behavior, a "design space" named but never counted. Triggers on
  cross-system comparison, porting knowledge between ecosystems, spec and
  standards review, choosing among implementations, and designing a new member
  of an existing family.
---

# dissect-the-design-space

Distilled from Gray, Krishnamurthi & Crichton, "A Design Space Exploration of
Async/Await" (arXiv:2608.20677): seven runtimes, one keyword pair, three small
programs, and no two rows of outcomes alike. Organon: P1 enumerate + P5
dimensionalize + P12 combine + P11 gap-find + P19 oracle. Phase: SENSE ->
ORIENT -> GENERATE -> JUDGE. Respiratory: expand through divergences, compress
into dimensions, expand again through the product.

## Procedure

1. **Open with a divergence witness.** Before any taxonomy, write the smallest
   scenario on which the instances disagree and run it on each — observed, not
   recalled. Tabulate instance × scenario -> outcome. Identical rows are a
   cluster to split: find the scenario that splits them, or record them as one
   instance.

2. **Fix the inclusion criterion and the denominator.** State what counts as a
   difference (the paper: presence or order of observable effects; excluded:
   ergonomics and performance) and which instances are in — the focus set and
   the examined-but-unfocused set — with sources: specs, design records, and
   reports of surprise. Each report of confusion points at a dimension.

3. **Walk the lifecycle for dimensions.** Organize by the life of the thing
   (start -> end -> interruption), not by instance. At each stage ask which
   decision an implementer cannot avoid; each independent decision is one
   dimension with named points. A dimension enters only with a witness: a
   scenario whose outcome flips when that decision changes.

4. **Type the dependency structure.** Mark conditional dimensions (applies
   only when another takes a value) and value entailments (a program that has
   exited cannot reraise). Name the absent point explicitly ("no
   cancellation") instead of leaving instances blank.

5. **Place every instance exactly.** Each instance gets a point on every
   dimension, `n/a` under a stated condition, or `unplaceable` with the reason
   (C++20 coroutines: every axis configurable — a generator of the space, not a
   point in it). Configurable instances give their default and their range.

6. **Count the space and read it.** Compute the naive product, the conditional
   count, and occupancy. Compute pairwise distances and the minimum separating
   set of dimensions. List the empty cells and label each incoherent (name the
   entailment), unexplored (a design opportunity), or historical accident.
   Co-occurrences inside the occupied set are hypotheses until an empty cell
   is shown incoherent.

7. **Build the model the dimensions decide, and check it against reality.**
   Attribute each rule of an executable model to the dimension it decides, then
   differential-test it against the real instances: generated scenarios, many
   runs per scenario for nondeterminism, the oracle `real outcomes ⊆ model
   outcomes`, verdicts producible / unreachable / inconclusive under a stated
   budget. The strong form generates the model from the coordinates, so an
   empty cell can be executed.

**The gate**

Coordinates explain behavior in both directions, checked by execution on the
witness table:

- *No hidden dimension.* No two instances with different observed outcomes
  share a coordinate vector; if two do, a dimension is missing.
- *No idle dimension.* Every dimension carries a witness on which it changes an
  outcome; a dimension without one is ergonomics or prose, and is cut.
- *Closed placement.* Zero blank cells in the instance × dimension table.
- *Counted product.* The conditional count and occupancy are stated, and every
  empty cell examined carries its label.

A comparison table without witness scenarios, or a design space whose size was
never computed, does not pass.

## Example

Applied to the paper itself (2026-10-03). Its nine dimensions pass the witness
clause — each has a program and per-runtime traces — and its placement table
closes, with C++20 honestly unplaceable. The count it never states: the naive
product is 1,728; its own conditionals give 972; adding "no cancellation"
(JavaScript, C#) and "terminated forbids reraise" gives 900. Seven runtimes
occupy seven. Tokio and Smol sit one dimension apart (reference strength),
JavaScript and C# two, and three dimensions separate all seven. The paper stops
short at step 7's strong form: its Redex artifact is one rule file per runtime
over a shared platform, so no empty cell — aware top-down cancellation,
transient cancellation under scoped extent — can be run. The move it leaves
open: split the rules per dimension, generate the 900 models, run the witness
and fuzz corpus through each, and measure the behavioral quotient — how many of
the 900 designs any program can tell apart, and the smallest witness suite
that separates them.
