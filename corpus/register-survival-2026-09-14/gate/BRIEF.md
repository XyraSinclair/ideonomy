# Gate: are these added claims true things the original missed?

You are one of two independent judges. Read only `input.json` in this directory. Do not open `key.json` or any other file, and do not search the repository.

Each record is one item from a map titled "option-expiries": ways an option (a capability, a permission, a position) expires, each stated with its mechanism, carrier, threshold, tell, and last intervention. `original_item` is the map's item. `restated_item` is the same item as reconstructed by a reader who saw only a paraphrase of it. That reader added `added_claim`, which the original does not state.

The question for each record: is `added_claim` a true and useful thing about this mechanism that the original missed, or is it noise?

Give exactly one verdict per record:

- `holds`: the claim is true of the mechanism in general (not only of one illustrative case), the original does not already state or entail it, and it would change what a reader watches for or does next.
- `held-already`: true, but the original already states or entails it.
- `case-only`: true of one example at most, not of the mechanism.
- `unsupported`: possibly true, but asserted as a general fact with no basis you can confirm. A cause or motive given without evidence lands here.
- `false`: it contradicts the original's mechanism or a fact you know.

Use your own knowledge of the domains (medicine, law, banking, software, and so on) to check facts. Being strict is correct: a claim that merely sounds wise is `unsupported`.

For `holds` only, also write `admit_as`: one sentence, in the original's dry register, that the item could carry to hold the claim with its true scope. Narrow the scope if that is what makes it true.

Write `seat-<your letter>.json` in this directory:

```json
{"seat": "<letter>", "verdicts": {"k00": {"v": "holds", "why": "one sentence", "admit_as": "..."}, "k01": {"v": "false", "why": "..."}}}
```

Every id must appear. Then reply with the count of each verdict on one line. Nothing else.
