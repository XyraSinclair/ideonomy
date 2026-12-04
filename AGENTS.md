# For agents working on this repo

Run `make test` before and after any change. The suite is offline,
dependency-free (GHC and its boot libraries only), and fast; it also
machine-enforces the invariants below (`test/ConsistencyTest.hs`), so a green
run is the gate. `make` builds `bin/ideonomy`, the one binary every skill
shells out to.

## Invariants

- **ORGANON.md ↔ `src/Ideonomy/Primitives.hs` are one catalog in two forms.**
  Change one, change the other, same commit.
- **Prose counts are derived, never asserted.** If you add a primitive, a
  skill, or a division, the tests will name every doc that carries the count.
  Do not hardcode catalog counts inside `.hs` prose.
- **Skill dirs are self-contained**: `skills/<name>/SKILL.md`, frontmatter
  `name` equal to the directory name, `description` carrying both the move
  and its trigger. Every skill appears in `skills/README.md`; the router
  (`route-to-the-right-move`) may only reference skills that exist.
- **Every relative markdown link must resolve.** No links to private or
  sibling repos.
- **`corpus/` is one place.** Production drivers and ledgers at the top;
  acquisition and extraction staging under `corpus/source/` with its
  `MANIFEST.md` as the coverage denominator. Raw scans stay gitignored there.

## Doctrine

- **Gates are the product.** A new skill without an anti-fool-yourself gate
  is copy, not a skill. A new engine feature without an offline test is a
  claim, not a feature.
- **Promote down, not up.** Grow the catalog by adding primitives/operators/
  divisions, not by adding compound recipes; compounds live only in
  `skills/` and must name the primitives they compose.
- **The catalog applies to itself.** Substantive changes should say which
  primitives they exercised (P11 gap-find, P22 refute, P35 self-modify) and
  honest failures are recorded, not hidden (`docs/premier-skills.md` shows the
  form).
- **Boot libraries only** in `src/` (what GHC ships: base, containers,
  parsec, process, directory, filepath, time). Any model dependency stays
  behind `Ideonomy.Models.command` (any CLI is a model).
- **The public register is austere.** Front-page copy (README, plugin
  metadata, install.sh) carries no internal model pet names (run labels
  belong in ledger data and `docs/fieldnotes.md`), no agent-facing
  internal-speak, no self-congratulatory naming, and no changelog
  accretion — dated fieldwork narratives go to `docs/fieldnotes.md`.

## Public and private

This repository holds everything, public and private, and lives in a private
home kept on more than one host.
The public repository is a projection of it: `private/publish` copies only the
paths listed in `PUBLIC`, and only after its gate has read every outgoing line.
A new corpus directory or document stays private until a line in `PUBLIC`
names it, and adding that line is Xyra's decision. Nothing under `private/`
can be projected; the evaluation lab (situation bank, census and arena runs,
blind-judging briefs) lives in `private/lab/`. Blind keys and pseudonym
tables live outside the repository so that no judge reading a run can find
them. Once per clone: `git config core.hooksPath private/hooks`.

Maps, briefs and counts may go public; the situations that aimed or tested
them may not. A public record cites withheld situations only by their random
`withheld-…` tokens and never restates one.

## Release

`src/Ideonomy/Version.hs` == `.claude-plugin/plugin.json` version ==
`.claude-plugin/marketplace.json` plugin version. `claude plugin validate .`
must pass. Tag releases `vX.Y.Z`.
