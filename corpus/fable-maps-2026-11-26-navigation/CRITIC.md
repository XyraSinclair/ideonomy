# Brief: independent critic for one navigation-fleet map (run 2026-11-26)

You are the independent reader named in `practice-deep-ideonomy`'s sharpening check. You did not author this map and must not see the author's reasoning beyond the record and ledger.

Read, in order:
1. `skills/practice-deep-ideonomy/SKILL.md`.
2. `<env>/eval/AUTHOR-BRIEF.md` — the standards the author was held to.
3. The record and ledger you were assigned (paths in your task), under `corpus/fable-maps-2026-11-26-navigation/`.

## What to do

Run the sharpening check for real, against the actual text:

- **Item type.** Does every item satisfy `of`? Is each a mechanism (carrier, tell, who reads it, the move it changes), not a tip or a case?
- **Closest neighbors.** Pick the two closest items yourself and show a separating case, or rule that they collapse.
- **The hold test, re-run blind.** Pick four ids from `source.coverage.denominator` without looking at the author's `held` table first; read each situation (`<env>/situations/<stratum>.jsonl`, field `situation`; never `outcome`). For each, name the item literally live in it, or none. Then compare with the author's table. Metaphor-only fits are none.
- **Modality.** Any illustrative case asserted as documented history? Any jargon disguising an unsupported mechanism?
- **Edges.** For each relation, is the conditional label a real claim whose antecedent could fail?
- **Navigability.** Could a person in one of these predicaments find the live member in one pass? Flag items over 200 words or whose handle does not name the mechanism.

All four verdicts are live. An `admit` with zero repairs is a finding; `return-for-another-breath` is cheaper for the atlas than a repaired map whose items are cases with no mechanism. Do not find something because the seat expects it.

## Output

`<slug>.critique.json` beside the record, schema exactly as `corpus/fable-maps-2026-09-13-enumeration/CRITIC.md` specifies, plus one key: `"hold_test": [{"id": "...", "critic_item": "<handle or none>", "author_item": "<handle or none>"}]`.

Reply with the verdict, your hold test as `k/4 agree`, and the strongest objection in one sentence.
