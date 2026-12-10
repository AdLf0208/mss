# mss — Moog's Soaring Structures (Horizon port)

Skills: superpowers/using-superpowers,writing-plans,test-driven-development,systematic-debugging,verification-before-completion; BeautifulRust/rust-best-practices

## Identity

- Campaign pin: Horizon `11cd4438f756aa5ed1fb90802dfde0cf7a9e38be` + horizon-mixins
  `e59da9094f0c2fdda6c627fe9eff22dec6a906f0` (SDK `ports/_shared/sdk/11cd443/`,
  `api = "0.2"`, game 26.3). Package `ports/mss/mss.hmod` 0.1.0, 5,059,135 B,
  SHA-256 `aa9fa862e0fb8e2979a79ca45014b7c84a97d1d67ad0f847e22b2d077d3da91b`, 366 entries.
- Class `content`, tier `data`, kind mech/core, priority P1 (ledger row).
- Licence: **LGPL-3.0-only, rank 1 (copyleft, publishable under the same licence
  with the complete corresponding source)**. Load-bearing: `COPYING` in this port
  is the GPLv3 text the LGPL incorporates, `LICENSE` is the LGPLv3 text, and there
  is **no ARR dual-licence for the templates** (unlike MES) — the jar's own
  `META-INF/neoforge.mods.toml`, `META-INF/mods.toml` and `fabric.mod.json` all say
  LGPL-3.0, and the upstream repo root `LICENSE` is LGPL-3.0. Ledger/`atm10-sources.csv`
  say GPL-3.0-only; the jar wins (same correction `LICENSE-NOTICE.md` records; the
  ledger row is orchestrator-owned and not edited here). **Publishable: yes** (rank 1,
  source shipped in the port tree; orchestrator publishes, this slice does not).
- The port ships the licence texts, `LICENSE-NOTICE.md`, `patches/` +
  `tools/apply_patches.py` and the carry tooling (`tools/carry.sh`,
  `tools/verify_content.py`), i.e. the complete corresponding source, following the
  `mvs` precedent exactly.

## Upstream analysis

- Jar: `MoogsSoaringStructures-universal-1.21-2.2.0.jar`, 5,022,443 B, 413 entries,
  SHA-256 `2caca5b2dab3ea4541eb3207bab9d5efcc034e3bf7d89788fd95d7b582d24ed2`
  (SHA-1 `1284c673b46a50b0557c2c018f677323484665f6`), kept in
  `ports/_shared/licence-cache/`. 0 classes: the jar is pure data.
- Repo `https://github.com/FinnSetchell/MoogsSoaringStructures`, tag `2.2.0-1.21`,
  commit `998a6e153767b3cd68125700d835fa8c28e4fe22` (shallow clone under
  `ports/_shared/upstream/mss/`, deleted after these findings were recorded).
  Every `data/mss/**` file in the jar is byte-identical to that tag (measured by
  the first agent). Files read: root `LICENSE`/`COPYING`, `gradle.properties`
  (`mod_version=2.2.0`), and the jar's worldgen JSONs (all 35 structure definitions
  name `moogs_structures:moogs_structures_generic_jigsaw_structure` — no `mss:` type).

## Jar inventory (measured from the jar, not the name)

| Family | Jar count | Notes |
|---|---:|---|
| `worldgen/structure/*.json` | 35 | ids in `src/runtime.rs` `STRUCTURES`; all `moogs_structures:…generic_jigsaw_structure`, sizes 1/2/5/30 (arena=30) |
| `worldgen/structure_set/*.json` | 28 | placement `moogs_structures:advanced_random_spread` |
| `worldgen/template_pool/*.json` | 94 | elements `moogs_structures:versioned_single_pool_element` |
| `worldgen/processor_list/*.json` | 22 | 22 `spawner_randomizing_processor`, 1 trial-spawner + 1 vault randomizing processor (arena list) |
| `structure/**/*.nbt` | 131 | 5 version folders (`1_21_0` 97, `1_21_2` 5, `1_21_4` 10, `1_21_5` 20, `1_21_9` 10 by entries under `data/mss/structure/`) |
| `loot_table/**/*.json` | 28 | |
| `tags/worldgen/biome/has_structure/*.json` | 15 | all `#c:`/foreign entries `required: false` |
| `trial_spawner/arena/*.json` | 2 | |
| `moogs_structures/replace_vanilla.json` | 1 | inert library metadata |
| `assets/mss/lang/en_us.json` | 1 (7 keys) | modmenu keys, inert in Horizon |

Parent surface: `moogs_structures >=3.0.0` is a required dependency of the jar
(`mods.toml`/`fabric.mod.json`). The pin's SDK surface
(`ports/_shared/sdk/11cd443/surface.json` + api-source) and its
`horizon-port-pack` worldgen carry (`crates/horizon-port-pack/src/worldgen.rs`,
`processors.rs`) already map every Moog library type used here (generic jigsaw →
`minecraft:jigsaw` + `horizon:start_checks`/`piece_limited`/
`enhanced_terrain_adaptation`; advanced spread → `minecraft:random_spread` ×1.65;
versioned element → `minecraft:single_pool_element`; spawner randomizer →
`horizon:spawner_mobs`; trial/vault randomizers → `minecraft:rule` + `horizon:edit`).
So the parent-surface gate is **satisfied by the pin carry, not by a moogs_structures
port** — `moogs_structures` was never scaffolded.

## Classification (per family)

| Jar family | Route | Evidence |
|---|---|---|
| 34 generic-jigsaw structures (all but arena) | `data-route` (carried as `minecraft:jigsaw` + horizon keys) | `verify_content.py` PASS; placement proven for tree_1/mushroom/desert_well below |
| `mss:arena` + its spawner/trial/vault processor lists | `data-route` carried, **placement `blocked(piece_limited-assemble-returns-none)`** | `/place structure mss:arena` answers "Failed to place structure" at 300/700/1100 (y 0/40/64/100/150) — `evidence/mss/probe3.log`, `probe4.log`, `probe5.log`; pin assembler `crates/horizon-world/src/worldgen/structure/piece_limited.rs::assemble` returns `None` for this 30-deep/48³ layout |
| structure sets (advanced spread) | `data-route` → `minecraft:random_spread`, spacing ×1.65 | runtime test + verify PASS |
| template pools (versioned elements) | `data-route` → `minecraft:single_pool_element` | runtime test + verify PASS |
| loot tables, biome tags, trial-spawner configs, library metadata, lang | `data-route` carried | runtime tests + verify PASS (loot upgraded to 26.3 shapes by the carry) |
| any `mss:`-typed structure/feature | none exists | all 35 definitions name the library type; no own `StructureType` needed |

## Coverage

| Family | Status | In-game assertion |
|---|---|---|
| tree_1 (generic jigsaw, size 2) | `tested` | leg A: `moss_block` 0 → 44 (template `1_21_0/tree_1` carries 44) |
| mushroom (size 1) | `tested` | leg B: `mycelium` 0 → 323 (template carries 323), `red_mushroom_block` 0 → 106 (≥50 of 175) |
| desert_well (size 1) | `tested` | leg C: `mangrove_roots` 0 → 111 (≥50 of 204) |
| unknown id refusal | `tested` | leg D: `There is no structure with type "mss:not_a_structure"` |
| arena + spawner/trial/vault processors | `blocked(piece_limited-assemble-returns-none)` | data carried and unit-verified; placement refused by the pin assembler at every probed site (probe3/4/5 logs) |
| remaining 31 structures | `not ported` (unproven individually) | carried as data and catalogue-verified; only 3 families placement-proven this slice |
| loot tables rolled in placed chests/barrels | `not ported` (this slice) | carried + id-verified; no chest-roll assertion yet |

## Carry

`tools/carry.sh` reproduces the content from the licence-cache jar with the pin-built
`horizon-port-pack carry` (SHA-1 verified), then `tools/apply_patches.py` rewrites the
14 templates naming `minecraft:chain` to the 26.3 `minecraft:iron_chain`, and
`tools/verify_content.py --content .` proves jar↔content agreement and that every id
resolves in 26.3 (`--check` PASS in the ladder log).

## Verification (repin-11cd443 evidence dir: `ports/_shared/evidence/mss/repin-11cd443/`)

- Ladder (`tools/check.sh`, `BUILD_LOCAL=1` scoped to it — the remote runner lacks
  GLIBC_2.44 for the shared `cargo-horizon-mod`; the launcher game build was likewise
  scoped-local in the previous agent's run): `cargo test` 7/7 (red-first: 6 failures
  before the carry, `evidence/mss/red.log`), clippy `-D warnings` clean, `fmt --check`
  clean, `apply_patches.py --check`, `verify_content.py` PASS, package build ×2
  byte-identical, `cargo horizon-mod check` + `fits --build 11cd443` pass.
  `ladder-check.log` ends `CHECK_EXIT:0`.
- E2E main (`e2e.log`): PASS + `E2E EXIT:0` — tree_1 `moss_block` 0→44; mushroom
  `mycelium` 0→323, `red_mushroom_block` 0→106; desert_well `mangrove_roots` 0→111;
  unknown id refused by name. Headless parsed counts only; no screenshot claimed.
- Selftest (`e2e-selftest.log`, `SELFTEST=structure`): FAIL + `E2E EXIT:1` (inverts
  leg A; the tree is present, so the assertion is alive).
- Control (`e2e-control.log`, unmodded game): FAIL + `E2E EXIT:1` —
  `There is no structure with type "mss:tree_1"`, 0 placed.
- Harness lesson recorded: the pin refuses a >32,768-block `fill` clear, so sites are
  proven empty by before-counts; arena placement attempts are slow (30-deep layout)
  and were probed separately (probe3/4/5), not folded into the PASS leg.

## Next slice

Prove the remaining structure families in game the same way (one small size-1/2
family per leg: e.g. `desert_pyramid` signature `sandstone` ≥100 of its start
template's 6491, counted 0→after at its anchor), add a placed-chest loot-roll
assertion for one carried loot table, and re-probe `mss:arena` placement at any new
pin (the `blocked(piece_limited-assemble-returns-none)` family) before claiming the
spawner/trial/vault processor route in game.
