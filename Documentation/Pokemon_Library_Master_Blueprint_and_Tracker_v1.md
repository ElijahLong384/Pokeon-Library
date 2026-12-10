# Personal Pokémon Python Library — Master Blueprint & Progress Tracker
**Version:** 1.0  |  **Created:** 2026-11-28  |  **Project state:** Requirements and architecture planning substantially complete; implementation not started.

> This is the living source-of-truth project blueprint. The companion Excel workbook is the easiest place to change task statuses using dropdowns. After major milestones, reconcile both files and save a new version.

## 1. Mission and scope
Build an installable, reusable **Python Pokémon library** so recurring Pokémon facts and mechanics are written **once** (DRY) and shared among the Pokémon Search Tool, Damage Calculator website, PokéRogue bot, and future learning projects. The library is deliberately **independent** of any particular UI, website or game automation.

- **Mission:** A private, reusable Python package for Pokémon facts and mechanics. Implement once; import across many projects.
- **Primary consumers:** Pokémon Search Tool (PySide6), Pokémon Damage Calculator website (Python backend), PokéRogue whole-run agent, future Python practice and fangame utilities.
- **Core rule:** Place an operation in the library when it is Pokémon-specific and reasonably reusable; leave UI, browser control and application policy in those apps.
- **Usability:** Select a game once, then call intuitive getters or inspect object attributes. Optional complexity must not burden ordinary use.
- **Flexibility:** Generation-wide, official-game and modified-game contexts; independent historical versions and pinned data snapshots.
- **Storage:** Normalized SQLite canonical references; Python, JSON and external sources imported using dedicated converters; JSON export supported.
- **Gameplay scope:** Start with data, type chart and stats. Add simple ability effects, team analysis and battle basics in Tier 2. Full damage calculation and simulation later.
- **Safety & correctness:** Respect game context, flags, form identity, active vs available abilities, completeness warnings, explicit legality warnings and safe fallback policies.
- **Mutation:** Reference objects are read-only; mutable builds, inventories and battle states live in separately created instances.
- **Progress tracking:** Every task has one of exactly four statuses and may have a linked update note. Tracker initial state reflects coding has not started.

### Included vs excluded
- **Included:** canonical species/form data; moves, abilities and items; game/generation/version context; type mechanics; stat calculation; evolutionary relations; data normalization; warnings and provenance; later reusable team and battle utilities.
- **Excluded from core library:** PySide6 windows and table widgets, browser clicking or visual control for PokéRogue, application-specific account state, AI policy for choosing a run strategy, and app-specific saved teams. Those may call into the library.
- **Delayed, not rejected:** full damage calculation, weather/terrain/hazards, condition-heavy abilities and items, battle-state execution, and complete battle simulation. Full damage calculation will eventually reside in the library and be reused by both the website and the bot.

## 2. Public experience (target API; illustrative, not implemented yet)
```python
import pokemon as pk
game = pk.game("radical_red")           # latest supported installed version
older = pk.game("radical_red", version="3.1")
gen9 = pk.generation(9)
garchomp = gen9.get_pokemon("Garchomp")
print(garchomp.base_attack, garchomp.base_speed, garchomp.types)
print(gen9.get_types("Pikachu"), gen9.get_weaknesses("Garchomp"))
print(pk.get_supported_games(), pk.get_supported_versions("radical_red"))
```
Also support individual retrieval methods and complete, context-bound Pokémon/Move/Ability/Item objects. Use Pythonic snake_case public attributes. Most functions accept a name or an object. Preserve the selected game context and its version across subsequent calls.

## 3. Approved architecture and rules
- **D01 — Purpose** (Approved): DRY: reusable Pokémon-specific operations shared across Search Tool, Damage Calc, PokéRogue bot and future learning projects.
- **D02 — Growth philosophy** (Approved): Small functional core first; migrate reusable functions from projects when justified.
- **D03 — Context** (Approved): Select game/generation once; repeated calls use same context, multiple independent contexts supported.
- **D04 — Game versions** (Approved): Latest supported installed version by default; explicit older versions supported and retained.
- **D05 — Baseline configuration** (Approved): Single default baseline with optional per-category exceptions.
- **D06 — Overrides** (Approved): Version-aware base + sparse replacement overrides; complete-set replacement for typing.
- **D07 — Missing data** (Approved): Warn and fall back to baseline if partial game data is missing; avoid silent inaccuracies.
- **D08 — Mechanics fallback** (Approved): Unimplemented ability uses baseline behavior if known, otherwise neutral effect with warning; preserve identity.
- **D09 — Python package** (Approved): Organize by responsibility: models/data/mechanics/analysis/utils; small focused files.
- **D10 — Storage** (Approved): One canonical SQLite reference store; Python/JSON/web data import; optional JSON export.
- **D11 — Reference vs instance** (Approved): Keep reference records read-only; separate individual Pokémon, item inventory, battle state.
- **D12 — Species/forms** (Approved): Separate species and form tables; form relationships separate from evolution.
- **D13 — Abilities** (Approved): Unlimited groups/slots, selectable vs hidden vs innate vs passive; replace entire modified group.
- **D14 — Moves** (Approved): Identity separate from version-specific details; flexible flags, sparse property overrides.
- **D15 — Learnsets** (Approved): Relationships separate from moves; add/remove or full replacement; detailed methods later.
- **D16 — Items** (Approved): Identity, details, tags, availability, ownership/inventory and mechanical effects kept separate.
- **D17 — Evolutions** (Approved): Form-based directed branching relationships separate from transform/form-change rules.
- **D18 — Game layers** (Approved): Game identity and version separated; deterministic layers; independent per-version overrides by default.
- **D19 — Coverage & provenance** (Approved): Track unknown/partial/complete/verified inherited; source lineage and warning generation.
- **D20 — Normalization** (Approved): Canonical snake_case IDs, display names, alias mappings; transform original files on import, do not overwrite.
- **D21 — Illegal configurations** (Approved): Warn but permit hypothetical/illegal Pokémon sets where calculations remain defined.
- **D22 — Stat defaults** (Approved): L100, max IV (31 modern), 0 EV, neutral nature, 0 stages; context-aware rules.
- **D23 — Type mechanics** (Approved): Raw chart first, simple immunities next, advanced conditional modifiers later.
- **D24 — Team collections** (Approved): Any size, preserve duplicates, distinguish team analysis from legal party-size limits.
- **D25 — Implementation tiers** (Approved): Tier 1 core, Tier 2 important, Tier 3 advanced/optional; damage engine later, shared.
- **D26 — Read-only source** (Approved): Normal runtime retrieval read-only, database changes via maintenance/migration tools.
- **D27 — Schema additions** (Approved): Type effectiveness, aliases, data sources and Pokémon availability tables; 35-table conceptual schema.
- **D28 — Suggested, not approved** (Provisional): Strict mode, precise warning object shapes, formal cache policies, migration tooling details remain implementation proposals.

### Storage and conceptual schema (35 tables)
All table names below are conceptual; the final migrated SQL may consolidate or defer some tables without breaking approved semantics.
- **Pokémon and typing (6):** `pokemon_species`, `pokemon_forms`, `pokemon_base_stats`, `pokemon_stat_overrides`, `types`, `pokemon_types`.
- **Abilities (4):** `abilities`, `ability_details`, `ability_group_definitions`, `pokemon_ability_slots`.
- **Moves/learnsets (6):** `moves`, `move_details`, `move_flags`, `move_flag_assignments`, `pokemon_learnsets`, `move_learning_methods`.
- **Items (6):** `items`, `item_details`, `item_categories`, `item_tags`, `item_tag_assignments`, `item_availability`.
- **Evolution/forms (4):** `evolution_relationships`, `evolution_requirements`, `form_relationships`, `form_change_rules`.
- **Game contexts/layers (5):** `games`, `game_versions`, `data_layers`, `baseline_exceptions`, `data_coverage`.
- **Supporting (4):** `type_effectiveness`, `identifier_aliases`, `data_sources`, `pokemon_availability`.

### Key override policies
| Category | Behavior |
|---|---|
| Stats | Sparse field-level replacement: store final values, never numeric deltas. |
| Typing | Replace complete ordered type list. |
| Abilities | Replace complete group, remove group, or replace full layout. |
| Move details | Sparse property replacement; explicit null differs from omitted field. |
| Move flags | Replace complete collection. |
| Learnsets | Replace whole set or add/remove individual moves. |
| Items | Sparse properties; replace complete tag set. |
| Evolutions | Add/remove/replace edges; requirements overridable independently. |
| Game versions | Pin exact baseline snapshots; independent overrides default; optional patch chains. |

### Warnings and fallback rules
A known inherited property needs no warning. If a game-specific import is incomplete, warn and use selected baseline information. If a custom ability implementation is missing, try a known baseline ability behavior; otherwise preserve ability identity, apply no ability effect where meaningful, warn and mark the result approximate. For impossible calculations, raise a descriptive error. Illegal/hypothetical sets should warn but remain calculable whenever mechanically defined. Distinguish **legality** warnings from **accuracy** warnings. Treat unimplemented strict mode as optional/provisional.

### Defaults and design boundaries
- **Modern stat defaults:** level 100, IV 31, EV 0, neutral nature, stage 0; generation-specific formulas override these where needed.
- **Reference data** is read-only at runtime. Individual builds, items/inventories and mutable battle state do not change canonical records.
- **Team collections** may contain any number of Pokémon, including duplicates, and support gauntlets or two six-Pokémon opponents. Team *legality* remains a separate check.
- **Type pipeline:** raw type chart → simple type immunity abilities (Levitate, Volt Absorb) → conditional abilities (Filter, etc.) → full battle formula.
- **Ability groups:** arbitrary selectable/hidden/innate/passive groups and slot counts; no fixed maximum; present in game-appropriate ways.

## 4. Three-tier implementation plan and current progress
**Four statuses (exactly one per task):** `Not started` → `In progress` → `Finished` → `Finished - needs update`. The last state means a completed implementation still works but has identified revision work; it is not the same as unfinished.
**Initial coding status:** all implementation tasks are **Not started**. Approval of design decisions does not count as implementing features.
**MVP priority:** C01–C07 (in prerequisite order), then expand the rest of Tier 1. Do not wait to populate all 35 conceptual tables to make a working importable package.
### Tier 1 — Essential core
First functional library; starts with a deliberately small MVP slice.

| ID | Feature | Status | Priority | Completion test |
|---|---|---|---|---|
| C01 | Installable Python package | Not started | MVP | `import pokemon` succeeds in a fresh virtual environment. |
| C02 | Initial SQLite schema & migrations | Not started | MVP | Fresh database creates correctly and migration history is recorded. |
| C03 | Read-only SQLite repository | Not started | MVP | Reference records can be read without allowing ordinary writes. |
| C04 | Species/form identities | Not started | MVP | Raichu and Alolan Raichu share species; forms resolve distinctly. |
| C05 | Small normalized reference dataset | Not started | MVP | Test records are imported and validated without altering original sources. |
| C06 | GameContext and generation selection | Not started | MVP | pk.generation(9) and pk.game(...) construct isolated contexts. |
| C07 | Pokémon object & basic getters | Not started | MVP | Can retrieve Garchomp attributes and Clefairy historical typing. |
| C08 | Canonical IDs, aliases and normalization | Not started | Core | Variants of Rotom-Wash names resolve; ambiguous names get errors. |
| C09 | Game/version registry & discovery | Not started | Core | Selecting a game defaults to newest installed supported version. |
| C10 | Versioned baselines & layers | Not started | Core | Two game versions resolve independently and reproducibly. |
| C11 | Deterministic overrides resolver | Not started | Core | Override does not leak inherited removed types or change base source. |
| C12 | Coverage, sources & provenance | Not started | Core | Resolver differentiates absent import from intentional inheritance. |
| C13 | Warnings and safe fallbacks | Not started | Core | Incomplete records warn while normal inherited values do not. |
| C14 | Pokémon reference properties | Not started | Core | Complete Pokémon reference object accessible by simple attributes. |
| C15 | Pokémon ability assignments | Not started | Core | Standard and custom game layouts present correctly with no fixed slot limit. |
| C16 | Ability identities & descriptions | Not started | Core | get_ability and get_abilities work without implemented battle effects. |
| C17 | Move identities and properties | Not started | Core | Earthquake and variable-power moves retrieve correct data and null semantics. |
| C18 | Move flags & lookup | Not started | Core | Move object exposes flags without duplicate hardcoded lists. |
| C19 | Basic learnset lookup | Not started | Core | Imported example learnsets can be retrieved and checked by game. |
| C20 | Item reference records | Not started | Core | get_item/exists/categories/tags return appropriate context data. |
| C21 | Evolution relationship retrieval | Not started | Core | Gible family and Eevee branches resolve by selected generation. |
| C22 | Form relationship retrieval | Not started | Core | Mega forms do not appear as permanent evolution stages. |
| C23 | Generation-aware type chart | Not started | Core | Fairy availability and historical type chart behavior match context. |
| C24 | Type multipliers and matchups | Not started | Core | Garchomp Ice = 4x in Gen 9 and Electric = 0x. |
| C25 | Basic STAB and offensive types | Not started | Core | Multiplier and offensive type lookup work for selected generation. |
| C26 | Modern stat formulas & natures | Not started | Core | Garchomp Speed calculates 240 at level 100 with defaults. |
| C27 | Existence & simple validation | Not started | Core | Unknown IDs and genuinely unavailable entities are distinguished. |
| C28 | Data importer & normalization pipeline | Not started | Core | Sample source variants produce same canonical records; source files untouched. |
| C29 | Baseline/override import tools | Not started | Core | A sample Radical Red-style change and Elite Redux-style diff round-trip. |
| C30 | Reference integrity tests | Not started | Core | Automated tests pass on clean installation. |
| C31 | Public API & example scripts | Not started | Core | Example script uses context, Pokémon, moves, abilities and type checks. |
| C32 | Initial search-tool integration smoke test | Not started | Core | External virtual environment imports and retrieves one Pokémon correctly. |

### Tier 2 — Important extensions
Useful higher-level functions building on Tier 1, including unrestricted team analysis.

| ID | Feature | Status | Priority | Completion test |
|---|---|---|---|---|
| I01 | Individual Pokémon builds | Not started | Important | Editing individual build never modifies canonical reference data. |
| I02 | Illegal-set tolerant validation | Not started | Important | Illegal Huge Power Garchomp is created with legality warning. |
| I03 | Selected versus active abilities | Not started | Important | Only configured abilities are considered, not every possible option. |
| I04 | Simple ability-based immunities | Not started | Important | Type matchup correctly reports applicable immunity and unsupported warnings. |
| I05 | Ability-aware defensive matchups | Not started | Important | Rotom-Wash with Levitate has Ground immunity; raw typing unchanged. |
| I06 | Basic HP helpers | Not started | Important | Damage floors at zero and healing caps at max HP. |
| I07 | Stat-stage calculations | Not started | Important | At +2 Attack 2x, accuracy uses correct separate formula. |
| I08 | Basic move priority & speed ties | Not started | Important | Priority supersedes speed; equal values return tie. |
| I09 | Effective stats with basic modifiers | Not started | Important | Raw calculated stat unchanged when effective stat changes. |
| I10 | Unrestricted Pokémon collections | Not started | Important | Can analyze 12+ Pokémon in doubles or gauntlets. |
| I11 | Team defensive matchup matrix | Not started | Important | Matrix works with one, six, twelve or more Pokémon. |
| I12 | Shared weaknesses and resistances | Not started | Important | Reports accurate counts and retains repeated species. |
| I13 | Team STAB/offensive coverage | Not started | Important | Can report attacking-type coverage from arbitrary team sizes. |
| I14 | Moveset-based coverage | Not started | Important | Report separate real moveset coverage and theoretical STAB coverage. |
| I15 | Detailed learning methods | Not started | Important | get_move_learning_methods returns methods where source data supports them. |
| I16 | Evolution requirements | Not started | Important | Can retrieve requirement without performing evolution automatically. |
| I17 | Context-aware Gen 1–2 stats | Not started | Important | Historical calculations use era-specific parameters and rounding. |
| I18 | Pokemon and team legality checks | Not started | Important | Invalid configurations allowed but report detailed warnings. |
| I19 | Pokémon/game-version comparisons | Not started | Important | Differences identify their originating game layers. |
| I20 | Data quality verification utilities | Not started | Important | Can produce actionable report of partial source coverage. |
| I21 | Reference caching | Not started | Important | Repeated reads fast and version snapshots do not drift. |
| I22 | Search Tool adoption | Not started | Important | Search Tool reads shared reference DB while user teams remain separate. |
| I23 | Additional base ability/item effects | Not started | Important | PokéRogue passive and Elite Redux innate metadata work for builds. |
| I24 | Versioned import/export formats | Not started | Important | Round-trip preserves ID, provenance, and override semantics. |

### Tier 3 — Advanced / specialized
Complex battle mechanics, complete damage engine and optional specialized integrations.

| ID | Feature | Status | Priority | Completion test |
|---|---|---|---|---|
| A01 | Complete damage calculation engine | Not started | Advanced | Damage Calc website and bot can call identical battle-damage service. |
| A02 | Variable-power and multi-hit moves | Not started | Advanced | Correct contextual power and hit distributions are calculated. |
| A03 | Battle-state model | Not started | Advanced | Multiple independent battle instances leave reference data untouched. |
| A04 | Weather and terrain mechanics | Not started | Advanced | Correct field effects are applied only when relevant. |
| A05 | Entry hazards and grounded checks | Not started | Advanced | Entry hazard calculations use central type rules. |
| A06 | Status and residual effects | Not started | Advanced | Context-specific status calculations and warnings behave correctly. |
| A07 | Conditional damage abilities | Not started | Advanced | Raw type multiplier and ability damage modifier remain distinct. |
| A08 | Ability interaction engine | Not started | Advanced | Multiple interacting abilities resolve consistently under game context. |
| A09 | Advanced item mechanics | Not started | Advanced | Reference items separate from mutable inventories and battle state. |
| A10 | Form-change execution | Not started | Advanced | Transformations follow game-specific rules without altering species identity. |
| A11 | Complete turn-order engine | Not started | Advanced | Turn order follows selected game rules and randomness is represented. |
| A12 | Advanced moveset evaluation | Not started | Advanced | Analysis can compare actual movesets under specified conditions. |
| A13 | Team candidate comparisons | Not started | Advanced | Before/after team metrics available without embedded bot strategy. |
| A14 | Multi-trainer gauntlet analysis | Not started | Advanced | Supports grouped trainers and overall gauntlet comparisons. |
| A15 | Team role and archetype utilities | Not started | Advanced | Return reusable descriptive features without hardcoding one project strategy. |
| A16 | Full battle simulation utilities | Not started | Advanced | Can simulate interactions with configurable game rules. |
| A17 | PokéRogue whole-run integration | Not started | Advanced | Bot calls shared mechanics for both battle and team/item decisions. |
| A18 | Damage website integration | Not started | Advanced | Web site requests calculations from one shared engine. |
| A19 | Advanced data importer automation | Not started | Advanced | Reimport of modified game version is repeatable and provenance preserved. |
| A20 | Game-specific mechanic extensions | Not started | Advanced | New mechanics can be registered without rewriting basic API. |
| A21 | Advanced encounter/obtainability rules | Not started | Advanced | Available vs obtainable vs unknown remain distinct. |
| A22 | Automated run/team decision helpers | Not started | Advanced | Only shared decision primitives promoted after proving reuse. |

## 5. Feature details and dependencies
The following list makes the tracking items sufficiently specific to implement and test. Each ID is permanent even if a task title changes.
### Tier 1 — Essential core
- **C01 Installable Python package** — src/pokemon layout, pyproject.toml, editable installation, versioned package. **Done when:** `import pokemon` succeeds in a fresh virtual environment. **Depends on:** None.
- **C02 Initial SQLite schema & migrations** — Versioned schema with primary/foreign keys and early species/form tables; use migrations from day one. **Done when:** Fresh database creates correctly and migration history is recorded. **Depends on:** C01.
- **C03 Read-only SQLite repository** — Centralized repository and connection handling; no direct SQL required by applications. **Done when:** Reference records can be read without allowing ordinary writes. **Depends on:** C02.
- **C04 Species/form identities** — Distinct stable species_id and form_id, including a default form per species. **Done when:** Raichu and Alolan Raichu share species; forms resolve distinctly. **Depends on:** C02.
- **C05 Small normalized reference dataset** — Start with Pikachu, Garchomp, Clefairy, Rotom-Wash and a hypothetical override case. **Done when:** Test records are imported and validated without altering original sources. **Depends on:** C04.
- **C06 GameContext and generation selection** — Same context API for generation, official game and fangame; pin selected version. **Done when:** pk.generation(9) and pk.game(...) construct isolated contexts. **Depends on:** C02,C03.
- **C07 Pokémon object & basic getters** — Object properties like base_attack, base_speed, weight, types plus context get_pokemon/get_types. **Done when:** Can retrieve Garchomp attributes and Clefairy historical typing. **Depends on:** C03,C04,C05,C06.
- **C08 Canonical IDs, aliases and normalization** — Snake_case IDs, display names, aliases, case/punctuation normalization across entities. **Done when:** Variants of Rotom-Wash names resolve; ambiguous names get errors. **Depends on:** C04.
- **C09 Game/version registry & discovery** — List supported generations, games, versions and latest locally supported version. **Done when:** Selecting a game defaults to newest installed supported version. **Depends on:** C06.
- **C10 Versioned baselines & layers** — Default baseline with optional per-category exceptions and exact snapshot pinning. **Done when:** Two game versions resolve independently and reproducibly. **Depends on:** C02,C06.
- **C11 Deterministic overrides resolver** — Sparse stat values; whole-set type replacements; category-specific resolution rules. **Done when:** Override does not leak inherited removed types or change base source. **Depends on:** C10.
- **C12 Coverage, sources & provenance** — Record source, complete/partial/unknown coverage, verified inherited properties. **Done when:** Resolver differentiates absent import from intentional inheritance. **Depends on:** C10,C11.
- **C13 Warnings and safe fallbacks** — Warn on missing custom data; baseline fallback; neutral unsupported effect with confidence marker. **Done when:** Incomplete records warn while normal inherited values do not. **Depends on:** C12.
- **C14 Pokémon reference properties** — Species/form name, National Dex number, generation, types, base six stats, BST, height, weight. **Done when:** Complete Pokémon reference object accessible by simple attributes. **Depends on:** C07.
- **C15 Pokémon ability assignments** — Fetch game-aware available abilities, hidden/innate/passive groups, ordered arbitrary slots. **Done when:** Standard and custom game layouts present correctly with no fixed slot limit. **Depends on:** C07,C10.
- **C16 Ability identities & descriptions** — Canonical ability records and version-aware descriptive data; custom abilities recognized. **Done when:** get_ability and get_abilities work without implemented battle effects. **Depends on:** C15.
- **C17 Move identities and properties** — Version-aware type, power, accuracy, PP, priority, category, target and descriptions. **Done when:** Earthquake and variable-power moves retrieve correct data and null semantics. **Depends on:** C08,C10.
- **C18 Move flags & lookup** — Flexible flags including contact, punch, bite, sound, slicing and spread. **Done when:** Move object exposes flags without duplicate hardcoded lists. **Depends on:** C17.
- **C19 Basic learnset lookup** — What moves a species/form learns and can_learn, without detailed learning methods yet. **Done when:** Imported example learnsets can be retrieved and checked by game. **Depends on:** C17,C07.
- **C20 Item reference records** — Canonical items, version-aware details, primary category and multiple tags. **Done when:** get_item/exists/categories/tags return appropriate context data. **Depends on:** C08,C10.
- **C21 Evolution relationship retrieval** — Directional, branching form-endpoint evolution graph and family traversal. **Done when:** Gible family and Eevee branches resolve by selected generation. **Depends on:** C04,C06.
- **C22 Form relationship retrieval** — Forms distinct from evolutions; regional/Mega/Gigantamax/alternate relationships. **Done when:** Mega forms do not appear as permanent evolution stages. **Depends on:** C04,C21.
- **C23 Generation-aware type chart** — Type definitions and attack/defense effectiveness table with versioned rules. **Done when:** Fairy availability and historical type chart behavior match context. **Depends on:** C06,C10.
- **C24 Type multipliers and matchups** — Single/dual/multi typing multiplication; weaknesses, resistances, immunities, neutral. **Done when:** Garchomp Ice = 4x in Gen 9 and Electric = 0x. **Depends on:** C23,C07.
- **C25 Basic STAB and offensive types** — Ordinary type-based STAB and offensive type coverage, no complex battle state. **Done when:** Multiplier and offensive type lookup work for selected generation. **Depends on:** C23,C24.
- **C26 Modern stat formulas & natures** — Default level 100, max IV (31 modern), 0 EV, neutral nature, stage 0. **Done when:** Garchomp Speed calculates 240 at level 100 with defaults. **Depends on:** C14,C06.
- **C27 Existence & simple validation** — pokemon/move/ability/item/type existence, IDs and clear missing/ambiguous errors. **Done when:** Unknown IDs and genuinely unavailable entities are distinguished. **Depends on:** C08,C09.
- **C28 Data importer & normalization pipeline** — Import existing heterogeneous Python/JSON sources into canonical normalized SQLite. **Done when:** Sample source variants produce same canonical records; source files untouched. **Depends on:** C08,C12.
- **C29 Baseline/override import tools** — Generate changes from old->new docs and full-dataset comparison, validate merged output. **Done when:** A sample Radical Red-style change and Elite Redux-style diff round-trip. **Depends on:** C11,C28.
- **C30 Reference integrity tests** — Pytest or unittest tests for IDs, context isolation, schema, migrations and formula results. **Done when:** Automated tests pass on clean installation. **Depends on:** C01,C26.
- **C31 Public API & example scripts** — Clean facade import, simple names/objects, beginner-friendly README examples. **Done when:** Example script uses context, Pokémon, moves, abilities and type checks. **Depends on:** C07,C17,C24.
- **C32 Initial search-tool integration smoke test** — Use library reference reads in a small external project without copying datasets. **Done when:** External virtual environment imports and retrieves one Pokémon correctly. **Depends on:** C01,C31.

### Tier 2 — Important extensions
- **I01 Individual Pokémon builds** — Instance for level, nature, IV/EV spread, selected ability, moveset, held items. **Done when:** Editing individual build never modifies canonical reference data. **Depends on:** C07,C26.
- **I02 Illegal-set tolerant validation** — Flag illegal abilities/moves/EVs/items but allow hypothetical combinations. **Done when:** Illegal Huge Power Garchomp is created with legality warning. **Depends on:** I01,C27.
- **I03 Selected versus active abilities** — Model available ability pools separately from selected/innate/passive and battle-active effects. **Done when:** Only configured abilities are considered, not every possible option. **Depends on:** I01,C15.
- **I04 Simple ability-based immunities** — Levitate, Volt Absorb, Water Absorb, Flash Fire, Sap Sipper, etc. **Done when:** Type matchup correctly reports applicable immunity and unsupported warnings. **Depends on:** C24,C16,I03.
- **I05 Ability-aware defensive matchups** — Support selected simple abilities and report typing and ability effects separately. **Done when:** Rotom-Wash with Levitate has Ground immunity; raw typing unchanged. **Depends on:** I04.
- **I06 Basic HP helpers** — HP percentage, damage subtraction, capped healing, full HP, fainted checks. **Done when:** Damage floors at zero and healing caps at max HP. **Depends on:** C26.
- **I07 Stat-stage calculations** — Bounded stage changes; attack/defense/speed and accuracy/evasion ratios. **Done when:** At +2 Attack 2x, accuracy uses correct separate formula. **Depends on:** C26.
- **I08 Basic move priority & speed ties** — Compare listed priority and speed; preserve speed-tie outcome. **Done when:** Priority supersedes speed; equal values return tie. **Depends on:** C17,C26.
- **I09 Effective stats with basic modifiers** — Item/ability modifiers like Choice Scarf through game rules, separately from raw stats. **Done when:** Raw calculated stat unchanged when effective stat changes. **Depends on:** I01,I03,C20.
- **I10 Unrestricted Pokémon collections** — Input names, reference objects or builds; preserve duplicates; no six-Pokémon ceiling. **Done when:** Can analyze 12+ Pokémon in doubles or gauntlets. **Depends on:** C07.
- **I11 Team defensive matchup matrix** — Type multiplier for each team Pokémon vs every attack type. **Done when:** Matrix works with one, six, twelve or more Pokémon. **Depends on:** I10,C24.
- **I12 Shared weaknesses and resistances** — Counts for weaknesses, resistances, immunities, uncovered types and shared weaknesses. **Done when:** Reports accurate counts and retains repeated species. **Depends on:** I11.
- **I13 Team STAB/offensive coverage** — Combine team STAB types into type-based offensive coverage summary. **Done when:** Can report attacking-type coverage from arbitrary team sizes. **Depends on:** I10,C25.
- **I14 Moveset-based coverage** — Coverage from actual damaging moves; exclude status moves; respect move types. **Done when:** Report separate real moveset coverage and theoretical STAB coverage. **Depends on:** I01,C17.
- **I15 Detailed learning methods** — Level-up, TM, tutor, egg, special and game-specific method entries. **Done when:** get_move_learning_methods returns methods where source data supports them. **Depends on:** C19.
- **I16 Evolution requirements** — Model level, item, friendship, time and alternative/compound conditions. **Done when:** Can retrieve requirement without performing evolution automatically. **Depends on:** C21.
- **I17 Context-aware Gen 1–2 stats** — DVs/stat experience, no natures and historical formulas. **Done when:** Historical calculations use era-specific parameters and rounding. **Depends on:** C26.
- **I18 Pokemon and team legality checks** — Report game-specific limits, learnsets, items, abilities and party legality separately. **Done when:** Invalid configurations allowed but report detailed warnings. **Depends on:** I01,I02,I15.
- **I19 Pokémon/game-version comparisons** — Compare species stats, typing, abilities across games and historical releases. **Done when:** Differences identify their originating game layers. **Depends on:** C10,C12.
- **I20 Data quality verification utilities** — Source reconciliation, coverage reports, compare imported datasets and resolve conflicts. **Done when:** Can produce actionable report of partial source coverage. **Depends on:** C12,C28.
- **I21 Reference caching** — Cache immutable context records/charts; preserve snapshots and handle explicit data refresh. **Done when:** Repeated reads fast and version snapshots do not drift. **Depends on:** C03,C10.
- **I22 Search Tool adoption** — Replace Search Tool duplicated type/retrieval/team code with library calls. **Done when:** Search Tool reads shared reference DB while user teams remain separate. **Depends on:** I11,C32.
- **I23 Additional base ability/item effects** — Simple non-battle-state effects and selection/activation policies for special games. **Done when:** PokéRogue passive and Elite Redux innate metadata work for builds. **Depends on:** I03,C20.
- **I24 Versioned import/export formats** — Export normalized JSON and import updated layer snapshots with version metadata. **Done when:** Round-trip preserves ID, provenance, and override semantics. **Depends on:** C28,C29.

### Tier 3 — Advanced / specialized
- **A01 Complete damage calculation engine** — Reusable damage formula engine supporting selected game context, damage rolls and rounding. **Done when:** Damage Calc website and bot can call identical battle-damage service. **Depends on:** I09,I05.
- **A02 Variable-power and multi-hit moves** — Eruption, Low Kick, Gyro Ball, multihit and conditional power rules. **Done when:** Correct contextual power and hit distributions are calculated. **Depends on:** A01,C17.
- **A03 Battle-state model** — Mutable active HP, PP, stat stages, status, sides, fields and effects. **Done when:** Multiple independent battle instances leave reference data untouched. **Depends on:** I01,I07.
- **A04 Weather and terrain mechanics** — Generation-aware damage, healing, speed, terrain interactions and setters. **Done when:** Correct field effects are applied only when relevant. **Depends on:** A01,A03.
- **A05 Entry hazards and grounded checks** — Spikes, Stealth Rock, Toxic Spikes, Boots/Levitate/grounding effects. **Done when:** Entry hazard calculations use central type rules. **Depends on:** A03,I05.
- **A06 Status and residual effects** — Burn, poison, toxic, sleep, freeze, paralysis, status prevention and residual. **Done when:** Context-specific status calculations and warnings behave correctly. **Depends on:** A03.
- **A07 Conditional damage abilities** — Filter, Solid Rock, Thick Fat, Fluffy, Multiscale, Sheer Force, Tough Claws. **Done when:** Raw type multiplier and ability damage modifier remain distinct. **Depends on:** A01,I05.
- **A08 Ability interaction engine** — Suppression, copying, ignoring abilities, simultaneous innate effects, activation. **Done when:** Multiple interacting abilities resolve consistently under game context. **Depends on:** A03,A07.
- **A09 Advanced item mechanics** — Consumption, stacking, activation, quantity limits and conditional item effects. **Done when:** Reference items separate from mutable inventories and battle state. **Depends on:** A03,C20.
- **A10 Form-change execution** — Mega, Dynamax/Gigantamax, Tera and custom form transitions where supported. **Done when:** Transformations follow game-specific rules without altering species identity. **Depends on:** A03,C22.
- **A11 Complete turn-order engine** — Priority abilities, speed modifiers, Trick Room, Quick Claw, switching and ties. **Done when:** Turn order follows selected game rules and randomness is represented. **Depends on:** A03,I08.
- **A12 Advanced moveset evaluation** — Real targets, abilities/items, accuracy and conditional offensive coverage. **Done when:** Analysis can compare actual movesets under specified conditions. **Depends on:** I14,A01.
- **A13 Team candidate comparisons** — Assess additions, replacements, synergy shifts and role complementarity. **Done when:** Before/after team metrics available without embedded bot strategy. **Depends on:** I12,I13.
- **A14 Multi-trainer gauntlet analysis** — Analyze sequences, grouped opposing teams, 12+ Pokémon and resource constraints. **Done when:** Supports grouped trainers and overall gauntlet comparisons. **Depends on:** I10,I12,A13.
- **A15 Team role and archetype utilities** — Walls, pivots, setup, hazard control, weather, archetype descriptors. **Done when:** Return reusable descriptive features without hardcoding one project strategy. **Depends on:** A13.
- **A16 Full battle simulation utilities** — Move execution, effects, switching and deterministic/random battle state. **Done when:** Can simulate interactions with configurable game rules. **Depends on:** A03,A01,A08.
- **A17 PokéRogue whole-run integration** — Bot reuses library combat/team/item calculations, while run control remains in bot. **Done when:** Bot calls shared mechanics for both battle and team/item decisions. **Depends on:** A01,A09,A14.
- **A18 Damage website integration** — Python backend/API exposes shared damage calculation to web interface. **Done when:** Web site requests calculations from one shared engine. **Depends on:** A01.
- **A19 Advanced data importer automation** — Automated source version discovery, delta audit, conflict reports, patch snapshots. **Done when:** Reimport of modified game version is repeatable and provenance preserved. **Depends on:** I20,I24.
- **A20 Game-specific mechanic extensions** — Mod-specific rules/plugins including custom abilities, items, and new types. **Done when:** New mechanics can be registered without rewriting basic API. **Depends on:** A08,A09,A03.
- **A21 Advanced encounter/obtainability rules** — Locations, progression flags, transfers, trade/encounter conditions and availability. **Done when:** Available vs obtainable vs unknown remain distinct. **Depends on:** C27,I18.
- **A22 Automated run/team decision helpers** — Optional reusable algorithms discovered during bot/search projects; avoid project-specific automation. **Done when:** Only shared decision primitives promoted after proving reuse. **Depends on:** A13,A17.

## 6. Update requests — dedicated section
When an already finished item needs to change, set its status to `Finished - needs update`, then add a record below. The companion workbook has a separate **Updates** worksheet with fillable rows.

| Update ID | Task ID | Date logged | What needs updating | Why / expected behavior | Priority | Resolution status | Date resolved |
|---|---|---|---|---|---|---|---|
| U001 | _(task ID)_ | YYYY-MM-DD | _(specific change requested)_ | _(why and acceptance test)_ | _(low/med/high)_ | Open | |
| U002 | | | | | | | |

### Update-note template
```text
Update ID: U___
Task ID: C__ / I__ / A__
Current behavior:
Problem or desired improvement:
Exact change needed:
Acceptance test / how to verify:
Priority / blockers:
Resolution summary and date:
```

## 7. Maintenance workflow
1. **Start work:** Change task to `In progress` in Excel. Record design choices and tests in project commits/notes.
2. **Finish work:** Verify its completion test, then change to `Finished` and record a milestone in Change Log.
3. **Revise work:** Change completed task to `Finished - needs update` and add an Updates row using its permanent task ID. When resolved and tested, set status back to `Finished` and mark update resolved.
4. **Add a requirement:** Assign a new permanent ID under the correct tier without renumbering existing IDs. State whether approved or still a proposal.
5. **At each major milestone:** Update blueprint and tracker together, increment document version and save copies to the project repository.

## 8. First coding session: precise start
1. Make `pokemon-library/` in VS Code, with `pyproject.toml`, `src/pokemon/__init__.py`, `tests/`, `datasets/`, `migrations/`.
2. Create a Python virtual environment and install editable: `py -m venv .venv`, then `.\.venv\Scripts\python.exe -m pip install -e .`.
3. Confirm `.\.venv\Scripts\python.exe -c "import pokemon; print(pokemon.__version__)"` works; this completes C01.
4. Create a minimal SQLite migration and species/forms rows (C02–C05), plus the smallest read-only repository (C03).
5. Implement a minimal `GameContext` and `Pokemon` reference object (C06–C07), then test `gen5.get_types("Clefairy")` vs `gen9.get_types("Clefairy")`.
6. Only after that expand to additional data and type tables. We do not need to resolve 35 table implementations first.

## 9. Planning status and open implementation questions
**Approved planning:** purpose, three tiers, context concept, canonical SQLite + importer strategy, the 35-table conceptual structure, per-category overrides, game-version handling, normalization, legal-but-warn behavior, and separation of mutable state.
**Not yet finalized (decide during coding, do not block start):** precise model constructor signatures; strict-mode option; warning object protocol; schema migrations implementation; cache strategy; game-specific advanced mechanics registration; exact final SQL key layout; and release packaging/publishing. None requires a new long requirements workshop.

## 10. Change log
| Date | Version | Change |
|---|---|---|
| 2026-11-28 | 1.0 | Created approved master blueprint with three-tier implementation tracker, four statuses, update queue and first coding steps. |

