# Brief: author one ideonomic map for the navigation fleet (run 2026-11-26)

Make one **ideonomic map** for the Ideonomy atlas (`.`). Unlike every earlier fleet, this one is aimed by evidence: 684 real predicaments, condensed from public posts and a withheld stratum, were each asked of all 91 existing maps by an independent judge. Your territory is a family of mechanism that real situations needed and no map held. The map succeeds only if it holds those situations: a reader navigating one of them sees something the situation alone did not give them.

Read first, in this order:
1. `skills/practice-deep-ideonomy/SKILL.md` — the practice.
2. The admitted map `option-expiries` in `data/grown.jsonl` — one admitted record. Your output must have exactly this schema (same keys, same nesting). `bin/ideonomy check <path>` is the gate.
3. `corpus/climb-ledger/option-expiries.jsonl` — the per-breath ledger form.
4. Your spec (in your task): slug, `of`, territory, the denominator of situation ids, seed members, nearest existing map. If the spec has `train` and `test` lists, the denominator is split: read only the `train` situations. The `test` situations, and the other ~650 in the bank, are held out to measure whether the map generalizes; reading them voids the measurement.
5. The training situations themselves (or the whole denominator when no split exists): each id `<stratum>-NN` is a line in `<env>/situations/<stratum>.jsonl`; ids from a withheld stratum are pseudonymized in published records. Read the `situation` field. Do not read `outcome`: outcomes are held out to judge the map later.
6. `python3 <env>/eval/show.py <map>` for the nearest existing maps your spec names. Your map must not restate any existing list (`bin/ideonomy canon --tier grown ls`); where an item is adjacent to one, say what it adds.

## Standards (the gate; a map that fails them is copy, not a map)

- Every item is a distinct **mechanism**, not a theme, tip, or example: what the mechanism is made of (its carrier), the tell a person inside the situation can read, who can read it, and the move that changes once it is read.
- **It must generalize, not memorize.** An item is a mechanism that recurs across unlike situations, never a portrait of one: no item may carry a situation's particulars (its numbers, its named statute, its specific objects) as its mechanism; such detail may appear only as one case among several. A map that is one item per training situation has overfit.
- **It must hold.** Before finishing, test every training situation against your items: for each, name the item that is literally live in it, or say none. At least half the denominator must hold an exact member, and the map must also reach beyond its denominator into unlike territories (cases from at least three other domains: law, medicine, trade, war, science, households, institutions, history). Record this test in `source.coverage`, keeping the exemplar's `universe` and `breaths` keys and adding `"denominator": [ids you read], "held": {"<id>": "<item handle>"}, "unheld": [ids]`.
- **Navigable.** Each item opens with a memorable handle and a colon, then the mechanism. Keep each item to 200 words or fewer: density comes from distinctions, not clauses. A reader holding the map in a live predicament must be able to find the live member in one pass.
- Cases are real and checkable, or labeled by modality (observed, analytical, speculative). Never present an illustrative case as documented history. Public-post situations may be described generically ("a tenant whose landlord..."); never cite situations from the withheld stratum or their details.
- Each relation `label` is a conditional claim whose antecedent could fail; the edges together show a fork, loop, dependency, incompatibility, or passage the bare list conceals.
- 14–18 items is a work bound, not a target.

Register: written for someone in the middle of the predicament or advising them, operator-grade and concrete. Banned: consultant vocabulary, motivational tone, prompt-craft vocabulary, organon labels (no P-numbers), any item that is a tip.

## Outputs

- `corpus/fable-maps-2026-11-26-navigation/<slug>.json` — the full record, one JSON object, `name` == `<slug>`, `made_by` "fable(deep ideonomy; navigation fleet, 2026-11-26)", `source.tier` "grown", `source.kind` "map".
- `.../<slug>.ledger.jsonl` — one line per breath, schema as the exemplar ledger (`reviewed_by: "pending"`). Write the record and the first ledger line as soon as breath one is done, then overwrite after breath two.

Run `bin/ideonomy check <path>` (from the repo root) until it passes. Touch nothing else in the repo. Final reply: slug, held/denominator, and the single most surprising item's handle. Nothing else.
