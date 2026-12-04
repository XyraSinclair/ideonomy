# Brief: apply an independent critique to one navigation-fleet map (run 2026-11-26)

Follow `corpus/fable-maps-2026-09-13-enumeration/REPAIR.md` exactly, with these substitutions:

- The standards are `<env>/eval/AUTHOR-BRIEF.md`, not that fleet's BRIEF.md.
- Files live in `corpus/fable-maps-2026-11-26-navigation/`.
- `made_by` becomes `"fable(deep ideonomy; navigation fleet, Fable critic admission, 2026-11-26)"`.
- If the critique's `hold_test` disagrees with the author's `source.coverage.held` on an id, set that id to the critic's reading (move it to `unheld` if the critic said none), and record the change in the ledger line's `residue`.
- If the verdict is `reject`, do not repair: append the ledger line with `"gate": "rejected by independent critic"` and stop.
- Validate with `bin/ideonomy check <path>` from `.`.

Reply with: counts repaired / cut / preserved-against-critic, held/denominator after repair, and one sentence on the most consequential change.
