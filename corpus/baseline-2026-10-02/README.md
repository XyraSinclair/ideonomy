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

Neither atlas arm beats plain. By the prediction set before the run,
the atlas is a curiosity on this kind of work. The judges' reasons say
how it lost: plain wins by catching the concrete trap (a precision
mismatch between two time types, a sibling variant left untyped, a
per-call cost the change quietly adds). Map-fed answers spend their
attention on the mechanism the map names and miss the detail that would
have bitten. On the one situation that was a real decision between
outcomes, matched won on both seats with a three-outcome decision table.
Matched over random says the routed content helps a little relative to
other maps; it does not recover what any map at all costs.

Limits: eight items, one answerer per arm (answerer variance is folded
into the arm), and a queue made mostly of implementation tickets rather
than open decisions; the atlas was built for the second. The run that
would test its home ground samples real decisions (what to build, whom
to trust, when to stop) and nothing else. Until that run, consult is not
advice to give an engineer mid-task.
