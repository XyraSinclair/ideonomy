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
