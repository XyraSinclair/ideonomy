# Baseline: does consulting the atlas beat not consulting it? (2026-10-02)

Every experiment before this one measured the atlas against itself
(fences, holonomy, registers, stakes, stance). None asked whether a
reasoner given the atlas thinks better than one without it. This run
set out to ask: real open decisions from an operator's work queue, chosen
by fixed seed before any map was seen, answered by one model in three
arms (plain; with the two maps `consult` returns; with two maps consulted
for a different situation), judged blind.

It stopped at the door. On the eight sampled decisions, `consult --k 2`
returned the same two maps (context-horizons, composition-yields) for
seven. The census over every long open row in that queue:

| rows | distinct top-1 maps | context-horizons | composition-yields | form-yields | denominator-manufactures |
|---|---|---|---|---|---|
| 385 | 17 of 90 | 224 (58%) | 63 | 22 | 21 |

Those four maps are the 2nd, 5th, 3rd, and 1st largest records of 90 and
take 330 of 385 first places (86%). The score (`Consult.hs`: Σ idf ·
log1p(tf) over matched query tokens) has no length normalization, so a
map with more vocabulary contains more of any long query's words and
wins on size. The matched and mismatched arms would hand a reasoner
nearly the same maps, so the three-arm design cannot discriminate until
`consult` routes.

Limits: the queue is engineering-heavy, so part of the concentration may
be honest (the atlas holds no map about software bugs); length alone
does not explain why the winners are these four rather than other large
maps. Raw situations and consult outputs are an operator's private
internals and are kept off this repo; counts only.

Fix, same day: `consult` now scores BM25 (k1 1.2, b 0.75, length = a
record's weighted token mass). Same 385 rows:

| scoring | distinct top-1 maps | top map share | next four |
|---|---|---|---|
| Σ idf·log1p(tf) | 17 | context-horizons 58% | composition-yields 63, form-yields 22, denominator-manufactures 21, window-successions 14 |
| BM25 | 39 | context-horizons 31% | environment-loops 59, composition-yields 50, window-successions 34, form-yields 17 |

Denominator-manufactures, the largest record, drops out of the top
eight. Context-horizons keeps the lead, plausibly on merit: the queue is
an agent fleet's work, and context limits are its weather. Short
situations still route to the obvious map ("a permission that lapses if
nobody renews it" → option-expiries). The three arms can now differ;
they are the next run.

## The three arms (run 2026-10-02, after the fix)

Eight open items from the queue, sampled by seed before any map was seen.
One Fable answerer per arm, same brief, at most 220 words of advice
each: plain (situation only); matched (plus the two maps BM25 `consult`
returns); random (plus two grown maps drawn by seed from those no sampled
situation was routed to). Atlas arms were told to use what helps and
never to name the maps. Mean length 209 / 214 / 225 words; no answer
mentioned the atlas. Two blind Fable seats ranked the three per
situation under shuffled letters on one question: which would most
improve what the operator does next.

| | plain | matched | random |
|---|---|---|---|
| ranked first, seat p | 6 | 1 | 1 |
| ranked first, seat q | 5 | 2 | 1 |
| Borda points, p / q | 13 / 12 | 7 / 8 | 4 / 4 |

The seats gave identical full rankings on 7 of 8 situations. Matched
beats random in 5 of 8 head-to-heads.

Neither atlas arm beats plain. The judges' reasons say how it lost: plain wins by catching the concrete trap (a precision
mismatch between two time types, a sibling variant left untyped, a
per-call cost the change quietly adds). Map-fed answers spend their
attention on the mechanism the map names and miss the detail that would
have bitten. On the one situation that was a real decision between
outcomes, matched won on both seats with a three-outcome decision table.
Matched over random says the routed content helps a little relative to
other maps; it does not recover what any map at all costs.

Limits: eight items, one answerer per arm (answerer variance is folded
into the arm), and a queue made mostly of implementation tickets rather
than open decisions; the atlas was built for the second. The section
below reads the same result from principle rather than from the score.

## Asked honestly (2026-10-10)

The run above held inference fixed and asked the atlas to be a better
prior under the same 220 words. That is the wrong frame for it. The
atlas is a bank of ninety precise questions; the principled consult asks
every one of a situation and is allowed to answer *none*.

Done as one `judge` call per situation (each map's `of` as a yes/no over
the situation; `~/x/jev/typed-judgment`), with the lexical router shown
beside it:

| sample | situations | maps firing at p ≥ 0.5 | lexical top-2 |
|---|---|---|---|
| open items from the same work queue, fresh seed | 8 | 2 weak fires (0.54 each); in both, the item-level choice answers none-of-these (0.92, 0.94) | always returns two maps |
| decision-shaped messages from the operator's own chat history (60 candidates, 8 by seed) | 8 | 0; best p 0.49 (negotiation → deal-flow-sources, with negotiator-check-loops 0.37), 0.46, 0.43 | always returns two maps |

Read in order:

1. The lexical router cannot say no. Every situation got two maps, and
   the arms above measured the cost of forcing an answer. The ranking
   `judge` gives is sensible (the negotiation question lands on the two
   negotiation maps; a note on agency lands on the leverage maps); it
   just does not assert, and `judge`'s own evaluation says its ranking
   is better than its threshold (EVAL.md: noul AUROC 0.83–0.94 against
   0.70–0.86 accuracy at p > 0.5).
2. The maps are precise instruments by construction, so most situations
   are instances of none of them. Ninety maps do not cover
   situation-space; the honest router shows where they do not.
3. A situation that fires no map is the gap. That is Gunkel's loop
   with real tension in it: `consult` says *none* → the situation goes
   to `widen` as the list the catalog lacks → `climb` grows it under the
   gate. Growth directed by where people's situations actually fall,
   rather than by the catalog's view of itself.

Built the same night: `consult` is judgment over every map with a
*nothing holds* answer (exit 1, nearest three named), then a
which-member choice with none-of-these for each instrument that holds;
the tokenizer, idf and BM25 scoring are gone. On the same sixteen
situations, four hold — velocity-bottlenecks 0.68 on a backfill whose
gate stalled, decision-tree-topologies 0.77 on a cross-venue key design,
deal-flow-sources 0.58 on the negotiation question, leverage-discoveries
0.58 on the note about agency — and twelve say none. Canon lists are
asked only on request: their `of` is a chart title, and a title put to
the judge reads as topical relevance and fires on everything (six of
532 held for a one-line situation; forty-two for a long one).

## The loop closed once (2026-10-10, late)

`widen` now takes a situation. The deepest none of the sixteen — a
parser-leniency design, nearest map 0.05 — was handed to it: eight
specs proposed, two kept by the gate (*representational-boundary-
failures*, "a failure of a parsing or interpretive system to
distinguish between a container and its contents"; *robustness-
principle-implementation-patterns*). One `climb` breath grew the first
0 → 14. Re-consulted, the same situation now reads 0.34 against that
list (nearest, from 0.05); at `--hold 0.3` the member read names XXE at
0.85 with none-of-these 0.88 — adjacent, not it, and the judge says so.
One breath moved a none most of the way to a hold without a human
naming the list. The situation itself is consumed, never stored: only
the spec is written.
