# Item impact tooltips: implementation draft

2026-11-12. Separate from the item-power research PR (#122).

## Direction

Extend HoH2's native tooltips for players inspecting their current build. Reuse
the existing parchment/pixel panel, bitmap fonts, skill and item names, and
native focus/hover behavior. No new artwork, colors, meters or animation.
Reading: in-game inspection UI for HoH2 players, native pixel-art language;
ENERGY 1 / RHYTHM 1 / MOTION 1. The UI should explain a specific number, not
assign an unsupported universal item score.

## Decisions

- Calculated hits precede cooldown/run totals in the existing skill view, including
  in town: this answers the player's per-hit question without confusing it with
  accumulated damage. Direct hits, projectile contact and explosions remain
  separate applications, qualified as non-critical and before target defenses.

- Native panel/font: preserve visual continuity and avoid new asset dependencies.
- Append item details: preserve the original requirements, price and complex effects.
- Name damage channels: weapon attacks and spells are different scaling categories,
  regardless of the item's damage element or the player's class.
- Narrow power estimates: show addition/removal of direct unconditional power only;
  no equip simulation, target assumption or unsupported total-DPS prediction.
- Recorded skill damage: use the game's existing mission counters, not another
  hook-based tally with its own reset/attribution rules.
- Live skill timers: read the current skill instance rather than static rank prose.
- Quarter-second refresh: update hovered live values without rebuilding text each frame.
- Partial/empty/town messages: distinguish unsupported effects and missing observations
  from effects with zero benefit.
- Local opt-out: this is a display preference, not a host-controlled balance change.
- Native focusable inspector: the same skill/item information is available from
  a Plus-tab action without hovering HUD icons or typing console commands.
- Measured pagination: full subject names, numbers and caveats fit the available
  body area at native text size, including UTF-8 content.
- Pre-insertion fit checks: overflowing extensions use an inspector hint instead
  of clipping text or discarding qualifications around a visible estimate.
- Unsupported-only coverage message: do not spend several lines on a section
  that has no supported fact to report.

## Scope and limits

Implementation and native acceptance checklist: [module README](../../mods/impacttips/README.md).
Scoped native compilation, hover and inspector checks now pass, including the
reported Sorcerer Elemental Orb and Frost Nova cases. See
[audit 003](../qa/impacttips-audits/audit-003-2026-11-13.md) for exact runs and the failed
broader all-mod smoke. This is not validation of every skill or viewport.

The user approved all four findings in the [after-implementation audit](../qa/impacttips-audits/audit-001-2026-11-12.md).
The [follow-up](../qa/impacttips-audits/follow-up-001-2026-11-12.md) distinguishes the
implemented changes from native acceptance that remains blocked. No visual or
release approval is implied.
