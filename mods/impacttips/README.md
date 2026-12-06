# Item impact and live skill tooltips (implementation draft)

Display-only Quality of Life module, with a local `impacttips.enabled` switch.
Uses the game's existing pixel fonts, tooltip panels, item descriptions and
keyboard/controller item-selection behavior. No new icons, palette or animation.

## Item details

Hover or select equipment/trinkets in the character screen or stash. The native
tooltip remains, followed by:

- Direct, unconditional attack/spell power and its isolated change to the
  current power term, `(200 + power) / 200`. Active items show a removal change;
  inactive items show an addition change, **not** a replacement/equip simulation.
- Unconditional `Modifiers::Damage` attack/spell bonuses, labeled additive.
- Matching-skill cooldown multipliers, with a warning that mana and animation
  constraints can prevent a DPS gain.
- A disclosure when conditional, converted or other effects are not estimated.

Unsupported-only items get one short coverage message, not a header and repeated
status/disclaimer section. Supported facts appear first.

Known conversion classes on either the current build or candidate suppress the
power-change percentage. Trinkets use the game's attuned modifier list when
appropriate. Original requirements, skills, prices, icons and compare panels
are preserved. Compare mode enriches only the hovered item, not a computed
loadout delta. Shops, ground loot and chat-link tooltips are not covered.

This is not a general item optimizer. Attribute-derived spell power, stat-based
weapon damage, crit, proc uptime, summons, target mitigation, resource sustain,
conditional bonuses and arbitrary third-party stat transformations are not
modeled. The displayed percentage is only a power-term calculation and must not
be described as total item damage. Ordinary item details are refreshed while
mouse-hovered every 250 ms; compare/controller details refresh on native selection,
not continuously.

## In-run skill details

Hover a weapon/skill icon in the HUD. The compact native-styled tooltip shows:

- The skill's current attack- or spell-power term, not a final hit prediction.
- Modified cooldown and remaining cooldown, from the live skill instance.
- Damage credited to that skill by the game's `statsRun` counter during this run.
- An explicit empty state, and a separate town message rather than old-run data.

Values refresh every 250 ms. Menus hide the HUD tooltip; spectated/remote skill
data is not displayed as the local player's. No damage hook, save write, equip
operation or stat rebuilding is used. Native counters follow their original
mission-reset behavior and persist across floors.

**Recorded damage is not DPS or a promise about the next hit.** It follows native
attribution, can include overkill, and excludes damage not assigned to this skill
by the native counters (including some afflictions/item effects).

## Controller-accessible inspection and long content

### Calculated hit damage

The skill popup and inspector now include a calculated **non-critical hit**
before enemy defenses, including in town. They use current weapon damage,
attack/spell power, global and elemental multipliers, live damage buffs and the
skill's damage multiplier. Damage is rounded per element, as in the native path.
The recorded run total remains a separate field; neither number is sustained DPS.

Direct hits, projectile contact, projectile end effects, explosions and DoT ticks
are labelled separately rather than added into an unsupported cast total.
Explosions/projectile secondary effects show full-intensity upper values; distance,
charge, bounces and other intensity changes can reduce them. Conditional and
target-dependent bonuses, critical hits, procs and additional hits are excluded explicitly.

Supported readers cover the ordinary melee/hitscan/projectile/nova timeline actions,
direct projectile/explosion/charge skills, and target-independent Damage,
PlayerDamage and StatBasedDamage packets. Bound projectile values use the live
skill's fetch context, restored before returning. No attack, effect application,
unit spawn, RNG roll or combat callback is invoked by the preview. Unknown or
target-dependent damage packets do not become a misleading zero; the UI reports
that there is no supported calculation, or that additional effects may apply.

Sorcerer Frost Nova uses the nova projectile reader. Elemental Orb's periodic
explosion reader accepts its neutral `enemy-dmg=1` effect-list entry, but still
refuses entries with conditional, intensity or other extra fields. Orb's number
is one full-intensity explosion application, not damage over the orb's lifetime;
secondary projectiles and repeated applications are not added together.

The local `impacttips-hit-damage` scenario checks a live wizard/weapon, Fireball's
bound damage and rank change, the actual HUD hover popup, and town/mission
inspection. Its controlled native DamageActor comparison is lab-only and disables
crits temporarily; it is not evidence of a natural cast against every enemy.

In the player menu's **Plus tab > Quality of Life > Item impact and skill
tooltips**, activate **Inspect impact**. This opens a native focusable window
with Skills/Items buttons, previous/next subject, previous/next page, and Close.
It covers current skills, worn gear, bag equipment and collected trinkets.
The inspector uses native window navigation rather than cursor hit-testing.
`hwp inspectimpact` opens the same window from the console; `hwp impact` retains
the text-only summary.

Inspector pages are measured using the same native text-font alias as the body.
UTF-8 code points are not split, full source text is retained, and resize/content
changes repaginate without resetting control focus. Subject names and caveats
are included in the paged content. The panel adapts to the available viewport;
below 200x180 GUI units, or if its header leaves less than a body line, it reports
that the UI scale/resolution must change instead of opening overlapping controls.

The item extension is measured **before insertion**, including comparison-panel
width and native frame spacing. If it would overflow, a small inspector hint is
tried instead; if even that cannot fit, the native item tooltip is left unchanged.
No estimate is shown without its caveat. Oversized HUD skill tooltips similarly
fall back to the inspector hint, and never draw an oversized panel. This guards
the extension; it does not redesign an already-oversized vanilla item tooltip.

Native checks cover font measurement, page controls, controller-mode selection
and the default lab viewport. They do not establish every resolution, physical
controller navigation or ordinary-combat damage attribution. See validation below.

## Implementation boundary

The base library exposes an optional `HWP::ItemInsights::Provider`, following its
existing optional-provider pattern. Existing owned item-widget, character-screen
and stash overrides call it. Without this module those calls return the native
tooltip unchanged. The extension initializes only its new text block instead of
reinitializing or cleaning up the native tooltip's existing blocks.

## Validation status

2026-11-13, pinned build **25932569**, private hidden/muted Linux GameLab:

- Native compilation passed after fixing the generic widget visibility check
  (`m_visible`, not the interactable-only `Visible()` method).
- `impacttips-inspector-smoke 20261113-122117` passed: mouse Skills/Items,
  previous/next, Close, controller-mode right/forward selection from a known
  pointer anchor, posted Escape, Plus action dispatch and local opt-out.
- `impacttips-native-checks 20261113-122035` passed: native font pages at 120/344
  units preserve every source byte; oversized tooltip append is refused without
  changing native size; a short append succeeds; both visible page controls work.
  A seeded mission counter agrees with the qualified skill display. This is
  **forced-state counter wiring**, not ordinary combat or a DPS benchmark.
- Both runs have final non-partial results, no build drift/errors, clean teardown
  and unchanged real saves/config/install. Screenshots were inspected.
- Host arithmetic/source checks are separate from native execution. The focused
  host suite and generated config/verb checks pass; override comparison passes.
  The unrestricted Linux suite has existing Windows-only `ctypes.WinDLL`
  collection failures and is not reported green.

Source epoch and failed attempts are recorded in the
[audit follow-up](../../docs/qa/impacttips-audits/follow-up-001-2026-11-12.md). Save admission is
restored through a private home-volume mapping and verified fixed-drive anchors,
not ignored directory reparses. No installed mod was updated. Broader acceptance
below remains open; this is not blanket release approval.

## Remaining broader native acceptance

1. Compile/load `impacttips` alone with its library and with the full mod stack.
2. Inspect common AP/SP books, Codex, damage affixes and Hourglass. Verify
   additive/removal signs, rounding, attunement, inactive items, unmet requirements,
   conversions, conditional effects and negative power against native stats.
3. In a mission, damage an enemy, then hover the actual used skill. Compare the
   displayed total against the native skill counter. Observe zero/positive damage,
   floor changes, a new mission, respecs, weapon swaps, summons and death/spectating.
4. Add/remove cooldown equipment and Hourglass. Compare displayed full and
   remaining timers against actual cooldown behavior; do not infer sustained DPS.
5. Inspect native panels, normal/compare mode, stash, mouse and controller
   selection, multiple UI scales and low resolutions. Open Inspect impact through
   the Plus tab using actual menu navigation; exercise both modes, every subject
   and page button, disabled boundary states, Back/Close, and setting opt-out.
   Check clipping, overlap, long localized text and retained caveats on all pages.
6. Turn the setting off while hovered: no added panel remains. Turn it back on,
   rehover, and verify no duplicate blocks or native resource cleanup errors.
7. Repeat screenshot/log/isolation review for each additional scope. The existing
   scoped passes do not substitute for these broader checks.
