# ImpactTips tooltip verification

Updated 2026-12-06. Vanilla and HammerwatchPlus only, pinned game build **25932569**.
This is a scoped test record, not universal tooltip or combat sign-off.

## Latest (2026-12-06): remaining drafted surfaces

Source `0cea3a2d` (branch `feature/item-impact-tooltips`, merged with main at
`5aa331ef`), build 25932569, Linux lab, solo, forced setup. Every run below is PASS
with a final, non-partial result, clean teardown, no errors and unchanged user
config, saves, install and focus. Every screenshot was viewed.

| 2026-12-06 run | Scope |
| --- | --- |
| `132742-impacttips-trainer-context-lab` | Trainer rows: Fireball rank 1 owned, 2 buyable, 3 unavailable, 5 buyable and 5 owned (after `skillup`); Magic Missiles 1 owned and 2 buyable. Capture checks pass for all seven. |
| `132820-impacttips-stash-context-lab` | Stored cap with nothing matching to compare (empty match comparison fallback), stored/equipped/inventory wand hovers, real stored-wand comparison, and a hover on the second stash tab. |
| `132333-impacttips-hud-sweep-lab` | Real HUD overlay hovers for Fireball, Magic Missiles, the main-hand Fire Bolt and the off-hand Glyph of Fire, wizard only. |
| `132406-impacttips-secondary-skill-lab` | Ranger with a Short Bow: equipped paired skills (Quick Shot, Arrow Volley) and the real equipped-item hover. The HUD secondary popup and combat are not tested. |
| `132504-impacttips-hit-damage-lab` | Regression: live Fireball, HUD popup, town and mission inspection. |
| `132548-mod-all-lab` | impacttips compiles and loads with every packaged module. |

Retained failures from this round: `123909` and `131701` (HUD sweep).
`123909`: `impacthud` was an unknown command; the helper's `Init()` was never
called (nor `impactsecondary`'s). `131701`: three hovers passed, and the off-hand one
timed out because the oracle text was captured while the freshly equipped tome had
0.09s of cooldown left, while the live popup read 0s. `132225` reproduced it with
both texts logged. The oracle now reads the text each frame; no assertion was
relaxed. Earlier runs `123722` (trainer) and `123835`/`132046` (stash) passed on
earlier harness source and are superseded by the reruns above. A stash screenshot
first looked like a clipped cap tooltip; a layout dump and pixel measurement showed
the text 8 px inside the border (screenshot downscaling), so no defect.

Gaps observed: the Fire Tome's Glyph of Fire reports "No supported direct hit
calculation". Still untested: other classes' HUD builds, offscreen inventory,
locales, resolutions, controller input, all affix combinations and full-cast or
combat accuracy.

## 2026-11-30: additional surfaces and fetch-context repair

Source `12269a4e6774e027ec964e0f6c8b5bb1705e60122e214d1a80a2e845bdccd006`,
2,283 files, build25932569 remained frozen across eight serial native PASS runs.
Every run has final non-partial inner results, no errors or build drift, clean
teardown and unchanged user config/saves/install/focus guards. All 23 screenshots
from these eight runs were inspected. Selected host suite:232 passed/seven
subtests; generated config/verb, module, override and diff checks passed.

| 2026-11-30 run | Scope |
| --- | --- |
| `230542-impacttips-weapon-menu-lab` | Main/offhand native hover-driven information panels, item/skill identity and unchanged state. These widgets deliberately have no popup; this is not ImpactTips panel-preview coverage. |
| `230622-impacttips-spirit-wolves-lab` | Independent full-intensity per-hit oracle at five ranks, physical and ice channels rounded separately:134/156/178/200/222 in this fixture. No fan-count multiplier or full-cast claim. |
| `230723-impacttips-skill-sweep-lab` | 1,107 native-current definition contexts and 3,491 projected-provider rank contexts. |
| `230820-impacttips-item-sweep-lab` | 1,016 item tooltips, 812 applicable quality variants/all242bases, 823 comparisons (347 synthetic self). 136 valid HWP extra-affix shapes/145extras. |
| `230922-impacttips-ui-sweep-lab` | Seven equipment-slot hovers, three inventory candidates and three real comparisons. |
| `231009-impacttips-universal-contexts-lab` | Live Fireball HUD plus native builder/rank, item-skill routing, equipped-item, comparison and pagination checks. Constructor cases are not additional real menu hovers. |
| `231056-impacttips-trainer-context-lab` | Fireball and Magic Missiles: owned rank1 and buyable rank2. Native-description and provider fetch-purity checks separately pass for all four cases. Fireball2 retains its independent numeric oracle. |
| `231135-impacttips-stash-context-lab` | Stored cap/wand, player-equipped wand and player-inventory wand hovers; actual stored-wand comparison action. Mode changes invoke the native handler rather than claiming mouse clicks. |

The expanded trainer test first failed in `225623`: actual tooltips matched, but
the incoming fetch handle changed. The shared `AppendSkillDesc` prepared native
skill data without restoring it. The production fix snapshots/restores the array
around native localization, retaining native text and exact incoming handles.
The earlier owned/buyable split reflected test ordering/context, not a proven
ownership-specific engine rule. `230203` first passed after repair; `231056`
repeated it on the final source. No state assertion was relaxed.

Stash `225549` first passed three hover contexts; `230240` added real comparison.
Weapon-menu `230319` failed unnecessary click-event assertions: native widgets
declare `func-hover="show-skill"`, not a click action. The corrected test keeps
strict pointer/hover/panel/state checks and does not invent production click or
popup behavior. Failed trials remain retained. These newer results supersede
the earlier global Spirit Wolves and stash deferrals, not every case within them.

Remaining: secondary item-skill combinations; unavailable, higher-rank and maxed
trainer rows across classes; broader learned HUD skills/builds; stash empty-match
comparison fallback, additional tabs/items and offscreen inventory; alternate
locales/resolutions/input modes; all affix combinations and full-cast/combat
accuracy. **The user's every-tooltip verification request is not complete.**
No installed build was changed.

## 2026-11-30 scoped native acceptance

**Update: native acceptance completed after Steam started.** Source
`4333342e3be80dea84be610709b0a066a4c0adc8a09cb7570510062a5d4f9c41`,
2,277 files, build25932569 stayed unchanged before and after the serial queue.

| Run on 2026-11-30 | Verified scope |
| --- | --- |
| `223029-impacttips-item-sweep-lab` | 1,016 distinct item tooltips; 823 comparisons, including 347 synthetic self-comparisons. All 242 base definitions and 812 applicable quality variants checked. |
| `223138-impacttips-ui-sweep-lab` | Actual hovers on all seven populated equipment slots, three visible inventory candidates and three real context comparisons. All six screenshots inspected. |
| `223243-impacttips-skill-sweep-lab` | 1,107 native current-rank definition contexts and 3,491 unique projected-provider rank contexts; not 3,491 trainer hovers. |
| `223337-impacttips-expanded-family-checks-lab` | 35 independent rank checks across seven families; Spirit Wolves still deferred. |
| `223430-impacttips-trainer-context-lab` | Actual rank-two Fireball hover, state checks and both screenshots visibly showing the correct target. |

Paths are under `gamelab/results/20261130-`. Each run has final outer PASS,
clean teardown, no errors or build drift, final non-partial inner results and
unchanged user config, saves, install and focus guards. Every produced screenshot
was inspected. Main independently audited the complete 968 base/quality pairs:
812 generated and 156 explicitly inapplicable, with no duplicate or missing pairs.
Of the generated items, 126 exceeded vanilla counts but satisfied the strict HWP
shape check, totaling 138 extra modifiers. This confirms the new run's legal HWP
shapes, not the unrecorded modifier counts of all 131 historical failed attempts.

The offhand inventory candidate was the fixture's Frost Tome, compared against
the equipped Fire Tome. Tests checked actual identities, not merely setup intent.
No installed pack was changed. Stash, additional trainer rows, weapon menus,
offscreen inventory, alternate builds and all affix combinations remain untested.

### Preparatory work and initial readiness block

The item harness now distinguishes vanilla `IsValid()` from a separate, strict
HWP extra-affix shape check. The latter requires the active affixes module and
settings, native tier order, bounded Rare/Epic tier counts, unique modifier IDs,
compatible exclusive groups, and source-backed skill constraints. It records both
validity flags and tier counts; production validity and generation are unchanged.
Focused host pytest passed five tests. These models do not compile AngelScript or
establish that the earlier 131 rejected variants all had valid extra affixes.

The expanded real-hover scenario targets main-hand, offhand, head, hands, chest,
back and feet, plus visible main-hand/head/offhand inventory candidates and their
three actual comparison actions. Enumeration excludes empty, clipped and mirrored
two-hand duplicates. The targets subsequently passed in `223138` above.
Offscreen inventory, stash, additional trainer rows and weapon menus remain gaps.

Initial readiness was blocked: `./gamelab.sh doctor` reported Steam not running.
The pinned build and other reported readiness checks passed. No new game run had
been attempted at that checkpoint; the subsequent new results are listed above.
Reviewed runtime source: `4333342e3be80dea84be610709b0a066a4c0adc8a09cb7570510062a5d4f9c41`
(2,277 files). Final selected host suite:215 passed and seven subtests; generated
verb/config, module, build override and diff checks passed.

## Historical 2026-11-19 native measurements

| Surface or contract | Evidence | What passed |
| --- | --- | --- |
| Loaded skill definitions | `181922-impacttips-skill-sweep` | 1,107 native current-rank definition tooltip contexts. |
| Projected provider decoration | Same run | All 3,491 loaded rank contexts; independently checked unique context/rank records and contiguous ranks. Not 3,491 trainer hovers. |
| Seven additional damage families | `181818-impacttips-expanded-family-checks` | 35 independently calculated rank packets; Spirit Wolves excluded from this oracle. |
| Loaded item builders | `182822-impacttips-item-sweep` | 446 unique item records, including all 242 base definitions at one eligible quality each. |
| Comparison builders | Same run | 253 cases: 164 comparisons with equipped same-slot items and 89 explicitly synthetic self-comparisons. |
| Real equipped/inventory/comparison UI | `183858-impacttips-ui-sweep` | One populated main-hand widget per equipped/inventory surface, then the real context action and comparison panes; strict pointer and state checks. |
| Trainer rank-two Fireball | `184431-impacttips-trainer-context` | Actual hover, persistent target, pre/post state checks and a main-inspected screenshot visibly showing Fireball level two. |

Run names above have prefix `gamelab/results/20261119-` and suffix `-lab/`.
All completed rows have final outer PASS, clean teardown, no build drift, no
runner errors and unchanged user files. Skill/family source: `70e4a940...`;
item source: `4f6f727b...`; real UI source: `60c0fc3e...` (2,277 fingerprinted files).
The corrected trainer uses source `fe7cabc9...`.
These source epochs differ because subsequent work changed test helpers.

Main inspected equipped, inventory and comparison screenshots. The comparison
shot visibly contains both Fire Wand panes. The tests preserve native text,
check appended provider content or fit fallback, and check preview state.
They do not independently verify every damage calculation.

## Retained failures and incomplete checks

- `181411` family check failed an overly specific reason assertion. Expected
  damage was unchanged; the surviving applicability qualifier is now checked.
- `182032` item sweep: all 398 constructed item tooltips passed, but 48 special
  non-drop definitions failed setup. Source-backed metadata setup subsequently
  covered the 40 joints and eight fish without changing acquisition rules.
- `182928` and instrumented `183358` UI trials crashed with access violations.
  Logs localized the failure to the helper's cached group access. GUI-root ID
  lookup removed the crash; the precise engine fault is not established. Each
  owned failed process was accounted for before standard private-lab recovery.
- `183658` real hovers and comparison passed, but strict pointer checks failed:
  fractional host positions differed from truncated logged coordinates. One-time
  pixel quantization fixed this without weakening the assertions.
- `183931` trainer assertions passed, but the screenshot showed Magic Missiles
  rather than the target Fireball. **Visual verification failed.** A corrected
  target-center capture helper passed in `184431`; the old shot remains a failure.
- `184520` all-quality setup generated 681 variants across all 242 base definitions.
  All 885 constructed item tooltips and 692 comparisons passed. However, 131
  attempted Rare/Epic variants had invalid generated modifier counts, so the
  overall run failed. Those attempted variants have not passed tooltip testing.

## Remaining scope

The applicable-quality matrix now passes with one random affix roll per quality,
not every affix combination. Real hovers cover all seven populated equipment
slots in one fixture, not every item or item-skill state in those slots. Every
learned skill, trainer row, stash entry and weapon menu is not yet covered.
Different class builds, owned modifiers, locales, resolutions and input modes
also remain separate cases. The existing damage inventory retains conditional
and unknown contexts. No installed build has been changed.
