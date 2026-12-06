# RE notes: Heroes of Hammerwatch II

## 2026-12-06: item tooltip block layout and live HUD text

- An item tooltip's frame is drawn per block (`GUI/Tooltip.as` `ToolTip.Draw`), and its
  height is the sum of block heights; the bottom border overlaps the last block, which
  is why native sets `m_heightAdd = 4` on it. `HWP::ItemInsights::TryAppend` keeps that
  bookkeeping: the stash cap and wand tooltips measured exactly the sum of their blocks
  (cap 140x130, 7 blocks; wand 140x272, 9 blocks).
- GameLab screenshots are downscaled from the game window (130 units drew as 108 px),
  so small text can look clipped when it isn't. Measure rows before calling it a bug.
- The impacttips HUD popup rebuilds every 250 ms, so live fields (cooldown remaining)
  differ from text captured earlier. Oracles must read the text at the same time.
- A freshly equipped offhand tome starts with a short cooldown (0.09 s observed).

## 2026-11-30: shared description context repair and new surface acceptance

Trainer225623 exposed changed fetch handle0 on the first owned Fireball and
MagicMissiles hovers, despite correct native/provider text and widget identity.
The actual hwplib AppendSkillDesc1102 calls PrepareSkillFetchData; native
PlayerBase265-268 clears/reloads the live array. Same-skill subsequent hovers can
hide this mutation by retaining identical handles. The owned/buyable difference
in that run is not proof of an ownership-dependent engine rule.

Fix: two lines in hwplib PlayerMenu/Modifications.as snapshot incoming handles
before preparation and restore after both native localized strings. Null-actor
formatting and native description values remain unchanged. Trainer baseline
and provider phases now assert purity separately rather than priming the state.
230203 first passed all four cases; final-source231056 repeats actual owned1/
buyable2 Fireball and MagicMissiles with correct screenshots and phase guards.

Frozen12269a4e6774e027ec964e0f6c8b5bb1705e60122e214d1a80a2e845bdccd006,
2283files/build25932569: native menu230542 (actual nativehover/panel/no-popup,
not an ImpactTips panel), Wolves230622 (five independent per-hit ranks),
skill230723 (1107/3491contexts), item230820 (1016items/823comparisons), UI230922
(7slots/3inventory/3comparisons), universal231009 (HUD/routing/constructors),
trainer231056 and stash231135 (4hovers/3widgettypes/1realcomparison) all PASS
final/clean/no errors/drift with before/afterfingerprints identical. All23shots
inspected. Host232PASS/7subtests and generated/module/override/diff checks pass.

Weapon-menu230319 remains FAIL: extra click assertions were inappropriate for
GUI widgets with func-hover=show-skill and no click action. Corrected source
tests the actual hover action, preserving pointer/state assertions. Stash225549
and230240 earlier passes retained. No user save/config/install/focus changes and
no deployment. Secondary item-skill, unavailable/maxed trainer and broader class/
HUD/stash/fallback cases remain; not full-cast or every-tooltip sign-off.

## 2026-11-30: remaining surface source findings (acceptance pending)

The native modifications menu is PlayerMenuModificationsTab, opened with the
`mods` tab ID. Its skill-list and skill-icon omit show-tooltip; SkillWidget.Load
defaults that flag false and ShowTooltip returns immediately. Do not enable a
new production popup solely to pass a tooltip test. Native information-panel
selection and its main/offhand item identities need separate acceptance.

Spirit Wolves' previously missing intensity link is available in the SDK:
PlayerTargetingHelper400/565/593/621/643 activates at1.0f;
PlayerSkillDirectional58-72 stores intensity in its timeline;
PlayerSkillTimeline.ExecuteEntry143 passes it to DoActions. The global action
ShootProjectileFan only overrides direction; ShootProjectile.DoAction142 and
Apply238 pass the incoming intensity unchanged to each projectile. This is not
the separate Skills::ShootProjectileFan implementation. NewProjectile retains
owner/intensity and forwards the owner into hit effects. Explode's falloff check
only runs below dist-scaling500, so the wolf's1000 does not add distance falloff.
The authored hit has separate physical and ice spirit-dmg channels60/70/80/90/100.
Any oracle must round both channels independently and must not multiply the
per-hit packet by the fan count. A dedicated native check is being prepared;
this source finding alone is not a combat or full-cast measurement.

## 2026-11-30: item-quality and expanded-hover native acceptance

Frozen source4333342e3be80dea84be610709b0a066a4c0adc8a09cb7570510062a5d4f9c41,
2277files/build25932569. Native item223029 generated812legalqualityvariants across
242bases, plus204loadeditems:1016distincttooltiprecords/823comparisons. All968
base/qualitypairs independently partitioned into812generated+156inapplicable.
126generateditems exceeded native exactcounts but met the strictHWPtier shape,
with138extramodifiers total. No setup or tooltip failures. One rolled variant per
applicable quality is not all affix combinations or ordinary acquisition evidence.

Native UI223138 exercised7equippedslots,3visibleinventoryitems and3realcontext
comparisons. Main inspectedall6screenshots; the finalcomparison correctly pairs
fixtureFrostTome with equippedFireTome. Skill223243 retained1107nativecurrent-rank
and3491uniqueprojected-provider contexts; family223337 retained35rankoracles;
trainer223430 capturedactualFireballrank2. Every generatedshot inspected. Allfive
outerPASS/finalinner/cleanteardown/noerrors/nobuilddrift with sourcebefore/after
identical and userisolationguardsunchanged. No installedbuildchanged. Additional
trainer,stash,weaponmenu,offscreeninventory andSpiritWolvesoracle remain gaps.

## 2026-11-30: extra-affix tooltip setup validation (native pending)

The affixes EquipmentGenerator override runs its vanilla tier loop first, then
calls RollExtra at572-574. Affixes.as104-129 permits one extra Rare suffix and one
extra Epic prefix. AddOne72-100 excludes duplicate modifiers and extra skill mods
when the base or existing modifiers already carry a skill. Native pool filtering
at395-455 enforces exclusivity and excludes skill mods on bases with a skill.
Native Equipment.IsValid171-174 still demands the exact vanilla count. It is not
changed by this work.

ImpactItemSweep now records native validity separately and accepts extra-count
items only through an explicit HWP shape check gated by the loaded hwp-affixes
module and enabled/chance settings. The check preserves native tier ordering and
count bounds, ID uniqueness, exclusivity and native-versus-extra skill rules.
Two native vanilla-tier skill mods are not newly rejected: the generator resets
its hasSkill local each tier. Host models are not AngelScript execution.

GameLab doctor on this continuation refused readiness because Steam is stopped.
No native game was launched, no validity gate was bypassed and no installed pack
was changed. The prior131 invalid-count attempts remain unclassified at runtime
until the revised per-variant evidence is collected.

## 2026-11-19: leap landing and burning Meteor components

Source3cca13f53fd3943a502b63f8558cc996efb226952f25234c97652837c4f3cb19,
2269files/HEAD4cfbb3bf, build25932569. Delegated work reviewed by main against:

- PlayerSkillLeap50-53/124-125: land-effects receive the source skill ID and run
  at intensity1 on successful leap deactivation. Shadow Strike authors physical
  strike-dmg60/80/100/120/150. Explode201-213 keeps intensity1 at dist-scaling1000.
- IEffect123-151/328-347: exact only-actors filter rejects non-actors without
  changing numeric intensity. Raw reader accepts only that one-key dictionary;
  live reader requires the other modifier fields to remain inert. Unknown or
  target-self/intensity-changing modifiers still stop traversal. Merge boundaries
  follow native null-effect modifier boundaries; global depth/visit limits remain.
- Burning Meteor retains BombBehavior owner forwarding and the base explosion's
  physical/fire meteor-dmg binds. Its extra burning-area SpawnUnit remains omitted;
  comet's intensity-mul-bind is deliberately not whitelisted.
- Buff audit confirmed attacker scaling scope against PlayerBase841-854/927-932.
  ActorBuff234-242 uses stored intensity; preview states fresh/full-intensity1,
  not existing tick/refresh/stack intensity. Real numeric live-hook reachability
  remains unproven; synthetic Flamewalker entries do not establish aura coverage.

Native additional160629 overallFAIL at source d59db560… is retained: all five leap
ranks passed, but synthetic burning component emitted0 because its fixture context
contained the enclosing skill parameters, not the binds dictionary. Main reviewed
repair against DefinitionDamage150-156; corrected check validates meteor-dmg100
before reading and immediately restores handles. No production/expected changes.
Native160850 overallPASS: leap67/89/111/133/167, burning explosion222, prior families,
guards and state preservation. This is loaded-definition/component acceptance, not
ordinary combat or learned-leap HUD acceptance.

Current-source universal160955, family161032, fullstack161123, trainer161250 and
Sorcerer HUD/inspector161340 allPASS final/clean/no drift/error/user-file changes.
Main inspected Fireball/Orb/Nova screenshots. Trainer observed tooltip assertion
passes but transient-frame image capture remains unresolved. Final host suite
183PASS/seven subtests; generated/module/override/diff checks green, frozen source
fingerprint unchanged across accepted native queue. No control retry/deployment.

Fullstack161123 inventory:3887entries/3491rankcontexts,491 numeric contexts over38IDs,
2889conditional/111unknown/0complete modeled ranks. New numeric IDs relative125231:
beasts_spirit_wolves, berserker_leap, blades_mortal_strike, hwp_gladiator_barbed_net,
hwp_gladiator_whirl, hwp_thief_caltrops, hwp_thief_shadow_strike,
hwp_witch_hunter_crows, hwp_witch_hunter_ward. Independent delta review did not find
native acceptance for the other eight new IDs; their source and per-family native
oracles remain follow-up work. Numeric inventory is not full-family gameplay proof.

## 2026-11-19: Meteor, Blink, buff components and parent context

Source949c70dc37bb937e3626a6fdc081c018f02871034c4a4635d7bce6a2146e98b0,
2269files at HEAD4cfbb3bf, pinned build25932569:

- Known base Meteor only: BombBehavior49-70 forwards owner binds/prepares skill
  context;179 executes actions using GetOwner. Reader follows compiled base
  meteor.unit effects, with physical/fire meteor-dmg channels, qualified as one
  delayed explosion. Burning/comet variants and AI summon behavior stay excluded.
- Blink raw action projects requested-rank bl-dmg/100 onto authored pure100.
  Specs Arcane568-573 supplies the native intensity rule; runtime learned-skill
  BindF and previous-spell recasts are not called. Raw projection is not a live
  learned-skill/recast forecast; live wrapper remains explicitly unsupported.
- Packet/Fill/RawEffects/RawEffectEntries propagate optional intensity through
  native FillDamage per-channel rounding before player stat scaling, including
  merged effects. Default1 preserves existing callers; out-of-range[0,1] refused.
  Fractional buff/spawn child contexts are excluded rather than promoted to1.
- Buff reader accepts fresh, enemy-targeted literal fixed ticks for rawApplyBuff;
  duration/chance/tick availability guarded, no buffs applied. Native live hook
  reads existing ApplyBuff/ActorBuffDef only with matching weapon source and
  shared depth/visit limits. Refresh, existing stacks and procs remain excluded.
- Recoil Roll's exact class override composes the parent skill at its current
  parent rank with requested modifier rank and other owned modifier layers.
  Source ID/type remain parent, source multiplier excluded. Output explicitly
  says no standalone cast/current stats; not a net-equipment or stat simulation.

Native additional checks124602 PASS: authored rank forecasts Meteor222/278,
Blink28/33, recoil-parent266; synthetic fixed buff17/33/50 and two-channel half-
intensity packet2, rejected self/zero-duration/stack/out-of-range cases, restored
fetch/equipment/skill/counter state. Synthetic Flamewalker buff entries test the
reader contract, not Flamewalker's actual aura or existing-buff live path.
Other current-source PASS cases: tooltip124755, trainer124827, fullstack125231,
family125347, Sorcerer125453; all final/clean/no drift/error, userfiles unchanged.
Fireball/Orb/Nova screenshots inspected; trainer transient-frame visual gap stays.

Fullstack125231 export complete3887entries/3491rankcontexts:431 numeric contexts
over29IDs (IDs include modifier projections),2904conditional,156unknown. Zero
complete-modeled contexts reflects explicit partial scopes, not zero numeric
availability. Per-application availability is not verified whole-cast damage.
Host scripts/test.py173PASS/seven subtests plus generated checks current.

Bounded menu-continue diagnostics preserve the original guard/call/reply and log
before/after native ContinueGame. Control124910 failed in paladin fixture setup
before case assertions (character menu/no_character absent), final/clean/no drift.
Trace shows TownGameMode/zero managed windows/no managed WindowMainMenu/local
slot0; this does not establish native engine menu state or a causal fix. No blind
rerun/reset/cache edits. No current control sign-off or deployment.

## 2026-11-19: bounded adapters and separate native acceptance helpers

Native evidence on pinned build25932569:
- Universal `085449` PASS, source10bd3867…: item-skill routing, Fireball rank/HUD,
  weapon and comparison acceptance; final/clean/no drift, end screenshot inspected.
- Family `090448` PASS, source12b83c2c…: trap67/89,orb22/28,sniper266/356 in wizard
  rank forecasts, plus three conditional parent-modifier pairs; state restored.
  Retained failures085627/085943/090155 corrected harness starting-rank assumptions,
  failed dictionary output handling and the orb oracle's omitted spell-power term.
  PlayerClass91-92 defaults omitted type toSpell; PlayerRecord1352 includes authored
  startingLevel regardless of whether that other-class skill is instantiated.
- Trainer `091022` PASS, sourcee94d95c3…: module frame observer sees actual rank2
  hover, selected target and realtooltip containing100damage/nativecontent with
  unchanged fetch/counter. Frame observer avoids the later console command's
  pointer recentering. Screenshot taken after transient pointer job ends does NOT
  visually verify the observed tooltip. No direct ShowTooltip call used to pass.
- Fullstack `091213` PASS, same source: export3887entries/3491rankcontexts complete,
  numeric420contexts/26distinctIDs,conditional2894,unknown177. Complete modeled
  count0 because forecasts remain partial; this is not complete-cast coverage.
- Control `091513` FAIL during menu startup (`no SDL_app window`), before case
  assertions. Final/clean/no drift, gameexit0, unchanged user files. Queue stopped
  for diagnosis; do not borrow the historical control pass for current source.

Current selected host suite143PASS/seven subtests, generated checks current.
Universal scope and visual/regression acceptance remain unfinished. No deployment.

Control startup diagnostic091926 used existing GAMELAB_MENU_CONTINUE=1 to skip
Enter while retaining all ownership/isolation gates. The Quit dialog seen in
091513 disappeared, but ContinueGame acknowledgements still did not reach town.
Final/clean/no drift, userfilesunchanged; secondfailure retained. No further retry,
cache invalidation or broader harness rewrite was performed. Next investigation
must explain the cached-paladin/menu session transition before regression sign-off.

Reviewed native owner forwarding in TripMine.as48-82: bound values forward to
the owner, initialization prepares the source skill fetch context, and damage
forwards to the owner with weapon information. The trap reader remains restricted
to the two known bear-trap paths, death-triggered composite explosion actions,
shared depth/visit limits, and full-intensity per-application output. Ice intensity
modifiers remain excluded rather than guessed. CelestialOrb.as182 applies its
effect list at intensity1; its preview is explicitly conditional on timing and
targets. PlayerBase.as179-233 establishes parameter precedence and parent-modifier
layering. Classless parent modifiers are not assigned independent damage packets.
The two sniper classes override visuals/recoil around the native timeline; their
numbers remain qualified for first/full-intensity projectile applications.

New native lab helpers separate equipped item-skill tooltip routing from other
class definition forecasts. Item routing compares native disabled/enabled tooltip
sequences, retained content, fetch context, equipment references and counters.
It does not construct synthetic actors and does not claim native foreign-owner
coverage. Family checks use authored rank1/2 inputs for trap/orb/sniper forecasts
with wizard current stats, not acquisition, casting or an owned-skill combat test.
Their registry lookup is bounded4096 visits/depth8. Compilation and native outcomes
must be recorded separately after readiness completes. No deployment performed.

Host verification: selected scripts/test.py137 tests/seven subtests pass; verb and
config checks current. Bootstrap24 tests/23 subtests pass in a separate mocked
compiler invocation. A combined invocation initially leaked that fake compiler
selector into a Linux mock call-count test; rerunning without the selector passed
70 tests/seven subtests. The failed host invocation is not a game failure.

## 2026-11-14: universal-preview source work and readiness diagnosis

Beam and charged-beam previews expose separate full-intensity applications, not
cast totals. Periodic effects are inspected only when the native effect period
is positive. Chain links remain conditional on previous hits. DamagePenetration
uses native packet merging; unsupported raw effects invalidate the affected
merge segment rather than displaying a fragment as a complete native packet.
LifestealDamage remains excluded because FillDamage has healing/mana/RNG side
effects; StatExpressionBasedDamage remains excluded because evaluation is not
proven read-only. Passive summons are classified conditional, not zero damage.

Central CreateItemTooltip decoration now has an opt-out for comparison children;
CreateCompareItemTooltip decorates after assembly and checks total width including
native gaps. Per-pane item identity prevents duplicate append by outer callers.
Disabled/missing providers preserve native content. Native validation is pending.

Opt-in `HWP_DOCTOR_TRACE=1` established that readiness verification progresses:
HoH2 tree 76.3 seconds, all manifest trees about 129.3 seconds, class-unit checks
24.3 seconds, and other content checks complete by 158.9 seconds. These timings
are observations from one run, not performance guarantees. Completed bridge
result exit 2 reports only Steam not running. Preserved log/result:
`gamelab/results/20261114-131038-impacttips-doctor-traced/`. Earlier 180-second
timeouts were not green readiness results. A dedicated bounded 900-second doctor
deadline allows these checks to finish without disabling any safety gate.

Host validation: selected `scripts/test.py` run, 126 tests and seven subtests pass;
verb/config checks current. Bootstrap fake-compiler tests require an explicit
discoverable compiler selector on Linux; six selected compiler-model methods
and five subtests pass with mocked subprocesses. An initial wider host run had
ten bootstrap failures before that setup correction; no real compiler was run
by those tests. No native compilation, loaded inventory, visual acceptance or
deployment of universal changes is established.

## 2026-11-13: Sorcerer missing hit previews

Elemental Orb and Frost Nova use `PlayerSkillDirectional`, which inherits
PlayerSkill; the timeline cast was already correct. Frost Nova's timeline uses
the previously unhandled `Nova` action with `m_projectile`. Orb's periodic
Explode effect starts with a classless dict containing only float `enemy-dmg=1`;
the raw reader previously stopped at that native effect-list modifier.

Added Nova projectile traversal and acceptance of only that exact neutral raw
dict. It also establishes a damage merge boundary, matching native LoadEffect.
Extra keys, target/conditional/intensity modifiers and unknown packets remain
excluded. Orb shows one full-intensity explosion application, not lifetime DPS
or the sum of spewed projectiles. Frost Nova shows one projectile's damage, not
the sum of its twelve shards. Production inspection still does not attack,
spawn units, invoke combat hooks or roll RNG.

Native acceptance on build 25932569: Sorcerer `20261113-205021` checks town
HUD/inspector values 34 Orb / 61 Nova in the controlled fixture, Orb rank two 41,
counter/fetch preservation and synthetic neutral/extra-key safety. Both actual
HUD screenshots were inspected. Fireball `205208` and native UI `205414` pass.
All three results are final, clean teardown, no error/build drift. Source epoch
before/after: `9fcf712523c79fca5f136a5bafd867d638170d8b5bb7f192fb20d29e39e4527c`
(`mods+gamelab+tools-v2`, 2,250 files, HEAD `4cfbb3bf` plus uncommitted work).
Host focused validation: 135 passed; generated verb/config and override checks
passed. This is forced-state preview/UI evidence, not natural casts or all ranks.

Two retained pre-acceptance failures (`204117`, `204521`) stayed at the picker:
the lab Sorcerer was unavailable without its native unlock flag. The final
fixture sets and reads back `unlocked_class_sorcerer` only in lab saves. The
49-module smoke `205712` failed with no SDL_app window after a code-0 menu exit;
all modules loaded but the scenario checks did not run. No compiler error was
found; the generic GUI layout warning does not establish the cause. No broad
all-mod pass is claimed. See audit 003 for the retained limitations.

Installed the tested correction over the same local pack at 21:00. Receipt:
`saves-backup/local-mod-install/20261113-210031/receipt.json`; installed SHA-256
`681e8c02cb1aeb7f294b2c785899423cf0630295ddd09cc1f1f9d96abb6f24fd`,
11,776,857 bytes. Previous `4e6aebeb…` binary backed up. No profiles, saves,
settings or launch changes; game restart required. No post-install play test.

## 2026-11-13: Read-only calculated skill-hit preview

`mods/impacttips/scripts/HWP/ImpactTips/HitDamage.as` extracts supported damage
applications from live skill action/effect lists and bound projectile data.
Whitelisted Damage/PlayerDamage/StatBasedDamage FillDamage methods supply base
channels. Merged packets remain one damage application; unknown damage subclasses
are refused rather than called with a fake target. Projectile contact, explosion,
end/periodic effects and DoT ticks are distinct rows, not an assumed cast total.
The bounded reader restores the player's prior skill-fetch context before return.

Scaling mirrors the target-independent terms of `PlayerBase.DamageActor`: active
buff/global multipliers, AP for MainHand/OffHand or SP for Spell/Mod/Combo,
`m_modDamageMul`, then native rounding per element. It never calls DamageActor,
Apply, DoAction, Produce, RNG or combat hooks. Conditional/target bonuses, crits,
procs and extra hits are explicitly excluded; explosions show full-intensity
upper values. SkillText includes this before the town-only run-counter guard,
so the same number reaches the HUD popup, inspector and textual summary in town.

Native forced-state comparison against DamageActor with crits temporarily off
matched two AP/elemental-stat configurations. Live wizard Fireball reads its
80-base rank-one bind as 88 with current SP, then 90-base rank two as 99. Preview
checks preserve run counters and prior fetch-data handles. A timed lab-only
ScriptWidgetHost holds emulated pointer input long enough to inspect the real
HUD popup; it never changes real focus/input. This is not ordinary-cast evidence.

Pinned build 25932569; final source epoch
`93feaa261da2a28f3264755228433cacf0ba401329abb71dbe0c16356ae48fd3` unchanged
before/after four native passes: `impacttips-hit-damage 20261113-130157`,
`impacttips-inspector-smoke 20261113-130242`,
`impacttips-native-checks 20261113-130323`,
`impacttips-fullstack 20261113-130501` (49-module compile/load only). All outer
verdicts/finality/drift/teardown facts were checked and new popup/inspector shots
were read. Host focused suite: 126 passed; generated and override checks pass.
The unrestricted Linux suite still has 18 WinDLL collection failures. Prior
failed hover-test attempts, scope limits and delivery checks are in
[audit 002](qa/impacttips-audits/audit-002-2026-11-13.md). Deployed over the earlier local
install at 13:16 (installed SHA-256 `4e6aebeb…`, 11,776,633 bytes; previous
`bc372631…` backed up at `saves-backup/local-mod-install/20261113-131512/`);
no real save/config/profile/launch changes. A game restart is needed to load it.

## 2026-11-13: Item-impact native compile and scoped acceptance

Final rerun after validation documentation updates: native checks `122401` and
inspector smoke `122441` (2026-11-13) both PASS, all outer/finality/teardown facts
below rechecked and screenshots inspected. Before/after source fingerprint:
`9197c059a6445a2c81d2bb4c71697d6dc031929959783515ace1806ff0d19fc4`.
Final focused host suite: 116 passed; generated checks, override check and diff
whitespace check pass. Prior run IDs below retain their original source epoch.

Doctor setup/save admission is resolved. Native compilation found an invalid
`Visible()` call on generic Widget; use `m_visible` instead. The compiler failure
and accounted dirty teardown are retained, not erased. The subsequent compile
smoke passed. Two fresh final cases on build 25932569 passed with matching
before/after source epoch
`4b24d376bff9d5ca285b3a3046ef2b027a2b53ed039599b5696d85126990c2da`:
`impacttips-native-checks 20261113-122035` and
`impacttips-inspector-smoke 20261113-122117`.

Measured native font pagination conserves every UTF-8 source byte and fits the
tested page budgets. Oversized tooltip insertion preserves original native size;
short insertion succeeds. Every inspector control has exercised behavior (mode,
subject, page, Close), plus controller-mode right/forward from an explicit pointer
anchor and posted Escape. Plus action dispatch/opt-out also pass; this does not
prove physical controller-only navigation through the Plus menu. A seeded native
mission counter agrees with SkillText's exact qualified value, not a DPS oracle.

Outer verdicts PASS, no error/drift, clean teardown and final non-partial inner
results were checked; screenshots were read. No user save/config/install change
or deployment occurred. The lab-only helper is excluded from play packages.
See the [audit follow-up](qa/impacttips-audits/follow-up-001-2026-11-12.md) for the click
list, retained failed test attempts and broader acceptance that remains open.

## 2026-11-12: Wine save-path compatibility investigation (in progress)

The later native-test attempt identified `steam-run`'s `/home` bind mount as the
second reparse ancestor. A read-only Windows probe in the same private Proton
runtime reported `Z:\home\` with mount-point tag `0xa0000003`, but no registered
volume GUID (Windows error 4390). It must not be treated as an ordinary directory.
The ignored evidence is `gamelab/results/probe-volumes.json` (latest probe uses
the alternative mapping).

A private `H:` drive mapped to `/home` reports a registered volume GUID and exact
reverse `H:\` mount mapping. Its descendants are ordinary directories. The Linux
bridge now translates `/home` paths through that drive, creates the mapping only
inside its own prefix, and refuses conflicting mappings without overwriting them.
The save validator admits only fixed, GUID/reverse-mount-verified drive anchors;
directory reparses, symlinks, metadata redirects and independent-file hardlinks
retain their refusal paths. This is a compatibility change, not the earlier
diagnostic-only state described below. Doctor setup/native acceptance is pending.

The focused Linux bridge/save/impact tests passed: 98 tests. These are host tests,
not an AngelScript compile or in-game result.

## 2026-11-12: Approved item-impact audit fixes, native admission still blocked

The user approved findings 1-4 of audit 001. `HWPImpactInspector`, opened through
the local Plus-tab `impacttips.inspect` option or `hwp inspectimpact`, supplies
native focusable mode/subject/page/close controls. It reads the same skill/item
details as the tooltips. Text is measured against the body's native font alias,
paged at UTF-8 boundaries, retained for resize, and clipped to its measured body
viewport. Focus is initialized on an enabled control once, not reset by refresh.
Headers contribute their measured height to the page budget.

The optional library extension now measures a new block before inserting it,
including comparison width. An oversized extension tries the inspector hint;
otherwise it leaves the native tooltip unchanged. Oversized HUD tooltips follow
the same hint/suppress policy. Unsupported-only items show one coverage message.
This is source review and host-model evidence, not native visual acceptance.

The save-path diagnostic now reports the exact rejected ancestor and attempts
to describe its link target. The pinned Linux/Wine doctor again exited 2 and
identified **`Z:\ -> <no readable link target>`**, before any game launch. The
guard itself is unchanged: no drive-root whitelist, reparse exception, weakened
containment check, manually written confirmation or real-save changes. Missing
generated setup trees are secondary blockers. A safe volume-identity-aware Wine
compatibility solution remains necessary before native testing; merely ignoring
`Z:\` would not be an acceptable completion of finding 1.

The 85 focused host tests pass, including 29 impact-tooltip contracts, 18 save
metadata tests and 22 save transaction tests. The metadata regression confirms
that the newly named reparse ancestor is still refused. Generated verb/config
checks and override comparison pass. Native compilation, controller navigation,
long-content screenshots and gameplay/counter comparisons remain unrun. See the
[audit follow-up](qa/impacttips-audits/follow-up-001-2026-11-12.md); no release pass claimed.

## 2026-11-12: Item-impact tooltip implementation draft (no native pass)

Baseline `4cfbb3bf838661e36ecc94a35d031aa0d986a2fd`, repo pin 25932569/B176.
`mods/impacttips` reads direct unconditional item modifiers, attunement-selected
trinket modifiers, current skill timers, and the existing native skill counters
`statsRun.GetStatCurr(HashString("damage-dealt-" + skillId))`. It does not equip,
rebuild stats, write saves, or tally damage hooks. Native attribution is retained,
including its overkill/unattributed-affliction limitations. No general per-hit/DPS
prediction is claimed.

Source facts from the existing dump (all paths relative to `gamecode/sdk/hoh2`):
`scripts/Behaviors/Actors/Player/Player.as:191-208` updates the per-skill counter
after its outgoing damage callback; `scripts/GUI/MissionEndMenu.as:385-394` reads
that same key. `PlayerRecord.as:1727-1729` returns only a dynamic `ModifierList`
from `GetModifiers()`; stat conversion inspection must use `record.modifiers`,
the full `PlayerModifierCollection`. `scripts/GUI/ScalableBlocks.as:41-74`
accumulates height when initialized; the optional hwplib provider initializes
only its new block instead of reinitializing the native tooltip.

Validation so far: 31 focused host tests (15 new arithmetic/source contracts),
generated verb/config checks, and override comparison against the existing dump
pass. These do not execute AngelScript. A smoke scenario is staged but unrun.
The fresh worktree's pinned Linux/Wine doctor recognizes installed Build176 but
rejects save confirmation with `reparse/symlink save paths are not accepted` and
reports missing runtime-generated trees. No game was started, no gate bypassed,
and no native/UI/visual pass is claimed. The SDK link is for source inspection,
not a substitute for doctor admission. See [the design](design/item-impact-tooltips.md)
and [module acceptance checklist](../mods/impacttips/README.md).
Full native-Linux host suite stops at collection on 18 Windows-only `WinDLL`
imports. The temporary SDK source link was removed after override verification.
The [after-implementation audit](qa/impacttips-audits/audit-001-2026-11-12.md) is a review
hold, not visual approval; its numbered fixes have not been applied.

## 2026-11-12: who plays the HoH1 floors (issue #123)

- Cause: `Citadel.as` chains dark_halls_1 -> dark_halls_2 -> hwp_battlements_1 -> hwp_battlements_2
  -> dark_halls_boss. With `hoh1.content` off, `StandIns.as` gave both Battlements generated
  `theme_dark_halls` floors, so a run showed four Dark Halls floors before the Avatar. Now the
  fallback re-links all four to the boss, which is vanilla's Dark Halls 1 -> Avatar.
- The fingerprint: `tools/build.py` `hoh1_stamp` takes sha256[:12] over every non-`local_only`
  module's `local` files: the path, plus the bytes without line endings for non-images. Images
  count by path only, because two PNG encoders need not agree. It is written to hwplib's local
  `hoh1/` and never packed in a release build.
- `Resources::GetSValue` on a file that isn't packed returns null, which other code already
  relies on (campaign `UnitMap`, `itemdealer.sval`). `HWP::SV::Str` takes null, so a release
  build reads stamp "".
- The host waits for every peer's report before the lobby turns on, so each level starts on the
  stand-ins. A peer silent for 10 s (`SILENT_MS`) counts as lacking the import: an older
  HammerwatchPlus never answers. `hoh1.warned` (saved) holds the names already warned on join,
  so a player is named once, not on every floor.
- Forced state, solo, build 25932569, run 20261112-203222 (stopped before its end, no
  `run.json`): with a fake peer lacking the import, the lobby went off, the chain logged
  `dark_halls_1 -> dark_halls_boss`, the portal logged `hwp_forsaken_tower (HoH2 themes)` and
  warned, and a bought HoH1 pet was put away with a red line and came back once the peer
  matched. The real network path (`hoh1.report` from a second machine) is unproven.

## 2026-11-12: Deadeye Tailwind refresh (#77)

Source change: `TAILWIND_MS` is now 6000 (previously 4000). `AddTailwind`, shared by
Gathering Winds kills and Tailwind Catch, sets every tracked deadline to the new
expiry after each gain. At the five-stack cap the existing take/add pair is retained
to reset the native stack/HUD timer; the native fallback is now 6100 ms rather than
4100 ms. Stack cap, kill threshold and speed/Wind Ward scaling are unchanged.

Six seconds is the tuning choice for the issue's unspecified duration increase.
Offline contracts cover duration/fallback consistency, shared gain routing and the
unconditional refresh loop. `plan-specs` now checks staggered gains and cap gains
surviving the original expiry before expiring together; `qa-specs-deadeye` waits for
the longer expiry. These native regressions have not been run on this source:
`./gamelab.sh doctor` exited 2 because this worktree lacks Windows Python. No game
started, no build was re-pinned, and no gameplay or balance PASS is claimed.

Offline validation: 57 tests pass across `test_specs_tailwind`, `test_specs_support_rework`,
`test_catalog`, `test_builds` and `test_shared_modules`, using the main checkout's existing
Python environment against this worktree. Both generated-file checks and `git diff --check`
pass. The full `scripts/test.py` attempt stops at collection with 18 existing Linux
`ctypes.WinDLL` import errors; no unrelated platform code was changed.

## 2026-11-08: a cloned TextWidget shares its text (issue #79)

Source review only, not measured in game.

- `Widget.CloneInto` copies by value (`w = this`, `Widget.as:189`) and only replaces
  `m_parent`, `m_host` and `m_children`. Every other handle is shared with the original:
  `TextWidget.m_text` (the built `BitmapString`) and `Widget.m_tooltip` (`WidgetTooltip`).
  `TextWidget.SetText` calls `m_text.Cleanup()` before rebuilding (`TextWidget.as:130/159`), and
  `Cleanup()` does the same, so the first `SetText` on a clone wipes the original's text. The
  original only rebuilds when its own string changes (`TextWidget.as:118/147`), so it stays blank.
  Cloning a hidden template is harmless; cloning a live, shown widget is not. Null the clone's
  `m_text` (and `m_tooltip`) right after `Clone()`, and if it had already been shared, rebuild
  the original with `SetText(m_str, true, true)` (the `force` argument). `m_font` is shared too,
  which is fine. In `mods/`, `PetLevelTab.as` had the bug (pet line blanked the character level
  in the character tab) and `SubclassPick.CloneText` already detached; every other `Clone()`
  copies a hidden template.

## 2026-11-06: party frames, HUD drawing and ally data

Measured in GameLab on build 25932569 (`mod-partyframes` 20261106-195712, `mod-partyframes-data`
20261106-200035, branched from `4cfbb3bf`), solo and with forced setup. Marked lines are source
review.

- `SpriteBatch` colours are linear. An sRGB `(51,18,25)` passed straight to `FillRectangle` came
  out as `(123,76,89)`, which is 1/2.2 gamma. `ParseColorRGBA` decodes its hex, so hand-written
  `vec4`s need `pow(c, 2.2)`.
- `TextureLoader` refuses a texture that isn't a power of two, and the game then quits before
  the main menu with exit 1. That leaves a dirty teardown, cleared with `gamelab reset`.
- `ui_scale 1.2` set from the console takes effect at once and gives the 640x360 lab window
  1:1 UI pixels, so hw8 text is readable in shots. At the default 0.833 scale it isn't.
- `HUDTutorials` draws above `HUDCoop`, so a new character's panel covers the same corner in
  vanilla too. It has no cvar: `ui_hud_visible_tutorials` doesn't exist.
- Source review: a potion refill doesn't sync. `PlayerSyncPotion` is sent only from `DrinkPotion`
  (`Player.as:922`), `PlayerPotionCharged` carries no count (`PlayerHandler.as:715`), and
  `RefillPotion` and `WorldScript::PotionRefill` refill only the local `Player`. Other peers keep
  the old `potionChargesUsed` until that player's next drink.
- `GetPlayerRecord(peer)` lives in the `PlayerHandler` namespace, so a mod can't call it bare.
  `GetPlayerRecordByPeer` is global (`main.as:608`).
- A Bannerlord standard's pulses keep renewing the shield, so it doesn't run out while the
  standard is up. A check for zero has to hit it down.
- The sprite batch has no blend mode exposed to script, so the mockup's additive glow is
  approximated with alpha columns.
- **A shutdown crash, cause unknown, this branch suspect.** `mod-all` 20261106-200219 and
  `mod-settings-sweep` 20261106-211620 passed every check, saved, then exited with 0xC0000005,
  leaving a dirty teardown. Each passed on repeat (`mod-all` 7 of 7, sweep 212346). Retained runs:
  2 of 35 with `partyframes` loaded, 3 of 1,248 without. Both crashes were full-stack scenarios,
  which were rare before today, and 7 `mod-partyframes` runs, which fill the frames' text cache,
  were clean, so the rates are confounded. Intermittent shutdown crashes predate this branch
  (2026-10-19, 2026-10-30), but no dump was kept and the Windows event log has no entry, so the
  fault address can't be compared with `HWR2.exe+0x15D4B`. Open: repeat `mod-all` with and without
  `partyframes`.
- **The tutorial panel covers the party corner in vanilla.** `HUDTutorials` is `m_drawOnTop`, at (8, 8) and
  226 wide, and `HUDCoop` starts at (0, 5) with no code to move (source review). The panel hides whenever a
  window is open. `tweak/tutorials` has no `levelup` or `death` entry, so those `ShowTutorial` calls do nothing;
  only a level's `TutorialArea` raises one. Nothing gates them on co-op. The frames start below it
  (`TutorialBottom`), which moved them from 5 to 128 for `intro_attack` (`mod-partyframes-tutorial` 20261106-220546).
- WoW's frames draw a shield only in missing health; at 100% it's a glow at the bar's end (reference shot, not a game fact here).
  `DrawHealth` clamps to `w - fill` and returns -1 when nothing was drawn, so Thin leaves the % where it is.
- `hw8.fnt` is about 5 px a character. Thin's row has 96 px, which a 12-letter name, two tags and the % overflow, so Thin stacks its
  tags in a column left of the potion instead of sharing the row. Thick has the corners beside the % free.
- WoW's raid frame green, from `Gethe/wow-ui-source` (live) and `Gethe/wow-ui-textures` (live), read 2026-11-07. `CompactUnitFrame.xml`
  uses atlas `RaidFrame-Hp-Fill` over `raidframe-hp-bg-white`, tinted by `COMPACT_UNIT_FRAME_FRIENDLY_HEALTH_COLOR` and `_BG`. Those two
  are not defined in the published Lua, so their values are unknown. Used instead: the `CreateColor(0, 1, 0)` of
  `CompactUnitFrameOptions.lua`, the older `Raid-Bar-Hp-Fill` texture (grey, 128 at the edges and 180 mid-bar), giving (0, 128, 0)
  to (0, 180, 0), and the older `Raid-Bar-Hp-Bg` (about 21 grey). Assumed: the current atlas matches those older textures.
- **`ScrollbarWidget` scrolls short of its last rows.** `Widget::DoLayout` puts `m_spacing` between
  children and `ScrollbarWidget::DoLayout` leaves it out of `m_childrenHeight`, so the list stops
  rows - 2 pixels short (measured: 13 rows, 11 px, 20261106-211338). The Plus list now has no
  spacing and each row is a pixel taller: 0 px at 15 rows, 20261106-211446.
- **A fake ally can be a real record.** `PlayerRecord()`, `peer` set to an unused id, `local` false,
  `CreateCharacter`, then `g_gameMode.SpawnPlayer` gives a real husk that `MovePlayer` walks, and
  HUDCoop lists it (`gamelab-fakecoop`, 20261106-210331). No peer stands behind it.
- **Every Arcane Sorcerer has Living Mana.** `living_mana.sval` sets `starting-level` 1, and
  `GetSkillLevel` adds it, so a husk has the skill in `m_skills` with nothing picked. The frames'
  check reads that list, so an Arcane ally is always the blue pool (20261106-213408).
- **`mod-settings-off` and `mod-settings-sweep` had drifted on `main`.** Neither loaded `salvage`,
  `freeskills` or `partyexit`, so the sweep stopped before changing a setting and the off bot's
  inventory failed. Later blockers: `hwp link` now answers `[HWP:chatlinks]`, not `[HWP]`; the
  `linkkey` row wasn't in `KEY_CAPTURES`; `levelup` needs `e_cheats 1`, which the scenario never
  set. All fixed in the scenarios and bots, adding status-only contracts for the three modules.
  Sweep 20261106-202656 then passed.
- **`mod-settings-off` failed on its own test code, not on the mods.** It passes twice on the same
  seed (20261106-232113, 20261106-232722). `off_affixes`: the Back slot has no base item below
  level 10, so 24 rolls at level 1 can only make 21; it now rolls at level 10. `off_droptrade`: a
  drop lands a random few pixels from the point asked for, so a fixed walk could miss it; the NPC
  now goes where the item landed (6 of 6 fresh boots). `off_petrooms*` had three causes: the shop
  calls `pet_dog` "Dungeoneer's Mutt", a pet is a local unit with a negative id, and spikes block
  the pathfinder, so the walk could never end on them. It now stops 32 px short with
  `petwait.radius` 180, and steps back 15 px. The gap to the parked pet changes with the floor
  (129 to 184 px against a 130 px floor), so the floor seed is pinned.

## 2026-11-06: E picks the hovered sphere in the Magic Shop picker (issue #64, source only)

Source review and a code change on `origin/main` 4cfbb3bf; no game run, no GameLab run.
- **The trap** (vanilla, every machine): in `SelectSkillSphereSelector`
  (`Missions/MissionSkillSphere.as`) E is both gameplay Use and MenuAdditional.
  `AWindowObject.Update` runs `IWidgetHoster::Update` first, so `ScrollbarWidget.Update`
  (`ScrollbarWidget.as:369-386`) sends ClickDown to the hovered (mouse) or focused (pad)
  sphere on `GetInput().Use.Pressed || GetMenuInput().Forward.Pressed`; then
  `WindowObject.as:155` calls the window's `m_menuAdditionalOnPressed` (`Apply`, bound at
  `MissionSkillSphere.as:268`), which closes the window. A `ButtonWidget` fires its func
  (`select`, `skills_picker.gui` template) only on ClickUp (`ButtonWidget.as:266-272`), so
  the press never picks and E applies the old pick.
- **Fix** (architect override of `MissionSkillSphere.as`, `.orig` kept): MenuAdditional
  calls `ApplyFromKey`. When the same frame is also a Use/Forward press, and the scroll area
  is active (`m_hovering`, visible, button inputs on), it takes the target exactly as
  `ScrollbarWidget.Update` does (`m_scroll.m_input.m_hovering` with the mouse, else
  `GetCurrentInteractable()`), checks it is one of the picker's sphere buttons, sends
  `select` unless it is already the pick, then `Apply()`. Otherwise it is vanilla `Apply()`.
  The hint bar's Apply entry still calls `Apply` directly.
- **Unverified:** whether a gamepad binds Use and MenuAdditional to the same button (if not,
  the gamepad path is unchanged); the change itself in game (host and client).

## 2026-11-08: experience gains and the NG+ level cap (issue #73, `catchup`)

Source review of the decompiled scripts (`gamecode/sdk/hoh2/scripts`, build 25932569), for
the NG+ catch-up experience bonus. Not measured in game yet.

- **The level cap** is `PlayerRecord.GetLevelCap()` = `int(Tweak::LevelCap + ngp *
  Tweak::LevelCapNGPAdd + 0.5f)`, with `LevelCap` 20 and `LevelCapNGPAdd` 5 (`Data/Player.as`
  72-73), where `ngp` is the *character's* unlocked NG+ (`PlayerRecord.ngp`, saved per
  character, raised by an NG+ mission reward when `g_ngp >= ngp`). So the caps are 20, 25,
  30, 35 for NG+0-3. `GiveExperience` stops levelling at that cap (the commented-out line
  above it once capped by `min(ngp, g_ngp)`).
- **The run's NG+** is the global `g_ngp` (a `pfloat`, `HWR2GameMode.as`): chosen on the
  run-start screen (`MissionLoadoutMenu`, at most the host's `ngp`), saved in the level save
  (`HWR2GameMode` pushes `"ngp"`) and loaded by `LoadDifficulty` on every machine. The game
  rounds it with `int(g_ngp + 0.5f)` everywhere (tab overlay, lobby data, `SetNGPDefines`).
  `g_diffLevel` adds `g_ngp * LevelCapNGPAdd` to a mission's difficulty level.
- **Kill experience:** `Player.KilledActor` on the killer's machine takes
  `killed.GetExperienceReward(killer level)`, sends `PlayerShareExperience(true, xp)` to all
  and calls `NetShareExperience` itself; every other machine's `PlayerHandler.
  PlayerShareExperience` calls `NetShareExperience` on its own local player. That multiplies
  by the record's `ExpMul` modifiers and calls `GiveExperience(xpr)`. So every machine books
  its own player's experience, and a local buff on the local player affects only that player.
- **`PlayerRecord.GiveExperience(amount, skipGainMod)`** (2286): unless `skipGainMod`, it
  multiplies by the actor's `m_buffs.ExperienceMul()`, `currStats.ExperienceMul`,
  `Tweak::ExperienceScale`, `g_mpExpScale` and `GetLevelDifferenceExperienceMul(level,
  g_diffLevel)`, then `roll_round`s. `ActorBuffList.ExperienceMul()` is the product of each
  buff's `ActorBuffDef.m_mulExperience` (sval `experience-mul`, a vec2 lerped by intensity),
  the field the vanilla shrine experience blessing sets to 2 (`tweak/buffs/shrine_buffs.sval`).
- **Callers:** kill shares (above), mission rewards (`MissionManager.NetSetMissionState` on
  Succeeded, local players only, before the host's `ChangeLevel` to town, so still in the run),
  the `GiveExperience` effect and world script, and cheats all apply the buff multiplier.
  `QuantityTriggerEffect` (an experience-on-quantity effect) and the level-overflow loop pass
  `skipGainMod = true` and are not multiplied.

## 2026-11-06: player move speed and hit detection (issue #99, `outofcombat`)

Source review of the decompiled scripts (`gamecode/sdk/hoh2/scripts`), for the out of
combat speed boost. Not measured in game yet.

- **Move speed** (`Player.as`, the `Moving` block of `Update`, local player only): 1 x
  `currStats.MoveSpeed` (gear and stats) x `m_buffs.MoveSpeedMul(slowScale * comboSlowScale)`
  x `CVars::ChtSpeed` x each skill's `GetMoveSpeedMul()` x a tileset's `walk-speed`, then
  times `Tweak::PlayerSpeedBase` (3.6) and clamped to `[PlayerSpeedMin, PlayerSpeedMax]` =
  `[1, 8]` (`Data/Player.as`). So no player moves faster than 2.22 times the base, whatever
  the buffs. In combo the result is then x1.2 (after the clamp).
- `ActorBuffList.MoveSpeedMul(slowScale)` multiplies `lerp(1, buff speed-mul, slowScale)` per
  buff: the slow-resistance scale (`Modifiers::BuffScaling` `SlowScale`) shrinks speed
  *boosts* too, and so does combo (`comboSlowScale` 0.5).
- `speed-mul` is `ActorBuffDef.m_mulSpeed`, a vec2 lerped by the buff's intensity; the def is
  cached per path in `g_actorBuffDefs`, so a module that owns a buff path can set the field
  at runtime (as `legacy` sets `m_description`).
- **Hits:** `CompositeActorBehavior.Damage` calls `DamagedActor` on the attacker only when
  `!dmg.DoT` and the attacker is an `IPlayerActorDamager`; `Player.DamagedActor` calls the
  `PlayerDamagedActor` hook only when `di.Damage > 0`. Summons and trip mines pass their hits
  to the owner's `DamagedActor` (`PlayerOwnedActor.as`, `TripMine.as`), so the hook sees them.
  `Breakable` is an `IDamageTaker`, not an `Actor`: no hook for pots and crates.

## 2026-11-06: Run-start setup in co-op (source review only, issues #64, #65, #96)

Read from the decompiled scripts on build 25932569. No game boot, GameLab run or co-op
session backs any of this.

- **A client's E on the run's door is dropped.** The town's north exit
  (`prefabs/town/segments/north_exit/north_exit_*.pfb`) is a UseTrigger linked to the
  StartMission world script (`ID dark_citadel`). A client's use goes to the host as
  `UseUnitSecure` (Player.as:1356, PlayerHandler.as:518). The host then runs
  `UseTrigger.Use`, which executes only on the server, and then `StartMission.ServerExecute`
  with the client's `PlayerHusk` as Instigator. StartMission returns when
  `cast<Player>` is null (StartMission.as:28), so nothing happens and no message is sent.
  Only the host's own use opens the setup.
- **The mission board is dev-only.** `doodads/generic/mission_board.unit` is NON_FINAL.
  The final game's way into a run is the door (or the campaign portal,
  MissionShopContent), so "pick a mission on the board" cannot be a player's way back in.
- **Loadout status messages need an open window.** `SetMissionLoadoutStatus`
  (GameModeHandler.as:91) is applied only to open `MissionLoadoutMenu` windows. A machine
  without the window keeps stale `loadout_status` userdata for the others.
  `CheckToStart` skips peers whose status is None.
- **Vanilla's loadout row memory loads too early.** The rows (MissionLoadout::Instances,
  singletons from `tweak/town/loadouts.sval`) are saved in the record's
  `architect-loadout` dict (PlayerRecord.as:818-823). They are loaded at record load
  (1276-1281), before any BuildGUI sets the rows' `m_player` and with no actor, so
  `IsValidMissionBuff` runs without the player. The singletons also keep one character's
  picks for the next. `SelectSkillSphereLoadout.Load` keeps the old `m_selected` hash
  when the saved string is empty, while `OnPlay` uses the string.
- **The Magic Shop row has no host gate.** SelectSkillSphereLoadout and its picker have no
  `Network::IsServer` check. `SkillTempUp` sends `PlayerSyncSkillTempLevel`, so each
  player's own sphere is applied on its own machine at Started. Vanilla's only host-only
  row is the Architect (`rect.m_enabled = Network::IsServer()`). In the setup, E is
  MenuAdditional, which is Ready on a client and Start on the host. A row opens with
  MenuForward (mouse or Return). In the picker, a click selects and E applies. The row is
  hidden (BuildGUI returns false) when the character has no sphere it may pick. That
  needs a learned skill with modifier skills of at most Common quality, or Uncommon once
  the magic shop has variation 2 or more.

## 2026-11-05: Rework focused solo validation PASS

`qa-specs-support-rework 20261105-200813` PASS on pinned build 25932569 / B176,
111.8 seconds, all 16 declared behavior assertions true. Inspected outer run.json
verdict/assertions/error/teardown/build drift, inner partial flag and completed bot
result: clean teardown, no errors/failed assertions/drift, partial=false. Two actual
gameplay trials total: the first observer/oracle FAIL retained below, then this PASS;
two intervening launch attempts were refused for host runtime ownership before boot.
The owners had exited when inspected; no other owner's process was reset or killed.

Before/after source hash is unchanged:
`58068f723d811e665fcfe549d964322e3c8c16239685bcfae5a9f75704b209c1`
(`mods+gamelab+tools-v2`, 2,178 files, HEAD `9ef620b0` plus the new bot/scenario).
Portable summary: [`qa/specs-support-rework.json`](qa/specs-support-rework.json).
Observed thrown lifetime 18,680 ms; 222 HP at Essence gain yielded the expected
22.2 shield cap. Shield absorption, Crusade shield duration, pulse renewal,
Soul Stride effect/reversion, Soul Guard cap/spend persistence/expiry, and manual
Pyrebrand proliferation/investment/bonus/expiry passed their declared checks.

Scope is controlled solo, with forced character/rank/orb/Essence setup and controlled
damage/casts. Shared Killing Spree is only checked as active on the source Warrior;
remote inheritance, ally kill maintenance, multiple Bannerlords, Martyr ally values,
and actual thrown-origin coverage still need co-op evidence. Weakness application
and death-triggered proliferation are source-reviewed but not exercised by this new
scenario. Pyrebrand amount/transfer checks use script telemetry rather than an
independent native target-HP oracle. No ordinary-run balance claim is made.

## 2026-11-05: Rebased rework native load checkpoint

Linux GameLab doctor is green on build 25932569 / B176. Exported 326/326 datatables
(`20261105-195835-export-datatables-lab`); smoke `20261105-200123-null-payload-lab`
and full-mod compilation/load `20261105-200212-mod-all-lab` PASS. Inspected the
full-mod outer verdict, assertions, error, build drift, teardown and inner partial
flag: no failed assertion/error/drift, clean teardown, partial=false. End screenshots
for smoke and mod-all were inspected (town). These establish setup/load, not combat.

Source: HEAD `9ef620b0`, raw `mods+gamelab+tools-v2` fingerprint before mod-all
`5ec43c8584d975009fb644b6fa1b8df66abc9f7f3775e9cbd3aa0086c03978ca`
(2,176 files). The focused solo rework bot/scenario were promoted only after that
run ended; gameplay run fingerprint is
`18431efa66fbc8e61f9e325a025845ef3676be2682af731718c81f3a78509084`
(2,178 files). Focused gameplay outcome pending at this checkpoint; remote-party
behavior remains untested.

Focused solo trial 1 (`20261105-200339-qa-specs-support-rework-lab`) FAIL,
with clean teardown, no script errors/error/build drift, and 14/16 expected
behavior assertions passing. Preserved its raw artifacts. The two failed checks
were observer/oracle assumptions, not demonstrated gameplay defects:

- The immediate status sample still said carried; the same captured log then
  showed `standard: thrown, 19076 ms left`. `castat` acknowledges activation before
  the 150 ms action. The corrected observer waits up to 2 seconds for fresh thrown
  status and still requires over 10 seconds left from the 20-second Standard.
- First Soul Guard increment was 4.36 from 218 HP; native Essence increased HP to
  222 before the next gain. The observed cap was 22.2 (10% of that new gain's HP
  snapshot), not 21.8 (five times the first increment). The corrected oracle samples
  max HP immediately before the next gain and requires its 10% cap.

Observed in trial 1: 412 HP produced a 20.6 Standard shield; a controlled 20-damage
hit went from 20 HP lost without it to 0 with it; the shield had 5,934 ms left under
rank-5 Crusade. Soul Stride changed native movement multiplier 1.0 -> 1.2 and expired
back to 1.0. Pyrebrand carried 760 stored damage onto two targets (1,520 aggregate),
retained charge, applied the manual 1.25x claw formula, and naturally ended with
zero brands. These are forced solo measurements, not remote-ally or ordinary-play
proof; brand damage formula checks use script telemetry, not an independent HP oracle.
Only the test observer/oracle changed for trial 2; gameplay scripts were unchanged.
Trial 2 source fingerprint:
`58068f723d811e665fcfe549d964322e3c8c16239685bcfae5a9f75704b209c1`
(2,178 files, same HEAD). Trial 2 outcome pending.

Retained setup failures: first shell timeout left the worktree's export-datatables
lock (PID 520, started 19:50:04, interrupted run `20261105-195005-export-datatables-lab`).
Inspected its partial artifacts and dead owner; reset killed nothing. A later retry
was refused while PID 38267 owned another worktree's lab runtime; it was not killed.
Retried after that process ended. No isolation guard or gameplay assertion was bypassed.

## 2026-11-05: Branding/Bannerlord Linux rebase checkpoint

Rebased `feat/branding-bannerlord-rework` onto Linux GameLab adoption
`196cf170` (`origin/feat/linux-gamelab`). The replayed gameplay implementation is
`b5d3bddc`: baseline Pyrebrand proliferation with carried investment and native
Weakness, Soul Guard/Soul Stride, dual-origin thrown Standard shields based on the
Bannerlord's own maximum Health, improved shared Killing Spree and duration scaling.
Preserved both branches' RE notes when resolving the documentation-only conflict.

Local checks: 6 rework source/data contract tests and 24 Linux host unit tests pass.
The fresh worktree's pinned Windows Python/dependencies were installed through
`./gamelab.sh setup`. Doctor found build 25932569 and the installed games, but
reported missing ignored SDK/runtime/content prerequisites. The first
`doctor --fix` was interrupted by the outer shell's 120-second timeout before a
scenario run.json appeared; no game processes remained in the process inspection.
Setup was resumed with no outer shell timeout. Its outcome is pending at this
checkpoint. Gameplay test drafts remain under ignored `gamelab/results/`, not in
the active test sources. No native compilation, gameplay, or co-op pass is claimed.

## Town dummy DPS CI metadata fix (2026-11-12)

PR #119 run `43231315246` failed six Workshop tests: the new module lacked a
`TERSE` description and the cover's QoL helper count remained 20 instead of 21.
Added the player-facing DPS description and updated the count without weakening
tests. All 28 focused Workshop/config/package/build tests now pass locally, as do
Workshop text/ledger and generated settings checks. The failed Windows CI run
recorded 1,250 passed and 57 skipped; a fresh remote full-suite result is required
for this fix. Gameplay and native-test limitations are unchanged.

## Town dummy DPS main merge (2026-11-12)

Merged `origin/main` at `3dc29e56` into the feature branch. Resolved six additive
conflicts by retaining both branches' package descriptions/module lists, all-mod
scenario coverage and dated status entries. Regenerated settings from the merged
metadata so the local dummy meter and host-controlled out-of-combat options both
remain available. Updated the DPS package scenario's generator path.

Post-resolution checks: 21 focused config/package/build tests, generated settings,
verb catalog, override checks and whitespace checks pass. Package-scenario freshness
now flags only three unrelated upstream party-frame variants; the DPS variant is
current. No fresh native test was attempted, and previous setup blockers remain.

## Town dummy DPS continuation (2026-11-12)

Resumed the existing feature worktree at main `4cfbb3bf`. Conflict markers were
already removed from the working files, but six index entries remained unmerged.
Reviewed the feature-only diffs against HEAD and marked those entries resolved,
preserving upstream salvage/freeskills packaging and the saved stash. The recovered
implementation and two scenarios remain uncommitted; no gameplay code was changed
in this continuation.

Current offline checks: 21 focused config/package/build tests passed;
`./build.sh --check`, verb catalog and generated settings checks passed.
`./build.sh qol` built `dist/HWP-qol.bin` (314 files); archive listing confirms the
DummyDPS script and both language files are included. This is packaging evidence,
not AngelScript compilation or a live-game result. The full
`scripts/test.py` attempt with system Python lacked pytest; with the project venv
it stopped during collection on 18 Windows-only `ctypes.WinDLL` imports on Linux.
Neither attempt is a full-suite pass. Do not widen this feature into a harness port.

GameLab doctor initially exceeded the shell's 120-second timeout; its private
runtime cleaned up and no Wine/game processes remained in the subsequent process
snapshot. A second report-only attempt used a longer deadline. Its report identifies
Steam not running and an invalid existing save confirmation: reparse/symlink save
paths are not accepted. No reset, backup confirmation override, save restoration,
game launch or deployment was performed. Current-source native validation remains
blocked. Prior November 5 results below retain their original source pin.

After-mode UI source review is recorded in `anti-slop/audit-001-2026-11-12.md`.
Natural attacks with hit numbers, DoTs/summons, GUI scaling, transitions and actual
two-player agreement remain unverified on the integrated source.

The second doctor completed with exit 2. It also reports a stale capture-shim
stamp, stale pet dye and Forgemaster generated units, and a smoke stamp requiring
renewal. These are setup blockers, not feature failures; no fixes were forced.
For the requested commit illustration, retained the original active screenshot
from `mod-dummydps 20261105-201116` as `docs/images/dummy-dps.png` and linked it
with its historical controlled-state provenance in the module README. The frame
was inspected: the two targets display 200000 and 0 DPS respectively. The source
run has outer PASS, no error/build drift and clean teardown; this does not extend
its evidence to today's integrated source.

## Town dummy DPS (2026-11-05, feature worktree)

New `dummydps` module in Quality of Life and All. It samples actual HP loss per
frame on nearby `target_dummy` actors, town only, and renders a cached, UI-scaled
`DPS (5s)` label. Formula: sum of health lost in the last 5 gameplay seconds / 5;
five seconds to fill, five damage-free seconds to zero. Each dummy is independent.
Local toggle clears tracking immediately; no overrides, damage hooks, stat writes,
save changes or custom networking. The observed HP loss includes all sources and
peers, not a per-player attribution. Floating-point HP, simultaneous healing,
discovery latency and dead/destructed targets limit this live-target meter.

Expected-source anchors: `mods/dummydps/scripts/HWP/DummyDPS/DummyDPS.as`
(`Window`, `GuardedUpdateFrame`, `GuardedRenderFrame`) and `mod-dummydps.json`.
On pinned Steam build **25932569**, at HEAD `196cf170095e331ee74ddaaef365cb8c53fc0086`
plus feature changes, controlled tests passed:

- `mod-all 20261105-201016`: all loose modules compile/load, no mod script errors.
- `mod-dummydps 20261105-201116`: window self-test (boundary expiry, aggregation,
  healing exclusion, independent windows, unsigned wrap), spawned normal + armored
  dummies, forced 1,000,000 HP loss -> 200,000 DPS, other target zero, six seconds
  idle -> zero, disable clears, re-enable starts zero. Active/disabled screenshots
  inspected: separate overhead labels and no labels when disabled.
- `pf-mod-dummydps 20261105-201302`: same checks through the built QoL package.

All three outer verdicts PASS, no error/build drift, clean teardown, and final
inner results non-partial. Feature runs share before/after `mods+gamelab+tools-v2`
fingerprint `6d1eea439c2308ab4270aac24c3ff80fac6ae1e6475affa1b6cac734325cca76`
(2,184 files). Later documentation edits and removal of unrelated generator churn
change the aggregate fingerprint; retain this pin with these historical trials.
18 focused portable tests passed; `./build.sh --check` passed.

Fresh-worktree setup initially exceeded the shell's 120 s deadline during
`export-datatables 20261105-195448` (partial inner, no outer verdict). Doctor then
refused its stale lock. After accounting for that run, GameLab reset found no
remaining owned game process; the next doctor briefly refused a different
worktree's active runtime (not reset/killed). Once free, export
`20261105-200616` and doctor smoke `null-payload 20261105-200924` passed.
No user config, install resources or saves changed in completed tests.

Unfinished/manual: natural combat/DoTs/summons, actual built-town placements,
alternate GUI scales and two-player agreement. Controlled HP changes prove the
observer and UI, not those gameplay paths. No deployment to the player's install.

## Current Linux PR integration checkpoint (2026-11-05)

Rebased the Linux host onto main `e7d060f111adf3b043c8df96526b1d27b8a86e4b`.
Kept upstream's suite/--wait controls, typed/modifier/shim input, compiler cache
discovery, mandatory base-generated package content, and `Header.saved_ms` format.
The Linux host now checks for existing HoH2 processes across Wine prefixes before
boots, preserving main's real-play runtime exclusion beyond Windows tasklist.
Partial datatable export indexes no longer suppress a full SDK export.

Initial integration validation: portable pytest selection 235 passed, 2 skipped,
345 subtests passed. Seven Windows-dependent test modules require the private
Windows runtime and are excluded from that portable count. Unrestricted pytest
collection traversed ignored assets and timed out; explicit source directories
are required. Doctor regenerated the newer shim/class units/HoH1 art/pet dyes/
Forgemaster units and passed smoke `null-payload 20261105-192126` on build 25932569.
Final merged-source validation at `a6a4bad16406237a9eea70dde405265e0c6aac20`:

- 36 focused host/export/runtime regressions pass; portable pytest 235 passed,
  2 skipped, 345 subtests; the 7 Windows-dependent modules pass all 46 tests in
  the private pinned Proton runtime. The initial offline Windows run lacked the
  host provenance variable and failed 1 test; providing the same host facts as
  the normal bridge yielded 46/46. Native Windows hardware was not tested.
- Native `./build.sh` builds all 12 packages plus the All archive (1,355 entries).
  `./build.sh --check`, verb reference and whitespace checks pass.
- `null-payload 20261105-192739` PASS (18.5 s), including new `--wait` forwarding.
- `mod-all 20261105-192812` FAIL: stale gitignored HoH1 mission import had 18
  floors, current main expects 23. All outer isolation checks and teardown passed.
  Regenerated only the marked campaign import with current `import_hoh1.py campaign`
  (no --force); output is 23 floors. No authored gameplay or assertion changed.
- `mod-all 20261105-192932` PASS (35 s): exact 46 content modules + 3 harness
  modules, no duplicates/script errors, clean exit and unchanged saves/config/res.

Both final passing outer run.json files were inspected: no error, failed assertion,
partial result or build drift, clean teardown, job/desktop/focus containment intact.
Town/end captures were inspected. Pinned build 25932569 / B176. Before/after raw
`mods+gamelab+tools-v2` fingerprint was unchanged (2,175 files):
`e1271e0526529739372fe87d8b4ae139b89d31416f640cfffe71ccf6419ae642`.
Ignored generated imports are outside that hash; the regeneration is recorded
separately above. The optional upstream `run_summary` module is absent; its warning
does not replace the inspected outer verdicts. October and pre-rebase November
results remain historical only. These are load/isolation checks, not gameplay proof.
No player save restore or install launch was performed. Broader gameplay QA is
still paused/incomplete. GitHub CLI authentication is needed to publish the PR.

## 2026-11-05: Branding/Bannerlord source implementation (no runtime evidence)

Implemented the agreed rework and recorded initial tuning in
[`design/branding-bannerlord-rework.md`](design/branding-bannerlord-rework.md).
Six source/data contract tests pass (`python -m unittest discover -s tests -p
test_specs_support_rework.py`). These do not establish compilation or gameplay.
`python -m gamelab doctor` failed before preflight on Linux: importing `winproc.py`
calls unavailable `ctypes.WinDLL`. No game runs or engine measurements were performed.
Read-only engine source from the original checkout informed modifier/stack APIs:
PlayerBase.AddStacks emits StackGained even at cap; ApplyBuff scales duration on
the recipient; Killing Spree uses native damage multipliers, native CriticalHit
chance combination, and Killer Physique endpoint interpolation (not a flat additive
crit/regen grant). Shared effects use those conventions with one native stack pool.
Existing perk IDs are retained for purchased-rank compatibility; Soul Stride adds
a third rank. Standard shields use the source Bannerlord's maximum Health on each
pulse; Soul Guard retains the Warlock's own maximum Health basis.
Native compilation, timer/HUD sync, multiplayer source arbitration,
shield absorption ordering, collision behavior of the directional throw, and gameplay
balance remain unverified. Historical QA evidence below does not validate this source.

Current session status (2026-11-01): all214authored worktree files were saved in
checkpoint293e5f73, then upstream e7d060f1 was merged while preserving both dated
note histories and the upstream party-exit/Forgemaster/Pelor changes. The merged
host suite passed1244tests/three unavailable-symlink skips/1269subtests. Publication
preserves the paused r4847/E018 ledger and prior execution pins; it neither renews
native admission nor declares broader QA completion. Historical catalog/scenario
pins can refuse changed inputs and require fresh review. See the
[publication record](qa/swarm/pr_publication.json). Historical findings below
remain separate from this current checkpoint.

Dated findings log. Each entry says how it was measured; "assumed" marks anything not yet
measured. Newest entries at the bottom of each date.

NOTE: PATHS/ENV SPECIFIC NOTES ONLY APPLY TO A SINGLE DEVELOPERS SETUP, OTHER DEVS MAY HAVE
DIFFERENT SETUPS OR INSTALL LOCATIONS.

## 2026-10-17: recon (P1)

**Install.** `C:\Program Files (x86)\Steam\steamapps\common\Heroes of Hammerwatch 2`
(found through the Steam registry key and `libraryfolders.vdf`; `tools/gamepaths.py`).

**Ids and version.** Steam app id `619820`. Build id `25509441`
(`steamapps/appmanifest_619820.acf::buildid`). The game logs
`Build 170: ARCH_64 USING_STEAM RELEASE FINAL` as its second line (`HWR2.exe.log`), and the
window title is `Heroes of Hammerwatch II - B170`. `HWR2.exe` sha256 `6ddd9e7d8fe3â€¦`,
PE timestamp 1790265044. Pinned in `gamelab/build_id.json`; `tools/pin_build.py --show`
compares live to pin, and every GameLab launch refuses with exit 3 on mismatch.

**Engine.** Crackshell's own C++ engine: `HWR2.exe`, `PACKAGER.exe`, `EDITOR.exe`,
`HWR2Toolkit.exe`, all game content in `res/assets.bin`, AngelScript game scripts inside the
archive (extracted to `gamecode/sdk/hoh2/scripts/`). Libraries by file version: SDL2
2.30.7, FMOD / FMOD Studio 2.2.11 (build 130436), steam_api64 1.0.0.1, ozz-animation,
libde265, TinyTIFF. Renderer from the log: `Starting BGFX renderer OpenGL 3.2`.

**Anti-cheat.** None. No `EasyAntiCheat/`, `BattlEye/` or other anti-cheat directory or
launcher wrapper in the install; the only third-party runtime is `steam_api64.dll`.
Consequence: in-process DLL injection is usable (GameLab injects
`tools/bin/hwr2_capture.dll`, below), and scripted mods are the game's own supported path.

**Logs.** `<exe dir>/HWR2.exe.log`, rotated into `<exe dir>/logs/HWR2.exe_<date>_<time>.log`
at the next start. Crash dumps: `<exe dir>/HWR2_<build>_crash_<date>_T<time>__<n>.mdmp`.
Script `print()` goes to the same log.

## 2026-10-17: isolation (P6 item 9)

All measured with copies of the game run from a scratch directory, the user's saves backed
up first (`tools/saves.py backup`) and compared after every run.

- **The exe's directory is the user-data root.** HWR2.exe reads `HWR2.exe.cfg`, writes
  `HWR2.exe.log`, and keeps local saves in `saves/` next to the exe it was started from,
  not the working directory and not the install. A copy of `HWR2.exe` and its DLLs in
  another directory, with the install's `res/` linked in, runs as a fully separate
  install. The log line `Launch options: 1: <exe path>` names the exe that ran.
  First probe, launched from the install exe with a different cwd: it read the install's
  cfg and overwrote the install's `HWR2.exe.log` (no save writes, checked by mtime).
- **Launching the exe directly does not relaunch through Steam.** The game stays a direct
  child of the launcher (Steam already running), so the hidden desktop and job object reach it.
- **`g_save_slot_cloud 0`** keeps saves off Steam Remote Storage. The real cloud saves are
  `Steam\userdata\<account>\619820\remote\saves\`.
- **Save backups leak to the user's profile.** On each save the game also writes
  `%LOCALAPPDATA%\HeroesofHammerwatch2\save_backups\slot_<n>_<date>.hps` (throttled: not on
  every save). It resolves the folder with `shell32!SHGetKnownFolderPath`
  (FOLDERID_LocalAppData), not the `LOCALAPPDATA` environment variable: the exe imports
  `SHGetKnownFolderPath` and contains no `LOCALAPPDATA` string, and a run with
  `LOCALAPPDATA` overridden still wrote to the real folder. One probe file leaked there:
  `slot_7_2026_10_17_T05_58_31.hps` (a lab profile, never the user's data; the user
  decides whether to delete it). Fix: `hwr2_capture.dll` replaces the exe's
  `SHGetKnownFolderPath` import and answers FOLDERID_LocalAppData with
  `GAMELAB_LOCALAPPDATA`. The exe starts suspended, the DLL is injected through
  `CreateRemoteThread(LoadLibraryW)`, and then the process resumes (`NtResumeProcess`).
  Verified: the backup then landed in `<game dir>/appdata/HeroesofHammerwatch2/save_backups/`
  and the real folder was unchanged.
- **`res/controls.cfg` is written into `res/`.** The exe has `res/controls.cfg` and
  `res/controls_default.cfg` strings and a "Saved controls config" message; the log shows
  `Loading control bindings from 'res/controls_default.cfg'`. The install has no
  `controls.cfg`, so nothing has been written there yet. Because a junctioned `res/`
  would carry that write into the install, the GameLab `res/` is a real directory:
  `assets.bin` is hard-linked (`os.path.samefile`), small files are sha256-verified
  copies, and subdirectories are junctions. Every run asserts the install's `res/` is
  unchanged.
- **Workshop subscriptions are still listed** in GameLab runs (`Workshop: Subscribed
  items: 1`, `Resource mod: drop_me.bin`). They are listed but never enabled: mods are
  enabled per save, and the GameLab profile enables exactly the GameLab set (asserted by
  the `mods` probe every run).

## 2026-10-17: windows, input, capture (P3 topology, P6 items 2 and 8)

- **Window topology.** One visible top-level `SDL_app` window titled
  `Heroes of Hammerwatch II - B170`, plus `__wglDummyWindowFodder` and IME windows.
  `v_fullscreen false` opens it windowed at the configured size.
- **`v_resolution` is `WxH`** (`GUI/Options/ResolutionsWindow.as`). `v_resolution 800 450`
  crashed the game with 0xC0000005; `640x360` works (GameLab lab profile).
- **Focus-free input works.** `PostMessage` of `WM_KEYDOWN`/`WM_KEYUP` to the `SDL_app`
  window on a hidden desktop:
  - **Enter** at the main menu starts Singleplayer/Continue;
  - **VK 0xC0** opens the console, `WM_CHAR` types into it, and Enter runs the line (the log echoes `> <line>`);
  - **F** (the default `Use` binding, `res/controls_default.cfg`) opens a chest.

  All of it also works with the window minimized (`ShowWindow(SW_SHOWMINNOACTIVE)`):
  scenario `open-chest-minimized` passed. The real foreground window was sampled every
  50 ms through every run and never changed.
- **PrintWindow returns a blank image** for the OpenGL window on a hidden desktop (no
  compositor). Frame capture is in-process instead: `hwr2_capture.dll` replaces the exe's
  `gdi32!SwapBuffers` import, and on a request file reads `GL_BACK` with `glReadPixels`
  just before the swap (`tools/capture_shim/hwr2_capture.c`). It produced correct 640x360
  and 1024x768 frames.
- ~~Mods do not run in the main menu.~~ **Corrected the same day, see "mod lifecycle"
  below.** Mod modules are constructed at the menu, but nothing ticks there. The front door
  (main menu to session) is still the Enter key, and everything after it goes through the
  `gl` console command.

## 2026-10-17: saves and mods (P6 item 3)

- **`HashString` is MurmurHash3_x86_32, seed `0xf808409c`.** It was read from HWR2.exe build
  25509441 as follows:
  1. The script declaration `uint HashString(const string &in str)` is registered next to a
     function pointer `0x1401b4560`.
  2. That native gets the string and calls `0x1400176f0`.
  3. `0x1400176f0` is the MurmurHash3 x86_32 body with `r8d = 0xf808409c` as the seed
     (`C:\tmp\claude\re\find_hashstring.py` and `disasm_at.py` were the scratch scripts).

  Checked against 57 mod-id/hash pairs the game printed: 57/57. `gamelab/hps.py hash <id>`
  computes it.
- **Mods are enabled per save.** The save header holds a list of `HashString(mod id)`
  (`gamelab/hps.py` documents the layout). The id of an unpacked mod is its folder name:
  the log shows `Adding unpacked mod 'gamelab-probe'`, and `PersistentSaves::IsModEnabled`
  is true after enabling that hash.
- **A graceful quit saves.** `WM_CLOSE` to the game window writes the profile
  (`Saving persistent data for profile <n> to file 'saves/<n>.hps'`) and the process exits 0.
  A brand-new profile after a null-save session is 1714 bytes, version 3, no characters.

## 2026-10-17: script API facts used by GameLab

- **Console commands from a module:** `AddFunction("gl", { cvar_type::String }, fn, 0, help)`.
  A one-string function receives the rest of the line.
- **Materials:** `PlayerRecord.GetMaterial(type)` reads the **town's** store
  (`g_myTownRecord`) while in town, and the character's own `materials[]` on a mission
  (`Behaviors/Actors/Player/PlayerRecord.as` `GiveMaterial`/`GetMaterial`). A probe
  reading `record.materials[]` in town sees zeros after looting (measured, open-chest run 1).
- **No generic reflective getter:** `Reflect::` has types, properties and
  `PropertyInfo.Set`, but no way to read an arbitrary property's value. The inspector must
  be code-generated from the class sources (P6, open).
- **Loot table `cache_wood` does not exist** in this build (`items/chests/cache_wood.unit`
  names it; no `tweak/loot/*.sval` defines it). GameLab uses `cache_bronze`.

## 2026-10-17: mod lifecycle (correction) and town saves

- **When mod code runs.** Measured on run `20261017-063419-mod-core-lab`, with a profile
  that enables `core` and the GameLab mods.
  - The engine logs `Adding unpacked mod '<id>'` at boot and again at `StartLoadMenu
    levels/town.lvl`. The main menu is the town level.
  - The module constructors run while the menu level loads (`Making Module ...`). The probe's
    `boot` event and `[HWP:core] module created` were both logged before `Started menu level`.
  - `UpdateFrame` ticks only once the gameplay session starts. The probe's first heartbeat
    follows `Starting session` (after the posted Enter).
  - An earlier note said mods do not run in the menu. That came from a profile with no mods
    enabled, and it is wrong: constructors run there, frames do not.
- **A fresh character's town has no save data.** On the `town-paladin` fixture the session
  logs `Started with null save`. `TownRecord.Load` returns before `Hooks::Call("TownRecordLoad")`
  when the save is null (`gamecode/sdk/hoh2/scripts/Town/TownRecord.as`). So core's
  `town record loaded` line cannot appear on that fixture. Assumed: it appears once a town
  save exists (after a run or a town save point); not measured yet.

- **`Modules::Module.Load` is gated on a session save.** `AGameplayGameMode.Start` calls
  `m_modules[i].Load(modData, sMode)` only when the session save is non-null and holds a
  dictionary under that module's `m_id` (`gamecode/sdk/hoh2/scripts/GameModes/AGameplayGameMode.as`,
  lines 143-154). A fresh town session logs `Started with null save`, so `Load` never runs.
  Consequence measured on `mod-campaign` (run `20261017-064110-mod-campaign-lab`):
  `mods/campaign` runs its self-check from `Load`, so on a fresh town it never logs
  `self-check done`. The same holds for any HWP self-check placed in `Load`.

## 2026-10-17: mod load checks (`gamelab/scenarios/mod-<id>.json`)

These replace `dev_check`. Each one boots one mod plus its `requires` on the
`town-paladin` fixture and asserts:
- the self-check lines its README names;
- still in town;
- no script errors in our files (`gamelab/logparse.py`).

The checks were validated against a deliberately broken mod: the run fails and names
`Broken.as:5:11 No matching symbol`.

- **PASS (20 of 26):** abyss, architect, bufftips, chatlinks, classes, colors, core, deathrecap,
  droptrade, farming, firearms, fishing, goldpet, groupcombo, keys, legacy, pets,
  strongbox, summons, weaponswap. The keys README named `Making Module hwp-keys`; the
  engine logs `Making Module HWPKeysModule`. README and scenario are fixed.
- **FAIL, self-check never fires on a fresh town (verified gate, see above):**
  - campaign, maps, weapons and wavemode run their self-check from `Module.Load`.
  - None of the 24 scenarios logged a script error. These four mods may well be fine,
    but they cannot report it on this fixture.
  - Fix options, the user's call: move the checks to the constructor, or add a fixture
    with a saved session.
- **FAIL, fixture content:** gambler spawns only when the town has a tavern
  (`GetVariationOnBuilding(HashString("tavern")) >= 0`). Assumed: the fresh fixture town
  has none, and that branch returns without a log line.
- **FAIL, unexplained:** laststats. `SpawnBoard` logs `spawned the notice board` 500 ms of
  frames after start when `g_inTown && Network::IsServer()`, and the line never appeared.
  Not diagnosed. Next step: probe `g_inTown` per heartbeat from tick one, rather than
  guess. Candidate: the first frames tick on `PickCharacterWindow` before town is set up.

## 2026-10-17: the Pilot, the pathfinder, the console channel

Verified means measured on the pinned build (run id or source line). Assumed is labelled.

**Input and the run loop**
- **The engine hands out more than one `GameInput`.** Measured `buffers: 2` with the
  `controller` verb. A hold written into one object kept moving the player whenever the
  other became current again (hands-release 20261017-150922..151323). gamelab-hands writes
  every object it has seen (`mods/gamelab-hands/scripts/GameLab/Input.as:55-60`).
- **The next floor is preloaded in its own script context, which constructs every mod
  module again.** Those log lines carry `[preload]` (pilot-consumables 20261017-152746),
  and `session.py` tags them so a preload `boot` is not read as the level change.
- **The game steps a fixed ~33 ms of scene time per frame, at ~30 frames a second in the
  lab box** (timescale 20261017-175222: 3663 scene ms over 111 frames), although
  `v_fps_limit` is 60.
- **`g_timescale` only changes with `e_cheats` on**, which the engine allows in modded
  games (timescale 20261017-175329: 4x gave 14.8 s of scene time in 3.7 s).
  - It is not a test accelerator. At 4x, game-ms timers ran 4x but the player moved no
    farther per frame (0.6-3.6 units, against ~3.2 at 1x): the exit intent timed out four
    times (floor-soak 20261017-175501).
  - The `timescale` verb stays, labelled measurement-only.
- **Setting `CVars::ChtGodmode` from a mod did not stop damage** (20261017-155134).
  Cause not diagnosed. Assumed: the mod's `CVars` namespace is a separate copy of the
  game's.

**Character facts used by the fixtures**
- **The level cap is 20**, reached at 1301032 xp (fixture-ranger 20261017-163304 reads
  back level 20).
- **Enemies scale with NG+ only, not with player level**
  (`Behaviors/Actors/Enemies/CompositeActorBehavior.as:335-337, 718-719`).
- **Potion charges come from the apothecary's `potion-charges` upgrade.** Steps 0-4 take
  the player from 1 charge to 5 (`Town/UpgradeShop.as:139-150`; fixture readback
  `potionCharges 5`).
- **`RollQuality` never rolls a quality on a mask without the Common bit.** It tests
  `mask & Common != 0`, which binds as `mask & (Common != 0)`
  (`EquipmentGenerator.as:15`). Measured: rare asked, quality 2 given
  (fixture-ranger 20261017-151727).
- **A refused `Equip` returns the item itself** (`MayEquip`: level or attribute
  requirements). The `equip` verb treats that as failure.

**Exits**
- **`LevelExitAreaNext` triggers only for a player inside one of its `Areas`.** Each area
  is a sensor (`:Physics_Circle`) offset from the exit unit. Measured offsets:
  - (-72,-120) on one exit (exit-areas 20261017-162406, -162451);
  - (+134,-74) on another (exit-probe 20261017-170654).

  So the offset depends on the exit's orientation. The unit's own position is not
  walkable. Standing in the sensor makes the exit the top usable, and Use loads the next
  floor.
- **Every floor sampled had exactly one enabled exit**, plus one disabled one
  (exit-probe 20261017-170654, -170727).

**The engine pathfinder (`g_scene.Pathfind`), synchronous**
- **No per-frame budget.** 2000 identical calls in one frame all answered, also after
  2000 failing far calls in the same frame (pathfind-budget 20261017-170150).
- **The diameter argument (0, 4, 8, 12, 24) changed no answer** (pathfind-budget
  20261017-170356). Neither did maxDistance or maxRange (pathfind-probe 20261017-153815).
- **Answers are geometric.** A target inside trees or water fails at any distance. A long
  route can fail although both of its halves answer (pathfind-probe 20261017-153509).
  The Pilot's `NavRoute` (A* over short Pathfind legs) covers that case.
- **The Pilot's planner routes from every physically free point it samples.** Measured
  on four layouts (route-sweep 20261017-180034, -180109, -180142, -180225). Points that
  overlap a solid body are skipped, since a player cannot stand there; unit-0 hits are
  level collision without a unit.
- **Two planner bugs were found and fixed:**
  - The search grid was too small for a 6850-unit spawn-to-exit distance
    (pilot-crosslevel 20261017-171409).
  - A player on a pond bank sat in a nav pocket (3 expansions), and stepped out of it
    (pilot-crosslevel 20261017-171446).
- **Mid-floor routing can fail after fights where it worked from the spawn.** In
  pilot-crosslevel 20261017-172902, spawn -> exit no longer routed and neither did
  here -> spawn. The same layout's answers held steady when idle for 30 s and after
  cull (nav-drift 20261017-173940).
  - Assumed cause: units standing in passages. Not verified.
  - Seen again in floor-soak 20261017-184334 sample 1. At (2042,617), 200 units south of
    the exit's stand point, nothing routed:
    - stand â†’ anywhere: 3 expansions;
    - spawn â†’ stand: failed;
    - here â†’ spawn: failed, along the way the player had just walked.
    No enemy was within kite range.
  - **What can change the graph (verified from data, not yet tied to a run):** a unit's
    `<collision static="true">` blocks nav unless it says `nav-block="false"`. In the
    hoh2 units, 1408 static collisions carry no nav-block attribute, 18 say false and 2
    say true. The exe also has a `dirty_nav_graph` string (`hwr2_api_strings.txt`).
  - Assumed: static-collision units that spawn or die mid-floor rebuild the graph. Not
    yet measured; floor_runner now records the units near the cut and waits 5 s
    between retries, to tell a pending rebuild from a lasting blocker.
  - The exit intent now walks to the reached point nearest the exit and plans again
    (partial routes).

**The console channel**
- **Every gl line goes through the console: open, type, Enter, close.**
  - The console key is read per frame. Opening, typing and closing inside one frame does
    nothing at all (console-bench 20261017-181238).
  - The console also slides shut over more than 70 ms (console-trace 20261017-183130).
    An opening key during the slide is lost: every second line vanished at 70 ms
    (console-bench 20261017-182614), none of 90 at 150 ms (-183226).
- **Timing now used:** two frames after opening and after Enter, and 150 ms before the
  next opening. That is 291 ms per line, against 770 ms with the old fixed sleeps.
- **The faster timing put the console into the screenshots.** The blind observer of
  open-chest 20261017-190827 read a console panel over the top fifth of `end.png`, which
  no probe reports.
  - Measured on top-band luminance: about 25 in every shot of that run, against 73-77 in
    the older runs (20261017-140030, -064949).
  - Two plain town frames 0.5 s apart "differed by 31%" in watch-overlays 20261017-190809
    for the same reason. That was the console, not the scene.
  - Fix: `Session.shot` waits 0.25 s after the last console close.
    - console-slide 20261017-191646: the panel is in a shot taken as the reply arrives
      (top band 26.5) and gone 100 ms later (77.6).
  200 lines, 0 lost (console-bench 20261017-183348).
- **A line typed while a level loads can vanish.** The game echoes every line it runs
  (`> gl <id> ...`), so `gl_cmd` retypes a line that went unechoed for two heartbeats.
  This happened once per mission re-entry and was recovered each time (-183348).
- **One typed line of 1985 characters ran whole** (console-bench 20261017-183645).
  The fixture readback now goes out as one `multi` line: 0.5 s, down from ~15 s.

## 2026-10-17 (evening): breakables, travel, death
- **Breakable debris closes passages.** Verified from source and telemetry:
  - `doodads/terrain/castle_debris_pile_wood_noloot.unit` has a `Breakable` behaviour. Each of its
    scenes has `<collision static="true">` with no `nav-block` opt-out, so it blocks nav.
  - `m_health` defaults to -1 (`Breakable.as:31`): one hit breaks it.
  - floor-soak 20261017-192513 sample 0: every route ended near -125,971. The `bodies` probe
    toward the exit found that debris pile at 0,904. Four 20 s kites and a far-enemy kite later the
    passage was still cut.
  - Change: `TargetGone` counts a live Breakable as a target, so `attack <unit>` smashes it. A new
    read-only verb `breakables [radius]` lists them, and floor_runner attacks the nearest three
    within 250 before kiting.
  - **Assumed, not yet verified:** that the ranger's projectile hits the debris (its circles are
    `aim-through="true"`). The next soak measures it (`retries[].broke`).
- **Idle packs cutting the graph: not supported.** The far-enemy kite killed its target
  (boar, sample 0) and the route stayed cut. Sample 3 of the same run: every far enemy was
  "unreachable (stuck at 290,329)". The beetle-pack hypothesis from floor-soak 20261017-191104
  is unconfirmed; the far kite remains as a fallback.
- **Travel graph.** `learned.json` is written only by `"explore": true` runs. pilot-explore
  20261017-191702 learned forest_1 -> forest_2 (graph 1511afe5 -> 199da2bc). Scenario runs
  report `new_edge` without writing (pilot-crosslevel 20261017-191834). An unknown transition
  is `no_route` in 19 s (20261017-190905).
- **Death.** `DeadMenu`'s MenuAccept (Return) calls `Revive`: ResetPlayerHealthMana, SpawnPlayer,
  AbortMission -> town (decompiled). floor-soak 20261017-192111 stopped with "no mission
  heartbeat" after a death because nothing pressed it. `floor_soak.enter()` now presses Return
  on DeadMenu. Not yet exercised: 192513 had no deaths.
- **Ruled out:** the loot toast missing from end frames. The probe reports two `loot_log`
  announces at the end of open-chest 20261017-192415, and the blind observer saw none. A crop
  shows a faint grey "Got" at the style's anchor (bottom-right, grey 0.5, 11 px). Low contrast,
  not absence.
- **Debris breaking verified** (supersedes "assumed" above). In floor-soak 20261017-193859 the
  ranger broke `castle_debris_pile_wood` and the route moved on (sample 1, 476,-1651 -> 730,-1722).
  The soak passed 3 of 4. Crates and chairs were mostly "unreachable", so debris is now tried
  first and failed units are skipped. pilot-floor 20261017-194552 PASS. The next soak
  (20261017-194740) was interrupted by the user, leaving a stale lock: no process was alive, so
  `gamelab reset`.
- **Mod load checks: 27 of 27 pass** (20261017-194937 â€¦ -195451). The six earlier failures pass
  with their self-check log lines present. Cause not traced.
- **P6b paused** at the user's request (2026-10-17), to be walked through together.

## 2026-10-17 (night): watch-mode focus (P6 items 1 and 1â€²)
- **Who took the foreground in 20261017-195821.** pid 25096 was `HWR2.exe` itself, the
  `harness.start` pid. The empty image name was a sampler bug: it resolved names at
  `report()` time, after the game had exited. `ForegroundSampler` now records at each switch
  the image, window class and title, wall-clock time, the window under the cursor and which
  mouse buttons are down.
- **The game makes no activating call after its window is shown.** HWR2.exe imports none of
  ShowWindow, SetWindowPos, SetForegroundWindow, SetActiveWindow, SetFocus or CreateWindowExW.
  SDL2.dll (2.30.7) imports all of them (`objdump -p`). The shim now hooks them in SDL2.dll's
  import table and logs each call with the foreground before and after.
  - In 20261017-200502 (logging only, old behaviour) SDL made exactly one activating-capable
    call: `ShowWindow(hwnd, SW_SHOW)` 0.5 s after injection. The foreground did not change,
    because this launcher (a non-foreground agent shell) has no foreground rights.
  - The only other call was `ShowWindow(0)` at exit.
  - In 195821 the two switches to the game came 15 ms and 31 ms after real input, at about
    +3 s and +12 s after injection. That is not when SDL's call happens.
  - The game log of 195821 shows the human drove the menu: `MainMenuGameMode::MenuBack` at
    19:58:37 and :45, then `Starting session` at :46. So the foreground went to the game
    through the user's own input to its window or taskbar button. Which input it was is
    inferred, not measured: the sampler did not record the cursor then.
- **Measured once the cursor was recorded: 20261017-200812.** At 20:08:27.323 there was a
  left click on `explorer.exe` (the taskbar) and the foreground went to 0. At 27.579 it became
  the game's `SDL_app`. No hooked call took the foreground. So the shell activated the
  window on a taskbar click, even though the window was already `WS_EX_NOACTIVATE`
  (with `WS_EX_APPWINDOW` added, which gave it a taskbar button).
- **Fix** (`tools/capture_shim/hwr2_capture.c`, `gamelab/session.py`, `gamelab/runner.py`,
  `gamelab/winproc.py`). Watch mode sets `GAMELAB_NO_ACTIVATE=1` for the game.
  - The shim gives SDL's top-level windows `WS_EX_NOACTIVATE`. With no `WS_EX_APPWINDOW`
    they get no taskbar button, so there is nothing for the shell to activate.
  - SDL then shows the window `SW_SHOWNOACTIVATE`: the shim log shows `ShowWindow(..., 4)`,
    where it was 5 before.
  - Whenever another process owns the foreground, the shim rewrites activating
    ShowWindow commands to their NOACTIVATE/NA forms, adds `SWP_NOACTIVATE` to SetWindowPos,
    and refuses SetForegroundWindow and SetActiveWindow. This covers foreground rights
    inherited from a console launch, and SDL raise calls later in the run.
  - At the first frame (the first heartbeat) the runner clears `WS_EX_NOACTIVATE` and adds the
    taskbar button with `ITaskbarList::AddTab`. Nothing is activated or raised
    (`harness.allow_activation`: `ex 0x8000110 -> 0x110`, `taskbar_button: true`).
  - Lab mode is unchanged (`no_activate=0`); the hooks only log there.
- **Runs.**
  - null-payload watch 20261017-201214 and -201234: PASS, zero foreground switches for the
    whole run, first frame at 9.8 s and 9.3 s.
  - null-payload lab 20261017-201253: PASS.
  - open-chest lab 20261017-201305: PASS.
- **Assumed:** a real click on the loading window does not activate it. That is the documented
  `WS_EX_NOACTIVATE` behaviour, untested here because GameLab sends no real input. Also
  assumed: the taskbar button appears after AddTab (it returned S_OK).
- **Posted Enter lost at the main menu.** Seen in 195821 and 200812, the two runs where the
  human was using other windows: no `Starting session` followed it, and 200812 failed
  "never reached phase town". Cause not established; assumed to be long frames while the
  window is occluded. `Runner.boot` now waits up to 5 s for `] Starting session` and re-sends
  Enter up to 3 times (`harness.enter_lost`). The retry has not fired in a run yet.

## 2026-10-17 (night): fresh-clone readiness (`python -m gamelab doctor`)

- **No managed code to decompile.** All 12 PE files in the install root (HWR2.exe,
  EDITOR.exe, HWR2Toolkit.exe, PACKAGER.exe and the DLLs) have an empty CLR data
  directory (pefile, `DATA_DIRECTORY[14]`), so they are native and ILSpy does not apply.
  The readable game logic is the AngelScript that `bootstrap.py` unpacks with the
  patched PACKAGER copy in `tools/bin/`.
- **The manifest no longer hashes the shim stamp.** `tools/bin/hwr2_capture.build.json`
  records the gcc version, so `bootstrap.py --verify` failed on any machine with a
  different gcc. It is now excluded from the hash, like the DLL. `--verify` instead checks
  that the stamp's `source_sha256` matches `tools/capture_shim/hwr2_capture.c`.
  `gamelab/manifest.json` was re-recorded: only the `tools/bin/.` group changed
  (10 to 9 files), build 25509441.
- **Save backups are confirmed per machine.** `saves.verify()` compares the real saves
  against the manifest and never re-reads the copies. The new `saves.intact()` re-hashes
  the copies; `restore` refuses a damaged backup. Confirming runs the following, then
  writes `saves-backup/confirmed.json`:
  - the sandboxed selftest;
  - a backup;
  - `intact` on that backup;
  - `verify` against the real saves.

  The launcher preflight and `deploy.py modded-prod` refuse until the stamp exists, the
  save dirs still resolve to the same paths and the stamped backup re-hashes.
  `tools/saves_selftest.py` covers all three cases. It also creates `C:\tmp\claude`,
  which it used to assume existed.
- **Confirmation is automatic unless it is ambiguous.** `doctor --fix` confirms by itself
  when `assess_saves()` finds nothing ambiguous:
  - files exist;
  - the dir the player's config writes (`g_save_slot_cloud`) has files;
  - no other Steam account holds HoH2 saves;
  - no unknown `save*` dir in the install holds files.

  Anything else prints `AMBIGUOUS:` and needs a person (`--confirm-saves`). A person
  asked on an unambiguous machine adds nothing and learns to click yes.
  - `tools/doctor_selftest.py` covers seven cases on a sandbox Steam root (20 checks,
    green). The new overrides `HWP_STEAM_DIR` and `HWP_LOCALAPPDATA` exist for it.
  - The install's empty `save/` dir is not ambiguous; it would be if it held files.
    Which dir the game uses with `g_save_slot_cloud 0` is still measured only for
    GameLab's own copy (`saves/`).
- **Hazards on a new machine, checked by doctor, assumed and not hit here.**
  - A repo on another drive from the Steam library: `os.link` of `res/assets.bin`
    fails across volumes.
  - Steam not running: the directly launched exe needs the client (see above).
  - Saves under a second Steam account on the same PC: only the install's LastOwner
    account is backed up. doctor lists the others as uncovered.

## 2026-10-17 (night): doctor makes the local content too (HoH1, class units)

- **HoH1 discovery goes further, then asks.** `gamepaths.find_hoh1()` order:
  `HWP_HOH1_DIR`, then the Steam appmanifest 677120 in any library, then the path the
  user gave (`tools/paths.local.json`, gitignored), then a sibling of the HoH2 install,
  then every library's `steamapps/common/`. Every candidate except the env override must
  have `HWR.exe` + `res/assets.bin`. bootstrap and import_hoh1 use the same function.
  On this PC HoH1 is in another library (`G:\SteamLibrary`) and is found by its
  appmanifest (verified: `python -m gamelab doctor`, real repo).
- **Not found and no answer means doctor is NOT green.** The HoH1 row says `ASK THE USER`
  and names the two answers: `doctor --hoh1 "<dir>"` (validated, persisted) or
  `doctor --no-hoh1` (persisted; HoH1 content is then reported as skipped).
- **`--fix` makes the gitignored content a fresh clone lacks.** It reruns bootstrap when
  HoH1 is known but `gamecode/sdk/hoh1/` is missing (`--verify` treats that tree as
  optional). It runs `tools/class_units.py` when a copy differs from what it would write.
  It runs `import_hoh1.py pets|levels|campaign|classes`, each only when its output files
  are missing and never with `--force`. The importers do not read each other's output.
  A `mods/campaign/hoh1/` without the `.hwp-generated` marker is reported and left alone.
- **Fixed: `import_hoh1.py levels` crashed on the PACKAGER base.** Its HoH2 probe level
  (`levels/boss_arista.lvl`) is SValue XML in the PACKAGER unpack, not binary
  (`unsupported SValue tag 0x3c at offset 8`). `decode_level` now parses XML when the
  data starts with `<`. Verified: 32 probe script types, 0 unresolved; the import writes
  48 files.
- **Verified on a fresh clone** (`C:\tmp\claude\doctor_e2e\run_e2e_hoh1.py`, 30/30
  checks). Setup: a sandbox Steam with no HoH1 appmanifest and no library list, the real
  HoH2 install, and copies of the saves.
  - `--fix` exits 2 with only the HoH1 question open (bootstrap and class_units ran).
  - `--hoh1 G:\...\Heroes of Hammerwatch` persists the path. `--hoh1 <HoH2 dir>` is
    rejected.
  - `--fix` exits 0 in 55 s: hoh1 extraction (10990 files, matches the manifest) and all
    four imports.
  - A second `--fix` changes none of the 29257 files.
  - Real saves, the real `tools/paths.local.json` and the HoH1 install are unchanged.
- `tools/doctor_selftest.py`: 40 checks, green (21 new HoH1 discovery checks, sandboxed
  through `HWP_PATHS_LOCAL`).
- **Independently re-verified, in the game** (`C:\tmp\claude\doctor_e2e\validate_hoh1.py`,
  34/34 checks). It used another fresh clone with the same sandbox setup and repeated the
  flow above. It then went further:
  - `--hoh1` with a missing dir or the HoH2 dir saves nothing.
  - The generated files are all gitignored.
  - The imported content loads in the game. mod-pets 20261017-215458, mod-campaign
    20261017-215510 and mod-classes 20261017-215522 all PASS in lab mode with the HoH1
    files in the mod folders. Their game logs have no error lines on `hoh1` or `hwp`
    paths. The runs were in the clone, which is deleted.
  - `build.py --with-local` packs `hoh1/` into HWP-campaign.bin,
    `players/pets/hwp/` into HWP-pets.bin and the class art into HWP-classes.bin.
  - The levels fix is equivalent to the binary path: `level_refs` of `boss_arista.lvl`
    decoded from the install's binary archive equals the result from the XML unpack
    (1441 placed, 112 scripts).
  - **Assumed:** the game *uses* each imported item. No scenario opens the Pet Shop or
    plays a HoH1 floor; the scenarios prove a clean load only.
- **Assumed, not tested:** the sibling and library searches against a real Steam layout
  (only sandboxed); a HoH1 version other than this machine's. Its `gamecode/sdk/hoh1`
  hash would differ from `gamelab/manifest.json`, so `bootstrap.py --verify` would fail
  there.
- ~~**Not covered:** `tools/generate/make_pet_dyes.py` output~~: covered since, see the next section.

## 2026-10-17 (night): doctor makes the pet dyes and smoke-boots the machine

- **Pet dyes.** `tools/generate/make_pet_dyes.py` now writes `dye/.hwp-generated.json` with its own
  sha256, the pets it made and the sha256 of every source unit and sheet. `--verify` (and
  `problems()`) reports missing copies, a changed generator, a changed source or a pet
  whose source appeared since (the HoH1 import adds 21). The dotfile never packs
  (`packable_files` skips dot-parts). doctor runs it after class_units and the HoH1
  imports, also when HoH1 is declined (the 7 vanilla pets only need `gamecode/sdk/hoh2`).
- **Smoke boot.** Once every non-content row is green, `doctor --fix` runs `null-payload`
  in lab mode (`--smoke` forces it). A pass goes to `gamelab/smoke.local.json` (gitignored)
  keyed by build id, shim source hash, `os.cpu_count()` and the display adapters
  (registry display class `DriverDesc`). A change to any of them asks for a new boot.
  `explain_smoke()` maps a failure to a plain cause: a refused shim (antivirus), the
  renderer not starting (log has `Opening SDL window`, no `BGFX initialized`), blank
  shots, a deadline (shown with "N of M cores"), a window leaking to the input desktop,
  no game log, the probe not booting, isolation checks, or user files changed.
- **A failed boot leaves the lock dirty.** Verified: with a garbage shim the game is
  killed and `teardown.json` records `pass 1 exited cleanly: exit code 1`, so the next run
  is refused with exit 4. doctor records the failed run in the smoke stamp. Before its
  next boot it runs `python -m gamelab reset` only if the dirty teardown is that same run
  and no lock is held. Any other dirty teardown is still left for a person.
- **Verified on a fresh clone** (`C:\tmp\claude\doctor_e2e\run_e2e_smoke_dyes.py`, 28/28;
  sandbox Steam with copies of the saves; the first attempt, 23/27, found the two bugs
  fixed above: the dye row hid its reason, and the dirty teardown blocked every later boot):
  - `--fix` with HoH1 unanswered: dyes for 7 pets, smoke PASS in 14 s on the hidden desktop
    (run 20261017-222209: focus and no-leak assertions and `shot town` pass).
  - `--hoh1` + `--fix`: dyes regenerated for 28 pets, no second boot; a second `--fix`
    rewrites nothing and boots nothing; generated files all gitignored.
  - An edited HoH1 pet unit: plain doctor says `1 sources changed`, `--fix` remakes them.
  - A garbage `hwr2_capture.dll`: `--smoke` reports the refused shim and names antivirus
    and the dll. Shim restored, `--fix` resets its own dirty teardown and passes.
  - A scenario with an already-passed deadline: reported as too slow, "gets 14 of 16 cores".
  - Real saves byte-identical, HoH1 install and the real repo's stamp unchanged.
- `tools/doctor_selftest.py`: 78 checks, green (every `explain_smoke` branch, the stamp,
  the gating, the reset rule, the dye staleness cases on a sandbox).
- **Assumed, not tested:** the GPU branches (no-GL, blank frames) and the window-leak
  branch on a machine that actually fails them. The causes are mapped from the log lines
  and assertions a passing run shows, plus the selftest. The real antivirus case
  (a refused LoadLibraryW) was reproduced only through a broken dll.

## Merge of main into gamelab-pilot (2026-10-17): what GameLab caught

- **A non-power-of-two GUI texture is fatal at boot.** Verified (run
  20261017-225009-mod-fishing-lab, `pass1.HWR2.exe.log`): `gui/hwp/bait.png (class
  TextureLoader): Texture sizes (48x16) should be power of two`, then `main menu never
  loaded`. Fixed by padding right/bottom with transparency so sprite rects are unchanged:
  `mods/fishing/gui/hwp/bait.png` 48x16 -> 64x16, `mods/farming/gui/hwp_seeds.png`
  117x13 -> 128x16. Both PASS afterwards (225242 fishing, 225254 farming).
- **Malformed `.gui` XML is fatal too.** Verified (run 20261017-224728-mod-fishing-lab):
  `gui/hwp_pirate.gui (class GUILoader): XML error! invalid closing tag name`. main had a
  stale copy of the old button layout plus an extra `</panel>` after the new one; removed.
- `mods/colors/gui/options/game.gui` has a duplicate attribute on one `entry-selector`
  (a strict XML parser rejects it); the game's loader accepts it (mod-colors PASS, 225344).
- New `mod-all` scenario: all 26 content mods together in town, clean log. PASS
  (20261017-225415-mod-all-lab). Run it before merging to main.
- **Second merge (ddf944c, pirate follows trading post).** Checked against the pinned
  prefabs: `trading_post.sval` uses `tier_0.pfb` as `unbuilt-prefab` (variation -1) and
  `tier_N.pfb` for variation N-1, so `GetVariationOnBuilding + 1` is the prefab tier.
  `tier_0`-`tier_2` have `boat_small_wreck` at 320,-112; `tier_3`+ have none. The
  material trader is at ~380,-66.8 in `tier_1`-`tier_5` (absent from `tier_0`, where the
  code falls back to the plot origin). In run 20261017-230737-mod-fishing-lab the
  unbuilt fixture town puts the pirate at -1222,142 = plot + (314,-114), on the wreck.
  **Assumed, not tested:** the re-place after an upgrade (`WatchCoast`), since no fixture builds
  the trading post. `import_hoh1.py pets --force` produced the candle body
  (flame origin y +9, lights -9); mod-pets and mod-all PASS (230749, 230812).

## 2026-10-18: test-plan pass findings

- **A new profile's town is not saved, and HWP settings with it.** `TownRecord.Save`
  returns false when the town has no buildings, no town flags and no materials
  (`scripts/Town/TownRecord.as:333`), so `SavePlayerAndTown` writes no town and the
  `TownRecordSave` hook never runs. Measured on `plan-t2` (20261018-033859): a preset set
  in town was gone on the first floor, and `deathrecap.chat` was unset after a restart.
  Core now writes settings through `HWP::SaveData::MyTownForWrite()`, which sets an
  `hwp_town_data` town flag first (not net-synced; vanilla never reads it). After the fix
  both survive (20261018-034519).
- **Posted mouse messages do not reach the game.** A posted `WM_MOUSEMOVE` and click
  left `GameInput` unchanged: aim, mouse position and the death recap's hover test all
  stayed the same (probe 20261018-034929). The engine reads the cursor itself. Steps that
  need a hover or a click therefore stay manual.
- **`dictionary.set` keeps a temporary by reference.** Measured with a probe on
  `plan-t4` (20261018-035113): `d.set(key, a + b)` or `d.set(key, true)` stores a value that
  later reads as garbage (a key count of 322810098 after "+2 gold"), while
  `int n = a + b; d.set(key, n);` stores 2 and survives function calls. Vanilla
  `PlayerRecord.AddKeys` does `keys.set(key, currNum + num)`, so every vanilla key change
  (`Chest::Use`, the `GiveKey` effect) corrupts the count. The keys module has its own
  `HWP::Keys::AddKeys`/`SetKeys` with named locals, and resets corrupt counts at level
  start. Summons and GoldPet were changed to the same pattern. Vanilla `Save`/`Load` use
  named locals and are unaffected.
- **A run's end state is gone by the time Start runs.** Back in town the order is:
  - module constructors, before the character loads;
  - `PlayerRecord.Load` sets `currMissionState` (~line 902) and `statsRun` (1288), then
    calls `Hooks::Call("PlayerRecordLoad")` (1299);
  - `TownGameMode.PostStart` builds `MissionEndMenu`, whose constructor sets
    `currMissionState` to None and calls `ResetForNewMission`;
  - `GameModeStart`, where HWP's `ModuleStart.Start` runs.

  So only `PlayerRecordLoad` sees how the run ended. Before this was found, a failed run
  gave no laststats snapshot, and farming logged "the run was not finished (state 0)".
  laststats, farming and mercenary now read the state there. A revive from the death
  menu ends the run with `AbortMission(Failed)`.
- **SValue compact tags 0x67/0x68 are true/false** (fixed in faaddf2; they were swapped).
  Converted HoH1 levels made before that fix had every boolean inverted.
  `hwr_archive.CONVERTER_VERSION` (now 2) is stamped on each `import_hoh1.py` output
  (`hoh1_import/stamps/`). An import over older output regenerates it, and `build.py`
  warns about stale imports.
- **The mission defs and their level generators are rebuilt on every level load**,
  before any module constructor. A command added to `m_genCommands` in a ctor is
  therefore gone on the next level and must be added again; it never piles up.
  `DungeonGenerator` calls `randf()` once per command (against `m_execChance`), so
  inserting a command shifts every later roll and changes the level vanilla makes for a
  seed. The architect's `ChallengeSetup` wraps an unconditional command instead of
  inserting one.
- **`Item::GetRandomTrinket` sets `m_seen` on the trinket it returns**
  (`scripts/Items/Trinkets.as:46`), and later rolls treat seen trinkets as duplicates.
  Vanilla shops and the sarcophagus clear it again for picks nobody took. The General
  Merchant's trinket stock roll saves every trinket's `m_seen` and restores it afterwards.
  Assumed, not measured: whether `Trinket` instances reload per level, which would reset
  it anyway.
- **Escape on the character picker closes it.** `WindowManager.Back` closes the top
  window when its `Back()` returns true, and `PickCharacterWindow.Back` always does (only
  setting the in-game menu when no class is picked). A forced picker therefore has to be
  reopened: mercenary reopens it after `PICKER_DELAY_MS` while a fallen mercenary is in
  town.
- **God mode lives in the `cht_god` cvar, not in `CVars::ChtGodmode`.** The vanilla
  `cht_god` is registered with `AddVar("cht_god", false, SetGodmodeCVar, Cheat |
  TriggerChanged)` (`scripts/Console/Cheats.as:22`), and `SetGodmodeCVar` copies it into
  `CVars::ChtGodmode`, which `Player.as` reads. Setting only `CVars::ChtGodmode` did not
  hold: in GameLab (probe-god) the player still took damage. HWP's `hwp god` therefore
  toggles the cvar with `SetVar("cht_god", on)` and reads it with `GetVarBool("cht_god")`.
  Verified: with the cvar set, HP stays full under damage. Assumed, not traced: what
  resets the script global (the cvar being re-applied on a level or script load).
- **A building upgrade destroys every unit a mod spawned in town.** `TownRecord.Refresh`
  (what runs when an upgrade's cutscene ends) does `QuickReloadLevel` and `SpawnTown` in
  the same scene, with no new module `Start`. Verified with `gl townrefresh`
  (mod-town-rebuild): before the fix, the gambler, the last-run board, the pet bowl and
  the pet vendor were gone afterwards. Modules that spawn once per load now keep the
  unit in `HWP::Town::Kept` and re-spawn it when it is invalid or destroyed (checked
  every `WATCH_MS`, in town only, host-only unless told otherwise). Placeable, fishing
  and farming already did this.
- **The vanilla close button is `<spritebutton spriteset="close">`**, with the sprites
  from `gui/closebutton_sprites.inc` (close, close-hover, close-down, close-disabled).
  `spriteset="close-button"` does not exist: the button draws nothing and the log says
  "Couldn't load SpriteRect, sval does not exist". Eight HWP windows had it. GameLab's
  `log_clean` now fails on that line.
- **`g_scene.FetchAllUnits` (GameLab `near`, `use`) misses units with no solid
  collision**, such as the campaign portal and the abyss crack (sensor only). Assumed
  from what `near` does and does not find, not traced in the engine. Scenarios find those
  units by their logged position (`log_capture`) instead.
- **The campaign needs the story flag `mission_story_intro_find_npcs`** (vanilla
  `cht_set_flag mission_story_intro_find_npcs 1 1`); `hwp unlockflags` does not set it.
- **Vanilla's `theme_prison` never generates.** Its only uses in `missions_story.sval`
  are commented out, and a floor using it loops forever on "Couldn't find two
  appropriate spots for prison_start, and prison_exit" (`DungeonGenerationCommands.as:146`),
  hanging the game. Verified in plan-t6c (Forsaken Tower floor 4). The campaign's Prison
  floors now use `theme_dungeon` with Dark Citadel's dungeon sizes.
- **`cht_kill_all` (GameLab `cull`) kills with no killer**, so `PlayerKilledActor`
  hooks, XP and kill stats do not run. `CompositeActorBehavior.Kill(killer, w)` calls
  `OnDeath`, which calls `killer.KilledActor`, so `gl cull mine` (the local player as
  killer) runs them. The survival arena's bar (`SurvivalMission.m_experienceC`) still
  counts culled kills, through `OnEventActorDestroyed`.
- **Escape with no window open opens the pause menu**, and a paused game does not run
  module `UpdateFrame`. A scenario that pressed Escape after a failed `gl use` stalled
  every timer behind it for 15 s.
- **Strongbox packs and abyss waves could hold unkillable members.** Both copy their
  enemy kinds from the live actors around them (`HWP::Spawner::SampleProducers`,
  `FetchActorsWithOtherTeam`). Farming's wild plot is an `HWPLocalNPC`
  (`CompositeActorBehaviorNPC`) on a non-player team, so it was sampled as a kind and
  spawned as onion plots. Nothing kills those (cull skips untargetable actors, and so
  does combat), so the strongbox never opened and the crack never reached wave 2.
  Verified in plan-t4 run 050719: every cull skipped `doodads/hwp/wild/onion.unit`
  copies around the box and the crack. This was also the "abyss wave stall" seen once
  in run 043107. `IsSpawnable` now takes only targetable, non-NPC actors whose unit is
  under `actors/`.
- **`SurvivalMission`'s `boss` must be a prefab.** `Missions/SurvivalMission.as` loads it
  with `Resources::GetPrefab` and, once the bar is full, fabricates it at the player's
  position + (0,-100). The heaven trials pass a spawner prefab
  (`prefabs/heaven/seg_heaven/boss_spawners/heaven_*_spawner.pfb`): an intro, a
  `SpawnUnit` of the boss, and a `BossDefeated` ScriptLink that unlocks the trial's
  achievement, sets its character flag and opens the exit. The wave arena passed
  `actors/hwp/wave_boss.unit`, so the prefab was null and filling the bar threw "Null
  pointer access" (`SurvivalMission.as:126`): the arena champion never spawned. Verified
  in plan-t6b run 051540. `tools/generate/make_wave_boss_prefab.py` now writes a copy of the
  warrior spawner for the arena. Worldscript rows decode as `[type, id, pos, enabled,
  triggerTimes, ?, (comment), params, (links)]`; a ScriptLink's links are flat
  `id, delay` pairs.
- **The wave statue's old default (-1500,250) was on the beach**, inside the trading post's
  plot (-1536,256) and 64 px from coast fishing spot 3 (-1436,272). In plan-t6b run 052747
  a use there opened `HWPFishingMenu`, not the survival window. The statue now stands left of
  the chapel's Pyre slot (`HWP::Town::ChapelPyreSpot`, moved to core from the campaign):
  872,-232 with the Pyre unbuilt, 872,-160 once a built Pyre blocks that spot. Verified with
  the Pyre unbuilt and built (`gl build pyre` + `townrefresh`) in probe run 053923: use opens
  `WindowSurvivalMission` both times.
- **Survival spawn events sit at k/(n+1) of the bar** (`SurvivalMission.OnEventActorDestroyed`):
  with 4 events, at 20/40/60/80%. A kill past a checkpoint fires one event. Once the bar
  passes the goal the boss spawns and no more events fire, so jumping the bar straight to
  full skips all of them. `hwp wave goal 21` then one kill fired "Spawning Event 1" in
  plan-t6b run 052403.
- **Start gear goes through the normal equip checks.** `PlayerRecord` (~line 452) gives each
  `starting-equipment` id a Common roll at level 1 and calls `EquippedItems.Equip`, which
  starts with `MayEquip`: a stat requirement the fresh character can't meet makes it return
  null, and the item is simply lost (not put in the inventory). The Witch Hunter (5 STR) listed
  the vanilla `twohanded_crossbow_01` (ilvl 10, `req-str 10 25`) and started unarmed. Verified
  by decoding `gl inspect player equipped` in plan-t7 run 061824 (slot 0 null). It now starts
  with `hwp_crossbow_01` (ilvl 1, `req-dex 8 18`, DEX-scaled), and plan-t7 asserts slot 0 for
  all four HWP classes (run 062639: daggers, trident, crossbow, rifle).
- **Herbs need two watered runs.** A plot gets +2 growth per run when watered, +1 when not
  (`CountRun`); food crops are ripe at 2, herbs at 4. plan-t7 waters and grows twice before the
  Lucky Leaf harvest.
- **The Pilot's `use` reach.** A solid target (a chest) can't be walked onto, so walking to
  within a few px of its centre never ends. `use` now stops once the target is the player's
  top usable (`GetTopUsable().GetUseUnit()`), and the stuck check treats an approaching `use`
  as moving. A path from inside an obstacle's footprint (where an opened chest stood) comes
  back empty; `Repath` then retries from eight points 24 px out. Verified in plan-t7 run
  061824 (two chests opened in a row).
- **The Pilot finds no route from the town arrival point (1984,598) into town.** Both
  `Pathfind` and the partial `NavRoute` end in the forest. Town scenarios teleport near the
  target first. Not traced further.
- **`Scene.FetchAllUnits(mask, center, radius)` doesn't bound what it returns by the radius.**
  First seen as "`near <r> <filter>` ignores the radius"; it was the same without a filter
  (`near 60` in town: 764 units, plan-t8 075319), so every `near` count was the whole level.
  `near` now drops units past the radius itself. mod-puzzle-rooms' reward check counted the
  whole level that way and now counts `near 6000 items/`; the other 14 scenarios that use
  `near` pass unchanged (081413-082914).
- **The dark column over a window in the lower-left is the in-game chat history panel**
  (x 19-250, y 136-360 at 640x360). It shows while recent chat lines are up (any `[HWP]`
  message) and fades with them. It isn't part of the HWP window under it (probe 063142).
- **A town rebuild reuses unit ids.** `TownRecord.Refresh` reloads the level in the same
  scene, and the new level's units get the old ids back. A `UnitPtr` kept from before then
  reads `IsValid()` and not `IsDestroyed()`, but names a different unit. Measured in
  mod-town-rebuild run 064132: id 923 (the notice board) came back as `tree_oak.unit` and
  924 (the gambler) as `beetle_green_small.unit`, so neither was spawned again (run 063819
  failed on both). The pet bowl's id happened not to be reused. Core now has
  `HWP::Town::Ours(u)` (live, and the unit file is an HWP one), `Kept.Set` remembers the
  producer, and `Placeable` compares the unit path. Every destroy or "still there" check
  on a kept town unit (gambler, board, bowl, pet vendor, pirate, coast spots, traps, farm
  plots, visuals, well, hidden crops, dye markers) goes through them. Assumed, not
  measured: before this, a rebuild could make `ClearLocal`, `ClearVisuals` or
  `Placeable.Spawn` destroy (or `SetCropsHidden` hide) whatever vanilla unit took the id.
- **The Gambler's result line was overwritten right away.** `UpdateUI()` sets the line to
  the bet prompt (no hand) or the last hand's result, and the sell and reroll handlers
  call it after writing their message, so "Rerolled ...", "Not enough gold ..." and "Sold
  your wares ..." were never on screen (plan-t8 070630: the line read "Place your bet and
  draw!" after every press). They now go to `m_notice`, which `UpdateUI` shows until the
  next hand or bet. The reroll buttons are never disabled; the refusal is that line.
- **A low item level has a small modifier pool.** A rare mace at ilvl 3 rerolled to the
  same modifier it had (plan-t8 072725: token spent, item unchanged), and the same few
  modifier ids came up across runs. A reroll now rolls up to 8 times for a set the item
  didn't have.
- **GameLab's `widgets` dump can't read a button's caption.** `ScalableSpriteButtonWidget`
  text is a `BitmapString`; only `TextWidget.m_str` is dumped. The dump now also gives
  `enabled` for `AInteractableWidget`s.
- **GameLab `pathfind` answers `nodes: 0` both for "no path" and for some straight lines.**
  A chest at +90,0 from the Bandit Keep start answered 0 in one run and 2 in the next, and
  opened both times. `plan_checks.chest_spot` prefers `nodes > 0` spots.
- **Bot timing.** The weapon swap has a 1 s cooldown, so a check that presses X again
  sooner sees nothing (072156). A posted console line once arrived as "`hwp bag" (stray
  backtick) and did nothing; `plan_checks.hwp(..., until=)` resends once when the reply
  doesn't come. The Bandit Keep's bandits killed the player during the third chest, so the
  chest checks `cull` first.
- **A log line over 16 KB looks fatal.** The game exited with 0xE06D7363 right after printing
  a 16,401-char `widgets` reply (plan-t8 074605); no earlier reply was over 14,596. Assumed
  from that one case, not reproduced. GameLab's `Emit` now replaces a reply over 15,000 chars
  with a short failure that keeps its id, and `widgets` stops at 13,000 chars of nodes.
- **A tabbed window's open tab is its own window object.** `PlayerMenu`, `GuildHall`,
  `WindowOptionsMenu` and `CreateCharacterWindow` keep their tabs in a `MenuTabSystem`; each
  `MenuTab` is an `AWindowObject` whose widget tree isn't under the window's, and its own
  `m_tabSystem` is the one it sits in. `widgets` now dumps the open tab as a root named
  `PlayerMenu:PlayerMenuCharacterTab`, which is where the gear and alt-weapon slots are.
- **A locked chest is not usable without its key.** Vanilla `Chest.CanUse` is false while
  `GetKeys(m_key) <= 0`, so a use attempt finds the chest as the top usable but can't use it
  (the Pilot reports "top usable is not the target"). With the key it opens (plan-t8 081413).
- **open-chest and open-chest-minimized fail before and after this session's probe changes**
  (081200 with the old probe): the "f" key press doesn't open the spawned cache. Those are
  GameLab self-tests of real key input, not HWP features; not traced.
- **`WindowManager.CloseWindow` doesn't set `m_closing`; `Back()` / Escape does.** An NPC
  window (`AShopContent.IsDone()`) only counts as done once `m_window.m_closing` is set, and
  vanilla `NPCSharedBehavior.Use` closes the open window instead of interacting while
  `m_current` is set. So after an HWP window closed itself with `CloseWindow(this)`, the next
  use of that NPC or object did nothing: planting at a farm plot then using it again to water
  needed two uses (plan-t9, 2026-10-18 morning). Seven HWP windows close themselves (farm,
  pet bowl, pet dye, fishing, pirate, pet vendor, last-stats board); each now sets
  `m_closing = true` first. The watering check passes on the first use since.
- **`Town::Ours` alone can be fooled by an id reused for another HWP unit.** After a town
  rebuild, the gold pet vendor's old id came back as a different `/hwp` unit, so "still
  ours" was true and the vendor wasn't spawned again (plan-t10, fixed). `HWP::Town::Is(u,
  unitPath)` also compares the producer; the vendor, well, bowl and pirate checks use it.
  mod-town-rebuild and plan-t10 pass with it (090120, 090404).
- **Re-running `import_hoh1.py pets` put the HoH1 pets back on the vanilla classes.** The
  importer wrote `MiniPetWalking`/`MiniPetFlying`, and only `make_pet_dyes.py` (run by
  doctor) rewrote them to the HWP classes. After a re-import at 04:06 all 22 HoH1 pet units
  were vanilla again: no pickup toggles (vanilla always passes 319), no Fetch, skills,
  dyes or puzzle-room waiting. `gl near` showed `behavior: MiniPetWalking`, and the Elf
  Imp fetched gold with Gold off (plan-t9 090855-091950). Earlier "off" passes were drops
  the pet happened not to reach. The importer now applies the pets module's `class_swaps`
  itself, and `make_pet_dyes.py --verify` (doctor) reports any HoH1 unit still on a
  vanilla class. plan-t9 092312: `HWPMiniPetWalking`, Gold off leaves the drop, on fetches it.
- **A gold drop the pathfinder reaches can still be one the pet won't fetch.** A drop at
  (150, 0) from the Bandit Keep start stayed put while (Â±106, 106) and (0, 150) were
  fetched. `plan_checks.gold_drop` now wants a near-straight path (length â‰¤ 1.25 Ã— the
  distance), tries the diagonals first, and moves to the next direction when a drop isn't
  fetched within 8 s.
- **`Material::DropMaterial(type, amount, pos, shared, dropAnim)`** gives a pickup that
  carries its amount. `gl spawn items/materials/gold.unit` gives one worth 0 (its behaviour
  is never `Initialize`d). GameLab's new `drop` verb uses DropMaterial with no drop animation.
- **`array.sort(callback)` on an empty array throws "Index out of bounds"** (reported on
  the sort line). `MissionShopContent.GetItems` sorts its missions, and
  `MissionDef::FetchMissionsFromSet` returns none while the set's conditionals fail (the
  campaign set needs `mission_story_intro_find_npcs`, unset on a fresh character), so using
  the town portal threw before any window opened (plan-t11 094100). `HWPCampaignShopContent`
  says the portal is dormant instead and sorts only lists longer than one. plan-t11 094708:
  dormant first, then two missions after `cht_set_flag mission_story_intro_find_npcs 1 0`.
- **Escape with no window open opens the pause menu**, and a paused game ignores the next
  steps (the wave statue run sat in the pause menu after a failed portal use). Bots only
  press Escape when `state.window` is set.
- **The game carries a player's summons through a floor change** (with their HP): the
  record keeps each summon's `SaveUnit` data and `Player`'s constructor produces them on
  the new floor. GameLab probe-summons-off 095747: with mods/summons off, 2 damaged
  crusaders came through. The summons module produced its own snapshot on top, so 2 went
  in and 3 came out (plan-t12 095531). It now produces only what is missing per kind.
  Call Crusaders is a passive skill: below its cap it summons one about 1 s after a level
  loads (town too) and at once when its 15 s timer has already run out.
- **Kills without a killer run no kill hooks.** `cht_killall` (and `hwp killall`) calls
  `Kill(null, 0)`; only `Kill(player, ...)` reaches `OnDeath` -> `KilledActor` ->
  `PlayerKilledActor`, so key drops, XP and kill stats need the player as the killer
  (GameLab `kill <r> <filter> me`). Elites are their own units (`bandit_brute_elite.unit`
  etc., tag `elite`), not a modifier on normal ones; a Bandit Keep floor 1 had none (probe-keys
  102702). Boss floors spawn the boss from an encounter, so it isn't there on arrival.
- **A `gl` line typed while the next level preloads can find the probe's verb registry
  null** (Script exception at Probe.as `RunVerb`, probe-keys2 103121, during a Dark Citadel
  load). ConsoleGl now catches it and fails the command so the caller polls again.
- **Combo needs a combo skill.** `PlayerStats.ComboCountMax` is 0 until a combo skill
  (`combo_kills` / `combo_dash` / `combo_parry`, tier 1, cost 0) is picked through
  `SkillUp(id, true)`; until then `Player.GiveCombo` does nothing.

## Skill aim follows the mouse after the emulated input ends (2026-10-18)
- `gl input` sets `GameInput.AimDir` only while held. A skill with `update-aim 0 N` keeps
  re-reading the aim until N ms; released earlier, the aim falls back to the real mouse
  cursor, and the round flies there. The firearms aimed shot (castpoint 420) missed every
  target with a 60-300 ms press and hit three brutes in a line with a 500 ms hold
  (plan-t14 20261018-114725). Verified.
- One `gl` command per ~0.3 s: three spawns plus a shot gave the brutes time to walk in and
  steer around each other; `gl multi` puts them in one frame. Verified.
- `cht_plr_hidden` only hides the player unit; enemies still aggro. Goblin totems took no
  projectile hits. Verified (plan-t14 runs 111904, 113007).
- Player mana costs: `Player.UsePoints` takes flat cost x `GetModifiers().SkillCostMul` off a
  float mana; `CurrentMana()` truncates, so integer read-backs alternate 1/0 for a 1-mana
  shot under regen. The probe now reports `manaExact` and `manaCostMul`. Verified.

## Enchanter assumes quality-matching mods (2026-10-18)
- `Town/EquipmentEnchantShopContent.as`: the Enchant view (`EnchantEquipmentWindow.Refresh`)
  shows `modifier-1` for quality >= Uncommon and `modifier-2` for Rare, and reads
  `mods[GetCurrEncSlotIdx(shop, 0|1)]` for their text; the list entries and the `modify`
  func index the same way. `GetCurrEncSlotIdx` looks for a Common-quality mod (slot 0) or a
  Rare one / a second Common one (slot 1) and returns -1 when there is none, so an
  uncommon or rare item without its modifiers throws "Index out of bounds" (inside a
  `gl pressin` the probe reports `exception in verb 'pressin'` and the heartbeat's
  exceptions count rises; no "Script exception" line). Vanilla items always have them:
  `Generator.GenerateItemMods` gives `EquipmentModifiersPerQuality` (0 / 1 / 2 / 3 / 4)
  mods, the first from the Common pool (no vanilla mod is Uncommon quality). Fishing built
  fish items directly with none; fixed by rolling them at the catch. Verified for the
  crash (plan-fishing-a 20261018-121447: fresh Salmon, heartbeat exceptions 0 -> 1); the
  fix not yet run.
- The Enchant list only shows modifiers whose blueprint the town owns
  (`GetItems`: `m_blueprintHash != 0 && !HasBlueprint` skips it). Every mod in
  `tweak/items/modifiers_equipment*.sval` has one (`blueprint` defaults true), so a
  fresh town lists none for any item ("Num item mods: 8" printed, 0 shown). GameLab:
  `cht_add_all_blueprints` (cheat). Verified (same run).
- `Generator.ModifyItem` (the enchanter's Upgrade) calls `GenerateItemMods`, which keeps
  `mods[n]` only when its quality is `IndexToQuality(n + 2)` (Uncommon for the first);
  the first mod is always Common quality, so an upgrade rerolls every modifier.
  From source; assumed.

## Three skill buttons; extra skill keys (2026-10-18)
- **The engine has only Skill1-3.** `GameInput` exposes `Skill1`, `Skill2`, `Skill3`
  (`hwr2_api_strings.txt` has no `Skill4`; the editor stub `system/engine.as` lists one, but
  it is stale). `PlayerTargetingHelper.GetSkillInput` (PlayerTargetingHelper.as:713-750)
  counts the non-passive `Spell` skills from `m_skills[1]` and returns `Skill3` for the 3rd
  and every later one, and `CheckUseSkill` (515) activates every skill whose button is
  Pressed, so a 4th active fires together with the 3rd. Verified in game by the main
  session (GameLab, firearms and classes plans, 2026-10-18). Vanilla keyboard defaults
  (`res/controls_default.cfg`): Skill1 = 1, Q, mouse 4; Skill2 = 2, E, mouse 5; Skill3 = 3, V;
  free digits 4-0. Gamepad: RB, LB, Y. `RadialMenuController` has a skill wheel
  (`ExpandPlayerSkill` -> `TryUseSkill`), but `RadialMenu` only adds emotes and the ping, so
  a gamepad has no way to a 4th active; the extra keys are keyboard only. From source.
- **Fix (core `SkillKeys.as`):** `Player.m_targetHelper` is a public `PlayerTargetingHelper@`
  and script methods are virtual, so core swaps the local player's helper for a subclass,
  `HWPSkillKeysHelper`, from a module `UpdateFrame` (only when no targeting is open). Its
  `GetSkillInput` override takes the vanilla answer and, for the 4th-6th active, rewrites
  `Down` / `Pressed` / `Released` of that `ButtonState` copy from a raw-key poll
  (`Platform::IsKeyDown`, scancodes from the Plus tab, default 4/5/6), sampled once per
  player frame in an `Update` override. Every other path (targeting modes, input buffer,
  `GetSkillCanceledInput`, quickcast) is vanilla and reads the new keys through the
  override. Assumed until measured: a `ButtonState` local copy is writable
  (gamelab-hands already writes `gi.Skill3.Down`, verified) and `Base::Method()` calls from an
  override compile here as they do for HWP widgets.
- **HUD:** `HUDPlayer` (player_info.gui) has backgrounds for 2-4 skills. Core replaces it in
  `HUDConstructor` with `HWPSkillKeysHUDPlayer`, which widens the 4-skill group in place
  (a `skill-mid` sprite and a `skill-slot` rect per extra skill, end cap moved 31 px) before
  the vanilla `RefreshSkills`, then writes the key name into the extra skills' unused
  `binding` text, moved above the slot. Assumed until a screenshot.
- **Subclass picker** (`Town/SubclassPickShopContent.as:96-102`) shows `m_skillDefs[len-2]` as
  the spec's active and `[len-1]` as its passive. Sniper (snipe, flashbang, decoy) and
  Demolitions (tube, rpg, jetpack) have three actives, so the picker shows flashbang / rpg as
  "active" and decoy / jetpack as "passive", and never snipe / tube. Display only; from source.
  Fixed in core (`HWP/Core/SubclassPick.as`): no window hook exists (`OpenShopWindow` adds the
  window straight to the `WindowManager`) and the shop content class is named in the vanilla
  NPC unit, so the open vanilla window is patched in place. Module `UpdateFrame` runs after
  `BaseGameMode.UpdateFrame`'s window-manager update, paused or not
  (`AGameplayGameMode.as:319/333`), so the patch lands before that frame is drawn. The row
  shows the spec's own defs (not in the parent class), actives then passives, each labelled
  by type, spread over up to four slots (copies of
  slot 0, ids `hwp-pick-name<i>` / `hwp-pick-skill<i>`, labels `hwp-pick-label<i>`). It
  relays out when the shown class changes or when `SetCurrSubclass` rewrites slots 0/1 (on
  a pick), seen as a skill id change. Vanilla specs (one active + one passive at the end)
  look exactly as before. Gotcha: `Widget.CloneInto` value-copies the fields, so a cloned
  `TextWidget` shares the original's `BitmapString`, and its `SetText` would `Cleanup()` the
  original's text; the copy's `m_text` is nulled first (same for `SkillWidget.m_cost`).
  Assumed until a run: the layout and the label spacing (105 px for three slots).
- **A def's type does not say passive.** `PlayerSkillDef` turns an untyped def into `Spell`
  (`PlayerClass.as:91-92`), so every class skill def, passives included, has `m_type` 4
  (measured: `gl classskills hwp_priest_hoh1` gave Last Rites type 4, run
  20261018-125750-plan-classesb-b). Passive is the skill's `GetTargetingMode()` ==
  `TargetingMode::Passive` (the default of `Skill.as:83`, which `PassiveSkill` keeps), the
  test `GetSkillInput` and `HUDPlayer` make: those skills get no button (`gl skills` button
  ""). The picker row and `gl classskills` (`mode`, `passive`) classify by a temp skill
  built as `MakeSkillTemp` builds one. The vanilla row's labels are static gui text
  (Active under slot 0, Passive under slot 1); a first version of the fix set them from
  `m_type` and so labelled every passive Active, the vanilla specs' included.
- **GameLab:** `gl input` takes `hwp_skill4`..`hwp_skill6`; gamelab-hands writes the held
  ones to `GlobalCache` `hwp_skillkeys_held` ("4,5") and core's poll ORs them in (no shared
  symbol, so hands still loads without core). `gl skills` / `gl skillbar` report the
  extra key once the helper is installed (`Reflect::GetTypeName` of `m_targetHelper`).

## Test-plan rounds 2-6 (2026-10-18)

- **`ParseColorRGBA` returns linear colour.** A dye's sval hex (sRGB) comes back
  linearised, so writing `m_colors[i]` straight into a `\c` text code shows it darker
  (Midnight 222270 showed as 040429). `PetDye.Hex2` encodes back to sRGB (measured: the
  round trip gives the authored hex, plan-pets-a 20261018-141404).
- **HoH1 level script rows are `[type, id, pos, Enabled, TriggerTimes, ExecuteOnStart, ...]`.**
  Checked against vanilla HoH2 `boss_arista.lvl` (index 3 true on nearly every script,
  index 5 only on PlayMusic). `hoh1_convert.py` used to clear index 3 on level exits,
  which disabled both Battlements 1 exits and boss_archives exit 4949. The rule now
  clears index 5 (no HoH1 exit sets it). Re-import the HoH1 levels to pick this up.
- **HoH1 `SpawnEnemyGroup` is how the Battlements get their enemies** (53 points on floor
  1, 60 on floor 2; the levels place none). HoH1 called the generator's
  `EnemyPlacement.PlaceGroup`; the port now spawns `int(2*PI*Radius/40*0.5)` ice trolls
  plus one shaman per group at weight 0.8 (measured: 19 trolls, 4 shamans on floor 1,
  plan-runs-d 20261018-141935). The ice trolls are on the NG+ map too (below).
- **The Warden's bomb fan and the Vampire Lord's Bat Spray are NG+ attacks.** The base
  units leave them out (warden.unit defines NORMAL and the fan is `%if !NORMAL`;
  vampire.unit has `BATCHARGES 0`), and HoH1 swaps each boss for a tier copy by NG+ level
  (`tweak/dungeons/unitmap_base.sval`: `_t2` at NG+1, `_t3` at 3, `_t4` at 5, `_t5` at 10;
  warden_t2 sets `WHIRLBOMBS 4`, vampire_t2..t5 1/3/5/7 bat charges). The Golem and the
  three Wraiths get the same swap. (An earlier version of this note called the attacks off
  at any NG: wrong, the tier files were missed.)
- **HoH1's NG+ swap is in its spawners, and the port does it the same way (2026-10-18).**
  HoH1 `UnitMap::Replace` runs inside SpawnUnit, SpawnUnitWithEffect, SpawnDropUnit and
  EnemyPlacement, not on placed units; every mapped unit in our levels comes from the first
  three (76 SpawnUnit, 20 SpawnDropUnit, 9 SpawnUnitWithEffect references). `import_hoh1.py
  campaign` now imports the tier copies of the 21 mapped units the levels reach and writes
  the map, without HoH1's loader, to `hoh1/tweak/hwp_unitmap.sval`;
  `HWP/Campaign/HoH1/UnitMap.as` rewrites those scripts' `UnitType` once per level by
  `g_ngp`, the thresholds HoH1 uses. Verified, plan-runs-ng 20261018-171057: NG+1 spawns
  warden_t2, whose whirlwind threw 80 bombs and whose ballista shot; NG+2 spawns
  vampire_t2, whose Bat Spray (needs NG+2, under 20% health, within 120 px; HoH2's
  conditionals handle `ngp`) fired 11 bats. GameLab's `mission` verb takes an `ngp`.
- **HoH2's `CompositeActorBurstSkill` never fires without an `anim-begin`.** HoH2 added
  `if (m_restrictions.AttemptUse()) { cooldown; return; }` to the no-begin path, and
  AttemptUse is true unless the fail-chance roll hits, so the burst is skipped every time
  (HoH1's version has no such check). Vanilla's two burst skills both have an anim-begin;
  HoH1's six (ice troll melee, ice elemental ranged, both ballista towers, the big arrow
  turret, the Warden's NG+ club and ballista) do not, so none of them attacked. The import
  maps them to `HoH1BurstSkill`, which inverts the fail chance when there is no begin
  anim. Verified: warden_t2 clubs and shoots (plan-runs-ng 20261018-171057, 'attack-2' and
  'shoot-4' scenes); plan-runs-b and plan-runs-d still pass. A burst skill also restarts
  its cooldown at every check out of range, so a fast boss that closes in rarely shoots
  (HoH1 does the same).
- **The firearms decoy taunts through `AlertActors make-aggro`**: `SetTarget(decoy, -1,
  true)`, and aggro < 0 always replaces the target unless the enemy is mid-attack
  (`CompositeActorBehavior.SetTarget`). Measured: all three brutes targeted it and two
  beat it to 19 % hp (plan-firearms-a 20261018-140742). A first failure was the test:
  brutes spawned behind a wall never saw anything.
- **`deploy.py modded-prod` never rebuilds `dist/HammerwatchPlus-All.bin`** (it calls
  build.py with `--no-all` and a module list). Copying the All bin after a deploy shipped
  the 2026-10-18 02:20 build until 17:20 that day; run `tools/build.py` (no arguments, no
  `--with-local`) first, then copy.
- **GameLab gotchas:**
  - A `[GL]` line over 15000 chars is dropped (Json.as EMIT_MAX). `trail` now sends its
    report in parts ("part"/"parts") and keeps up to 128 units; the NG+1 Warden's bombs
    overflowed both the old single event and the old 32-unit cap.
  - `e_cheats` is per process: after a scenario's `restart` step every `cht_*` command
    is refused ("can only be executed with e_cheats = 1") until it is set again.
  - When the console misses a line, the typed characters and Enter go to the game as
    hotkeys and can close an open menu; bots that use a window reopen it and retry.
  - `use npc_dyer` needs the town flag `mission_story_unlocked_dyer`; without it the
    unit's conditionals destroy a spawned dyer.
  - The Three Councilors' scythe casts whenever the player is within 100 px and then
    stands still; a node-to-node test keeps the player away from it.

## Pet follow, cat targets, Morale foes (2026-10-18)

- **Vanilla walking pets idle inside `range-idle` (100 px) and only chase past the
  `leash-range` (350 px).** An Idle pet whose pathfind fails picks a new idle target and
  never falls back to a straight walk (only `MovingToPlayer` does, and a failed search in
  that state puts the pet on the owner). PetWait parks the pet on the owner's last
  puzzle-free spot, often a corner of their path against a wall, where the pet's own
  search can fail: after the wait it stood 200 px off for 9 s (plan-pets-b
  20261018-144852). `PetWait::Rejoin` now sends it off in `MovingToPlayer` when a wait or
  a candle hover ends. Verified over 8 later pets-b runs.
- **The Gold Collector cat took the nearest pickup even when unreachable** and stood still
  on it, hiding every other pickup. Reproduced: gold dropped on a point with no route,
  nearer than the wood, and the old code never fetched the wood (pets-c 154346, 154624).
  A target it gets no closer to in 1.5 s is now skipped for 10 s (same decoy, 3/3 pass).
- **The farming wild plots are actors on another team** (`HWPLocalNPC`, `targetable
  false`). Morale counted any live other-team actor as combat, so a plot near the owner
  kept it off (pets-b 155331; reproduced with a plot spawned 70 px off, 160733). Morale
  and Stun now take only targetable, live, non-hazard actors within the radius
  (`Pets::Foe`, the same filter as vanilla `RandomEnemyApplyEffects`).
- **GameLab:** an object spawned on the player is gone at once (the smash pot landed on
  the player when the pet stood 24 px to its left); `pathfind ... nodes 0` does not always
  mean the cat cannot get there.
- **GameLab, unexplained:** a `teleport` onto the onion field's left groove (x -374) is
  followed by about 1.5 s of movement by (+52, -112) from every start point on it, with no
  pilot intent running and nothing in our scripts moving the player. The farming bot now
  tries the groove's plot units until a stand holds (plan-farming-a 163358, 163815,
  164143). Not seen with a walking player; not explained.

## Review fixes after the NG+ port (2026-10-18)

A /code-review xhigh on the work since 28b14c8 gave 15 findings, all fixed:

- **A reloaded town reuses unit ids, so a list of town units can point at another
  unit.** `HWP::Town::Units` keeps each unit's producer from when it was added, and
  `Live(i)` checks that the unit still has it. It replaces bare `Ours()` checks in the
  map markers, farming's plot visuals and fishing's traps. `Kept.Due` and `Placeable`
  accept a unit with no producer (a prefab child holding the id) without a null deref.
- **The pet bowl's `Kept` was `Set` every frame,** so it took on whatever unit held the
  id and `Due` never fired. It is now set only when `SpawnBowl` makes a new unit.
- **`Kept.Set` of an invalid unit** (the unit file is missing) now marks it failed. `Due`
  stays quiet until `Reset`, so the board isn't respawned and logged every 500 ms. The
  pet vendor has the same flag.
- **NG+ tiers:** `SpawnEnemyGroup` (the troll groups) now goes through
  `HoH1::TierFor` like the other spawners. NG+ is rounded with `int(g_ngp + 0.5f)`, as the
  game rounds it.
- **`Spawner::IsSpawnable` rejected `hoh1/actors/...`,** so strongboxes and abyss
  cracks on HoH1 floors found no pack members. The `hoh1/` prefix is now stripped before
  the checks.
- **Gold Collector cat:** moving more than 4 px also counts as progress. A path around
  a wall leads away from the target for a while, and the old check (distance only)
  skipped targets the cat was reaching.
- **Wave statue spot:** the clear-spot check ignores actors, pets and pickups. They move
  around, so each machine could pick a different spot.
- **`Market::Migrate`** marks worn items dirty and calls `SyncEquipment` when it rolls
  their modifiers. Fishing remembers a fish's signature only when the fish goes into the
  bag or is dropped for you.
- **Extra skill keys:** rebinding sets the key's held state from the keyboard, so there
  is no phantom Released.
- **GameLab:** `Emit` reads a too-long reply's id up to its closing quote, since an id
  may hold a comma. The `cursor` verb's local is renamed off `set`. `docs/generated/verbs.md` is regenerated.

- Verified in GameLab after the fixes (20261018): mod-all 175043, mod-core 175056,
  mod-wavemode 175108, mod-goldpet 175121, mod-fishing 175133, plan-pets-a 175146,
  plan-pets-c 175727, plan-farming-a 175932, plan-farming-b 180259, plan-fishing-a 180605,
  plan-fishing-d 180735, plan-runs-ng 183037, plan-runs-d 183341, plan-pets-b 183535,
  plan-runs-b 183829. Two first tries failed on bot geometry, not on the fixes, and passed
  on retry: in pets-b 175413 the pet followed (2.5 px off) but no clear 150 px walk was
  found; in runs-b 183228 every spike hit the player or timed out before a wall.
- **Trinket map web app** (https://claude.ai/artifact/5BP7XozLjkK9N445LKCYw9, built from
  scratchpad files outside the repo) was reviewed too. Its data was clean: no duplicate ids,
  set items all resolve, and every grouping set exists. Four page bugs were fixed and checked
  in jsdom against the old build. (1) Another viewer's verdicts were dropped while you typed
  a note. (2) Two quick edits lost the first one. (3) A partial saved filter in localStorage
  left the page empty. (4) Without the shared store, the verdict dropdown dropped changes
  silently. Orb of Restoration is now flagged as flat (+10 mana regen).
- **Trinket map, second review** (`/code-review xhigh`, 15 findings, all fixed; page version 3).
  Verdict writes now run one at a time per trinket, so a Reset can no longer race a change.
  A change that fails to save is rolled back instead of staying on screen. Live updates
  wait while a pointer is down or a note is being typed, and focus returns to the rebuilt
  control. Saved filters accept only known keys. Notes are capped at 2000 characters and
  flattened to one line in the copied to-do. A failed copy is reported. The "Note added" label
  shows only when there is a note. Three HoH1 set pieces with no HoH2 trinket (Circlet of
  Willpower, Wizard's Wand, Steady Greaves) now sit under their HoH1 set, not under
  "Missing, no set". Markham's Amulet/Mace/Wand, Decaying Hand and Pickled Eye are now
  flagged flat (52 HoH2 trinkets with flat values). The lang files now decode strictly
  (no U+FFFD patching), with identical output. 43 jsdom checks pass on the new build.

## Firearms clip and guns (2026-10-18)

Built the firearms clip, the reload rework, the rifle rework and the pistols
(`mods/firearms/README.md`, design in `docs/design/firearms.md`). Facts found on the way:

- **An item's `ModifyStack` never applies; a buff's does.** `PlayerRecord.RefreshModifiers`
  runs `modList.ModifyStacks(player)` (PlayerRecord.as:1886) after buffs, stacks and skills
  are in the list but before the equipment loop. A gun therefore grants a marker buff
  (`Modifiers::Buff`, freq 250) that carries the `add-max`. Verified: the rifle clip reads
  30/30 and the pistols 12, 24 dual (GameLab `plan-firearms-guns`, 20261018-181338).
- **`ActorBuffStacked` keeps the def it was built with** (ActorBuff.as:466). The modified
  def must exist before the first stack is made. The Reload skill carries a
  `ModifyStack add-max 0 0` for that.
- **Lose-effects at 0 stacks run at intensity 0, and `AddStacks.Apply` returns false at
  intensity â‰¤ 0** (AddStacks.as:59). Before the fix, an empty clip never started its reload.
  An effect-list dict `<vec2 name="intensity-set">1 1</vec2>` placed first fixes it
  (verified, `plan-t14`).
- **`conditionals` is an OR of groups; the tokens of one `conditional` array are ANDed**
  (Conditional.as:770-795, `CheckConditionals` returns true on the first passing group).
  A two-group "has marker" + "clip ge 1" gate fired whatever the marker said: 4 rounds a
  cycle instead of 2. Flattened into one array, it measures 2.
- **Dash restarts a stack timer.** A `TriggerEffect` with `trigger: dash` on the
  Reloading buff adds a stack at max. With `add-reset` that restarts the 1.6 s timer.
  Measured: refill 1.75 s without a dodge, 2.92 s with a dodge 0.9 s in (`plan-t14`).
- **`dbg_cht_ignore_equipment_requirements` doesn't survive a level load.** The cvar
  still reads 1, but the script global it sets (`g_dbg_ignore_equipment_requirements`,
  EquippedItems.as:1) is back to false, so `equip` refused a shield. Set it after the level
  loads, 0 then 1 so the callback runs (verified: set at scenario start, it refused;
  set this way on the floor, it took).
- **`equip <id> 1` gave GenerateItem null for `offhand_lantern_01`.** Pass the quality
  by name (`common`), as the other checks do.
- **GameLab latency:** one `gl` call takes about 0.3 s. Clip checks hold the trigger
  briefly and poll; one-frame checks use `gl multi`.
- **Flaky checks, not regressions:** one t14 read of a no-dodge reload took 3.61 s
  (beside 1.75 s), so the check now compares medians of 3 trials. `plan-firearms-a/b`
  failed once on the decoy pull, the jetpack landing (22 px off, beside a wall) and one
  missed frag damage text. They had failed the same way before this work (13:09, 13:11,
  13:48 runs) and passed on rerun (20261018-182344, -182615).
- **Assumed, not measured:** the shot spread (only rounds were counted), how often the
  "cant" voice plays when holding fire on an empty clip, and how the clip's HUD icon looks.
- **Purple orbs are skill spheres** (Behaviors/SkillSphere.as, GUI/Menus/GiveSkillSphereMenu.as;
  read from source, not run). A sphere offers 3 picks from the `modifier-skills` of learned
  skills, each at its next level, and no two share a parent. A reroll costs Shadow Curse
  `min(100, ScaleShadowCurse(12 + 7 Ã— rerolls used))`. Across all 196 vanilla orbs the
  levels are Uncommon or Rare, never Epic (counted from the class data by the planner seed
  script). So a new orb only enters the pool once its parent skill is learned.
- **The class planner** (https://claude.ai/artifact/GUXggQqycAoQRiJ6G1Nwv3) now holds every
  vanilla class's kit and orbs, read from `gamecode/datatables`: 198 orbs, 499 orb levels and
  400 skill levels, each with its quality and `description-params` values. Each class also gets a draft
  4th spec with 2 orbs, all at status "idea". Nine skill files no class lists are cut content
  (see `docs/design/firearms.md`).
- **How orb levels read** (PlayerClass.as LoadParams and LoadSkillDescriptionParams, from
  source). A level with no `quality` takes the orb's own `quality` (default common), not the
  level before it. A `description-params` entry is `[key, (formatting bool), label, v1, v2â€¦]`.
  Level L shows `v[min(L, n) - 1]` (Modifications.as AppendSkillDesc). Two entries can share
  a key: the label list shows both, and the `%key%` in the text gets the last.

## Firearms specializations (2026-10-19)

Built the Marksman and Demolitionist specializations and the base kit's orbs from the
planner's records (`mods/firearms/README.md`). The two base passives are left to the owner.
Checks: `plan-firearms-a` 20261019-020024, `-b` 20261019-015752, `-orbs` 20261019-015546,
`-guns` 20261019-020328, `plan-t14` 20261019-020430, `mod-firearms` 20261019-020613, all PASS.

- **Textures must be power-of-two** (verified). A 216x24 icon atlas logged
  `[ERR] Texture sizes (216x24) should be power of two`, and the game then hung after script
  compile: no main menu, exit 1, no crash dump (run 20261019-010915). Padded to 256x128 and
  256x32, it passed (20261019-011513). `tools/generate/make_firearms_icons.py` pads every atlas.
- **Skill tag bits are below 31** (verified, the module logs them): `hwp_firearm` and
  `hwp_explosive` are bits 21 and 22 with the plan scenarios' mods, 18 and 19 with
  `mod-firearms`'s. The bit depends on which mods are loaded.
- **`castat` doesn't aim a skill with `update-aim`.** `PlayerSkillDirectional.Update`
  re-reads the player's aim every frame up to the castpoint, so the shot leaves along the
  idle aim. Run 20261019-013119: `castat` Snipe hit nothing; a held skill3 press hit the same
  dummy (106). With the aim held by `gl input` (no button), `castat` still missed
  (20261019-013510, cause not found). The bot presses the skill's button instead
  (`aimed_cast`). The same applies to a press shorter than the castpoint: the rifle's 80 ms
  castpoint against a 60 ms press sent the round the wrong way (Focus never rose).
- **A projectile thrown along a direction lands 100 out** (IProjectile.as:49-57: GetTargetPos
  is from + dir Ã— 100, which GroundBouncing `hit-target` flies to). Explosive Reload's
  magazine missed a dummy at 45 with its 48 radius; one at 100 is hit.
- **A round that stops at its first hit stops on anything between.** The old Snipe pierced
  6, the new one 0 without its orb. On one floor it hit nothing on a wall-free line, so the
  bot's `clear_dir` now also rejects a line with a `Breakable` or actor within 12 of it
  (gl `near`). The `shootproj` bisect (20261019-012906) showed the round itself was fine.
- **Over-Reload bug, fixed.** A perfect is judged when the Reload cast starts, while the clip
  is still empty, and the dry-clip clear removed the bonus on the next frame. Before: clip
  30/30 after a logged perfect; after: 36/36 (`-orbs` runs 014544 and 015016).
- **Shared unit regression, fixed.** Assault's Stun Grenade fired `grenade_stun.unit`, which
  had become the Frag Stun orb's include and lost its damage. The Frag orb now has
  `grenade_frag_stun.unit` and Assault's file is back as it was (`-b` PASS).
- **Timing in checks:** a level 1 stun lasts 1 s from the landing, about 0.8 s after the throw.
  Reading the dummy's buffs from about 1.5 s saw nothing; watching from 0.2 s sees stun and
  slow.
- **New verb** `gl orb <orbId> [times|down]`: the skill sphere's `SkillTempUp` /
  `SkillTempDown` (Verbs_firearms.as). `SkillTempUp` ignores `blocked-by-skills`, so the bot
  takes each grenade orb back down before the next one.
- **Interpretations to confirm with the owner** (the planner left these open):
  - The rocket costs 6 mana, no rounds.
  - Quad means 4 missiles in quick succession at a fraction of the damage and radius.
  - Over-Reload on a manual Reload (owner, 2026-10-19): see the follow-up below.
  - Headshot keys on a global "next hit" flag set by the Snipe round.
  - Elemental Shrapnel is a custom stat that every explosive reads, but not the magazine:
    penetration scales with intensity, and the magazine's intensity is its round count.
  - Ordinance Hoarder: cooldowns run 1/(1+x) faster. It banks a charge per full cooldown
    while the skill is ready.
  - Gas is ignited by fire.
  - The Stun grenade stuns and slows (bosses immune to stun are still slowed).
  - Overpacked's planner record repeats an uncommon level.
  - Magic Missile reuses the ice and fire effects; there is no blue-fire asset.
  - Dual pistols throw the two magazines one after the other (owner, 2026-10-19), half
    the rounds each.
  - The old doctrine skill files (flashbang, decoy, tube, jetpack) stayed on disk, unlisted.
    Removed after the review below.
- **Assumed, not measured:** how Focus and Hoarder charges look on the HUD, and how the
  Over-Reload ring reads at a glance (only its log lines were checked).

### Follow-up: manual Over-Reload, dual magazine throw (2026-10-19)
The owner asked for Over-Reload on a manual Reload too, capped at what a perfect reload of an
empty clip gives, and for dual pistols to throw their magazines one after the other.
- **Manual Over-Reload.** A Reload cast that starts outside the automatic reload is itself the
  timed reload: a 200 ms window in the second half of its castpoint (550 ms), on the same
  ring. A second press inside it is perfect and jumps the cast to its castpoint
  (`m_castingT = m_castpoint - 1`, so the cast lands the next frame). A press outside it, or
  no second press, is not perfect and clears any bonus. The bonus buff replaces the one held,
  so the clip max stays magazine + 6/9/12 (measured: 36/36 after two perfects in a row).
- **A press during a cast never reaches the skill** (`PlayerTargetingHelper.as`: an active
  skill returns before `Activate`). So the module reads the button itself:
  `Player.m_targetHelper.GetSkillInput(skill).Down`, edge-detected, since `Pressed` lasts one
  frame and gamelab-hands writes input from its own `UpdateFrame`. Verified: the bot's second
  `gl input ... skill1` lands as "manual perfect at 462/550 ms".
- **Fixed:** after Reload was pressed during the automatic reload, the ring reopened with a
  new window until the cast landed (the reloading stack drops at the castpoint, not at the
  cast's start). The window no longer opens while a Reload cast is under way.
- **Dual magazines in turn.** The Reload timeline has a second entry, `650 cast2`, holding
  a `HWPFirearmsThrowMag` with `second`. The cast throws the main hand's magazine and keeps
  the other half of the rounds per owner unit for it; the two land 8Â° either side of the aim.
  Measured gap: 99 ms (scene 26136 â†’ 26235 ms).
- Runs, all PASS: plan-firearms-orbs 20261019-091445 (new flags
  `explosive_reload_dual_in_turn`, `over_reload_manual_perfect`, `over_reload_capped`,
  `over_reload_plain_clears`), plan-t14 20261019-091715.
- **Pistol magazine 12 â†’ 10** (owner, 2026-10-19): `GunMarker glock_main/glock_off 10` in
  buffs_firearms.sval, so dual pistols share 20. plan-firearms-guns 20261019-095245 PASS
  (clip max 10 / 20 / 10, rifle 30); the planner's weapon records are updated to match.

### Code review fixes (2026-10-19, /code-review high on all the firearms work)
- **Over-Reload gave Explosive Reload a free magazine.** A perfect on the automatic reload
  topped the clip up two frames after the Reload cast started, so the magazine thrown at
  the castpoint held a full clip. Now every perfect jumps the cast to its castpoint
  (`OverReloadState.Perfect`), so the cast's list (the throw first) reads the clip before the
  top-up. New flag `over_reload_no_free_mag`: no magazine thrown by a perfect auto-reload
  with Explosive Reload on (plan-firearms-orbs 20261019-102349).
- **Critical Aim lost Focus on a blocked round.** `NewProjectile.HitUnit` destroys a round an
  actor's `BlockProjectile` stops without `OnHit`, so counting every hitless `OnDestroyed` as
  a miss wiped Focus. Focus is now lost only on `OnMiss` (range out) and `OnCollide` (a
  non-actor). **Ordering found in the fix:** a range-out runs `m_unit.Destroy()`, and so
  `OnDestroyed`, *before* the `OnMiss` loop (NewProjectile.Update), so `OnDestroyed` must not
  mark the round done. The first try did, and `focus_lost_on_miss` failed (run
  20261019-101136); fixed, PASS 20261019-101525.
- **The Over-Reload bonus expired after 120 s.** A buff always counts down (ActorBuff.Update
  `m_duration -= dt`), so `perfect_reload_N` now lasts 2 000 000 000 ms (about 23 days).
- The per-frame ClearPerfect on an empty clip is gone: the clip's lose-effects already remove
  the bonus (`over_reload_lost_when_dry` still PASS). Marker and skill ids are hashed once.
- `gl targets` reports `count` (all matches) and `truncated`, as CLAUDE.md asks.
- Bot: log waits read from a byte offset and sleep 20 ms between polls instead of re-reading
  the whole log in a busy loop; the automatic-reload press no longer subtracts the elapsed
  time twice; the frag test picks its second spot as far round as the open directions allow
  (the blast is 128, not 56); a duplicate dummy clear and a crash on an empty cost list fixed.
- **Removed** the unused Flashbang, Decoy, Jetpack and Grenade Tube skills, their units
  (`decoy.unit`, `grenade_flash.unit`, `tube_shell.unit`), lang strings and icon entries;
  `info.xml` describes the current specs. They remain in git history (a8d9803).
- Not changed: stack defs are still looked up by path each frame (cheap next to the buff
  scan that was removed).
- Runs, all PASS: mod-firearms 20261019-101106, plan-firearms-a 20261019-101525, -b
  20261019-102052, -orbs 20261019-102349, -guns 20261019-102615, plan-t14 20261019-102717.

## Re-pin to 25932569; firearms bullets and the clip across floors (2026-10-19)

- **Steam updated HoH2 to build 25932569.** Re-pinned at the owner's request
  (`tools/pin_build.py --reason`), `bootstrap.py --force`, then `bootstrap.py --record` to
  rewrite `gamelab/manifest.json` (the verify step fails on every changed tree until then),
  `env_link.py`. Doctor green; smoke null-payload 20261019-121048 and mod-firearms
  20261019-121105 PASS on the new build. Verified: `GameModeSpawnPlayer` unchanged
  (`AGameplayGameMode.as:1079`).
- **A texture that isn't a power of two hangs the boot.** A 6x6 `bullet.png` logged
  `Texture sizes (6x6) should be power of two` and the game never reached the main menu
  (look-firearms-anims 20261019-122919, `main menu never loaded`). 8x8 boots.
- **Effect params named `r`/`g`/`b` don't work as sprite colors.** `color-r="r"` rendered the
  slug cyan (red 0, look-firearms-anims 20261019-124336); renamed `colr`/`colg`/`colb`, brass
  as intended (20261019-124614). `tr`/`tg`/`tb` worked for the trail. A projectile passes
  params to its effect through the behavior's `effect-params` dict.
- **Player buff stacks carry across floors.** Going from floor 1 to 2 of `dark_citadel`
  (`hwp finishlevel`) the new player unit already held the clip's 25 stacks
  (mod-firearms-clip 20261019-124230: `clip kept 25/30 (had 25, level 2)`). So the old
  fill-on-every-spawn was a free reload per floor. The module now fills only in the village
  and on the first spawn of a run's first floor (`MissionManager::GetCurrentLevelNum() == 1`,
  `g_inTown`), else keeps the count.
- **The spawn hook missed a new character's town spawn.** After `gl char hwp_firearms` in
  town no fill was logged and the clip read 0/30 (look-firearms-anims 20261019-123319). A
  unit-id watch also missed it (the new unit took the old id, mod-firearms-clip
  20261019-123825); watching the `PlayerBase` handle plus the record's class id catches it
  (20261019-124230: `clip filled 30/30 (had 0, level town)`). Assumed, not measured: at the
  new unit's first frame the record still names the old class.
- **A failed `log_has`/`log_lacks` step doesn't stop a scenario**, and both scan the whole
  pass log, so `log_lacks` after an earlier legitimate match fails. A watch run's long
  `sleep` doesn't notice the game closing; stop the runner and `gamelab reset`.
- Instant shots: `PlayerSkillDirectional` fires timeline events at 0 ms on the first update
  (`PlayerSkillDirectional.as:88-97`); every gun's castpoint and first timeline entry are 0.
- Reload's mana cost is 0 in data and measured: `mana 60/60` before and after a Reload cast.
- **Sound events: names in the data aren't proof they exist.** Seven of 28 candidate firing
  sounds named in the game's own files did not resolve (`Resources::GetSoundEvent` returned
  null), every one an uppercase `event:/SFX/...` path (e.g. `SFX/Character/Classes/rogue/flashbang`,
  `SFX/UI/UI_Click`); the lowercase `event:/sfx/...` ones did (mod-firearms-sound
  20261019-125628, then all 28 after the swap in 20261019-125819). A mod can't add a sound
  (no FMOD banks in the unpack), so `hwp firearms sound` (cheat) plays the candidates as a
  three-shot burst in watch mode for picking by ear; lab mode is muted.
- **Assault's Stun Grenade removed.** The reworked Assault is Double Barrel Burst plus
  Adrenaline; the old stun grenade was still in the subclass list, a fourth active on the bar.
  plan-firearms-b 20261019-130113: Assault's actives are reload, frag and burst. Frag's Stun
  Grenade orb keeps the stun buffs and `grenade_stun_flash.unit`.
- **No pitch control for a sound.** `SoundInstance` exposes Play, PlayTracked, Stop,
  SetPosition, SetVolume, SetParameter, SetPaused, SetLooped and SetTimelinePosition, and
  nothing else (`gamecode/assets/hwr2_api_strings.txt`), so a mod can't pitch a game sound down.
  SetParameter only drives the parameters an event was authored with (assumed: none checked).
- **Gun sounds are the user's picks** from the game's banks (heard on a web page of the
  decoded samples): rifle and Burst `bandit_rogue_bomb_bounce`, pistols `grenade_bounce`,
  grenade launcher `grenade_throw`, sniper `ballista_shoot_hit`, launcher `fire_ball_cast` (Quad:
  `magic_missiles_cast` on each of its 4 timeline casts), rocket blasts `fire_ball_explode`,
  Fat Boy `fire_blast`, round hits `item_metal_small_2`. All resolve (mod-firearms-sound
  20261019-134648). Reload sounds are script (`Combat.as` ReloadSounds): `doors/unlock` when a
  reload starts (the reloading stack or a Reload cast short of its castpoint), then
  `buttons/lever_on` 250 ms before it ends, held back while an Over-Reload window is still to
  come, or `buttons/lever_off` on a perfect reload and no lever on. Measured in
  plan-firearms-orbs 20261019-134726: every reload logged an unlock and then one lever, off for
  each of the 3 perfects, on for the misses and plain reloads, including Dodge Reload Skip.
- **More picks (2026-10-19, from the sound page):** EpiPen plays `rogue/grenade/grenade_fuse`,
  full for 1 s, faded to 0 by 2 s and stopped (`Combat.as` StartEpipenSound; the fuse runs 3.9 s);
  the Frag Grenade throws with `bandit_rogue_throw_bomb` (its old `throwing_knives_throw` is not
  in the bank's event list, so it was likely silent: assumed, from the list, not heard); placing
  a turret plays `ui/build`. The fade is measured: the hiss stopped at 2013 ms
  (plan-firearms-orbs2 20261019-205713). All three events are in the bank's event list; none was heard in game. Still Claude's picks, not the user's: the
  grenade, Explosive Reload and shell blasts, the incendiary fire, the frag bounce, the gas loop,
  the turret's shot (the rifle's sound).

## Firearms Engineer, Assault checks, the pistol arm (2026-10-19)

- **The Engineer subclass** (`hwp_firearms_engineer`): Deploy Turret (`engineer_turret.sval`,
  `Skills::PlayerSkillPosition`, a TargetAOE cast that spawns `units/turret.unit` where aimed)
  and My Turret! (`engineer_myturret.sval`, passive). The turret is `HWPFirearmsTurret`
  (`Turret.as`, a `PlayerOwnedActor`): it wears down over `decay` (30 s for the whole bar),
  and the owner within 10 m repairs it, raises its damage and feeds it elemental rounds
  (Elemental Belt-Feed), with a `turret_glow` buff as the look.
- **A summon reads its owner's skill binds through `-bind` keys.** `PlayerOwnedActor.FetchData`
  goes to the owner after `PrepareSkillFetchData(weaponInfo)` (the crusader's `hp-bind` does
  the same). Verified: the turret logged `100 hp`, `a shot every 600 ms` from Deploy Turret's
  binds (plan-firearms-b 20261019-144539).
- **One summon of a kind unless a modifier says more.** `Player.Update` resets
  `m_maxSummons = 1` for each unit producer every frame, then destroys the oldest above the
  cap. `Modifiers::ModifySummons` (`unit`, `add-max-num`) raises it: Second Turret keeps two,
  and a third placement replaces the oldest (plan-firearms-b 20261019-144539).
- **`CompositeActorBehavior.m_hp` is a fraction (0..1)**, and its `Damage()` calls
  `dmg.Attacker.DamageActor(this, dmg)`. `PlayerOwnedActorImpl.DamageActor` forwards to the
  player and skips the buff `DamageMul`, so the turret's boost scales its own damage in a
  `DamageActor` override.
- **`AnimationLoopType::Hold` at the end of a shot is the rest pose.** The wand shot
  (`attack_wand.anim`, 0.45 s, read from the ozz header) has the arm out on its first frame
  and down by its last. Holding the end looked the same as lowered (plan-firearms-arm
  20261019-143933 frames). `PlayAnimation3D` takes a trailing `animSpeedScale`, so the hold now
  replays the shot from its start at speed 0.0001: the arm stays up, and comes down by playing
  on at full speed (plan-firearms-arm 20261019-144417, the "arm held" and "arm lowered" frames differ:
  gun raised vs at the side). Assumed: the off-hand's `attack_offhand_handcrossbow.anim`
  (0.6 s) also starts arm-out; only the main hand was looked at.
- **The pistol arm comes down** 2.0 s after the last shot, at once on a dodge (logged
  `skill 1404514473`) or a reload (plan-firearms-arm 20261019-144417).
- **Bots: hold a press past the timeline.** Burst's second shell aims at 200 ms, where the
  press points; a 121 ms press sent it nowhere (plan-firearms-b 20261019-143401). The bot holds
  for max(castpoint, last timeline entry) + 120 ms. Deploy Turret's 50 mana regenerates at
  1.1/s, so the bot gives mana (`cht_give_mana`) between placements.
- **`actorbuffs` gives no name for a buff without one**; the turret glow is found as the
  300 ms buff.
- Assumed, not measured: 1 m = 16 px; the turret's base 100 hp, 0.6 of the rifle round's
  damage, armor 20 and 200 px range; NEAR = 10 m. Our Turret! (any player near) needs a
  second player and is not run.
- **Over-Reload is now +5/+10/+15 rounds** (the planner's numbers; it was +6/+9/+12). The
  bot still expected +6 and plan-firearms-orbs 20261019-145155 failed on 35/35; the game was
  right and the bot was fixed (plan-firearms-orbs 20261019-145513 PASS).
- Runs on this work: mod-firearms 20261019-144527, plan-firearms-a 20261019-144935 (the
  picker shows four doctrines), plan-firearms-b 20261019-144539 (Engineer, Assault: two
  shells at x1.2 within 80 px, Triple Barrel three, Dragon's Breath ground, a kill gives
  Adrenaline), plan-firearms-guns 20261019-145404, plan-firearms-arm 20261019-144417.
- Against a fresh planner dump after the user's orb-level changes: every
  firearms orb's level qualities match the svals (`orb_levels` check against a fresh
  dump), and Assault is Double Barrel Burst (2 shells, 200 each, +20..100% within
  5/5/7/7/10 m, 5/5/6/6/7 mana, 5 s) plus Adrenaline.

## Firearms reload rework, faster rounds, drops in the demo (2026-10-19)

- **The Reload cast is now the reload.** Before, it refilled at a 550 ms castpoint and the
  2 s cooldown came afterwards. The user wanted the whole recharge to pass before the refill,
  a dodge to cancel the reload, and no reload on a full mag. `fs_reload.sval` is now
  `HWPFirearmsReload` (Combat.as), a `PlayerSkillDirectional` subclass:
  - The castpoint is the level's recharge, 2000/1800/1600/1400/1200 ms.
  - Each upgrade sets castpoint, blocking, update-aim and timeline to match.
  - The cast list, Explosive Reload's throw and then the refill, lands at the castpoint;
    the dual Glocks' second magazine follows 100 ms later.
  - While the cast runs, `m_cooldownC` holds the time left, so the HUD icon sweeps over the
    reload. Any end of the cast sets it to 0.
- **Skill facts this rests on** (decompiled source):
  - `PlayerSkillDirectional.Deactivate` starts the cooldown only when the castpoint was
    reached, so a cancelled cast sets none.
  - `PlayerSkill.m_cooldown` is not clamped to the castpoint; `ActiveSkill.Initialize` is the
    one that does `max(castpoint, cooldown)`.
  - The dash has `ignore-blocking` (`players/attacks/dash.sval`).
    `PlayerTargetingHelper.CheckUseSkill` activates it, then `CancelOther` calls
    `Deactivate()` on every other active skill. That is how a dodge cancels the Reload cast.
  - `ActiveSkill.Activate` sets `m_castingC` (at least 1) before `CancelOther` runs. So when
    the Reload's `Deactivate` sees a casting skill of type Dash, the cancel came from a dodge.
  - Skill upgrades are per-level param layers (`PlayerClass.as`, `m_levelParams`).
- **Dodge rules:**
  - A dodge during a manual Reload cancels it and leaves the clip as it was.
  - With Dodge Reload Skip, the dodge runs the rest of the timeline (`m_timeline.Update(GetLength() + 1)`)
    and refills at once.
  - An empty clip's automatic reload (the `reloading` stack, 1.6 s) still restarts on a
    dodge. That is the planner's "if you are out of bullets, it will automatically start
    reloading again".
- **No Reload on a full clip:** `CanActivate` refuses when the clip is at its modified max,
  and plays the class's `cant` voice line.
  - It also refuses during the automatic reload unless Over-Reload is learned. Then the
    press is that reload's timing try. A missed try now ends the cast, because the full-length
    cast would outlast the automatic reload.
  - Assumed, not measured: cooldown reduction (`m_modCooldownMul`) no longer shortens the
    reload. Skill and cast speed do, because the castpoint is in skill time.
- **Bullets fly 2x as fast, same range.** Every gun round has its speed doubled and its ttl
  halved: rifle 52/240, pistol 44/180, sniper 64/300, turret 52/240, shotgun pellet 40/132,
  and the 24 elemental rounds through `%block Round`. Hits were checked at 50-90 px and by
  the turret (plan-firearms-a 20261019-152511, plan-firearms-b 20261019-152730 PASS).
- **The rounds have no trail now** (`tools/generate/make_bullet_art.py`). Missiles and the GL shell
  keep theirs.
- **Console item cheats can't give mod items.** `cht_spawn_specific_equipment` runs in the
  [menu] script context, where there is no player and the mod's BaseItems are not loaded.
  Character creation also resets `e_cheats`. The demo therefore turns cheats on after
  `wait_phase`. It drops every firearms gun with the new `gl dropitem <baseItemId> <quality> [dx dy]`
  verb (gamelab-hands, `Item::DropItem` on an `Equipment::Generator` item).
- **The earlier demo's setup silently did nothing:** level-up, materials and spare guns all
  ran with cheats off.
- **A castpoint of 0 skips the mana cost.** `PlayerSkillDirectional.Update` calls
  `UsePoints` only when `m_castingT` moves from below the castpoint to at or above it. A cast
  starts at 0, so with castpoint 0 that never happens, while the timeline still fires its
  entry at 0. The rifle launchers had been firing free since 68551d8 ("instant shots").
  - plan-t14's `launcher_costs_mana` caught it (20261019-153855 and 20261019-154500).
  - A probe with only the launcher kept mana at 60.000, both on HEAD and with the new work
    (probe-launcher 20261019-155204, 20261019-155045).
  - The launchers now use castpoint 1: 60.000 -> 56.436 after a press (probe-launcher 20261019-155332).
  - The other castpoint-0 firearms skills cost no mana.
- **Bot lesson:** a gl call sent right after an `hwp` console line can take about 3 s. The
  manual Dodge Reload Skip check now reads the clip max first, and passes on the game's
  `reload: dodge at N/M ms finishes it` line.

## One pistol for either hand, the reload icon, quiet held trigger (2026-10-19)

- **An item's slot is its base item's.** `Equipment::Item.GetSlot()` is `baseItem.slot`
  (Items/Equipment.as:145), and the bag click equips by that slot
  (EquipmentInventoryWidget.OnClick -> EquippedItems.Equip(item), EquippedItems.as:161-190).
  No slot means "either hand". So the off-hand pistols `hwp_glock_oh_0N` stay, as twins
  that never drop or sell: spawn-chance 0, ilvl 999-999 (GenerateBaseItem filters on ilvl,
  EquipmentGenerator.as:197), no `armory` tag. `gl equip` still makes them
  (Generator.GenerateItem skips both filters).
  - A bag click runs core's new `HWP::Bag::OnEquip` callbacks first (BagSlots.as,
    `HWPEquipmentInventoryWidget.OnClick`). Firearms swaps `item.baseItem` for the twin
    when the main hand is full and not two-handed and the off hand is free.
  - The swap is safe after Finalize. `GetModifiers` picks an item mod's main- or
    off-hand list from `baseItem.slot` on every call (Equipment.as:147-161), and
    `ItemModifier` loads both lists for any handed mod (Equipment.as:540-551).
  - Back in the bag, a twin turns into the main-hand pistol (Pistols.as, 4 times a
    second). That covers an unequip and a two-hander bumping it off.
  - Verified: mod-firearms-pistols 20261019-162530. Two pistols clicked in the bag went
    rifle -> main hand -> off hand (`hwp_attack_glock` + `_off`). Unequipped, the off-hand
    one came back as `hwp_glock_mh_01` and went back on the off hand.
- **Equipping is a menu accept on the bag slot.** The Equip hint isn't clickable
  (`navbar` clickable `[true,false,...]`). A bot hovers `equipment-inventory <i>` and
  posts Enter. A slot's index is its place in `EquipmentInventory.m_items`, and an
  unequipped item is appended.
- **The automatic reload's look for the Reload cast.** The HUD sweep on the reloading
  icon is the stack's `display-timer-radius`: `GetBuffIconDuration` = `m_timerTickC`,
  max = `m_defMod.m_timerTime` (ActorBuff.as:811-823). The new `reload_cast` stack uses
  the same icon. HWPFirearmsReload holds one stack while it casts and sets `m_timerTickC`
  to the time left each frame, with `m_defMod` pointed at its own copy whose timer is the
  whole cast. Verified: "cast icon on, 1967/2000 ms" and the HUD frame (mod-firearms-pistols
  20261019-162257, shot reload_icon).
- **Why a held trigger said "cant".** A repeating attack held down calls
  `skill.Activate` every frame (PlayerTargetingHelper.as:631-645). Activate calls
  `CanActivate()` with warn on (PlayerSkillDirectional.as:49), and the clip conditional's
  failure plays "cant" (PlayerSkill.as:344-349). `HWPFirearmsGun` (the 4 gun attacks)
  warns only while armed. It arms whenever the button is up (`GetSkillInput(this).Down`
  false, in Update) and disarms at the first warned check, shot or warning. Verified:
  7 s held through the clip running dry and the reload gave no warning, and a fresh click
  during a reload warned once (mod-firearms-pistols 20261019-162530).
- **Muzzles.** The pistols sit about 5-6 px either side of the unit's position, the main
  hand on the right (look-firearms-muzzles 20261019-161736, zoomed frames, six aims).
  `rotate-offset` turns (0, +y) to the aim's right (ShootProjectile.as:96-97:
  `addrot(offset, aim angle)`). So main-hand rounds use (0 6) and off-hand rounds (0 -6).
  The old offsets were Â±2 and had the main hand's rounds on the left.
- **Gun sounds with a volume.** `HWPFirearmsSound` is a PlaySound whose instance
  (`SoundEvent.PlayTracked`) gets `SetVolume`. The pistols now use the rifle's
  `bandit_rogue_bomb_bounce` at 1. The rifle is at 1.4. Assumed, not measured: FMOD
  treats an instance volume above 1 as gain (the lab is muted).
- **The lab town has no Skill Trainer.** Skills are learned at its `npc_skill_trainer.unit`
  (Town/SkillTrainer.as:19, `SkillUp`). Without one, a new Sniper's Sniper Shot can't be
  learned in the demo. The demo spawns the trainer next to the Subclass Picker. Verified:
  it opens with all six Marksman skills (probe-subclass 20261019-162631). Through `gl skill`,
  Sniper Shot lands on skill key 2 (probe-subclass 20261019-161323).
- **Demo:** watch mode is 2560x1440 now (`gamelab/env/settings/watch/HWR2.exe.cfg`). The demo
  also has five training dummies (normal x2, armored, magic, breakable) and two of each
  pistol tier.
- **A one-off crash on quit.** mod-firearms 20261019-162710 passed every step, then the
  game exited with 0xC0000005 while saving on quit. That left a dirty teardown. The same
  code then passed 3 times with clean exits (20261019-162913, -162925, -162937). One
  earlier run had the same exit code, with no firearms code involved (plan-pets-b
  20261018-132915). Treated as an intermittent engine crash at shutdown, not a bug in the mod.

## Items before vendors, the demo in one command (2026-10-19)

- **Why a vendor blocked a pickup.** `Player.GetTopUsable` returns the first usable in
  `m_usables` that CanUse. `AddUsable` keeps that list sorted by `UsePriority`, lowest first
  (Behaviors/Actors/Player/Player.as:135-167). A dropped item is 1 (Items/UnitBehavior.as:299),
  while NPCs, shops, chests, shrines and wells are 0. Revives and level exits are -1, and pyres
  and beacons are -5. So with a vendor and an item both underfoot, Use always talked to the vendor.
- **Fix: core reorders, no class swap.** `HWP::PickupFirst` (mods/core/scripts/HWP/Core/PickupFirst.as,
  run from CoreModule.UpdateFrame) re-sorts the local player's list each frame. It uses a stable
  sort that ranks an item between -1 and 0. A subclass of `Item::UnitBehavior` would not work:
  vanilla pets find items with `FetchUnitsWithBehavior("Item::UnitBehavior", ...)`, and that
  call's `includeInherited` defaults to false (api strings, MiniPet.as:284).
  - The same default means `mods/pets`' `FetchUnitsWithBehavior("Chest", ...)` (Pets.as:993)
    misses keys' `HWPChest`. Assumed, not yet measured.
  - Verified: mod-core-pickup 20261019-163842. With a Skill Trainer and a dropped rifle at the
    player's feet, `usables` listed `items/base.unit` on top, ahead of the
    `CompositeActorBehaviorNPC`. Use put the rifle in the bag and opened no window.
- **The demo setup is one typed command.** Typed console lines garble when the player presses
  keys while the harness types (demo-firearms 20261019-163131: `.unit` arrived as `.sunist`, then
  every line had a stray leading backtick, "No such cvar: `gl"). The runner gave up on a line
  with no reply and closed the game. The script API has no way to run a console line, so
  gamelab-hands has new verbs:
  - `setup <file>` runs every line of an sval array of verb lines in one frame
    (`gamelab/setup_demo_firearms.sval`, 27 lines). It replies with `failed` and the failed lines.
    The probe's `Fail()` counts failures (`g_fails`).
  - `cheats`, `levelup` and `points <skill|stat>` mirror core's `hwp` cheats.
  - `material all <n>` gives n of each material.
  - Verified: mod-core-pickup 20261019-163842 (`failed` 0). demo-firearms 20261019-163941
    (watch, 27 lines, 0 failed).
- `hwp levelup 20` from level 1 gives level 20, not 21. The old demo's "level 21" was wrong
  (its 16:31:48 log line says "now level 20").
- **Dummies hidden in the barricade.** The demo's dummies at dy -80..-100 stood inside the log
  barricade north of the lab-town start (mod-core-pickup 20261019-163842, shot after_use). They
  now stand in a row on the open road east of it, dx 110..230 (20261019-164119, shot after_use).
- **Rounds start at the gun tip.** ShootProjectile starts a round at
  `pos + dir * dist + offset` and clamps it to the first wall on the way (`RaycastClosest`,
  ShootProjectile.as:121-128). The guns' `dist` was 5, the body. Measured from frames, the
  rifle's tip is about 13 px ahead of the player's centre, the pistols' about 8-9 px, and both
  are held about 10-12 px up (look-firearms-muzzles 20261019-161736, look-firearms-tips
  20261019-164426).
  - First values: the rifle, its launcher, Burst and Snipe dist 14, the pistols 9. Every gun
    round's `effect-params height` is 11, up from 8.
  - Assumed, not seen: the frames show the guns, but every round had already left the frame
    by the time it was taken, even at timescale 0.1.
  - The rifle's round still looked as if it started too close in play. The round sprite is centred
    on its spawn point (rifle round origin "9 3.5", about 10 px long), so half of it was drawn
    behind the tip. Now: the rifle, its launcher, Burst and Snipe use dist 22, the pistols 12.
    `HWPFirearmsGunShot.ProduceProjectile` (Elemental.as) records where the last round started,
    relative to the aim, and `hwp firearms muzzle` prints it. Measured: rifle 22.0 ahead, pistols
    12.0 ahead and 5.2 to the side (look-firearms-tips 20261019-165353). Verified.
- **Snipe uses mana, not rounds.** sniper_snipe.sval lost its clip conditional and its
  `AddStacks -10`; it still costs 30/30/40/40/50 mana. Measured: clip 27 before and after one
  Snipe, mana 60 to 32 (look-firearms-tips 20261019-165353). Verified.
- **Snipe's laser dot.** Snipe is a PlayerSkillDirectional whose castpoint (650 ms) is the
  charge. `HWPFirearmsSnipe` (Combat.as) overrides `Update`: while `0 <= m_castingT < m_castpoint`
  it raycasts (`RaycastType::Shot`) from the player along `m_timeline.m_dirTarget`, up to
  `SNIPE_REACH` 300, and keeps `effects/laser_dot.effect` at the hit point or the end of
  reach. It destroys the dot when the cast ends and in `Deactivate`.
  - The texture is vanilla's 64x1 `player_white_singlepixel_gradient.png`, whose pixels 0-1 are
    only 15% opaque (alpha 38), so the dot was invisible until its frame moved to x 32.
  - Measured: "snipe: laser dot on, 199.5 out (hit)", and the frame shows a red dot on the tree
    trunk that the aim line hits (look-firearms-tips 20261019-165939). Verified.
  - Assumed: 300 is about the rifle round's range. The range record stayed 0.0 because every
    round in the measurement hit something.

## Gun hold, even pistols, turret radius, Hoarder HUD, demo orb and trainer (2026-10-19)

Status: measured where a run is cited; the rest says which run checks it.

- **The game's metre is 6 px** (`Tweak::PixelsPerMeter`, Data/Misc.as:15; `formatMeters`
  divides by it, Utils/Functions.as:777). The firearms notes assumed 16 px. That is wrong, so
  "10 m" was 160 px, about 27 m.
  - My Turret!'s `NEAR` is now 60 px, a true 10 m. The user saw the boost stay on after walking
    away. The demo's log shows it did switch off ("turret: unboosted" at 17:05:08, 17:05:14 and
    17:05:27, demo-firearms 20261019-170119), just far out.
  - plan-firearms-b's `myturret_only_near` places a turret 120 px out, sees no boost, then walks
    up and sees one (20261019-191214 PASS). Walking off at once failed (20261019-183730): no
    "unboosted" within 2 s of a 1.5 s walk, so the check now walks in.
  - Double Barrel Burst's close ranges (80/112/160 px, labelled 5/7/10 m) are left as tuned.
- **The arm hold covers every gun.** `AimHold` (Combat.as) only listed the two pistol attacks,
  so the rifle lowered after each shot. `GUNS` now lists the rifle, the epic rifle, both grenade
  launchers and both pistols, and `HOLD_MS` is 1000.
  - The rifle's `crossbow-2h` set plays `attack_2h_crossbow.anim`. Assumed: its first frame has
    the rifle up, as the wand shot has the arm out. plan-firearms-arm takes frames for both guns.
- **A held repeating attack drops the overshoot.** PlayerSkillDirectional.Update deactivates
  at `m_castingT >= m_skillLen` (:99), and the next activation starts at 0. So the cycle runs up to
  a frame long, and the right gun's gap back to the left one is longer than left to right.
  - Measured before the fix: gaps alternated 264/330 ms (look-firearms-batch 20261019-183547).
    PlayerTargetingHelper's restart of a held repeating skill (:629-646) comes a frame after the
    deactivation, so the shot at 0 fired a frame late.
  - `HWPFirearmsGun.Update` now restarts the held skill itself, in the same frame it ends. It
    carries the overshoot, capped at 100 ms (`CARRY_MAX`), into `NetActivate`, then calls
    `CancelOther`, `TriggerModifierEffects` and `m_timeline.Update` as the helper does. A `const`
    class property doesn't compile in AngelScript, so `CARRY_MAX` is a plain `int`.
  - The pistol cycle is now 600 ms, with shots at 0 and 300; it was 520 and 260.
  - `hwp firearms shots` prints the gaps between the local player's last 16 rounds. After the fix:
    `264 297 297 297 297 264 297 297 297 297 297` (look-firearms-batch 20261019-190049). Mostly
    18 frames, with a 16-frame gap about one in five, where it used to alternate 16 and 20.
- **Ordinance Hoarder on the HUD.**
  - SkillWidget dims the icon whenever its frame ring shows a cooldown (:333), and draws the
    whole ring when the skill is ready (:362).
  - `HWPFirearmsChargeHUD` (ChargeHUD.as, added by a `HUDConstructor` hook and drawn after
    HUDPlayer with its transform) darkens the part of the ring not banked yet. It uses the
    two-ended `DrawSpriteRadial(pos, sprite, time, a, b, color)` (the engine's API strings),
    from `HoardedSkill.m_progress`.
  - The charges' icon is now `<id>_shown`: every use ready, the stored charges plus one when the
    skill is off cooldown, removed at 0. `<id>` keeps the store with no icon.
  - Measured: plan-firearms-b `hoarder_icon_counts_all` (icon 2 ready, 0 on cooldown,
    20261019-191214). In look-firearms-batch 20261019-191742 the icon goes 2 -> 1 when a rocket
    spends the stored charge, and the ring starts banking ("slot ring shows a charge banking, 0%").
    Frame `ring_banking` (640x360) shows the rocket slot's ring dark with its icon bright; frame
    `ring_full` shows the whole ring.
- **Demo orb** (verified: two picks from one sphere, look-firearms-batch 20261019-183547 frame
  `orb_second`). `GameLabEndlessSphere` (gamelab-hands DemoSphere.as) is a SkillSphere whose
  `PickedSkill` clears the rolled picks and returns true instead of hiding the sphere.
  GiveSkillSphereMenu grants the orb only when it returns true (:266-287).
  The unit is gamelab/skill_sphere_endless.unit.
- **A spawned Skill Trainer sells tier 0 only.** NPCs get `ShopLevel` (an `[Editable]` field,
  NPCBehavior.as:244/431) from their town building, and the trainer opens tiers up to it
  (WindowSkillTrainer.as:192/255; tiers 0-4). The new verb `shoplevel <filter> <level>` sets it;
  the demo setup sets 4. Frame `trainer` (look-firearms-batch 20261019-183547) shows no locked tier.
- **Double Barrel Burst's close bonus** is now x1.5/2/2.5/3/3.5, up from x1.2-2.0, because the
  user asked for much more. It is still a step at close-range.
- **A unit spawned on a standing player is not a usable** until a collision starts: usables are
  added in the unit's `Collide` (SkillSphere.as:6-17, NPCBehavior.as:341) and dropped by the
  player's 250 ms `IsInside` sentinel (Player.as:1009-1019). After the demo setup, a trainer and
  a rifle dropped at the player's feet gave `usables []` until the player stepped off and back
  (diag-usables 20261019-185932). mod-core-pickup now takes that step (20261019-190009 PASS).
- **`hwp levelup` and `hwp skillpoints` need `e_cheats 1`** ("cheats are off",
  look-firearms-batch 20261019-190049); `gl setup`'s `cheats on` line is what the demo uses.
- **The demo's watch run ends after its 3600 s sleep** (demo-firearms 20261019-170119, 3638 s).
  The game closes then, even mid-play.

## Firearms class showcase (2026-10-20)

- **The class list draws one 32x32 figure per class** from the class's `class_showcase.png`
  (vanilla packs all classes in one 128x128 sheet of 32x32 cells, each a figure facing the
  camera on a 16x16 shadow disc of (0,0,0,126), feet at y 30). The Firearms one was a gun in a
  ring; it is now the starting outfit with a pistol.
- **The character screen's paperdoll is close to 2x** in a 640x360 lab shot (2x2 blocks agree
  about 80 %), so a 2x2 mode downsample gives a 12x23 figure, the size of vanilla's. The town
  view is too small to use (look-firearms-showcase 20261020-001654, frames `charscreen`,
  `town_down`).
- **The create-character window opens from town** through `HWR2GameMode.OpenCreateCharWindow()`
  (HWR2GameMode.as:260), what PickCharacterWindow's new-character button calls (:261). The new
  gamelab-hands verb `charcreate` calls it. look-class-list 20261020-002117 frame `classlist`
  shows the Firearms Specialist selected among the vanilla figures, the same size as theirs.

## Party key pool and floor key budget (2026-10-20)

- **Found keys go into one party pool on the host** (`HWP::Keys::g_pool`), kept in the host
  record's bag (`keys.pool`, plus `keys.pool_run` = `m_missionRewardSeed`, so a new run or
  town clears it) and broadcast as the `keys.pool` event. Clients ask for it at level start
  (`keys.pool_get`) and ask the host to spend one (`keys.pool_spend`) when they open a chest
  with it. Bought keys stay on the buyer's record, as in vanilla.
- **The budget is per floor and per tier:** `floor(locked Ã— share)` plus the fraction rounded by
  a hash roll, minus the party keys of that tier held when the floor started, where share =
  `keys.budget_share` 0.5 + `keys.budget_per_player` 0.1 Ã— (players âˆ’ 1), at most 0.95. The
  floor's locked chests are counted as `HWPChest` locks them (`g_lockedTier`).
- **mod-keys-pool 20261020-003440 (bandit_keep floor 1, solo):** 3 locked bronze chests, budget
  bronze 2. With `keys.accept 1`, culling the floor dropped exactly 2 bronze keys, then no more
  (budget 0/2). A key from `hwp keydrop` went into the pool (record bronze 0, pool bronze 1),
  and opening a bronze chest took the pool key and left the 2 bought gold keys alone. Shots
  `hud` and `hud_after` show the key icons left of the skill bar (bronze 1 and gold 2, then
  gold 2).

## Abyss rewards by run progress, elites by party size (2026-10-20)

- **`g_diffLevel` is the floor's level including new game+:** MissionGameMode.LoadDifficulty
  (MissionGameMode.as:153-161) takes the level's `diff-level` (or `diff-level-ngp` in new game+)
  and adds `g_ngp Ã— Tweak::LevelCapNGPAdd` (5, Player.as:73). The Dark Citadel's floors are
  2..22, the side missions 10..15, and new game+ floor 1 is 13 + 5 = 18.
- **The old single payout beat a vanilla platinum chest** (chests.sval `chest_platinum`: 200-400
  gold, an epic trinket, a rare item ilvl +1-3) on every floor. It is now three tables on the key
  tiers' breakpoints (diff up to 7, up to 13, above), about a silver chest, a gold chest and a
  little more than a platinum one.
- **mod-abyss-tiers 20261020-003934 PASS:** Dark Citadel floor 1 (`hwp abyss`: "reward tier 1
  here") logged `payout hwp_abyss_reward_1`; the same floor in new game+ (`mission dark_citadel
  0 1`) logged `payout hwp_abyss_reward_3`. Each payout dropped gold and three items.

## Valuables at double gold (2026-10-20)

- **A valuable pays its price, once, at pickup:** PlayerRecord.as:2141-2146 casts the picked item
  to `Item::Valuable` and gives `GiveMaterial(Gold, valuable.GetPrice())`; `GetPrice()` is the
  item's `m_price` (`tweak/items/items_valuables.sval`, 26 valuables, 30 to 800 gold). The pickup
  is paid by the picker's own record, so every machine needs the change, not just the host.
- **Setting `m_price` is enough:** mods/valuables keeps each valuable's vanilla price and sets
  `m_price = vanilla Ã— valuables.gold_mult`, so changing the setting never compounds.
- **mod-valuables 20261020-021120 PASS:** boot self-check "26 valuables at 2x"; `hwp valuables`
  "150 -> 300" for the ceramic vase; a dropped vase is "worth 300"; picking it up took the
  character's gold from 0 (`gl inv` c6) to 300 (c9), asserted in the rerun 20261020-021931 PASS; `gold_mult 1` gives 150 -> 150 and 2 gives
  300 again.

## Puzzle rooms on most floors: forced onto the outskirts (2026-10-20)

- **Why a whole run could show none:** the old command rolled 33 % a floor and only went to
  generators whose theme has a `<biome>_puzzle` set, so the forest, heaven and cave_spider floors
  never had a chance. A rolled room also needs vanilla `PrefabPlacement.PlacePrefabs` to find a
  spot whose cells already match its pattern (a solid wall block, `Pattern::Wall` frame, with a
  corridor end at its door). At 100 % diag-puzzle-rooms 20261020-021148 found one on the
  cave_dark and temple floors, but not on every attempt (the keep's first attempt in
  20261020-021658 logged "no free wall block on the outskirts" even for forcing). Architect's
  ChallengeSetup also skips SpawnPrefabSet commands (noted before); that was only about which
  command it wraps, and challenge floors do get rooms (see "Outdoor floors" below).
- **Forcing:** `MissionPrefabDef::GetPossiblePrefabs` refuses a def once `PlacePrefabs` failed
  on it (`m_foundNoPlacement`), so the module walks `MissionPrefabDef::Instances` for the set
  itself. A free block is one whose cells are all unconsumed Wall/Nothing/Cliff (summed-area
  table); the door is the def's first `m_junctions*` entry (ivec3 x, y, width); the corridor runs
  straight out until the door-wide strip is Floor/Breakables/Bridge. `PlacePrefabAt` runs the
  prefab's grid commands (PlaceWall 05, Reserve 01...) and adds its point of interest; the
  pattern's Walkable cells and the corridor are then set to Floor, which DungeonBrush paints.
- **Which floors can't:** `ForestBrush.Build` (ForestBrush.as) only spawns the points of interest
  and runs the painting list; it paints no tiles from the cells, so a carved corridor would not
  exist on a forest or heaven floor. The keep is an `OutdoorGenerator` too (themes_keep.sval
  `gen-class`), but its `DungeonInstanceBrush` paints from the cells. The test is the brush, not
  the generator (`cast<ForestBrush>(gen.m_brush)`).
- **Outdoor floors get a clearing instead (2026-10-20):** a ForestBrush grid starts all Floor
  (`ForestBrush.Initialize`) and the base level prefab is copied in by `CopyPrefabTo`; the
  forest's own specials (`forest_special.sval`: well, shrine, cook) are open prefabs that carry
  their own tiles, matched on Walkable (pattern 7) with ReserveFloor (command 3). The
  Constellation is units and worldscripts only, so a MissionPrefabDef of it (set
  `hwp_puzzle_open`, 10x14 cells, origin at 5,8) placed the same way works on grass and on heaven
  ground. Inserted right after the first `*_special*` command, before the edges/fillers.
  mod-puzzle-rooms-outdoor 20261020-124846 PASS: placed, walked to, solved and rewarded on a
  dark_citadel forest floor and a heaven_test floor. Architect: `ChallengeSetup` (Challenges.as:156)
  wraps a non-SpawnPrefabSet command, so a challenge floor keeps its room:
  mod-puzzle-rooms-challenges 20261020-125015 PASS (bandit_keep with Crowded + Champions).
- **mod-puzzle-rooms-forced 20261020-021658 PASS:** with `puzzles.debug_force 1` the keep floor
  logged `forced prefabs/keep/special/puzzle_room_w_16x18_a.pfb at 1,2 of 96x96, corridor 16`;
  `gl goto` walked into it, the Constellation solved and its reward spawned. diag-puzzle-rooms
  20261020-021827 forced cave_dark rooms at 6,150 (corridor 35) and 1,25 (corridor 9) of 175x175
  and a temple room at 24,168 of 187x187. mod-puzzle-rooms 20261020-021747 PASS (unforced). Default chance is now 60 %.

## Firearms, fishing, farming and core fixes from the play-test list (2026-10-20)

The play-test list's bugs and features that are not keys, abyss, valuables or puzzles (those
are above). Measured on build 25932569 unless marked assumed.

- **Rifle and pistols.** The rifle fires a 3-round burst per pull and no longer pierces; a lone
  pistol fires single rounds every 300 ms (only a dual pair alternates); the last 3 rounds (6
  dual) click (`HWPFirearmsLowClick`, `event:/sfx/doodads/buttons/button_metal`; GameLab is muted, so the sound itself is unheard here). Damage was brought to the bow and crossbow's range with
  the burst and the dual pair counted in: rifle Ã—0.52 (epic 0.65), pistols Ã—0.8, from
  bench-weapons 20261020-003538 (a solo dummy; the dual DPS is measured on the small dummy only,
  assumed to hold on bigger targets). Frag Grenade radius 64 (half). New characters start with
  `hwp_glock_mh_01` (Service Pistol). Measured: plan-t14, plan-firearms-guns, mod-firearms-pistols
  (runs listed at the end).
- **Over-Reload is a bar above the health bar** (Combat.as `OverReloadState`), white sweep for
  every reload, a gold window only with the orb. A miss turns the sweep red and greys the window,
  with no second try; left click counts as well as the Reload key. Visually verified in
  plan-firearms-orbs 20261020-025020 shots `reload-bar-missed`, `reload-bar-plain`,
  `reload-bar-manual`: each shot is taken before the `bar()` read, since every `gl` command opens the console
  over the frame.
- **Weapon swap is a 2 s rooted channel** (`buffs_weaponswap.sval`), cancelled by X again or a
  dodge. plan-t8 20261020-025317: `swap_channel_rooted` moved 0.0, `swap_cancel_key` and
  `swap_cancel_dodge` logged their cancel, the swap lands after the channel.
- **The generator picks the first base item when every weight is 0.** EquipmentGenerator.as
  `GenerateBaseItem` (:216-227) does `r = randf() Ã— sum` then `r -= rarity; if (r <= 0) return`,
  so with a sum of 0 the first candidate always wins. Joints have spawn-chance 0, and chests in
  plan-t8 20261020-023506 rolled them ("Generated 'hwp_joint_lucky_leaf_5' equipment with too few
  modifiers"). `equipment_joints.sval` now carries a conditional on a flag nobody sets
  (`hwp_joint_never_drops`), which `VerifyItem` (:367 `CheckGlobalConditionals`) refuses before
  the pick, and `Joint.as MakeJointById` builds the item itself instead of `GenerateItem`. So
  `gl equip` can't give a joint (it goes through VerifyItem); tests use `gl wield`. A spawn-chance
  0 *modifier* is fine: EquipmentGenerator.as:445 skips 0-chance mods (the Mm-hmm! bonus).
- **A duplicate NPC unit destroys itself.** `CompositeActorBehaviorNPC.CheckForExistance`
  (NPCBehavior.as:283, run from :280) fetches every unit of its producer and destroys the newer
  ones unless the editor-only `AllowDuplicates` is set, so the second fishing spot a floor spawned
  removed the first. `HWPFishingHoleNPC` overrides it empty, as core Town.as:366 does.
- **Unit and texture rules met on the way:** a GUI/doodad texture must be power-of-two
  (`fish_small.png` is padded to 64Ã—32 by `tools/generate/make_small_fish.py`), and a scene can hold one
  `<collision>`: UnitLoader refuses a second ("A scene can only contain a single collision
  definition", the menu crashed), so the bucket's solid rect and sensor share one.
- **Fish in the wells.** The spot sits on the potion well's water, one scene per well kind, and
  greys on the map once this player has no casts left. mod-fishing-spots 20261020-024404: every
  spot within 2 px of its well (well 96,-92, spot 96,-91), 8 of 8 greyed when fished out. The
  vanilla pond fish are blue (54,122,221) and vanish in the wells' blue water, so the wells and the
  bucket use a small orange koi (`make_small_fish.py`, hue 24Â°); placement in each well's basin
  was checked on offline renders of the well unit with the spot over it (crypt moved to the
  left pool, -12,-10).
- **In a run the fishing window pauses the game,** and the pilot with it, so a pilot `use` that
  opens it never reports done until the window closes. The test treats "window open" as reached.
- **The trading post has three built tiers:** `tweak/town/buildings/trading_post.sval` has the
  unbuilt prefab (tier 0) plus tiers 1 to 3 (`trading_post_tier_1..3.pfb`); the 4 and 5 prefabs
  exist but are never used. The pirate sits on the wreck at tiers 0-2 and stands in the rowing
  boat (272,-124 of the plot) at tier 3.
- **A doodad hides a unit north of its origin.** `boat_small.unit`'s se sprite (origin 30 37 of a
  58Ã—61 frame) is drawn sorted by the boat's origin, so the pirate placed 6 px north of it was
  logged in the boat (mod-fishing-spots 20261020-032028: -1269,125) yet the hull covered him
  entirely (shot `coast-2`: an empty boat). He now stands 2 px south of the origin. The wreck's
  sprite is `layer="-1"`, under everything, so it never hid him. From 40 px south of the wreck
  the pilot's walk to him goes round the cliff and takes about 46 s (11 waypoints, 024404).
- **Eating fish:** 100 HP per star, capped at max health, in town and in runs (plan-fishing-a
  20261020-022944: town hp 33 -> 134; the run gain capped at the room left). No starting rod or
  can; the empty slots draw nothing.
- **Farming:** a plot yields as many as it draws (plan-farming-a 20261020-022552,
  plan-farming-b 20261020-024058); Gambler's Gold is gone (saves holding it get Lucky Leaf); a
  herb buff lasts 10 floors counting bosses. Joints: rolled from one herb, 5 puffs, each a stage
  of art, taken by a player with a free off hand (relayed by the host; one machine here, so the
  hand-over between two players is assumed from the code), a haze per puff in town buildings and
  run rooms.
- **Core:** Materials > Plants & Herbs, 8 boxes across; the orb warning ("Makes unavailable" plus
  the closed-off orbs' icons) in the in-run orb picker (mod-orbwarn 20261020-020301); the Mm-hmm!
  hat bonus on rare and better head items, 25 % of them, no cooldown, played for everyone through
  a network event (mod-mmhmm 20261020-022353; GameLab is muted and solo, so whether others hear it
  is assumed from the code).
- **Runs for this section (all PASS):** mod-all 20261020-030139, plan-t14 20261020-030347,
  plan-firearms-guns 20261020-030522, plan-firearms-a 20261020-030642, plan-firearms-orbs
  20261020-031302, mod-firearms-clip 20261020-030152, mod-firearms-pistols 20261020-030247,
  plan-t8 20261020-031550, mod-weaponswap 20261020-030334, mod-options-tab 20261020-030918,
  mod-farming 20261020-022540, plan-farming-a 20261020-025744, plan-farming-b 20261020-024058,
  plan-fishing-a 20261020-022944, mod-fishing-spots 20261020-032728, mod-fishing
  20261020-030948, mod-droptrade 20261020-030906, plan-gear-a 20261020-023920.
- **Not measurable solo, assumed from the code:** the joint hand-over and the Mm-hmm! sound on
  other machines (one game, muted); per-machine run spots in co-op. (The Ember Kush
  flicker was listed here too; it is verified now, see "Ember Kush flicker, measured" below.)

## Review fixes: keys in co-op, forced puzzle rooms' limits (2026-10-20)

From the peer's /code-review high of 20c32a1 and a8d146e (read from source; GameLab runs one
machine, so the client paths below are checked against the vanilla code, not in a run). Single-player
runs after the fixes: mod-keys 20261020-041212, mod-keys-pool 041225, mod-puzzle-rooms-forced
041304, mod-puzzle-rooms 041408, all PASS.
- **A secure pickup's effects run on the picker's machine only:** Pickup.Collide on a client
  sends `UnitPickSecure`; the host's UnitHandler.UnitPickSecure echoes `UnitPicked` to all and
  calls NetPicked, whose Picked() sees the client's actor as a husk and skips ApplyEffects
  (Pickup.as:88-93); the client's own NetPicked runs them. So a key a client picked up reached
  `GiveFoundKey` on the client only, where the old host-only check dropped it. It now calls
  `PoolAdd` on any machine (a client's add is a `keys.pool_add` request).
- **A client's chest open runs Use twice, once per side:** Player.Update sends `UseUnitSecure`;
  the host's PlayerHandler.UseUnitSecure checks CanUse(husk), echoes `UseUnit` to all and runs
  NetUse(husk) -> Use (PlayerHandler.as:519-536), and the client's UseUnit handler runs Use for
  its local player. The host's Use already took the party key, and the client's
  `keys.pool_spend` request took a second. Now only the host takes it (`PoolTake`, which also
  decides party vs. own key) and sends `keys.chest_paid { tier, party }` to a remote opener; the
  opener guesses from its copy of the pool (the host's `keys.pool` broadcasts are sent before
  the `UseUnit` echo) and corrects its own key count if the host's answer differs.
  `keys.pool_spend` is gone (the 2026-10-20 pool notes above still name it).
- **`hwp keydrop` on a client** sent `boss=1`, which used up the floor's once-per-lobby boss key.
  It now sends `debug=1`: the host drops that tier only with its own `keys.debug` on, outside the
  budget and the boss key.
- **Forced puzzle rooms respect the set's limits:** `ForcePlace` takes only defs whose `CanGet()`
  allows them (max count, conditionals, run-unique flags), with the failed PlacePrefabs'
  `m_foundNoPlacement` cleared just for that check, and tries the defs' best spots best first,
  so a def `UsePrefab()` turns down passes to the next.

### Review fixes: joints across levels, the relay, buff lists, dual spread (2026-10-20)

/code-review high over 7555534..HEAD found ten issues. The five in keys and puzzles are fixed in
898b1f8 (section above). The five in this section's code:

- **A puff just before a level change lost its stage.** Script globals reset with every level
  (docs/modules.md:44-48), so the pending burn in `g_burnPlayer` vanished and the joint kept its
  puff. The pending burn is now also kept in the player's save bag (`farm.joint_burn`, the puffed
  joint's id), and `Start` burns that stage if the same joint is still in hand. A second puff
  before the tip cooled now burns the first stage before it starts the next one. plan-farming-a
  20261020-041947 `s7_joint_burns_across_levels`: puffed 5/5, a floor started within 0.4 s, 4/5
  in the run.
- **The host relayed any joint hand-over a peer sent.** The host now relays a take only when the
  holder has a joint and is within 2Ã— the take range (equipment syncs to every machine:
  EquippedItems.as:152, PlayerHandler.as:771). It relays a give only for a take it checked, with a
  valid joint id and 1-5 puffs. Assumed from the code: one machine can't send another peer's
  messages.
- **`auto buffs = plr.m_buffs.m_buffs` copies the array**, so `removeAt` took the cleared buff out
  of the copy only and left it in the player's real list. Now `auto@` in WeaponSwapModule.as and firearms Combat.as
  `ClearPerfect`. Re-run: mod-weaponswap 20261020-041528, plan-t8 20261020-041540,
  plan-firearms-guns 20261020-042359.
- **Materials' compact boxes could read past their source sprite** when a box was bigger than the
  sprite. The source rects are now clamped (mod-all 20261020-041515).
- **Dual pistols missed with their spread.** A spread dict's `min` is added to every round with
  a random sign (ShootProjectile.as:56-67 `GetShootDir`; the `time` ramp at :100-103 only moves it
  toward `max`), so every dual round left at least 4Â° off the aim line. A plain `spread` of 5 (Â±2.5Â°)
  takes dual pistols on left click from 38/75 to 87/129 per second at L1/L12, the rifle's 88/129 and
  inside the bows' 83-99/119-142 (bench-weapons 20261020-042519 against 20261020-003538).

## Firearms balance pass: skills and mana, not the guns (2026-10-20)

The class bench (gamelab/bots/bench.py, `bench-<class>` scenarios) builds every spec and weapon build
at levels 1, 12, 20 and 25 (NG+ 1). It benches each at the start of a run and late in one (skill
orbs and trinkets: 3/5/6 at L12/20/25), against a pack of target dummies. The ratios below are to
the median of the 15 vanilla damage specializations (ranger, rogue, sorcerer, wizard, warlock) at
the same checkpoint. Vanilla's own spec averages run from 0.62x (warlock chaos) to 2.05x (wizard
conjuration) single target.

**The gun damage is unchanged** (rifle 52 %, epic 65 %, pistols 80 % per round): the user set it to
match the bow and crossbow, and said a higher setting was "way too strong" (bench-weapons). All of
the gain comes from the skills and the mana pool.

Bench fixes first (a4c72d3, 6258dc9):
- **L25 was a level 20 character for every class.** The cap is 20 + 5 per NG+
  (PlayerRecord.GetLevelCap) and the bench never set NG+. The new verb `ngp` sets it.
- **Rolled gear made about Â±20 % noise** between two runs of one build. `kit ... seed=N` now rolls
  EquipmentGenerator's choices on a seeded generator: the same kit every run and every class.
- **A weapon the character can't wear was skipped silently**, e.g. hwp_rifle_03 at ilvl 25 needs
  about 73 dex. `kit_weapons` now steps the ilvl down until the weapon goes on and records
  `weapon_ilvl`.
- The turret fired once per vanilla attack scene instead of at its rate (6258dc9): 7-9 hits in
  15 s, now 28-41.

Findings:
- **Firearms' mana pool was the bottleneck.** It was 30 + 1 a level with 0.5 regen. Every vanilla
  class has 70-120 + 2-5 with 1 regen. Sniper, Engineer and Demolitions sat at empty mana for
  1.5-8 s of every 15 s bench, and with the grenade launcher's 4 mana a shot, Deploy Turret (50)
  was never cast in the off-hand bench. Now **60 + 2 a level, 1 regen**: about warrior's 70 + 2,
  under ranger's 80 + 3.
- The bench placed the turret at the pack, 80+ px away, so My Turret! (60 px) never applied. The
  bench now puts it 30 px in front of the player, which is how the passive asks an Engineer to play.

Skill changes:
- **Snipe:** 200-600 % â†’ 300/400/500/600/750 % weapon damage, mana 30-50 â†’ 20/20/25/25/30.
- **Rocket Launcher:** 150-300 â†’ 200/240/280/330/400 fire.
- **Double Barrel Burst:** 200 â†’ 150 physical a shell (Assault was 1.5-1.8x at L12).
- **Deploy Turret:** rounds at 0.6x â†’ 1x weapon damage.

Runs: HEAD bench-firearms 20261020-074134; skills only 20261020-082101; this commit
20261020-102050; vanilla ranger 090017, rogue 091548, sorcerer 093114, wizard 094648, warlock
100215 (all seeded, all PASS).

Spec averages over the L12-L25 checkpoints, single / pack: assault 1.41/1.45 â†’ 1.32/1.43,
demolitions 0.69/0.91 â†’ 0.88/1.33, engineer 0.58/0.61 â†’ 1.07/0.96, sniper 0.70/0.57 â†’ 1.03/0.75.

single target, x the vanilla median (HEAD a4c72d3 â†’ this commit)

| build | L1 start | L1 run | L12 start | L12 run | L20 start | L20 run | L25 start | L25 run |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| vanilla median | 133 | 139 | 275 | 478 | 497 | 1062 | 596 | 1210 |
| (level 1) rifle | 0.83 â†’ 0.92 | 0.82 â†’ 0.99 |  |  |  |  |  |  |
| (level 1) pistols | 0.70 â†’ 0.66 | 0.73 â†’ 0.94 |  |  |  |  |  |  |
| sniper rifle |  |  | 0.83 â†’ 0.91 | 0.68 â†’ 0.98 | 0.70 â†’ 0.94 | 0.59 â†’ 0.80 | 0.63 â†’ 0.82 | 0.57 â†’ 0.95 |
| sniper pistols |  |  | 0.74 â†’ 1.18 | 0.63 â†’ 1.29 | 0.74 â†’ 1.11 | 0.70 â†’ 1.17 | 0.79 â†’ 1.02 | 0.77 â†’ 1.20 |
| demolitions rifle |  |  | 0.83 â†’ 1.02 | 0.59 â†’ 0.89 | 0.77 â†’ 0.92 | 0.48 â†’ 0.74 | 0.71 â†’ 0.86 | 0.77 â†’ 0.85 |
| demolitions pistols |  |  | 0.83 â†’ 1.05 | 0.67 â†’ 0.84 | 0.91 â†’ 0.96 | 0.47 â†’ 0.66 | 0.76 â†’ 0.85 | 0.48 â†’ 0.86 |
| assault rifle |  |  | 1.48 â†’ 1.41 | 1.65 â†’ 1.56 | 1.51 â†’ 1.15 | 1.15 â†’ 1.15 | 1.09 â†’ 1.03 | 1.40 â†’ 1.37 |
| assault pistols |  |  | 1.53 â†’ 1.75 | 1.80 â†’ 1.64 | 1.57 â†’ 1.24 | 1.32 â†’ 1.15 | 1.19 â†’ 1.14 | 1.29 â†’ 1.23 |
| engineer rifle |  |  | 0.71 â†’ 1.50 | 0.60 â†’ 1.22 | 0.69 â†’ 1.30 | 0.51 â†’ 0.91 | 0.54 â†’ 1.25 | 0.41 â†’ 0.89 |
| engineer pistols |  |  | 0.68 â†’ 1.22 | 0.52 â†’ 0.88 | 0.59 â†’ 1.08 | 0.48 â†’ 0.86 | 0.71 â†’ 1.04 | 0.50 â†’ 0.73 |

pack target, x the vanilla median (HEAD a4c72d3 â†’ this commit)

| build | L1 start | L1 run | L12 start | L12 run | L20 start | L20 run | L25 start | L25 run |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| vanilla median | 268 | 276 | 731 | 1077 | 1145 | 2455 | 1480 | 3118 |
| (level 1) rifle | 1.18 â†’ 1.39 | 1.18 â†’ 1.44 |  |  |  |  |  |  |
| (level 1) pistols | 0.89 â†’ 0.99 | 0.89 â†’ 1.11 |  |  |  |  |  |  |
| sniper rifle |  |  | 0.62 â†’ 0.83 | 0.56 â†’ 0.60 | 0.55 â†’ 0.91 | 0.54 â†’ 0.65 | 0.67 â†’ 0.80 | 0.57 â†’ 0.55 |
| sniper pistols |  |  | 0.54 â†’ 0.73 | 0.51 â†’ 0.83 | 0.65 â†’ 0.85 | 0.51 â†’ 0.74 | 0.63 â†’ 0.80 | 0.51 â†’ 0.72 |
| demolitions rifle |  |  | 0.85 â†’ 1.30 | 0.86 â†’ 1.49 | 1.16 â†’ 1.45 | 0.78 â†’ 1.09 | 0.83 â†’ 1.28 | 0.84 â†’ 1.38 |
| demolitions pistols |  |  | 0.93 â†’ 1.25 | 1.02 â†’ 1.51 | 1.06 â†’ 1.48 | 0.83 â†’ 1.13 | 0.92 â†’ 1.22 | 0.87 â†’ 1.35 |
| assault rifle |  |  | 1.28 â†’ 1.45 | 1.77 â†’ 1.86 | 1.62 â†’ 1.44 | 1.30 â†’ 1.32 | 1.24 â†’ 1.27 | 1.42 â†’ 1.40 |
| assault pistols |  |  | 1.51 â†’ 1.53 | 1.97 â†’ 1.86 | 1.56 â†’ 1.43 | 1.35 â†’ 1.24 | 1.11 â†’ 1.22 | 1.32 â†’ 1.19 |
| engineer rifle |  |  | 0.73 â†’ 1.17 | 0.71 â†’ 1.07 | 0.75 â†’ 1.23 | 0.56 â†’ 0.87 | 0.70 â†’ 1.13 | 0.47 â†’ 0.85 |
| engineer pistols |  |  | 0.51 â†’ 0.97 | 0.54 â†’ 0.83 | 0.73 â†’ 1.00 | 0.50 â†’ 0.70 | 0.68 â†’ 1.02 | 0.48 â†’ 0.63 |

Left as is: Engineer late in a run (0.73-0.91 single) and Demolitions' single target at L20 late
(0.66-0.74; its pack number is 1.1). Both sit inside the vanilla spread. Bench limits: the dummies
neither move nor fight back, each bench is 15 s from full mana and cooldowns, and the off-hand bench
holds the off hand all the time (so a grenade launcher spends mana a player would keep for a skill).

## Grenade launcher point-blank: a slug, not a blast (2026-10-20)

The user's call for the rifle's under-barrel launcher at close range: "It should still hit the
first enemy it contacts and deal half damage as a slug that stuns them for .5 seconds". The shell
(rifle_gl_shell.unit) now carries `Projectile::HWPFirearmsArm` (scripts/HWP/Firearms/Launcher.as).
Until the shell has flown arm-dist (40 px; it leaves 22 px in front of the player), the modifier
swaps the projectile's hit effects for its slug-effects: PlayerDamage 0.6x and the 0.5 s stun
stun_gl (buffs_firearms.sval). After that it puts the 1.2x blast back. NewProjectile raycasts a
move before it runs the modifiers' Update (NewProjectile.as:1464-1485), so a hit on the frame that
crosses 40 px is still the slug. A wall uses the collide effects (NewProjectile.as:1157-1160), which
stay the blast, so a point-blank wall shot still explodes.

The new `offonly` flag makes the bench verb hold the off hand alone. With both buttons held for a
short bench, the rifle burst's blocking keeps the launcher from firing.
mod-firearms-gl-slug 20261020-112608 (gamelab/bots/gl_slug_check.py, three shots each): 28 damage
and a stun on a dummy 30 px away, against 57 and no stun at 100 px, one hit each time. A target
dummy's buff reads with an empty `m_name` in `actorbuffs`, so the check reads the tags.

## Abilities cut a reload; saved ranks after the rank-1 start; review round 2 (2026-10-20)

User asks: an ability stops a reload, and so does the weapon swap (X). An empty clip or
another Reload press starts it again as usual. Then the second `/code-review high`
(83c04fe..a4fd756) findings in my files.

- **An ability cuts a Reload cast (verified, plan-firearms-reload-cut 20261020-113916).**
  - `HWPFirearmsReload.IsBlocking` is false now. With it true (its `blocking` 0..2100), no
    other skill could start during the cast.
  - A skill thrown from its keys then cancels the Reload itself. PlayerTargetingHelper
    activates it, then `CancelOther` Deactivates every other active skill
    (PlayerTargetingHelper.as:291-293, 423-447; from source). It's the same path a dodge
    takes. In the run, the clip stayed at 20/30 2.4 s after a Reload that a Frag cut, and
    a second Reload filled it.
  - A cast that skips the helper is caught by `HWP::Firearms::Interrupting` (Combat.as).
    That covers `castat`, an AI-style cast, and the weapon swap's `swapping` buff. It runs
    each frame in OverReloadState.Update: a Reload cast short of its castpoint is
    Deactivated, and the log says "reload: an ability at X/Y ms cancels it".
  - The guns still wait for a Reload cast: `HWPFirearmsGun.CanActivate` refuses while
    it runs. A trigger held through it fired nothing (20 -> 20 -> 30/30).
- **The automatic reload is held, then starts over (verified, same run).**
  - While an ability or the swap channel runs, the Reloading stack's timer is put back to
    full each frame and the bar is hidden.
  - When it ends, the reload runs from the start: "holds the automatic reload at its
    start" and then "starts over".
  - Measured: a Frag cast 0.6 s into the reload, and the clip refilled 2.8 s after
    emptying (1.6 s without it). With the swap channel up the clip was still 0 at 1.9 s,
    and refilled about 1.0 s after the cancel (the 0.3 s of channel, then the reload).
- **Saved ranks after the rank-1 start (finding 2, from source; the run is cited in the
  third-round notes below).**
  - Since 499f1d7, Frag and the eight doctrine skills have `starting-level` 1. A save keeps
    a picked rank relative to it: `PlayerRecord.GetSkillLevel` adds `m_startingLevel`
    (PlayerRecord.as:1336-1352).
  - Points are counted from the starting level too (`GetSkillPointsSpentOnSkills`,
    PlayerRecord.as:1355-1377). So an older save with N picked loads exactly as a new
    character that picked N: the free rank on top, at the same cost when a skill's costs are
    even.
  - Only a save at the old max goes over: `SkillUp` stops at
    `m_startingLevel + saved == m_levelParams.length()` (PlayerRecord.as:1584).
  - A first version took a rank off every unmarked character once. That also took a paid
    rank from characters made after 499f1d7 (third review). It is now `ClampStartRanks`
    (FirearmsModule.as): each level start pulls a saved rank past the max back to it and
    touches nothing else.
  - `hwp firearms startranks [run|set id n]` shows saved/loaded/max. `run` and `set` are
    cheats; `set` writes a rank past the max, as an old save at max is.
  - Remote players' records get the change through `PlayerSyncSkillLevel` (assumed; one
    player in the lab).
- **Turret rate (finding 9).** The logged shot interval used to add a hard-coded 200 ms.
  It now reads the length of the turret's attack scene (`GetUnitScene(...).Length()`, as
  DashStrike.as does), so it can't drift from `turret_attack.effect`. Run: plan-firearms-b 20261020-113527 logs "a shot every 600 ms", as before.
- **Joint hand-over (finding 1; co-op, not measurable with one player).**
  - Before, a second take overwrote the first one pending on the host. The holder lets go
    before the host checks the give, so the refused give destroyed the joint.
  - Now the first take wins, and a pending take expires after 5 s.
  - A give whose take was replaced goes back to its holder instead of vanishing.
  - Compiles and passes plan-farming-a 20261020-114231. The relay itself needs two players.
- **Findings sent to the peer** (3 Available's stale flag, 4 UsePrefab variations, 5 a
  client's POOL_ADD, 6 bench.py losing rows, 7 verbs.md, 8 KitRng, 10 BENCH_TURRET):
  0f25738.
- **The HoH1 classes in the class planner**
  (https://claude.ai/artifact/GUXggQqycAoQRiJ6G1Nwv3). It now lists the Thief, Gladiator and
  Witch Hunter, read-only and marked "HoH1 port". Each has its base kit, three
  masteries and a note on how the HoH1 kit was split. The Priest's Smiter and the Paladin's
  Holy Storm show as a 4th, ported spec. The records come from the game's own parse of the
  mod's svals (export-classes-svals 20261020-114205), the icons from the local HoH1 art
  (`hoh1art/`). The ported skills have no orbs: none of the mod's skill svals has
  `modifier-skills`.
- **"Costs {mana-cost} mana." removed from 8 HoH1 skill descriptions** (hwp_classes.lang).
  The tooltip fills the description from its `description-params` by name
  (`AppendSkillDesc`, Modifications.as:1027-1080), which the lang writes as `%key%`. No
  vanilla or HoH1 string uses `{...}`. Vanilla skills show mana as the "Mana Cost" param
  line, which all 8 have. So the braces most likely showed raw (assumed; not seen in a
  frame), and the sentence repeated the param line anyway. mod-classes 20261020-121429
  passes with the change.

## Third code review (a4fd756..HEAD plus the working tree, 2026-10-20)

- **Start ranks (mine).** The once-per-character migration also took a paid rank from
  characters made after 499f1d7, and the mark could not tell them apart. It is now the max
  clamp described above (`ClampStartRanks`). plan-firearms-reload-cut 20261020-120412: a
  new character (Frag saved 0, loaded 1, max saved 4) and a picked Frag (1/2) are kept
  through a level start; a save written past the max (5/6) is pulled back to 4/5 and logged;
  a second pass changes nothing.
- **Joint hand-over (mine).** The pending takes outlived their level, and a new level's
  clock could reach an old timestamp and refuse a take. `ClearJoints` (each level start)
  now empties them. plan-farming-a 20261020-121019 passes (the relay itself needs two
  players).
- **Turret rate (mine).** When the attack scene doesn't resolve, the log says "unknown"
  instead of a rate short by the scene. plan-firearms-b 20261020-121820 (600 ms, as before).
  Its turret_shoots check missed once (20261020-120630): open_dirs gave a diagonal, and the
  brute took no damage in 3 s, as in the earlier out-of-sight cases. The rerun passed.
- **export-classes-svals (mine)** wrote into this session's temp folder. It now writes to
  `gamelab/results/export-classes-svals/`, and `runner.py` resolves a relative `sval`
  dest against the repo. export-classes-svals 20261020-121442.
- **Not changed (mine):** `Interrupting` and `ReloadCasting` walk the player's skills
  (about ten) once a frame and on each gun CanActivate, as vanilla's `CancelOther` does
  (PlayerTargetingHelper.as:423-447). A cached handle would go stale when `LoadSkills`
  rebuilds `m_skills`.
- **The peer's:** ForcePlace using up a room whose variation has no spot, the launcher
  slug without shrapnel penetration, a client logging a false key rate limit, icon_art
  reloading its atlas per icon, and a failed bench save hiding the bench error: 0f25738 (mod-firearms-gl-slug 20261020-121546,
  mod-puzzle-rooms-forced 121622, mod-keys-pool 121711, bench-smoke 115652).

## Ember Kush flicker, measured (2026-10-20)

- `look-ember-kush` spawns five wild Ember Kush plots beside the player in town and takes 12
  frames in a row (the comparison is a scratchpad script over the shots, around four of the
  plots; the fifth is under the pet).
- **Before the fix** (the unit from 1a41acc^, put back for one run, then restored):
  20261020-125520. Each plot changed 20-100 pixels between most frame pairs. In the frames the
  plants drop behind the planter box: the three plant sprites and the box share one depth, so
  their draw order changes from frame to frame.
- **With the fix** (a `ulayer` per plant sprite, 1a41acc): 20261020-125428. 0 changed pixels
  in every plot across all 11 frame pairs, while the frames themselves differed by
  7,000-14,000 pixels (foliage sway). All three plants are drawn in every frame.

## The class planner moves into the repo (2026-10-20)

- **Was:** a claude.ai artifact (https://claude.ai/artifact/GUXggQqycAoQRiJ6G1Nwv3) with its
  records in the artifact's database, private to the owner. **Now:** `planner/`, a local
  web app. `python -m planner` (or double-click `planner.cmd`) serves `planner/web/` on
  127.0.0.1:8737 and opens the browser; standard library only, so it needs nothing but
  Python. Each record is `planner/data/<collection>/<id>.json` (sorted keys, 2-space
  indent); a Save writes the file, and the page polls every 2 s, so a `git pull` shows up.
  The artifact is left as it was; the repo copy is the live one from here.
- **Copied:** all 8 collections as of the artifact's version 1792511098-3a67 (12 classes,
  13 doctrines, 28 skills, 49 orbs, 4 weapons, 2 stacks, 6 attributes, 1 reference), then:
  - **Removed, at the owner's request:** the drafted 4th spec of each vanilla class (8
    doctrines, their 16 skills and 16 orbs, all status "idea" and never edited), and the
    page's "Brainstorm with Claude" card that drafted them. The Firearms Specialist's
    doctrines are untouched.
  - **Added:** a placeholder 4th spec (`<cls>-spec4`, "Placeholder", with a "Placeholder
    Active" and "Placeholder Passive") for the 8 vanilla classes and the 3 HoH1 classes.
    The Priest and Paladin keep their ported HoH1 mastery as well, as the page already
    showed them (base kit, vanilla specs, ported mastery, then the 4th).
- **Icons:** `tools/art/icon_art/planner_icons.py` now reads `planner/data/`, also cuts the HoH1
  classes' icons (mods/classes svals), and writes `planner/web/icons.png` and `icons.json`.
  The committed sheet uses the committed placeholder atlases; with the HoH1 art imported
  (`mods/classes/hoh1art/`) it also writes the git-ignored `icons.local.png`, which the
  server sends for `icons.png`. The generated ids match the artifact's sheet, less the 32
  idea icons.
- **Fixed on the way:** the page reset the remembered class to Firearms on its first render,
  before the data had loaded. `#<class id>` in the address now opens that class.
- Checked: the API (read, write, delete; a bad collection, an id with `../`, a cross-site
  Origin and a non-object body are refused with 400) and headless Edge renders of the
  Firearms, Priest, Ranger, Thief and Paladin pages, each placeholder spec in place.

## README cleanup (2026-10-20)

- `README.md` rewritten as a player-facing overview. The modules are grouped (classes and
  combat, HoH1, runs and dungeons, town, co-op and QoL), one short row each; the Firearms
  row points to `mods/firearms/README.md` for the details. The changelog that had grown in
  the GameLab section moved out: this file already holds it, and the README keeps a short
  Status list (test-plan state, the co-op limit, the pinned build, what Firearms still lacks).
- Corrected on the way: `summons` (the game already carries Crusaders through a floor
  change; the module tops up a shortfall, `mods/summons/README.md`), the Mm-hmm! hats (25 %
  of rare and epic hats), and Installing (no release is published yet, so it says to build
  with `tools/build.py`). A Class planner section says how to open it on Windows and Linux
  and who is designing which 4th spec.
- Stale lines fixed: `docs/design/firearms.md` listed the turret doctrine and Assault's orbs as
  not built (both are, `plan-firearms-b` 20261020-121820 PASS), and `mods/firearms/README.md`
  pointed at the old planner artifact.
- Firearms checks' latest runs, all PASS: plan-t14 20261020-030347, plan-firearms-a
  20261020-110341, -b 20261020-121820, -orbs 20261020-113012, -guns 20261020-113307,
  -reload-cut 20261020-120412, -arm 20261019-183638.

## The Priest's and Paladin's "HoH1" specs, pictured and traced (2026-10-20)

- **Pictures:** new `look-hoh1specs` scenario (`gamelab/bots/look_hoh1specs.py`, look only):
  the Subclass Picker on Smiter and Holy Storm, then each skill at rank 5 cast at target
  dummies on a cleared Bandit Keep floor at timescale 0.25. look-hoh1specs 20261020-152149 PASS,
  37 shots. Seen: Smite's thrust and holy impact, Divine Hammer thrown and curving back,
  Holy Storm's ring of blades out and back, Zealous Charge's leap, and a kill healing a hurt
  Priest (Last Rites). Shield of Faith shows only a faint ground ring on cast.
- **Origin, checked against the HoH1 data** (`gamecode/sdk/hoh1/players/{priest,paladin}`,
  `language/english.lang`): only Smite is a HoH1 Priest skill (the class's primary attack
  there). Divine Hammer is a HoH1 chapel upgrade's name (`tweak/shops/chapel.sval`); Last Rites,
  Holy Storm and Shield of Faith exist nowhere in HoH1; Zealous Charge is the name of an unused
  HoH2 dash (`players/paladin/skills/charge.sval`), ours a leap. `mods/classes/README.md` had
  said the HoH1 Priest had "Holy Beam" (it is Holy Light) and that HoH2 ships the HoH1
  Paladin's Charge (only the unused Zealous Charge); corrected.

## The Priest's and Paladin's "HoH1" specs removed (2026-10-20)

- At the owner's request, after the trace above: `mods/classes/players/hwp/hoh1specs/` (the
  Smiter and Holy Storm subclasses and their 6 skills), their lang strings, the
  `hwp_pal_shield_of_faith` buff and the module's mastery self-check are gone. So are the
  `plan-classesb-b` scenario (test step classes.s6) with its bot sections, and
  `look-hoh1specs`.
- Class planner: the ported spec is off the Priest and Paladin records; their placeholder
  4th spec (`priest-spec4`, `paladin-spec4`, no owner yet) is now the 4th slot. The icon sheet
  was regenerated (362 icons, none missing).
- Saves: `PlayerRecord.Load` sets the class from `PlayerClass::Get` and returns false when it
  is null (PlayerRecord.as:958, 1308), so a character on a removed subclass fails to load
  rather than crashing (from source; not run). No release shipped these subclasses.
- Runs: mod-classes 20261020-153330 PASS (`self-check done: 3/3 classes`), mod-all
  20261020-153342 PASS.

## HoH1 Remastered specs: the HoH1 abilities HoH2 lacks, and their art (2026-10-20)

- Planned: a 5th spec, tagged "(HoH1 Remastered)", for each vanilla class HoH1 also has
  (Paladin, Priest, Ranger, Sorcerer, Warlock, Wizard), made of that class's HoH1 abilities
  HoH2 lacks. The owner is picking which. Rogue and Warrior have no HoH1 class.
- The list, from HoH1's class svals against HoH2's skill svals (source, not run): Paladin
  Charge, Whirlwind, Shield, Stunning Blows (close: Flames of Devotion, an HoH2 orb name);
  Priest Smite, Remedy (close: Aura of Purification); Ranger Flurry of Arrows, Powershot, On
  the Prowl, Twinned Arrows (close: Grasping Roots, Marked Prey); Sorcerer Frost Shard, Comet,
  Ice Barrier (close: Biting Chill); Warlock Soul Dagger, Lightning Bolt, Extended Domain, Soul
  Cleaver, Stormlash (close: Summon Gargoyle, Eye of the Storm); Wizard Fire Breath, Blast
  Wave, Combustion, Scorched Earth.
- Holy Blast and ally healing: `pri_holy_blast.sval` has only damage effects, and
  ShootChargedBeam.as:149 skips team members, so on the pinned build it does not heal allies
  (source, not run). The owner says it heals; not yet measured in GameLab.
- Art: `HOH1_REMASTERED_ICONS` in `tools/hoh1/import_hoh1.py` holds each ability's rect in HoH1's
  `gui/icons_skills.png` (29 cells). `import_hoh1.py classes` copies that sheet whole to
  `mods/classes/hoh1art/players/hwp/remastered/icons.png`; the committed placeholder at
  `players/hwp/remastered/icons.png` is made by `tools/generate/make_remastered_icons.py`. Doctor's
  classes row now also wants the sheet, so `doctor --fix` writes it on an existing clone
  (checked: with the file moved away, `import_missing('classes')` lists it, and the importer
  rewrites it byte-identical). Default build packs the placeholder (2608 B), `--with-local`
  HoH1's sheet (39326 B). Nothing in game uses it yet.
- Runs: mod-classes 20261020-160710 PASS, mod-all 20261020-160722 PASS.
- Picks, now in the planner (design only, HoH1's numbers, nothing built): Paladin Zealous
  Charge (HoH2's unused `players/paladin/skills/charge.sval`, with its Bull Rush orb) + Shield;
  Priest Smite + Remedy; Ranger Flurry of Arrows + On the Prowl; Sorcerer Frost Shard + Ice
  Barrier; Warlock Soul Dagger + Soul Cleaver; Wizard Blast Wave + Scorched Earth; Rogue (from
  the HoH1 Thief) Grappling Hook (HoH2 has an unused `rog_grappling_hook.sval`) + Vicious Cuts;
  Warrior (from the HoH1 Gladiator) Trident, reworked for the Warrior, with Planned Attack as an
  orb on it, + Riposte. `HOH1_REMASTERED_ICONS` gains the Rogue's and Warrior's 5 cells (34).
- Records: `doctrines/<cls>-hoh1.json` (`remastered: true`, order 5), 16 skills
  `skills/<cls>-hoh1-<skill>.json`, 2 orbs in `mods/`. All are new files with a `-hoh1` prefix
  the planner's own id scheme (`slug(name)`) never makes, so friends adding 4th specs can't
  collide; no existing record changed. The page tells the 4th from the 5th by `remastered`
  (purple "5th: HoH1 Remastered" box; an All classes column). `planner_icons.py` cuts
  `hoh1_icon` records from the Remastered sheet: 380 wanted, 380 found. Checked by headless
  Edge screenshots of the Warrior specs, Paladin orbs and All classes tabs.

## Firearms: Hand Cannon, Flamethrower Rifle, the Grenade Launching Rifle rename (2026-10-20)

- Hand Cannon (`hwp_hcannon_mh_0N`, off-hand twin `hwp_hcannon_oh_0N`, the pistols' hand
  swap): 6 rounds (assumed), a round worth 1.5 pistol rounds (projectile `mul` 1.2 against the
  pistol's 0.8, same weapon damage), half the rate (600 ms alone). With a pistol in the other
  hand, left click is pistol, cannon, pistol at 0/100/200 of a 500 ms cycle (the lone pistol's
  300 ms between bursts), from whichever hand holds the pistol. plan-firearms-cannon
  20261020-170919 PASS, 19 flags; gaps 99/99/297 both ways, 561-594 alone and for two cannons.
- `HWPFirearmsGun` gains `hwp-mixed-with/-length/-blocking` (a third cycle while the other
  hand's marker is the other gun kind) and logs `<skill>: cycle N ms` when its cycle changes.
- Engine fact (source, then measured): `PlayerSkillDirectional::Update` sets
  `m_skillLen = max(m_animLen, m_timeline.GetLength())` every frame (PlayerSkillDirectional.as:107),
  so a cycle shorter than the timeline's last entry is stretched to it. The cannon's 500 ms mixed
  cycle ran 600 (its right-hand round is at 600; 20261020-170115: gaps 99/99/396). The gun now
  resets `m_skillLen = m_animLen` after the base Update; entries past the cycle never fire.
- Engine fact (source, then measured): `anim-length` and `blocking` are read in
  `PlayerSkill::Initialize` (PlayerSkill.as:207-211), not the constructor. `HWPFirearmsGun`
  copied them in its constructor, so `m_fullLen` and `m_fullBlocking` were always 0: a paired
  gun ran the attack scene's own length (two cannons logged `cycle 0 ms` and fired both muzzles
  together every 600 ms, 20261020-170639), and paired pistols' blocking ended at 0. They are now
  copied in an `Initialize` override. The paired pistols had looked right because the wand
  attack scene is about 600 ms, their own anim-length.
- Flamethrower Rifle (`hwp_flamerifle_0N`): the rifle's burst on left click; right click is
  `hwp_attack_flamer`, a `PlayerSkillDirectionalChannelling` (cooldown 0, castpoint 100,
  `mana-cost` 1 per `cost-interval` 100) that shoots `projectiles/flame.unit` every 100 ms from
  `timelines-looping`. flame.unit is the bandit flame spray's RayProjectile (speed 4.5, ttl 500,
  about 68 px, through 3) dealing 25 % weapon damage as fire (assumed numbers). Measured: no
  rounds spent; mana 90 to 73.4 over a 2 s hold (the 20 less regen), and 0.95 left after 9 s.
- The rifles are renamed Grenade Launching Rifle (Field, Marksman's); ids unchanged.
- `LauncherHUD.as` shows the flamethrower's close-up on the off-hand slot for a flame rifle.
- Regression after the Initialize fix, all PASS: plan-firearms-guns 20261020-171120,
  mod-firearms-pistols 20261020-171243, mod-firearms 20261020-171330, mod-firearms-clip
  20261020-171342, plan-firearms-arm 20261020-171438, plan-firearms-reload-cut 20261020-171528.
- bench-weapons 20261020-171745 (15 s, one dummy at 80 px, L1): pistol 24 a hit, two cannons 36
  a hit (1.5x, verified), 57.2 dps against the lone pistol's 60.3. Pistol + cannon either way
  round 120 dps (64 hits, 28 a hit: two pistol rounds and a cannon round every 500 ms), about
  twice the lone pistol and 1.7x dual pistols (70.2): the burst the owner asked for is the
  strongest one-hand loadout. Flamer 114.7 dps (rifle 87.7) until the mana ran out (low for 5.1
  s of 15); 1384 of its 1723 from the flames, the rest burning. The "cannon" row there was not
  a lone cannon: `gl kit` leaves an unnamed slot as it was, so it kept the pistols row's off-hand
  pistol (64 hits, the mixed burst's numbers). The row now names a shield.
- Full Auto Rifle (`hwp_autorifle_0N`): the rifle's burst on left click; right click is
  `hwp_attack_autofire`, an `HWPFirearmsGun` on a 100 ms cycle firing one rifle round (52 %)
  with `spread` 40 (ShootProjectile.as:60: (randf()-0.5)*spread, so +-20 degrees; the burst's
  is 2). Rate, spread and damage are assumed picks. Measured, plan-firearms-cannon
  20261020-173547 PASS (25 flags): gaps 99 ms, 16 rounds over a 1.5 s hold, no mana; the rounds'
  headings (`gl track`, the player to each round's last sight) spanned 35.5 degrees over 11
  rounds, all within +-20, against the burst's 1.5 over 6. A wide round often leaves the probe's
  400 px radius after one sample, so a first-to-last heading drops exactly the wide ones.
- Art (the pixel-art agent): held models `hwp_hcannon_mh/oh`, `hwp_flamerifle`,
  `hwp_autorifle.model` (new `tools/generate/make_gun_models.py`, an ozz mesh reader/writer: all 158
  models round-trip byte-identical), icons and close-ups (`tools/art/icon_art/fa_guns.py`), drops
  (new `tools/generate/make_firearms_drops.py`, sheet now 128x64), cannon rounds and `flame_jet.effect`
  (`tools/generate/make_bullet_art.py`, rounds.png now 128x128). flame.unit now draws flame_jet.
  mod-all 20261020-174139 PASS. look-firearms-cannon 20261020-173754 PASS: the held guns, the flame and full-auto rounds in
  flight, the item icons, and the skill bar's flamethrower and full-auto close-ups (logged
  "flamethrower close-up ... tier 2", "full-auto close-up ... tier 3"). Judged by eye.

## Sorcerer fourth-spec design: Arcane (2026-10-20)

- Zak's design is recorded in `planner/data/`: **Arcane**, with **Blink** as the active
  and **Living Mana** (first drafted as Arcane Vessel) as the passive.
- Blink teleports a dodge distance and deals 25-50 Pure damage around the arrival point
  (6 s cooldown, 20-30 mana). Pure ignores armor and every resistance
  (CompositeActorBehavior.as:721), hence the low numbers. With a dash charge, Blink
  spends it to recast your last elemental spell from where you left, regardless of its
  cooldown or mana cost (the cost is still paid, down to 1 mana), and restarts that
  spell's cooldown countdown from the start;
  players start with 1 dash charge (`MaxDashes`, Modifiers.as:287).
- Living Mana converts the health pool, maximum-health bonuses and health restoration
  into mana. Incoming damage drains mana; reaching zero kills you. Spell costs leave at
  least one mana. Mana regeneration rises as mana runs low, up to +50-150% at empty.
- Passive orbs: **Mana Conduit** restores 33/66/100% of mana lost to damage to the other
  players, as one total split evenly between them; spell costs do not trigger it.
  **Arcane Feedback** empowers the next spell based on mana lost to enemy damage, capped
  at 50/80/120 mana, consumed on casting.
- Blink orbs: **Void Barrier** (replacing Aftershock): for 1 s after Blink you cannot
  take lethal damage. The engine has an unused `Modifiers::UnlethalDamage` that caps a
  hit at current health - 1 (Player.as:475). **Far Step** adds 15/25/35% Blink range.
- Scope: planner design records. Gameplay implementation and GameLab verification remain
  for the in-game work; these mechanics are design intent rather than verified behavior.
- Verified locally: all planner JSON loaded, the design has one active and one passive
  with two orbs each (one to three levels), and the planner HTTP page and data API
  returned successfully. No game was launched.

## Rogue fourth-spec design: Winddancer (2026-10-20)

- Zak chose a survival-focused support Rogue: **Winddancer**. Its active,
  **Protective Gale**, grants increased Evasion to the Rogue and nearby teammates. The
  buff stays with each player as they move. **Second Wind**, the passive, releases a
  healing gust on a successful evade, healing the Rogue and nearby teammates with a
  short cooldown. This is intended to work with the base kit's Sidestep.
- Protective Gale orbs: **Tailwind** adds Movement Speed; **Lasting Gale** extends the
  whole buff's duration. Both have three levels with increasing bonuses.
- Second Wind orbs: **Shared Breath** lets teammates affected by Protective Gale trigger
  healing gusts from their positions when they evade. Those gusts share the Rogue's
  Second Wind cooldown and apply its other orbs. **Lingering Breeze** adds brief Health
  Regeneration after each healing gust. Shared Breath has one level; Lingering Breeze
  has three levels with increasing regeneration strength.
- Evasion, speed, duration, healing, regeneration, radius, mana cost and cooldown values
  remain for tuning. This is a planner design, awaiting gameplay implementation and
  GameLab verification.
- Verified locally: both Winddancer and Arcane load through the planner JSON loader and
  HTTP data API, each with one active, one passive and two orbs per skill (one to three
  levels). The planner page responds successfully. No game was launched.

## The six 4th specializations built: `mods/specs` (2026-10-21)

- The planner designs became a mod, `mods/specs` (requires `core`): six subclasses
  registered by `players/hwp/specs/class_specs.sval` (written by
  `tools/generate/make_specs_classes.py`), one active and one passive each, two or three orbs per
  skill. Commits: a517a8e (the mod, Bannerlord, Winddancer), 290453d (Invocation),
  1f96d2c (Stormbringer), acd02c4 (Branding), ca1cc08 (Arcane).
- Verified: `plan-specs` passes all six sections, 78 checks, in run
  `20261021-163852-plan-specs-lab` (387 s). The section-by-section checks are in
  `gamelab/bots/plan_specs.py`.
- Not verified (need a second player, which GameLab cannot run): teammates in Protective
  Gale and Shared Breath, the Battlefield Standard's ally numbers and Martyr's Banner, and
  Mana Conduit's host relay. Numbers the designs left open were picked and are marked
  assumed in each sval header and on the planner record.
- Icons are placeholders (tinted vanilla icons, `tools/generate/make_specs_icons.py`). The art
  requests went to the pixel-art agent (`art/specs/REQUESTS.md`). Effects are recoloured
  vanilla ones (`tools/generate/make_specs_fx.py`) or vanilla effects as they are.

### Engine facts measured or read for the specs (build 25932569)

- `Player.Damage` (Player.as ~381-630) returns early under `CVars::ChtGodmode`;
  `modifiers.NonLethalDamage` caps the hit at current health - 1; the modifiers'
  `DamageTaken(player, attacker, dmg)` runs before the health is reduced, then death
  below 0.
- A buff's damage over time takes health directly in `m_buffs.Update` (Player.as
  ~1085-1115), bypassing `Damage()` and its modifiers. Living Mana catches it as a health
  change on the next frame instead.
- `Heal.CanApply` refuses at full health (`GetHealth() >= 1.0`).
- Regeneration (Player.as 1241-1248): mana is `ManaRegen x regenMul x ManaGain / Mana`
  a second, health is `HealthRegen x HealthGain` after the regen delay.
- Dash charges: one comes back every `Tweak::BaseDashRechargeTime` (5000 ms) x
  `DashRechargeMul` (Player.as 1254-1265); `GiveDashCharges(n)` clamps and needs
  `PlayerSyncDashes` sent. The dodge is 90 units (players/attacks/dash.sval).
- `Teleport.DoTeleport` (Behaviors/Effects/Teleport.as) raycasts and keeps 0.95 of the
  distance: a 90 unit Blink measured 85.5 px.
- `EffectTrigger::CastSpell` fires only from the targeting-helper input path, not from
  `Skill.Activate`; the specs detect a cast by `m_castingT` leaving -1.
- A `Modifiers::SkillModifier` runs in `ModifySkills`, which resets `m_modDamageMul` to 1
  first; `PlayerRecord.RefreshModifiers()` reapplies them. Arcane Feedback uses this
  (measured: x1.2 at 40 banked mana, run above).
- `tweak/buffs/status_effects.sval:stun_greater` stuns a bandit brute elite (measured,
  `gl buffnear`).

### Arcane details (run `20261021-163852-plan-specs-lab`)

- Max mana 265 + max health 148 = 413 with Living Mana. Health follows the mana fraction.
- A real 30 pure hit drains 30 mana and leaves the health fraction at the mana's. A health
  loss outside `Damage()` (a buff's damage over time) drains 14 of 14.8.
- Blink moves 85.5 px and hits a dummy in range (hp 1.0 to 0.934). With a dash charge it
  replays Static Discharge from the start point and the charges go 1 to 0; without one it
  only teleports. Far Step at 35% moves 115.4 px.
- A recast costing more than the mana left stops at 1 mana (the `floored` counter rises).
  A plain cast can never reach the floor: `Skill.Activate` refuses a cast it can't pay
  for, so the floor only matters for Blink's recast.
- Void Barrier: a 500 pure hit right after a Blink leaves the sorcerer alive at 1 mana.
  Without it, a 300 pure hit from 20 mana kills.
- Regeneration is +15.0 in 4 s at 90% mana and +20.7 at 5% (Living Mana level 1, +50%
  at empty).
- New verbs: `gl damageme <amount> [dot]` (a pure hit through `Player.Damage`), and
  `buffnear`, `dmgmuls` for Branding. `docs/generated/verbs.md` has all of them.

### Planner, audio

- Planner: all 46 records of the six specs carry their in-game id, the game's numbers and
  a status (9f6aa43): tested where `plan-specs` measured the behaviour, built where only the
  orb's numbers are checked or a second player is needed. `planner_icons.py` reads the
  specs' icon sheet.
- Audio (4f7d229): `tools/art/audio_pick` renders vanilla FMOD events offline with the game's
  own `fmodstudio.dll` 2.2.11 (banks read from the install's `res/assets/sound`, nothing
  written there; the NRT WAV writer, so nothing plays). 17 sound slots, 3-4 options each,
  listed in `art/specs/AUDIO.md`; the picker page is a private artifact,
  https://claude.ai/artifact/5u7FtTXXPVJk6hixoda7Ux, whose `picks` collection is read
  back to wire the sounds in.
- FMOD gotchas measured: samples load asynchronously, so an event started straight after
  `GetEvent` renders silent until `LoadSampleData` reports loaded; in NRT mode each
  Studio update mixes exactly one DSP block (1024 samples here), so one long WAV can be
  cut per event by counting updates (the frames came out at exactly blocks x 1024).

### Review fixes and the world sprites (run `20261021-172656-plan-specs-lab`, 80 checks)

A `/code-review high` of 1bff319..HEAD found ten issues, all read off the diff and not run;
these were fixed, and the run above passes with two new checks:
- Arcane's recast ran only `PlayerSkillDirectional`. `Timeline()` now covers DirectionalCharged,
  Position and Automatic too, and only a skill with a timeline becomes the last spell. In the
  shipped kit this never mattered: the Arcane subclass's only spells are Static Discharge and
  the Elemental Orb (`class_specs.sval`), both Directional, so it is a guard (there is no test
  for it; a learn of `lightning_ball` is refused, "no skill lightning_ball in hwp_sorcerer_arcane").
- Arcane Feedback's bank now goes only to an elemental spell, never to Blink (`arc_feedback_blink`:
  used 1 -> 1 after a Blink -> 2 after Static Discharge).
- The cost of Blink's recast and of Pyrebrand's refund is `Specs::ManaCost`, worked out the
  way `Player.UsePoints` does it (Player.as 776-790): the max and current percentages, flat,
  `SkillCostMul`, the multiplier and the modifiers' `UsePoints` (pure: `UsePointsCost.as`).
- Pyrebrand: a brand that ends without a claw (its victim dies with nobody within 100) now
  starts the full cooldown (`brand_lone_cd`: 7912 ms left). Brands that run out in the same
  frame all come off before any of them claws, so one claw cannot feed the next.
- Released Essence: the claw's elite and boss victims are watched for 1 s, since the host
  decides the kill and a client sees it frames later. A death in that second gives the stacks.
- Mana Conduit: shares add up and go out every 250 ms; the host splits a float and the
  teammate keeps the fractions until they make a whole point. This is still unverified with
  two players.
- The Battlefield Standard's plant keeps the skill's conditionals (only the cooldown and cost
  are skipped).
- Living Mana's binds are read every 250 ms, not every frame.
- Not changed: the read-only verbs `hasbuff`, `bind` and `dmgmuls` stay in `gamelab-hands`
  (`Verbs_specs.as`), as the read-only verbs of the other plans do (Verbs_bench, classesa/b,
  farming, firearms).

World sprites: the pixel-art agent drew the four strips in `art/specs/fx` (`tools/art/icon_art/sp_fx.py`).
`tools/generate/make_specs_fx.py` packs them into `effects/fx.png` (256x128: sigil 0,0; orb 96,0; claw
0,24; standard 0,72). They are used by:
- `branded_sigil.effect`: the sigil above a branded enemy, seen in run `20261021-171214`;
- `claw.effect`: the claw, with the vanilla fire impact (`pyrebrand.sval claw-effects`);
- `orb.effect`: the orb, over a smaller vanilla lightning ball (`torrent.unit`);
- `standard.effect`: the standard's flag, carried in frames 0-1 and planted in 2-3.

The claw and the orb draw, but at 640x360 the shots don't show them clearly.

Measured: an effect whose longest sprite is short can stop drawing altogether. The standard,
with the vanilla flag's 32 x 125 ms frames gone (about 1 s left), showed nothing, not even
its ring (tmp runs `20261021-172055` and `-172204`). The vanilla effect minus only the shadow
still drew (`-172421`). An invisible 4000 ms sprite brought back both the ring and the flag
(`-172522`), so `make_specs_fx.py` writes one.

## Deadeye and Aerotheurge: Noah's PR #4 version in game (2026-10-21)

The Ranger's and Wizard's 4th specs now follow the planner after Noah's PR #4 answers. Only the names and
lang keys changed: the skill, orb and subclass ids are kept (`hwp_ranger_stormbringer`,
`hwp_wiz_tempest_torrent`, ...) so saves still load. Run `20261021-212606-plan-specs-lab`
passes, 17 checks.

- **Gathering Winds** now gains its stacks from kills. A `Modifiers::TriggerEffect` with
  `trigger "kill"` fires from `Player.KilledActor` on the killer's own client. The gl verb `kill <r> <filter> me`
  makes the local player the killer, which is how the lab tests it. Every 5th kill
  (`HWPSpecsKillTailwind`) adds a stack. Noah wants each stack to expire on its own, 4 s after its kill,
  so `Stormbringer.as` keeps one expiry per stack. The stack def's 4100 ms timer is only a backstop.
  - Verified: `storm_gw_stack` (stack 0 after 4 kills, 1 after 5).
  - Verified: `storm_gw_expiry` (two stacks 2 s apart: 1 left at 4.4 s, 0 at 6.6 s).
  - Verified: `storm_gw_cap` (35 kills stop at 5 stacks).
- **Level-scaled Action Speed** follows the Conduit pattern: 25 buffs `tailwind_<lvl>_<n>` in
  category `hwp_tailwind`, each with category-level n and SpeedMul on move, attack and cast speed of
  1 + pct x n. The buff is re-applied every 250 ms for 600 ms. Verified: `tailwind_2_5` is on
  at 5 stacks.
- **Static Charge** gains a stack on every spell cast, via the `castspell` trigger, which runs before the cost.
  A cast counter limits the crit's extra stack to once per cast (`HWPSpecsStaticCrit`).
  The 10 s timer is reset by each new stack.
  - Verified: `inv_sc_cast` (two casts give 1, then 2).
  - Verified: `inv_sc_timer` (three stacks held 11.5 s after the second cast, all gone 10.5 s after the third).
  - Assumed, not tested: the crit stack, because the lab can't force a crit.
- **Lightning Rod** (`hwp_wiz_tt_lightning_rod`): the torrent's zap count and radius now come from
  binds (`targets-bind tt-zaps`, `radius-bind tt-radius`, base 3 and 70). Thunderclap's radius uses the
  same bind. At rare, the orb sets 5 zaps within 95. Verified: `inv_orb_binds`.

## 4th-spec icons picked (2026-10-21)

The user picked all 49 spec icons over two rounds of the picker
(https://claude.ai/artifact/PSk1d9NwASasB5zqmnccNq, db collection `picks`; round 1 ids are `specs.<name>`,
round 2 ids `specs2.<name>`). Round 2 redid the 13 picks that had notes, every Deadeye icon and
every Aerotheurge icon. Three picks were "keep" (the round-1 icon stays): Gathering Winds, Wind
Ward, Mana Conduit. `make_specs_icons.py` now paints all 49 with no placeholders. The atlas cells
are unchanged, so no new run was made; the icons are not yet seen in game.

## 4th-spec sounds wired, icon round 3 (2026-10-21)

Icon round 3 (`tools/art/icon_art/sp_r3.py`, picker ids `specs3.<name>`) redid the 24 icons that
were not unique: the six spec emblems (still placeholders) and 18 recolours, shrunken copies or
reused motifs. The user took 6 new ones (the Deadeye, Winddancer, Bannerlord and Branding
emblems, Lightning Rod, Feared Crest) and kept the rest, the Arcane and Aerotheurge emblems'
placeholders included.

Sounds: the user's 17 picks from the audio picker (https://claude.ai/artifact/5u7FtTXXPVJk6hixoda7Ux)
are wired, every event checked against the banks' own list (`fmod.py list`):
- Swapped in place: the sval and unit PlaySounds, and Branding.as's claw (`wisp_fire_explode`).
- Thunder Orb: `Projectile::AttachedLoopingSound` (vanilla, NewProjectile.as:849) for the
  loop; HWPSpecsZap takes a `sound` param played once per apply that zaps anything (the
  tick's zap; Thunderclap's burst on the way out, so only with the orb); HWPSpecsStaticRelease
  takes one for the release.
- Battlefield Standard: the sound moved out of the skill's `cast` actions, since the plant is a
  recast of the same skill and would have played the raise sound too. Bannerlord.as plays the
  war cry on a raise, holy_banner on the plant and holy_banner_end when it ends.
- Blink's vanish plays through `SoundEvent.PlayTracked` with `SetVolume(2.0)`, as the user asked
  for it twice as loud. Assumed, not measured: FMOD treats an instance volume above 1 as gain.
- Void Barrier's save: silent, by choice.
- Measured: `out` is an AngelScript keyword. A local named `out` failed to compile
  (`Expected expression value`, run `20261021-224619`).
- The lab is muted, so a run only shows that nothing errors, not how anything sounds.

## Essence Extraction reworked to the planner (2026-10-21)

The planner's warlock-spec4-passive (the user's edit, b081110): "Magic weapon attacks now also
count towards gaining stacks of Essence, with 2 second cooldown. Essence stacks gained from
branded enemies have their effects trigger twice." Built in `branding/essence_extraction.sval`
and `Branding.as` (HWPSpecsEssenceHit, GainEssence). Passed in run `20261021-232748`.
- Vanilla Drain Essence (`players/warlock/skills/drain_essence.sval`): a SkillTriggerEffect
  on hit and spellhit with skill-tags melee and timeout 250. Its effects are the stack, the Drain
  Blood bleed (bleeding-stacks, bleeding-chance), the PlaySound, `gain_essence.effect`,
  HPBasedHeal (drain-life-amount x max HP) and GivePercentageMana (drain-energy-amount x max mana).
  Binds belong to their own skill, so GainEssence reads Drain Essence's through BindF and BindI
  (`PrepareSkillFetchData`) and does the same things in script.
- Magic weapons: every arcane-tagged weapon attack (`players/attacks/*.sval`). That is staff,
  wand and tome (fire, ice or lightning), plus the Holy DLC scepter and lantern (`holy_weapon`).
  No melee, ranged or shield attack has the tag. The class check in `EquippedItems.as` MayEquip
  is commented out, so any class equips any of them.
  - Holy DLC gear has the conditional `dlc has holy`. GenerateItem returns null for it in the lab
    (`equip mainhand_scepter_01`, run `20261021-230738`).
  - The hit trigger is weapon damage only, main and off hand (`PlayerBase.as:869/881`).
  - The warlock's off-hand tome casts a glyph at its own feet (SpawnUnit, no target), so a dummy
    away from it is never hit.
- TriggerEffect starts its timeout on every matching hit, whether or not the effect then applies
  (`TriggerEffect.as:157-169`). So the melee trigger with the same tags and the same 250 ms
  timeout fires on the same hits as Drain Essence's own.
- "Trigger twice" is read as two gains (assumed). The project-plan session asked the user and got
  no detail. Measured: 4 Demon's Tails on a branded elite gave 4 second gains and 8 Essence. Wand
  hits gave 2 gains in 3.3 s at ee-cd 1750, and 2 gains on a branded dummy gave 4 Essence. The max
  stays 10.
- Test fallout: with the doubled Essence, the old Released Essence step's elite died to the
  tails' own brand claw early (Essence Empowerment +24% fire; run `20261021-230738`), so the step
  now spawns a fresh elite. Proliferation's 3 s brand ran out inside the 2 s of wand hits, so it is
  taken off first.
- Lightning Arrow's Tailwind Catch is flaky: catches out of 3 returning arrows were 1, 3, 2, 0 and 3.
  `storm_catch` also read the catches and the Tailwind count in two status reads a second apart,
  which can straddle the 4 s expiry; it now takes one read. A swept-segment catch test
  (from-to segment within 12 px) caught 3 of 3, but the back hits went from 1 to 0, so it was
  reverted. The cause is not understood yet.

## GameLab setup and portable compiler discovery (2026-10-21)

Prepared this checkout for the overnight QA sweep. `doctor --fix` installed the locked
Python dependencies in `.venv`, found both games through Steam, verified the existing
HoH2 build pin (25932569), backed up the saves, generated the isolated lab environment,
extracted both games, imported the HoH1 pets/levels/campaign/class art, generated 208
class-swapped units, and generated the pet dye copies. No build re-pin was needed.

- The original sandboxed Steam check said stopped because `tasklist` returned Access
  denied. The reviewed command outside the sandbox correctly detected the running
  client; no Steam process was started and no readiness gate was bypassed.
- Installed the portable x86_64 GCC 16.2.0 / MinGW-w64 14.0.0 UCRT compiler from the
  [official WinLibs r1 release](https://github.com/brechtsanders/winlibs_mingw/releases/tag/16.2.0posix-14.0.0-ucrt-r1)
  into `gamelab/fixtures/cache/toolchain/mingw64/` (gitignored). The downloaded ZIP's
  SHA256 matched the release sidecar:
  `c1f52294597c0b73786b2a78eb5d176d89226d2f21875eab75e783a8b1cefcc4`.
- `gamepaths.find_gcc()` keeps an existing PATH compiler first, then finds local
  `mingw64` or `w64devkit` copies. Doctor and bootstrap use the same discovery and
  add the compiler bin directory only to compiler child environments. System PATH,
  compiler architecture checks, build checks and save confirmation gates are unchanged.
- `export-datatables` PASS, run `20261021-234735-export-datatables-lab`: all 326/326
  sval files exported; generated trees match the manifest, including the HoH1 tree.
- `null-payload` PASS in 13 s, run `20261021-235153-null-payload-lab`: probe, frame,
  isolation and clean teardown assertions passed. User saves/config, install resources
  and foreground focus remained unchanged.
- A fresh `.\.venv\Scripts\python.exe -m gamelab doctor`, with no compiler PATH
  override, reports **green**. Use that interpreter or `uv run python` for GameLab;
  the system Python does not contain all project dependencies.
- Verification: `tools/compiler_selftest.py` passed 7 tests (discovery precedence,
  local fallbacks and child environments); `tools/doctor_selftest.py` passed 78
  checks for save gates, HoH1 discovery/imports, smoke diagnostics and pet dyes.

The 44 real save files were copied and re-hashed into
`saves-backup/2026-10-21T23-41-09/`. Recovery command, only if a restore is wanted:
`.\.venv\Scripts\python.exe tools/saves.py restore --from 2026-10-21T23-41-09`.
The overnight mod QA sweep has not been started by this setup session.

## Overnight QA baseline and coverage inventory (2026-10-22, in progress)

The sweep began at 00:20:52 Central with a 10:20:52 deadline and the final hour reserved
for regression and handoff. `docs/QA_OVERNIGHT.md` is the resumable ledger; the four
`docs/generated/qa_*_inventory.json` files track priority skill/orb/rank expectations and
all 31 module dependency sets. Inventory rows remain UNTESTED unless fresh runtime
behavior proves their specific expectation. A load or bind check is not an effect check.

- Corrected `mod-all`: its old list omitted `specs`; the new list exactly equals the 31
  module manifests. Run `20261022-003459-mod-all-lab` passed town load, clean teardown
  and all isolation checks. This does not prove every module's gameplay behavior.
- Original-code `plan-specs` run `20261022-003808-plan-specs-lab` failed the Branding
  doubled-Essence equality. Logs identify test contamination: Proliferation shortened
  the brand and Released Essence paid out when the elite died during the hit loop.
  The measurement setup is being isolated without changing gameplay or widening the
  equality assertion; the original failure remains in the ledger and artifacts.
- Original-code `plan-classesa` run `20261022-004605-plan-classesa-lab` failed
  `trident_thrust_hits` (front and side target HP unchanged). Cause is unresolved;
  a bounded activation/settled-target diagnostic is prepared before any source repair.
  `plan-classesb-a` run `20261022-004840-plan-classesb-a-lab` passed its existing checks.
- Existing Firearms A/B, both orb suites, guns, cannon, arm and reload-cut baselines
  passed so far. Each exact run ID and source fingerprint is in the ledger and serial
  JSONL journal. New per-magazine crit, Hoarder unequip, rank and arsenal checks are
  not covered by those historical assertions and are queued separately.

No gameplay-source repair or full-coverage claim has been made at this checkpoint.


## Overnight QA checkpoint (2026-10-22, 04:00 Central; still in progress)

Four gameplay repairs now pass their retained reproductions: Shadow Strike uses the
native landing explosion for damage/stun (030624); Riposte uses flat melee-only
AddThorns instead of scaling reflection (021550, 18 control/rank cases); Steady
Hands/Cool Head uses each gun's own remaining magazine for gun crit damage (030332);
and Ordinance Hoarder's charge HUD clears while its launcher skill is absent,
preserving the bank (030527). Original failures and exact source fingerprints remain
in docs/QA_OVERNIGHT.md and the per-batch JSONL journals. These scoped passes do not
prove the outstanding middle ranks, new arsenal/orb cases or save transitions.

Full mod-all 032859 and all31 individual mod-ID cases pass, mostly load/self-check
scope. Expanded54 legacy all-content scenarios from the old29-module set to all31,
including specs and valuables, without removing assertions. Global/per-skill zero
crit control 032933 passes, and Lingering Tempest 033415 passes native HP/lifetime
observations. All three Lasting Gale, Tailwind and Lingering Breeze ranks 031218 pass
their observed duration/movement/expiry effects. Shared Breath ally behavior remains
blocked without a second real client.

Return 033153 still loses an outer fan arrow at a wall before its turn, consistently
in all3 ordinary trials. Static 033017 native phase events show an old Thunder Orb
critical hit adding an extra stack after a new noncritical MagicMissile cast. Its
15745-character final event exceeds GameLab's15000-character print limit; retained
phase events establish gameplay independently. Repairs are staged pending the next
serial runtime boundary. Gale's prior failure was invalid readiness/Sidestep test
setup; its corrected rank sweep and ordinary HoH1 integration are in progress.

Added optional restart town/resume selection with explicit merged state readback;
recipe probes, exact enabled mods, muted profile and all launcher isolation gates
remain active. Native unequal-hand Firearms save/resume is still untested. No user
installation/config/save files were changed, no parked class status was changed,
and no full-sweep completion is claimed. See the ledger for the remaining queue.


## Overnight QA checkpoint (2026-10-22, 04:55 Central; incomplete)

Thunder Orb now keeps a shared token for each actual cast, including periodic and
destroyed effects, so a newer spell cannot rearm an older orb or consume another
orb's first-critical bonus. Native DamageActor/CriticalHit paths remain intact;
release damage retains Static Charge attribution/exclusion. Original 042233 and
042350 preserve valid TT?MM and TT?TT failures. Scoped TT?MM repair 042809 passes;
its same-TT neighbor is queued. Non-TT delayed projectile attribution is unverified.

Returning arrows now protect the first wall turn from duplicate native callbacks,
undo oblique projectile reflection through the same normal, and sweep only actual
returning movement for the catch. Valid 044257 passes all3 ordinary and all3 coarse6x
stress cases with damage and actual3 Tailwind stacks. Earlier 042925 remains INVALID
because res/editor metadata differed; its historical before/after values are unknown.
Five later directory/content snapshots were stable, and the bounded diagnostic run
retains identical full res dictionaries. Added exact isolation-res.json diagnostics;
no isolation comparison or other gate was relaxed and no installation file was edited.

All5 Standard self-DR/free-plant/expiry ranks 040543 and Righteous self-duration/
movement/attack/reversion ranks 040406 pass. Firearms magazine edge 040044 passes23
retained bot rows (21 unique, repeated controls preserved). Native save/resume,
arsenal and wider rank/orb cases remain pending. Seven shared restart tests pass.

Broad-m's56-case serial queue and frozen source hashes are retained under results;
143verbs are current after adding the bounded native Wizard first-impact observer.
New Branding rank/orb/rate cases are prepared and source-reviewed, with no runtime
claim yet. Full31-module smoke evidence does not stand for remaining functional,
UI/settings, persistence, failure or multiplayer coverage. The full goal remains active.

## Overnight QA checkpoint (2026-10-22, after 06:35 Central; incomplete)

Stash sorting mixed Frostbrand and Warhammer by item level because both custom IDs
were classified as `mh`. The original four-item failure 061238 is retained. A narrow
slot-matched `hwp_mh_`/`hwp_oh_`/`hwp_2h_` family correction passes the original
reproduction 063606 and an eight-item vanilla/Firearms/custom neighbor 063629,
including item conservation and repeated-sort idempotence. Untyped IDs retain their
old family rule. Complete31-module load063532 passes on the same source fingerprint.

The resource isolation investigation captured editor directory size4096 to0 with
unchanged mtime and25 unchanged file hashes. Windows documents directory size as
undefined (WIN32_FILE_ATTRIBUTE_DATA). The new read-only manifest compares recursive
file bytes/SHA256/size/mtime, directory paths/types/mtime, and explicit reparse targets,
failing closed on unreadable entries or observed races. It excludes only undefined
directory size; the outer equality gate remains. Negative controls pass9 tests with2
symlink-privilege skips; actual Windows junction traversal, retarget and cycle tests
pass. Earlier INVALID runs retain that verdict. Later native runs pass all isolation
checks. This is a harness repair, separate from the seven gameplay repairs.

Firearms 054758 passes actual own-hand critical damage controls and 055033 passes
unequal magazine/factor preservation across a native floor transition. Resume 055214
failed fixture materialization because its recipe used nonnative mod aliases; the
corrected fixture is queued. Arsenal 055606 completed all72 cases:68 damage paths
passed and4 dealt zero target damage despite valid equipment/ammo. A bounded eight
path regression uses denser target geometry; all original outcomes remain. No weapon
gameplay fix is inferred from the four misses yet.

Gale 050230 verifies all5 ranks with complete native timed observations. Arcane 050619
verifies plain Blink at all5 ranks; Far Step clipping required a certified destination
fixture, and Living Mana coefficient coverage remains partial. Deadeye 050849 stalled
on a missing QA texture; that fixture dependency and masked-first-error cleanup were
corrected after cause inspection and one isolated lab reset. Corrected cases remain
unverified until their new native runs finish.

Class runs 061712/061850/062027 cleanly rejected the same invalid cloak fixture before
ordinary combat. Native Equipment.as computes back_2b10's requirement as Vit11,
not the previously assumed5. The corrected matched fixture explicitly checks an empty
back, four legal seeded rare20 armor pieces, common20 class weapon and57 earned
primary points. Controlled death/town return and exact base save/load passed within
the failed setup runs; boss/reward/ordinary survival and acquired-reward persistence
receive no credit from them. The new ordinary three-class batch is running.

The final-hour reservation and10:20:52 Central deadline remain unchanged. The ledger
and granular inventories distinguish prepared cases from measured behavior; extensive
skill/orb, module functional, transition and multiplayer coverage remains open.

## Overnight native checkpoint (2026-10-22, after07:17 Central; incomplete)

Cold Firearms resume 064827 and dense eight-path arsenal 065040 pass their scoped native effects; original failures remain. Static same-TT 065338, corrected Arcane 065457 and Deadeye 065727 pass their declared cases with exact coefficient/cadence/lifecycle gaps retained in the granular Specs inventory.

Class 070416/070724/071026 each validates two ordinary native floor transitions with normal path/use. Full runs remain FAIL: floor3 mandatory Bandit encounter/closed-door objective is not handled by the driver; death/no-route outcomes do not establish a class defect. Boss/reward/town completion remains unverified. The Python-only exit adapter derives prefab rotation, verifies the actual unique physics sensor and native top usable, then requires a real live-floor change; it never executes the exit script or sets transition flags.

Priority-v runs36 prepared Firearms/Specs cases serially under unchanged isolation gates and frozen queued source. No full-coverage completion is claimed; see QA_OVERNIGHT and the four inventories for exact scopes, fingerprints, gaps and the deadline.

## Overnight build and native checkpoint (2026-10-22, 09:10 Central; incomplete)

Eight scoped gameplay repairs now have passing reproductions: Shadow Strike,
Riposte, per-gun magazine crit, Hoarder HUD cleanup, Thunder Orb cast attribution,
returning-arrow catches, custom weapon-family stash sorting and Dragon's Breath
patch persistence. Historical failures, invalid runs and fixture/oracle failures
remain retained. The final native regression set and newly corrected measurement
fixtures are pending, so these separate passes do not establish final-code or
full-sweep completion.

Dragon's Breath had lost five of its six authored cone patches per shell to the
native ordinary summon cap of one. The new subtype retains DangerAreaBehaviorP
and exempts only its own producer through the native infiniteSummons list; damage,
TTL binds, six-patch geometry and ownership remain unchanged. Run 085158 passes
both qualities with two shells and twelve patches each: actual target losses
1037.121 and 2656.579 HP, exact initial TTL 1000/3000 ms, 500 ms frequency, positive
countdowns, subsequent cadence, terminal expiry and an absence tail. No trace is
truncated. Grenades 085345 also passes all nine rank-quality cases using native
countdown observations. Earlier wall-span and censored observations retain their
original verdicts.

The current granular inventories record 45 scoped PASS, 5 PARTIAL and 10 UNTESTED of
60 built fourth-spec skill-rank rows, plus 37 scoped PASS, 24 UNTESTED and 4 ally BLOCKED
of 65 orb-quality rows. The partial skill rows retain Living Mana's exact-regeneration
coefficient gap. Firearms records 26 of 75 orb-quality rows with scoped passes; its
new 60-row skill-rank matrix remains UNTESTED, separate from existing baseline and
focused gun/ammo/persistence observations. True co-op and broader legal combinations
remain unverified. Debug counters and source review do not add runtime credit.

The three hidden HoH1 ports remain hidden. Their full 31-module ordinary cases each
complete two native floor transitions, but all three full runs still fail before
the final boss; the driver omits floor 3's mandatory Bandit encounter/unlock objective.
Boss/reward completion, natural town return and acquired-reward persistence receive
no credit. Of 39 effective skills, only Shadow Strike and Riposte have scoped granular
passes, at ranks 1/5 with their retained controls; the other 37 skills and intermediate
rank effects remain open. Nine selected-mastery save/reload combinations are untested.
Controlled base-save/death/town-return evidence stays separate. There are no built
HoH1 orbs, and parked or planner-only content remains excluded.

At the clean native boundary, `.venv/Scripts/python.exe -B tools/build.py` completed
with exit 0 and generated all release assets. The 32 `dist/` archives comprise 31
individual modules plus `HammerwatchPlus-All.bin`. Readback verified every header,
metadata record, unique path set and decompressed payload against current release
entries; All contains their exact 955-entry union, with no GameLab/local-only paths.
All-in-one SHA256:
`8d42ca89b379f7bb4ada76085fa6cc1e5ec3c28d6aacbdd4970393c0ecf01274`.
The complete 32-file hash manifest is retained at
`gamelab/results/qa-20261022-dist-build-manifest.json`. Post-build
`tools/build.py --check`, `tools/list_verbs.py --check` and `git diff --check` pass.
Packaging verification does not replace the pending final native regressions.

## Overnight regression and handoff checkpoint (2026-10-22; incomplete)

Eight gameplay repairs retain passing native reproductions: Shadow Strike, Riposte,
per-hand magazine crit, Hoarder HUD cleanup, Static Charge cast attribution,
returning-arrow catches, typed weapon-family Stash sorting and Dragon's Breath
patch persistence. The required final14 regression scopes all passed at their
recorded fingerprints. Final magazine 093247, Hoarder 093432, Riposte 093528 and
Shadow 093637 join the final native Static/Return/Stash/variant proofs. Later changes
only extend read-only GameLab dead-player mana telemetry; relevant production and
release payloads remain unchanged. The manifest explicitly separates these epochs.

Granular fourth-spec coverage is55/60 scoped skill-rank PASS and5 LivingMana PARTIAL.
Orb qualities are47 PASS,3 PARTIAL,11 UNTESTED and4 ally BLOCKED out of65. Font/Conduit
093729 passes independent primary/cast timelines and exact mana refunds; Provisions
094004 passes earned caps, exclusions, source-CD deltas and expiry; Feedback 094540
passes all9 real-input casts, bank caps, consumption, multipliers and reversion.
Ward proves actual185/170 incoming HP loss and expiry200, but native Refresh averages
old/new intensities while stacks ramp, so exact settled coefficients remain PARTIAL.
Barrier proves protection, mana drain and expiry death in 094732, but its precise
post-death assertion was unavailable. The new read-only field compiled in 100030;
that fresh Barrier run failed geometry before any effect trial and grants no credit.
Branding/Gale lane failures likewise executed zero ability trials. All originals stay.

Firearms has10/60 skill ranks scoped PASS,10 PARTIAL and40 UNTESTED; orb qualities
are42/75 scoped PASS,32 UNTESTED and1 true-co-op BLOCKED. Elements 095401 retains
340000 native distribution rolls across five base ranks and12 weighted qualities,
plus real gunfire/HP at every base rank. Orb-specific natural projectile frequencies
and damage amplitude are separate gaps. Frag cooling-refusal trials were issued
only after native cooldown zero; Focus's additive chance expectation contradicted
native complementary-probability stacking. Both five-rank sets stay PARTIAL with
all raw FAILs retained. They are not additional gameplay defects or balance changes.

Bloodlust/Judgement 095729 adds all10 controlled native kill-hook rank effects:
health gains10/20/30/40/50 and mana3/4/5/6/7. The HoH1 matrix is now4/39 skills and
14/191 positive-rank slots scoped PASS;35 skills,177 rank slots and9 selected-mastery
save combinations remain untested. Every ordinary full31 class run still fails
before the final boss after two actual floor transitions. Implementing the driver's
floor3 Bandit encounter/unlock objective remains necessary before claiming ordinary
boss, reward, natural town-return or acquired-reward persistence coverage.

Additional functional scopes pass: settings search and two-tab stash save/restart
095605 (24 runner assertions), Architect native picker/pricing 100154, controlled
Strongbox/Abyss no-reward timeouts 100238/100326, gun-arm 100414 and native town object
rebuilding 100615. Fresh standalone dependency/load cases 100507/100522/100537/100552
pass for all four repaired modules. Module axes retain uncovered UI/tooltips,
settings, successful rewards, persistence, interactions and true-co-op limits.

Native-visibility final doctor is green, including Steam, HoH1 imports, pinned build
25932569 and backup gates. The sandboxed report's Steam visibility refusal is retained
separately; it did not change setup. Post-build override/verb/diff checks pass. All32
release archives remain verified against actual production sources; the all-in-one
contains exactly955 release entries and has SHA256
8d42ca89b379f7bb4ada76085fa6cc1e5ec3c28d6aacbdd4970393c0ecf01274.
The durable package manifest is gamelab/results/qa-20261022-dist-build-manifest.json.
Native isolation guards preserve user config, saves, install assets and input focus.
No parked classes, planner-only designs, IDs or balance contracts were changed.

The complete sweep is not achieved. QA_OVERNIGHT and the four granular inventories
are the resumable record; time exhaustion is a stop condition, not completion.

Final native mod-all 100827 passes the exact31 stack after the read-only Probe change.
The focused101134 case then verifies fractional dead mana12.375 against independent
raw record telemetry and integer12; all8 gates/12 runner assertions pass. This adds
no Barrier ability credit. Module inventory now retains217 axes:31standalonePASS,
23functionalPARTIAL and163UNTESTED, plus9 scoped native-feature PASS records. The
complete sweep remains incomplete at its10-hour limit. Resume commands, unresolved
fixture/oracle causes and required next coverage are in QA_OVERNIGHT; machine-readable
counts and the32-archive hash are in docs/generated/qa_overnight_summary.json.


## Resumed full sweep ? no time limit (2026-10-22)

The user removed the original overnight deadline and activated the goal again. Work remains in progress; the original deadline/final-hour notes below are historical. Verified scoped coverage now includes60/60 fourth-spec rank cases,49/65orb qualities (nine fresh Branding qualities awaiting granular audit; maximum combo failed),20/60 Firearms ranks,42/75orb qualities,62/191HoH1positive ranks and9/9mastery save/reload combinations. Native stat-only scopes remain separate from combat/cadence/mitigation.

Fresh full-stack `mod-all 20261022-111422` and minimal `null-payload 111454` compile/load checks passed with the read-only per-frame resource observer. `qa-firearms-ranks-base 111509` and `qa-specs-living-mana-coefficients 111830` passed; exact per-run hashes are in the ledger/journals. `qa-specs-branding-orbs 113033` now obtains strict fine-grid/native-ray geometry through normal walking but fails the maximum-combination check. `qa-classes-gladiator-hoh2-run 112028` reached Keep3 and died during objective travel; no class/encounter bug is inferred. Controlled endgame weapon tests 112325/112427 failed native equip requirements before attack/parry testing: ilvl35 requirements use unbounded vector interpolation at34/9, not the high endpoint at level10. A QA fixture correction is staged; no production change is inferred from these setup failures.

The source is frozen during each serial GameLab batch. Remaining ranks/orbs, legal interactions, ordinary run lifecycles, UI/acquisition and module functional/persistence/failure paths remain required. See `docs/QA_OVERNIGHT.md` and `docs/generated/qa_overnight_summary.json`; previous repair regressions and all failures are retained.


## Resumed sweep checkpoint (2026-10-22; still active)

The full sweep has no time limit. Scoped native coverage is 60/60 fourth-spec rank rows and 61/65 orb-quality rows (four require true co-op), 60/60 Firearms rank rows and 71/75 orb-quality rows (three Reload rows await a corrected idle-timer test; one requires co-op), and 118/191 positive HoH1 ranks across 26/39 abilities. All nine selected-mastery save/reload combinations pass. These counts cover the recorded effects, not every amplitude, boundary, interaction, UI or ordinary lifecycle requirement.

Two additional gameplay repairs are verified: Branding no longer retains the Essence damage bonus after consumption, and Gladius now deals native weapon-scaled damage instead of zero. Gladius first-contact damage passes at all five ranks in `qa-classes-gladius-collision 20261022-145123`. Current full-stack load passes in `mod-all 145021`; all 31 modules also have standalone load evidence. Full module functionality remains incomplete.

The current serial batch is finishing Branding quality combinations and Sphere acquisition/UI prerequisites. Reload's expired negative input timer and Grimoire's stationary-glyph target distance are source-reviewed QA corrections awaiting native reruns. A Branding combination failed its clear-lane setup before any combat trial; it remains recorded and under investigation. Ordinary runs also need a source-correct reward-window input flow before boss/reward/save coverage can be claimed.

The earlier 32-archive package verification predates the Branding and Gladius repairs. Those archives are historical; current-source packaging and final regressions remain required. The detailed source epochs, original failures and remaining work are retained in `docs/QA_OVERNIGHT.md` and the generated inventories.


## User-requested PR wrap (2026-10-22)

The user requested a natural stopping point for a large remote PR; the goal is paused, not complete. Native batch `resume-n-main` terminated cleanly after15of17cases:8PASS/7FAIL, source `e58285ce6d1c63ff3490096f91047b5e255453981589d8078a5a10f15f8f20c0` unchanged across every case. Essence cadence and the corrected ordinary Gladiator pilot never started. LastStats/ChatLinks failed fixture prerequisites, Burst/Shadow failed fixture return/landing control, and Static-MM exceeded a parent path-query timeout before a gameplay trial. All original outcomes remain recorded.

Authoritative scoped totals: fourthspec60/60ranks and61/65orb qualities (4trueallyblocked); Firearms60/60ranks and74/75orb qualities (1co-opblocked); HoH1 29/39 skills, 136/191 positive ranks, 9/9 selected-mastery saves. Ordinary own-active/boss/reward/town/death/save coverage, acquisition/UI, exact remaining mechanics/interactions and broad31-module behavior remain open.

The reviewed21-file O-v2 QA bundle is deliberately UNAPPLIED. Its manifest/payloads plus deferred observer/design work are preserved in an ignored local recovery archive indexed by `docs/generated/qa_deferred_work.json`; they are not installed source or runtime passes. Both essential production additions, `mods/classes/players/hwp/gladiator/projectiles/gladius.unit` and `mods/firearms/scripts/HWP/Firearms/Magazine.as`, must accompany the tracked edits.

Current normal packaging now passes:32archives,956all-in-one entries, everydecoded payload equals current source inputs, no localimports or devharness. All-in-one SHA256 `87bcb72411b57255c616a905a041464601022f2de75b4b6b170b7befce48d419`. This supersedes the earlier archive manifest only for package integrity; it is not a packed-game boot or full-sweep PASS. See `docs/generated/qa_pr_archive_manifest.json`, `qa_pr_validation.json` and `qa_pr_checkpoint.json`. The old14-case final-regression checkpoint retains its historical source/coverage limits.


Final PR verification: full-stack `20261022-175415-mod-all-lab` passes all 14 assertions at source `f242a80b25e8c4bdbd048ccf40f0fd7c97a7ce46bdc482c86a6508785878fe19` with clean teardown. The preceding `175056` bootstrap-shutdown access violation is retained; only isolated GameLab saves/appdata were reset before the successful recheck. Nine new source files received formatting-only cleanup, with native tokens/scalars or Python AST preserved. Final normal packaging verifies all 32 archives and 956 all-in-one payloads at this source; SHA256 `87bcb72411b57255c616a905a041464601022f2de75b4b6b170b7befce48d419`. Historical patch contents are preserved byte-for-byte in `docs/generated/qa_historical_patch_artifacts.json`. This adds no ability-coverage credit and does not complete the paused sweep.

## Devil Forgemaster: Penance as an alternate form, icon ideas (2026-10-22)

Planner only, nothing built:
- Sacrificial Penance has its own record (`planner/data/skills/priest-spec4-penance.json`) with
  `alt_of: priest-spec4-active` and `alt_when`. `mine("skills")` leaves alternate forms out, so
  the spec still counts 1 active and 1 passive; the page draws the form inside Necrotic
  Resurrection's card (checked in a headless Edge screenshot of `#priest`). Necrotic
  Resurrection's levels no longer carry the Penance numbers; Penance's own levels do (1/1/2/2/3).
- Icon ideas (`tools/art/icon_art/sp_pri.py`, picker ids `specsP.<name>`, published to the picker
  https://claude.ai/artifact/PSk1d9NwASasB5zqmnccNq): Necrotic Resurrection, Sacrificial
  Penance, Call of Heresy (24x24) and the Heresy stack below 5 and at 5+ (14x14). Below 5 is
  purple; 5+ is red hot, each idea the same letter's motif gone too far, so the two read apart.
  The planner shows no icon for them until they are built (`planner_icons.py` cuts icons from
  the game's atlases only).
- The 5+ icon swaps on the one Heresy stack (the user's call: not two stacks). How to swap a
  buff's icon in script is not checked against the engine yet.
- Penance (the user's rules): mana 50, no cooldown of its own. It shares Necrotic Resurrection's,
  so it can't be used while that is on cooldown. Using it consumes your Divine Favor and starts no
  cooldown, so the skill is Necrotic Resurrection again, ready to cast.
- Round 2 (`tools/art/icon_art/sp_pri2.py`, ids `specsP2.<name>`, same picker). The user's round-1
  picks were Necrotic Resurrection a, Sacrificial Penance a, Call of Heresy c ("but replace the
  sigil with an eye") and Heresy b at both levels. This round has three refinements of each pick,
  with the pick beside them, plus first ideas for the six icons round 1 left out: the spec emblem
  (`pri_class`), the four orbs (Ravenous Lunge, Rot Bloom, Pyre Sacrifice, Deeper Depravity) and
  `hud_devouring`, the status shown during the 3 s lunge-and-eat channel.
- Round 3 (`tools/art/icon_art/sp_pri3.py`, ids `specsP3.<name>`, same picker). These six were settled
  in round 2 and are in `art/specs/override/` (`sp_pri3.py --finals`): Necrotic Resurrection
  (round-1 a), Sacrificial Penance (round-2 c), the emblem (c), Deeper Depravity (a), Ravenous
  Lunge (b) and Rot Bloom (a). Round 3 redoes five of them per the user's notes: Call of Heresy and
  Pyre Sacrifice in necrotic green, both Heresy eyes green (below 5 from round-2 a, 5+ from the
  kept round-1 pick), and the eating status's maw with defined teeth and lips. The icons go into
  the specs sheet when the spec is built (`tools/generate/make_specs_icons.py` has no Priest row yet).
- Round 3's picks: Call of Heresy a, Pyre Sacrifice b, Heresy below 5 a and the eating status b,
  now in `art/specs/override/` (`sp_pri4.py --finals`). Round 4 (`sp_pri4.py`, ids
  `specsP4.<name>`) is only the Heresy 5+ status: the kept round-1 pick with the eye's purple
  round swapped for the green, at three shades; the user took b. All 11 icons are settled.
- They are in the planner: records name them with `icon_art` (the emblem, the three skills, the
  four orbs) and Call of Heresy's `hud_art` (the three statuses), which `planner_icons.py` cuts
  from `art/specs/override/` (14x14 ones centred in the 24x24 cell). Checked in a headless Edge
  screenshot of `#priest`.

## Devil Forgemaster: what building the risen taught (2026-10-22)

The Priest's 4th spec is in `mods/specs` (`scripts/HWP/Specs/Forgemaster.as`, the units made by
`tools/generate/make_forgemaster_risen.py`). Facts measured on the pinned build while building it, each with
its run (`plan-forgemaster-smoke` and `plan-forgemaster`, `gamelab/results/`):

- **`="./x"` resource paths resolve against the unit being loaded, not the file that says it.**
  An enemy's `.inc` (horde_soldier.inc: `./horde_soldier/...`) copied into another folder needs
  the paths absolute, so the generator inlines the `%include "actors/..."` lines and rewrites
  `="./` to the enemy's folder. One include left un-inlined (the generator's regex wanted a
  newline after it and a file ended on its include line) **hung the game at boot** after the
  script compile, with no `[ERR]` line: the harness killed it at 120 s (smoke `20261022-020916`).
- **Effect expressions have no `%` operator**: `pos-y="...%..."` gives
  `[ERR] Effect expression error: Unknown identifier: %` (same run). `rand(i)`, `sin`, `t`, `l`,
  `i` are what the sparkle effects use (`body_glow.effect` is written with them).
- **`ActorBuffList.HasBuff(uint)` matches the def's `m_pathHash`**, not a name hash: the raise
  channel's "is the raising buff still on" check cancelled at once until it passed
  `Buff("raising").m_pathHash` (smoke `20261022-021542`, "channel cancelled: the raising buff ended
  early"; `20261022-021807` after).
- **`PlayerSkillDirectional.Deactivate` starts the cooldown only when the cast passed its
  castpoint** (`m_castingT >= m_castpoint`). A buff with `silence` applied by the cast itself ends
  the cast before that (PlayerTargetingHelper.as:464), so a skill that silences its caster must set
  `m_cooldownC` itself in `NetActivate` (smoke `20261022-021807`: cooldown left 0 after the raise;
  `plan-forgemaster 20261022-022037`: 12116 ms left once set there).
- **Vanilla Divine Protection ships a null aura.** `pri_divine_protection.sval` has a
  `Modifiers::Aura` with `aura-buff` "null" and `aura-range` 1 at its base rank (an upgrade fills
  them in). `Aura::Update` applies `ActorBuff(player, null, ...)` to every friendly actor within 1 of
  the priest, and `CompositeActorBehavior::ApplyBuff` reads `buff.m_def.m_tags` (line 514):
  `Script exception: Null pointer access`. A vanilla priest never has a friendly actor on its own
  position; a summon that has just leash-teleported onto it does, so every leash teleport of a risen
  threw once (`20261022-022037`, "Last script exception repeated" 1-10, each right after a
  `teleport` back). The risen classes override `ApplyBuff` and drop a buff with no def.
- **A unit the XML parser rejects crashes the game.** `Failed to parse XML tree: invalid closing tag
  name, near "</scene>"` on loading a body unit, then the process exited with code 1 (no further log
  line; `20261022-022037`, the raise_all table died at its 4th unit). The cause was in the generator:
  `phantom_rogue.unit` has a commented-out `<!-- <behavior class="StateActorBehavior"> -->` before
  the real one, which the class detection and the body's behavior swap matched, leaving an unclosed
  comment that swallowed the next 10 lines. The generator now strips XML comments first and refuses
  to write when a unit's tags do not nest (`well_formed`: `%defblock` bodies pasted at their `%block`
  lines, every other `%` line dropped, the game's lenient attributes allowed). 237 of 282 units fail
  a strict XML parse for reasons the game accepts: a bare `&` in `effect?a=1&b=2` paths, attributes
  with no space between them (`origin="55 52"layer="-10"`), a repeated attribute (boss_face's
  `face_spawn=` twice) and `%%PARAM%%` in block bodies.
- **Boss skills are gated on level flags.** The `flag is X` skill conditional is `CondFlag`
  (Utils/Conditional.as:398): `g_flags.IsSet(name)`, the floor's flags, which the arena's script
  sets with `SetFlag` effects (`g_flags.Set(name, FlagState::Level)`, Behaviors/Effects/SetFlag.as)
  and a floor change clears. The Face's skills want `boss_skills`, the totem poles' `totem_skills`,
  the Bandit King's last room `room_4`; the Harbingers, Arista and the Bone Serpent run on `isnt
  disable_*` flags and states alone. Until 2026-10-22 a risen boss set those three flags itself every
  second on every peer (`FightFlags`/`RisenFlags`), a floor-wide side effect for the sake of one
  summon; now the generator drops the `flag is boss_skills|totem_skills|room_4` conditional lines
  from the risen's skills (`ARENA_FLAG_RE`: the 11 Face skills, 12 totem pole skills and the Bandit
  King's three dash attacks), and the risen asserts nothing. `SetFlag` is no longer stripped from a
  risen's skills (a boss's phase flags, `stage2`, `stage5`, `boss_dead`, are level flags its own
  skills set and read, and stay); `TargetRandomPlayer` (an IEffect that retargets the actor at a
  random player) is, since on a summon it aims the boss at its owner.
- **`StateActorBehavior` picks its state every 150-300 ms** (StateActorBehavior.as:252): the first
  state in file order whose `transitions` and `target-` conditionals pass wins; a state with
  `state-charges` 0 is skipped (`m_charges == 0`), one on its `state-cooldown` too. The totem pole's
  `state_start`, `state_inactive_*` and `state_*_fall` all have charges 0, so a totem reaches
  `state_active` 200 ms after it spawns on its own; the arena drives the inactive states through
  `SetActorState` effects.
- **The lunge roll at exactly the range.** `distsq <= LUNGE_RANGE^2` includes a body spawned 40
  away, which is where the test bot put every body: at high Heresy the roll ate the Harbinger
  heavy's body before the raise (24% at Heresy 12, `20261022-022037`), and the elite's in the
  Penance test. The bot now spawns test bodies at 60-70 and resets Heresy before each.
- **A skill spends its mana at its castpoint, not when it activates.** `PlayerSkillDirectional::Update`
  calls `UsePoints(true, ...)` the frame `m_castingT` crosses `castpoint` (PlayerSkillDirectional.as:95);
  `CanActivate` only checks it can be paid (`UsePoints(false, ...)`, PlayerSkill.as:352). A cast the
  player's own buff silences before that frame is free: Necrotic Resurrection's raising buff did exactly
  that, so raises and Penances cost nothing with god mode off too (`plan-forgemaster-bosses
  20261022-052506`, pen_mana "226 -> 226"; the earlier "spent 0" of `20261022-022037` was blamed on
  god mode). The skill spent `GetCost()` itself in `NetActivate` from then; since the review of
  2026-10-22 the channel spends it when it completes (`CompleteChannel`), so a cancelled channel costs
  nothing, and a raise's cooldown starts there too (`StartRaiseCooldown`).
- **Divine Favor loses a stack every 5 s.** `stacks_priest.sval`'s DivineFavor block has a `timer`
  of 5000 ms with `add-stack -1`, reset by any gain. A test that sets 5 stacks with `givestacks` and
  then spends 5 s on setup casts a raise, not a Penance (`20261022-052506`: "raise channel", favor 3
  by the status). The bot sets the stacks last, right before the press.
- **31 enemy attack skills in 15 units aim only at a player-tagged target** (`target-conditional`
  `tag has player`: the Face's spews, the Bandit King's, the Judges', the Spider Queen's, the horde
  necromancer's and sorcerer's, the doomsayer's, the boars', the troll ruler's). A risen's targets are
  enemies, which never carry `player`, so the risen Face kept its target and never attacked
  (`20261022-052506`, boss_face "lost 0.0, target 27577"). The generator rewrites those to `hasnt
  player` (anything that isn't a player); the vanilla `hasnt player` conditionals (the retargeting
  skills) stay as they are, with their `TargetRandomPlayer` gone.
- **`DebugLog` prints nothing in the shipped game.** The `DebugLog` action every boss skill carries
  (`PrintTrace("DebugLog: ...")`, Behaviors/Effects/DebugLog.as:39) never reaches the log, so skill
  activity is invisible. The risen have their own trace instead: `hwp forge trace on` logs
  `risen <id> casts skill <i> <class>` the frame a skill's `IsCasting()` turns on, and every 2 s a line
  of each skill's class, `m_restrictions.IsAvailable()` and `m_cooldownC` (`RisenTrace`, read through
  `CompositeActorBehavior.m_skills`). It showed that a boss that "did nothing" for 15 s was casting:
  the fire totem's `ChannelingSweepSpewSkill` fired twice and swept past a lone brute 102 away, Arista
  cast her spike fans and seeds at a brute 16 away, the Face its eye lasers at one 7 away, while the
  Judge caster killed its brute with the dark orb (`plan-forgemaster-bosses 20261022-062616`). The
  test counts a cast attack skill (any class but Utility, Friendly and Triggered) as attacking and
  records the damage separately; the brute is a real enemy and fights back (a risen Face lost 60% of
  its health to one in 15 s). A brute that vanishes from `near` is a kill: nothing else removes one
  from the emptied arena, and the wisps' spew, the court elites' bolts and the Judge caster's dark orb
  one-shot it before the first 1 s sample (`plan-forgemaster 20261022-064242`).
- **The test arena's origin must not drift.** The first full table (`plan-forgemaster
  20261022-064242`) froze from its 47th unit to its 101st: fifty risen of every kind sat 13 px above
  the body spot with no target for the whole window while the brute hugged the god-mode priest at full
  health, then the undead worked again. Not a targeting bug: the bot re-read the priest's position
  before every unit, the walk and the teleport back moved it a pixel or two each time, and after 46
  units the body spot 60 px to the right had wandered 24 px down onto a level pillar. The risen spawned
  on it was pushed off, and its must-see aim ray to the brute hit the pillar first
  (`CompositeActorBehavior::TargetValue`, RaycastType::Aim): the trace's `foes:` field, which lists
  each enemy within 300 and what the ray hits, showed a fire tower's ray stopped at 8% by a level unit
  4 px away (`plan-forgemaster-occlude 20261022-083736`, section now named `near_priest`); the
  `terrain` grid at the mission start has a 10 px block 40 px right of the player, nothing else within
  110 (`plan-forgemaster-bosses 20261022-084131`). The bot now puts the priest back on the mission
  start before every unit and logs the grid once per table. An enemy standing on the priest is found
  and fought by a risen beside them (the wolf and the cult brother at 083736), and `must-see-target`
  stays on as in the vanilla summons (crusader_pikeman.unit, spider_hatchling_player.unit).
- **`Session.read_log()` returns one string, not lines.** The first cast counting sliced it and joined
  the characters with newlines, so no `casts skill` line ever matched and every row said `casts []`
  although the log had them (`20261022-064242`). `errors_since` had it right (`splitlines`).
- **A weak risen dies to the brute before a leash check that follows the fight.** Bats (50 health),
  beetles (20-40), goblins and the horde crawler (100) were at 8% after 3 s against the brute and dead
  before the leash teleport, so 12 of them "failed" the leash at `20261022-064242`; two more were
  risen bandit brutes that the cleanup's `kill 600 bandit_brute` killed, its filter being a substring
  of the risen's path too. The leash and the walk now come first, while the risen is whole, and the
  brute filter is the vanilla unit's full path (`actors/humans/bandits/bandit_brute.unit`).
- **Four units have nothing to attack with.** The bannermen's skills are a `CompositeActorTriggeredSkill`
  and a `CompositeActorAuraSkill` each (the banner's aura is the whole unit); a risen bannerman
  follows and buffs and never casts at the brute. The table lists a unit whose skills are all Utility,
  Friendly, Triggered or Aura as support instead of failing it.
- **A summon that cannot move must not have a minimum range.** The heavy ballista's one shot wants
  its target 30+ away (`min-range` 30); the brute walked up to the risen ballista and stood at 16, so
  the skill was never available while the ballista lost a quarter of its health to it
  (`plan-forgemaster 20261022-085643`, the trace's `no cd -13`). The generator now drops `min-range`
  from a risen whose only movement is `PassiveMovement` (the ballista is the one such unit that had
  any); the shades and the followers keep theirs. The risen ballista fired twice and took 54% off the
  brute at `plan-forgemaster-units 20261022-101700`.
- **A 60-health risen is a body for nothing.** The yellow jacket (60 health at rank 5's 100%) died to
  the brute two seconds after it spawned, before its sting came off cooldown (`20261022-085643`). A
  risen now has at least `RISEN_MIN_HP` 120 health (times the summon health stats; bosses excepted),
  and the table writes the risen's health fraction back to 1 every second of the attack window (`kill
  600 forgemaster/risen 1.0`), since the question there is whether it attacks; the decay section
  measures health on its own.
- **The full table passes; two chance steps did not.** `plan-forgemaster 20261022-102006` (73 min): all 141
  raisable units raised, attacked (the seven support units listed, not failed), teleported after the
  priest and walked with it, no script errors. The same run's lunge step saw 0 lunges in 25 bodies at
  16% and its bosses step saw no spew from the risen Face within 15 s, so the scenario as a whole
  reads FAIL; the two are below.
- **The lunge die is fair; 25 bodies were too few.** Three runs gave 2, 3 and 0 lunges in 25 bodies at
  16% (064242, 085643, 102006): 5 of 75 where 12 were expected, about a 2% event, enough to check the
  die. `hwp forge roll <n> <chance>` throws `randf()` n times in one frame: 0.1626 and 0.1627 of 20000
  throws landed under 0.16 (`plan-forgemaster-bosses 20261022-114918` and `20261022-120742`, both
  INVALID under the focus rule, below: measured, not citable), so `randf() < chance` is a fair roll and
  every body rolls exactly once (the `lunge roll on` lines). The step now checks the die (14-18% of
  20000) and walks 40 bodies (none in 40 at 16%: 0.09%); those two runs lunged 5 and 9 of 40.
- **The risen Face needs more than 15 s.** The brute spawns after the leash and the walk, so the Face
  (immobile, spew cooldown 6-8 s) found it 10 s after the raise in both runs, at the same 22, 6 and 8
  px (the brute walks the same path onto it), and spewed 3 s later at 084131 but not within the window
  at 102006. The boss attack window is 25 s now (the other units keep 6 s); the Face spewed three times
  from 13 s after the raise at 114918 and from 8 s at 120742 (the two INVALID runs below).
- **A notification window invalidates a run, whatever passed.** `plan-forgemaster-bosses
  20261022-114918` and `20261022-120742` passed every step (lunge 5 and 9 of 40, die 0.1626 and
  0.1627, all ten bosses within 25 s) and are INVALID: in each, Razer Synapse's `RazerAppEngine.exe`
  `Notification-manager` window took the foreground once, after about 60 s of user idle (`cause:
  unexplained`). The user's own switches to the terminal, Discord and the browser are `cause: user` and
  do not count. Neither run is cited as verified; a valid re-run is pending (quiet Razer's
  notifications while the lab runs).

## Devil Forgemaster: review fixes, the eating stance; firearms shops (2026-10-22, later)

- **The valid bosses re-run.** `plan-forgemaster-bosses 20261022-144616` is not INVALID (Razer's
  notifications quiet): Penance, Heresy, the lunge (5 of 40 bodies at 16%, die 0.16 of 20000), all ten
  bosses raised, attacking within 25 s, following and leash-teleporting, no script errors, the 10 s
  boss channel. Its one failed flag was `pen_mana`, a measurement: the review moved the Penance's 50
  mana to the channel's end and the bot still read mana 0.3 s after the cast with god mode back on.
  The bot now keeps god mode off through the channel and reads the drop across the frame the raising
  buff ends (`plan-forgemaster-eat 20261022-154317`).
- **`/code-review medium` on the Forgemaster, 10 findings, all fixed** (`plan-forgemaster-smoke
  20261022-144455`, the bosses run above): Heresy for a raise is added on the host's answer
  (`specs.raised` / `specs.raise_denied`, `HWP::Net::Send` to the caster; the denied answer gives the
  cooldown back), not on the client that asked; the cost and cooldown are spent when the channel
  completes; `OnRaise` reads the body id once and answers "denied" when the body is gone or no risen
  unit exists for it; `RisenUnits`/`DestroyRisen` replace four copies of the owned-unit walk;
  `FightFlags`/`RisenFlags` are gone (the generator strips the arena flag conditionals, above); the
  bot's `risen_rels` fails loudly on a missing body unit; `make_specs_icons.py --check` fails when
  a vec4 the code reads has moved (`CODE_RECTS`). The lunge hit check uses a breakable target dummy
  30 px past the body instead of a walking brute, which once stood 140 px away when the lunge landed
  (`20261022-122738`, "hitting for 60" with nothing in reach).
- **The eating stance (the user's words: the dodge animation towards the body, standing just below it
  facing up, bobbing 1 px, blood flying out; the Penance the same with no bob and a golden light
  brighter as it channels).** `Lunge` and a Penance's first `UpdateChannel` frame call `DodgeTo`: the
  player's own `dash_skill` (`Skills::Charge`) with `m_dist` set to the distance to the spot 10 px
  under the body for that one `Activate(dir, 1.0f)` (restored right after: `NetDoActivate` has copied
  it into `m_distC`), so every peer sees the dodge animation, its dust and sound through
  `PlayerActiveSkillActivate`. `ActiveSkill.Activate` checks only the cooldown and the dash charge
  (ActiveSkill.as:139-150), not silence: the silence check is the input path's
  (PlayerTargetingHelper.as:464), so a dash under the devouring or raising buff goes; `Charge.DoUpdate`
  runs from `ActiveSkill.Update` unconditionally and `GetMoveDir` carries the player under
  lock-movement. No charge, or under 2 px to go: the priest is put on the spot. The landing (dash
  `m_distC <= 0`, or 600 ms) snaps to the spot and `SetAngle(-PI/2)`; `devouring` and the new
  `penance_stance` buff have `lock-rotation` (Player.as:1213 keeps `m_dirAngle` as the aim then), so
  the priest keeps facing the body. Eating: `SetPosition` 1 px up and back every 250 ms,
  `effects/gore/blood/hit_blood.effect` (scale 0.8) at the body every 300 ms, the body kept until the
  devouring buff ends (then `RequestBodyGone`); a lunge roll waits while one is eaten. Penance: no
  bob, `penance_light.effect` (new, `scale` param, a gold sparkle over a warm light, 270 ms) at the
  body every 150 ms with scale 0.3 → 1.5 over the channel, so the overlapping pulses grow. `hwp forge`
  reports `eat`, `bobs`, `bloods`, `lights`, `angle` (degrees, up is -90) and `dy`. Measured by
  `plan-forgemaster-eat 20261022-154317` (shots `eating` and `penance_light`): lunge_jump (the priest from -240,-48 to -120,-38, the body at +120), lunge_faces_up (facing -90 at every bob), lunge_bobs 11, lunge_blood 10, lunge_lift 0, lunge_body_eaten (bodies 0 after the devouring), lunge_hit (the dummy), pen_faces_up (facing -90, 5 px beside and 7 px under the body at the pulses), pen_light 21 pulses over the 3 s, pen_mana 48 (spent at the channel's end).
- **A skill with castpoint 0 still activates a frame late.** `ActiveSkill.Activate` sets `m_castingC =
  max(1, castpoint)` and `DoActivate` (for the dash, `NetDoActivate`: `m_distC = m_dist`) runs in the
  next `Update` when it reaches 0 (ActiveSkill.as:159-160, 292-308). A dodge that borrowed the dash by
  setting `m_dist` and restoring it right after `Activate` ran the dash's own 90 px, and a "done" check
  on `m_distC <= 0` passed before the dash had begun, so the landing snapped the priest to the spot and
  the dash then carried it 90 px past it (`plan-forgemaster-eat 20261022-152706`: the Penance stance
  102 px beside the body; the eating hid it because every bob re-snaps the position). The borrowed
  `m_dist` now stays until the landing (`g_dashKeep`), done is `m_castingC <= 0 && m_distC <= 0`, and
  the landing cancels a dash still running.
- **A bot's two reads are two frames.** The Penance's mana was read 0.3 s after the cast (the cost now
  lands at the channel's end, `20261022-144616` pen_mana "226 -> 226"), then across the channel's end
  with "is the raising buff still on" read before the mana, which let the completion fall between the
  two round trips (`20261022-151923`, "spent -2"). Mana first, then the buff: the mana read while the
  buff was still on is the pre-completion value. And the stance's facing and offsets are recorded by
  the mod at each bob and light pulse (`hwp forge`: `facing`, `shine`, `beside`, `under`) because a
  screenshot takes long enough that the status read after it came after the 3 s eating or channel had
  ended, with the counters cleared and the rotation lock lapsed (`20261022-150819`).
- **Firearms: the seller sells guns to a Firearms Specialist** (`mod-firearms-shop 20261022-143058`,
  `mods/firearms/README.md` for the offers): the Paladin gets no gun in 8 offers, a fresh Specialist's
  weapons are all guns and a gun is back after buying them out. `gl shop` reports gear `base`, `slot`,
  `ilvl` and `tags` now. The gun arm stays pinned while shooting (`plan-firearms-arm 20261022-142503`,
  8/8); `mod-firearms 20261022-142427` and `mod-fishing 20261022-143232` (no rod sprites on the beach)
  pass. The Firearms class-picker showcase PNG is in place but not seen in a shot (assumed).
- **The beta build: the Priest without the Celestial Ruins DLC.** `mods/holylocal` (local_only,
  `beta_into: "core"`) holds the class and its weapon tables with the one `dlc has holy` conditional
  removed. `tools/build.py --beta` (and `deploy.py modded-prod --beta`) folds its three files into
  HWP-core.bin, so a tester enables only HWP-core and HWP-specs; a plain build never carries them
  (`build.py --no-all core`: no `players/priest/class_priest.sval` in the bin; `--beta`: 44 files, the
  packed class has no `dlc` conditional; naming holylocal as well as `--beta` is refused). Verified in
  the lab, whose game has no Celestial Ruins DLC: with core+holylocal the create-character class list
  is warrior, wizard, paladin, priest, ranger, `func select priest` shows the title "Priest" and `func
  name-random` + `func create` makes a level 1 Priest standing in town (`mod-holylocal-priest
  20261022-163957`, shots `with_priest_selected`, `with_priest_in_town`); with core alone the list is
  warrior, wizard, paladin, ranger (`mod-holylocal-priest-control 20261022-164029`). The bot
  (`gamelab/bots/holylocal_priest.py`) reads the list as the children of the `class-list` widget,
  whose ids are the class ids (`CreateCharacterClass.as`). holylocal is for the private beta only,
  with the dev team's permission; remove it before publishing.
- **The install still showed the Thief, Gladiator and Witch Hunter and the old Firearms class
  figure: a stale deploy, not the code.** The install's `mods/HWP-core.bin`, `HWP-classes.bin` and
  `HWP-firearms.bin` were dated 2026-10-19 20:56, before the hide (f32dfe8, 10-21) and the showcase
  figure (f97a942, 10-20); read back with `tools/hwr_archive.py`, the deployed core's
  `CreateCharacterClass.as` has no `IsClassHidden`, the deployed classes module no `HideClass`, and the
  deployed `class_showcase.png` entry is the 237-byte ring (dist's is the 682-byte figure).
  `HammerwatchPlus-All.bin` in the install is 10-19 as well and `deploy.py modded-prod` never rebuilds
  it, so it must not be the enabled one. Only `HWP-specs.bin` and `HWP-holylocal.bin` were deployed on
  10-22. The user redeploys (`deploy.py modded-prod --beta`); not re-run here (the user asked for no
  GameLab runs on the character creation).
- **Raw `%damage%` tokens in the create-character skill tooltips (main menu).** The skill tooltip ends
  in `AppendSkillDesc` (GUI/PlayerMenu/Modifications.as:1028), which fills the description's `%param%`
  tokens from `description-params` only through the unit overload of `Resources::GetString` when the
  record has a live actor; with no player (the main menu's create-character window, record null or not
  yet spawned) it appends the bare string. Vanilla descriptions carry no tokens (the params are listed
  under the text), so only the HWP ones (Firearms, the HoH1 classes: 43 strings) showed it, and only
  there: in town a player exists, which is why the lab's from-town `charcreate` never showed it. Core
  now overrides `Modifications.as` with one line in that branch: `GetString(m_description,
  g_bookColors, descParams)` (the `(string, dictionary, dictionary)` overload is in the API strings;
  `descParams` already holds the level 1 value per token). Assumed, not run: the user asked for no
  GameLab runs here; a script error in that file would show in the game log as `Modifications.as`.
  Compiled since: `mod-all 20261022-193227` (below) loads core with the override and reports no
  script errors; the tooltip's text itself is still unseen.

## PR #9 merged with main: the QA sweep's fixes on top of the Forgemaster (2026-10-22, evening)

- **The merge** (`0f22a6a` on `qa/native-sweep-fixes-20261022`): three textual conflicts, all in
  files both branches appended to. README's specs status line keeps the sweep's crit note and
  main's "the Priest's 4th spec is built"; RE_NOTES keeps both branches' sections; runner.py keeps
  both bot-result writers (`bot-results.jsonl` from the sweep, `bot-<name>.json` from main). The
  AngelScript merged without conflicts (SpecsModule.as, Combat.as, Hands.as auto-merged).
- **Verified on the merged tree:** `mod-all 20261022-193227` PASS, all 31 modules enabled, town
  reached, no script errors in our files, clean teardown; the sweep's Python tests (57 passed,
  2 skipped: `tests`, `test_res_snapshot.py`, `test_runner_restart.py`,
  `tools/compiler_selftest.py`); `build.py --check`, `list_verbs.py --check`. Not re-run here: the
  sweep's gameplay reproductions (its own run ids are in `docs/QA_OVERNIGHT.md`).
- **Review of the gameplay changes (read against the decompiled source):** `riposte.sval`'s old
  `Modifiers::Thorns` does not exist in the game (no such class in StatModifier.as), so Riposte
  had no thorns at all; `Modifiers::AddThorns` with `thorns-bind` is the real class (its
  `thorns` vec2 resolves through the `-bind` convention like Damage's `physical`). Shadow Strike's
  landing goes through `Explode` (Actions/Explode.as params `min-radius`, `dist-scaling`,
  `hit-*`), the way the Warrior's charge lands. The Firearms rounds' `off-hand` flags agree with
  the `_off` name test `HWPFirearmsGunShot` uses for the magazine debit (`glock_round_dual` is
  the main pistol's round in both the main attack's mixes and the off-hand attack's burst).
  `HWPFirearmsBreathArea` appends the patch producer to the game's global `infiniteSummons`
  (Player.as:1), the list the mercenaries use, so `Player.Update` caps those areas at 1000
  instead of 1. `HWPFirearmsMagazineCrit : CritDamage` uses CritDamage's `m_role`,
  `m_attackCritDmg`, `m_spellCritDmg`. The magazine split (`Magazine.as`) is bonus-only state
  in core's save bag (`firearms.mag.*`) and never touches the native clip.
- **Left as is, flagged:** `docs/generated/qa_*.json` adds about 4.5 MB of QA evidence to the
  repo (the five largest 260 KB to 940 KB); the sweep's notes glued run times to the word before
  them ("Dragon085158"), fixed here by inserting the space (46 in RE_NOTES, 92 in QA_OVERNIGHT);
  "all12", "Full31"-style glued counts remain. The new res/ isolation snapshot hashes every file
  under the install's `res/` (118 files) before and after each run, a second or so each.


## Agent-compatible QA handoff (2026-10-22)

AGENTS.md now leads to the GameLab quickstart, regression selection/known-failure
map and detailed skill. CLAUDE.md delegates to the same committed instructions.
The skill documents completed bot returns, partial/outer verdict checks and the
separate source-fingerprint journal. `tools/qa_batch.py` replaces reliance on the
local date-specific queue wrapper with a portable, fail-fast serial CLI and dry-run.
The 49 deferred text drafts/control/plan files are committed in a hash-indexed,
unapplied bundle; old installers must be rebased/reviewed before use. README/ledger
historical sections are clearly separated from current status. No gameplay source
or native-coverage claim changes in this follow-up.

## PR #9's code review, applied after the merge (2026-10-22, night)

The `/code-review medium` of PR #9 reported after the PR was merged (`2f61d64`), so its ten
findings are fixed on `qa-review-fixes` off main. Eight changed code, two are declined with a
measurement.

- **Off-hand rounds are flagged, not named** (Elemental.as, attacks_firearms.sval).
  `HWPFirearmsGunShot` used to decide which magazine a round debits by `"_off"` appearing in the
  projectile path; a renamed unit would have flipped a round to the other gun silently. Every
  off-hand shot now carries `<bool name="off-hand">true</bool>`, the param name vanilla
  `Damage.as` uses for the same thing: a `ShotOff` block beside `Shot` for the eleven macro calls
  (`hcannon_round_off`, `glock_round_off`) and the bool on the four inline `glock_round_off` dicts.
  `GetParamBool("off-hand", ...)` is read first; the name test remains only as the default for a
  round without the param. `glock_round_dual` stays a main-hand round (it is the main pistol's
  shot in both attacks' mixes).
- **Extended Clip Crit with no actor** (Magazine.as `HWPFirearmsMagazineCrit`). `rec.actor` can be
  null (a stat sheet from a menu, a record whose actor is gone); `MagazineRounds(null)` returned 0,
  so the modifier gave no attack crit at all there. With no actor both hands now use the shared
  clip (`intensity`), as `CritDamage` itself does.
- **One list of the rifle's cartridge skills** (Magazine.as `IsRifleRound`, used by Combat.as's
  stack-crit). The review asked why `hwp_attack_flamer` was missing from the hard-coded trio
  (`rifle`, `rifle_epic`, `autofire`): the flame rifle's attack is a mana channel and the grenade
  launcher spends no clip either (attacks_firearms.sval, no `clip` keyword in those skills), so
  both keep the shared-clip bonus by design. The reason now sits with the list.
- **`di.Weapon` overwrite, kept and documented** (Magazine.as `HWPFirearmsGunDamage`). Setting
  the damage's weapon to the firing gun's own attack skill reaches every reader: per-weapon damage
  statistics (Player.as `DamagedActor`), lifesteal and the `PlayerDamageActor` hook (PlayerBase.as),
  kill-trigger orbs (Player.as `KilledActor`), the `PlayerDamaged`/`PlayerDied` messages. All
  resolve `GetSkill()` to a skill the player has, and crediting the round to the gun that fired it
  is the intent. The comment on the class lists them.
- **Stash families of typed ids** (StashSort.as `Family`). `hwp_mh_<family>` in an unexpected slot
  fell through to `parts[1]` and sorted as a family called "mh". The slot token is never a family:
  a typed id now returns its family whatever slot the item sits in.
- **Launcher never leaves a dirty lock over an unreadable res/** (launcher.py). `install_res_snapshot`
  raises `OSError` when a file changes under it or cannot be read; before the run that is now a
  `PREFLIGHT` refusal (exit 2, the empty results dir removed); after the run the failure is recorded
  as a differing "after" snapshot, so the `install res/ unchanged` assertion fails and the verdict is
  INVALID, with the error in `isolation-res.json`.
- **Bot results that are not JSON** (runner.py). The `bot-results.jsonl` line now serializes with
  `default=str` inside a try, like the `bot-<name>.json` writer: a bot returning a `Path` or a set no
  longer fails its own step after the game work is done.
- **`restart` with `choice: "town"`** (runner.py `enter_fixture`). An explicit "town" raised when
  the game went straight to town with no character-selection window, while the default (no
  choice) passed; "town" is the default and is now treated the same. Only an explicit "resume"
  still needs the window. Two tests added (`test_runner_restart.py`).
- **Tests under `tests/`**: `test_res_snapshot.py` and `test_runner_restart.py` moved there
  from `gamelab/` (`git mv`); 52 passed, 2 skipped from `python -m pytest tests`, the same
  count from the repo root.
- **Declined: the res/ snapshot's cost.** The review flagged hashing ~296 MB twice per run. Measured
  here: `install_res_snapshot()` over 133 entries takes 0.2 s with a warm file cache (a cold one a
  few seconds), against runs of 13 s and up; the before/after hash is the isolation evidence the
  INVALID verdict rests on, so it stays.
- **Verified:** `mod-all 20261022-194902` PASS (all modules compiled with the new Elemental.as,
  Magazine.as, Combat.as, StashSort.as and the regenerated attack table; no script errors in our
  files). `qa-firearms-magazine-crit 20261022-194932` PASS (12 assertions: the per-gun split with the explicit flags). `qa-content-stash-families 20261022-195143` PASS (the typed ids still group by family). `build.py --check`, `list_verbs.py --check`, pytest as above.

## 2026-10-18 (afternoon): reproducible generated floors (`mission ... seed=N`)

- **The generator's RNG is the engine's global one, and it is shared.** Every draw in
  `Generators/*.as` is `randi`/`randf`/`randdir`/`roll_round` (no `RandomSequence`, no script
  `srand`). `srand(seed)` does drive `randi()` (rand-check 20261018-161345, verified), but:
  - the engine draws from it every frame: srand, then a draw one frame later, differs; in the
    same frame it matches (rand-frames 20261018-161957, verified);
  - inside `MissionGameMode::Generate` another thread draws concurrently: srand, a CPU-only
    spin, then `randi()` gave a different value on each load (seed-repeat 20261018-162919,
    verified). Reseeding after every `PreloaderYield` was not enough (seed-repeat 20261018-162502).
- **Script globals do not survive `ChangeLevel`** (seed-repeat 20261018-160442: a global set by
  the verb read 0 on the new floor, verified). Generate and Start of one level share globals.
- **What works:** gamelab-hands overrides the 11 drawing `Generators/*.as` files (made by
  `tools/generate/make_seeded_generators.py`, `.orig` beside each, `--check` for drift) with the draws
  routed through `GameLab::GenRand*`: a private `RandomSequence` while a seeded floor builds,
  the vanilla calls otherwise. The seed rides in the town save (TownRecordSave hook, read by
  the TownRecordLoad that `Generate` fires at MissionGameMode.as:434, before the generator at
  :456); GameModeStart srands the global RNG for the Start draws and re-saves the town without
  it; the module's first UpdateFrame ends the private sequence.
  - seed-repeat 20261018-163350 and 20261018-163508: PASS. Seed 12345 from town gives the same
    floor before and after a restart, and across the two runs: spawn (-16,-352), secret walls,
    chests, piles, reward spots, 173234 generator draws each time. Seed 777 differs.
  - Same-seed re-entry from a floor of the same run is NOT the same floor: Run flags pick
    run-unique set pieces (MissionPrefabDef.as:83) and are only cleared in town
    (TownGameMode.as:33) or by the loadout menu (MissionLoadoutMenu.as:209), which `mission`
    skips. Enter from town to compare.
  - Assumed, not measured: `randi(lo, hi)` taken as inclusive (one 1-unit jitter), `randdir(false)`
    as a point in the unit disc; draws outside `Generators/` during Start (RewardSpot,
    post-gen commands) are seeded only through the shared global RNG, yet matched in both runs.

## 2026-10-18 (evening): watch-mode input without focus; chest-watch clean

- **Watch input goes through the shim, not the window.** With `GAMELAB_SHIM_INPUT=1` (set by
  watch mode) the capture shim opens mailslot `gamelab_input_<pid>` and hands keys/text to the
  game from its `SDL_PollEvent` hook. The user's real input and foreground are untouched.
  Verified: a `gl ping` typed into a live watch game with the window unfocused (user saw the console).
- **Focus belief** (shim input only): one `FOCUS_GAINED` injected, `FOCUS_LOST`/`LEAVE` dropped,
  `SDL_GetWindowFlags` carries input+mouse focus, `SDL_GetMouseFocus` falls back to the game window.
  Needed for keys to be taken (chest-watch 20261018-170421 failed without the mouse-focus part; -170545 worked).
- **Why Enter was lost on the main menu:** any mouse-position change puts the menu in mouse mode
  (`GUI/WindowInput.as:84-91`), where MenuForward clicks only the hovered widget
  (`GUI/WindowObject.as:96-113`), so nothing. Watch 20261018-172146 lost three Enters after the
  user's pointer crossed the window; lab -172828 reproduced it with one posted WM_MOUSEMOVE
  (`GAMELAB_SIM_BLUR=1`). Fix: with shim input the shim drops SDL mouse events 0x400-0x403 and
  `SDL_GetMouseState` answers 0,0 with no buttons. Verified: lab -173744 (same repro) PASS, watch
  -174021 PASS (session on the first Enter). `gl pointer` writes the engine MousePos and is unaffected.
- `menu-continue` (native `ContinueGame()` from a gl line) replies ok but starts nothing (lab
  -172530); kept only as a measured dead end.
- **Unit ids are reused.** Gold 8740 taken at one trinket chest, then the other chest's Infused
  Amethyst spawned as 8740 and was skipped as already tried (lab -173358). Pilot's tried set and
  chest-drop diff now key on the unit's identity (`LootKey`: debug name + item name).
- **Kiting through walls:** threats are fought only if engageable (clear shot or a route within
  half kite range, cached 5 s); fire needs `ClearShot`; the strafe side flips when stuck. Lab -171345:
  61 fights, 0 timeouts, 0 stuck.
- **Far walls no longer beat near loot:** the quarter-distance pull of a secret wall with a pending
  reward applies only within `WALL_PULL_R` 200. Watch -174021 walked to wall 13007 (335 away,
  counted 84) past the just-released chest 8704 (130); lab -174309 looted the first room first.
- Hidden units (blueprints with no factory) are skipped as loot targets (lab -164438).

## 2026-10-20 (night): Dev Arena spikes (docs/devarena/SPEC.md build order 1)
All on the pinned build, scenarios in `gamelab/scenarios/devarena/`, code in `mods/devarena/`.
- **A skill rebuild applies live.** Patching a skill's sval and calling `LoadSkills()` on the
  frame no class skill is casting changes the next cast: cooldown 20000 to 3000 ms, area damage
  60 to 99, and the second cast came 4026 ms after the first (spike-rebuild 20261020-222102).
  The deferred apply (queue, then flush when nothing is casting) holds an edit made mid-cast
  until the cast ends (spike-deferred 20261020-222134).
- **A buff retune hits new instances only.** dodge_roll duration 2000 to 6000: the instance
  already running kept 2 s, and a new one ran 6 s (spike-buff 20261020-222307).
- **Freezing mobs takes three locks.** `m_frozen` plus a code-built lock-movement buff still let
  mobs drift 3.8 and 3.9 px in 10 s (spike-freeze 20261020-222234 and -222411, even with the
  velocity zeroed). With a third lock, a static body pinned every frame to its frozen position,
  maxMoved was 0.0 and hpLost 0. The unfrozen control moved 79.7 px and dealt 233 damage
  (20261020-222630).
- **The RNG cannot be pinned for a bench.** Probes taken the same frame after `srand` repeat
  ([735,559,771,...]), but probes 5 or 60 frames later do not (spike-rng 20261020-222444 and
  -222702). Something else draws from the stream every frame. So the bench compares by
  statistics, never by a fixed seed.
- **A mod class loads through the engine's action loader.** Setting a skill action's `class` to
  `HWP::DevArena::ProbeAction` and rebuilding built it once (Actions/IAction.as:282
  InstantiateClass), and one cast fired it once: log `[HWP:devarena] probe action
  'entangle-start' fired (1)` (spike-class 20261020-222728).
- **A non-pausing dock with mouse capture.** The dock draws from the module's `RenderWidgets`
  (hw8 font, UI units) and not as a window, so the game keeps running (paused false).
  - With the pointer over it, the dock takes `Focus::Obtain(Focus::PLAYERMENU)`, as an open
    window does, and the player then takes no attack, skill or move input: a Skill2 press over
    the dock did not cast. Off the dock, focus stays 1, keys move the player and Skill2 casts.
  - Clicks arrive as `MenuInput.Forward` (mouse_left is MenuForward, controls_default.cfg:31).
  - F1 to F12 are unbound in the lab's `res/controls_default.cfg`. F1 is polled with
    `Platform::IsKeyDown(Keyboard, 0, 58)`.
  - The lab window is 640x360 px, which is 768x432 UI units at scale 0.833. At that size the
    dock starts at px 416 (spike-dock 20261020-223329; the first run, 223151, failed only on an
    over-tight px assert).
  - Assumed until the end-of-goal visual run: the layout holds at 1080p and 1440p.
- **The dock takes typed text without a window.** It uses the chat's mechanism
  (GUI/Menus/InGameChat.as).
  - A click on the field calls `ControlBindings.ExpectTextInput()` and
    `m_windowManager.LockInput(true)`. The field then reads the frame's
    `GameInput.GetTextInput(i)` events (spike-text 20261020-224031).
  - Typed text lands in the field. Bound keys pressed while typing type their letters as well:
    a posted d, m and i added "dmi". They do nothing else: the player did not move, and no
    window opened (`gl ui` windows []).
  - Backspace, Enter (Submit) and Escape (Cancel) each arrive as their own event.
  - The window manager's input lock spends Escape (GUI/WindowManager.as Back), so no pause menu
    opened.
  - After `StopExpectTextInput` the keys move the player again.
  - GameLab's inbox frames (`!gl ...~`) come through the same events, so the field skips them.
    As a result "!" and "~" cannot be typed into dock fields.
  - The first run, 20261020-223947, asserted the text without the bound keys' letters.

## 2026-10-20 (night): Dev Arena tuner (docs/devarena/SPEC.md build order 2)
- **The Tune tab works end to end as a player uses it** (tuner-dock 20261020-225735, every
  input posted to the window, buttons aimed by id through `gl da-dock`):
  - F1 opens the dock. A click picks Entangle.
  - Typing 99 into the L5 area-dmg cell made v1 in slot B. It went live, and the skill read 99.
  - The growth [+] stepper made v2: growth 15.2 put L2-L5 on 35/50/66/81 with the base kept
    at 20. The vanilla curve is 20/25/35/45/60, a fitted growth of 9.
  - Ctrl+Z and Ctrl+Y stepped B between v1 and v2.
  - F2 swapped to A and the skill read vanilla 60, then swapped back.
  - Castpoint 150 -> 100 moved the timeline's cast time to 100 as well (v3).
  - Pin mode pinned L3 without making a version. Focus never left the user's window.
- **Ctrl and Shift chords reach the game through PostMessage** (`gamelab/winproc.py` mods,
  `{"do":"key","key":"ctrl+z"}`). The module saw them through `Platform::IsKeyDown` scancodes
  224 (LCtrl), 29 (Z) and 28 (Y) (same run).
- **The tuner state survives a restart.** The override file written by
  `tools/devarena/overrides.py` from that run's last override line was read at boot. The tuner
  came back on v3 in B with its pin, and Entangle was castpoint 100 with L5 area-dmg 81 before
  any input (export-boot 20261020-230402).
- **A runtime-patch mod changes vanilla skills without shadowing files.** `vanilla-tuning` with
  two rows (ran_mark cooldown 1234, castpoint 77) logged `patched 1 skill defs (2 edits applied,
  0 failed)` on the first frame with a player, and `da-skill ran_mark` read both values (same run).

## 2026-10-20 (night): Dev Arena loadouts (docs/devarena/SPEC.md build order 3)
- **All 74 presets apply on a live floor and read back** (loadout-all 20261020-233249): class,
  level, picks, stats, gear base id with quality and ilvl per slot, trinkets, and budgets not
  overspent. 76 applies, 0 mismatches, 0 new log errors.
- **`ChangeClass` works mid-floor without a reload.** paladin_divine/end applied from a
  ranger: `da-loadout` read class paladin_divine level 20, the HUD skill bar showed the paladin
  skills, and `state` still read phase mission (same run). The re-skinned sprite is assumed.
- **The Loadout tab works as a player uses it** (loadout-dock 20261020-232844, all input
  posted, buttons aimed by id):
  - Class and subclass chips, then one click applied paladin_divine/early.
  - A star logged the favorite. Two compare ticks.
  - str [+] was refused with `no stat points`, because a preset spends every point. level [+]
    and then str [+] landed, and `da-loadout` read `edited` true at level 6.
  - Save variant logged str 9 at level 6. Revert re-applied the preset (`edited` false, level 5).
  - The favorites row re-applied it in one click from the ranger.
  - The mini HUD showed `DEV | paladin_divine/early` with the dock closed.
- **A skill level reads one upgrade over the base; upgrades do not stack.** `AddPlayerSkill`
  builds `{ m_levelParams[lvl-1], m_levelParams[0] }` (PlayerBase.as:179-187), so an edit to
  upgrade k only reaches level k+1. tools/devarena/tooltip_lint.py models it that way.
- **Tooltip numbers are text, not field reads** (`LoadSkillDescriptionParams`,
  PlayerClass.as:212-238). A tuner edit therefore leaves the tooltip stale, and the lint
  reports it.
- AngelScript: `string &inout` is refused on a non-handle type ("Only object types that support
  object handles can use &inout"). Use `&in` plus `&out`.

## 2026-10-20 (night): Dev Arena arena and golem (docs/devarena/SPEC.md build order 4)
- **The Arena tab works as a player uses it** (arena-dock 20261020-235731, all input posted,
  buttons by id): god/nocd/mana chips set `CVars::ChtGodmode`/`ChtNoCooldowns` (read back by
  `da-arena`), a footman pack armed and placed with `pointer 150 180 mclick` (4 units, 205 units
  left of the player), Cull ended the encounter (`clear 2112 ms taken 0 deaths 0`), F6 paused
  and resumed, Esc disarmed without the pause menu, F3 reset, Reload regenerated floor 13 from
  seed 4242 at the same start (928,112) with the toggles restored from the town save.
- **A level change in the middle of an emulated click leaves `MenuInput.Forward.Pressed` set.**
  The dock re-opened on the new floor and took it as a fresh click every frame: a reload loop
  (arena-dock 20261020-235104). Reload now waits 10 frames, and a new floor ignores dock clicks
  for 10 frames and clears the press.
- **Esc reaches `g_gameMode.MenuBack()` before the pause menu.** The HUD asks its components in
  order (HUD.as:538-547); one that returns true keeps the menu shut (20261020-235519 without,
  20261020-235731 with).
- **The golem pull measures** (golem-room 20261020-235415): F4 in, footman elite 1M at
  armor 60 res 30, the ranger's main attack held 4 s north, `golem-pull` dps 441 / 28 hits,
  breakdown attributes all of it (unattributed 0). Profile, NG+, pool and debuff chips each
  respawned it as asked (`golem spawn dummy ngp 1 hp 4000000`), F4 out.
- Golem damage feeds the game's statistics: the pull unlocked the "Heavy Hitters I"
  accomplishment (shot `pulling`).
- AngelScript: `out` is a keyword; a local named `out` fails with "Expected '('".
- **Wall pieces produced at run time block and render** (golem-room 20261021-000718):
  `Resources::GetUnitProducer("doodads/walls/barracks/v_32.unit").Produce(...)` on a
  dark_citadel floor stood in the corridor and stopped the player 6 units short of it.
- **A float round trip through `dictionary` is not reliable**: per-skill damage stored with
  `set(k, float)` and read with `get(k, float &out)` came back as INT_MIN (cast to int) in one
  of two identical runs (golem-room 20261021-000549). Parallel arrays replace it.
- While the dock is hovered it eats movement: an `input` walk with the mouse left over a chip
  did not move the player. Park the pointer off the dock first.

## 2026-10-21: Dev Arena composer, HPs, acceptance

Verified on the pinned build unless marked; run ids are `gamelab/results/<id>-<scenario>-lab/`.

- **`ButtonState` is a value type** (no `@` handles; Bench.as:239 keeps them by value).
- **A gl reply must not carry an `"of"` key**: `gamelab/session.py:465` reads it as a chunked
  reply and waits for the rest.
- **Entangle's per-pull damage swings 75 to 2490** on the same golem and loadout (bench-dock
  20261021-002300, -002422, -002810, -004957). Benches need several pulls and a noise verdict.
- **Some presses never take**: paladin_divine/early's skill2 reads CanActivate but casts
  nothing (76 presses a pull). Bench.as:835-855 backs a press that is still ready 400 ms on off
  for 2 s and logs `bench-stuck` once per bench.
- **A typed dock field holds `Focus::Obtain(PLAYERMENU)`** (Dock.as:515), so no skill casts
  while typing; edits are deferred to the next frame (spike-deferred 20261020-222134).
- **Composing a skill goes through `AddPlayerSkill`**, which stacks level dicts on the base
  (PlayerBase.as:189-215). `GetSkillLevel` is 1-based; the values index is `level - 1`
  (PlayerBase.as:187).
- **`PlayerSkillDef.m_name` is resolved text**, not a string key
  (Behaviors/Actors/Player/PlayerClass.as:69, 145).
- **SValue dict key order is not preserved** in log output; log regexes must not assume it.
- **gl replies contain `lastError`**: a `log_lacks` regex for errors needs `\b(error|...)\b`.
- **MissionEndMenu clears the run's trinkets** (`ResetForNewMission`, GUI/MissionEndMenu.as:428;
  hp5-relaunch 20261021-012907).
- **A fresh town has no buildings**; the Subclass Picker stands in guild hall tier 3 (the second
  upgrade, variation 2). Its index wraps: `(index + numPicks) % numPicks`
  (SubclassPickShopContent.as:70).
- `da-skill` returns bind values as strings (compare `"99"`, not `99`).
- HP runs: hp1-feel 20261021-012123, hp2-golem-tuning 20261021-003613, hp3-loadout-compare
  20261021-003510, hp4-compose 20261021-011713, spec-clone 20261021-011648, hp5-relaunch
  20261021-013132, hp6-ship 20261021-014726, hp7-autotune 20261021-015752.
- **UI units by resolution** (ui_scale default): 1920x1080 is 960x540 at `m_wndScale` 2,
  2560x1440 is 854x480 at 3 (res 20261021-022008, `gl da-res`). `SetVar("v_resolution")` resizes
  the window live within 2 s (the options window's path, GUI/Options/ResolutionsWindow.as:44).
- **The HUD's bottom bar draws over a mod's GUI** (res 20261021-021235: the dock footer under the
  pet icons). Measured bar: centred, about 142 UI units each side, 30 tall.
- **Adversarial review, fixed** (edge 20261021-025759, hp5-relaunch 20261021-025859, bench-bleed
  20261021-025945): AngelScript `parseInt` wraps past int32 (4294967396 landed as 100), so int
  leaves now check the range; a typed field past its limit is refused, not committed cut off
  (164 vanilla string binds are over the old 48-char limit, now 160); a castpoint edit no longer
  moves timeline entry 0; negative castpoint/cooldown are refused. **A pull's area units and
  projectiles outlive it** and hit the next pull's golem (A after a strong B: 190346 damage):
  `FetchUnitsWithBehavior("IProjectile"/"IOwnedUnit", ...)` takes interface names; each reset
  clears the player's projectiles and owned non-actor units (3 per pull here), and A then read
  798/625/760 dps.
- **Second review** (acceptance 20261021-030146, hp1 030856, hp4 030920 PASS; its own edge runs
  failed): 30 of 47 vanilla skills with a castpoint open their timeline on the cast
  (`[100,"cast"]`, Trap), so the castpoint move now skips only an entry followed by `"start"`.
  **The dock's layout pass runs the clicked button before the field commits**, so a castpoint
  typed on Entangle went onto Trap when the Trap chip was the click (and onto the other A/B
  slot via the swap); the press now commits first, against last pass's field rect. Compose's
  int fields check int32 too. Known: the NUMBERS castpoint cell doesn't move the timeline
  (only FEEL does). edge 20261021-031450 covers all of it.
- **Third review** (acceptance 20261021-032125 PASS): committing first reflowed a filter or
  search under the pointer, so the click went to a row never drawn there (lsearch "paladin" +
  a click on ranger_nature/end applied paladin_divine/end). The press is now bound to the
  button drawn under it in the last pass (`Ui.targeted`/`target`). Known, non-blocking: a
  `[0,"pre",X,"cast"]` timeline (warcry, pal_judgement, ...) still moves its "pre" entry when
  the castpoint was 0; a castpoint past later events leaves the timeline unsorted
  (rog_grappling_hook); flame_step's castpoint (100) matches no timeline entry, so it moves
  nothing. edge 20261021-032945.
- **Fourth review** (acceptance 20261021-033739, hp3 034401 PASS; its rev4-commit 034134 FAIL):
  a growth +/- clicked while a cell was still being typed fitted the curve to the old values.
  The commit only queues the edit and Flush runs next frame, so area-ttl L1=5000 plus grow+
  wrote [5000,8350,9700,11050,12400] (base 7000, step 5% of 7000). TickDock now calls Flush()
  right after that pre-commit, and ApplyGrowth refuses while an edit is pending (a cast in
  flight), with "growth refused <path>: edit pending" in the log and the footer. Measured: the
  same clicks give growth 1916.667 (fit 1666.667 + step 250) and [5000,6917,8833,10750,12667]
  (edge 20261021-034903). Known, non-blocking: a click on a row the commit moves is dropped
  (the user clicks again), not misdirected.
- **Fifth review** (its rev5-class 20261021-040148): every class builds its own skill defs
  (`PlayerClass.as:452`), so `ran_trap` on ranger_nature and on ranger_beasts are different
  objects, and the tuner edits only the current class's. A preset that changed class left the
  new class vanilla under "live v1" (ran_trap cooldown 2000 instead of 7777), and switching back
  put the old class's stale version live. ApplyPreset now restores the old class's defs and
  drops the snapshots before `ChangeClass`, then forces a Flush of `g_want` onto the new class
  ("class <id>: re-applying v<n>"). class-switch 20261021-040406 measures nature v1 7777 ->
  beasts 7777 -> beasts v2 5555 -> nature 5555 -> Ctrl+Z 7777. TuneSubmit's "same as live, skip"
  shortcut is now skipped while an edit is pending (read in code, not measured). Known,
  non-blocking (read in code): Ctrl+Z after A/B swaps walks the global version list; the Compose
  source field can commit its placeholder; ComposeSubmit drops `;`, `=` and `|` silently;
  re-applying a compose draft replaces that skill's Tune edits; the bench's variant swap doesn't
  rewrite the override file until the next change.
- **Sixth review** (rev6-reload 20261021-041452, rev6-compose 041840):
  - Reload floor reset the tuner to the boot file. Script globals die with the level, and the
    module re-reads `devarena_overrides.sval` as cached at boot, so v1 was gone and the next edit's
    override line no longer held it. The tuner (versions, slots, live, pins, needs-relaunch) now
    rides the town save with the arena toggles (`SaveTuner`/`LoadTuner` in Overrides.as).
  - That save is stamped with `HashString(OverrideJson())` of the file as read at boot. It is taken
    back only while the process still sees that file, so a relaunch after `overrides.py sync`
    (or a hand-emptied file) reads the file. TownRecordLoad runs twice per level; the load is idempotent.
    tuner-reload 20261021-042320 measures v1 7777 through a reload and a v2 line holding both edits.
  - `clone_spec.py --version a|b|N` took each slot's last `compose-dict` line in the log, which can
    belong to another version (A shipped B's 9000 cooldown under A's name). It now takes the
    compose-dicts logged just before that version's last `live vN (` line, and refuses a composed
    version that was never live in the log. Re-run offline on 041840's log: `--version a` gives 3000.
  - Known, non-blocking: `da-set` drops arguments past the 4th (values with spaces); a class change
    not made by a preset (the Subclass Picker NPC) is not followed until the next level; the
    Compose CHECK cache key can show a stale result across a class change (display only).
- **Seventh review** (rev7-levels 20261021-044701, 50 of 51 assertions; the one failure was the
  reviewer's own click on a control a projectile draft doesn't offer): **no blocking defects**.
  Measured: a compose v1 + Tune v2 survive a floor change with A live ("tuner from the town save:
  2 versions, live v0, A v0, B v2, slot A"), F2 brings back cooldown 4444 and "Thorn Volley"; a
  ranger_beasts preset then a floor change then back to nature keeps v2; Ctrl+Z after the reloads
  gives v1. clone_spec `--version 2|1|b|live|a` on that log each baked the right version's
  compose-dict. Known, non-blocking: the Compose form shows the default draft after a level change
  until a preset reloads it (the live skill and the version are right; a re-compose from the blank
  form would overwrite the draft); `overrides.py` has `sync` and `show`, no `clear`; the preload
  module logs a stale "tuner from the town save: 0 versions" before the real level (harmless).

## 2026-10-21: watch-mode mouse, the shim hand-off, the input e2e

User report: in `devarena/arena --mode watch` the mouse did nothing. Verified from the shim log of
the user's run 20261021-061402-arena-watch: with GAMELAB_SHIM_INPUT=1 and GAMELAB_NO_ACTIVATE=1
(`gamelab/session.py` start) the shim drops SDL mouse events 0x400-0x403, freezes
SDL_GetMouseState at 0,0 and fakes focus for the whole run, including the human's `play` step.
Those are hidden-desktop requirements, not watch-mode ones.

- **Hand-off** (`tools/capture_shim/hwr2_capture.c`, mailslot message `GAMELAB_HANDOFF` 0x7F00,
  `winproc.shim_handoff`): the `play`/`handoff` step stops the shim's lies. Without
  `keep_focus` the mouse, focus and window events pass and focus is answered truthfully (log:
  "input handed to the player: SDL mouse, focus and window events pass through"). With
  `keep_focus` (the e2e: a player who clicked in) only the mouse is freed and SDL still sees focus.
- **TrackMouseEvent**: SDL 2.30.7 tracks mouse-leave on each move; with the real cursor outside
  the window WM_MOUSELEAVE comes back at once and SDL resets to the real cursor position, so a
  posted WM_MOUSEMOVE never shows in GameInput.MousePos (lab 20261021-155630). The shim hooks
  TrackMouseEvent in SDL2.dll and skips it only in the keep_focus hand-off. Lab mode has no shim
  input path, so the four mouse-aim assertions of watch-input fail there by design.
- **End shot**: after the player closes the window the runner no longer calls
  `winproc.restore_noactivate` on the dead window (`closed_by_player`).
- **TargetAOE skills** (ran_mark): the press shows the marker and MainHandAttack.Pressed places
  it; OffHand/Skill1 cancel it (PlayerTargetingHelper.as:280). While aiming, other skills report
  m_wasBlocked, which is the game's behaviour, not an input loss.
- **`da-inputlog on reset` is a test cheat**: mana refilled and cooldowns zeroed every frame so
  the e2e can press every binding back to back. `devarena/arena` never turns it on. Since the user
  saw "instant mana" in a test window and asked for it to be obvious, the mod draws a red banner
  "GAMELAB TEST ENVIRONMENT: INFINITE MANA, NO COOLDOWNS" at the top of the screen while it is on
  (arial14_bold), and logs and chats an all-caps `input-warn` line on "on", every 15 s, and on
  "off". The chat itself only shows in a lobby or after the menu script's `show_chat` (a console
  function that mods can't reach, core Commands.as:13), so the banner is what a single player sees.
  Verified in lab 20261021-161444: `input-log off (168 lines) banner 2762`, and the banner is
  readable in `shots/after-inputs.png`.
- Open (assumed, not chased): in the same lab run the second skill3 press (`v`) reached the game
  (`input-btn skill3 down`) but nature_entangle stayed `input-skill-blocked`, so it didn't cast.
  The first press (`3`) did. Watch run 20261021-160710 also missed later presses while the user
  was interacting with the window; rerun it with nobody in the window.

## The deploy list was missing three modules (2026-10-22, night)

Reading the install's `mods/` back after `deploy.py modded-prod --beta` (29 bins identical to
`dist/`, core 45 files with the Priest tables, firearms with the `off-hand` param) showed no
`HWP-mercenary.bin`, `HWP-puzzles.bin` or `HWP-stash.bin`. The three modules landed on 2026-10-18
(`bdeaec5`, `3139744`, `5450408`) but were never appended to the `modded-prod` list in
`gamelab/env/environments.json`, which is what `deploy.py` builds and copies (and refuses a module
not on it). `mod-all` loads all 31 modules, so the lab never noticed. The list now has all 31;
`HWP-petwait.bin` in `dist/` is a stale 2026-10-16 artifact of a module that no longer exists.

## The rifle arm pumped through a burst in the real game (2026-10-22, night)

- **Report:** "the rifle flickers while shooting, looks like gun is going up and down during
  burst fire" (the user, playing the deployed build). The real game's log shows the hold itself
  working at its coarse level (`gun arm: held` / `lowered (1000 ms without a shot)` /
  `lowered (reloading)` pairs around every burst), so the pumping is inside a held cycle.
- **Mechanism (read from the decompiled source):** `PlayerSkillDirectional.Update` calls
  `m_owner.SetUnitScene(m_animation, false)` on every frame of a cast (:103), after `:60`'s reset
  at each cycle's start, and `SetUnitTimeScale(...)` with it. `PlayerBase.SetUnitScene` is
  `PlayAnimation3D(..., layer 1, resetTime, m_looping)` at the default speed 1.0. So the game plays
  the shot animation on at full speed every frame, and `AimHold`'s frozen first frame
  (`PlayAnimation3D(..., Hold, 0.0001)`) only held while the module's `UpdateFrame` happened to run
  after the actor update in a frame. `AimHold.Pin()` now reasserts the frozen frame right after
  the base update in `HWPFirearmsGun.Update` (the gun's own class, so nothing native runs on
  layer 1 after it in that update) and again from the module's `PreRenderFrame` (the last script
  before the frame is drawn; `Modules::Module.PreRenderFrame(int idt)`, called from
  `AGameplayGameMode.PreRenderFrame` after every update). The local player is the `Player`
  (peers are `PlayerHusk`), so `cast<Player>(m_owner) !is null` is the local check.
- **Not reproduced in the lab.** `plan-firearms-arm-burst` (new: hold the trigger through three
  cycles at timescale 0.2 and take twelve frames) shows twelve identical raised poses with the
  fix (`20261022-203557` PASS, a bullet crossing frame 8 the only change) and without it
  (`20261022-203713`, INVALID: the user's own slot-7 saves changed during the run, they were
  playing; the frames are the same). The lab renders at 60 fps on a slowed clock, where one
  frame of full-speed play is a few milliseconds of the animation; the real game's frame
  pacing differs. The fix is therefore reasoned, and the user's game is the test.
- **Regression:** `plan-firearms-arm 20261022-203851` PASS (held, lowers after 1 s, on a dodge,
  on a reload, rifle and pistol). `mod-all 20261022-203531` PASS compiled it.

## Bug list 10.22.26: sixteen commits, each with a lab scenario (2026-10-25 to 2026-10-26)

The user's list (`temp/bugs 10.22.26.txt`, kept out of git) was worked in priority order,
bugs first, then the four big features (Battlements floors in HoH2 runs, floor objectives as
their own module, Luck, the Arcane pooled bar), one agent at a time once the user asked for
that. Every area got a `fix-*` scenario (`gamelab/scenarios`, bots in `gamelab/bots/fix_*.py`)
that passes in lab mode; the commit messages (35ead89..bcd12bc) carry the run ids. The final
gates: `mod-all` with all 32 content modules `20261026-084909` PASS; `fix-objectives`
`20261026-084617` PASS; `plan-t9` (31 modules, the plan_checks bot) `20261026-084939` PASS;
`mod-town-rebuild` `20261026-085151` PASS.

### Engine and lab facts measured this session

- **A .pfb unit entry with no params must be the flat form** `<array name="x.unit"><vec2>..</vec2><int>id</int></array>`.
  The nested `<array><vec2/><int/></array>` form is only valid with a third `<dict>` of
  params; without it the engine reads past the array and the game dies with exit
  3221225477 (0xC0000005) at floor start, after "Executing scripts on start" /
  "MissionGameMode::LoadDifficulty: true", with nothing in the log. Found by bisecting the
  campaign's trap prefabs; generation prefabs carry no `special/_origin.unit` and need no
  `tiles`.
- **Textures must be power-of-two**: the engine refuses a 24x24 dead-core texture at boot;
  the Forgemaster's body core is 32x32 (0aa229e).
- **The keep's exit is a `LevelExitNext` world script fired by a `UseTrigger`**
  (`prefabs/keep/level_exit_part_*.pfb`), picked by a PrefabPicker in `level_exit.pfb` that
  fabricates after a module's `Start`; the cave and citadel exits are `LevelExitAreaNext`.
  A disabled world script does not execute (vanilla `ToggleScripts` pattern), so
  `SetEnabled(false)` seals both kinds. The objectives module retries its seal for 3 s and
  logs "exits sealed after start" when the keep's part arrives late.
- **The next floor preloads while the current one runs** and logs its own generation lines
  tagged `[preload]`; a bot reading placement lines must skip them.
- **The pathfinder ignores generator-carved corridors**: `gl pathfind` / `gl reachmap`
  answer empty from every cell of the objectives vault's corridor (sealed or open, and
  even 64 px into the floor it meets), while the prefab room's own cells path fine
  (`20261026-084617`, notes in `bot-results.jsonl`). The player walks it. The puzzles
  module's corridors are carved the same way. Doors are therefore tested by walking the
  player into them (`fix_objectives.walk_in`): the locked door's static collision stops the
  walk at the doorway, the open scene lets it through.
- **`gl usables` never lists a static sensor after a teleport** (no overlap begin), but
  `gl use <filter>` acts on the nearest match from anywhere; `gl hurt <fraction>` sets the
  hp fraction (1.0 heals); `hwp god` needs `e_cheats 1`. A level-1 Paladin dies in about a
  second on spikes or fire or among enemies: heal and god before measuring traps.
- **The player menu's Map tab cannot open in the lab**: vanilla `MapWidget::NavigationBarText`
  reads `GetInput().GetCurrentMap()`, null without a real input device
  (`BaseGameMode::UsingMouseLook`). `fix-map-colors` shoots the minimap and the overlay map
  instead; the tab is a hand check.
- **Bash heredocs halve backslashes** on this machine: a JSON `\\d` written through a
  heredoc arrives as `\d`. Regex patterns in scenarios and bots go through the Edit tool.

### What landed, by area

- Firearms (5167447, bbcc5e1): rounds from the gun to the cursor point, the reload bar in
  the world, gun poses, Snipe aim time per rank (650..325 ms), armor penetration
  30/35/45/50/60, the Recoil Roll orb (`HWPFirearmsSnipeRecoil` starts the player's own dash
  backwards along the shot).
- Specs (445bde7, f70c7fc, 0aa229e): Blink along a Shot-type ray at 112 px with effects,
  Thunder Orb 2.0 speed / 3 px body, Living Mana as one blue bar; the Forgemaster's pyres
  take Heresy, channel lock with beam and bar, boss bodies always orb; the risen run,
  summon-green with an elite ring in the summon bar's orange (255,84,0), bodies grey and
  shoot-through, a floor safety net in `summons`.
- Town (baf4dea, 8a82745, 1ca404e, 0f39987): fishing keys and personal hole loot, the
  starter rod; outdoor hotboxing, dual joints on left and right click, wild plots for
  clients; pet training at the keeper and the pet level in the character tab; the run-start
  screen's presets, NG+ row and non-host leave.
- Runs (80d69f4, 7fa662f, 06d1a0c): puzzle room check and repair, summons held at the
  door; Luck (`docs/design/luck.md`); the boss recap and the one-page last-run board.
- Campaign (7bfa624): the portal offers the HoH1 version, Dark Citadel as two Dark Halls and
  two Battlements floors, HoH1 traps and a teleporter per generated floor, Confusion.
- Co-op map (bcd12bc): per-player map colours and names, the trapped-chest banner, and the
  `objectives` module (locked vaults, a sealed way down). `docs/modules.md` has the rows.

Open from the list: enemies and pets may not follow into a vault (the corridor is off the
nav graph, above); co-op behaviour of the objectives sync, the map colours of other players
and the trapped banner on clients need a two-machine lobby; the vault room has no light.

## The bug-list branch's code review, applied (2026-10-26)

A high-effort review of the 17 commits above found ten problems; all ten are fixed, and Luck
got a place on the character sheet. Batch `review-fixes-003` re-ran every affected `fix-*`
scenario: all nine PASS: `fix-fishing-personal-loot` 20261026-094048, `fix-core-luck` 20261026-094252 (and 20261026-095714 with the character-tab step), `fix-puzzles-room-integrity` 20261026-094344, `fix-puzzles-summon-hold` 20261026-094455, `fix-objectives` 20261026-094545, `fix-recaps` 20261026-094637, `fix-forgemaster-channels` 20261026-094735, `fix-specs-arcane` 20261026-095343, `fix-map-colors` 20261026-095602; `mod-all` 20261026-095829 PASS with the same engine errors as 20261026-084909.

### Engine facts found by the review

- **A brush's points of interest are stored at the top-left plus the def's `m_gridOffset`**
  (`CellGrid` brush POIs), so a room's cell is `poi.m_pos - type.m_gridOffset`. The puzzle
  room check read them raw and checked a cell offset from the room.
- **Shared and quest loot drops only on the server, for the local looter**: vanilla
  `LootItem.SpawnLoot` returns early unless `Network::IsServer() && looter.local`, and
  `CanBeInstanced()` is `!m_shared`. A per-player roll that is "personal" must hand any
  shared entry to the local record (`HWP::Luck::SpawnLootFor(..., personal = true)`), or a
  client's fishing catch lost its shared entries.
- **`ActorBuffList.Add` with a running def calls `ActorBuff.Refresh`**, which averages the two
  intensities and keeps the longer duration (and sends it to peers). A weaker Luck buff
  after a stronger one used to halve the difference; `GiveBuff` now passes
  `2 * keep - running` so the average comes out at the stronger value.
- **Affliction pools tick with no hook**: `CompositeActorBehavior.Damage` fires
  `PlayerDamagedActor` only for non-DoT damage on the attacker's machine, and the pools
  (`ActorBuffList.Update`) deal their ticks as DoT afterwards, recording only
  `m_affectionAttacker`. The boss recap now polls the pool sum and books the drop as
  "Afflictions" to the last attacker. Effects with `dot=true` (three vanilla files) are still
  not counted.
- **Equipped gear that fails its requirements adds no modifiers**:
  `PlayerRecord.RefreshModifiers` skips any item `MayEquip` rejects, even when
  `g_dbg_ignore_equipment_requirements` let it be equipped. `hwp luck item <tier>` generated
  `chest_dex_t1a` on a paladin about half the time and the Luck never counted; it now
  generates until the base passes `MayEquip`.
- **`LootUnit.SpawnLoot` returns -1** (gold, pickups) and the item entries 1 or 0, so a sum of
  the returns is no count of drops; the personal walk counts each rolled entry, as the old
  fishing loop did (`review-fixes-002` caught a catch that dropped two units logged as 0).
- **`RaycastType::Shot` passes over shoot-through rails into the void**: Blink checks
  `g_scene.FetchTilesets(at)` past the rail and refuses a spot with no floor tiles.

### The ten fixes

1. Puzzles: rooms are recorded at `poi - m_gridOffset` (a `puzzle_room_e_20x18_a` was
   208x256 px off), so the summon hold and `hwp puzzles check` use the room's real cells.
2. Fishing: a client's catch keeps its shared entries (above).
3. Luck buffs: a weaker source no longer lowers a stronger one (above).
4. Map colours: `playercolors.names 0` hides only the far-player names, not the dots on the
   minimap, the Tab overlay and the Map tab; the HUD labels follow `ui_hud_visible`.
5. Forgemaster channel: `UnpinDash` gives back the dash cooldown the pin overrode, minus the
   time it held, instead of zeroing any cooldown under `m_left + DASH_PIN_MS`.
6. Pyre Heresy needs the Pyre Sacrifice orb (`ps-reduce > 0`); without it the pyre was spent
   for nothing.
7. Luck `RollPool`: the chance a pool pays anything stays vanilla (factor 2 had lowered a
   chest pool's no-drop share from 85% to about 81%); only the pick among entries is weighted.
8. Boss recap: affliction pool damage counted (above); reports keyed by peer id, not name.
9. Arcane Blink: no landing past a rail where there is no floor (above).
10. One copy of the room carving (`HWP::Carve`, `mods/core/scripts/HWP/Core/Carve.as`,
    bounds-checked) for puzzles and objectives, the vault asking for its south door first;
    fishing's hand-written pool walk is `HWP::Luck::SpawnLootFor`.

### Luck on the character sheet

The character tab's stat bar has a sixth cell after movement speed: the vanilla `icon-luck`
sprite and a `hwp-luck-stat` widget (registered through `LoadWidgetProducers`) that reads
the local Luck each frame and rewrites its button's tooltip with the factor and the party
factor. The bar's padding and spacing went from 24 / 8 to 6 / 7 to fit. The Mods tab's Luck
row uses the `icn-luck` glyph and the same tooltip (`.hwp.luck.stat.tip`). `fix-core-luck` opens
the tab (`gl menu character - hwp-luck-stat`) and shoots it (`character-tab.png`).

Still open: `dot=true` effects are not in the boss recap; a peer whose copy of a Luck buff is
out of step can see the refresh overshoot until the next sync; Blink keeps vanilla Teleport
rules where no floor tileset is found.

## 2026-10-26: Luck in co-op and on generated floors

Design and the site table: `docs/design/luck.md`.

### Engine facts

- **A vanilla loot roll is already shared.** `LootTablePool::SpawnLoot` picks one entry
  per pool. A shared entry spawns once, and an instanced entry (gear, trinkets) spawns once
  per player, generated per player at the picked tier. So "the same tier for everyone" was
  already true; the change is only whose Luck the roll uses.
- **Stats are per machine.** `PlayerRecord.RefreshModifiers` runs on the record's own
  machine. The host's copy of a client's record need not carry the client's Luck (buffs,
  the cheat), so each machine now reports its own (`hwp.luck.report`).
- **The next floor is generated in another script context** (the "[preload]" one). It
  constructs every module again with fresh globals (`g_cheat` is 0 there) and has no lobby
  records worth reading. `MissionGameMode.Generate(save)` calls `LoadFlags(save, true)`,
  which loads `g_scalars`, the float run scalars that `AGameplayGameMode.Save` writes. A
  scalar is the channel into generation: the host keeps `hwp_luck_party` set to the
  party's average. `ScalarBank.Set(name, 0)` deletes the scalar, which `IsSet` then
  reports as unset.
- **Timing on a new floor.** `RewardSpot::SpawnRewards` runs on the host in
  `MissionGameMode.Start`, before the first `UpdateFrame`. The fishing module's
  `SetupRun` runs about 1 s after the floor starts, and by then the per-frame scalar
  refresh had already replaced the carried value with the new context's view (the cheat
  lost, x1). The fix is a snapshot on the first frame (`SnapFloorLuck`), taken before the
  refresh.
- **Secret rooms.** Every theme has a `SpawnPrefabSet` whose set ends in `_secrets`
  (`keep_secrets` min 1 max 1; barracks and cave max 2; crypt, courts and temple max 1).
  `PlacePrefabs` places up to the max where the patterns match and removes overlapping
  spots. On the first bandit keep floor at 75 % the extra room rolled (max 2) but one was
  placed: the five matching spots were on one wall and overlapped. The keep's secret defs
  have no max-num, so this is a real lack of space, not a limit.
- **Floor rewards.** RewardSpot's `intensity` (0..1, from depth and the spot's Quality)
  picks the tiers of exp scrolls, valuables, trinket and equipment chests, caches, health
  food (apple, orange, fish, meat) and mana pickups. Each count is
  `roll_round(lerp(min, max, randf()))`, and blueprints are `roll_round(0.25)` behind the
  `blueprint_cooldown` scalar.
- **Blueprints.** `BlueprintBehavior` is built per machine and picks a factory (Tavern food
  and drink, EquipmentModifier enchantments, Trinket). Each factory picks with `randi`
  among the candidates its buildings unlock. The lab town has none of those buildings
  ("No blueprint factory able to produce blueprint! 3 factories"), so the quality pick is
  sampled with `hwp luck roll quality` instead.
- **Dyes** are chest and cache loot only. The pinned SDK references the dye bucket units
  (`items/dyes/dye_bucket_*.unit`) in ten tables in `tweak/loot/chests.sval` (the
  `chest_*` and `cache_*` ones) and nowhere else: not in a prefab, a level, a theme or a
  script. `probe-dyes-floor` 20261026-104054 counted every dye bucket unit on two fresh
  floors (`querycmp` levelType, nothing opened): 0 on the first bandit keep floor (5 chests
  and caches) and 0 on the temple floor (3). Dyes seen lying on a floor are spilled from an
  opened cache or chest. In the chest tables they are a pool of their own (bronze trinket
  4 x 150, 60 % pays; silver and gold 40 %; equipment chests one bucket at 20-25 %), where
  `RollPool`'s weighting does nothing (equal weights), so `DyePool` multiplies their pay
  share instead (fix-core-luck 20261026-104254: none 1214 of 3000 at Luck 0, 0 at 500).
- **The imp** is a per-theme `*_imp` SpawnPrefabSet with `exec-chance 0.1` (barracks,
  cave_dark, courts, crypt, dark_halls, dungeon, forest, temple; not the keep), each prefab
  with a `run-unique-flag`. `DungeonGenerator` rolls `randf() > m_execChance` before it
  calls `Execute`, so a Luck chance has to be rolled inside `Execute` with the command's
  own chance set to 1. The crypt mission's floor 0 is the temple theme (`temple_imp`).
- **Clients and floor values.** Per-floor values reach a client only by message: a chest's
  lock and ace roll is a hash every machine computes itself, so the host broadcasts its
  floor Luck (`hwp.luck.floor`) and a client's `HWPChest` waits for it (10 s, like the
  settings sync).

### Built

- Chests, caches and strongboxes roll at the opener's Luck (`OpenerFactor`, log suffix
  `(opener <name>, Luck <n>)`), and so does a fish's loot. Abyss cracks and the key accept
  roll use the party average.
- `LuckFloors.as`, with these overrides: `WorldScript/RewardSpot.as` and `BlueprintBank.as`
  (vanilla copies in `.orig`, changes marked `// HWP`); the fishing hole chance.
- Keys: the floor's key budget share and its tier pick, and a gold chest's ace chance
  (at most 50 %), at the floor factor. The imp's room at 10 % x the floor factor.
- `hwp luck roll quality|secret|count <n> [luck]`.

### Tests

- Scenarios: `fix-core-luck` 20261026-102311 (quality picks: common 1533 and rare 718 at
  Luck 0, common 465 and rare 1280 at Luck 500; extra secret rooms 0 and 2276 of 3000;
  count means 494 and 855 per mille), `fix-luck-floors` 20261026-103349 (a gold chest
  rolled ace at 50 %, the key budget at x6), `fix-luck-imp` 20261026-103414 (not rolled) and
  20261026-103556 (rolled, placed 1); `mod-keys`, `mod-strongbox`, `mod-all`,
  `mod-abyss`, `mod-fishing`, `mod-fishing-spots`, `fix-fishing-personal-loot` pass.
- Not run on two machines: the client reports reaching the host.

## 2026-10-26: the combo orb, and chest art for the alt-art chests

### Engine facts

- **Breakable loot.** `Breakable.DamageEffects` rolls `m_lootTable.SpawnLoot(attacker, pos)`
  on the host only and never in town. The tables are `Item::GetLootTable(id)` objects shared
  by every unit that names them (`loot` param), so a pool appended to one reaches every box,
  vase or barrel using it. Boxes, crates and barrels use `barrel_wood_normal` and
  `barrel_wood_poor`, sacks `sack`, big vases and urns `vase`, small vases `vase_small`
  (`tweak/loot/containers.sval`); 53 other breakables (furniture and the like) have no table.
  Tables are rebuilt per script context, so the module appends its pool again each time
  ("(5 new)" on every load).
- **A script loot entry.** `Item::LootEntry` subclasses work in a table:
  `LootTablePool.SpawnLoot` rolls `randi(1000)` against the entries' `m_chance`, then calls
  the picked entry once per player, or only for the local (host) record when
  `CanBeInstanced()` is false, with the break position.
- **A local pickup.** A `netsync="none"` unit with a `Pickup` works per machine: `Picked`
  applies the effects for the local Player (not a husk), hides it and destroys it, with no
  message. `player-only` (the default) takes only a `Player`, which pets and husks are not.
  `MiniPet.IsPickupOkay` takes a plain `Pickup` only for the health, mana and experience
  pickup triggers, so a pickup without `pickup-trigger` is never fetched by a pet (the pets
  module calls the same check).
- **Can it be picked up.** `CanApplyEffects` is true when any effect but `ShowFloatingText`
  can apply, so a `PlaySound` effect would make anything pickable; the orb plays its sound
  through the Pickup's own `sound`. `Player.GiveCombo` does nothing when
  `currStats.ComboCountMax <= 0` (combo not unlocked) or combo is already on.
- **Who broke it.** `Breakable.DamageEffects` passes its attacker to
  `LootTable.SpawnLoot(Actor@)`, which hands every pool that player's record (null: the
  local, host, record). A client's hit arrives on the host as `NetDamage` with the client's
  husk as attacker, so the record is the client's.
- **The orb art** is `items/misc/base.png` 0 96 16 16, the vanilla skill point pickup
  (`items/misc/upgrade_skill.unit`), which no level or loot table places.

### Built

- `mods/groupcombo/scripts/HWP/GroupCombo/ComboOrb.as`: a `ComboOrbPool` (a
  `LootTablePool` subclass; its `SpawnLoot` override is called) appended to the five
  container tables. It rolls once per break at the breaker's own Luck:
  `groupcombo.orb.permille` (default 1, 0.1 %) times `1 + Luck / 100`, at most
  `groupcombo.orb.max_permille` (default 10, 1 %, at 900 Luck). The first version was a
  one-entry `LootEntry` pool at 1 %; an entry cannot see the breaker, because
  `LootTablePool.SpawnLoot` replaces `looter` with each player in turn (the local one for a
  not-instanced entry), so the roll moved up to the pool, which still gets the breaker from
  `LootTable.SpawnLootPlr`. The host broadcasts `groupcombo.orb` with the
  position; every machine gives its own player a local `items/hwp/combo_orb.unit` there if
  that player has combo unlocked. `HWPComboOrb` (global, the unit's effect) calls
  `GiveCombo`; while combo is on the orb stays on the floor. `hwp comboorb [drop|break
  [radius]]` (drop and break are host cheats; `break` is the game's `Breakable.Damage` on the
  nearest breakable with loot).
- The **Chest Art Picker** page (https://claude.ai/artifact/CVPvFos2M39nHRdkMWL6qH, source
  `.screenshots/chest-art/chest-art-picker.html`, git-ignored): every chest in
  `items/misc/base.png`, each with a chest type (bronze, silver, gold, ace, platinum) and
  areas 1 to 8. Used (8): the equipment chests at 100 0/18/36/54 (16 x 18), the trinket
  chests at 134 0/18/36 (12 x 18), the map reward chest at 171 0 (18 x 19,
  `items/equipment_map_reward.unit`). Unused (17): the trinket chest at 134 54, and a 4 x 4
  block at 32-84 x 0-72, rows bronze, silver, blue steel and gold (18 px each), columns at
  x 32 and 44 (12 px, trinket size: plain, strapped) and 56 and 70 (14 px: rimmed, the gold
  one with a red lid; large and ornate). The chests in the block touch, so the columns were
  found from their bright 2 px side rims (32-33 ... 42-43, 44-45 ... 54-55, 56-57 ... 68-69,
  70-71 ... 82-83; 76-77 is the large chest's middle strap, not an edge). The first cuts
  took 56 and 68 as 12 and 16 px, which clipped the rimmed chests' right rim and gave the
  large ones that rim on their left.
  The picks are in its database (`picks/main`); the alt-art chests are built from them.
  The frames at 116 0 and 84 0 in base.png are chest shadows, not chests.

### Tests

- `fix-combo-orb` 20261026-115538 (solo, bandit keep floor 0): the chance at 0, 500 and 2000
  Luck reads 0.10, 0.60 and 1.00 %; with base 100 and max 1000 per mille a vase broken at
  900 Luck logs `combo orb rolled for Pilot (Luck 900, chance 100.00 %)`. Then at chance
  1000 (as 20261026-113813 did for the first version): the status line,
  no orb while combo is locked ("none for us, combo is locked"), an orb at the broken vase
  once `combo_kills` is learned with combo still off, combo on after stepping on it and the
  orb gone, a second orb left alone while in combo, taken once combo lapsed.
- `mod-groupcombo` 20261026-113919 and `mod-all` 20261026-113935 pass.
- Not run on two machines: each player getting their own orb.

## 2026-10-26: alt-art chests by area, and the red skull ace key

### Engine facts

- **Areas are acts.** `MissionLevel.m_actNameBase` is the level's `act-name`, from the level
  dict or its theme (`tweak/missions/themes_*.sval`: `.location.act.forest`, ...); boss and
  some story levels set their own, a few have none. The game shows it as the region banner
  (`MissionGameMode`, `AddAnnounce(m_actName, m_levelName, "region_enter")`). Counting act
  changes along `MissionDef.m_levels` gives Dark Citadel 9 areas (forest, dark caves, forest
  again, temple, crypt, dungeon, barracks, courts, dark halls; the shortcut level after them
  is a 10th), the story missions up to 8, Bandit Keep 1. The level being played is
  `cast<MissionGameModeBase>(g_gameMode).m_missionLevel` on every machine (set from the
  level's save data), and its `m_mission.m_levels` index matches the gamelab `mission`
  verb's floor index.
- **A unit can carry art variants as named scenes** and switch with
  `UnitPtr.SetUnitScene(name, false)`; collision, lights and minimap sprite come with the
  scene, so each variant is a full copy. `<scenes start="vanilla">` keeps the original as
  the start scene (the attribute vanilla's `items/equipment_map_reward.unit` uses).
- **The items material draws an occluded item as a magenta silhouette** (`items/items.mats`
  `item`: `<xray value="255 0 255 255">`). A key dropped behind a wall top looks magenta;
  that is not a missing texture.
- **Gold pickups already scale their sprite by amount.** `Material::MaterialPickup.Initialize`
  picks the scene from the unit's `sets` (`items/materials/gold.unit`: 1g, several (2-5
  coins), 10g, 50g, 250g, the highest set at or below the amount) when the drop is made, so
  the amount is known before anyone picks it up. Unused gold art in `items/misc/base.png`:
  the pile at 80 112 (between the 10g and 50g piles) and four HoH1 coin-stack sprites at
  0 0, 16 0, 0 16 and 16 16.

### Built

- `mods/keys/tweak/hwp/chest_art.sval`: the Chest Art Picker's picks (`picks/main`, read
  2026-10-26) plus the user's notes: trinket chests plain (1-3), vanilla (4-5), strapped
  (6-8); cursed chests blue steel rimmed (1-4) and large (5-8); ace trinket chests gold
  rimmed (1-5) and gold large (6-8); ace equipment chests the map reward chest; equipment
  and platinum chests unchanged; areas past 8 use 8. The picker's platinum trinket picks
  (steel plain 1-2, the unused platinum trinket chest 3-4, steel strapped 5-8) have no chest
  to go on: the game has no platinum trinket chest.
- `tools/class_units.py`: module.json `scene_art` adds one scene per sprite to the generated
  class-swap copies (the floor sprite swapped, kept bottom-centred); `tools/build.py`
  documents the key.
- `mods/keys/scripts/HWP/Keys/ChestArt.as` (area count, table, `hwp chestart [area <n>|off]`)
  and `HWPChest.ApplyArt`: the area's scene on the first tick, the ace scene once a gold chest
  rolls ace (the red tint only when there is no ace art).
- The ace key is the vanilla skull key (`items/special/keys.unit:key_skull`, base.png 48 0)
  multiplied by (1, 0.25, 0.2): `mods/keys/items/hwp/keys/key_ace.png`, used by
  `key_ace.unit`, the HUD (`gui/hwp_keys.gui`) and the merchant (`KeyIconTexture`). The ace
  key's default price is 20000 (was 50000).

### Tests

- `fix-chest-art` 20261026-124741 (and 20261026-124547, whose first two screenshots failed
  to save: a colon in the shot name): area 1 on bandit keep floor 0, area 5 on Dark Citadel
  index 7 (crypt_1), area 9 on index 19 (dark_halls_1), whose own floor chests logged the
  area 8 art; spawned chests at override areas 1, 4, 6 and 9 took the expected scenes; ace
  chests at 3 and 7 took gold rimmed / gold large and the map reward chest; the ace key
  dropped as `items/hwp/keys/key_ace.unit` and shows red in the HUD.
- `mod-keys` 20261026-124945 and `mod-all` 20261026-125000 pass.
- Not checked in game: the merchant's ace key price and icon (data only), two machines
  (each counts the area itself, nothing is sent).

## 2026-10-26: gold pickups show their amount with 15 coin sprites

Engine facts:

- Gold gain is applied at pickup, not at the drop. `MaterialPickup` takes
  `player.m_record.GetMaterialModifier(m_type)` when the gold is collected
  (`Behaviors/Objects/MaterialPickup.as:262`). That is `(MaterialGainMul +
  g_ngp * Tweak::NGPMaterialGain) * MaterialGainMulMul` (`PlayerRecord.as:2558`; trinkets
  and gear add `gold-mul` 1.1-2). So the scene, picked in `Initialize` from the amount
  passed to `DropMaterial`, shows the base amount. Our Luck does not change gold amounts
  either: it changes which loot entries roll and how often, and a `LootMaterial` rolls
  `randi(max - min) + min` (`Items/LootTable.as`).
- A floor reward spot of gold (`WorldScript/RewardSpot.as:196-219`) is
  `75 * lerp(0.5, 3, intensity) * (0.5 + randf())`, at most about 337. Up to three extra
  piles drop at 25-66 % of that.
- `UnitPtr.GetCurrentUnitScene().GetName()` gives a unit's current scene name (vanilla
  `ShadowWall.as:18`).

Built: core overrides `items/materials/gold.unit` (with a pristine `.orig`). The behavior
and the `shared` scene are vanilla. The `sets` are 1/5/10/15/20 bronze coin and piles,
25/50/75/100/150 silver, and 200/250/300/350/400 gold (frames bronze 32 96, 64-112 80;
silver 48 96, 64-112 96; gold 48 112, 64-112 112). The biggest pile of each metal has
vanilla 250g's two glints. Silver uses the white `material_reflection.effect` at 0.8 the
alpha; the rest use `gold_reflection.effect`. The `several` scene set and vanilla scene
names are gone; nothing in the scripts refers to them. The silver piles are the art of
Avarice's fool's gold (`u_fools_gold_*`); the user is fine with that. The thresholds were
lowered from the user's first idea (silver at 100, gold at 1000) because no single drop
reaches 1000 (survey above and in the core README); the largest are 200-450.

`gl near` now reports each unit's `scene` and a material pickup's `amount`.

Tests: `fix-gold-sprites` 20261026-131823 passed. All 15 thresholds took their scene with
the right amount. The amounts just under them (4, 9, 24, 49, 149, 199, 399) took the tier
below, and 1000 and 5000 stayed on gold_5. Walking onto the 300 pile paid gold (0 to
725 with neighbours). The screenshots show three rows: bronze, silver, gold. `mod-all`
20261026-131915 passed; `build.py --check` and `list_verbs.py --check` are OK. Not seen:
how it reads at full resolution (the lab renders 640x360).

## 2026-10-26: the October work merged with main's Dev Arena (branch features-20261026)

The 28 commits from 2026-10-22 to 10-26 sat on a base older than main's Dev Arena merge
(PRs #10-#12), so origin/main was merged into the branch. Conflicts were in RE_NOTES (both
sides appended sessions: main's 10-18 to 10-21 come first), `docs/modules.md` (the campaign
row from here; devarena and vanilla-tuning from main), the mission-ranger fixture's `about`
(main's Warden build plus the note on the dropped dash-charges probe) and the generated
verb list (regenerated).

Main's GameLab sends a scenario's `hwp <rest>` line as `setvar hwp_line <rest>` through the
inbox (`gamelab/session.py` console_verb). That needs core's `hwp_line` cvar
(`Commands.as` OnHwpLine, `cvar_flags::TriggerChanged`), which was only in the dev-arena
WIP snapshot 6ee00a1 and never reached core on main: every `hwp` line failed with
"setvar: no cvar hwp_line of a settable type (type 10)" (fix-chest-art 20261026-132440).
It is ported unchanged from 6ee00a1; fix-chest-art and mod-core then passed (132631,
132724).

The merged tree's first batch passed 29 of 38 scenarios. The other nine came from main's
GameLab changes meeting this branch's bots, not from the mods:
- **sval `file:entry`.** Main's probe split the path at `.sval:` before the lookup, but a file
  of named roots (`fishing_keys.sval`, `<svals><dict name="keys">`) resolves only as the
  whole `file:entry` path. SvalDump now tries the whole path first and splits only when that
  fails (fix-fishing-keys).
- **The widgets dump truncates.** Main's dump carries every node's screen position and fills
  its byte cap before the HUD's components. `plan_checks.widget()` now retries one root at a
  time when the dump says `truncated` (fix-objectives).
- **Cheat mirrors.** The inbox sends a CHEAT_FUNCS name as `cheat <fn>`, and gamelab-hands
  needs a mirror for each one. Added cht_give_health, cht_damage, cht_give_mana,
  cht_clear_trinkets, cht_give_specific_trinket, cht_spawn_specific_equipment,
  cht_add_blueprint and cht_add_all_blueprints (fix-firearms-snipe).
- **The inbox types into a focused field.** The inbox's text frames also reach a focused text
  field: "!gl c33 state~" landed in the character-name field. fix_runstart clears the field
  before typing.
- **Inbox latency.** Round trips are slower, so three bots changed. fix-farming-hotbox waits
  1.5 s after `gl wield`. fix-firearms-poses checks that the rifle is down on dodge without a
  time limit (the elapsed time goes in the note). fix-puzzles-summon-hold leaves the room
  with `gl teleport`, because the `_b` rooms have puzzle units by the door.
- fix-combo-orb and fix-firearms-aim-diagonal failed once and passed on rerun.

With these, all 38 pass on the merged tree (last reruns 20261026-135938 to -141120).

## 2026-10-26: tavern levels 4-6, and trinkets that scale with NG+

### Engine facts
- **The loadout's tavern row needs a guild hall.** `tweak/town/loadouts.sval` gives the
  `tavern` loadout the conditional `town building guild_hall ge 0`. Without it,
  MissionLoadoutMenu skips the row and never calls `BuildGUI`. `gl func tavern open` still
  reaches `MissionLoadout::Get("tavern")`, so a picker opens over a loadout with no row.
  Its Apply then hits a null `m_groupW` in `UpdateIcons` (vanilla code; run
  20261026-141417). A fresh lab town has no guild hall. The mod now returns early when
  there is no row, and fix_tavern builds the guild hall first.
- **A fresh town offers no Simple Broth.** The `tavern_simple_broth` checkbox is missing from
  the picker; hearty, elemental breakfast, beasts and foragers' feast are there.
- **Trinket modifiers can be rebuilt live.** `Item::Trinket.m_modifiers` and `m_modifiers2`
  (the attuned set) are public arrays. `Modifiers::LoadIModifiers(u, dict, Role::Both,
  "" / "attune-", SyncVerb::Trinket, m_idHash)` builds them again from any dict. Then
  `PlayerRecord.RefreshModifiers()` and `RefreshStats()` apply them. Max health followed in
  the same frame (190 to 205 at NG+ 3 with the Amulet of Health).
- **An attuned trinket uses only `m_modifiers2`.** A trinket whose attuned set changes only a
  cooldown still needs its numbers patched in both sets.
- **`intensity-mul` in a trigger's effects.** A class-less dict in an effects array is an
  EffectListMod (`LoadEffect`, IEffect.as:117-133). Its `intensity-mul` vec2 scales every
  effect after it. TriggerEffect loads its list through `LoadEffects`, so one entry put first
  scales proc damage that lives in a projectile or unit file.
- **`Modifiers::Buff` hard-codes intensity 1** (`ActorBuff(player, m_buff, 1.0f, false)`).
  Arctic Step's frost gets its intensity through a subclass.
- `Resources::GetString` fills `%param%` from the `?a=1&b=2` query of the key, so a patched
  `desc` string gives the scaled tooltip.

### Built
- `tavern`: the README row, and `docs/modules.md` rows for tavern and trinkets.
- `trinkets` (new mod, no overrides): `HWP/Trinkets/NGScaling.as` has the spec table of 56
  trinkets from the Trinket Map verdicts. It patches a copy of each trinket's sval dict per
  NG+ level (`int(g_ngp + 0.5)`) and checks the level every frame, so the loadout's NG+
  picker takes effect at once. It also has `HWPTrinketNGBuff`, the setting
  `trinkets.ngp_scaling`, and `hwp trinkets [show <id> | ng <n>]`.
- Assumptions: "+5 res" on the books is read as +5 attack or spell power. The Chicken Feet
  amount is per 500 ms tick (+0.25), which shows as +0.5 mana per second. Apothecary's
  Flask is 2 charges (4 attuned) from NG+ 4.

### Tests
- mod-tavern PASS (20261026-144247): slots per level, a full pick of 4 foods (the oldest
  drops) and 6 drinks, the picks kept, and a run started with 3 foods and 5 drinks.
- mod-trinkets PASS (20261026-143558): all 56 found. Amulet of Health at NG+ 3 shows +45
  (attuned +90) and max health is 15 higher. Searing Torch 80 with its 2 s cooldown kept,
  Chicken Feet 3.5, Arctic Step 60, Tincture 8 s, Flask +2/+4 at NG+ 4, and NG+ 0 restores
  the originals.

## 2026-10-26: Way Gates (teleporters across town)

### Engine facts
- **Every vanilla town building is plotless.** None of the 16 building svals names a plot.
  `TownRecord.m_plots` is empty in the lab town. `gl build` adds the building with
  `plotHash 0`. The base town segment (`tweak/town/prefabs_segments.sval`, set
  `town_segment_base`) places each building prefab at a fixed cell. `PlaceTownPlacedPrefab`
  matches the prefab to its BuildingDef (`GetBuildingDef`, any tier or the unbuilt
  prefab). Nested prefabs (chapel, guild hall, magic shop) carry the apothecary, enchanter,
  pyre and treasury. The cells are: tavern (-4,-11), guild hall (-53,4), blacksmith
  (-30,28), general store (-40,28), magic shop (-64,28), chapel (40,0), library (36,22),
  hunter's cabin (66,48), architect (9,67), tailor (-9,33), trading post (-96,16), training
  grounds (-47,-35), apothecary (-66,48), enchanter (-55,34), pyre (61,-15), treasury
  (-49,-18). Core's pyre lookup (`Town.as`) already walks the same table.
- **Building variations carry no `grid-pos` or `grid-size`.** There is no footprint to aim
  at, and the cell is the prefab's origin (inside the walk-in buildings).
- **Vanilla keeps one NPC per unit type on the host.** `CompositeActorBehaviorNPC.
  CheckForExistance` removes the others. With three gates, two died within a second and
  were respawned every second. Core's `HWPLocalNPC` (an empty `CheckForExistance`) fixes
  it.
- **A cloned widget needs `m_idHash`.** `Widget.GetWidgetById` matches children by
  `m_idHash` (`GetWidgetByIdImpl`), so setting only `m_id` on a `Clone()` leaves `gl press`
  (and any lookup) unable to find it.
- **`array.sort` with a callback throws "Index out of bounds" on an empty array.**
- **The lab player drifts after any teleport,** at about 90 px/s. The direction differs
  each time. There is no stick input and the Pilot is idle (`gl controller`,
  `gl pilot status`); the cause is unknown. Read the position at once after a teleport.
- `Scene.QueryRect(..., RaycastType::Any)` returns the walls of town buildings as
  `:Physics_Rectangle` and `:Physics_Freeform` units, alongside furniture and actors.

### Built
- `waygates` (new mod, no overrides): `HWP/WayGates/WayGatesModule.as` (gate list, spawns,
  the town-reload watch, `Go`) and `WayGateShop.as` (`HWPWayGateShop` and
  `HWPWayGateMenu`, one cloned button per gate, the current one disabled).
  `doodads/hwp/hwp_waygate.unit` uses the teleport beacon's lit pad sprite.
  `gui/hwp_waygates.gui`, lang, settings `waygates.enabled` and `waygates.square_x/_y`,
  and `hwp waygates [go <n>]`.
- Where the gates go: the building's cell plus three cells south, then the nearest spot with
  nothing solid in a 20x20 box. Actors are ignored, so the spots come out the same on
  every machine and every reload. At every building's last tier, each gate lands within
  about 150 px of the building's vendor.

### Tests
- mod-waygates PASS (20261026-150438). It builds a guild hall and a tavern in the fixture
  town and reloads it. Then 3 gates are listed (square first), with a unit at each spot.
  The square's gate opens HWPWayGateMenu with 3 buttons, the square's disabled. Pressing
  the tavern's button puts the player on the tavern gate. After a guild hall upgrade
  reloads the town, the gates are back.

## 2026-10-26: the HoH1 trinkets, new trinket sets, and vanilla set changes

### Engine facts
- `Item::TrinketSet` with `merge-set-bonuses` true appends each lower tier's merged list to
  the next. A set with 3 or more tiers therefore gets its lower tiers more than once (tier 3
  gets tier 1 twice). New sets list every tier's modifiers by hand with the merge off.
  `GetModifiers(num)` returns the highest tier with `m_num <= num`.
- The bonus loop in `TrinketSet` only reads keys 1..`items.length()`, so a tier can't be
  past the piece count. Patching a set at run time (`HoH1.as`): set `trinket.m_set`,
  `set.m_totItems++`, then rebuild `m_bonuses` with `LoadIModifiers(..., SyncVerb::TrinketSet,
  set.m_idHash)`. Netsync matches the modifier's index within one list, so cumulative tiers
  keep the indices unique.
- Modifier conditionals on functions that take a second `Actor@` (`DamageMul`,
  `NonLethalDamage`) test `m_condTargetOther ? enemy : player`. Self conditions on those
  (Pendant of Penance, the 6-piece Spheres) need `cond-target-self` true.
  `CheckConditionals(null)` is false.
- `HitscanRandomEnemy` and `ShootRandomEnemy` are `IEffect` only, not `IAction`, so a unit's
  `CompositeActorSkill` can't use them. The Nimbus uses a `ChannelingBeamSkill` instead.
  `Nova` is both.
- `Player.Update` calls `RefreshStats()` every frame, so a stat modifier that reads missing
  health stays current without a trigger.
- The trinket shop is `TrinketShopShopContent` (`m_toBuy` 2, `priceRate` 1 + 0.2 x shop
  level). A class swap can add picks in `GetItems` and rebuild the items at a new price
  rate; save the "picked already" flag with the shop.

### Built
- `mods/trinkets`: 37 trinkets (`tweak/hwp/trinkets_hoh1.sval`), 10 buffs, the Nimbus unit,
  8 sets, the Emblems of Hermes, Apothecary's Supplies and Trader's Coin changes, and 134
  strings. `HoH1.as` holds the set patching, `HWPTrinketComboKills`,
  `HWPTrinketMissingHealthSpeed`, `HWPTrinketShopContent`, `hwp trinkets hoh1` and
  `hwp trinkets set <id>`. NG+ scaling covers Judgement and the Talisman of Conflagration
  (58 trinkets).
- `mods/keys` `HWPGiveKey.as`: the Key Ring's `hwp-key-ring` stat gives a chance of a second
  key (tier 1/2/3 at 60/30/10).
- Tuned from the plan: Spreading Corruption is +30% damage taken (+60% attuned), not x3.
  Talisman of Decay's attuned aura is the vanilla greater vulnerability (x1.3). Charms of
  Fortune's Luck uses the x5 HoH1 scale (+5, then +20 in all). Elven Ruby is a rare with no
  set (its note), though its verdict says remove.

### Tests
- `mod-trinkets` (lab) PASS: `gamelab/results/20261026-163716-mod-trinkets-lab`. All 37
  load. Apothecary's 4-piece tier holds 3 modifiers (no merge duplicate). Spheres of Power
  has tiers 2-6. Lucky Hat + Lucky Horseshoe + the Charms 2-piece read Luck 35. Trader's
  Coin, Fancy Plume and Key Ring read shop price x0.75, stock +2 and key ring 50%.
  Judgement reads 12, then 14 at NG+ 2.
- Not run in a dungeon yet: the procs in combat, the Nimbus, the guardian, the trinket
  shop's extra stock and the key ring's extra key.

### HoH1 trinket icons (local import)
- HoH1 item icons are 12x12 cells of `items/items.png`, named in `items/<quality>.sval`
  (`<array name="icon">` texture, frame count, rect). All 37 of ours are there under the
  HoH1 id (`hwp_` dropped, `_` to `-`).
- `tools/hoh1/import_hoh1.py trinkets` puts each one in the middle of a 16x16 cell of
  `mods/trinkets/gui/hwp/icons_trinkets_hoh1.png`. `hwp_trinkets_hoh1art.lang` lists the
  ids in sheet order (`.hwp.trinkets.hoh1art`). Both are the module's `local` files and
  gitignored. At load, `HoH1.as` checks `Resources::HasString` for that string and sets
  `Item::Trinket.m_icon` to a `ScriptSprite` on the sheet. The inventory, shop and tooltip
  read `GetIcon()` each time, so nothing else is needed. Without the import: placeholders.
- `mod-trinkets` (lab) PASS: `20261026-165100-mod-trinkets-lab`, "HoH1 icons: 37 of 37",
  bot flag `h1_icons`. `shots/trinket-inventory.png` shows the Lucky Hat, Horseshoe,
  Fancy Plume and Key Ring with their HoH1 icons in the trinket inventory.

## 2026-10-26: Roulette

### Engine facts
- **`HWP::Net::Broadcast` runs the host's own handler synchronously,** inside the call
  (`Net.as` `DispatchEvent` after `SendToAll`). Host code that broadcasts its state and
  also reacts to that event in the handler sees the change before the broadcast returns.
  The roulette host keeps its round in separate `h_*` variables and every machine,
  the host included, changes the shared `g_*` view only in `OnState`.
- **A tavern table's food is its unit scene.** The `table_wood_*` units start in scenes
  like `food1`, `food_less1` or `feast1`; `UnitPtr.SetUnitScene("default", true)` shows the
  bare table. Each tier lays its tables out differently (tier 1 has six, tier 3 adds the
  back room's feast tables at y -304 and -339). A table right behind the tavern's front
  wall (tier 1's `table_wood_poor_v` at -82,-132) is mostly hidden by the wall.
- `AInteractableWidget` has no `Update` of its own: a subclass that overrides `Update`
  calls `Widget::Update(dt)`.
- A 768x22 sprite sheet was refused at boot (power of two, as noted before). The wheel's
  24 frames sit on a 256x128 grid.

### Built
- `roulette` (new mod, no overrides): `HWP/Roulette/RouletteTable.as` (the 157 bets, the
  host's rounds, settlement, refunds, `hwp roulette`), `RouletteMenu.as`
  (`HWPRouletteShop`, `HWPRouletteMenu`, the board widget with edge and corner hit-testing,
  the scrolling number strip) and `RouletteModule.as` (the wheel on the table).
  `doodads/hwp/hwp_roulette_wheel.unit` (`HWPLocalNPC`, scenes `idle` and `spin`),
  `roulette_wheel.png` from `tools/generate/make_roulette_art.py`, `gui/hwp_roulette.gui`, lang,
  setting `roulette.max_stake`.
- The payout is stake + stake x odds x (1 + Luck/100 + gold find), where gold find is the
  record's `MaterialGainMul * MaterialGainMulMul` minus 1, without the NG+ material bonus.
- The wheel goes on the main-hall table nearest (-165,-210) with y between -280 and -150:
  tier 1 `table_wood_poor_round` (-168,-224), tier 2 `table_wood_common_round` (-167,-218),
  tier 3 `table_wood_common_v` (-200,-152). It falls back to the table nearest the
  gambler's spot.

### Tests
- mod-roulette PASS (20261026-172759). With Luck 20, 1000 each on s:17, c:13, odd and
  red and a forced 17: gold 200000 -> 196000 -> 251800, paid 55800 (35000, 8000 and 1000
  won, each x1.2, plus the stakes). The wheel shows `spin` while the ball runs and `idle`
  after. Cleared chips come back in full; the eleventh 100K chip is refused. After
  upgrades to tiers 2 and 3 the one wheel is back on a hall table.

## 2026-10-26: Auto Aim

### Engine facts
- **An AOE skill's reticle comes from two helper methods.** `PlayerTargetingHelper.Update`
  takes the TargetAOE target from `CalcGamepadTargetPos` (the stick: `m_gamepadRelTarget`,
  moved by the stick each frame, starting 150 px out along the aim) or
  `CalcMouseTargetPos(ToWorldspace(input.MousePos))`. It then activates on
  `MainHandAttack.Pressed`, or on the skill button's release with `g_quickcast`. Both
  methods are script methods, so a subclass can override them. A gamepad override should
  also set `m_gamepadRelTarget`, or the next frame's stick input starts from the old spot.
- `GameInput.UsingGamepad` is false in the lab (no pad). `gl mouse` pins only the UI
  cursor (the game mode's), not `GameInput.MousePos`; `gl inputtarget` writes the world
  cursor every frame.
- The settings-search checks in plan-newa-a fail with or without this session's changes
  (20261026-174622, core changes stashed): the GameLab command text ("!gl c14 menu
  hwp_options -") lands in the focused search field. Their last pass was 20261018-132014.
  Not fixed here.

### Built
- Core: `scripts/HWP/Core/Aim.as` (`HWP::Aim::OnAdjust`, `OnPreUpdate`, `FireTargeted`).
  `HWPSkillKeysHelper` overrides `CalcGamepadTargetPos` and `CalcMouseTargetPos` to pass
  the vanilla reticle through the adjusters, and runs the pre-update hooks before the
  vanilla `Update`. The Plus tab gets four rows (`autoaim`, `aimcone`, `autofire`,
  `autoskill`); all rows are now 22 px high so nine fit above the hint.
- `autoaim` (new mod, no overrides), a remake of Workshop 3732392493.
  - Target: the enemy nearest the vanilla reticle, among targetable, living
    `FetchActorsWithOtherTeam` actors within range (`rangeMax` plus half the reticle,
    the spot clamped to `rangeMax`). It must be inside the cone around the reticle's
    direction and in plain sight (the ShootRandomEnemy Shot raycast).
  - Auto fire: the snap recorded by the adjuster fires on the next frame's pre-update.
  - Auto skill: the first ready TargetAOE spell, with mana at or over the share, at most
    once every `autoaim.skill_buffer_ms`.
  - Modes: 0 off, 1 controller (the default), 2 controller and mouse.

### Tests
- mod-autoaim PASS (20261026-174359): a town ranger and a target dummy 80 px south, mode 2.
  - Holding Skill 1 fires Marked Shot at the dummy (auto fire).
  - With auto fire off, the reticle snaps to the dummy's spot and nothing fires.
  - A 90 degree cone does not pick the dummy with the cursor north, and does with it south.
  - Unpressed, Marked Shot casts itself at the dummy (auto skill).
  - Mode off does neither.
  - The four Plus tab rows show next to colors and weaponswap, and the mode row cycles.
- The gamepad path was not exercised; the lab has no pad.
- mod-all PASS (20261026-174550).

## 2026-10-26: Code review fixes (69ba108..e1f1fc7)

A /code-review high over the commits since the last review (tavern levels 4 to 6, Way Gates,
roulette, Auto Aim, trinket NG+ scaling, the trinket map, the HoH1 trinkets and the Luck rule
of e1f1fc7). Ten findings, all fixed.

### Engine facts
- `CondTownBuilding` "my town building guild_hall ge N" compares the building's variation
  (`GetVariationOnBuilding`): -1 unbuilt, 0 to 7 for guild hall levels 1 to 8. `ge 8` can
  never hold; vanilla's highest condition is `ge 7`.
- `PlayerRecord.GiveMaterial` / `GetMaterial` go to `g_myTownRecord` (the town's gold) only
  while a `TownGameMode` is running. Out of town they use the record's own `materials`, the
  run's gold. Gold taken in town has to be paid back with `g_myTownRecord.GiveMaterial`, or a
  refund in a run lands in the run's gold.
- Script globals reset with every level, before any module's `Start`, so state that has to
  outlive a level change goes in a save bag (`HWP::SaveData`) or GlobalCache.

### Findings and fixes
1. Tavern level 6 needed `guild_hall ge 8`: never true. Now `ge 7`, the same top guild hall as
   level 5 (`mods/tavern/tweak/town/buildings/tavern.sval`; the README table gives the
   in-game guild hall levels).
2. Roulette chips on the table were lost when a run started. `Owe()` keeps the local
   player's stake in the town's save (`roulette.owed`) after every bet and clear;
   `RefundOwed()` pays it back to `g_myTownRecord` on the next level's Start (or the first
   frame with a town record) when no round holds the stake.
3. A client's Way Gate list went stale after a building upgrade (only the host's watch
   rebuilt it). The gate's menu now rebuilds the list when it opens.
4. Auto Aim wrote `m_gamepadRelTarget`, so the pad's aim itself locked onto the nearest enemy.
   Only the shown reticle moves now.
5. Auto skill fired without `SetSkill`, skipping vanilla's StartCharge. It now calls
   `helper.SetSkill(skill)` and then `HWP::Aim::FireTargeted`, which returns whether the skill
   activated; returning true matches vanilla's own activation frame.
6. `BlueprintBank.as` logged the picked blueprint before its null check (food and drink,
   enchantments, trinkets), and the quality loops did not skip null entries.
7. The trinket strings used `hwp.trinket.` beside `hwp.trinkets.`; all are `hwp.trinkets.` now
   (lang, svals, `HoH1.as`, `tools/hoh1/import_hoh1.py`).
8. A roulette payout could overflow `int`. It is computed in `double` and capped at
   2,000,000,000; `roulette.max_stake` is capped at 10,000,000.
9. The auto skill scan ran every frame; it runs at most every 150 ms now.
10. The custom stat lookup was copied in Luck, Keys, Trinkets and Firearms, each copying
    `m_customStats`. One core helper, `HWP::CustomStat(rec, id)` (`HWP/Core/CustomStats.as`),
    reads it in place.

### Tests
- mod-roulette PASS (20261026-181251) with a new `leave` section: 7000 on black, then
  `gl mission bandit_keep` before the result. The log shows "7000 back (left on the table at a
  level change)", the run's gold stays 0, and after `gl abort` the town's gold is back to the
  gold before the bet. Its first try (20261026-181101) found the refund landing in the run's
  gold (the GiveMaterial fact above).
- mod-all PASS (20261026-181551) after the town-gold refund.
- PASS before the leave check: mod-all (20261026-180630), mod-roulette (180646), mod-autoaim
  (180728), mod-tavern (180808), mod-waygates (180907), mod-trinkets (180934).
- Not covered: Auto Aim's gamepad path (the lab has no pad). plan-newa-a's settings-search
  failure predates this work.

## 2026-10-26: Skill 4-6 keys move to classes; doctor scene_art; valuables kept at 2x

- **Who needs Skill 4-6.** Counting the active spells after `m_skills[0]` in every class
  and spec the mods add: only the HoH1 thief's Assassin and Shadow (4), Trickster (5) and
  the gladiator's Retiarius (4) have more than three. Firearms has 2 base actives plus 1
  per spec (3). So `SkillKeys.as` and `SkillKeysHUD.as` moved from core to
  `mods/classes/scripts/HWP/Classes/`, with the `hwp.skillkeys.option` string.
- **Core keeps the helper.** Auto Aim still needs the swapped targeting helper, so core
  has `HWPTargetingHelper` (`HWP/Core/TargetHelper.as`, replacing `HWPSkillKeysHelper`),
  which does nothing itself. `HWP::TargetHelper::OnUpdate` callbacks run first in every
  frame of player control, `OnSkillInput` callbacks rewrite the `ButtonState` vanilla
  `GetSkillInput` returns (an engine value type; the funcdef takes and returns it by
  value), and then the aim hooks run. gamelab-hands' `SpellButton` gives a 4th to 6th
  spell its own key only while GlobalCache `hwp_skillkeys_on` is "1" (set by the classes
  module's Start). Passing: mod-classes (20261026-212624), plan-classesb-a (212733:
  slice and cloak on `hwp_skill4`), mod-autoaim (212922), mod-all (213022).
- **Doctor false positive.** `class_units_problems` rebuilt each unit's expected text
  without the keys module's `scene_art` scenes, so the five chests with area art always
  read as stale, and `doctor --fix` ended "NOT ready" right after `class_units.py` wrote
  them. Both now use `class_units.expected(cfg)`; doctor is green.
- **Valuables and NG+.** Vanilla already adds `Tweak::NGPMaterialGain` (0.2) per NG+ level
  to every material gain (`PlayerRecord.GetMaterialModifier`), valuables included; a vase
  at NG+2 under a 1 + NG+ multiplier paid 150 x 3 x 1.4 = 630. Since vanilla already
  scales it, the mod stays at a flat 2x (6a4836c reverted by 22fce28). mod-valuables can
  flake when another valuable lies within 200 px of the drop (20261026-213539 picked up
  250); its rerun passed (213621).
- **Hero titles are vanilla** (`tweak/town/hero_titles.sval`, Guild Hall > Titles). The
  class mods add one title file each; `legacy` only presents them (the crown buff and the
  full list).

## 2026-10-26: goldpet removed; goldworth and mmhmm split out of core

- **goldpet removed.** Vanilla pets already collect gold, valuables and materials
  (`petOptions`), so the mod, its four scenarios, the pets mod's external-pet API
  (`RegisterExternal`) and the hunters' cabin vendor steps went; 173 scenarios dropped it
  from their mods list (a minimal text edit: a json.dumps rewrite reformatted them).
  Passing: mod-all (20261026-214721), mod-pets (214802), mod-town-rebuild (214816).
- **goldworth.** core's `items/materials/gold.unit` override (15 coin and pile looks) is
  its own module; fix-gold-sprites passes with it (215240).
- **mmhmm.** MmHmm.as and its modifier left core. The non-crit moments have no vanilla
  hook, so they are polled from what the game already counts:
  - wells and secret rooms: the run stats `wells-used` (Well.as Use) and `secrets-found`
    (SecretFound.as, on every peer), read with `statsRun.GetStatCurr(HashString(id))`;
  - trinket sets: owned trinkets per `m_set` against `m_totItems`;
  - the last orb: a `pickedTempSkills` entry reaching the tree's `m_levelParams` length,
    skipped when the tree has one orb;
  - Ace chests: vanilla's `chest-unlocked-ace` and keys' `hwp-chest-unlocked-*` stats are
    not defined, so `Stats::Add` books nothing for them (the keys ones were a latent
    no-op). keys now counts the opener's Ace chests in GlobalCache `hwp_keys_aces_opened`;
  - revives: class swap `PlayerCorpse` -> `HWPMmHmmCorpse`, whose `NetRevive` runs on every
    peer with both records. The swap needs `tools/class_units.py` to write the unit into
    the mod (GameLab does not generate it).
  A moment goes to the host (`mmhmm.say`), which drops the same key within 1.5 s and
  broadcasts it. The first poll of a level only seeds the counts.
- **Lab findings.** A Firearms gun aims at the mouse cursor (`Combat.as AimAtCursor`), so a
  bench without `gl cursor` toward the dummy deals no damage. `gl near` fails while the
  player is dead (no spawned local player); the corpse check reads its log line instead.
  New gamelab-hands verb `statadd <stat> [n]` (`Stats::Add`). AngelScript rejects
  `int &inout` parameters. A chest opened by the pilot's walk-up can lose to another
  usable; `gl use <filter>` opens it in place.
- Passing: mod-mmhmm (20261026-222000: single orb quiet, last orb, well, ace, secret,
  trinket set, corpse swapped, self revive quiet, needs hat), mod-all (222221),
  mod-keys (222237). A real two-player revive is untested.

## 2026-10-26: the Forgemaster's eating heals 30% of max health a second

- The devouring buff (Call of Heresy's lunge) gave `Modifiers::AttribAdd` health-regen 50.
  No vanilla modifier adds regeneration as a share of max health, so the specs module has
  `HWPSpecsMaxHealthRegen` (Forgemaster.as, pct 0.3): `stats.HealthRegen += stats.Health *
  pct` at `ModifierOrdering::Post`, where `stats.Health` is the final maximum. Player.Update
  regenerates `HealthRegen x HealthGain / Health` of the bar a second, so it is 30% a second
  (90% over the 3 s eat) unless healing is reduced.
- plan-forgemaster-eat's new `lunge_heal` (`gl hurt 0.05` once the eating starts, the bar
  read over 1 s) measured 0.30 a second (20261026-223750, all flags). The check runs after
  the lunge's pose reads: placed before them it delayed `lunge_lift` until the brute had
  pushed the priest 3 px. The Penance section's last raise now gets 500 mana first (five
  Penances left 35, under the raise's 70: 222826). `pen_faces_up` once read the priest
  12 px beside the body (223301) and passed on the next run.

## 2026-10-26: orb warnings, pickup-first and bet tokens leave core

- **orbwarn** is a module of its own (`mods/orbwarn`, requires core): OrbWarn.as moved as it
  was, with its `hwp.orbwarn.closes` line. **PickupFirst.as** moved to droptrade, whose
  UpdateFrame calls it after its own poll; the log tag is `[HWP:droptrade] pickup first`.
- **Bet tokens** moved to the gambler (`Tokens.as`, the same per-character `bet_tokens`
  key, and the `hwp tokens` cheat). Core's market keeps a generic second currency:
  `HWP::Market::Currency` (Held, Add, Amount, Status), which a module registers with
  `SetCurrency`. A ware with a token price sells for gold when none is registered, so
  fishing without the gambler sells fish for gold and says so (`*_gold` lang lines).
  Modules compile into one script set, so the hook is how core reaches a module's code
  without requiring it.
- **Materials tab:** core's character.gui keeps two untitled sections, `hwp-materials-a`
  (8 cells) and `hwp-materials-b` (16). A cell must exist when the menu collects its
  interactables, so the cells are static and generic: `HWP::Materials::Register(section,
  order, id, material)` fills them in order, and each cell takes its entry's id at refresh
  (`Widget.SetID` sets the hash `GetWidgetById` matches). `Title(section, key)` names a
  section (the first module wins); a section with no shown cell stays hidden. The gambler
  and fishing title section a "Supplies", farming titles section b "Plants & Herbs" (its
  Eat and Roll actions were already farming's).
- Gear slots (`GearSlots.as`, the rod and can frames in core's gui) follow the same
  pattern and stay in core for now.
- mod-orbwarn's `gl skill` step expected level 1, but Firearms actives start at rank 1 since
  23d8f08 (`RANK1_SKILLS`, so the raise gives 2); it expects `raised: 1`. mod-droptrade-pickup
  walked off (200 ms) and back. That needs the step off to leave the trainer's use radius,
  and 27 px does not (230213: back within 8 px, only the rifle usable); the walk back once
  took 1 s of wall time for its 7 frames and overshot by 21 px (225001: no usables), and a
  `gl teleport` back starts no collision from 58 px out (230300). The trainer and the rifle
  now spawn 40 px ahead and the player walks onto them (300 ms), which starts both
  collisions: 230401 passes, the rifle on top at 4 px, the trainer second.
- plan-farming-a fails s2 (the walk onto the onion groove ends 40-100 px off, so the
  cabbage goes on plot 16), s8 (it waters that groove) and s7's puff count (5/5 read
  first, 1/5 last) on two runs (225133, 225726). The farming diff here only changes the
  Materials registration, and the Plants & Herbs check passes; the last earlier run was
  20261020, so they most likely came in between (unconfirmed: no run on the previous commit).
- mod-all now lists orbwarn. Passing: mod-orbwarn (225637), mod-droptrade-pickup (230401),
  mod-supplies-tokens (225023), plan-fishing-e (225039), mod-all with orbwarn (230506).

## 2026-10-26: one path, two mods

Measured to decide how packages share code (probe mods `gamelab-dup-a`, `gamelab-dup-b`;
scenarios `dup-path-ab`, `dup-path-ba`, `dup-path-a`). Both mods ship
`scripts/HWPDup/Shared.as` with a different `const string WHO`, an identical `Same.as`
class, and `res/language/english/hwp_dup.lang` with different text.

- **It loads, with one logged ERR per shared script path.** Two enabled mods with a file at
  the same path compile and load in either order: the game keeps one file per path, scripts
  and lang files alike, and an identical class in both is one class. The engine logs it,
  though: unpacked, `[ERR] Resource name hash conflict between 'scripts/HWPDup/Same.as' and
  'scripts/HWPDup/Same.as'!` once per shared `.as` (2 lines in 230644 and 230659, none for
  the lang file, none with dup-a alone); packed, `[ERR] Resource name hash conflict in package
  'mods/HWP-keys.bin' for file '<path>'` once per shared file of the later package, any kind
  (37 for HWP-qol + HWP-keys, the hwplib files). Nothing shows on screen and no script error
  follows.
- **The first mod added wins.** For unpacked mods that is the folder order of the boot's
  `Adding unpacked mod` lines (alphabetical), not the save's list order: a+b and b+a both
  logged `WHO=a lang=lang-a same=1` (230644, 230659). dup-a alone works (230714).
- So a library can be copied into every package at the same paths: with identical bytes it
  does not matter whose copy wins. Packed mods load the same way.
- **Packages measured** (built .bin files, `tools/generate/make_package_scenarios.py`): every package
  alone and the all-in-one pack pass (pkg-qol 233210; coop 233246, autoaim 233303, firearms
  233320, specs 233337, classes 233355, keys 233412, campaign 233429, modes 233446, dungeon
  233503, town 233520, pets 233540, all 233601): library booted, stamp check, the Luck cell
  shown only with `hwplib-luck`, the bag command only with keys, each package's own command.
  The pairs qol+keys, town+dungeon, all+qol and firearms+classes first failed only on the
  conflict ERRs above (233621, 233638, 233700, 233719); with `log_clean` allowing the packed
  conflict line, which the stamp check vouches for (one build ships one byte-identical copy
  of every shared path), all four pass (233832, 233850, 233912, 233931).
- So a player who enables two packages gets a few dozen of those ERR lines in the log per
  extra package. That is the price of packages that stand alone; the alternative, a required
  library mod, is the core mod this replaced.

## 2026-10-27: the Paladin of Generosity

Measured while building `Generosity.as` (scenarios `plan-generosity*`, bot
`gamelab/bots/plan_generosity.py`).

- **Finding a boss spirit:** the boss spirits (Arcane, Avarice, the Hunt, the Warrior,
  Benevolence) have sensor, aim-through bodies, and `g_scene.QueryCircle(pos, r, ~0,
  RaycastType::Any, true)` does not return them (plan-generosity-bosses 20261027-013518: four
  spirits read "no target" under the reticle). `g_scene.FetchActorsWithOtherTeam(team, pos,
  r)` does, so the Fury's pick merges both lists.
- **The gl `near` verb is capped.** The Spider Queen's spiderlings pushed her out of the
  list, so the bot hit a spiderling (one beam, a 30 s cooldown). The bot now passes the
  unit's name as the filter.
- **The vanilla stun does not stop every cast.** A `CompositeActorSkill` with neither
  `m_restrictions.m_isAttack` nor `m_isSpell` keeps casting under it (Arista, the Spider
  Queen, Dace Arden). The hold now cancels every casting skill whose type name has neither
  "Triggered" nor "Aura" in it (`Reflect::GetTypeName`), each frame.
- **A stunned unit with no body crashes its movement.** A boss spirit's dive runs a scene
  with no collision (`GetPhysicsBody()` is null), and the Serpent tunnels with none.
  `MeleeMovement::IdleUpdate`, which the stun's zero speed sends a unit to, then calls
  `m_unit.GetPhysicsBody().SetLinearVelocity` on a null body (MeleeMovement.as:162, a null
  pointer access: Benevolence in 015348, Arcane in 021003). `MeleeMovement::Update` (line 231)
  and `RangedMovement::Update` return early when `!m_enabled`, so the hold sets `m_movement.m_enabled
  = false` while the body is gone and back after (`MoveGuard`), and `CutCasting` skips a
  bodiless unit. A Fury on a unit that has no body when cast is refused, "out of reach"
  (a held tunnelling Serpent kept its skill in 021403). 021757 had no script exceptions.
- **A real press below the cost never warned.** `PlayerTargetingHelper.CheckQueued` asks
  `CanActivate(false)` while the input is buffered and `CanActivate(true)` only once
  `SkillInputBufferFrames` (3) runs out, which a press refused on every frame never reached
  (plan-generosity 20261027-015913: no refusal, no "cant" sound). The Fury now refuses on
  the press frame too (`m_targetHelper.GetSkillInput(this).Pressed`), once per 300 ms.
- **A TargetAOE skill aims at the real mouse.** Its reticle reads `input.MousePos`, not the
  emulated aim, so a bot's button press casts wherever the real mouse is. The tests aim the
  Fury through `hwp gen fury <dx> <dy>`, and the button test passes on a cast or a refusal.
- **The farming trait** reads the party's classes (`g_players[i].peer != 255` and
  `playerClass.m_id`), so it holds whichever player is the paladin; plan-generosity-farm
  20261027-015840 doubles the wild chance (35% to 70%) and grows a cabbage two stages in one
  run.
- **Runs:** plan-generosity 20261027-020522, plan-generosity-farm 20261027-015840 and
  plan-generosity-bosses 20261027-022232 (16 of 18 bosses held, the Serpent and the Shadow Face refused by design) pass. The boss spirits move off between the cast and its
  castpoint, so the bot finds the boss again before each retry (021757 reused a stale aim).

## 2026-10-27: Code review fixes (1c5335c..def346d)

`/code-review high` over the core removal, the packages, the vanilla-tuning removal, the
goldworth and Mm-hmm! split, the Forgemaster's eating and Generosity found ten problems.
Fixed:

- **The Dev Arena scenarios still listed `core`** (35 of them), so preflight refused every
  one ("mods/core has no info.xml"). They list `hwplib` now; `env.expand_mods` adds the rest of
  devarena's `requires`. That then showed a runner bug the core removal brought in: devarena
  requires `gamelab-probe` and `gamelab-hands`, which the fixture already enables, so the
  wanted list held them twice and "enabled mods are exactly the fixture's + the scenario's"
  failed (spike-class 20261027-024616). The runner now drops the fixture's own mods from the
  expanded list (spike-class 024802 passes). `tests/test_devarena_clone.py` still expected
  `requires == ["core"]` for a cloned spec; it expects `hwplib, hwplib-classui`.
- **`tools/devarena/export.py` baked vanilla paladin edits into Generosity's copies.**
  `make_specs_classes.py` copies Lay on Hands and Conviction with their vanilla ids, so an
  edit to `pal_lay_on_hands` found that file instead of being refused as vanilla, and the next
  regenerate would have dropped it. `skill_files` now skips those generated copies (a test
  covers it).
- **Holy Sacrifice paid out on any end of the target**, a despawn or a boss swapping its unit
  included. It now needs the target's `IsDead()` (CompositeActorBehavior reads `m_hp` and
  `m_dead`, so it answers on a destroyed unit's behavior too); otherwise the hold just ends
  ("the target is gone"). plan-generosity 024132 passes.
- **`build.py all qol` wrote all twelve packages**, and `build.py --no-all all` built nothing
  and exited 0. Only the packages named (every one when none is) and the pack are written
  now, and `--no-all all` is an error. pkg-pair-all-qol 025050 passes, writing only
  `HWP-qol.bin` and the pack.
- **A package's closure listed a library part before its base** when the base was reached
  only through the part. The walk now adds each module after what it requires.
- **`env.link` in check mode** called a previous `pkg-*` scenario's package copy a problem
  but let a previous scenario's mod junction pass; it tolerates both now, and hashes each
  package once a side instead of up to four times.
- **The specs texts said seven specs** (`packages.json`, `mods/specs/info.xml`, which also
  still used the old Stormbringer and Invocation names); they say eight and name Generosity.
- `make_package_scenarios.requires_closure` is `env.expand_mods` now, and `run.mod_id` is
  `env.package_file(p).stem`.

Not changed: a `pkg-*` preflight still rebuilds the packages each run. Skipping it when
`dist/` looks current would need every input of a build tracked, and a stale package in a
test is worse than a rebuild. export-boot was not rerun: its wrapper needs a tuner-dock run's
log and none is kept in `gamelab/results/`.

## 2026-10-27: Script errors and game updates

The question: can a game update that breaks a script crash the game for players, and can
the scripts protect themselves? Measured on Build 176 with four probe mods (each a GameLab
mod, never deployed to play).

**A compile error stops everything** (`compile-err` 20261027-025559, `gamelab-compile-err`
calls a function that does not exist). The mod scripts and the base scripts compile as one
module, so nothing runs:

- The log has `ERR : <file>`, then `SE : No matching symbol`, then `[ERR] Please correct the
  errors in the script and try again.`
- The engine compiles twice, then sits on the main menu with an empty grey box.
- The window ignores WM_CLOSE; the harness kills it after 30 s.

The runner now treats a scenario with `"compile_error": true` as measuring this: it takes a
shot, records the errors and passes.

**`try`/`catch` works, and a caught exception is silent** (`throw` 20261027-030133,
`gamelab-throw`). `getExceptionInfo()` is not registered ("No matching symbol", 030042), so a
script cannot read what it caught. The engine logs an uncaught exception once with its stack
trace, then `Last script exception repeated N times` up to 10, then nothing. The module
exception that followed the hook's was never logged.

**Hooks are isolated; modules are not.** A screen shake entry, which
`AGameplayGameMode::UpdateFrame` ages after its module loop (lines 335-340), was read 120
frames after it was added in each phase:

| phase | ms aged in 120 frames |
|---|---|
| quiet | 4059 |
| a `[Hook] GameModeUpdate` throwing every frame | 3960 |
| a module's `UpdateFrame` throwing every frame | 0 |

A throwing hook loses only its own call. A throwing module aborts the rest of
`AGameplayGameMode::UpdateFrame` (line 333 onward) on every frame: the later modules, screen
shake, `g_scene.Ping`, spectating and `HWR2GameMode`'s death check that opens the DeadMenu.
Vanilla wraps only module `Save` in a try (line 706).

**A throwing module constructor is contained** (`throw-ctor` 20261027-031426,
`gamelab-throwctor`). `InstantiateClass` logs `Script exception: Null pointer access` with no
stack, returns null, and `MakeModules` goes on with the next type: 21 modules were made, and
hwplib's core ran. Only the module that threw is missing.

`Modules::MakeModules` instantiates only direct subclasses of `Modules::Module`
(`GetBaseType() !is modType`), so the guard cannot live in a shared base class. Instead each
entry point is wrapped where it is declared.

**`HWP::Guard`** (`mods/hwplib/scripts/HWP/Core/Guard.as`, applied to all 45 entry points by
`tools/guard_modules.py`). `guard` 20261027-031629, with `gamelab-guard`'s body throwing every
frame from frame 300:

- The first failure is logged as `[HWP:guard] <Class>.<Entry> threw a script exception`.
- The next call runs unguarded once, so the engine logs the stack trace, which names
  `GuardedUpdateFrame` line 44.
- 29 more failures in a row turn the entry point off (`turned off until the next level after
  30 script exception(s), 30 in a row`), and the chat gets `hwp.guard.tripped`.
- The body stopped at frame 330.
- The shake aged 3993 ms both while the body failed and after the trip.
- `hwp guard` listed `GameLabGuardModule.UpdateFrame: 30 error(s), turned off 1 time(s)`.

The setting `guard.off` runs every body unguarded, for debugging.

**`Network::GetBuildVersion()` returns 176** on Build 176, the number in the log's
`Build 176:` line. hwplib logs it at boot beside `HWP::TESTED_BUILD`, and the first town tick
on another build sends `hwp.guard.new_build` once per build (the setting `guard.told_build`).
The guard scenario stands in a different tested build with the setting
`guard.tested_build 175` and `hwp guard build`; the second check stays quiet.
`tests/test_guard.py` keeps `TESTED_BUILD` equal to `gamelab/build_id.json`.

There is no script preprocessor to fall back on: no `#if` anywhere in the base scripts. A
compile error therefore cannot be guarded in script. `docs/GAME_UPDATES.md` is the checklist
that catches one before players do, and the 33 wholesale overrides are the most exposed part.

## 2026-10-27: Packages on their own, HoH1 stand-ins, mixed builds

**Every feature scenario against the built packages.** `tools/generate/make_package_scenarios.py`
writes `gamelab/scenarios/pkgfeat/pf-<scenario>.json` for each feature scenario. The copy
loads the packages that ship the scenario's mods (at most three) in place of the source
folders, and keeps only the gamelab probe mods. Looks, benchmarks, probes and the
`needs_hoh1` scenarios are skipped.

The first suite (`suite-20261027-032903-pkgfeat`) passed 134 of 167. Each failure was rerun
as a package, and the never-run ones also from source (`suite-20261027-073231-_triage`,
`suite-20261027-081834-_triage`). None failed only as a package:

| class | scenarios |
|---|---|
| passed on a rerun | abyss-tiers, droptrade-pickup, valuables, waygates, qa-module-pets-standalone, qa-classes-gladiator-actives, qa-specs-wizard-charge-orbs, qa-content-weapons-native-standalone (its first failure was `native_frame_continuity: false`, an observer gap) |
| HoH1 content a release never has | fix-campaign-battlements, -portal-version, -traps, mod-trinkets, qa-module-campaign-portal-standalone (now `needs_hoh1`) |
| a test fault, fixed | plan-forgemaster-units: `errors_since` counted the vanilla `[WRN] SValue param error: missing string 'description' (file: tweak/pets.sval)` because "error" was in its first 40 characters. mod-mercenary: `cht_damage 999999` sometimes does not kill (blocked or during invulnerability), and after it does, the next one fails with "no local player"; one `ply_kill` instead (083709). plan-runs-arch: the loadout list scrolls, so 3 of the 7 red challenge rows are listed, not 7 (083623). |
| fails from source the same way, open | fix-specs-arcane (blink 92 of 112 px, "nudged"), mod-options-tab (the inbox transport's `!gl c17 ...` text lands in the focused search field), mod-puzzle-rooms-outdoor (no constellation found), plan-forgemaster and -bosses (failing since 20261022), and 12 qa-* scenarios from d9d96f8 with no run on this machine before: gladiator/thief/witchhunter integration (the bot dies on floor 0), vanish, chatlinks-native (`chat_empty_off_fixture`), laststats-native, summons (`no_summons_in_town`), specs arcane-ranks, branding-orbs, deadeye-ward, static and static-overlap (the static controls want 0 spell crit, and a level-20 wizard has 3%) |

**The pets package carried HoH1 files.** `HWP-pets.bin` and the all-in-one pack held the 216
pet units, sprites and the `pets_hoh1.sval` that `tools/hoh1/import_hoh1.py` had cut from this
machine's HoH1 install. They are gitignored but were not in the module's `local` list. The
list now names them. `tests/test_release_files.py` asks `git check-ignore` about every file a
release package carries and fails on any ignored one, except the generated blocks in the
HoH2-base `.gitignore`s. Nothing had been uploaded.

**HoH1 stand-ins** (`HWP::HoH1`, hwplib `HoH1.as`). Four modules report once they have looked:
- campaign: the HoH1 mission def;
- classes: the string `hwp.classes.hoh1art`, which `import_hoh1.py classes` now writes beside
  the art it cuts;
- pets: the HoH1 pets it imported;
- trinkets: the art ids string.

The core module waits for the town's 60th gameplay tick, after every self-check. Without HoH1
(`hoh1-standins` 20261027-082947, packages campaign, classes, dungeon and pets) it logged
`[HWP:hoh1] on stand-ins: campaign,classes,pets,trinkets` and sent one chat line naming what
each keeps instead. The setting `hoh1.told` holds the reported set, so the line comes again
only when the set changes. With this machine's import (`hoh1-installed` 082930) nothing was
said, and `hwp hoh1` named each installed feature.

**Mixed builds.** The check module `build.py` generates now also calls
`HWP::Packages::Mismatch("HWP-<id>")`, and the player gets one chat line in town
(`pkg-mismatch` 083609: the probe `gamelab-stampfake` carries a check made with stamp
`000000000000` beside `HWP-qol`). An older package whose library copy wins makes a newer
package's calls to newer library code fail to compile, so `Mismatch` and `LIB_STAMP` are
frozen (`docs/modules.md`, Packages). The all-in-one pack with all twelve packages beside it
(`pkg-all-every` 083528): 12 stamp checks passed, no mismatch, a clean log.

**Small finds.**
- The Witch Hunter's Pyre (`pyre.sval`) is a `Skills::SpawnUnit : ActiveSkill`, which reads
  `blocking` as a bool (ActiveSkill.as 73). Its `ivec2` was ignored with a warning on every
  load; it is now `false`, the value it had.
- In `pf-qa-classes-witchhunter-integration` (both runs, pass 2) a vanilla
  `players/ranger/units/wolf.unit` threw `Null pointer access` in
  `PlayerOwnedActor::GetMaxHp` ten times as the town loaded: a Hound wolf with no owner yet.
  Not seen from source; open.
- `HWP::Guard` records are per level (script globals reset), so `hwp guard` now says
  "on this level".

## 2026-10-27, the Paladin of Generosity's icons are final

Four picker rounds (`tools/art/icon_art/sp_pal.py`, `sp_pal3.py`, `sp_pal4.py`; the outputs in
`tools/art/icon_art/out/` are gitignored). The final art is in `art/specs/override/`: the round-4 picks
for `pal_class` (C), `hud_pelors_blessing` (C), `pal_pelors_fury` (B), `pal_pelors_blessing` (B),
`pal_pf_blinding_sun` (C), `pal_pb_display_of_generosity` (B) and `pal_pb_descendent_of_pentival`
(B), and `pal_pf_holy_sacrifice` from round 2 (C). `tools/generate/make_specs_icons.py` packs 72 painted
icons into `mods/specs/players/hwp/specs/icons.png`; the two left as placeholders are
`wiz_class` and `sor_class`, which the user chose to keep.

`look-generosity-icons` (20261027-101621, pass) shows them in game: a level-20 Paladin of
Generosity with Fury, Blessing, Lay on Hands and the four orbs, 10 Blessing stacks on the buff
bar, and the skills page. It is a look scenario, not evidence of play.

The planner's icon sheet (`planner/web/icons.png`, `icons.json`, written by
`tools/art/icon_art/planner_icons.py`) was stale. Regenerating it adds the `hwp_pal_*` and `hwp_pri_*`
skills, the paladin 4th-spec icons, the three paladin orbs and `hwp_fs_snipe_recoil`.

Things learned while painting:
- `shade` multiplies, so a small factor turns a light strand black (Blessing B's beard at
  k=0.18). Use a factor near 0.8 for a gentle darkening.
- At 24 px a white sun core washes out the face's eyes, and the mouth is left as a lone dark
  speck. Give the face a warm orange, not white.
- A palm-out hand with dark finger gaps reads as a face when it is small. Outline it, lighten
  the gaps, and make it the largest thing in the icon.

## 2026-10-27, code review fixes (fe617b8..3a6e9f9)

A review of the Guard, package, HoH1-notice, pkgfeat and icon commits found ten problems. All
are fixed:

1. **`TESTED_BUILD` moved from `Log.as` to `Guard.as`** (`HWP::Guards::TESTED_BUILD`). `Log.as`
   ships in every package. Suppose an older package's copy of `Log.as` wins, and that copy has
   no `TESTED_BUILD`. `Guard.as`, new in this build, would then fail to compile, and every mod
   would stop. `tests/test_guard.py` now reads the value from `Guard.as`.
2. **`compile_error` is scoped to the measured boot.** Only `enter_fixture`'s boot treats a
   failed compile as the expected result. A fixture pass that fails to compile is a plain
   failure. A `compile_error` scenario whose scripts compiled now fails instead of passing on
   its empty step list (`compile-err` 20261027-103302, pass).
3. **The guard's unguarded trace run happens once per game process, not once per level.** The
   list of entry points already traced is in GlobalCache `hwp.guard.traced`, which outlives the
   level. Two reasons for the change:
   - An unguarded throw aborts the rest of that frame.
   - The engine stops logging a repeated exception after about 10.

   A throw in the trace run used to go uncounted. It is now counted on the next call. A
   one-shot entry point (`Failed(true)`) gets no trace run. In `guard` (20261027-103129, pass):
   - the engine's trace names `GuardedUpdateFrame`;
   - the body stops after 299 good runs and 30 that threw (`ticks body 329`; it was 330 when
     the trace run went uncounted);
   - on the next level (`gl mission dark_citadel 0`) the entry point is turned off again with
     no second trace run.
4. **`errors_since` catches HWP's own SValue errors again.** The forgemaster and generosity
   plans' `errors_since` now also counts `SValue param error` lines for `hwp/` files. These are
   `[WRN]` lines with a lowercase path, the same kind as the old `pyre.sval` `blocking` bug.
5. **`arch_challenge_discount` is tighter.** It still sees only the rows in view, because the
   list scrolls. It now needs 3 to 7 red rows, and each must parse as one of the challenges'
   own discounts (`ARCH_DISCOUNTS`, from `Challenges.as`). `plan-runs-arch` 20261027-103410:
   3 rows, all real.
6. **`hoh1.told` is cleared when nothing is on stand-ins.** The same set going back to
   stand-ins later is told again (`hoh1-standins` 20261027-103355, pass).
7. **Guard records match on both mod and label**, so two mods' classes with the same name
   no longer share one record.
8. **`HoH1::Missing` uses `sortAsc()`**, not a hand-written insertion sort.
9. **`make_package_scenarios.py --check` no longer creates `gamelab/scenarios/pkgfeat/`.**
10. **`needs_hoh1` is enforced.** `gamelab run` exits 7 (SKIPPED) before taking the lock when a
    scenario's mods read a HoH1 import this machine lacks. The import names match the mods,
    and a scenario whose mods have none needs every import. A suite skips those scenarios
    (`tests/test_needs_hoh1.py`).

Also seen: every run prints `summary failed: ModuleNotFoundError: No module named
'run_summary'`. The launcher imports `tools/run_summary.py`, which exists only on the
`dev-arena` branch. This is harmless (the summary never gates a run), but it is still open.

## 2026-10-27, the settings page: every module's switch and settings on the Plus tab

The player menu's Plus tab (hwplib `Options.as`) is now built from a config registry,
`HWP::Config` (`mods/hwplib/scripts/HWP/Core/Config.as`).

- **The source of the list.** Each module.json has a `config` block: the module's on/off
  `toggle` key, its settings (bool, int or float; a list of values with labels, or a
  min/max/step range; a suffix), and `{"option": "<id>"}` entries for registered Options
  (key binds, presets). `tools/generate/make_config.py` checks every block against the code. The
  type and default must match the `HWP::Settings::Get*` call that reads the key. A toggle
  must default to on. A module with no toggle must say why in `always_on`. An option must
  be `Register`ed. The script writes `mods/hwplib/tweak/hwp/config.sval`, the lang files
  and `docs/generated/settings.md` (`--check` fails when they are stale;
  `tests/test_make_config.py`). The schema is in `docs/modules.md`, Settings.
- **At run time.** `HWP::Config::Init` (the core module's ctor) reads the sval. It keeps a
  module only when its lang is present (`.hwp.cfg.<mod>`, which ships with the module), so
  the page lists the installed packages only. A module that two loaded packages both list
  appears once. Host-scope keys are made host-synced through `HWP::Settings::Sync`. Log:
  `[HWP:config] 12 package(s), 39 module(s) loaded` with every mod (mod-all
  20261027-141028).
- **The page.** At the top are the keys and accessibility options (packages.json
  `settings_top`: swap, skill 4-6, drop, projectile colours, auto aim), plus any
  registered option no config lists. Below them is one row per package. A package row
  opens and closes its modules; packages start closed. Each module row is an On/Off
  switch. Its settings follow, and a click moves each one to its next value. The search
  field matches each word against a row's title (fuzzy: a substring, else the letters in
  order, ranked), its value (substring) and its description (words of 3+ letters). It
  shows the matching rows under their module and package headers. Esc clears it. The
  hint line shows the selected row's description, plus "the host decides" or "next
  level" where that applies. Row ids for GameLab: `hwp-pkg-<package>`,
  `hwp-mod-<module>`, `hwp-cfg-<key>`, `hwp-opt-<option>` (a second row for the same
  option gets `-2`). The funcs are `hwp-pkg`, `hwp-open`, `hwp-close`, `hwp-mod`,
  `hwp-cfg` and `hwp-opt`.
- **AngelScript: `dictionary::get(key, bool &out)` is not "false when missing".** An
  `&out` argument is a temporary that is copied back after the call even when the key is
  missing. `Open()` therefore read packages as open that nobody had opened: the first
  click logged "package dungeon closed" (mod-settings-page 20261027-134819). The open
  packages are now an `array<string>`.
- **Every module got a switch.** The off behaviour of each is in its README. The ones the
  game cannot fully undo:
  - goldworth is data only (always on);
  - turning `classes.enabled` off has no visible effect while the HoH1 classes are parked;
  - the skill 4-6 keys stay bound;
  - campaign's `Citadel::Fix` stays;
  - a crack already on the floor stays, and `hwp abyss here` still opens one;
  - the HoH1 blueprints are not switched;
  - the farmer's unit override stays;
  - the tavern levels stay;
  - a Firearms Specialist already made still plays;
  - deathrecap still records your share of a boss fight, so the party's recap stays whole.

  Turning a module off takes it out of play, not out of the save: its data is kept, and
  turning it on again restores it (valuables back to 3x after off and on;
  fishing's 6 coast spots go and come back, mod-settings-page).
- **New in the modules for this:**
  - weaponswap `ShowSlots`;
  - a `playercolors` option in colors;
  - a `dropkey` KeyOption in droptrade;
  - a `TavernModule`;
  - keys prices and the objectives keys are now literal reads, so the check can see them;
  - `HWP::ShowClass` (hwplib-classui), so firearms and classes no longer edit the
    hidden-class list themselves.

### GameLab: the command text no longer lands in a search field

The inbox transport sends each line as text events (`!gl <id> <verb> ...~`). A
`TextInputWidget` that is typing reads the same events, so a focused search field got the
command text (`fish!gl c26 menu hwp_options - `). This is why plan-newa-a's
settings-search checks had failed since 20261018 (noted above, "Not fixed here").

The fix is in `mods/gamelab-probe/scripts/GameLab/Inbox.as`:

- The probe keeps each line's characters as received. When the line ends, it cuts them
  out of the typing textinput, before the line's verb runs. The widget reads the frame's
  text before the probe does, so a `menu ... search` query used to see its own text.
- A cut that fails is retried on the next frame.
- After a cut, the field's `func-edit` is sent, so a search refilters.
- The match runs from a `!` and skips the field's forbidden characters (`%` in
  `%21click`). It must cover the whole line, or reach the end of the field when
  `textlimit` stopped the line there.
- A run that only begins alike is a different line. A resent line's copy once cut the
  `!gl c1` of the next line and left `5 menu hwp_options - ` (plan-newa-a
  20261027-140538).
- A player menu tab's widgets are not under the menu's own widget, so the probe also walks
  `m_tabSystem.m_tabs`.
- The heartbeat now carries `inScrubbed`. A field left holding a `!` after a line's last
  try logs `{"ev":"inbox_scrub_miss"}`.

Results:

| Scenario | Run | Result |
|---|---|---|
| mod-settings-page | 20261027-135931 | pass, `inScrubbed` 220 |
| mod-options-tab | 20261027-140038 | pass |
| plan-newa-a | 20261027-140900 | pass (failing since 20261018) |
| mod-autoaim | 20261027-140759 | pass |
| mod-all (every module, all switches compiled) | 20261027-141028 | pass |
| `mod-<id>` smoke for each of the 35 modules touched, plus mod-settings-page | 20261027-141133 to 142500 | 36/36 pass |

mod-autoaim's bot had read only `autoaim: mode` lines. The reply now starts
`autoaim: on, mode ...`, so the bot matches `] autoaim: ` with `, mode `.

The "(DoLayout -> DoLayout) WARNING: Potential infinite layout loop detected!" ERR comes
before any HWP tab is built. It is in every run since at least 20261027-083709, so this
change did not cause it.

## 2026-10-27, every settings row clicked, every module off and on, the Workshop kit

### mod-settings-sweep: every row of the settings page

`gamelab/bots/settings_sweep.py` reads the rows from the same sources the page does
(`packages.json` and each `module.json` config block). With every module loaded on
town-paladin, it:

- turns all 38 module switches off by their rows, then on again;
- walks each of the 62 settings: a list through all its values, a range one step (then
  `hwp set` back to the default), an on/off setting both ways;
- cycles each of the 11 options back to its first value, and rebinds each key bind to K
  and back;
- checks `hwp settings` after the first round (every switch false, every setting moved) and
  after the restore (every one at its default).

Run 20261027-151446: pass, no script errors from HWP files.

### mod-settings-off: each module's switch, checked in game

`gamelab/bots/settings_offtests.py` turns each module off and on with `hwp set <key>`.
That is the same settings write and `OnSettingChanged` event as the page's row. It checks
something the module itself does, not the stored value:

| Kind | Modules | Off | On |
|---|---|---|---|
| Town units (`gl near`) | campaign, farming, fishing, gambler, laststats, roulette, wavemode, waygates, mapicons | count 0, with the module's off log | the count from before, with its re-place log |
| Status line | abyss, architect, autoaim, chatlinks, groupcombo, keys, maps, mercenary, mmhmm, pets, specs, strongbox, summons, valuables, weapons, weaponswap | the off text | the on text, or no off text |
| Effect | colors, bufftips, legacy, stash, firearms, droptrade, trinkets, tavern | see below | see below |
| Run (two Bandit Keep floors, chances at 100) | abyss, strongbox, keys, objectives, puzzles, deathrecap | no crack, strongbox or key chest art; objectives' and puzzles' "is off" lines; no recap line on the death | each placed; the recap line |
| Orb picker (a Firearms character) | orbwarn | no warning lines | the warning lines |
| Parked | classes | stored value only | stored value only |

The effect checks:

- **colors:** a trap arrow under the contrast preset is untinted (1, 1, 1) when off and
  enemy red (1, 0.35, 0.35) when on.
- **bufftips:** a hovered shrine buff shows no tip when off and a tip when on.
- **legacy:** the Title Bonuses buff goes and comes back.
- **stash:** the sort button hides and shows while the stash is open.
- **firearms:** create-character hides the class when off.
- **droptrade:** with a Skill Trainer and a rifle at the feet, the trainer is the top usable
  when off and the item when on.
- **trinkets:** the HoH1 trinkets leave the drops and come back.
- **tavern:** a level 4 tavern has 3 drink slots when off and 4 when on.

Changes made for it:

- **bufftips** logs `[HWP:bufftips] tip: <name>` once per hovered buff, not once per
  countdown second. Until now a tip could only be checked against a screenshot.
- **campaign:** turning it off leaves the Forsaken Tower portal standing until the town is
  rebuilt (`gl townrefresh`), as its README says. The other town-unit modules remove their
  units at once.
- **classes:** the switch has nothing to show while `PARKED` is true
  (`ClassesModule.as`). The page still shows it, because it is the switch for when the
  classes come back.

Two failures in the first run (20261027-153743) were in the bot, not the mods:

- `hasbuff` replies `on`, not `has`.
- The `widget` reply keeps its fields under `widget`.

The reply data already showed both modules working.

| Scenario | Run | Result |
|---|---|---|
| mod-settings-sweep | 20261027-151446 | pass |
| mod-settings-off | 20261027-154318 | pass, 236 s, every switch back on at the end |

### The Workshop kit

The upload itself is only possible through the game's `PACKAGER.exe`
(Steam Workshop manager > Upload new: file, preview image under 1 MB, title, description,
visibility). It also updates existing items. It needs the Steam login and has no command
line. Sources: wiki.hammerwatch2.com/Modding and the Steam discussion
https://steamcommunity.com/app/619820/discussions/0/604146344638072533.

`tools/workshop.py` builds the packages and writes `dist/workshop/<item>/`:

- the `.bin`;
- a 640x360 `preview.png`;
- `title.txt`;
- `description.txt`, in BBCode from packages.json, the README module rows and the
  `HWP::HoH1::Report` stand-in strings;
- `changenote.txt`.

It also writes `UPLOAD.txt` (NEW, UPDATE or HOLD per item, from `workshop.json`). The steps
are in `docs/WORKSHOP.md`.

- The All pack is `HammerwatchPlus-All` ("HammerwatchPlus: All").
- `HWP-classes` is held: the HoH1 classes are parked, so it would only add the Skill 4-6 keys.
- `--check` runs in the test suite (`tests/test_workshop.py`).

## 2026-10-27, published to the Steam Workshop

`tools/workshop_publish.py` publishes the kit as the Steam user who is logged in to the
running client, with no password.

**How it reaches Steam.** It loads the game's own `steam_api64.dll` with `SteamAppId=619820`
in the environment, so it writes no `steam_appid.txt` into the install. It then makes the
calls `PACKAGER.exe` makes. Its strings name `STEAMUGC_INTERFACE_VERSION015` and the
`CreateItemResult_t` and `SubmitItemUpdateResult_t` call results. The DLL exports
`SteamAPI_SteamUGC_v015` and the flat `SteamAPI_ISteamUGC_*` functions. The script waits on
call results with `ISteamUtils::IsAPICallCompleted` and `GetAPICallResult`. It sizes the
result structs at pack 8: 24 and 16 bytes.

**What an item holds.** A subscribed item's folder holds only its `.bin`: `drop_me.bin` in
`content/619820/3620435418`. The upload's content folder is the same, staged in
`dist/workshop-content/<item>/`.

**Tags.** The game's Workshop tags, from the browse page's facets, are: Addon, Gameplay,
Player Class, Other, Language, Equipment, Mission, Graphics, Item Pack, Total Conversion.
Each item's tags are in `workshop.json`.

**The page texts.** README rows are written for this repo, so `workshop.py` drops the
sentences that name repo paths or developer steps:

- `tools/hoh1/import_hoh1.py`;
- `mods/firearms/README.md`;
- "the user's picks (art/specs/)";
- the gitignored risen generator.

It also drops the Forsaken Tower's repeated title. A test keeps such text out.

**No base-game art in HWP-specs.** `make_forgemaster_risen.py` had made the Devil Forgemaster's
elite ring and dead core by recolouring `actors/shared/elite_marker.png` and the wisp's
`wisp_base.png`. Both were packed into HWP-specs and the All pack. Both are now drawn by the
script itself, in the same sheet layout (four 32 px frames, at the base sheet's ring radii):

- the ring is an alpha mask in one exact `RING_COLOR`, which a box resample of RGBA had
  shifted to 83;
- the core is a grey orb.

fix-specs-risen-look passes (20261027-172540).

**Checks before publishing.** These pass on the built packages:

- pkg-all (20261027-172708);
- pkg-all-every (172730);
- pkg-specs (172750);
- pkg-qol (172808).

**Published.** All items are public, from 34d91f0. Steam's public
`GetPublishedFileDetails` reports each one at its `.bin`'s exact size, with its tags, not banned:

| Item | Id |
|---|---|
| HammerwatchPlus: All | 3828529950 |
| Quality of Life | 3828529629 |
| Co-op Play | 3828529663 |
| Auto Aim | 3828529696 |
| Firearms Specialist | 3828529723 |
| Fourth Specializations | 3828529765 |
| Keys and Ace Chests | 3828529805 |
| The Forsaken Tower | 3828529832 |
| Challenge Modes | 3828529852 |
| Dungeon Loot and Encounters | 3828529889 |
| Town Life | 3828529916 |
| Pets | 3828529416 |

Steam did not ask for the Workshop legal agreement.

**Held back: HWP-classes.** Its page would list the Thief, Gladiator and Witch Hunter, which
are parked.

**To update.** Run `tools/workshop.py`, then `tools/workshop_publish.py`. With the ids in
`workshop.json`, every item is updated in place.

## 2026-10-28: Workshop subscriptions in the lab game (two mods of one id)

The game loads every Workshop item the Steam account subscribes to. It asks the Steam client
(`STEAMUGC_INTERFACE_VERSION015`) and logs `Workshop: Subscribed items: N`, then
`Workshop: Item: <hex> - <steamapps>/workshop/content/619820/<item>` per item. There is no
cvar or switch to skip them, and GameLab's lab copy runs the same `steam_api64.dll`, so it
loads them too. Each mod found shows as `Resource mod: <file>: <name> (<id>)`. A packed mod's
id is its file stem, and the enabled set in the save is by `HashString(id)`. A subscription
whose file has the same name as a local mod is therefore the same mod twice: enabling the id
enables both.

With both enabled, the resource index keeps the **first** copy of each path and logs
`Resource name hash conflict in package 'mods/<file>' for file '<path>'` for the second. The
Workshop's copy came first (the conflicts named the local `mods/` file). Only enabled mods
load: with the subscription present but its id not enabled (`pkg-pets`), nothing conflicts.

Found when `pkg-all-every` failed (20261028-232218) with `Courier.as: Identifier 'KeyedAction'
is not a data type in namespace 'HWP::ItemActions'`. Every local bin held the same
`ItemActions.as`, and every package enabled on its own passed. `pkg-all` alone failed the same
way. Its log listed two `Resource mod: HammerwatchPlus-All.bin` and 1203 conflicts (the last
passing `pkg-all` had none). The second copy was Workshop item 3828529950, subscribed at 21:24,
library stamp 19c76653f770. That stamp check couldn't say so: it runs in a module, and nothing
runs when the scripts don't compile.

GameLab now handles it:
- `env.workshop_ids()` reads the Workshop folder next to the install.
- A built package with such an id goes into the lab mods dir as `<id>-gamelab.bin`
  (`env.lab_package_name`). That changes only its id, so only the build under test is
  enabled. The run records `workshop_shadowed`.
- An unpacked mod under test can't be renamed (its id is its folder), so `env.link` reports
  it instead.
- `logparse.duplicate_mods` names a mod found twice in a boot error, and every boot asserts
  that no enabled mod was (`every enabled mod found once`).
- `tools/run.py` warns (`run: workshop:`) when a deployed package has a subscription's id.


**Cards.** `tools/workshop_art.py` draws each item's picture at 480x270, then scales it 3x
nearest neighbour to 1440x810, about 20-65 KB as PNG. The cards use:

- the game's gold knotwork panel frame (`gui/panelstyles.png`, crop 72,40 47x47, 8 px border,
  nine-sliced);
- the octagon icon frame (`gui/gui.png` 411,97 32x32);
- the game's pixel fonts at size 16, no smoothing, 1 px outline, as their `.fnt` files say;
- a UnifrakturMaguntia wordmark (OFL).

`gui/icons.png` is not a grid, so its symbols use pixel boxes. The chest bodies are
`items/misc/base.png` x=100, 16x18, at y 0, 18, 36 and 54 for bronze, silver, gold and
platinum.

**Gallery pictures.** The additional pictures go through ISteamUGC v015:

- `AddItemPreviewFile(handle, path, 0)` adds one (0 is the image type).
- `RemoveItemPreview(handle, index)` removes one.
- The count comes from a details query: `CreateQueryUGCDetailsRequest`,
  `SetReturnAdditionalPreviews`, then `SendQueryUGCRequest`. Its callback is 3401,
  `SteamUGCQueryCompleted_t` {u64 handle, int result, u32 returned, u32 total, bool cached,
  char cursor[256]}, pack 8. `GetAPICallResult` accepts that size.
- Then `GetQueryUGCNumAdditionalPreviews(q, 0)`.

The All page now shows 11 gallery thumbnails.

**A hidden item.** The Forsaken Tower (3828529832) refuses every update with EResult 15
(AccessDenied). Changing only the description, or only the preview, gets the same answer. Its
public page says "hidden or you do not have permission to view it", while the Web API's
`GetPublishedFileDetails` still reports visibility 0 and banned 0. The other eleven updated in
the same run. So Steam has hidden that item, and an owner who is logged in sees the reason on
its page. Until it is cleared, the All page's link to it goes to an error page.

**Asking Steam about the hidden item.** The Steam client was queried as the owner
(`CreateQueryUGCDetailsRequest`, then `GetQueryUGCResult` into `SteamUGCDetails_t`, not
cached). It reports The Forsaken Tower the same as Challenge Modes, which does update: result
1, visibility 0 (public), banned false, accepted false, same owner. So the only signs of the
hold are the refused updates and the public page's error. No Workshop API gives the reason.

**Pets card.** The card now shows every pet the Pet Shop sells. Each one comes from
`tweak/pets.sval`: its `icon` entry (`gui/pet_icons.png` plus an x y w h box), skipping the
`none` entry, which has no unit. That is seven pets; the candle and the wisp are behind
`dlc has holy`. Pets and the All pack were republished from bb33faa. Their libraries match the
other items' builds, since nothing under `mods/` changed.


## 2026-10-28: Workshop pages v3, the cards' real art, the Forsaken Tower removed

**Multicolour unit sprites.** The town's exit guard (`actors/npcs/town/npc_misc_guard_exit.unit`)
draws `players/shared/units/mercenary_pikeman.tif` with a `Colorize` block. The TIFF is
512x64, uncompressed, 8 bits, interleaved, with 10 samples per pixel (ExtraSamples has 7
entries; ImageDescription is `TinyTIFFWriter_version=1.1`). PIL can't open it. Samples 0-3 are
RGBA, and samples 4-9 are one mask per colour channel, 0 or 255. In a masked pixel R=G=B is
the shade. It is coloured from the channel's dark colour at 0, through mid at 128, to bright at
255. Pixels with no mask keep their own colour (the pike's red wood, the blade's blue-grey).
`tools/workshop_art.py` `multicolor()` does this with the unit's six Colorize colours: skin,
helmet, shoulder, overshirt, undershirt, boots. The result looks the same as the guard in
town. Frames are 48x48; the one at x 96 faces the camera.

**The map drop's art.** `Item::MissionMap` (scripts/Items/MissionMap.as) has a commented-out
icon (`items/icons_special.png` 72,0) and draws `items/quest/quests.unit:seachart`, which is
`items/quest/base.png` 16,0 16x16 (an unrolled sea chart). The red scroll at
`items/misc/base.png` 0,64 is another item. The watering can the farmer NPC shows as its icon
is `mods/farming/doodads/hwp/farm.png` 64,0 (grey); the row under it holds the coloured cans.

**Deleting a Workshop item.** `ISteamUGC::DeleteItem(id)` returns a SteamAPICall; its callback
is `DeleteItemResult_t` (k_iSteamUGCCallbacks + 17 = 3417, `{EResult; PublishedFileId_t}`,
pack 8). The Forsaken Tower (3828529832), which Steam had hidden, deleted with result 1. A
details query for it right after returns result 9 (FileNotFound).

**A gallery that drops pictures.** One `SubmitItemUpdate` that removed the All pack's old
pictures and added eleven new ones succeeded, but `GetQueryUGCAdditionalPreview` then listed
six of the eleven with an empty URL (each with its original file name), and the page showed
only the five with one. `tools/workshop_publish.py` now removes the old pictures in one
submit, adds each new one in its own submit, and then reads the gallery back with
`SetAllowCachedResponse(0)`. If a picture has no URL, it redoes the gallery.

## 2026-10-28: Pets out of trap rooms (petrooms), a shared module

**A shared module.** `module.json` `"shared": true` lets a module be listed in one package
(petrooms in qol) and required by mods of other packages, which then carry it too
(`tools/build.py` closure check; `tools/generate/make_config.py` gives each package a `carried` list
and writes `<bool name="shared">` per module). In the settings page (hwplib `Config.as`) a
package is listed only when one of its own non-shared modules is present, and a shared
module goes under the first such package. With the same file at the same path in several
packages, the first mod's copy wins (they are byte-identical).

**Driving a vanilla pet.** `MiniPetWalking/Flying.Update` returns at once when `m_owner` is
null. PetRooms.as parks a vanilla pet by nulling the local pet's `m_owner` between frames
and restoring it at the start of the next tick, before any Watcher steps, so a throwing tick
never leaves an owner null. Husk pets keep their owner: `PlayerHandler.NetSetTarget` calls
`IsHusk`, which needs it. `m_leashRange` is set to 1000000 while the pet is held, so the
350 px leash doesn't pull it out. A parked walking pet holds `m_stayPos`, so the Watcher
writes the position it moved the pet to there.

**Vanilla follow is lazy.** FindTarget gives a pet an idle target by its owner only when it is
past `m_idleRange` (100 px), or now and then at random (randi(100) > 95), and walks there at
idle speed. It hurries only past the 350 px leash, and teleports past 600 px (450 flying). A
control walk with no room anywhere left a vanilla pet 133 px behind (20261028-131629). So
"follows" means off its spot and within the leash for a vanilla pet, and off its spot and
within 110 px for an HWP pet (which idles within 100 px).

**Trap spots.** The campaign's glyph is two units (`hwp_glyph_bomb` and `_explode`) at one
spot. With "two trap units" as the rule, one glyph 129 px from the floor start parked the pet
there, and with it Smash, Mend and Morale (20261028-123720). Units within 12 px are now one
spot, and three spots make a room.

**Crossing.** If the owner crossed a trap room, the pet walking after them entered it, counted
as in a room, walked back out and waited, again and again. After 10 s it was 237 px behind
(20261028-132436, bot step). A pet rejoining after a wait may now cross rooms for 5 s, or
until it is within 48 px of its owner.

**The bandit keep's own spikes.** That floor has 9 to 21 `floor_spikes` around the start and
in its corridors. They are trap rooms by petrooms' rule, so a test pet parked at the start
and never used Smash or Mend (20261028-124554). Destroying them breaks the level's pathfinder:
afterwards, 160 of 161 `gl pathfind` calls found no path (125819). The pet skill checks now
run with `petwait.enabled` off. The room checks turn it on and keep their walks 150 px from
the floor's traps, found with `gl unitsof` by unit file. `gl near`'s filter reads debug names,
and a doodad's debug name is empty, so "near 1500 trap" found none (140312).

**Debug.** `petwait.debug` (hidden) logs each change: owner in a room, owner out, pet in a
room, left room. The bot reads "pet in a room" to confirm its spikes landed around the pet
before it judges the walk-out.

Runs: 20261028-122518, -122737, -123014, -123250, -123520 (vanilla pass), -123720, -124224,
-124554, -125201, -125555, -125819, -130130, -130512, -130805 (pets-b pass), -131121 to
-140621 (vanilla fixes), -132436 (crossing found), -134937, -135316 (pets-b pass), -140856
(vanilla pass), -141113, -141504 (pets-b pass), -141825 (vanilla pass), -142113 (built
package pass).


## 2026-10-28: The Forsaken Tower from HoH1's own levels and generator

`tools/hoh1/import_hoh1.py campaign` builds mission `hwp_forsaken_tower_hoh1` from HoH1's
`tweak/dungeons/base.sval`: 23 floors, the 9 hand-made levels as HoH1 ships them and the 14
act floors generated by HoH1's own generator scripts, copied out of the player's install at
import time (local, gitignored `HoH1Gen/`) behind the committed `HWPHoH1Generator`. What the
two games disagree on, found on the way:

**A float TIFF hangs the boot.** HoH2 picks a texture loader by extension. Its TIFF loader
refuses HoH1's `actors/battlemage.tif` ("Non UINT tiff files not supported") and the boot
hangs (20261028-144415). Every `.tif`/`.tga` is written as `.png`, and every reference follows.

**OPT_FindAllPatterns.** HoH1's `PatternMatcher.FindAllPatterns` calls the engine's
`OPT_FindAllPatterns`. HoH2 has a function of that name with another signature, grid layout
and Cell numbering. HoH1 keeps its script version of the search commented out under the call,
so the import uncomments that, adding the Cliff case the engine's version has.

**"colorize".** HoH2's `CompositeActorBehavior` reads a param named `colorize` itself (a color
set per channel). HoH1's Battlemage uses the same name for its pulse colors, so it goes under
`hoh1-colorize`.

**Lighting by name.** `DungeonBrush.DoLighting` builds `"effects/lighting/" + theme + "_" + level`
at run time, so no file references it and the closure missed it. The theme lighting folders
are import roots (`hoh1_tower.GEN_LIGHTING`). Void cells use HoH1's
`doodads/special/color_<theme>_N.unit`, colored by `colors.mats`, so they match HoH1.

**Keys.** HoH1 numbers its keys ("lock" 0-3); HoH2 names them (bronze, silver, gold, ace).
`PlayerRecord.AddKeys` stores a temporary that the dictionary keeps by reference (see the
keys notes above), so `HoH1AddKeys` sets a named local.

**World-script params under other names.** Many HoH1 world scripts have a HoH2 script of the
same name whose Editable params are named differently. HoH2's defaults then stand in, silently:

| Script | HoH1 | HoH2 | What went wrong |
|---|---|---|---|
| ChangeVariables | Value | ModConstant (Use=Constant) | counters never changed: the armory's three Wraith deaths never reached SetBossKilled (tower-bosses 20261028-155113) |
| RandomChance | ToExecute | OnTrue | 436 random rooms, traps and spawns never ran |
| DestroyUnitCount | NumToDestroy | MinNumToDestroy, MaxNumToDestroy | 1 destroyed in place of 2 |
| DamageUnits | Physical | Damage (default 1000) | a buff-only script (the Eye's cancel-skills, the dragon's immortality) also dealt 1000 |
| AnnounceText | Time | TimeOverride | the style's own time |
| CheckTimeOfDay | OnDay / OnNight | After, Before, OnTrue / OnFalse | HoH1 ships without `TIME_DAY`, so OnNight always runs: it now sets both branches |

`hoh1_convert.SCRIPT_PARAMS` renames them in every level and prefab script row, keeping a fed
param's `#`. `tools/hoh1/import_hoh1.py`'s convert log counts them (`params:<script> N`). Left as
they are: AnnounceText's AnchorY, FadeTime and Override; DangerArea's ArmorMul (only on the
10000-damage bridge collapse); SpawnItem's ItemID (one secret room's Duke's signet ring:
HoH1 item ids aren't HoH2's); PlayMusic's Channel; UnlockShortcut's Targets.

**Speech bubbles.** HoH1's ShowSpeechBubble takes a style file (its spriteset, tail and
colors), a title, the bubble's unit (Objects), one player (ForPlayer) and a time. HoH2's takes
a style id, a text and speakers, and draws for everyone. HoH2's `SpeechBubbleStyleDef` is built
from a SpriteRect sval that is the same format as HoH1's spriteset. So `HoH1ShowSpeechBubble`
builds one from the HoH1 file (HoH1's default `white.sval` is imported too, since no level names
it), with HoH1's `arial11_nooutline` font, which HoH2 still ships. The title is a line over the
text: HoH2's bubble has one font. The old stand-in HideSpeechBubble hid the script's own unit.
It now closes the bubble.

**Exits keep their StartID.** battlements_1 has two exits, `StartID` left and right, and
battlements_2 has only those two starts. HoH2's LevelExitNext has no StartID, so the next floor
started at whatever `g_startId` was. `HoH1LevelExitNext` sets `g_startId` to its own value,
"" for the default start, before `MissionManager::NextLevel`.

**Magical damage.** HoH1's Damage effect has `magical` (no armor, cut by resistance). HoH2's
Damage reads physical, fire, ice, lightning, poison and pure, each reduced by its own
resistance, so 120 HoH1 `magical` values in 82 files did nothing. Each now goes to the element
its source names (`hoh1_convert.MAGIC_ELEMENTS`, by file name, or by the buff in a buff file):
33 fire, 9 ice, 7 poison and 71 lightning. Lightning includes arcane: wisps, ghosts, novas and
curses. HoH1's `resistance-mul` has no per-effect HoH2 counterpart and is dropped.

**The boss fights (tower-bosses).** Each boss floor is started as a player meets it, read from
the level: the trigger's area entered, its UseTrigger used. Then the bosses spawn, fight 15 s,
die to the player, and SetBossKilled logs "HoH1 boss N killed". The exit's UseTrigger opens,
and using it from its area loads the next floor. Two things matter for that:
- **Exit areas.** The exit's AllPlayersAreaTrigger enables LevelExitNext only while a player
  stands in its area. Using the trigger from outside the area does nothing.
- **The archives' Eye.** Boss_Stage1 needs everyone in the ring (AllPlayersAreaTrigger 4791)
  before the book (UseTrigger 4670) works.

**GameLab quirks.** `hwp god` toggles: it replies "god mode on/off", so a bot that calls it
on every floor turns it off on every second floor (the dragon killed the player). `gl near`
is capped at 64 units, which missed the dragon; `gl unitsof <file>` doesn't have the cap.
`itc-use` takes `#<unit id>` to use one UseTrigger exactly.

**HoH1's own texts.** The levels name HoH1 language keys (".meta.info.gatherparty", the
ritual books' lines, ".dialogue.player.painting.2"), which HoH2 doesn't have, so the texts
showed as raw keys. The import reads `res/language/english.lang` from the player's HoH1
install and rewrites each key a copied file references to `.hoh1.<key>`. It writes those
strings (175) to a local, gitignored `res/language/english/hwp_campaign_hoh1.lang` in the
campaign module (module.json `local`). HoH2's lang files use the same `
` escapes.

**Boss bars.** HoH1's boss bar has no name; HoH2's has a name plate, which shows a
placeholder label when the name is empty. Five of the six boss levels leave CreateBossBar's
Name empty (the prison's says "Warden"). So the import also writes `hoh1.bosses.<unit>` from
HoH1's bestiary (`bestiary.name.bosses.*`, with `_t2`.. trimmed), 32 names, and CreateBossBar
uses it when Name is empty. Wrong placement of a helper between `[WorldScript]` and `class
CreateBossBar` silently dropped the class: no log line, the levels just had no bar
(20261028-162021). `gl bossbars` (new, read-only) now reads the HUD's bar, and tower-bosses
checks the title on every boss: Stone Guardian, Warden, Councilor of War, Watcher, Vampire
Lord, Thundersnow.

**A speech bubble, checked.** `gl bubbles` (new, read-only) lists the open speech bubbles.
tower-bosses uses the armory's painting (UseTrigger 1014) and reads HoH1's three-line
"That's one depressing painting..." over the player, in HoH1's white style (20261028-163821).

**GameLab: the save rotation file.** `hps.current_save` picked the rotation file with the
highest header "counter", read as an f32. The 8 bytes at offset 8 are a u64: the time the
file was written, in Unix ms (1793219300198 for a 16:28 save). The f32 read of its low word
kept the right order only while bit 31 was clear. On 2026-10-28 it went negative, so a
rebuilt fixture's oldest file won and the scenario's mods were enabled in a file the game
doesn't load ("enabled mods are exactly the fixture's + the scenario's" failed,
20261028-162659 and 162807). It is read as a u64 now (tests/test_hps_rotation.py).

Runs: tower-floors 20261028-152952 and 163319 (23 floors pass), tower-bosses 20261028-155113
(all but the armory's SetBossKilled), 161022 (all six pass), 162021 (pass, but no boss bars:
the misplaced attribute), 162922 (pass with titled bars), 163821 (pass with the bubble, after
a fixture rebuild).

## 2026-10-28: HoH2 classes on HoH1's tower bosses (Generosity's stun, the Forgemaster's raise)

**Pelor's Fury on HoH1 bosses** (plan-generosity-hoh1, the plan_generosity bot's `hoh1` section:
each boss floor started the level's own way, the Fury on every boss unit). The golem, the Warden,
the Watcher and Thundersnow were held at once. Three things in our HoH1 boss scripts
(`mods/campaign/.../HoH1/Bosses.as`) didn't fit a stun:
- **The Councilors' attack cast through the hold.** `HoH1BossLichRandomSkill` is a
  `CompositeActorPeriodicTriggeredSkill`. HoH2 runs triggered skills through a disarm (phase
  changes, death reactions), so it cast again the frame the hold cut it (20261028-164709). It
  now waits while disarmed, as HoH1's disarm stops skills. HoH2's triggered skills also have
  no `CancelSkill`, so the Fury's cut left the wind-up running (`IsCasting` is
  `m_animTimeC > 0`) to its cast point (20261028-165541). It now has a `CancelSkill` that
  zeroes both counters.
- **Untargetable while held.** The Councilors and the Vampire Lord are untargetable while
  their body isn't static, which is HoH1's rule: shots pass through them while they drift,
  and they stand solid only while casting. The Fury refuses an untargetable unit
  ("untargetable", like the burrowed Serpent), so all four were refused mid-drift
  (20261028-165023). That refusal stays, by design. But once held, a cut cast made the body
  drift again (velocity times MoveSpeedMul 0, but not static), so the stun was spent on a
  unit nothing could hit. A held Councilor or Vampire (`MoveSpeedMul() <= 0`) now stands
  solid, at zero velocity, and the Vampire comes out of bat form, as in a cast.
- **Bot:** a refused Fury is retried for up to 20 s until a cast stands the boss solid. The
  retry keys on the command's own reply ("cast refused ... untargetable"). The status line's
  last refusal stays "untargetable" after a cast that started, and a retry then reset the
  cooldown of the hold that had landed.

Result (20261028-170027): all 8 boss units held, the attack cut (no non-passive skill
casting), moved 0, cooldown 60 s, mana and stacks spent, armor 0, 4 to 6 beams, no script
error.

**The Devil Forgemaster's raise on HoH1 enemies** (plan-forgemaster-hoh1, 20261028-170645,
pass). Section `hoh1`: all 23 HoH1 elites, minibosses and bosses in the imported
`hoh1_risen.sval` (each one's base tier; the tier copies and the dragon left out) were raised
in the arena. Each one stood up, attacked a brute and kept to the leash, with no script error.
The HoH1 bosses follow as HoH2's risen do: the golem, the archer, the lich elite and the sentinel as RangedFollower, the
rest as MeleeFollower, the battlement archer Passive (it never moves in HoH1 either). Section
`hoh1_tower`: each tower boss floor loaded and its fight started the level's own way, then the
priest (Deeper Depravity at epic) killed each boss. The golem, the Warden, the three Wraiths,
the Watcher and the Vampire Lord each left a body on the floor that was raised there and still
standing 3 s later. The dragon isn't raisable (tools/hoh1/hoh1_risen.py EXCLUDE) and leaves no body,
as intended. No code change was needed: the import's risen table and bodies were enough.

## 2026-10-28: the Forsaken Tower played floor 1 to the end (tower-run), HoH1's gambler and end windows

**The playthrough** (`tower-run`, bot `tower_run`). Floor 1 is loaded with `gl mission`. Every
later floor is reached only through the floor's own exit: the player stands in the stairs'
area (its AllPlayersAreaTrigger switches the UseTrigger on) and uses it. On each floor:
- the enemies act;
- area triggers, tripwires and trap shooters are toured;
- every enemy is killed by the player and the drops are picked up;
- chests, doors, levers, wells, shrines and imps are used;
- a boss floor runs its fight.

What the run found, besides the ports below:
- **Area triggers stand away from their areas.** In HoH1's prefabs, an AreaTrigger's script
  position is often not inside its collision area (195 of them in the tower's prefabs), so
  standing on the script trips nothing. The tour now stands in the areas themselves: the level
  file's shapes, or, on a generated floor, the shapes of the prefab instance the trigger came
  from. Each instance is matched by the positions of four sibling scripts
  (`tower_run.prefab_areas`).
- **AddNotification.** HoH2's `AddNotification` is a stub that only logs "TODO: Add
  notifications". HoH1 used it for the town unlocks a floor announces (the apothecary, the
  anvil, the bestiary, combos). The campaign's `HoH1AddNotification` puts the text up through
  HoH2's announcer, with the subtext under it. HoH2's HUD has no notification icons, so
  `SubtextIcon` isn't shown.
- **A shrine's buff opens a dialog and pauses the game** (Shrine.Use: ShowDialog "a", then
  PauseGame). The bot answers it as a player does, before it moves on.
- **Trap shots.** The `traps` probe's "rays" counted only RayProjectiles with no owner, but the
  tower's trap shots are the campaign's HoH1Projectile, a ProjectileBase. It now counts any
  projectile with no owner.
- **Chest rooms and hidden-chest puzzles.** Many of the armory's and archives' shooters fire
  only once the room's chest is opened or a puzzle lever is pulled: TimerTriggers that the
  chest's or lever's ToggleScripts switch on. The bot now also samples trap shots after each
  use.
- **The vampire's crosses** (boss_chambers). A vampire cross picked up on the chambers floors
  sets `vampire_cross1-4`. With any of them set, the boss room's CheckFlag chain leaves the
  ActivateBoss area off and sets the GlobalVariable `crosses` instead. The vampire wakes once
  the crosses are placed on the altars: each safe area's UseTrigger fires `cross_expended`,
  which counts `crosses` down, and at 0 the boss activates (ScriptLink 615). The boss-floor
  test loads the level fresh, with no crosses, so the area starts the fight. In the
  playthrough, the bot uses the altars when the boss doesn't appear.
- **The bridge's exit skipped the mission.** HoH1's bridge leaves through a plain
  `LevelExit` to boss_dragon.lvl. HoH2's LevelExit is a bare `ChangeLevel`, which loads the
  file but leaves the mission's floor index on the bridge. The importer now turns a LevelExit
  to the tower's next floor into `HoH1LevelExitNext` (MissionManager::NextLevel), as the other
  floors use (`tools/hoh1/hoh1_convert.py` MISSION_EXITS). The Battlements' two exits run through a
  SetFlag (`battlements_left`/`right`) before the exit, and the bot's exit finder now follows
  that chain (`Level.exit_script`).
- **Traps a player leaves silent.** Many shooters belong to chest rooms whose gold or silver
  chest needs a key, or to archives hidden-chest puzzles that fire only on a wrong move. A
  floor whose player doesn't set them off stays quiet, as in HoH1. `run_traps_fire` now asks
  for trap fire in every act and lists the floors whose traps stayed silent.
- **Levers that switch each other off.** On the prison floors, a lever pulled earlier can
  turn another one off before its turn (HoH2's `UseTrigger.CanUse` is false while the script
  is disabled). The bot reads the trigger's state again when a use is refused. A trigger the
  floor's own scripts switched off is not a fault.
- **Allies among the actors.** The dragon floor's iceblocks, the player's cover from the
  breath, are actors on the player's team, so the bot read them as enemies left alive. The
  `actors` verb now reports `ally` (`Team == g_team_player`) and the bot skips allies.
- **Enemies that wait.** A ballista at rest neither moves nor casts, so a floor whose nearest
  enemy was one read as inactive (battlements_2). The bot now stands beside the nearest enemy
  of up to four kinds in turn and watches each.
- **The bridge has no enemies.** HoH1's walk to the dragon has no spawners either, so a floor
  with no enemies and no `SpawnEnemyGroup` counts as empty by design.
- **The result** (20261028-190322, 985 s, every flag passing):
  - all 23 floors, each reached through its own exit;
  - 657 enemies killed and 90 drops picked up;
  - 55 level triggers used. 10 of them had already been switched off by the floor's own
    scripts.
  - 21 chests found, 8 opened. The rest need keys the run didn't carry.
  - all six bosses fought and killed: the Stone Guardian, the Warden, the Councilor of War,
    the Watcher, the Vampire Lord (woken at the five altars) and Thundersnow;
  - traps fired in all five acts, on 11 floors. Only archives_3 stayed silent (its puzzles).
  - No generated floor this run had a gambler room. tower-interfaces covers the gambler.
  - The end window opened, and CONTINUE took the player back to town.
  - The character went from level 1 to 9.

**HoH1's ItemDealer and EndOfGame** (`mods/campaign/.../HoH1/Interfaces.as`). The gambler room
(prefabs/special/special_item_gambler.pfb) and Thundersnow's death run `OpenInterface` with
the classes `ItemDealer` and `EndOfGame`. HoH2 has neither, and its OpenInterface hits a null
pointer on a class it can't make (WorldScript/GUI/OpenInterface.as:76). Both are ported on
HoH1's own .gui files, and the importer maps the class names (CLASS_MAP).
- **The gambler bets HoH2 trinkets.** The tower's items are trinkets here (HoH1Item). Cursed,
  quest and unique trinkets aren't listed (HoH1 had no cursed items). The points per quality
  are HoH1's: common 1, uncommon 3, rare 7, epic 12, legendary 24. The quality odds come from
  HoH1's tweak/itemdealer.sval, imported: the first row whose min-points the bet exceeds. The
  roll is `Item::GetRandomTrinket` at the drawn quality, given with `GiveItem`. There is one
  gamble per gambler: reopened, the window shows the item it gave, with the list and dice off.
- **EndOfGame.** CONTINUE runs `MissionManager::AbortMission(Succeeded)`, which is what
  NextLevel does past a mission's last level. The stats button runs `TogglePlayerMenu`. The
  window can't be closed otherwise, as in HoH1.
- **Tooltips.** HoH1 set `m_tooltipTitle`/`m_tooltipText` on the widget. HoH2 keeps them in a
  `WidgetTooltip` object, and `CloneInto` shares the handle between a clone and its template,
  so each widget gets a fresh one (`HoH1SetTooltip`).
- **The scroll widgets.** HoH2 dropped the "scrollrect" producer, though ScrollableWidget is
  still there. HoH2's "scrollbar" is a different widget, with its own sprite names and input,
  and it null-pointers on HoH1's markup (ScrollbarWidget.as:157). Both are ported as
  `hoh1-scrollrect` and `hoh1-scrollbar` (HoH1's GUI/Scrollbar.as, on HoH1's scrollbar
  sprites), and the importer renames the tags in imported .gui files
  (`tools/hoh1/hoh1_convert.py` GUI_TAGS), so HoH2's own widgets are untouched.
  - HoH1's mouse came through `Widget.OnMouseDown` and `m_hovering`, which HoH2's Widget no
    longer has. The port reads hover from the mouse position and the click from
    `GetMenuInput().Forward`.
  - HoH2's SpriteBatch has no `DrawSprite(Texture2D, vec2, frame)` overload, so the port
    draws into a rect instead.
  - The 1-pixel trough middle is stretched rather than wrapped. It looks the same.
- **Test** (`tower-interfaces`, `itc-host`):
  - The gambler room is fabricated on floor 1 and the player is given 2 common, 2 uncommon, 1
    rare and 1 cursed trinket. The window lists 5, with the dice off.
  - With three ticked (5 points), the odds read 34% common and 67% uncommon. After the roll,
    the three are gone, one new trinket is in, and it is shown as the final item. On reopen,
    the same item shows, with everything off.
  - Thundersnow is killed: "THE END" opens with HoH1's story, and CONTINUE goes back to town.
  - The log is clean (20261028-182126).

Runs:
- tower-interfaces: 20261028-181346 (scrollbar null pointer), 182023 (DrawSprite compile
  error), 182126 (pass).
- tower-run: 20261028-173522, then 182249 (stopped at the chambers boss: the crosses), then
  184122 (stopped at battlements_1: the exit through a SetFlag), 185918 (the last four
  floors only, partial), 190322 (pass: 23 of 23 floors, every flag).

## 2026-10-28: Workshop cards, a name that runs into the next column

`tools/workshop_art.tiles_card` lays more than eight entries out in columns of a fixed
width, with each entry's symbols side by side before its name. In a column of 146 px,
"Improved behavior" (105 px) behind two symbols ran into the third column's hat icon. A
tile now drops symbols from the end, keeping at least one, until the name (and the note
under it) fits. Of the 13 cards, only Quality of Life renders differently. Republished:
HWP-qol, HWP-pets and HammerwatchPlus-All (kit 5538d81).

## 2026-10-28: bag item actions move to hwplib; the pet courier (issue #13)

Issue #13 asked for a way to send items home from a run. The larger problem it ran into was
the bag's item actions. droptrade owned the inventory overrides (`Character.as`,
`EquipmentItemWidget.as`), so a package without droptrade had no action hints at all. Only
the first registered action ever showed (`HWP::ItemActions::For`), and it was bound to a
fixed E. E is also the player menu's own Destroy key, so one press ate the fish and opened
the destroy confirm behind it.

**What the menu binds** (`res/controls_default.cfg`, kbm map): `MenuAdditional` is E (the
Destroy hint), `MenuContext` R (Compare), `MenuChatAll` T, `PlayerMenu` I and C.
`GetActionBinding(action)` (`Utils/Functions.as`) returns only the **first** binding's key
name for the current map, so PlayerMenu reads "i" and its C is missed. `FormatKeyName`
returns markup (`\"k"E\"k"`), so it can't be compared with a key name either.
`ItemActions::MenuClash` walks `GetInput().GetCurrentMap().GetBindings()` instead and
compares each menu action's `ID` with the key name. Free letters the menu
doesn't bind: F, G, H, Q and others.

**Keys.** The actions still read raw keys (`Platform::IsKeyDown(ControllerType::Keyboard, 0,
scancode)`, SDL scancodes: E 8, F 9, H 11, Q 20). GameLab's posted keys reach it. One poll
per distinct scancode per frame (`ItemActions::Poll`, from the core module), only while the
character tab is the top window's current tab, and not while text input or chat has the
keyboard. When a key option captures a new key, the key is held at that moment
(`HeldNow`), so the press that binds it doesn't also act.

**Town stash in a run.** `g_myTownRecord.m_townStash` is loaded in every gameplay mode, runs
included, so `TownStashTab.Add(item)` works from a dungeon. The 10-tab limit is the stash
window's, not the data's (`GUI/PlayerStashEditWindow.as:13` turns the new-tab button off at 10). `AGameplayGameMode.SavePlayerAndTown()`
writes both records in one `SetCharacter`, so an item moved from the bag to the stash is
saved in one step. A crash between the two writes can't copy it or lose it.

**Pets.** `PlayerBase.m_pet` (`MiniPet`) is not netsynced: every machine makes its own copy
from the owner's `SetPetType`. `PlayerBase.ResetPet()` sends `SetPetType` to everyone, and
the others re-make their copy. Destroying `m_pet.m_unit` and nulling `m_pet` takes the pet
down locally; the courier tells the others through the host (`pets.away` -> `pets.gone`).
The smoke puff is `effects/generic/other/spawn_smoke_puff.effect` (`PlayEffect`).

**Test** (`fix-item-actions-eat`, `fix-pets-courier`, bot `gamelab/bots/fix_courier.py`):
the fish's hints end `[Q] Drop`, `[F] Eat` and nothing on E. F eats it with no dialog. In a
run the mace's hints end `[Q] Drop`, `[H] Send home`. H moves it into the stash tab "Pet
deliveries" and the hint goes (the satchel is full). The pet leaves when the menu closes and
is back after `pets.courier_secs` (5 in the test). The CheckKeys log has drop Q (20), eat F
(9) and courier H (11), with no clash.

## 2026-10-28: Keys on any keyboard layout, and every key rebindable in game (issue #19)

The problem: mod hotkeys are polled by SDL scancode (`Platform::IsKeyDown(Keyboard, 0, sc)`),
so they follow the key's position, but they were named by the US keycap. On AZERTY the swap
key works on the key labelled X, and the drop key on the key labelled A, yet the hint said Q.

- **No layout name from the engine.** The scripts get no SDL key name call. What they get is
  text input: `ControlBindings::ExpectTextInput()`, then `GetInput().GetTextInputCount()` /
  `GetTextInput(i)`, which returns a `TextInputControlEvent` (`utf8string text`, `evt`:
  None / Cancel on Esc).
- **While text input is on, `Platform::IsKeyDown` reports no key down.** Measured: the
  capture polled `AnyKeyDown()` every frame with text input on and saw -1 while R was held
  (sc stayed -1, the typed events arrived; mod-options-tab 20261028-230359, debug logging).
  The first design read the key and its character in one press, and no key ever bound
  (mod-keys-layout 20261028-225950, mod-options-tab 20261028-230250). Typing in chat or the
  search could not name keys either, so `WatchTyping` is gone.
- **So the capture (`HWPKeyCaptureWindow`) takes two steps.** It binds the key with text input
  off, by position, when the key comes back up. Then, for a key that types a character (letters,
  punctuation, ISO key 100; not the digit row) with no name yet, it turns text input on and
  asks for one more press. That frame's single one-character text event names the key
  (`HWP::Options::LearnLabel`, setting `keylabel.<sc>`, each player's own). A frame with more
  text (a paste, GameLab's inbox command text) is ignored. Esc keeps the US name and asks
  again on the next bind. A name equal to the US one is stored too, so the key is not asked
  again. A key bound with Shift/Ctrl/Alt/AltGr or a second key held is not asked. A press
  that types nothing (a dead key) names nothing.
  Verified: mod-keys-layout 20261028-231028 and mod-options-tab 20261028-230956, both PASS.
- **Game text treats `\` as markup**, so a learned or hand-set name goes through
  `HWP::Options::Escape`.
- **Vanilla's own names stay US.** `FormatKeyName` (`Utils/Functions.as:1112`) upper-cases
  the binding's one-character SDL id. Its 117 uses are left alone; overriding that file is
  too broad. Vanilla's hints keep the US name, and ours show the layout's.
- **The game's binds can be rebound outside the main menu.** The vanilla Controls window
  takes keys only through `MainMenuGameMode`. The Plus tab's Game keys group (`GameKeys.as`)
  stages a change on the `kbm` ControlMap the way `MenuControlInput.as` does:
  - `BeginStaging`, then collect the action's keyboard bindings from `GetStaging()` before
    any `RemoveStaging`.
  - `AddStaging(Keyboard, scancode, action)`, or `AddStagingAxis(..., ControlBindingSetAxis::Low/High)`
    for one half of `move_x` / `move_y`.
  - `CommitStaging()`, then `ControlBindings::Save()`, which writes `res/controls.cfg` (global).
  - The staging key is an SDL scancode (vanilla tests 41 for Esc and 42 for Backspace). A
    binding's scancode is read back with `Platform::ResolveInputKey(b.ID, type)`.
  - MenuBack and MenuToggle are left out, so Esc always closes a menu.
  - The new probe verb `gl controls [map] [max]` dumps a map's bindings.
- **Every mod key is rebindable now.** The droptrade item action key (`actionkey`) and the
  Dev Arena hotkeys (`devarena-*`) join `swapkey`, `dropkey` and `skill4`-`6`.
- **GameLab: another layout's keypress.** A key step's `typed` sends KEYDOWN, then TEXTINPUT,
  then KEYUP through the shim's mailslot. It needs the scenario's `"shim_input": true`,
  because a posted WM_KEYDOWN gets its character from this machine's layout.
  `"writes_controls": true` journals GameLab's own `res/controls.cfg` and puts it back.

An adversarial review of the change found these, now fixed:
- Shift+W bound Shift. A modifier comes down first and has the lowest scancode, so a key
  pressed with it now replaces it. A modifier alone still binds itself.
- An Esc that closed the capture on its text Cancel could also close the menu, through the
  same press's MenuBack. The Cancel now closes the capture only when no Back came within a
  frame (now in the naming step).
- A second key held during a capture could give its character as the label. It no longer
  can: such a bind is not asked for a name.
- The game-key rows walked the whole binding map several times a frame. Their keys are now
  cached until the next bind.
- A search box still typing hands the keyboard to the capture.

Keys that custom and full-size keyboards add now have names before a label is learned:
F13-F24 (scancodes 104-115), Print Screen, Scroll Lock, Pause, Num Lock, the numpad operators
and Enter, Menu, and both Win/GUI keys. Before this they showed as "Key 104".
- **Long names in the value column.** Every key row now shows the short name when the full one
  is longer than 9 characters (`HWP::Options::FitKeyName`), so "Scroll Lock" shows as ScrL.
  That includes the swap and drop keys, unless they were named by hand. A Dev Arena
  Ctrl hotkey always shows the short name after "Ctrl+". The 9 is a guess: the 82-pixel
  column's font was not measured, and the `long_key_name` shot in `mod-keys-layout` will
  show whether it is too strict.
- **Search still finds the full names.** A key row's search text is its shown value plus the
  full names (`KeyOption.SearchText`), so "shift" still finds a row showing RShf.
- **Print Screen may be named but not bindable.** On Windows, SDL2 sends its press and
  release together on key-up, and capture polls `IsKeyDown` once a frame. Unverified; the
  scenario binds Scroll Lock instead.
- Labels are still stored per save.

These follow-ups are checked by pytest only (`tests/test_winproc_typed.py`: GameLab sends
F13-F24, Print Screen and Scroll Lock as their SDL scancodes). No test compiles the
AngelScript. `mod-keys-layout` now binds F13 and Scroll Lock as well, and has not been run.

Verified offline: `tests/test_winproc_typed.py`, `tests/test_writes_controls.py`, the full
pytest suite, and `make_config` / `build` / `list_verbs` / `guard_modules --check`.

**GameLab runs (user-approved, lab mode).** mod-keys-layout 20261028-232952 PASS (85/85),
which covers the F13 and Scroll Lock binds. mod-keys-play 20261028-233203 PASS (new). With these
runs the earlier assumptions are measured: the scripts compile, staging and saving work during a
mission, and `ResolveInputKey` returns the scancode.

- **Rebound game keys work in play** (`mod-keys-play`, town-paladin, dark_citadel floor 13,
  with the Dev Arena input log). The Plus tab rebinds:
  - primary attack to K, named by a second posted press (Windows' own WM_CHAR);
  - off-hand to L, skill 1 to U, dash to J and move up to O.

  Results:
  - Left and right click still attack (a bind keeps the mouse buttons), and K and L attack too.
  - U and mouse 4 use skill 1, J dashes, O moves up and S still moves down.
  - The old keys 1, Q, Space and W do nothing. Skill 2 on 2 is untouched.
  - The log has `Skill1 bound to 24 (U), 2 keyboard key(s) replaced`.
- **Forget key names row** (`keynames`, top of the Plus tab: "N named" / "none"). A name
  learned wrong cannot be caught (below), so this row clears every `keylabel.<sc>` and each key
  is asked again at its next bind. mod-keys-layout checks the count, the "forgotten" log line,
  the US name coming back, and the re-ask.
- **The naming prompt is shorter**: "Bound. Press the same key again to name it (Esc skips)".
  It has no key name, because the US one confused AZERTY players.
- **Checking which key typed the name does not work.** The attempt was: after the naming
  character, turn text input off and require the bound key still held within 6 frames.
  Every naming press failed (mod-keys-layout 20261028-232634). A key that went down while text
  input was on is not seen by `IsKeyDown` even after text input is off and the key is still
  held. Reverted. Pressing a different key while naming still names the bound key with that
  key's character. The Forget row is the fix.
- **mission-ranger fails its fixture readback** before any step runs ("player.maxDashes: want
  1, got 2"; 20261028-233043, -233145). This was found here, not caused by this change, so
  mod-keys-play uses town-paladin.

## 2026-10-29: Every key UI change on screen (mod-keys-ui-shots), and three layout fixes

`mod-keys-ui-shots` takes a 1920x1080 shot of every UI change in PR #25: the Plus tab key
rows, both capture prompts, AZERTY names, the shared-key hint, a short long name, search,
the Game keys group, the Forget row, the weapon swap texts, droptrade's hints, the skill 4-5
badges and the Dev Arena dock labels (mod-keys-ui-shots 20261029-001708, PASS). Reading the
shots found three bugs that no probe assertion could see:

- **A search hid rows it had found.** `Widget::DoLayout` skips a hidden child, so it keeps
  the origin of its last layout (`GUI/Widget.as:461`). `ScrollbarWidget::DrawChildren` walks
  every child, hidden or not, and `return`s at the first one whose origin is below the view
  (`GUI/Widgets/ScrollbarWidget.as:666`). A row once laid out low in the list, then hidden by
  a search, stopped every row after it from drawing. Searching "skill 1" drew the Game keys
  header but not Skill 1 under it, and "scroll" lost the Quality of Life rows. The probe still
  said `shown: true`, because the rows were visible, only not drawn. It shows once Dev Arena's
  extra top rows push the group down. Fix: `HWPOptionsTab::Layout` parks a hidden row's
  origin above the view, which the draw loop passes over. Before: mod-keys-ui-shots
  20261029-001127 (10, 11); after: 20261029-001708.
- **droptrade's hint bar ran off the screen.** Vanilla `KeyNavigationBar::Draw` centres the
  bar under its window, and the player menu sits at the right edge. A bag fish's bar (Back,
  Equip, Compare, Destroy, Drop, Eat) lost its Eat hint past the right edge. droptrade swaps
  the character tab's bar for a `FitNavBar` that clamps the left edge to the screen, keeping
  its texts.
- **The longest hint.** The game key hint is shorter now. Over three other actions on the
  key, the rest is a count ("Chat +1"), not "...", which read "...." before the full stop.
  Four lines fit above the footer (11b).

`gl menu hwp_options` on a closed player menu opens it on the Character tab, so the next
`hwp-opt` press goes to the wrong tab. The shots scenario sends it twice.

## 2026-10-29: Rebinds survive a restart (mod-keys-persist)

`mod-keys-persist 20261029-004515` PASS checks that a rebind is still there after quitting.
- **First boot.** The log reads `Loading control bindings from 'res/controls_default.cfg'`.
- **Rebinding in town.** Skill 1 goes to U (named), dash to J and the weapon swap key to ScrL.
  Each game-key bind logs `Saved control bindings to 'res/controls.cfg'`.
- **Restart.** The run quits (WM_CLOSE) and boots a new process. That process loads
  `controls_default.cfg`, then `res/controls.cfg` on top of it.
- **After the restart:**
  - the 37 kbm bindings match the ones from before (Skill1 = mouse_4 + u, Dash = j);
  - the rows read U, J and ScrL, and "1 named" (the mod key and the learned name are kept
    in the save);
  - in a mission, U uses skill 1 and J dashes;
  - the old 1 and Space do nothing.

The file is the same one the vanilla Controls menu writes. `deploy.py` copies only into
`<install>/mods/`, so a deploy cannot remove it.

## 2026-10-29: One-press rebinds, US key names, mouse buttons on Game keys rows

The rebind flow is now: click the row, press the key, done. The next row can be clicked at once.
- **No naming press.** The second press that learned a key's label is gone, along with what
  depended on it:
  - the `keylabel.<sc>` settings, `LearnLabel` and the Forget key names row (`keynames`);
  - the naming prompt, and the capture's text-input state;
  - the HUD caches keyed on `g_labelVersion`.
  `HWPKeyCaptureWindow` binds the key when it comes up and closes. Shift+W still binds W.
- **Key names are the US keycaps, as the vanilla Controls window shows them. Not localised.**
  Binds still follow the key's position on any layout, but on AZERTY the key at Q reads Q.
  The engine gives scripts no key names (no `SDL_GetKeyName`), and a typed character is
  the only source. The group's hint says "Keys are named as on a US keyboard."
- **Mouse buttons on Game keys rows.** A row listed keyboard keys only, so Primary weapon
  (left click) and Off-hand weapon (right click) read "Unbound". A row now lists its keys,
  then up to two mouse buttons as the game's own icons (`.input.mouse_left` = `\"inp-lmb"`).
  Examples:
  - Primary weapon: the left-button icon.
  - Skill 1: `1 / Q / ` and the mouse 4 icon.
  mod-keys-play 20261029-162932 checked the texts, before the naming change. The icons draw
  in the row (Menu select: Enter and a mouse icon).

GameLab runs after the change (lab, all PASS):
- mod-keys-layout 20261029-164345, rewritten around one press:
  - the AZERTY key at Q binds and reads Q at once;
  - a second press binds nothing;
  - three rows rebind back to back;
  - mouse-only rows show their buttons;
  - no key is ever asked to be named;
  - the Forget row is gone.
- The rest:
  - mod-options-tab 20261029-163929, mod-keys-play 20261029-163956 and
    mod-keys-persist 20261029-164044;
  - mod-weaponswap 20261029-164133, mod-droptrade 20261029-164145 and mod-classes 20261029-164156;
  - mod-keys-ui-shots 20261029-164500, which adds shot 09b (Primary and Off-hand weapon
    with their mouse icons) and drops the naming and Forget shots.

## 2026-10-29: No weapon attack rows, short hover text, GameLab never copies the user's controls.cfg

- **Primary and Off-hand weapon rows removed** (25 Game keys rows). Those are mouse binds, and
  the capture window cannot take a mouse button, so the row could only add a keyboard key next
  to the click. Mouse buttons stay in the game's own Options > Controls. The group's hover
  text now says so: "The game's keys. Mouse buttons: Options > Controls." The other rows still
  show their mouse buttons as icons (Skill 1: `1 / Q /` and mouse 4).
- **Hover text is short.** Every key row, mod keys included, ends with "Click a binding and
  press a new key to rebind." (`.hwp.options.rebind`, added in `HWP::Options`). The mod keys'
  own abouts are cut to a few words ("Toggles the dock.", "Drops the hovered item."). The
  "Also on <key>: ..." line for shared keys stays.
- **GameLab copied the user's binds.** `env.ensure_res` copied every small file from the
  install's `res/`, so `res/controls.cfg` was copied too. The user's game wrote that file
  (their log: Primary weapon -> K at 16:51, Chat -> K at 16:52). Every lab run after that
  started from their keys, which showed up as Chat missing from the "Also on T" hint.
  `ensure_res` now skips `RES_OWN` (`controls.cfg` stays GameLab's own;
  `tests/test_writes_controls.py`). mod-keys-persist now asserts a first boot loads no
  controls.cfg, which catches the leak. The user's file was only read, never changed.

Runs after the fix (lab, all PASS, GameLab's controls.cfg deleted first): mod-keys-persist
20261029-171245 (first boot loads only the defaults), mod-keys-layout 20261029-171335,
mod-keys-play 20261029-171421, mod-options-tab 20261029-171504 and mod-keys-ui-shots
20261029-171530 (shot 11b: "Also on T: Item action key, Drop item key, Chat +1").

## 2026-10-29: PR #39 (item actions in hwplib) merged over PR #25 (key layouts)

PR #25 added one droptrade **Item action key** (`actionkey`, E) for the single item action.
PR #39 gives each action its own key (Drop Q, Eat F, Send home H) and moves the inventory
overrides to hwplib, so `actionkey` is gone: the Eat and Send home keys are fishing's `eatkey`
and pets' `courierkey`, and both join the Plus tab's top rows (`packages.json`). Kept from #25:
the drop key's US name with `Escape`/`FitKeyName` (`HWP::DropTrade::KeyName`), and the hint
bar that stays on screen, now hwplib's (`HWP::ItemActions::FitNavBar`, called from hwplib's
`Character.as`). `mod-keys-layout` and `mod-keys-ui-shots` rebind `eatkey` (default F)
where they rebound `actionkey`; `mod-keys-layout` loads fishing for it.

## 2026-10-29: controller buttons for mod hotkeys (issue #14)

Issue #14 asked for weapon swap on a controller. The larger problem: every HWP hotkey read the
keyboard alone (`Platform::IsKeyDown(ControllerType::Keyboard, 0, scancode)`): weapon swap, the
classes module's Skill 4-6, the bag item actions, droptrade. A controller player had no way to
reach any of them. The engine's `GameInput` has a fixed set of actions (Use, Dash, Skill1-3,
MapOverlay, ...), and the game's Controls list is a fixed table in the exe, so a mod can't add
an action there either.

**Reading a button.** `Platform::ResolveInputKey(id, type)` turns a control map id into the
engine's code and type; `Platform::IsKeyDown(type, ctrlIndex, code)` reads it. Measured with
`hwp pad` (20261029-000132):
- `gp_*` ids are `ControllerType::Gamepad` (4) with SDL game controller button numbers: a 0,
  b 1, x 2, y 3, back 4, start 6, left stick 7, right stick 8, lb 9, rb 10, D-pad up 11,
  down 12, left 13, right 14. (Vanilla's rebind widget skips Gamepad 4 as "Select",
  `MenuControlInput.SetExpectedInput`.)
- `ds4_*` ids are `Joystick` (7) buttons: square 0, cross 1, circle 2, triangle 3, l1 4, r1 5,
  share 8, options 9, l3 10, r3 11. The D-pad is `JoystickHat` (10): up 0, right 1, down 2,
  left 3.
- Without a controller plugged in, `GameInput.GetControlMaps()` and
  `GetControlBindings().GetMaps()` list only `kbm` (index -1) (20261029-000159). The `gp1-gp4`
  / `ds41-ds44` maps of `res/controls_default.cfg` appear only for a connected device, so a pad
  map's `Index` couldn't be measured in the lab. `HWP::Input::Held` reads each listed pad map
  at its `Index`, and with a controller in use but none listed, Gamepad index 0. To check with
  a real controller: `hwp pad` lists its map and shows `DOWN` beside a held button.
- Vanilla catches a rebind's button through `OnBindingInput(type, key)`, which only the main
  menu's game mode has (`MainMenuGameMode`). A gameplay mod polls instead (`AnyHeld`).

**What is free.** Vanilla's gamepad map binds every face button, both bumpers and triggers,
back, start, D-pad up / down / right to gameplay actions. D-pad left is only `MenuLeft`, and the
stick clicks are unbound. Weapon swap takes D-pad left and reads it only with no window open
(in a menu it moves left). The DualShock 4 map is the same with its own ids.

**Glyphs.** `FormatKeyName("gp_dl")` is `\"inp-gp-dl"` (`language/english/input.lang`), and a
Plus tab row and the HUD text draw it as the button's icon (shots swappad-row, swappad-tip,
20261029-000930).

**GameLab.** No OS input reaches the lab game, and an emulated `GameInput` write doesn't reach
`IsKeyDown`. gamelab-hands' `pad hold <gp id> <ms>` writes the button to GlobalCache
`hwp_pad_held`, which `HWP::Input::Held` reads as down. Unlike `input` holds, it counts down in
paused frames too, because the Plus tab's capture runs behind the character menu, which
pauses a solo game. `pad on` sets `hwp_pad_using`, which stands for `GameInput.UsingGamepad`.
`fix-weaponswap-pad` passes (20261029-000930, packages 20261029-002338).

**Seen on the way.** plan-t8's swap checks `swap_channel_waits`, `s1_tip_shown` and
`s6_swapdrop` fail on origin/main as well (swap sections alone in town: 20261029-002212 on
main, 20261029-002059 here). The bot looks for a `> gl <id>` echo and a `HUD:HWPWeaponSwapHUD`
widget root that the current harness no longer logs or lists. The full plan-t8 also lost its
player to floor traps twice, walking to a chest (20261029-001059, -001407).

## 2026-10-29: Lightning Kush and the strain table (issue #15)

Issue #15 asked for a Lightning Kush strain. It is the fourth Holy Herb: violet (the game's
lightning colour, `tweak/player_colors.sval` `lightning_gem` e69eff / c318e7), with
`Modifiers::DamageMulAdd` `lightning 0.2`, like Ember Kush's `fire 0.2`.

**The larger issue: a strain lived in ten places.** These were:
- its mission buff in `buffs_herbs.sval`, with its icon cell in `farm.png` hand-indexed;
- ten `%block` lines in `equipment_joints.sval`;
- 7 lang strings (name, buff text, 5 joint names);
- an `AddSeed` line, whose position indexes two sprite sheets;
- a crop unit with a hand-indexed frame;
- `tools/generate/make_wild_plots.py`'s hard-coded seed list;
- three pieces of art: the plant and buff icon in `farm.png`, a seed packet in
  `gui/hwp_seeds.png` and a bud in `gui/hwp_harvest.png`.

The harvest sheet was full: 8 cells of 16 px in 128 px.

`tools/generate/make_herbs.py` `STRAINS` now writes all of them. The art is Lucky Leaf's, recoloured
by its three-tone ramp: light 96dc78, mid 40a848, dark 1c6028. The stem 2c682c stays, and a
seed packet's plant takes one colour. Regenerating the three existing strains gives
pixel-identical sheets, so the old art was drawn this way too. `hwp_harvest.png` grows to
256 px (power of two). `farm.png` has four strain slots; the old Gambler's Gold slot
becomes Lightning Kush. `--check` and `tests/test_make_herbs.py` fail when a generated file
is out of date, or when `DefineSeeds` stops being the food crops followed by `DefineHerbs()`.

**Found while testing: the materials grid's 16 cells.** farming registers a seed cell and a
harvest cell per seed in hwplib's `HWP::Materials` section b. The gui had cells b0-b15, so the
17th and 18th providers (Saint's Sage's and Lightning Kush's harvest) would have had no cell,
and nothing said so. Section b now has 24 cells. They are 24 px wide, so 9 fit across
((217 - 24) / 23 + 1), and the seeds sit over their harvests as before.
`HWPMaterialsWidget` logs `materials section <s>: N providers, M cells` once when a section
outgrows its gui (`HWP::Materials::Count`, new).

**Measured** (`fix-farming-lightning-kush`, 20261029-003913):
- A puff sets `hwp_herb` to `hwp_herb_lightning_kush`.
- gamelab-hands `dmgmuls`: lightning 1.0 -> 1.2, fire 1.0 -> 1.0.
- A wild Lightning Kush plot spawns (`hwp farm wild lightning_kush`).
- All 18 Plants & Herbs cells show at 24 px.
- The self-check reads `9 seeds, 4 herb buffs, 40 joint items`.

**Seen on the way.** plan-farming-a fails three checks, the same ones on origin/main
(20261029-004641) and here (20261029-004133):
- `s2_sprouts_whole_groove`: the bot's hold-to-walk never reaches the groove's plots.
- `s8_water_drops`: no drops logged.
- `s7_joint_puffs`: the fifth puff isn't counted before the bot reads it.

## 2026-10-29: guns on any class (issues #16, #29)

Issue #16 asked for a Ranger with a pistol and a hand crossbow; #29 said guns don't work off
the Firearms Specialist. The cause is the same. A gun's attack fires only while the clip stack
holds rounds (`attacks_firearms.sval`, `buff stacks clip ge 1`). Each gun gives the clip its
size through a marker buff, for any class. But filling it on spawn (`UpdateFill`), the reload
on an empty trigger (`UpdateEmptyTrigger`), the magazine (`MagazineShot`, `UpdateMagazine`),
the aim hold and reload sounds (`UpdateCombat`, `PreRenderCombat`) and the pose (`UpdatePose`)
all asked `IsFirearms(rec)`, the class.

Measured on the town-ranger fixture, pistol plus `offhand_crossbow_01` (20261029-005234):
- The Ranger's clip stayed at 0, so the pistol never fired.
- The hand crossbow fired.
- A Specialist with the same gear spent 5 rounds.

Now those ask `UsesGuns(rec)`: the class, or a gun (tag `hwp_firearm`) in either hand
(`HoldsGun`). Taking a gun up counts as a change for the fill, like a class change. The class
keeps its skills, start ranks and the shops' gun stock.

`fix-firearms-ranger-offhand` (20261029-013722; its pf run -013915):
- no clip without a gun;
- the clip fills to 10 in town and is full on floor 1;
- the pistol hurts a breakable target dummy and spends rounds;
- the crossbow hurts it and spends none;
- `hwp firearms empty` and a trigger pull reload it.

**Seen on the way: a bot's gun misses unless the cursor is on the target's body.** A gun aims
from the point its round is drawn at, `AIM_HEIGHT` (11) px above the feet, toward the cursor
(`Combat.as AimAtCursor`). So the round's collision line ends 11 px below the cursor. A cursor on
a target's feet makes a sideways shot pass under it: with a dummy at (60, 0) the gun read 10 deg
and the dummy took 0 (20261029-010935), while a shot from above or below hit. A player puts the
crosshair on the body and hits. The bot now puts the cursor 11 px above the target's feet: 5 of 5
runs hit at 0, 45 and 135 deg (20261029-013722 to -013954). Two other things read as "no damage"
on the way:
- A bandit brute's `BlockSkill` blocks a front hit 1 in 4 for 30 physical, more than a pistol
  round does (24), so a blocked burst reads 0. The crossbow's bolt gets through.
- A bandit hunter walks out of the line of fire.

The bot shoots a breakable target dummy. Bots that fire guns with `input` alone and no `cursor`
miss since the cursor aim came in (5167447, 2026-10-25), as 2026-10-26 noted for the bench:
`qa-firearms-magazine-edges` and `-continuity` (actual damage 0 on the dummy) and bench-smoke's
pierce check (0 at every distance, 20261029-010334). The gun damage itself is fine; those bots
need a `cursor` on the target's body.

## 2026-10-29: two suffixes, two prefixes (issue #17, `affixes`)

Issue #17 asked for items with two prefixes and two suffixes; it has no body, so the shape is
ours. How vanilla builds an item's mods (`scripts/Items/EquipmentGenerator.as`,
`GenerateItemMods`):
- `EquipmentModifiersPerQuality`: Common 0, Uncommon 1, Rare 2, Epic 3, Legendary 4, but
  `Item.Finalize` clears a Legendary's mods, so it has none.
- Mod n is drawn from the pool of quality `IndexToQuality(n + 2)`: n = 0 the common/uncommon
  stat pool (28 mods, each with a prefix and a suffix name), n = 1 the rare pool (58, every one
  suffix-only), n = 2 the epic pool (27, every one prefix-only).
- So a Rare item is a stat mod and a suffix, an Epic one a stat mod, a suffix and a prefix. The
  name takes one prefix and one suffix.
- `GetAllPossibleItemModifiers(base, quality, ilvl, current, tags)` filters by item level, slot
  tags and exclusive groups against `current`, but not exact duplicates.
- `Item.Save` and `LoadItem` write and read any number of mods; `Item.IsValid()` is unused, so
  an item with five mods loads and is never rejected.

What `affixes` does: after a call that rolled a mod (the generator also runs on items that
already have theirs), the rare tier and the epic tier each roll a second mod at
`affixes.chance` (25)%, drawn from the same pool by the same rarity weights, minus mods the
item has and minus skill mods when the item has a skill already. Names stay vanilla.

`mod-affixes` (20261029-020409):
- 400 Epic at ilvl 30: 107 second suffixes, 101 second prefixes; 400 Rare: 100 suffixes, 0
  prefixes. No duplicate, no tier over two, no item with two skills.
- At 100%, 175 Epic at ilvl 1 (some slots have no Epic base at level 1) all get both.
- Off: 3 mods at most.
- `give`: a Vengeful Leather Jerkin with 5 mods; the tooltip lists them. After `gl save` and a
  restart it still has 2 suffixes and 2 prefixes.
- The log is clean.

**Seen on the way: mod-all had fallen behind.** `mod-all`, the gate that loads every content
mod loose side by side, keeps its mod list by hand. It lacked `petrooms` (since 2026-10-28)
and would have lacked `affixes`. Both are in now (20261029-020849), and
`tests/test_mod_all.py` fails when a mod in packages.json is missing from it. `pkg-all` fails
on main with 1203 resource hash conflicts and a HWP-campaign stamp from another build. That is
the subscribed Workshop copy of All loading beside the local one, which PR #40 fixes;
`pkg-dungeon`, which carries `affixes`, passes (20261029-020719).

## 2026-10-29: Shift+Click and Ctrl+Click at the Attribute Trainer (issue #22, `attrclick`)

Attribute points are placed at the Attribute Trainer only. The Character menu once had "add"
buttons, but their `OnFunc` branch is commented out (`GUI/PlayerMenu/Character.as`). The trainer,
`npc_attrib_trainer.unit`, is an `AttributeAssignerShopContent`
(`Town/AttributeAssignerShopContent.as`):
- A click on a stat button (widget id `strength`, `dexterity`, `intelligence`, `focus`,
  `vitality`; func `buy`) runs `ShopWindow.OnFunc`, then `Buy("assign")`.
- `Buy` adds 1 to `pickedStr`/`Dex`/`Int`/`Foc`/`Vit`, then calls `SyncStatPoints` and
  `RefreshModifiers`.
- `AttributeAssignerWindow.Update` repeats `Buy` while the button is held: first after 800 ms,
  then each gap is 0.6x the last plus 15 ms.

Scripts read keys with `Platform::IsKeyDown(ControllerType::Keyboard, 0, sc)`, using SDL
scancodes: Left Ctrl 224, Left Shift 225, Right Ctrl 228, Right Shift 229. devarena's Ctrl+Z
already works this way. `GetInput().UsingGamepad` tells a gamepad apart.

`attrclick` swaps the class (`HWPAttributeAssignerShopContent`). Its `Buy` adds
min(20 with Shift or 5 with Ctrl, the points left) at once, with one sync; a plain click goes to
vanilla. Its window shows the amount as each stat's cost and appends "Shift 20, Ctrl 5" to the
points line.

`mod-attrclick` (20261029-021911):
- With 50 points, a plain click placed 1, Shift 20, Ctrl 5, and Shift 20 again.
- Shift with 4 left placed 4, and a click with none left placed nothing.
- Off, Shift placed 1.
- The shots show the costs at 20 and at 4.

The clicks are tested with the modifier forced (`hwp attrclick force`), since a step can't hold
a key while it clicks. The real keys are tested on their own: the window logs "a click places N
now" when the amount changes, and the harness `key` step holds a key in the lab window.
- Left Ctrl held for 1 s gave 5, and 1 again when let go (20261029-023935).
- Left Shift held the same way never registered (20261029-023743), though it goes through the
  same path. The likely cause is SDL2's Windows event pump: it releases a Shift key that
  `GetKeyState` doesn't report held, a guard against the lost key-up when both Shifts are down.
  A posted key never sets `GetKeyState`.

So GameLab can't hold Shift, and Shift+Click needs a hands-on try. It reads scancodes 225 / 229
through the same `HWP::Options::KeyDown` as Ctrl's 224 / 228.

## 2026-10-29: the General Merchant's tabs on a controller (issue #23); GameLab `menubutton`

The General Merchant (`keys`, `HWPMerchantWindow`) has a Keys & Bags / Trinkets tab row, a
`menutabgroup` whose tabs call `hwp-tab keys|trinkets` on a click. Nothing read the gamepad, so
a controller player could never reach the Trinkets tab. Vanilla windows with tabs read
`menuInput.MenuPreviousTab` / `MenuNextTab` in `Update`: the player menu, the stash (and
`MenuPreviousSubTab` / `MenuNextSubTab` for an inner row). They show the bindings with
`binding-display` widgets, refreshed in `RefreshKeybinds`. The merchant now does the same. With
two tabs, either binding goes to the other tab. On a keyboard MenuNextTab is Tab and
MenuPreviousTab has no key, so only "TAB" shows, on the right.

Of HammerwatchPlus's own windows, this was the only tab row without the bindings. The
Modifications page, the character menu (droptrade), the class picker and the run-start screen
already read the sub-tab bindings for their rows.

**GameLab could not press a menu button.** `gl input` writes GameInput (move, aim, use,
attacks, skills), and windows read MenuInput. The new verb `menubutton <name> [pad]` writes one
into MenuInput from the hands module's UpdateFrame: down for one frame, let go the next,
cleared the one after. Two findings on the way:
- The engine does not clear a written `Pressed`. A press written once and left in place was read
  every frame, so the tab flipped about 30 times a second (20261029-022658).
- A shop list buys when Forward is let go (`ScrollbarWidget.Update`: `Released`). With the
  mouse in use it buys the entry under the pointer, so a press only buys the selected entry when
  `gameInput.UsingGamepad` is set. `pad` sets it for the press.

`fix-merchant-controller-tabs` (20261029-023241):
- next tab goes to Trinkets (6), next tab wraps to Keys (5), previous tab goes to Trinkets;
- A buys the selected trinket (6 to 5);
- the real Tab key goes to Keys and back;
- a mouse click on Keys still works;
- the log is clean.

## 2026-10-29: mod version mismatch notices (issue #24)

The issue (from NoahFrank) has a title and no body: "Detailed notice when there are Mod Version
Mismatches". Two notices could be meant, and both said too little:
- **The join dialog.** `CanJoinLobby` (`GUI/WindowMainMenu.as`) refuses a lobby whose
  `mods-hash` differs from `Resources::GetModHash()`, and lists the mods missing on either side
  by id. With the same ids and different contents, both lists are empty and the dialog says only
  "Join failed becxause of mismatched mods." (the typo is the game's). That dialog runs in the
  menu script, which loads base scripts and resources only, so no mod can change it (the
  2026-10-16 menu notes). `GetModHash()` reads 0 from mod code, at boot and in town, in the lab.
- **Players getting in anyway.** The user's log of 2026-10-28 20:47 settles which case happens.
  The user joined a host, and the game let them in. Then four HWP events arrived with no handler:
  `[HWP:net] no handler for event id -415441014 (module version mismatch between players?)`.
  Hashed against the repo's event names, they are `hwp.luck.floor`, `roulette.state`,
  `objectives.opened` and `keys.trapped`. Those were added on 2026-10-26 (b03360e, bcd12bc). The
  user's install had per-module `HWP-*` packages from before that, and the host had a newer build
  with the same mod ids. So the join check doesn't compare contents (or not these), and the only
  sign of the mismatch was an error in the log.

What changed:
- `tools/build.py` `update_id()` is the last commit's date and short hash, with `+` for
  uncommitted tracked changes. Every package's generated check module now calls
  `HWP::Builds::Package(name, update, stamp, HWP::LIB_STAMP)` and logs
  `package HWP-<id>, library <stamp>, update <update>`.
- `HWP::Builds::Tell` replaces `Packages::Tell` in town. It names each odd package's update and
  whether it is older than the running library's, and folds in packages from before stamps
  (`Packages::g_mismatched`).
- A client's first gameplay tick in town sends `builds.report` (its packages, one
  `name=update` per line). The host compares them and answers `builds.answer` with its own, and
  each side gets a chat line: `<who> runs another HammerwatchPlus update than you ...: HWP-qol:
  yours 2026-10-28 (3b40f37), theirs 2026-10-01 (0000000). Theirs are older: <who> should
  update ...`. Matching packages are grouped. A package only one side has reads "not enabled".
- A side silent for 45 s in town is named as older (`hwp.builds.silent`). That covers a host
  that never answers, or a client in `g_players` that never reports. It is the case for anyone
  on an update from before this one.
- `hwp version` ends with each update and its packages, the running library's first. The
  Workshop `changenote.txt` shows the same update, and warns when the tree has uncommitted
  changes.

Mixing with older packages. The game keeps the first copy of each path, so a newer package can
run on an older library. `Builds.as` is a path the older packages don't have, so it always
comes from a newer one, and the new check modules can call it. It calls only what the published
library already has. Measured in pkg-all (20261029-025844), where the published Workshop All
(library 19c76653f770) shadows the local build:
- everything compiled;
- the old `CoreModule.as` won and showed the old one-line notice;
- the local campaign check, which calls `HWP::Builds::Package`, ran.

pkg-all still fails there, for the known shadowing reason (PR #40).

Tests:
- `fix-mod-version-notice` (20261029-030319). One lab game stands in for two: a host's request
  runs locally, and `hwp builds fake` reads every report and answer as if the other side ran
  that. It covers the same updates (no notice), an older and a newer other side, a package only
  they have, and a silent host and client (`fake silent` waits 3 s).
- `pkg-mismatch` (20261029-030004) now carries a stamped older package (`HWP-stampnew`,
  `gamelab-stampfake/CheckNew.as`) beside the unstamped one. The town line reads: "The library
  running is from 2026-10-28 (3b40f37+); HWP-stampnew 2026-10-01 (0000000), older;
  HWP-stampfake an update from before update stamps, older."
- `tests/test_builds.py` locks the `Package` and `Mismatch` signatures.

Not tested: two real machines. The lab can't run a second game. The real path differs from the
loopback only in going through `HWPRequest` / `HWPEvent` like every other `HWP::Net` call, and
in the host's `g_players` loop.

**Seen on the way.** The same client log has hundreds of
`(PlayerActiveSkillDeactivate -> GetPlayerSkill) Couldn't find active skill with ID 2135001574
for peer 2` errors, and `Clients are not allowed to destroy netsynced unit` errors for
caltrops, frosted ground, glyphs and guard patrols. They may come from the same mismatch (a
skill one side has and the other doesn't). If they show again between matching updates, they
are a co-op bug of their own.

## 2026-10-29: objectives vault art and lever icons (issue #26)

The issue (from ryan-bower): "Floors in bonus rooms that are locked by buttons have weird plain
floor instead of using the floor art of that floor. also the buttons shouldnt have an icon on
the map revealing them. but add a architect option for that".

What the vault looked like (look run 20261029-030752, keep_1, the lights off): the room sat in
the dark fill of the wall block it was carved from. It had no walls and no floor texture, only
its chests and door. The cause is in how the cells were marked, not in the art:
- `vault_s.pfb` carries units only (door, chests). Its cells were `ReserveWall` (02) for the
  ring and `ReserveFloor` (03) inside. `ExecutePrefabCommands` makes those Wall and Floor and
  **consumed**, and nothing frees them.
- `DungeonInstanceBrush.Build` skips consumed cells. Its wall loop draws no wall units for them,
  and `SpreadSpots`, `DrawWallTrim` and `SpreadUnits` skip them. Only `FillAll` reaches them,
  hence a bare floor. On the keep even that didn't show. The room had no walls of its own, and
  the dark `__color_*` blocks of the Nothing cells around it (each drawn up to 2.5 cells north
  of its cell) are the likely cover; not measured cell by cell.
- Vanilla uses Reserve* only for prefabs that bring their own tiles and walls. Rooms made from
  the cells use `PlaceWall` (05) / `PlaceFloor` (06): consumed through the generation commands,
  then `ConvertPlaceGrid` (from `LoadBaseBrushTiles`, the first thing `Build` does) turns them
  into plain unconsumed Wall and Floor before anything paints. The puzzles module's forced
  rooms are vanilla prefabs with their own art, so they never showed this.

What changed:
- The vault and both lever patches are `PlaceWall` / `PlaceFloor`, and the carved corridor
  cells are `PlaceFloor`.
- `HWPObjectivePainter` goes last on every indoor brush's painting list. It consumes the
  floor cells again after the painters (the wall loop, the breakables and the enemy spots
  come after it), so no enemy spot lands in a vault. It logs `painted: N floor cell(s) of M,
  ring W wall cell(s) of 28, switches hidden|marked on <level>`.
- The levers' idle scene has no `info_poi` icon, like vanilla's `button_lever.unit`. A
  `marked` scene adds it, chosen on every machine when the run has the Architect alteration
  `hwp_objectives_marked_switches` ("Marked Switches", 1000 gold and 5 wood,
  `objectives_architect.sval`; vanilla's picker lists every MissionBuff of set `architect`).
  The vault door keeps its icon.

Tests:
- `fix-objectives-vault-art` (20261029-031927) covers keep_1 and temple_1:
  - 64 of 64 and 140 of 140 floor cells painted as Floor, and 28 of 28 ring cells as free
    walls;
  - `switch units: 2, on the map: 0`;
  - shots show stone floor, the theme's walls and a torch inside the vault;
  - with `hwp architect try hwp_objectives_marked_switches`, a keep floor says `switches
    marked`, `on the map: 2`.
- `fix-objectives` (20261029-032014) still passes. The sealed corridor (9 cells long this
  time) now reaches 38 of 70 cells in `gl reachmap`, where it answered empty before. With the
  door open it still answers empty (the README's known limit).

On the way:
- `gamelab/fixtures/mission-ranger.json` no longer reads back `player.maxDashes 1`. The rare
  starting boots re-roll on a fixture rebuild, and one rebuild (cache 7d8b33f1) rolled a dash,
  which failed fix-objectives on main before any change.

Same pattern, not changed:
- `puzzles` `puzzle_constellation.pfb` (forest and heaven floors) reserves a 10x14 patch with
  `ReserveFloor`. `ForestBrush` paints only its painting list, which skips consumed cells, so
  the Constellation likely stands on undecorated grass. `ForestBrush.Build` doesn't call
  `ConvertPlaceGrid`, so the Place commands alone wouldn't help there. A painter first on the
  list that frees the cells would.
- The `campaign` traps reserve one cell each, or a row of three.

## 2026-10-29: levers that did nothing (issue #27)

The issue (from ryan-bower): "sometimes buttosn that dont work on floors, and there arent even
anything to open". The lever takes the use, no vault opens and the way down stays as it was.

The cause is the preload context, not the lever:
- `MissionGameMode` generates the next floor ahead while the party is on the floor above
  (`Generate` in the "mission-level-preload" context; every script log line from it is tagged
  `[preload]`). Taking the exit loads that floor whole into the main context: its units come
  along, its script globals don't.
- `objectives` kept the vaults, their levers and the exit switch in globals filled during
  generation (`HWPObjectiveSpawn`). On a preloaded floor the main context's records were the
  ones `ClearFloor` left: no vault, no exit switch. `HostSwitchUsed` looks the lever up by
  position, found nothing, and did nothing. And with no exit switch recorded, Start never
  sealed the exits.
- Only the first floor of a run is generated in the main context, so "sometimes" is "every
  floor but the first".

Evidence:
- The user's co-op session (client side, `logs/HWR2.exe_2026-10-28_21-24-45.log` in the game
  folder): 29 of the 30 `state from host` lines say `0 vault(s), 0 open, exit switch none`; one
  says `1 vault(s), 0 open, exit switch sealed`.
- Repro, lab run 20261029-032640 (before the fix): `[preload] ... placed 1 vault(s), exit
  switch yes on keep_2`, then on keep_2 `start: 0 vault(s), exit switch none, 1 door unit(s),
  2 switch unit(s)`. The units were there, the records weren't.

What changed:
- `g_generatedHere` is set by the generation command and cleared with the floor. At Start, a
  host whose context didn't generate the floor runs `AdoptFromUnits`: each door unit becomes a
  vault (the room's corner is the door minus `Gen::DOOR_IN_PFB`, the size from the vault
  prefab def), each vault takes the farthest lever left (generation puts a lever as far from
  its vault as it can), the exit-kind lever is the exit switch, and a used lever or open door
  counts as opened. A floor loaded from a save takes the same path.
- A client's exit seal retries for 3 s like the host's. The host's state can arrive before the
  keep's exit part fabricates, and one client floor in the user's log logged `exits sealed: 0`.
  Not measured in the lab (one machine).

Tests:
- `fix-objectives-preloaded` (20261029-032850, 20261029-033031; pkgfeat 20261029-033103):
  keep_1, then `cht_finish_level` onto the preloaded keep_2. It logs `floor not generated here
  (preloaded or from a save): 1 vault(s) and exit switch yes at 424,-568 taken from the units,
  vault 0 door 416,-624 switch -424,568`, then `start: 1 vault(s), exit switch sealed` and
  `exits sealed: 1`. The vault lever logs `vault 0 opened by Pilot` (both door units found)
  and the exit lever `exits open: 1`.
- `fix-objectives` (20261029-032954) still passes.

The larger issue: any module that keeps state from a generation hook loses it on every
preloaded floor. Checked the others:
- `campaign` teleporters pick their pair when used, so they work on preloaded floors.
- `luck` and `puzzles` only log during generation; nothing is read back at play time.
A module that needs generation state at play time must put it in the units (or read it back
from them), not in script globals.

On the way:
- `gamelab/fixtures/mission-ranger.json` no longer reads back `player.maxDashes 1` (the same
  change as on issue #26's branch): a fixture rebuild can roll starting boots with a dash.

## 2026-10-29: class skill buffs missing from the buff bar (issue #28)

The issue: "Warcry does not show on buff bar when effect by it".

Why: `HUD.ShowBuffIcon` (GUI/HUD/HUD.as:471) returns before making a widget when
`buff.GetBuffIcon()` is null, and an `ActorBuff`'s icon is its def's `m_hud`, read from a `hud`
sprite array (ActorBuffDef.as:211). War Cry's `warcry_1`..`warcry_5`
(players/warrior/buffs_warrior.sval) have no `hud`, and only the commented-out `icon` line.

The larger issue: of the buff files in `players/*/buffs_*.sval`, only `buffs_shared.sval`
has `hud` arrays (3 of them), and none of the class buff files has any. Even `fuel_the_flames`, which has a
name and description, has no icon. A survey of every buff path a skill references (vanilla
and HWP), keeping the timed, non-debuff buffs of skills in the current class trees, found 13
families that a player would want to see. (`pal_zealous_onslaught`, a Paladin skill in no class
tree, is left out.)

What changed (`bufftips`):
- `ApplySkillIcons` runs when the module is made (every level) and on a `bufftips.skill_icons`
  change. For each path in `SkillBuffs.as` it takes the cached def (`LoadActorBuff`, one per
  path hash, which the skills share) and sets `m_hud` to a `ScriptSprite(texture, vec4)` cut
  from `gui/hwp/bufftips/icons.png`. It fills `m_name` and `m_description` only when they are
  empty. A def that already has `m_hud` keeps it, so a game update that adds icons wins. Off
  takes back only the icons it gave.
- The icons are the middle 14x14 of each skill's own 24x24 icon, cut rather than scaled
  (`tools/generate/make_bufftips_icons.py`). Cleansing Touch shares Lay on Hands' icon with
  Invigorating Touch and gets a pale tint.
- Each machine patches its own defs. A War Cry from another player applies the same def, so
  the ally's bar shows it. Co-op is not tried in the lab (one machine).

Tests:
- `fix-bufftips-skill-icons` (20261029-034642; pkgfeat 20261029-034800): a fresh Warrior
  learns and casts War Cry (`gl castat`). `gl buffs`: the 8000 ms buff has `hud` and a shown
  widget. `gl buffbar`: "War Cry", "Faster weapon and movement speed.". Hovering logs `tip: War
  Cry`, and the shot shows "7s left / War Cry". `bufftips.skill_icons 0` logs `off: 0 of 31`,
  and the next cast has no icon; `1` brings it back. The other 12 families, given with `gl
  givebuff`, show 13 named, described icons in vanilla's round frames (shot
  `skill-buffs-bar`).
- `mod-bufftips` (20261029-034848) and `plan-ui-a` (20261029-034903, the tooltip sections,
  including "vanilla debuffs have no icon") still pass.

Same gap, not changed:
- The `trinkets` HoH1 buffs (`buffs_trinkets_hoh1.sval`: Cape of Withdrawal, Greaves, Mortar
  and Pestle, Apothecary's Tonic, Elven Ruby) have names and descriptions but no `hud`. Their
  item art is imported from the player's own HoH1 install (16x16 cells,
  `icons_trinkets_hoh1.png`, not shipped), so an icon would have to be cut from that sheet at
  runtime.
- Status debuffs on the player (stun, slow and so on) have no `hud` in vanilla either. The game
  shows those over the head, and `plan-ui-a` checks that they stay off the bar.

## 2026-10-29: traps on one map (issue #30)

The issue: "There are a bunch of spike traps added around the map, but on every level.
restrict it to just one map that makes thematic sense".

Two causes:
- `Traps::Install` adds the `HWPTrapSpawn` command to every indoor `DungeonGenerator`, so
  every map got traps.
- The spikes: `Run` placed all of a floor's traps in one `PrefabPlacement.PlacePrefabs(set,
  want, 1.0, 100)` call. `PlacePrefabs` (Generators/PrefabPlacement.as:10) rolls one type
  (`MissionPrefabDef::RollIndex`), places up to `max(typeMinLimit, numFound / max(2,
  remaining) / 3.5 * boost)` of it, and only then rolls another. With a limit of 100 the first
  type takes as many as it can. `spikes_1` has no `max-num`, so when it came up first it took
  the whole floor; the other types stop at their `max-num` (4, Confusion 3) through
  `CanGet()`. A lab Crypt floor before the change: 20 of 20 `spikes_1`.

What changed (`campaign`, `Traps.as`):
- `campaign.trap_map` (0 Crypt, 1 Bandit Keep, 2 Dark Citadel, 3 Spider Caves, 4 every map;
  default Crypt). The mission comes from `cast<MissionGameModeBase>(g_gameMode).m_missionLevel
  .m_mission.m_id`, which is set during generation, the preload context included. The
  Forsaken Tower (`hwp_forsaken_tower`, `hwp_forsaken_tower_hoh1`) always gets traps. The
  teleporter is still placed on every floor. The `traps: placed` line names the mission and,
  off the map, `not a trap map`.
- One `PlacePrefabs(set, 1, 1.0, 1)` per trap, stopping when a call places none. Each roll
  is among the types `CanGet()` still allows; the per-type counts are per generation
  (`g_genNumId`), so they hold across calls. A rolled type with no fit is dropped and the
  next one rolled inside the call, so 0 means nothing fits. Vanilla's spacing between prefabs
  of one type (the `found` pruning) is per call, so two traps of a type can now be closer;
  the grid commands still keep them from overlapping.
- `traps: kinds ...` logs how many of each prefab (from the points of interest added).

Larger issue: vanilla's own `DungeonGenerationCommands` place sets the same way (type-min-limit
defaults to 100), which suits sets of rooms, not a set meant as a mix. Any set where
one type has no `max-num` floods the same way. The HoH1 generator ports (`HoH1Gen`) use their
own placer.

Tests:
- `fix-campaign-trap-map` (20261029-035951; pkgfeat 20261029-040022): Bandit Keep floor 0
  places 0/0 (`not a trap map: campaign.trap_map is crypt`) and no glyph, while its
  teleporter is placed; Crypt floor 0 places 19/19, `kinds fire_1 2, spikes_row 4,
  glyph_confusion_1 3, spikes_1 3, glyph_dart_1 4, glyph_bomb_1 3`; the Forsaken Tower floor 0
  19/19 with all six kinds; `hwp set campaign.trap_map 4` and the Bandit Keep gets 15/15.
  The bot fails on fewer than 3 kinds (from 10 traps) or a kind over its max-num.
- `fix-campaign-traps` (20261029-040156) and `mod-campaign` (20261029-040228) pass.
  `fix-campaign-traps` failed once (20261029-040051) and once before this change (pkgfeat,
  20261027-033114) on "the same spot on a second use": the game logged both uses landing
  on the same destination, but the player stood 13 and 16 px off a second later (enemies
  at the spot). The bot now checks the logged destination of both uses and that the player
  stands within 48 px of it.

## 2026-10-29: Mm-hmm! from the wearer, whole (issue #31)

The issue: "mmhmm should play in it's entirety before repeating. and it should be the female
"mmhmm!" from the village. and should play from the player's body, not globally for everyone".

Why:
- The crit voice was the modifier's own `PlaySound` effect with `2d` true and no cooldown
  (TriggerEffect `timeout` 0). Every crit started another instance at full volume on every
  machine. The moments played `PlaySound2D` too.
- Larger issue: the module had no idea of a voice in progress. Anything that can fire faster
  than the sound lasts (crit bursts, multi-hit skills, a moment on the same frame as a crit)
  overlapped it, and nothing tied it to a player.

What changed (`mmhmm`):
- One `HWP::MmHmm::Voice(unit, why)` for every voice: `PlaySound3D(snd, unit)` on the wearer,
  held back while that wearer's last voice is under `VOICE_MS` (500 ms) old. The crit
  trigger's effect is a new `HWPMmHmmVoice : IEffect`. The TriggerEffect is net-synced, so
  every machine runs it with the wearer, or their husk, as `owner`. A moment's `mmhmm.say`
  broadcast carries the reporting peer, and each machine voices it from that peer's player.
- `SoundInstance` has no "is playing" or length (the API strings list Play, PlayTracked, Stop,
  SetPosition, SetVolume, SetParameter, SetPaused, SetLooped, SetTimelinePosition), so the gate
  is a time measured from the takes.
- The voice: the female village NPCs use `female_1`..`female_4` (`actors/npcs/town/*.unit`);
  `female_5`..`female_10` are only in `players/voices.sval`. Every `interact_female_*` take
  was rendered offline (`tools/art/audio_pick/fmod.py`, 16 plays each) and measured: share of
  energy under 500 Hz (a closed-mouth hum keeps most of it there), voicing, and the pitch
  contour. `interact_female_2` (Equipment Buyer, Enchanter, Mystic, farmer woman, Alice) has
  two takes, both fully voiced and nasal (0.69 and 0.70 under 500 Hz, centroids 877 and 985
  Hz). The 0.37 s take is two voiced parts with a gap, the second higher and then falling:
  "mm-HMM!". The 0.28 s take is one falling hum. The Material Trader's `interact_male_8`
  measures alike (0.79, 0.83). The other women's events mix a hum with open-vowel takes.
  Picked by measurement, not by ear; a script cannot choose the take (FMOD picks one per
  play).

Tests:
- `mod-mmhmm` (20261029-041026): 4 crits with the hat log 4 `voice: crit from
  players/player.unit`; `hwp mmhmm voice 5` plays 1 of 5, logged at 1984,598 where the player
  stands, and 0.7 s later 1 of 1; every moment (last orb, well, secret room, Ace chest,
  trinket set) logs `voice: <why> from players/player.unit`; the old checks pass.
  `mod-settings-off` (20261029-041247) passes.
- GameLab is muted and solo: the sound itself, its 3D falloff, and another player hearing
  it from the wearer are not measured.

## 2026-10-29: fishing harder, several hits to land (issue #32)

The issue: "fishing needs to be harder. multiple hits to win?"

Why it was easy: a bite was one timed press, and every knob made it easier. The marker counts
as soon as it touches the zone (any overlap with its 3 px). Rods widen the zone 20 % and slow
the marker 10 % a tier, so the Captain's Rod makes a 3-star zone 16 px at 0.24 px/ms. Luck
only changes which fish bites. The larger issue: one press can only be tuned by zone width
and speed, and both hit a floor. A 10 px zone with a marker moving 11 px per ~33 ms tick
(the 3-star fish) is already at the edge of hittable. Reel (`HWPFishingMenu.Reel`) reads
`m_markerPos` as the last game tick left it, so a faster marker can step over the zone and
make a press impossible on some passes. So difficulty has to come from more decisions, not
from a faster bar.

What changed (`fishing`, `FishingModule.as`):
- `REEL_HITS` 2 / 2 / 3 / 4 hits by fish tier (`HitsNeeded`; `fishing.reel_hits` 1-4 overrides,
  1 = before). A hit short of the count calls `Fight`: the zone jumps to a random spot at
  least `HIT_ZONE_GAP` 24 px clear of the marker (no free hit on the next frame), the speed
  multiplier goes up x1.15 and the bite window restarts. A miss or a timeout at any hit loses
  the fish.
- `MarkerSpeed` = max(base, min(base x multiplier, 0.9 x (zone + marker) / 33 ms)). The speed-up
  never lets one tick's step pass what the zone can catch, and never slows a fish below its
  vanilla speed. The 3-star fish is capped at x1.04 (rod 1); a 2-star fish gets x1.15 then
  x1.32.
- The marker widget's offset now follows the marker every tick, even while Draw paints it
  (it was only placed when the widget was the visible fallback), so GameLab can read it.
- Status: "Bite! Reel when the marker is in the green, N times.", then "It's fighting! H of N".
  Logs: `reel: hit H of N (tier T), zone to X, marker xM`, `reel: landed|missed|too slow at
  hit H of N (tier T)`.

GameLab: `gl sweepclick` used to integrate the marker itself from the moment the zone
appeared and click once. That can't follow a zone that moves or a marker that speeds up.
It takes an optional marker widget id (it reads the real position, clicks every hit until
the zone closes, and reports `clicks`) and `missAt` (that click is made outside the zone).
`plan_fishing.reel` passes `marker`, so every fishing bot reels the whole bite.

Tests:
- `fix-fishing-reel-hits` (20261029-042427; pkgfeat 043617): tier 4 landed on click 4
  (Abyssal Eel, x1.04 each hit), tier 1 on 2, tier 3 on 3 (x1.15, x1.32, zone 142 -> 11 ->
  142); a miss at the 2nd of 3 logs `missed at hit 2 of 3` and "It fought free and got
  away."; `fishing.reel_hits 1` lands a 3-star on one click.
- Regressions with every bot reeling the whole bite: plan-fishing-a (042549), mod-fishing-spots
  (042724), fix-fishing-personal-loot (043201), fix-fishing-keys (043400), fix-fishing-smooth
  (043512), fix-fishing-starter-rod (043552).

## 2026-10-29: one boss recap per encounter, not per boss unit (issue #33)

The issue: "the snakes boss shows the boss dam recap after one of the snakes dies constantly.
probably happens with all bosses with mult guys"

The snakes are the Serpents of Demise (dark_citadel `courts_boss`, `levels/boss_bone_serpent.lvl`).
The level places four `boss_serpent.unit` (behavior `TransferDamageActor`, 1,000,000 hp, tag
`boss`). `SetDamageTransfer` points each one's `m_transferTarget` at one `boss_serpent_health.unit`
(70,000 hp, not targetable, with the `bossbar` ".boss.serpents"). `BossStart` (a `ScriptLink`) starts
the fight. The larger issue: `BossRecap.as` keyed a fight to the boss unit hit, so every
boss-tagged unit was its own fight and showed its own recap when it died. Other vanilla fights
have the same shape:
- the Bandit Lord's `boss_bandit_mirror` images (boss-tagged, 1,800 hp, no bar);
- the Harbingers (caster and heavy, transferring to `boss_harbingers_health`);
- Dace Arden's spawned `bell_ghost_shooter` ghosts;
- the four totem poles (a bar each).

Why "constantly": the Serpent's body is a trail of `bone_serpent_segment` units (behavior
`BossWormSegment`, an `EnemyOwnedActor`), which are tagged `boss`, untargetable and `no-buffs`.
Each has a `ttl` of 4000 ms and dies (`OnDeath`) when it runs out. Shots that hit the body hit a
segment, which passes the damage to its head (`m_transferTarget` = owner). So every segment a
player had hit started a fight and showed a recap 4 s later. The damage taken was also added to
every open fight, so it was counted twice with two bosses up.

Vanilla's own notion of the encounter is the HUD's boss bar:
- `CompositeActorBehavior`'s constructor calls `HUD.AddBossBar` for a unit with a `bossbar`.
- `HUDBossBar` stacks one `BossBarWidget` per actor in `m_barList`, newest first.
- `IsDefeated()` = actor dead or unit destroyed.
- The HUD shows the first bar's name (`m_bossName`), animates the frame away once every bar is
  defeated, then clears the list.

What changed (`deathrecap`, `BossRecap.as`):
- **One `BossFight` per machine (`g_fight`)**, with members (`BossMember`: unit, name, its own
  affliction pool count).
  - A hit on any boss-tagged actor joins it: `boss fight <name>: <unit name> (unit N) joins, K units hit`.
  - A member going down logs `... down, A hit units alive, B boss bars up`.
  - The fight ends when no member is alive and `BarsUp` finds no undefeated bar.
- **Name**: the HUD's boss name (`m_bossName.m_str`, so "Bandit Lord", not "Boss Bandit") when a
  bar is up, else `BossName` of the first unit hit. It is adopted later if a bar comes up after
  the first hit.
- **Members that go down leave the list** (the fight counts `unitsHit` / `unitsDown`), so the
  expiring segments don't pile up. The joins / down lines stop after `BOSS_LOG_UNITS` (12).
- **Damage taken** goes to the one fight.
- **Gathering**: the host gathers reports by fight name instead of unit id, because each machine
  may have hit different units while the bar's name is the same everywhere. The report adds `units`.
- **Known limit**: a bar already up for an unfought boss elsewhere on the floor keeps a
  bar-less boss's fight open until that boss falls. No vanilla boss floor does that, because
  boss bars appear when the boss is made.

GameLab:
- `gl kill <radius> id:<unitId> [me]` kills one unit.
- New `fix_recaps` sections `multi` and `serpents`.
- `serpents` loads `gl mission dark_citadel 18`, runs `gl wsexec ScriptLink BossStart`, finds
  the serpents with `gl actors 5000 TransferDamageActor`, and kills the serpent the shots
  actually hit (from the started line).
- The bot's god mode goes through `god_on`, because `hwp god` toggles: the second section
  turned it off once and the serpents killed the pilot (043810).

Tests:
- `fix-boss-recap-encounter` (20261029-044024; pkgfeat 044302):
  - Bandit Lord: mirror, then Lord, `joins`; the mirror's `down` comes with 1 bar up and no
    recap; one recap of 2 units.
  - Serpents of Demise: two serpents hit; each `down` comes with the bar up; one recap,
    "Serpents of Demise", after the health unit.
- `fix-recaps` (044146, now expecting "Bandit Lord") and `mod-deathrecap` (044231) pass.
- After the segment pruning: `fix-boss-recap-encounter` 044856 and 045003, pkgfeat 045207, `fix-recaps` 045120.
  In 045003 the shots hit two heads and three body segments (`Bone Serpent Segment`, `... Dive 1/2`).
  The segments joined and went down 4 s later with the bar still up, and there was one recap after
  the health unit: the issue's "constantly", caught live. The bot now teleports 90 px from a
  surfaced head and retries for up to 45 s (044715 landed no hit in three 8 s attacks from the edge).

## 2026-10-29: Pelor's Fury on the Serpents of Demise, a body part stands for its boss (issue #34)

The issue: "wasn't able to use the paladin pelors fury stun on teh snake boss"

The existing boss test (`plan-generosity-bosses`) spawns `boss_serpent.unit` alone and aims at
it, so it held. The real fight is different. Measured on the serpent floor with a new probe,
`hwp gen pick dx dy` (what a cast aimed there would pick and say, no cast), every 1.5 s for 40 s
(fix-fury-serpent 20261029-045710):
- **Aimed at the body**: 23 of 24 picks were a `BossWormSegment`, refused "untargetable". The
  body is a trail of segments: boss-tagged, `targetable false`, `no-buffs`, `ttl` 4000. The body
  is most of what a player sees and aims at.
- **Aimed at a head**: 33 held. 19 were refused "untargetable" because the head was `underground`,
  `deep` or diving (by design: nothing to hold). In 5 of 38, a segment over or beside a surfaced
  head took the pick, because the pick was simply the nearest actor.

The larger issue: the pick treated every actor the same. A boss built of parts (segments that
pass their damage on through `m_transferTarget`) could only be held by aiming at the one part
that can be held, which is often under the body.

What changed (`specs`, `Generosity.as`):
- **`StandIn`**: an actor the Fury can't hold that passes its damage to another (`BossWormSegment`
  or `TransferDamageActor` `m_transferTarget`) stands for that actor. A segment always stands for
  its head, so the refusal is the head's own when it is underground. A serpent head passes to the
  health unit, which is untargetable, so a head stays itself.
- **`PickFuryTarget`**: picks the nearest candidate that holds (after `StandIn`), else the nearest
  one, for the reason. `g_furyPickVia` names the part; the cast log adds `via <id> <unit>`, and
  `hwp gen pick` says `via`.
- The level also places static, ownerless dive segments. They stand for nothing and stay
  refused (the cast test picks the newest segments).
- **A cut channel is cut** (found by `plan-generosity-bosses` once the serpent could be held,
  051024: `boss_attack_cut` failed, its casting count stuck at 1). `ChannelingBaseSkill.IsCasting()`
  is `m_durationC > 0 || m_endC > 0`, and `CancelSkill` zeroes the duration and starts the stop
  animation (`m_endC`). The hold cancelled every `IsCasting` skill each frame, so the Serpent's
  `ChannelingSpewSkill` was cancelled again and again, restarting its stop animation, and
  counted as casting for the whole hold. `Active()` now counts a channel only while it has
  duration left, in the cut, the casting names and the status count.

Tests:
- `fix-fury-serpent` (20261029-053303; pkgfeat 20261029-053432; 053127, earlier passes 050432 and 050633):
  - every body aim picks a serpent head (none a segment), many held through the segment;
  - no surfaced head's pick is taken by a segment;
  - a real cast aimed at a body segment held the head, with cd 59769/60000 and Blessing 0.
  - the cast step looks at the pick again right before the cast: a head that dove between
    the look and the cast was refused once (052347, a test race, not the mod).
- Regressions: `plan-generosity-bosses` (20261029-051924, the serpent's attack cut included; failed 051024
  before the channel fix) and `plan-generosity` (20261029-052645).

## 2026-10-29: Pyrebrand charges as it burns (issue #35)

The issue: "The scaling caps at 50% more dam when the duration expires. This is too small and
needs increased by a lot. The damage that is charged should feel like a nuke when it goes off.
So maybe caps out at 500% inc? Or like 50% per duration second."

How it was (`Branding.as`): `HWPSpecsBrandFeed` stores `pb-pct` (10/15/25/35/50%) of every hit's
damage on the brand. The claw is `Damage` fire 100 at intensity `(pb-base + stored) / 100`, so the
warlock's spell multipliers (spell power, damage and fire multipliers, Essence Empowerment) and
the vanilla fire pool (+33%, burning) apply on top. The brand's time did not enter the payoff.

The larger issue: Pyrebrand is a charge-and-release skill (brand, feed it, set it off), but it
did not charge. The payoff was a fixed cut of damage already dealt and less than that damage,
so a recast at 0.5 s was as good per damage as waiting out the brand. It played as a small
rider on the damage, not a payoff.

What changed:
- `pb-pct` is the payoff at full charge: 1/1.5/2.5/3.5/5 (the planner's numbers times ten; the
  description param "Full Charge" 100-500%).
- `Brand.m_full`, `Charge(b)` = 1 - left / full. The claw is `pb-base + stored x charge` (x the
  Combustion multiplier as before). A brand passed on keeps `m_left` and `m_full`, so it keeps
  its charge. A Proliferation spread is a fresh 3 s brand with the whole stored damage, so it
  charges again.
- The claw log adds `charge C of S stored` (4 and 2 decimals, so the QA bots can predict the
  native damage exactly). `hwp specs` adds `brandcharge` and `clawcharge`.

Measured (`fix-pyrebrand-charge`, rank 5, a 15000 HP QA dummy, two rank 5 Demon's Tails fed 280 HP,
noncrit, spell power 16):
- Ran out: stored 1400, claw 1440 at charge 1.0000, dummy -2068 HP (7.39x the feed).
- Recast at ~3 s: charge 0.4950, claw 733, dummy -1053 HP (3.76x).
- The old claw would have been 40 + 140 = 180, about 258 HP (0.92x).

Tests: `fix-pyrebrand-charge` (20261029-054110; pkgfeat 20261029-054349); `qa-specs-branding-ranks` (20261029-054215, the
pct table and the fed claw's expectation from its logged charge); `qa-specs-branding-native-combo`
(20261029-054438), `qa-specs-branding-orbs` (20261029-054654: the claw checks pass; its Essence Empowerment multiplier-revert flags fail on main too, 055519) and `qa-specs-branding-pair-c3-e3` (20261029-055909): their claw
regex reads the new line; `plan-specs` (20261029-054947): `brand_claw` is base + stored x charge.

## 2026-10-29: Projectile colours that show (issue #36)

"Projectile colors option not changing anything". The tint did reach real shots. `gl projs`
(new GameLab verb: the projectiles near the player, with `GetMultiplyColor`, owner and side)
read the preset's colour on the ranger's arrows and on enemy shots in flight
(20261029-060530). Nor is it packaging: the Workshop All pack (3828529950) carries the class
swaps, 119 HWPNewProjectile, 37 HWPRayProjectile and 3 HWPBeamProjectile units.

The tint is just too faint to see:
- `UnitPtr.SetMultiplyColor` multiplies the sprite. Held still next to the player (`gl projshow`
  holds a NewProjectile with speed 0 and a long ttl), the wizard's orange fireball under the
  contrast blue only goes a dimmer yellow, and the cult shadow bolt under red just gets darker
  (pixel probes 060822, 061019, 061152). Pale sprites (arrows) take the colour best. The
  projectiles' lights and particles are not tinted at all.
- `SetOverlayColor` (the damage flash) does not stay on: set on the player, nothing showed
  (`gl unitcolor`, 061152).
- Ray projectiles (guard crossbow bolt, goblin dart, wisp ice) cannot be held (`held: false`)
  and live too briefly to be caught by polling; most held NewProjectiles die in a moment
  (arrow, magic missile, bandit fireball). The wizard fireball, cult shadow bolt and warlock
  soul projectile stay.

Fix: a marker on every tinted projectile, a ring in the team's colour. `Tint` records the unit,
and the module's `RenderFrame` draws `DrawCircle(p, 6, dark, 12, 3)` then `DrawCircle(p, 6,
colour, 12, 1)` at `ToScreenspace(GetInterpolatedPosition(idt)) / m_wndScale` (as
AGameplayGameMode draws player names; RenderFrame runs under the UI-scale transform). Gone
units are pruned each frame. The ring renders lighter than its colour (#73ccff came out as
(173,225,249)) and sits at the ground point, under the sprite's height.

Test (`fix-colors`): a ranger fires at a fire magic tower (`actors/misc/tower_magic/
tower_magic_fire.unit`, a static enemy whose fireball is a NewProjectile that flies for
seconds) in the contrast, deuteranopia and default presets. Every shot seen in flight, friendly
and enemy, has the preset's colour. A held friendly fireball and enemy shadow bolt each show a
ring in their team's colour: 17-36 pixels of it that a markers-off shot of the same scene lacks,
4.5-7.5 px around a centre, in all four quadrants, with a hollow middle. With default, none. A
plain colour count in a square was not enough: torch flicker and fire sparks gave 7 pixels with
no ring drawn. Up to 9 projectiles were marked at once. The camera leads the aim, so a ring is
not exactly 40 px from the screen's middle; the test looks within 16 px.

Runs: 061445 (fail: the guard sentry's ray bolts were never caught between polls, and the held
shadow bolt sat in the wall and died), 061924 (pass), pf 062036 (fail: the plain colour count),
062340 and pf 062430 (pass). Regressions pass: mod-colors 062124, mod-options-tab 062137,
fix-map-colors 062203, pf-mod-colors 062247.

## 2026-10-29: all of HoH1's traps (issue #37)

The issue: "add all the traps from hoh1". The larger issue: HoH1's traps are a few families
of unit (plates, glyphs, shooters, droppers, crushers) that its level scripts switch on and
off, and HoH2's generated floors have no level scripts. A port of the units alone would give
traps that never fire, or fire with no warning (issue #38). So one behaviour, `HWPTrap`
(`scripts/HWP/Campaign/TrapBehavior.as`), is the level script, and the kinds are data.

`HWPTrap : DangerAreaBehavior`:
- Deriving from `DangerAreaBehavior` keeps what vanilla floor traps get for free: its
  `Initialize` reads `freq`, `radius`, `effects`, `actor-filter`; `TickDamage` hits through
  `ApplyDamageFilter`, which only lets an effect stick to a player on that player's machine
  and to an enemy on the host (`FilterHuskDamage`), so every machine runs every trap by itself
  and nothing is synced. Its `Collide` returns early when `radius > 0`, so the area is a
  `QueryCircle` each tick, not a sensor. `gl traps` reads these as "areas".
- States off / warn / on / spent, as scenes of those names (`name_<e|w|s|n>` with `facing`).
  Trigger `timer` (off, warn, on, off; the phase is picked from the position, so the plates of
  a floor are not in step) or `near` (a player within `sense` px; with `los`, only one the
  raycast `g_scene.Raycast(from, to, ~0, RaycastType::Shot)` reaches without an
  `IDamageTaker.Impenetrable()` in the way).
- Projectiles: `IProjectile.Initialize(owner null, ProjectileTarget(dirRadians), 1, false, 0)`
  on a `Produce`d unit, as `ShootProjectile` does; vanilla trap projectiles are
  `netsync="none"`, so each machine shoots its own.

Placement by theme: `MissionPrefabDef.m_rollChance` (default 100) weights `RollIndex`;
`m_foundNoPlacement` (true) keeps `GetPossiblePrefabs` from offering a def. Both are per
generation; `CanGet()` resets them when `m_currGenNumId` differs from `g_genNumId`, so the
module calls `CanGet()` on every def of the set first, then sets them from its table. The
brush theme (`DungeonBrush.m_theme`) is set before the generator commands run.

Wall shooters (vanilla trap_room_se_1): a `w` shooter sits on the wall cell's left edge and
its projectile starts 4 px out and 8 px above the unit; an `s` shooter sits on the wall's
bottom edge, 4 px below. The prefabs are a wall cell and three floor cells in front
(pattern `05070707`), so a shooter only goes where it can shoot down a corridor.

The paladin's shield blocks `shield-blockable` trap arrows from the front, as in vanilla.
A trap that drops from above or clamps underfoot is now true-strike (spikes, stalactites,
falling bricks, bear traps).

Two things the shooters taught:
- An arrow turret's own collision reaches 16 px out (the barrel rect of
  `turret_arrows.unit`; south 10-14 px below the middle); an arrow (radius 3) started
  touching it dies there. At 12 px out none flew; at 22 px with the 6 px lift, the south
  shot (16 px down) still touched the barrel. The muzzle is 26 px.
- Aim from where the shot starts: the turret aimed from its middle and shot from 6 px up, so
  the arrows flew past the player in parallel.

Tests:
- `fix-hoh1-traps` (20261029-072547): the kinds section spawns each kind on clear floor
  (`gl terrain`, 80 px all round, else 64 or 48; a shooter faces whichever side `gl rayhit`
  finds clear) and every one hits (health, mana or its buff), the 1 s telegraphs 930-1100 ms
  before the hit, pressure spikes 509 ms, the turret 632 ms shooting west and 670 ms shooting
  south. A
  generated Crypt floor (theme temple, group crypt) and Spider Caves floor (cave group) place
  only kinds weighted above 0 for their group, none over its max-num.
  Bot lessons: `hwp god` toggles (the floor section's screenshot left god mode on, and no
  damage landed); the floor section leaves the player beside a placed wall shooter, so a
  shooter spawned 48 px off went into the wall; the paladin's shield blocks a shot from the
  front, so the player aims away; a burn from the fire shooter still ticking read as the next
  kind's hit, so the bot heals until health holds and counts lost health only once the trap
  has gone off.
- `fix-campaign-traps` (20261029-071615): a Dark Citadel cave floor had no spike plate or
  flame jet (cave floors rarely get plates and never jets now), and the fallback, a bomb
  glyph spawned on the player, did no damage in its 6 s (20261029-071403; cause not found: in
  `fix-hoh1-traps` a bomb glyph spawned the same way goes off after its 1.1 s fuse). The
  fallback is now a spike plate spawned under the player, the kind the check was written for.
  `fix-campaign-trap-map` (20261029-071430), `mod-campaign` (20261029-071459) and the
  package variant `pf-fix-hoh1-traps` (20261029-072748) pass.

## 2026-10-29: the confusion trap's telegraph (issue #38)

The issue: "The trap both triggers too fast and has no indicator to a player that a trap is
spawning under them or on a tile. The duration most likely just needs increased to 1s or
so."

The confusion glyph was a vanilla `TripMine` (hidden until a player is within
`dist-visible` 40 px, triggered at 20 px) whose death spawned a `BombBehavior` burst with a
150 ms fuse, and a new glyph 6 s later. So it showed for at most the fraction of a second a
walking player takes from 40 px to 20 px, then confused them 0.15 s later; a glyph put back
under a player standing there appeared under their feet. The larger issue: the dart glyph
was built the same way (0.2 s), and the HoH1 traps of issue #37 already have a telegraphed
behaviour (`HWPTrap`), so both glyphs are now generated HWPTrap kinds
(`tools/generate/make_hwp_traps.py`): always shown (`glyph_idle`), a player within 20 px lights them
(`glyph_active`, HoH2's red `area_warning_xray_1000` and a click) for 1 s, then the burst;
they re-arm in place. The burst units are gone. The bomb glyph keeps its TripMine and HoH1's
1125 ms fuse with the bomb's shadow, a telegraph already.

Two more things the change turned up:
- The dart glyph's ring of 8 arrows started at its middle, so a player standing on it
  overlapped every arrow as it spawned and took all 8 (lab: 160 -> 22 health). The ring now
  starts 12 px out with one arrow aimed at the nearest player, and a player on the glyph gets
  one stab (an arrow's damage, 8 px): 36 health on the glyph, 69 at most at the stab's edge.
- `campaign.confusion` ("Eyes and confusion glyphs turn your movement around", applies now)
  only ever gated the eyes: nothing read it for the traps. Now, off, `ApplyWeights` gives the
  confusion families weight 0 (no confusion traps on new floors), and a confusion glyph or
  plate already placed stays dark: HWPTrap's new `setting` param names a bool setting that
  must be on for the trap to go off, checked when it would (then again an off spell later).

A near trap arms 2.5 s after it appears (its `off` time), so a fresh floor does not fire on
a player who spawns beside one.

Tests: `fix-hoh1-traps`: the confusion, dart and bomb glyphs in the kinds section
(confusion warned 1018 ms before the buff, dart 1032 ms, the bomb's fuse 1.1 s), the dart's
damage capped, and a step with `campaign.confusion 0`: a new Crypt floor's `traps: theme`
line rolls no confusion family, and a confusion glyph and plate spawned under the player
stay "off" for 7 s with no buff (20261029-074036; package variant 20261029-074312).
`fix-campaign-traps` (its confusion glyph check now waits for the arming and the warning,
20261029-074544), `fix-campaign-trap-map` (20261029-074606) and `mod-campaign`
(20261029-074635) pass.

## 2026-10-29: the HoH1 trinket icons never reached the real install

The user saw the Frying Pan with the wrong icon. Every HoH1 trinket in their game had its
placeholder icon, another vanilla trinket's cell: the Frying Pan showed Symbol of
Deflection's gold star, both Spheres of Time the Hourglass, the Key Ring the Bountiful
Bracelet. The real install's log said `HoH1 icons not imported` at every level start, and
`no HoH1 pets imported` and `HoH1 floors not imported` beside it. The import was fine
(`mods/trinkets/gui/hwp/icons_trinkets_hoh1.png`, 37 icons, all right on a contact sheet);
the `<install>/mods/HammerwatchPlus-All.bin` (2026-10-28 21:24, 741 files) was a release
build without any `local` content. `tools/deploy.py modded-prod` packed local content only
with `--with-local`, and only `tools/run.py` passed that, only when the campaign import's
marker existed, so a deploy by any other route left out every HoH1 import, and an import of
pets, trinkets or class art without the campaign never went in.

The Workshop copy (item 3828529950, which wins every path the two share: PR #40) can never
carry them, but it does not need to: the sheet and its `.lang` are paths only the local
build has, so they load from it. Measured in the lab, where the Workshop item loads beside
the junctioned mods: `mod-trinkets` 20261029-084819 PASS, `HoH1 icons: 37 of 37`, the
trinket bag shows the HoH1 art.

Now `deploy.py modded-prod` adds `--with-local` whenever any module's `local` files are on
disk (`build.personal_content`, not the `local_only` beta riders; `--no-local` makes a release
build in the install), and says what it packs (`packing 4585 file(s) made from your own HoH1
install (campaign, classes, pets, trinkets)`). Since that leaves a personal
`dist/HammerwatchPlus-All.bin` behind, `tools/workshop.py` refuses any `dist/` .bin holding a
file only a `--with-local` or `--beta` build packs (`build.local_entries`: by content, so a
`local_overlay` stand-in at a committed path counts too). Checked: the install's and the
Workshop's .bin and a release build hold none; `build.py all --with-local` then
`workshop.py --no-build` refuses with `4585 file(s) made from your own installs`.
`tests/test_personal_build.py`.

Players on the Workshop build (no HoH1 import) still see the borrowed vanilla icons, so a
HoH1 trinket looks like the vanilla trinket whose cell it borrows.

## 2026-10-29: hoh1.content, HoH1 content off by default (game night lobby hang)

Game night 10.28.26: the host's lobby hung on `WaitedForAll: 'wait_loaded_level'`. The host
had loaded `hoh1/levels/battlements_1.lvl` (Dark Citadel floor 21, `hwp_battlements_1`), and
the friends never sent loaded because their packs lack that file. The host's
`HammerwatchPlus-All.bin` held the HoH1 import because `deploy.py modded-prod` now adds
`--with-local` (the entry above). Any HoH1 floor (the Battlements, the HoH1 Forsaken Tower)
hangs a lobby whose players lack the same import.

New host setting `hoh1.content` (Plus menu, first item, "HoH1 content"; default **off**,
saved with the town as `hwp` key `settings.hoh1.content`). While it is off and the import is
packed:
- Dark Citadel `hwp_battlements_1`/`_2` become generated `theme_dark_halls` floors that keep
  their ids, places, next floor and difficulty (22) (`Citadel::Fix`). So a save already at
  floor 21 plays on.
- The HoH1 tower is hidden from the portal, which offers the HoH2 tower. Each of its 23
  floors is copied from the HoH2 floor with the same id, or else from that act's last
  generated floor (`StandIns::Tower`).
- HoH1 pets are left out of the Pet Shop, and an equipped one is put away. The trinkets keep
  their placeholder icons. The chat notice says "off (Plus menu: HoH1 content)", not "missing".
- The campaign self-check raises a LogError if any mission floor still references `hoh1/`.

Timing: module constructors run before AGameplayGameMode loads `g_myTownRecord`, so
`Settings::GetBool` reads the default (off) there. Every level therefore boots swapped. The
swapped floors are kept, and `StandIns::Restore` puts them back by id on the `TownRecordLoad`
hook, which reads the setting straight from the save data because its order against hwplib's
own hook is not fixed. It also runs on a live switch-on (`OnSettingChanged`). My first version
read the flag in the constructor only, and every flag-on scenario failed with `HoH1 mission
floors not from the import` (20261029-213544, -213624, -213716).

Tests:
- `fix-hoh1-off` (new, `bots/fix_hoh1.py`) proves the off state and the live on/off toggles,
  that the Citadel reaches boss_avatar on generated floors, that tower floors 0 and 22 load
  HoH2 files, and that no `StartLoadServer hoh1/` happens (20261029-214109 PASS).
- The 12 HoH1 scenarios now `hwp set hoh1.content true` and then `restart`:
  `fix-campaign-battlements` 20261029-214029 PASS (on: 25 floors back, floor 21 loads
  `hoh1/levels/battlements_1.lvl`), and `fix-campaign-portal-version` 20261029-214218 passed
  every check. Its INVALID is `local/0_6.hps`, which the user's own running game wrote
  (install log 21:42:59), not the lab.
- An HoH1 theme puts `hoh1/actors` and `hoh1/doodads` on a `levels/generated.lvl` floor (seen
  on HoH1 tower floors with the flag on), so the level path alone is not enough. The bot now also
  asserts that no `hoh1/` unit is within 4000 of the player on each floor it loads with the flag
  off: 0 on both Battlements floors and on tower floors 0 and 22 (20261029-215041; its INVALID is
  the user's game writing 0_3/0_8).
- Also with the flag on: `fix-campaign-traps` 214404, `mod-trinkets` 214445 (37 HoH1 icons),
  `tower-interfaces` 214906, `hoh1-installed` 214303 PASS; `tower-floors` 214528 passed every
  check (INVALID: user saves). The import-absent case, `hoh1-standins` 214341, PASS.
- Not tested: multiplayer, because GameLab is a single client. That a lobby no longer hangs
  is inferred from no hoh1/ level ever loading.
- Not gated: the classes hoh1art overlay and Forgemaster's HoH1 risen.

Follow-up runs (hoh1.content flag on unless noted): tower-run 20261029-221315 (23-floor bot climb,
every gameplay check passed, INVALID only because the user's live game wrote saves);
qa-module-campaign-portal-standalone 20261029-222941 PASS (flag off: the portal offers the HoH2
tower, 18 floors; the locked-portal check now polls the log instead of reading it once after 0.8 s).
plan-generosity-hoh1 20261029-221001: one hold (boss_armory:wraith_scythe moved 223 px) failed;
not investigated. Unfixed game-night noise: HWPLocalNPC UnitTarget spam, combo_orb respawn
warning, vanilla trinket-proc desync.
Game-night fixes: HWPLocalNPC.SetTarget targets locally (no UnitTarget for a netsync-none unit);
combo_orb respawn-time 0. fix-combo-orb 20261029-223045 PASS, mod-farming 223145 PASS,
mod-fishing-spots 223158 INVALID (saves only) - each with a new log_lacks guard. plan-generosity-hoh1
re-run 223645 FAIL again on a different armory wraith (staff, 237 px, hold cut at 30 s): a Generosity
hold vs. the three-wraith boss, not hoh1.content (every HoH1 floor loaded).

## 2026-10-29: one-call /run with a fresh default profile

`tools/run.py` now owns setup, current-checkout build/deploy, save/config backups,
a NEW local profile with the deployed mods already enabled, default selection and
Steam launch. It waits for a fresh log to show the main menu and deployed pack,
and rejects compilation failure. `/run` is a thin, one-call skill; do not repeat
its doctor/build/deploy steps manually. `run.cmd` remains the double-click wrapper.
Personal packages get a separate `-local` ID when a Workshop copy would shadow them.
The lab-only `gamelab/hps.py` write guard is unchanged; `tools/play_profile.py`
creates an unused slot exclusively and changes only the two default-slot config vars.

Validation: 15 focused unittest cases passed (`tools.test_run`,
`tools.test_play_profile`), skill validation passed, and dry-run completed without
writes. The requested real play launch reached the menu in 22 s on pinned build
25932569 / B176; the user confirmed it worked. Profile 0 was created/selected,
`HammerwatchPlus-All` was enabled, and the log reported 12 packages / 42 modules.
All 57 previously backed-up save files retained their hashes. This is real play
startup evidence, not a GameLab regression run or proof of every module's gameplay.

Local launch evidence/receipt: `saves-backup/play-profiles/20261029-200940-1793322580017255900/`.
Source HEAD `d9034424cdcbfcda1b8b13fd378b461d0ba4dfd1` plus this working patch;
before/after `mods+gamelab+tools-v2` fingerprint (2,143 files)
`4ee2b3186bb93773a3bc1004a9538fe117185dfd26629e1290f81ad8dc00cd6a` unchanged.
Installed archive SHA256 `4978a95b9e5487a825ed70bce9704e8bcd29130e35f47e0b5f9238da5b62f6fd`.
The later campaign startup self-check reported 18 HoH1 mission levels versus
23 expected; that remains uninvestigated. The existing QA sweep remains paused.

## 2026-10-29: /run pre-launch character/save builder

The one-call launcher now opens a small Tk desktop roster editor before any setup
or deployment. Add named characters, choose a class and level 1?20, remove rows,
then Build save & launch; Start empty retains the empty-profile path and Cancel
changes no setup, deployment or profiles. Classes follow the selected packages.
`--character sorc:15:TestSorc` (repeatable) bypasses the UI; `--no-ui` starts empty.
Characters retain native starting gear and earned, unspent skill/attribute points.
The builder does not grant NG+ or unrelated town progression.

`tools/profile_seed.py` generates an immutable request under ignored results/ and
calls GameLab with `--mode lab`. Inline fixture recipes use the existing native
CreateCharacter / levelup / save path and cache/readback gates. A roster bot adds
subsequent characters. The runner exports the native profile only after a clean
finish; the caller requires outer PASS, successful assertions, no error, no partial
result/build drift, clean teardown, unchanged source and an exact persisted roster.
`tools/play_profile.py` keeps the compressed native body byte-identical while
replacing its header with the selected play-mod IDs and profile name, then creates
an unused real slot. The lab-only write guard is unchanged. The launcher releases
its setup lock before GameLab takes ownership, then reacquires it before real writes.

The initial trial `20261029-202027-play-builder-96e204f079a0-lab` FAILED setup:
the saved level-15 Sorcerer remained locked in the new town, so the native picker
refused it. Teardown was clean and real config/saves/res were unchanged. Source
fingerprint `24439b2f86829255bb4fefd8db75221f706dae4e55191cf4661cef6df0e82555`.
The correction reads only requested classes' unlock flags from the game's data,
sets them through native TownRecord.SetTownFlag using the new `townflag` lab verb,
and verifies the flags after reload. No broad town-unlock cheat is used.

Pinned build 25932569 / B176, expected native creation and levels, observed:
- `20261029-202403-play-builder-eadf2ccf4107-lab` PASS: TestSorc, Sorcerer 15,
  reloaded through the native picker; TestRanger, Ranger 1; exported roster exact.
- `20261029-202553-play-builder-eada2fbb0657-lab` PASS: cached Sorcerer 15 plus
  a freshly created/levelled Ranger 10; exported roster exact.
Both passed isolation assertions with no failed assertions/error/partial/drift and
clean teardown; user config, saves and install res were unchanged. Source HEAD
`d9034424cdcbfcda1b8b13fd378b461d0ba4dfd1` plus this working patch; both runs had
unchanged before/after `mods+gamelab+tools-v2` fingerprint (2,147 files)
`d4c0fb7e2eeca0ad0811477a0c03f65f6288718fa5ce7ac37a5d14cbbc3d196b`.
Converting either artifact enabled only the HammerwatchPlus-All hash 2635339747.
This proves scoped native save preparation, not ordinary progression or all gameplay.
The optional run_summary module remains absent; its reported summary failure did
not replace or invalidate the inspected outer verdicts.

35 focused unittest checks passed (run/profile/builder/restart guards), skill
validation and verb regeneration/check passed, and a two-character dry-run passed.
The actual launcher opened the Save builder window for the user after validation;
real profile import/Steam play proceeds when they accept that UI. Prior failed
trial and successful artifacts remain under ignored gamelab/results/; no real save
was imported by these validation runs. The broader QA sweep remains paused.

The user then accepted the actual builder UI with `rogue1`, Rogue level 15.
Its generated run `20261029-202759-play-builder-84724fff1262-lab` passed on the
same build/source fingerprint above, with exact native persisted roster and clean
isolation/teardown. The one-call launcher imported it into NEW local profile 2,
selected it by default, enabled HammerwatchPlus-All, and reached the real Steam
main menu in 11 s. Receipt/config backup:
`saves-backup/play-profiles/20261029-202835-1793323715325973500/`.
This also exercises the real desktop UI, new-slot import and Steam launch together;
the record read from the new real save is exactly rogue1 / rogue / 15.

## 2026-10-29: launcher edits falsely marked multiplayer builds different

User reported multiplayer stutter and host/client labels d903442 versus d903442+.
The installed pack after character-builder use was byte-identical to the earlier
pre-builder pack: SHA256 4978a95b9e5487a825ed70bce9704e8bcd29130e35f47e0b5f9238da5b62f6fd.
Both real logs already contained the same label mismatch and six missing native
weapon-skill errors (IDs 3914267089 = attack_2h_staff_fire_epic, 169849922 =
attack_2h_greataxe_secondary). This does not establish the builder as a stutter
regression, or the warning as the cause of sustained stutter.

Confirmed label bug: build.update_id used every tracked edit in the repo for its
'+' marker, so launcher/docs/lab changes labelled unchanged gameplay as another
update. It now examines changed, staged, deleted and untracked shipped mod inputs
and package/module metadata. Dev/lab/local-only modules and nonpacked files are
excluded. Runtime gameplay changes still produce '+'. The multiplayer comparison,
report format and real mismatch warnings are unchanged; no compatibility check is
bypassed and no game script was changed for this fix.

Validation: seven focused Git-fixture unittest cases and three existing build
stamp tests passed. Pinned build 25932569 / B176, native loopback notice regression
`20261029-203537-fix-mod-version-notice-lab` PASS, no failed assertions/error/partial
or drift, clean teardown and isolation. It observed update d903442, no warning for
matching updates, warnings for older/newer/extra packages and silent peers. That
run's before/after source fingerprint (2,148 files, mods+gamelab+tools-v2) was
0836d725c6aa093ad6138a6c9da167014b94ad9babfe57f4e534616323b49c38 at HEAD
d9034424cdcbfcda1b8b13fd378b461d0ba4dfd1 plus the working patch. The later
non-prefixed gamelab:true module exclusion has separate focused unit coverage.

Final rebuilt/deployed source fingerprint: d4ee13287d280aa4f0656283fa062b19df3db380d660fe4d200162828820059f.
Installed archive SHA256: 705baa33f5c228db39b07344625381300eebb25b13ff437395d9c3db50fc682f.
Decoded before/after archives differ ONLY in 12 generated package-check scripts:
each d903442+ became d903442, with every gameplay payload byte unchanged. Evidence,
old archive and old real log are retained under ignored
`gamelab/results/join-stutter-investigation/`. Reopened through Steam, retaining
existing profile 2 / rogue1; menu readiness passed in 12 s. No new profile was made.

Real rejoin was then observed at 20:37:57?20:38:05 into a mission (server=no,
town=no). The client still logged missing native weapon skills and the early
hwp.luck.floor event (-415441014), arriving before SValue loaders/module handlers
were initialized. This is separate from the corrected build-label difference;
its cause/effect on sustained stutter is not established. Build reports run in
town, so this mission join emitted no updates-match comparison. Raw post-fix log
is retained as after-rejoin.HWR2.exe.log in the investigation directory.
User feedback on movement/stutter remains pending. The local test is scoped
version-report evidence, not a two-machine performance or gameplay regression
pass. The broader QA sweep remains paused.

## 2026-10-29: configurable starting gold in the save creator

The creator now has a Starting gold field, default 1,000,000, shared once by the
new profile regardless of character count. Commas are accepted; 0 is supported.
`--gold AMOUNT` provides the same setting in one-call/non-UI launches. No preset
characters retains the chosen balance; it creates no hidden temporary character.
Only a new profile is funded; existing saves are not edited by this feature.

Plan validates integer balances in the native signed-32-bit range. A lab-only
`townmoney [amount]` verb queries/sets gold exactly through TownRecord.GiveMaterial,
without modifying other materials. The inline fixture saves the selected amount,
reads it back after reload, and the export verifier independently decodes the
saved town balance. The play-profile converter preserves the native body bytes;
the receipt and run: gold line report the persisted starting balance. Characterless
fixtures skip native creation/picking but keep the existing state/mod/profile gates.

Native preparation checks on pinned build 25932569 / B176, expected requested
balances and exact rosters, observed:
- `20261029-224205-play-builder-f75ad3605d8d-lab` PASS: Sorcerer 15 and Ranger 10,
  shared balance exactly 1,000,000 after reload and export (not doubled per character).
- `20261029-224251-play-builder-7fe267373e24-lab` PASS: no real characters, custom
  balance exactly 2,500,000 after reload and export.
- `20261029-224412-play-builder-c6f57ed348c9-lab` PASS: Paladin 1 with exactly 0
  gold after reload/export, including the native null-town balance case.
All three had no failed assertions/error/partial/build drift, clean teardown and
unchanged real config/saves/install res. No real profiles were created by these
validation runs. These are native forced-save preparation checks, not proof of
ordinary acquisition, spending or multiplayer performance.

HEAD d9034424cdcbfcda1b8b13fd378b461d0ba4dfd1 plus the working patch. Before/after
mods+gamelab+tools-v2 fingerprints (2,148 files) were unchanged per run:
first two 2d82b46cad56a918df2eb0b6f5299515bcd0fdb79251d00886b81a9588dcb9c1;
zero-gold/current source a86076f81deac778863ef4e56550aad9ccd59deb7c1e075c150e6d5ef8cd833b
(after CLI help/progress wording was clarified; the native preparation implementation
was unchanged between these epochs). Raw runs, requests and source.json stay under
ignored gamelab/results/. The optional run_summary module is still absent; outer
verdicts and raw artifacts were inspected independently of its optional summary.

47 focused unittest checks passed (run/profile/builder/restart/build identity),
custom-gold dry-run passed, skill validation passed, and the verb reference was
regenerated/checked at 205 verbs. Shipped gameplay inputs are unchanged, so the
multiplayer update remains d903442. The previous stutter outcome and broader QA
sweep remain unresolved/paused; this currency addition makes no claim about them.

## 2026-10-29: save creator PR integration and runtime ownership

The accumulated one-call launcher, fresh profile, character builder, starting gold
and false dirty-build-label fix are on `codex/run-save-builder`, rebased onto main
`7c8b649`. The integration preserves upstream's HoH1 content flag default of OFF,
local town NPC targeting and combo-orb respawn fixes. Historical d903442 results
above belong to their recorded source epochs; the PR has a new Git update label.

Review added a GameLab acquire guard for a real HWR2.exe play session after its
Steam launcher has returned. It refuses before wiping lab scratch saves, does not
kill the player game, and releases only its newly acquired lock. Inaccessible
process visibility also refuses. Three focused tests cover process identity,
visibility refusal and preservation of saves/lock ownership. Pytest's cache is
now ignored.

Current merged-source validation on pinned build 25932569 / B176:

- `20261029-225240-play-builder-2c8ee0ec80ad-lab` PASS: requested PRSorc / Sorcerer
  15 and PRRanger / Ranger 10 persisted exactly, with shared gold exactly 1,000,000.
- `20261029-225322-play-builder-97fcb9173ced-lab` PASS: no characters and custom
  gold exactly 2,500,000 persisted after reload/export.

Both outer run.json files have no failed assertions, error, partial result or
build drift, and clean teardown. Real config/saves/install res stayed unchanged.
Expected source was `c5ac0d7c02eb6f30089ecd51ec84db6d9f8ea459` plus the runtime
guard patch; both before/after mods+gamelab+tools-v2 fingerprints were unchanged:
`4cd700f58a6df6c2cb3faa8a5c093337c043965433b652a0f97386da3292e6d2`
(2,152 files). Raw runs, exports and source.json remain ignored under
gamelab/results/. The optional run_summary module is still absent; outer verdicts
and raw evidence were inspected independently of its optional-summary warning.

50 focused unittest checks and three build tests passed. Doctor --no-smoke,
skill validation, verb-reference check (205 verbs) and patch whitespace checks
passed. These native checks cover forced save preparation and reload/export,
not ordinary acquisition/spending or two-machine multiplayer performance. No real
profile was imported or play session launched for PR validation. The earlier
stutter investigation remains unresolved and the broader QA sweep remains paused.

## 2026-10-29: swarm verification and repair planning

Created the [swarm plan](qa/SWARM_VERIFICATION_PLAN.md) on
`codex/run-save-builder-followup`, starting at PR #83 head
`964e1b7e16d6221a1bdfd70fdb181f1f8a360446`. Five planning subagents reviewed
host tooling, combat, other modules, orchestration and release/planner surfaces.
The proposed execution roster is 32 total: 24 domain owners, four independent
reviewers, coordinator, runtime owner, integrator and evidence steward. Expand
toward 48 only for concrete independent tasks; the session maximum is 100.

The plan serializes native GameLab runs and installed-source integration, while
parallelizing read-only review, audited sandbox checks, isolated patch drafts and
completed-result analysis. It defines source epochs, reproduction/fix/neighbor
checks, packed-artifact gates, evidence scopes and bounded failure handling.
Current manifests contain 42 feature modules across 12 packages plus three library
parts; historical module/spec matrices remain historical. The settings sweeps
omit affixes, attrclick and petrooms, and the old regression guide names moved
restart/resource unittest modules. These are execution tasks, not fixes or test
results from this planning session.

Only planning documentation changed. No tests, doctor, builds, game launches or
real profile/deployment operations ran. Campaign execution has not started; the
historical sweep and unresolved multiplayer/stutter work remain paused.

## 2026-10-29: persistent agent swarm tracker

Added `tools/qa_swarm.py`, the [agent protocol](qa/SWARM_TRACKER.md), and a portable
JSON seed/ledger under `docs/qa/swarm/`. AGENTS and README now direct resumed
agents to `resume --owner <alias>`. The initial 27 bootstrap tasks are all queued:
baseline, 24 domain inventories, smoke and native prerequisite contracts. Owners
will add bounded feature, reproduction and repair tasks during actual execution.

The standard-library CLI returns versioned JSON, requires task revisions/claim
tokens, serializes atomic writes and preserves events with state in one file.
Leases, saved next actions, dependencies, immutable source epochs, explicit reopen
and advisory freeze state support compaction and handoff without chat history.
Released fixes remain discoverable; old attempts/prerequisite revisions cannot
supply new verification. Native journal imports recheck raw outer/inner results,
source fingerprints and the epoch's pinned build ID/executable hash. Failed trials
remain, and later failed checks cannot hide behind earlier passes.

Only the designated runtime/integration aliases can record their respective
operations. Expiry never releases a native freeze or touches GameLab locks. The
tracker launches no game, applies no patches, resets nothing and does not infer
whole-campaign coverage or sign-off from task counts. Metadata updates occur
outside installed source; Git staging/checkpoints still wait for idle boundaries.

Validation: 31 temporary-fixture checks passed with
`python -m unittest tools.test_qa_swarm tools.test_qa_batch -q`, using the existing
project environment from the main checkout. Coverage includes actual concurrent
CLI claims, lost-update protection, replacement failure, stale tokens/epochs,
dependency changes, handoffs, evidence guards and freeze preservation. A separate
ignored CLI ledger exercised init, real Git source capture and owner resume.
Whitespace checks passed. No doctor, build, native scenario, real profile or
deployment operation ran; no new gameplay coverage is claimed. The verification
campaign remains unstarted and the historical sweep remains paused.

## 2026-10-30: swarm execution initial source and offline epoch

The user activated the full testing, verification and repair goal. The original
scope remains open, including native consumers, ordinary lifecycle, packed
runtime, visuals and real co-op. The tracker is authoritative; README now shows
the active campaign separately from the historical paused PR checkpoint.

Pinned E001 at HEAD `964e1b7e16d6221a1bdfd70fdb181f1f8a360446` plus the
tracker/documentation worktree. Its `mods+gamelab+tools-v2` fingerprint is
`2fdb695d1d25653e6616239ce2962d261dace1dfd3d7acc5e5dbba6eb87904a0`
(2,154 files). Twenty-four domain owners inventoried source/scenarios; four
independent reviewers check those inventories before child execution. The
portable `qa_swarm_inventory`, `qa_swarm_coverage` and `qa_swarm_findings` reports
cover 42 release features, three libraries, optional/developer surfaces and 82
plan closeout gates. Source inventory acceptance is not behavior coverage.

Read-only doctor with normal process visibility confirmed Steam and pinned build
25932569 / B176. Copied only the prior checkout's gamecode SDKs/assets/datatables
and tools/bin into this worktree; current bootstrap verification is green.
No save, confirmation, smoke or fixture stamps were copied. The prior portable
compiler works through session PATH. `uv sync --dev` created a local CPython
3.14.2 environment with the locked pytest dependencies. Save confirmation,
environment links and generated module/import outputs still need documented
setup; no launch-capable doctor fix has run.

Native execution is held pending independently reviewed safety repairs. H2
reproduced startup failure handling with mocked processes: the original 13-case
suite had ten failures, and the first draft passed all 13; a further long-path
redirect boundary identified by review is being added before integration. H1
reproduced orphan partial new profiles in two of eight transaction fault cases;
its unapplied draft passed those eight plus five existing checks. The original
failures and draft results are retained under ignored task artifacts. No installed
product/harness fixes or native behavior passes are claimed by those drafts.

Existing isolated checks recorded so far: H1's 16 save/profile tests passed;
H2's 41 unittest cases passed with two permission-dependent skips and its separate
19 pytest cases passed after local environment setup; H3's 65 batch/tracker/oracle
checks passed with no skips. Before/after E001 fingerprints remained unchanged.
Missing-pytest/temp-permission trials remain retained. H4 selftests and further
reproductions are still in progress; consult the tracker for later results.

Corrected the moved restart/resource unittest imports and current 42-feature
denominator in the regression entry point. No game, real profile import,
deployment, restore, build or publishing operation has run in this campaign.
The goal is active and incomplete. Next: finish safety reproductions/review,
integrate at an acknowledged idle boundary, validate a new epoch, then complete
isolated setup and current smoke before dependent gameplay cases.

## 2026-10-30: E002 installed safety and data-integrity integration

After all 24 source inventories had independent acceptance, paused all offline
test runners and installed 11 reviewed patch bundles across 26 files. The root
integrator rehearsed the union in ignored staging, verified every installed base
byte against E001 and parsed each revised Python file before mutation. Rehearsal
failures exposed directory-prefixed Git excludes and CRLF patch artifacts; both
stages are retained. Only patch line endings were normalized for application;
the guarded original files and final installed hashes are in
`control/e002-integration.json` under ignored campaign results.

Installed changes cover fail-closed suspended startup and mandatory redirect
handshake/path bounds; exact process identity and nonce/lifecycle-fenced
acquire/release/reset/result output; retryable written-file recovery; profile
transaction cleanup, strict export/record validation and bot readiness; shared
outer/inner result agreement; coordinator-only idle task deferral; doctor smoke
proof/build/stamp validation; and atomic planner writes with finite JSON.
Archive/package-graph and gameplay/oracle proposals remain unapplied.

E002 is HEAD `964e1b7e16d6221a1bdfd70fdb181f1f8a360446` plus the installed
patch, fingerprint `a61260681fd0800fd440fd9257f3c3bab6dcd799ca9e52bfef48500a29990bff`
(2,159 files, unchanged `mods+gamelab+tools-v2` scope). Planner/test hashes are
separately recorded in its supplementary epoch manifest. Installed validation:

- `unittest discover -s gamelab/tests -q`: 98 cases, OK with two privilege-related
  symlink skips. Process creation/input/reset calls used fake processes and paths.
- Focused profile, runtime caller, QA batch/tracker, doctor smoke and planner
  unittest set: 117 cases, OK. One injected-close test emitted a retained
  TemporaryFileWrapper ResourceWarning; no production leak was established.
- Isolation pytest set: 19 passed, no skips.

All three processes exited 0, with identical E002 source fingerprints before and
after; raw commands/stdout/stderr/results live in `control/e002-validation/`.
These are installed offline proofs, not native gameplay or a full final suite.
Independent installed-merge/result audit is in progress before launch readiness.

The new `.lifecycle` sidecar must never be deleted/reset automatically. Inspect
its owner and cause, prove the owned process state with adequate visibility, and
respect any live/unknown owner. The documented `--wait` path conservatively refuses
some transient lifecycle contention; the campaign continues through one serial
runtime owner rather than weakening that refusal. This remains a bounded
follow-up. No native scenario or launch-capable doctor has run yet. Next: refresh
source inventory dependencies honestly for E002, finish isolation audit, then
perform documented isolated setup and current native smoke/consumer gates.

## 2026-10-30: E002 isolated setup and current load gates

Independent installed-source review accepted the E002 repair bundle and its
recorded offline results. Compiler, save and doctor selftests also completed
with 7, 14 and 78 checks respectively; save operations in these selftests used
fake trees. All 24 lane inventories received fresh E002 source-delta review.
This establishes source continuity, not new gameplay coverage.

The runtime owner then ran documented `doctor --fix --no-smoke` setup with full
process visibility. A new automatic backup confirmed all 72 actual save files
under worktree `saves-backup/2026-10-30T01-10-00`; independent review compared
backup and then-current live hashes. No save restore ran. Setup created isolated
environment links, generated class units and Forgemaster inputs, and imported
required HoH1 assets. Doctor is green on pinned build 25932569 / B176, executable
SHA256 `232cfb7a784c4851618afae1f9b7481deb60e1b46e7e4fcae79c4b4c35751100`.

With sources frozen, serial batch `swarm-e002-smoke-001` completed one trial each:

- `20261030-102942-null-payload-lab`: PASS, 20 outer assertions; three hooked
  process starts include cold-fixture work. Independently inspected town render.
- `20261030-103025-mod-all-lab`: PASS, 17 outer assertions; 42 feature modules,
  three libraries and three GameLab developer modules loaded once each.

Independent review checked final inner/outer assertion prefixes and copied
metadata, build/source identity, process hooks/job/parent, clean teardown and
save/config/resource/focus isolation. Raw records and reviewed evidence remain
under ignored results; the portable tracker records exact run IDs and scope.
Both runs establish load scope only. The full-stack raw log additionally exposes
three priest Holy Flames `SValue::GetArray` errors and paladin Fuel the Flames
class warnings; `M5-BUFFTIPS-LOAD-DIAGNOSTIC` retains that differential. Passing
the existing narrow authored-script filter does not establish an error-free log
or correct skill behavior.

Source fingerprint remained E002 `a61260681fd0800fd440fd9257f3c3bab6dcd799ca9e52bfef48500a29990bff`
(2,159 files). The separate manifest of 6,288 regular module/tool/lab-setting
inputs remained `9e702ad0e1d96f8d959238a6604d0b2ca5725234b29c410f3dabce8d08e6af68`
before and after smoke. The campaign remains active: native input/observer
contracts are running next, with temp-only offline repair work in parallel.
Ordinary gameplay, complete ranks/orbs, persistence, packed, visuals and real
co-op remain separate open gates in the original plan.

The first prerequisite queue stopped on
`20261030-104053-qa-firearms-input-sequence-lab` (one trial, outer FAIL).
Independent review found three successful setup rows followed by corridor
certification failure: 110 native route queries returned no routed leg. The
movement/shot sequences, CLIP/HP observations and release checks were never
reached. This is a harness setup blocker, not evidence of a firearm defect.
`F1-DASH-NAVIGATION-REPAIR` records the investigation; no unchanged retry ran.

The separate crit-helper contract then passed in one trial,
`20261030-104516-qa-specs-crit-contract-lab`. Independent review checked all seven
flags and actual replies: native skill/spell crit `0/0.05` changed to `1/0`,
survived the native orb modifier rebuild with independent zero-roll readback,
then restored to `0/0.05`. `contract_only=true`, with no combat trials. This is
one accepted native-contract check; the combined prerequisite task remains
harness-blocked. Both queues ended with clean teardown and unchanged E002 source
and 6,288-input manifests. With no game process or GameLab lock/lifecycle fence
remaining, the runtime owner released its claim and returned the tracker to idle
for the next reviewed integration. All workers retain ignored-draft-only scope.

## 2026-10-30: E003 navigation, oracle and tooling integration

At the next clean boundary, installed eight independently reviewed bundles across
24 files: archive extraction containment, package dependency validation, planner
polling tokens, Blink geometry oracles, boss identity/cohort oracles, observer
clock/identity validation with local consumer bindings, DevArena ship verdict
guards and navigation guide selection. Every staged file matched its reviewed
candidate hash; all original bytes and required new-file absences were checked
before installation. The merged Python/JSON rehearsal passed before mutation.
No module source, engine verb, authored balance or generated module input changed.
H2 wait, H4 save safety, M5 bufftips metadata and tracker response drafts remain
uninstalled pending their own review; earlier failures are retained.

E003 is HEAD `964e1b7e16d6221a1bdfd70fdb181f1f8a360446` plus these patches,
fingerprint `63d6b4a16df4d75e07c9bbdf7eb43788d470e907efd02e5fd3ace788cd832e83`
(2,164 files, `mods+gamelab+tools-v2`), with 269 supplementary paths. The separate
6,288-input manifest remains `9e702ad0e1d96f8d959238a6604d0b2ca5725234b29c410f3dabce8d08e6af68`.
Installed checks completed in five terminal processes, each with identical E003
before/after fingerprints:

- GameLab unittest discovery: 147 cases, OK with two privilege-related skips.
- Profile, QA, planner and build-update unittest shard: 134 cases, OK.
- Isolation pytest shard: 19 passed.
- Archive, package graph and ship-report pytest shard: 104 passed, one unavailable
  file-symlink setup skip. Junction and hardlink controls ran.
- Release pytest shard: 16 passed.

These are 418 passes and three skips, not a coverage percentage. The existing
planner injected-close ResourceWarning is retained. No game process or real
save operation ran in these mocked/temp-only shards. Raw commands, outputs and
results are under ignored `control/e003-validation/`; integration guards/backups
are under `control/e003-integration.json` and `control/e003-originals/`.
Read-only `doctor --no-smoke` also exited 0/green at E003, without setup fixes,
save restores or a game launch. Independent installed-source/result audit and
fresh lane inventory attestations are in progress before the next native freeze.

The repaired navigation selector now considers nearby departures while retaining
all final native walking, body/ray and corridor certification gates. Its fake
regressions include multiple walks to a farther corridor. Live nearby route
availability remains unproved until the changed-source prerequisite trial.
E002 smoke/crit passes stay historical E002 evidence; none is relabeled E003.
All broader original-plan gates, including ordinary and real co-op consumers,
remain open in the tracker.

Independent review subsequently accepted the E003 installed merge, all five
terminal shards, BASELINE and all 24 fresh source inventories. Current smoke:
`20261030-111720-null-payload-lab` passed with 16 outer assertions and one warm
hooked start. The following `20261030-111733-mod-all-lab` stopped before any game
launch: `real_config` could not read Steam's app manifest, raising PermissionError
before snapshots/runner construction. No run/inner result exists for that trial;
it is retained as NO_RESULT, not a module failure or pass.

Read-only failure accounting proved no game, lock or lifecycle owner, recorded
the dirty teardown, then observed the manifest readable again with no build
mismatch. The exact OS denial cause is unknown. Root used the documented
isolated-lab reset, which killed nothing and cleared only scratch saves/appdata;
no user save restore ran. One explicit recovery trial,
`20261030-112415-mod-all-lab`, passed with 17 outer assertions. Independent review
accepted its inner/outer agreement, screenshots, isolation and unchanged E003
source/6,288-input map. Both mod-all attempts remain in evidence, and the raw
Holy Flames/Fuel the Flames diagnostics remain unresolved. SMOKE r12 is verified
for load only. The subsequent input trial and helper contract are recorded below;
no E003 input/critical damage/ordinary gameplay pass is implied.

### Swarm E004/E005 integration checkpoint — 2026-10-30

E003 input run `20261030-112817-qa-firearms-input-sequence-lab` failed after
movement and release gates passed: ammo decreased twice, but target HP did not.
Native logs showed the firearm aimed at a stale mouse cursor. This identifies a
fixture prerequisite; it does not establish a weapon damage defect. Crit helper
run `20261030-113135-qa-specs-crit-contract-lab` passed its 15 outer assertions
and seven contract flags with rebuild/readback/restore. Its `contract_only=true`
and empty trials provide no gameplay damage proof. Both runs tore down cleanly;
the failed input trial remains retained.

E004 installed eight independently reviewed patch layers across 34 files:
save metadata/transaction safety, bounded lifecycle waiting, prelaunch baseline
read refusals, bounded agent tracker responses, metadata-only bufftips ownership,
cursor-pinned input fixtures, per-boss/healing oracle rows, and generated wrapper
alignment. The five installed offline groups completed with 527 passes and three
skips. Separate compiler/save/doctor selftests passed 7/14/78 checks. Independent
review accepted this scoped evidence and all 24 source inventories. These results
do not prove AS compilation, HUD rendering, hits, real save restoration or co-op.

Cross-layer review then found that a save path refusal can arrive as the actual
`saves.MetadataError`, rather than `OSError`, before the runner starts. E005 adds
that specific type to the prelaunch catch and seven regression cases, preserving
unrelated errors, postlaunch dirty handling and foreign ownership fences.
E005 is HEAD `964e1b7e16d6221a1bdfd70fdb181f1f8a360446` plus working patches,
fingerprint `48f4945aa8bdb571812bd8a5bc43969d98d17cc67e9b739a5c3814907f1c14e3`
(2,173 files, `mods+gamelab+tools-v2`; 269 supplementary paths).

E005's five terminal offline groups have identical before/after source hashes:
218 GameLab unittest cases (two skips), 179 focused unittest cases, 19 isolation
pytest passes, 104 archive/graph/ship passes (one symlink setup skip), and 16
release passes: 534 passes and three skips. Verbose per-case logs and pytest
JUnit reports are retained in ignored `control/e005-validation/`. Independent
installed-source review and read-only readiness checks were pending at this
integration checkpoint. No native E004/E005 run had yet occurred. All original-plan behavior gates and unresolved
findings remain separately tracked; historical results keep their original epoch.

Independent audit subsequently accepted E005 integration, BASELINE and all 24
current source inventories. Read-only doctor `--no-smoke`, package-scenario
`--check` and verb `--check` each exited 0 with unchanged source. The separate
6,288-input map is `4b8a0192abac14010eaa3c4d6106bd4c4a16c1341d8e4137d38dae41134cbdcc`.
Fresh planner API evidence is separate: all 34 controls passed against an owned
temporary data/web copy on loopback; independent review accepted API/disk scope.
The server was shut down, joined and closed; its temporary tree was removed.
This adds no browser/UI or native gameplay evidence.

E005 `20261030-130243-null-payload-lab` passed 16 outer assertions and
`20261030-130320-mod-all-lab` passed 17. Independent review accepted load scope,
actual screenshots, inner/outer agreement, all isolation/build guards and clean
teardown. Full-stack enabled all 42 features, three libraries and three lab
modules exactly once. Raw logs retain 11/15 ERR and 96/102 WRN lines respectively;
they are not universally clean. Prior Holy/Fuel startup parser messages are absent
on this boot. Bufftips reported 31 raw definitions, zero invalid, and zero loaded
definitions given icons; this aggregate is not individual HUD/render proof.

Changed-source input run `20261030-130850-qa-firearms-input-sequence-lab` failed.
Navigation, native movement/return, body fixture and both idle-release checks
passed. Accepted request `c74` then refused at the existing world/screen roundtrip
guard before the first shot write: start -1, zero frames/steps/completions and
no cursor samples. Valid observer endpoints retained target 27476 at 10,000,000 HP
and CLIP 10 unchanged. The empty restoration list does not prove cursor cleanup;
no cursor had been pinned. This is a projection prerequisite failure, not a
weapon damage defect or observer-retention failure. No unchanged retry is queued.

Separate `20261030-131136-qa-specs-crit-contract-lab` passed 15 outer assertions
and seven helper flags. Independent raw replies show baseline 0/.05, forced
1/0 readback, orb 1-to-2 rebuild preserving the override, then restore/query
0/.05. `contract_only=true`, empty trials and zero rolls provide no critical
combat-damage proof. Both input and crit sessions ended cleanly with no game,
lock or lifecycle owner and identical E005/source-input maps. Both outcomes are
retained; `NATIVE-CONTRACTS` remains harness-blocked, claim released, phase idle.

Exact composed-tooltip and current-speed Thunder Orb oracle drafts have
independent source/isolated-test acceptance for a future epoch, not installation.
Town oracle review found that the existing native item JSON rounds floats/vectors
and can hide nested truncation; its full-identity claim needs a real transport
repair and is not accepted. H3 is reconciling a bounded projection diagnostic
without changing the strict guard or inventing a mapping correction. All broader
plan requirements remain open in their respective tasks.

E005's separately admitted bufftips diagnostic subsequently passed:
`20261030-132119-fix-bufftips-skill-icons-lab`, 18 outer assertions and all nine
original bot flags. Independent source review first traced direct activation,
givebuff, native HUD-widget hover/settings and capture APIs, establishing no
dependency on the refused world-projection path. The plan records this limited
diagnostic exception; broader native-contract and M5 UI dependencies remain open.

Independent terminal review accepted actual War Cry buff/name/description,
hovered tooltip, off/on HUD false-to-true controls and 13 distinct selected
family keys with shown names/descriptions. All three actual captures were
inspected. The raw 31-definition metadata predicate also passed, providing no
31-rank/native-effect or all-lifetime proof. This is controlled direct-API/HUD
evidence, not natural combat-input or ordinary-play evidence.

Retain the case's raw 29 ERR lines: repeated baseline widget/Weather/layout
signatures plus two keep_secrets generation lines. Direct Fuel givebuff emitted
three missing-class/caller/empty-class WRN lines; its shown icon does not prove
the missing gameplay effect works. The selected log predicates passed, not
universal log cleanliness or an upstream gameplay-data repair. All guards,
inner/outer agreement, source/input maps and teardown were clean. The admitted
task is verified E005/r4, runtime claim cleared and phase idle. Independent
local review is under `reviews/release-modules/E005/m5-native-icons/` in the
ignored campaign artifacts. Other native, visual, lifecycle, save and co-op
requirements remain separate.

### Swarm E006 checkpoint — 2026-10-30

E006 installs nine exact independently reviewed files: composed tooltip row
identity/slot binding and regressions, current-speed Thunder Orb phase/endpoint
oracles, and one bounded first-refusal projection diagnostic. No authored
product/balance files changed. Source is HEAD
`964e1b7e16d6221a1bdfd70fdb181f1f8a360446` plus working patches,
`342a7d6bd8feee73035147f1f5f18144ec2f104d3d38013a2c24d4d33f020fd0`
(2,174 files; `mods+gamelab+tools-v2`), with 270 supplementary paths.
The 6,288 consumed regular inputs hash to
`61b284dc6be107f96f13747769a82b157ba909907621e2af7db7b3b6d92d7a1f`;
only the two reviewed QA AS files changed in that map. Independent stage and
installed reviews reconstructed E005 exactly by reversing the nine guarded files.

Installed checks, each with unchanged E006 before/after source, completed:
GameLab 236 cases (two privilege skips), focused host/profile/planner 179 cases,
isolation pytest 19 passes, archive/graph/ship 114 passes (one symlink skip),
and release 16 passes: 562 passes and three skips. The new source/model controls
are not AS/native effect evidence. Verb and package-scenario generation plus
`--check` each exited 0; catalogs/wrappers had no derived delta. Report-only
doctor `--no-smoke` was green without setup fixes or a game launch. Independent
review accepted integration and all 24 current source inventories.

Current load-only evidence: `20261030-135211-null-payload-lab` passed 20 outer
assertions over three hooked starts for a cold fixture cache, and
`20261030-135345-mod-all-lab` passed 17 over one warm start. Independent review
inspected actual images, exact inner/outer agreement, all 48 enabled modules
once, build/isolation/finality guards, empty postrun process/lock state and stable
input maps. Raw minimal-pass ERR counts are 11 each (WRN 50/116/96); full-stack
retains 15 ERR/102 WRN. An optional missing `run_summary` helper warning is a
separate reporting defect; primary verdict and teardown stayed clean.

The sole instrumented input trial,
`20261030-135859-qa-firearms-input-sequence-lab`, remains FAIL. Movement, body
fixture and idle-release checks passed; c68/player 29241 refused before the
first shot write, start -1 and zero frames/steps. A complete finite diagnostic
row was delivered (seen 1, dropped 0, not truncated): requested world
(-367.416992188, -10.649999619), native inverse
(-368.000396729, -11.000045776), round error 0.680362523 versus the unchanged
0.1 guard. One-screen-pixel native probes measured approximately 1.2 world
units per axis. Every recorded camera state equaled the stationary actor.
These are one-point observations, not an established global mapping or rounding
mechanism. Target 27528 remained at 10,000,000 HP and CLIP at 10. No cursor pin,
owned restoration, weapon defect or action success is inferred. All final
guards/teardown/source/input maps were clean; no further observability retry.

Review also found that the test-only diagnostic helper's Python-double
dimension check rejects this real float32-produced row: native width 640 versus
768 * serialized scale 0.833333313 = 639.999984384. The diagnostic producer
delivered its facts; this is a distinct oracle precision defect. Its task remains
harness-blocked pending the coordinated F1 calibration/oracle draft. That draft
must validate the actual native inverse within the existing 0.1 bound before
writing input; no relaxed tolerance or guessed mapping is installed.

D1 composed-tooltip and S2 geometry tasks are independently verified for current
source/offline scope. NATIVE-CONTRACTS remains harness-blocked (E006/r26), runtime
claim released, phase idle. Reviewed future town transport, bootstrap publication
and missing-summary bundles remain uninstalled. Native typed-item calibration,
original-product town/channel reproductions and the bootstrap shim rebuild are
still required after their eventual integration. All ordinary, broader visual,
packed and real-co-op requirements remain separately tracked.

### Swarm E007 installed checkpoint - 2026-10-30

The root integrator installed 28 exact independently reviewed outputs at a
physically idle, pinned boundary: 24 source files from four accepted bundles,
three generated town PF wrappers, and the verb catalog (205 to 207 entries).
The source fingerprint is
`9f74fe3a54704917fad1eeb80d58ceca9a1dc254c20f05546590574bd85464c5`
(2,189 files, `mods+gamelab+tools-v2`) at unchanged HEAD `964e1b7e...` plus
working patches. The stage and installed hashes agree. Source epochs and prior
failed trials remain distinct in the tracker.

The projection change proposes one bounded local correction from actual inverse
probes, requires the actual candidate inverse within the existing 0.1 of the
original requested world point before normal input, and consumes an exact
same-frame cursor cache. The test-only dimension validator now reconstructs the
native float32 multiplication. M3's typed item transport refuses incomplete/lossy
snapshots and separates town economy checks from weaker acknowledgements.
Native numeric/recursive-refusal/real-item calibration remains mandatory before
item-preservation claims. No product or balance repair was applied here.

The corrected summary writer uses exclusive sibling temporaries and replaces
derived leaves. The rejected original proposal really corrupted two hardlinked
fake primaries; that trial and its old acceptance are retained and explicitly
barred. The corrected candidate's 11 controls cover primary preservation and
first/second publication failure, with per-leaf rather than two-report atomicity.

The new bootstrap integrity check intentionally rejects the old source-only shim
stamp. Root retained the prior owned DLL/stamp pair and performed an actual
`bootstrap.build_shim(False)` using the existing portable gcc 16.2.0. The build
exited 0, readback verified the persisted source/DLL/compiler stamp, and
`bootstrap.py --verify` exited 0. Actual DLL SHA is
`022f0c242afb3ceb881a7a30e15798b5fe08a8461595e5acbe2c46d353d1eb81`;
shim source SHA is
`9953b9bfa5f01581743b85cc35d61ff1d545e59d8fc2594a543f824fa8a8a136`.
The 6,290 consumed regular inputs hash to
`7fe1b1ac82f4afde3927e258729f95d121b7964b7cc575f9c7b337128645b4ef`.
No extraction, repinning, real-save restore or game launch occurred in setup.

Five installed groups completed with stable E007 source: GameLab 287 cases
(two skips), focused host/profile/planner 221 passes, isolation 19 passes,
archive/graph/ship 114 passes (one skip), and release 16 passes. Total: 655 passes
and three named privilege/symlink gaps. The added groups explicitly include
16 calibration and eight diagnostic controls, 35 town oracle/transport controls,
24 bootstrap cases, seven compiler fixtures and 11 summary cases. These are
Python/fake/source controls, not AS execution or native mechanics. Four installed
generation/check commands and report-only doctor `--no-smoke` plus PF/verb checks
all exited 0 without source/input drift.

At this checkpoint independent installed receipt/source attestations and the
fresh native load/input/critical gates remain pending. S4 channel fixtures remain
excluded after review caught a caller that discarded the corrected cursor point,
plus timing/deadline/body/nullable-class/size gaps; its owner is amending a distinct
ignored candidate. The tracker amendment CLI and M3 native calibration are also
uninstalled drafts. Full ordinary gameplay, lifecycle, packed release and real
co-op verification is unfinished; no campaign signoff is implied.

### Swarm E007 native prerequisites accepted - 2026-10-30

All 24 source inventories, the installed integration checks and source baseline
were independently accepted. On unchanged E007 `9f74fe3a...` / 2,189 files and
6,290 inputs `7fe1b1ac...`, the root runtime owner completed four serial lab
singletons on build 25932569 / Build176:

- `20261030-151359-null-payload-lab`: PASS, 20 outer / 14 inner assertions,
  three hooked cold starts.
- `20261030-151515-mod-all-lab`: PASS, 17 / 11 assertions, one start and all
  48 enabled modules found once.
- `20261030-151749-qa-firearms-input-sequence-lab`: PASS, 15 / 9 assertions,
  all setup/movement/body/action/release flags true.
- `20261030-152002-qa-specs-crit-contract-lab`: PASS, 15 / 9 assertions,
  all seven helper-contract flags true.

Independent review reconciled actual inner/outer prefixes, raw bot/command
parts, build, hooks, isolation/focus/desktop guards, complete teardown, empty
postrun process/lock state and stable source/input maps for each. Actual minimal
town and full-stack end captures were inspected. Baseline engine diagnostics
remain: null has 11 ERR per pass (WRN 50/116/96), full has 15 ERR / 102 WRN.
The corrected summary helper produced matching JSON and Markdown reports; the
old optional import warning is absent. This remains bounded compile/load proof,
not a clean-log or all-feature behavior claim.

The actual input consumer is Service Pistol, target 27766, shooter 30383,
at an 80-pixel body fixture with the authored 11-pixel source-height offset.
Command c68 wrote 31 normal frames across four steps with four matching done
events. Four complete cursor parts retained 32 rows, no drops or projection
failure. The source still requires the native inverse within 0.1 of the original
world point before normal writes. Emitted round errors are `0.000` at display
precision; that does not prove exact zero or expose whether the fallback branch
was needed. One genuinely owned buffer-0 cursor was restored from the last pin
to its original (0,0), rather than receiving vacuous already-neutral credit.

The bound observer retained six events: ammo 10 to 9 to 8, with target HP
10,000,000 to 9,999,976.158 to 9,999,952.316. Each observed HP decrease followed
its ammo debit by 66 ms. Both release pairs remained neutral and stationary.
This proves the declared protocol/consumer effects at this fixture and point.
It does not establish a global coordinate mapping, causal replay at the old
failed point, exact weapon balance/chance or repair other unbound input helpers.
All previous E002/E003/E005/E006 failures remain in the ledger.

The critical helper is contract-only: nine raw replies show skill/spell baseline
0 / .05, forced 1 / 0, retained override after orb rank 1 to 2 rebuild, and
restore/query back to 0 / .05. Independent readbacks, finally restore and scene
timescale restoration passed. `trials=[]`, with zero rolls/crits; no combat
critical effect or probability is inferred.

SMOKE is verified E007/r28; NATIVE-CONTRACTS is verified E007/r31. The runtime
claim is cleared and phase idle. Next queues are the separately reviewed bounded
Firearms state/visual cases and four save-builder export-only cases, after every
declared current prerequisite is accepted. No ordinary, packed, real-co-op or
typed-item native calibration signoff is implied.

### Swarm E007 Firearms states and save exports - 2026-10-30

The later queue retained exactly the same source `9f74fe3a...` / 2,189 files,
270 supplementary paths and 6,290 inputs `7fe1b1ac...`, pinned build
25932569 / Build176. All seven additional native scenario trials completed
with outer PASS, matching final inner assertions, no partial/error/build drift,
recorded user-save/config/res/focus/desktop preservation, clean teardown and
empty postrun owned game/lock state. Each scenario ran once. Independent
reviewers read the actual raw artifacts; primary PASS does not establish every
consumer scope below.

`20261030-153036-qa-firearms-hoarder-unequip-lab` passed 15 outer / nine inner
assertions. Existing GL bank/count state was 1/2, became 1/0 with a Flamethrower
Rifle lacking the GL skill, and returned to 1/2 on GL re-equip. This is native
bank preservation and shown-count state, not rendered HUD pixels. The first
bank observation was already positive with one immediate sample: the flag named
`gl_naturally_banked` does not prove natural production/rate. The bounded child
is verified E007/r4.

`20261030-153959-plan-firearms-reload-cut-lab` passed 15 / nine assertions and
nine bot flags. Raw state confirms manual ability cancellation held clip 20,
retry reached 30, held-trigger checks were 20/20/30, and forced-empty automatic
reloads were held by ability/cancelled-swap activity and refilled later. Native
start callbacks retained/clamped the authored rank triples. These use forced
ranks/ammo, `castat`, host/RPC wall-time observations and cancelled swap channels;
they do not prove exact timing, a completed equipment swap, damage, all ranks,
ordinary continuity or real-save migration. The manual-ability `logged cut False`
is retained; acceptance uses observed no-refill/cooldown state, not a specific
internal callback path. The bounded child is verified E007/r4.

`20261030-154955-fix-firearms-poses-lab` passed 18 / 12 assertions, 15 desired-pose
flags and three log patterns. Root and reviewer inspected all eight original
named captures. The first two show the central actor; six later frames do not
establish readable weapon/per-hand orientation after a four-frame downward dash
moved the actor from (-240,-48) to (-240,58.34). Desired-enum logs precede Apply
and do not prove a rendered model. A controlled-native pass and a separate
visual evidence failure are retained; F1-NATIVE-POSES is harness-blocked E007/r5,
claim released. This is a capture/fixture evidence gap, not a proven product
render defect. No unchanged native retry occurred.

The four save-builder requests were generated once under ignored results and
independently compared byte-for-byte with canonical plans. All 13 declared
current prerequisites were accepted before launch. Direct `python -m gamelab
run <request.json> --mode lab` was used, with actual request/source/input hashes
and receipts; no synthetic batch journal was made. Each run passed 18 outer /
12 inner assertions and used three captured game boot passes:

| Run ID | Final selectable roster | Gold | Export bytes |
| --- | --- | ---: | ---: |
| `20261030-160214-h1-e007-empty-zero-001-lab` | empty | 0 | 5,095 |
| `20261030-161311-h1-e007-empty-max-001-lab` | empty | 2,147,483,647 | 5,101 |
| `20261030-161709-h1-e007-mixed-levels-001-lab` | `warrior/H1Warrior1/1`, `sorcerer/H1Sorcerer20/20` | 1,000,000 | 9,403 |
| `20261030-162122-h1-e007-firearms-001-lab` | `hwp_firearms/H1Firearms20/20` | 2,500,000 | 6,486 |

Production export validation and independently decoded native bytes agree on
names/classes/levels, signed integer gold, exact section/trailer boundaries,
MD5-prefix checksum and no active dungeon runs. Raw slot counts are 1/1/3/2,
because a classless local PlayerRecord under key zero remains in each file.
SDK `GUI/PickCharacterWindow.as::RefreshSlots` explicitly skips key zero; actual
empty-case logs say Listing 1 / Skipping 0 char, and state/screenshots show no
selectable character. The key-zero record has level/unique-key zero and no
class/nonempty name; it is not asserted to have a dedicated global/account role.
Raw slots must not be confused with selectable roster size.

The standalone Firearms case enabled exactly the three GameLab modules plus
`hwplib`, `hwplib-classui`, and `firearms`; it did not use the All closure or
packed archives. Initial fixture save/reopen readback and per-character bot
creation/level readbacks are distinct from the final full-roster disk proof.
No post-bot full-roster in-engine reopen, ordinary earning/XP progression, real
profile creation/import/restore or Steam play workflow was performed. The four
evidence rows are individually indexed under `reviews/profiles/E007/` in local
campaign artifacts. H1-NATIVE-PREPARATION-GATED is verified E007/r12; runtime
claim cleared and phase idle.

Audit failures are preserved rather than counted as extra native trials: root
first assumed all request budgets were 240 (actual 240/240/300/270), a dependent
helper call then refused for lack of a runtime claim, an extra raw-count auditor
wrongly assumed raw slots equal live characters, and a close controller expected
a batch-only optional field on manual evidence. None changed requests/profile
bytes or native assertions. A reviewer read-only event selector also initially
mixed reused command IDs across the three passes, then bounded its selection by
the final harness segment. Original code/refusals and corrected read-only
observations remain cited. The corrected receipt runner has separate actual
child and wrapper exit values, per-observation refusal receipts and unchanged
launcher caps plus 240 seconds of parent cleanup margin; its nine simulated
flow controls are separate from the 655 installed-test result.

Five future bundles are independently reviewed and remain uninstalled: tracker
amendment `3187cd71...`, typed-item calibration `7c19ee2b...` (49 native cases
plus three real-item reads still unproved), S4 channel fixture `d8e66cfa...`,
pose capture repair `45a2ceaf...` (sole 14 fake controls), and compiler-target
refusal slice `89681733...` (10 candidate controls, broader H4 discovery still
open). Shared Hands registration and generated outputs require root composition
and independent review before a new source epoch/native queue.

### Source-intent corrections - 2026-10-30

M2's original incomplete-affix-sample finding overstated the authored promise.
The producer makes 200 attempts, skips unavailable low-level bases, and checks
extras against actual `made`. The author explicitly accepted 175 Epic items at
item level 1; 175 is neither a new fixed threshold nor a 200-success guarantee.
Independent current/historical source review supports no `made == 200` repair.
Broader affix consumer/invariant/persistence work remains unverified.

M1's definite instant-cancel Confusion defect is withdrawn: authored history
checks disable at the off-to-warning cycle boundary and again at the next off
cycle, without promising to abort a committed warning/active cycle. Boss-key
source does allow distinct-killer attempts with at most one successful party
payout; history does not conclusively require globally consuming a failed first
attempt. An owner policy question is pending; current rate, killer Luck and
payout authority remain unchanged. These source assessments do not pass the
original unimplemented repair/oracle checklists.

### E008 installed checkpoint - 2026-10-30

On the same PR #83 follow-up branch/HEAD `964e1b7e...`, root installed the five
reviewed bundles listed above at an idle boundary. The independent composed-stage
review accepted manifest `ae261667...391422`: 21 unique reviewed files plus
the verb catalog and two generated S4 PF companions. M3's calibration scenario
declares no feature mods and is ineligible for a PF companion. Three independent
Hands registration insertions compose to `e9427831...`; removing those exact
lines restores the original bytes. Native source is now
`b0ef7db153786f92b4ecc0112932fd2329e30e4b0a7e1bc216bcdbb147516b1e`
(2,205 files); all 270 supplementary hashes are unchanged.

Root freshly rehashed all 6,290 E007 consumed inputs before any source write,
then measured the exact 6,294-file mod overlay after installation:
`b201ef4718d100964f273cebe9a49026bb053e593054e43ab3a25c680422af95`.
The owned shim DLL/stamp remain unchanged; no rebuild or re-pin was needed.
Actual verb generation/check, package-scenario generation/check and
`bootstrap.py --verify` all returned zero without changing the rehearsed source.
The pin remains 25932569 / Build176, executable SHA `232cfb7a...`.

First installed regressions passed: GameLab 350 cases (348 pass, two named
symlink skips), focused tools/planner 242 pass, isolation 19 pass,
archive/graph/ship 114 pass plus one named symlink skip, release 16 pass.
The unchanged audited doctor self-test also passed its 78 outer checks in
15.097 seconds using unique fake-save fixtures under `C:\tmp\claude`, with
source, consumed inputs and checked real metadata unchanged. These total
817 passes and three skips. Four nested fake-save self-test invocations are
not added to that total; the outer green result does not independently prove
the two quiet generated-content verifier children returned zero.
Report-only `doctor --no-smoke` separately returned green in 28.799 seconds,
with source/inputs and physical teardown clean. No E008 native launch has occurred
at this checkpoint. No line-execution metric was collected: the optional
collector had no reviewed implementation ready, so it was omitted.

Raw receipts are under `gamelab/results/swarm/swarm-20261029/control/`:
`e008-install-receipt.json`, `e008-validation/results.json`,
`e008-doctor-selftest/receipt.json` and `e008-readiness/receipt.json`.
Independent inventory/component reviews are under `reviews/*/E008/`.
The stage preserves an initial Windows command-format guard refusal and a
later protected-stamp read refusal. The retained second stage was finalized
without replaying it or claiming a worker protected-input measurement; root's
actual before/after maps supply that condition. Neither refusal was a game trial.

The exact courier source proposal is reviewed for a later boundary, with its
disk adapter and forced empty-town fixture still absent. A separate settings
coverage draft remains unapplied; independent review found teleport/stationary
pet false-pass risks and restoration/cleanup gaps, which must be corrected in
an immutable follow-up. E007 native results and the pose visual failure keep
their actual source epoch and limitations. New AS compilation, 49-case typed
calibration plus three real-item reads, original-product channel baselines,
eight corrected pose images, broader product/ordinary/packed/co-op work and
the final campaign closeout remain unfinished.

The installed tracker amendment command has now strengthened the native
transport task with its explicit preparation dependency and producer/consumer
paths, and made that native contract a prerequisite of Gambler lifecycle tests.
Both changes used public task-revision CAS, preserved the original checks/scopes
and recorded before/after definitions. No canonical task definition was edited
by hand, and the new prerequisites are not passes.

### E008 first native failure and owned cleanup - 2026-10-30

The sole E008 native trial `20261030-171920-null-payload-lab` failed during
fixture materialization, before scenario/gameplay assertions. On pin
25932569 / Build176, the engine rejects primitive `bool &inout` at calibration
source lines 5:52, 13:50 and 18:49. Pass 1 exited zero and supplied the sole
completed live verification; pass 2 logged shim hooks but did not complete live
verification, then the owned harness killed it after 30 seconds and recorded
exit 1. Outer 10/inner 4 assertions agree on the failed clean-exit assertion;
the final result is FAIL, not partial, with dirty teardown for that exit.
No screenshot was produced. No `mod-all` or downstream E008 case started.

Source `b0ef7db1...` and all 6,294 inputs `b201ef47...` stayed unchanged.
User config, saves, install resources, build, focus and input-desktop checks
passed. Root independently confirmed no live game, lock or lifecycle owner,
the exact owned dirty run and cause, unchanged pin/source/inputs, and resolved
only lab scratch targets within this worktree. After retaining the raw failure
and peer review, root recorded it once through `record-batch`, blocked SMOKE,
and ran the documented `python -m gamelab reset`. It returned zero in 2.928
seconds, killed nothing, wiped only lab saves/appdata, and preserved the failed
run's raw hashes and all frozen source/input hashes. The claim was released
and phase returned to idle; SMOKE remains harness-blocked and calibration
preparation was reopened. This cleanup neither repairs source nor passes a gate.

Failure review: `reviews/host/E008/SMOKE.null-payload.failure.review.json`;
actual cleanup receipt: `control/e008-owned-reset/receipt.json`, both under
`gamelab/results/swarm/swarm-20261029/`. A new one-file source proposal
`df484ff1...` replaces the rejected primitive references with a local shared
parse-state handle, preserving cumulative parse failure across vectors and all
49 construction bodies byte for byte. Independent source/API review accepts
the proposal; engine compilation/load and 49-case/three-real-item calibration
remain unproved. The E008 offline passes keep their declared scope.

### Boss-key owner decision - 2026-10-30

The user selected **preserve current per-killer attempts**: each distinct killer
keeps its first attempt, with at most one successful party payout. Current drop
rate, killer Luck and payout authority remain unchanged. The proposed global
first-failed-roll consumption repair is not the intended behavior. Its old
premise/history must receive an explicit tracker disposition, with bounded
verification of the selected policy and genuine co-op limits kept separate.

### E009 minimal compiler repair and current load gates - 2026-10-30

Root installed only the independently reviewed calibration AS change
`80a6eb0a...` to `7aff086d...`; no case body, primary codec, consumer, fixture,
registry or product file changed. The one-file stage `23bc427e...` and root
guard were independently reviewed. A rehearsal tail-normalization refusal was
retained; the approved local declaration was then included in the read-only
equivalence proof without replaying the patch. Actual first redirected verb
generation produced the same 210-entry catalog and no derived delta.

Native source is now
`d3cc76078448da621a73ad33e5cc1d1899943c349d8b31897d1c399cf0177144`
(2,205 paths); all 270 supplementary hashes remain unchanged. Root freshly
matched the full 6,294 E008 inputs before writing, then measured the exact
one-file overlay:
`ab179e961bf8d6a3e00149c4450e1bfd50d37ea5fb6bb025415ce23804249153`.
The shim source/DLL/stamp, pin 25932569 / Build176 and executable remain
unchanged. Actual verb generation/check and PF check returned zero with no
source drift; no new bootstrap rebuild/verification is claimed.

The actual E009 matrix passed 739 cases with three named skips: GameLab
348 pass/two skips, focused tools/planner 242 pass, isolation 19 pass,
archive/graph/ship 114 pass/one skip and release 16 pass. The separate 78-check
doctor self-test was not rerun and keeps E008. Report-only
`doctor --no-smoke` separately returned green in 91.329 seconds with actual
source/inputs and physical state stable.

The corrected-source minimal trial `20261030-174942-null-payload-lab` passed
20 outer/14 inner assertions across three clean verified boots in 31.3 seconds.
The full-stack trial `20261030-175248-mod-all-lab` passed 17/11 across one
verified boot in 15.4 seconds, with 42 features, three libraries and three lab
modules enabled exactly once, unpacked, and no Workshop duplicates. Both are
on the pin above, with source/input maps unchanged, no final error/partial/drift,
and clean teardown/user config/save/res/focus/input-desktop guards. Root and an
independent reviewer inspected actual screenshots and summary identities.
Primitive-reference compiler diagnostics are absent. Raw baseline diagnostics
remain: minimal logs 11 ERR each with 50/116/96 warnings; full-stack 15 ERR and
102 warnings in widget/AddChild/weather/layout families. These are scoped load
passes, not error-free engine or feature-mechanic proof.

Both load rows were recorded once and SMOKE verified at E009 revision 40;
the runtime claim was released and phase returned to idle without a reset.
The original E008 failure remains FAIL. Compilation of the fixed helper is now
established; 49 numeric/refusal cases plus three real-item reads, current input
and crit-helper contracts, channel/payment/cancellation, all eight pose images,
ordinary/packed/co-op and final campaign closeout remain unfinished. Raw
receipts/reviews are under the campaign's `control/` and `reviews/host/E009/`.

### E009 host completeness, prerequisite contracts and nonfinite failure - 2026-10-30

The current host total is **832 passes and three named Windows symlink skips**.
After the initial 739/3 matrix, root executed six generated Forgemaster
invariants and 87 cases from 13 previously omitted test files: 48 developer-tool,
33 build/import/art and six guard/HPS cases. Fresh owned scratch directories and
source/input guards were used. Independent H3 revision-02 reconciliation maps
all 754 static definitions in 72 test files plus compiler tests to current IDs;
16 parametrized definitions produce 97 IDs. This establishes receipt
completeness, not branch, AngelScript or native gameplay coverage. Separate
doctor/saves CLI evidence remains at its recorded E008 epoch.

On unchanged E009 source `d3cc7607...` / 2,205 files and consumed inputs
`ab179e96...` / 6,294 files, input trial
`20261030-181757-qa-firearms-input-sequence-lab` passed 15 outer/9 inner checks
in 45.7 seconds. Its explicit 36-module forced fixture produced 31 normal input
writes, four completions and 32 cursor rows, with owned cursor restoration and
releases. Clip 10→9→8 and two target HP drops establish the declared one-point
posted-input contract; no global projection, fallback branch or exact balance
claim follows. Crit trial `20261030-182225-qa-specs-crit-contract-lab` passed
15/9 in 32.6 seconds with eight modules: set/readback, rank rebuild retention,
restore/readback and timescale restoration. Zero rolls/crits and empty trials
make this a helper contract only. Both were independently audited and recorded
once; NATIVE-CONTRACTS is verified at E009 revision 38.

Numeric trial `20261030-183206-qa-item-identity-contract-lab` then **FAILED**:
44 of 49 calibration cases passed; Float NaN/infinity and Double
NaN/positive/negative infinity were incorrectly accepted as complete typed
payloads. The seven structural/ByteArray refusal controls passed. All 49 bot
observations match actual GL replies. The precise engine comparison/literal
mechanism is unproved. The gate correctly prevented item equip and all real-item
reads, so this is not evidence of an item-stability defect. Fixture/cheat setup
is a separate declared intervention.

The failed trial exited 1 with clean teardown and stable pin/source/inputs/user
guards. Root attached two failed and one blocked named checks, marked the task
reproduced at revision 8, released ownership and returned to idle after fresh
process/lock/build checks. No reset or unchanged retry occurred. Exact failure
review: `reviews/release-modules/E009/m3-native-item-failure/review-index.json`
(`db291745...`). Reviewed, uninstalled patch `3b79c9f8...` validates existing
native formatter text with a bounded ASCII grammar, preserving all 49 cases and
finite formatting. Its source acceptance does not establish compilation or
runtime correctness; the unchanged 49-case/three-item contract remains required
after integration. Gambler item-preservation consumers stay blocked.

The selected boss-key policy is also dispositioned through the public tracker:
old global-first-failure premise deferred, current per-killer policy CONTRACT
verified, with separate source-design/local/real-co-op tasks. Each distinct
killer retains one attempt and successful party payout remains capped at one;
no balance/source change was made. Original-product Forgemaster baselines and
corrected pose visuals remain separately admitted work. Broad ordinary,
lifecycle, packed, real-co-op and final closeout gates remain unfinished.

### E009 channel setup and corrected pose failures - 2026-10-30

Original payment trial `20261030-185007-qa-forgemaster-payment-repro-lab`
returned raw FAIL/exit1 with 16 outer/10 inner checks and clean teardown on
unchanged `d3cc7607...` source / `ab179e96...` inputs and build 25932569/B176.
P0 character/rank2 setup succeeded, but its four observed cardinal clearances
were 30/40/100/30px against the unchanged 200px gate. The 240/10 terrain request
was capped at 48 cells and marked truncated; this observation cannot establish
global absence of a suitable lane. No body/native channel request or effect
occurred. P1–P3 remained explicit causal unrun rows. Root recorded independently
reviewed controlled-native blocked evidence, preserved raw FAIL, released clean
ownership and did not reset/retry. Payment is harness-blocked; cancel was not
run because it shares the failed setup. New lane repair/integration dependencies
were added to both tasks without removing any original obligation.

Corrected pose trial `20261030-185659-fix-firearms-poses-lab` also returned
FAIL/exit1 with clean source/input/build/user/finality/teardown guards. Its legal
navigation anchor and settled camera bound correctly. The idle rifle image had
a valid bracket with model token2; the firing bracket c37/c38 changed cached
model3→4 across five frames/165ms, with the same rifle item token2, actor,
world, position and camera. The strict guard aborted; six later images stayed
unrun and 14 expected flags were absent. Root and reviewer viewed both actual
original PNGs: the central actor is visible without the previous roof cover,
but this does not certify exact pose angles or the required eight images.
Controlled-native and visual failures were both retained; task revision11 is
harness-blocked, ownership released, no reset or unchanged retry. A nullable
original model followed by native lazy model creation is a source explanation
under review, not a directly observed full runtime mechanism or established
product defect. Binding guards remain intact.

Exact reviews: `reviews/specs-modules/E009/S4-CHANNEL-PAYMENT-NATIVE/`
(`e03880c4...`) and `reviews/combat/E009/F1-NATIVE-POSES-20261030-185659/`
(`d5280b35...`), under the swarm results directory. E009 now has seven distinct
native trials: four narrow accepted prerequisites and the three retained
nonpasses (numeric, channel setup, pose binding). E007/E008 trials keep their
own epochs.

The source-only boss-key ORACLE is verified with its additive enabled/pool-add
amendment; LOCAL now explicitly depends on new observer and driver integration
tasks. The unrelated instant trap-cancellation premise was independently
withdrawn and its original task deferred without passing either original check;
a distinct cycle-start activation source contract is verified. Actual traps,
key effects and real-peer behavior remain separately open.

Uninstalled source-reviewed M3 numeric and L1 settings drafts passed one ignored
five-file source-stage rehearsal: exact reconstruction, two Python AST parses,
two scenario parses, unchanged installed source and 270 supplementary hashes.
This prospective stage is not an installed E010 epoch. Redirected metadata,
actual integration and affected runtime checks remain required. The separate
three-reference Gladius identity correction is source-reviewed and released;
its previously installed custom damage producer is unchanged. Broader current
gameplay, ordinary/lifecycle, packed, real-co-op and final sign-off remain open.

### E009 magazine aim mismatch and fixed E010 scope - 2026-10-30

`20261030-191430-qa-firearms-magazine-edges-lab` returned FAIL/exit1 on unchanged
E009 source `d3cc7607...` (2,205 paths), inputs `ab179e96...` (6,294 paths),
and build 25932569/B176. All 23 rows were retained: 14 positive and nine nonpass.
All 16 firing cycles reached expected ammo/static-modifier endpoints, including
the borrowed-ammo intermediates, but all 80 birth-correlated dummy instances
stayed live at 500/500 HP in 32 complete snapshots. The 21 reused native IDs
were correlated by birth and cycle; no disappearance-to-zero damage credit was
accepted. Eighteen input completions and 51 clear wall/tile rays were retained.

Sixteen native LogAim rows, each bound between its cycle's HP reads, show
engine direction 45° versus gun −151.9° and cursor offset (−384,−216); the fans
span 25–65°. Combat's KBM path intentionally uses the distant cursor instead of
the supplied AimDir, and this case made no cursor/inputtarget binding. This is
a demonstrated fixture aim mismatch. It does not prove a product damage defect
or the exact projectile collision path. Prior `181757` input-release evidence
was mapped to its named check without rerunning or widening its scope.

The exact-case receipt wrapper was independently reviewed before use: only
this task/scenario/path/SHA may use the scenario's existing 4,500-second launcher
budget plus 240-second parent cleanup margin. No scenario or GameLab safety gate
changed. Actual finality/source/input/scenario/pin/user/isolation guards were
clean; root retained the controlled-native FAIL, marked the task harness-blocked
at revision5, released ownership and returned to idle after fresh physical
checks. No reset or unchanged retry occurred. Review index:
`reviews/specs-modules/E009/F1-MAGAZINE-BOUNDARIES/20261030-191430-qa-firearms-magazine-edges-lab/index.json`
(`2032299e...`). E009 now has eight distinct native trials: four narrow accepted
prerequisites and four retained nonpasses. The portable metadata snapshot at
E009/r2282 predates this eighth trial and remains explicitly dated.

Two separate ignored candidates have accepted actual pure-test receipts:
12 cache/restoration model controls and 20 LastStats readback controls. These
are not new installed-E009 host coverage or AS/native/visual proof. The first
S4 lane overlay recorded all 50 individual controls OK (13 navigation, nine new
lane, 28 S4), with exact origins/input hashes stable, but its parent captured a
null OS child exit code. Full offline acceptance is withheld. The first run and
that finality gap are retained; a distinct capture-only recovery is under review.

The next E010 source integration is fixed at five bundles: M3 finite numeric
refusal, L1 settings oracle corrections, C2 Gladius identity references, S4 legal
lane navigation and F1 stable base-model cache. Its separate proposal has 14
disjoint paths, three new files, and explicit cross-context composition checks.
It is unexecuted and blocked on accepted S4 offline finality. The earlier exact
two-bundle rehearsal completed with zero generated delta; that result is not
promoted to the combined proposal. Root installer guards remain unexecuted and
require final pins, a clean idle boundary and fresh full input equality.
LastStats plus explicit magazine cursor-fixture work are reserved for the next
cycle. No E010 source has been installed. Broader gameplay/lifecycle, packed,
genuine co-op and final campaign completion remain open.

### Genuine co-op tests explicitly deferred - 2026-10-30

The user selected **Explicitly defer genuine co-op tests** in response to the
second-machine/player prerequisite. This changes execution scope without granting
multiplayer coverage. Original co-op checks/history remain retained with explicit
deferred dispositions; mixed tasks retain their solo obligations. Source and
network-contract review, all solo controlled/ordinary/lifecycle/packed work, and
the fixed E010 repairs continue. No simulated peer or source-only result may be
promoted to a genuine co-op pass.

Root applied all eight reviewed pure remote-test deferrals through public CAS,
seven leaves before their M6 provider. Original definitions/checks/scopes/evidence
were preserved; no source/offline/solo dependent was retired. The reviewed
decision is `evidence/coop-deferral.E009.r2336/user-decision.json`; the terminal
execution record is `control/genuine-coop-deferral-receipt.E009.json` under swarm
results. These are explicit exceptions, not multiplayer passes or campaign
completion. All other unfinished obligations remain.

### E010 actual integration and installed host gate - 2026-10-30

Root installed the exact independently reviewed five-bundle stage: 14 disjoint
paths, 11 preserved originals and three new Python files. M3 finite numeric
refusal, L1 settings oracles, C2 Gladius identity, S4 legal lane navigation and
F1 stable base-model cache are now installed. No original Forgemaster product
repair, LastStats or magazine cursor candidate was included. Final stage
`238119c0...` and root guards `23d6c358...` were reviewed before use; actual
registration and installation returned zero, with no reset/re-pin/rebuild/native
launch or user-data modification.

Fresh actual root input equality preceded all writes. Native source is now
`46bf627498aa14b70d2fc0bad191714a6fe549d0493cae69f49426d9959d9951`
(2,208 paths), with all 270 supplementary hashes unchanged. Full consumed input
map is `5cd369daaa4de3cfdc56753f26ba4ac368829bed684c35e21ec0ba15901082b7`
(6,294 files), exactly the three declared AS deltas; the protected shim DLL/stamp
pair is unchanged. Actual verb generation/check and PF check returned zero,
210 verbs and no generated delta. Root install receipt `2453469b...`; actual
input record `f7618b4e...`. E010 was captured through public CAS.

Nine installed host processes returned OS exit0 and produced 853 passes plus
three named Windows symlink skips: 856 unique IDs. The new pose-cache 12 and
navigation nine methods are included once. Independent H3 reconciliation maps
all 775 static definitions in 74 test files plus three CLI sources, with all 77
source hashes matching; 16 parametrized definitions account for 81 extra IDs.
Doctor/saves standalone self-test evidence remains historical E008.

The original matrix parent exited1 because its CRLF-sensitive unittest summary
reader marked three successful groups nonpass. Original receipts, flags, raw
logs and exit1 remain immutable. A separately source-reviewed read-only analysis
ran once, exit0/0.564 seconds, reconciled all raw/JUnit IDs, nine child exits and
20 captured source/input/supplementary/physical guards, and reran zero tests.
It does not convert the original matrix to exit0. Independent host acceptance
`62f32193...` records that distinction; ROOT-INTEGRATION-E010 is verified at
revision11. These are host checks, not AS/native or complete-code coverage.

Actual report-only `doctor --no-smoke` returned green in 154.543 seconds with
source/input maps stable, no game process/lock/lifecycle, clean teardown and no
build mismatch. All 24 source inventories and BASELINE have current E010
source-only attestations. Current native compilation/load, 49 numeric cases plus
three real-item reads, original channel consumers, full pose images and broader
ordinary/lifecycle/packed tests remain separate unfinished gates. Eight genuine
co-op execution tasks are explicitly user-deferred with no multiplayer credit.

### E010 first minimal native failure and fixture-cache trust - 2026-10-30

The sole E010 native trial `20261030-203231-null-payload-lab` returned exit1/FAIL
on source `46bf6274...` (2,208 paths), consumed inputs `5cd369da...` (6,294 files)
and pinned build 25932569/B176. Fresh-profile pass1 exited `3221225477`
(`0xC0000005`) during shutdown after initial profile creation, before any GL
boot. Pass2 and pass3 exited zero and the final pass rendered isolated town;
they do not clear the first failed exit or dirty teardown. All 20 outer and
14 inner assertions are retained. Full-stack was not started.

The preserved 1,978,340-byte dump (`386d4987...`) reports a read fault at address
`0x28`, instruction `HWR2.exe+0x15D4B`. Bounds-checked dump metadata establishes
that address interval, not an originating cause or a product defect. Actual logs
show no compiler fatal; baseline errors and warnings remain retained. Independent
failure index `reviews/host/E010/SMOKE.null-payload.failure.index.json`
(`039eb5ed...`) records these limits.

Source review found a separate harness defect: `finish` records a failed exit
without aborting `materialize`, which continued and published cache
`town-paladin.25932569.bb126ec9`. Reset preserves fixture caches, so a later
unchanged cache hit would skip the failed stage. Copy-only forensics preserved
all three cache HPS files and isolated saves/appdata (eight files, 20,032 bytes),
rehashing unchanged originals and copies; index `d0b2f9b6...`. A fail-closed
materialization/cache-trust repair is being drafted. This does not fix or explain
the native AV.

Root freshly observed no game processes or runtime/lifecycle lock, with matching
pin and this exact owned dirty teardown. The independent failure was attached,
SMOKE marked harness-blocked at revision45 and released, and source coordination
returned to idle. No reset, retry, cache deletion or full-stack admission occurred.
Current native numeric/item/channel/pose and broader solo/lifecycle/packed work
remain unfinished; genuine co-op execution retains the user's explicit deferral.

After preservation, root ran the documented owned `python -m gamelab reset`
once (exit0). Fresh full-visibility checks again established no game, runtime or
lifecycle owner, the exact failed run/reason, matching build and unchanged source
and consumed inputs. Reset killed nothing, cleared isolated saves/appdata and
recorded clean teardown; all three cache files remained byte-identical. Receipt:
`control/e010-owned-reset/receipt.json`. The original run remains FAIL with dirty
teardown, and no retry, current native pass or AV resolution is inferred.

### Candidate E011 combined rehearsal - 2026-10-30

Three reviewed QA repairs were composed in one ignored normal repository layout:
H4 failed-pass/cache trust, F1 magazine cursor fixture with a portable test
binding, and M5 LastStats oracle/route prerequisites. Source review rejected the
first H4 draft's dangling-junction dispatch before execution; a distinct amended
draft adds no-follow ancestor checks and two refusal controls. The rejected
packet remains immutable and unexecuted.

Root ran the final selection once: 13 cache controls, 24 magazine controls,
20 durable LastStats controls and 11 existing restart neighbors, all 68 passing
without skips. Syntax/JSON and scoped package metadata generation/check also
returned zero. Actual parent exit0 (`70bbed`), four original child streams,
stage-local origins and complete receipts are retained. The sole generated
delta is the mapped LastStats standalone PF scenario (`ac472e08...` to
`0ed8863e...`). There was no bytecode or installed source change. This candidate
result is distinct from E010's 853 installed host passes and historical pure
trials; it supplies no native board, aiming, cache reuse or AV-resolution proof.

Independent final preinstall acceptance (`bbdf210a...`) binds exactly 11 paths,
six originals and five new files, to prospective source `23501a56...` (2,213
paths). Actual source remains E010 `46bf6274...` (2,208 paths); consumed inputs
are expected unchanged but require a fresh full root measurement before writes.
ROOT-INTEGRATION-E011 is registered/claimed for the guarded installation and
subsequent installed checks. No new epoch or native trial has been recorded.

Separately, 42 existing component tasks received independently mapped current
source/retained host evidence through public CLI: eight release/combat, 27 host
and seven specs/settings tasks. No tests were repeated for these closures.
Original parser nonpass, Windows skips, partial tasks and native gaps remain.
The accepted portable metadata snapshot is explicitly E010/r2451; these later
closures do not rewrite that snapshot. H4 cache draft and M5 LastStats draft are
now verified for their declared source/pure scopes only.

### E011 installed checks and current load gates - 2026-10-30

Root installed the reviewed 11-file proposal after fresh source, supplementary,
build, full consumed-input, process/lock and clean owned-teardown checks. All six
originals were backed up before atomic replacements; five files are new. The
unexecuted first installer draft's helper-pinning and rollback-publication
findings were corrected in a separately reviewed guard. Actual installation
returned zero and captured E011 through public CLI. Source is
`23501a56ba4dde910117d1380766f7cda640d8965b410f18ca911627ec7be421`
(2,213 paths), all 270 supplementary hashes unchanged. Full consumed inputs were
freshly measured before and after: `5cd369da...`, all 6,294 files unchanged,
including the protected shim pair. Actual install receipt: `e6d3e327...`.

One installed affected GameLab suite returned zero: 428 unique methods,
426 passes and the two named Windows symlink-privilege skips. This includes all
prior 371 methods and exactly 57 new controls (13 cache, 24 magazine, 20
LastStats). Both verb and package-scenario metadata checks returned zero; no
default regeneration was performed. Source, supplementary, build, inputs and
physical guards remained stable/clean. Independent installed acceptance is
`fb92bf50...`; ROOT-INTEGRATION-E011 is verified at revision10, and all 24 source
inventories plus BASELINE have E011 source-only attestations. Other E010 host
executions retain their actual epoch. The same-session E010 doctor remains its
historical setup result; no E011 doctor rerun is claimed.

The first E011 minimal trial `20261030-213147-null-payload-lab` passed with
20 outer/14 inner assertions and three clean process exits. The v2 fixture cache
was absent at admission and was created by clean preparation passes 1 and 2;
the measurement pass rendered isolated intro town. Full-stack trial
`20261030-213439-mod-all-lab` then passed with 17 outer/11 inner assertions,
one clean exit and a verified cache hit. Native readback lists exactly 48
enabled unpacked modules: 42 release features, three libraries and three lab
mods. All three original images were inspected. Retained baseline diagnostics
are not described as universally clean logs.

The v2 cache marker and three HPS files were copied and rehashed after both
terminal trials, explicitly not reconstructed as a pre-full-stack snapshot.
Their creator/clean-pass fields and byte map match; the three original legacy
cache hashes remain unchanged. Independent load acceptance `33ed4935...`
verifies SMOKE at revision50. Fresh full-visibility ownership checks found no
game/locks/build drift and the exact clean full-stack teardown; tracker returned
to idle without source edits, retry or reset. The original E010 AV remains
unresolved and retained. Input/critical-helper, numeric49+3, actual feature,
ordinary/lifecycle, packed and all other unfinished scopes remain separate;
the eight genuine co-op tasks retain explicit user deferral.

### E011 primitive contracts and bounded consumer failures - 2026-10-30

Current E011 source remains `23501a56...`/2,213 paths and inputs
`5cd369da...`/6,294 files, build 25932569/B176. The E010 bootstrap AV cause
remains unresolved; current cold/load success does not explain it.

- Native input `20261030-214443-qa-firearms-input-sequence-lab` and helper
  `20261030-214729-qa-specs-crit-contract-lab` passed with stable source/inputs
  and clean teardown. Scope is one legal-point movement/ammo/HP/input-release/
  cursor-restoration contract, and one wizard skill's zero-roll query/set,
  unrelated-orb rebuild/readback and restore. No global projection, exact damage,
  chance, pose, ordinary or co-op proof follows.
- `20261030-215459-qa-item-identity-contract-lab` failed real-item setup after
  all 49 calibration expectations passed: 37 accepted payloads and 12 expected
  refusals. Ordinary `equip ... rare 1` returned actual quality 2; strict setup
  required quality 4/ilvl 1. No item-identity request/read occurred, and teardown
  was clean. Real-item stability/preservation remains blocked. An existing-kit
  setup correction plus three driver controls is an uninstalled draft: pair002
  retained one old failure and 18 candidate pure passes; independent review is
  pending. Optional Gambler kit setup and its fake adaptation remain pending.
- `20261030-222443-fix-firearms-poses-lab` terminated FAIL/OS1 with clean
  teardown and stable source/inputs. Five rifle flags and two bound captures
  succeeded, then anchor return failed; ten later flags and six images were
  unrun. Root inspected the two captures and end frame; all-eight/angle/per-hand
  proof is absent. Independent review retained controlled-native and visual nonpasses. Root
  accounted clean physical ownership, released the claim and thawed without reset.
  The return reported arrival inside tolerance, then settled 2.234px from the
  anchor against the unchanged 2px guard; a separate input-release repair is
  being drafted. A separately admitted standalone farming baseline is running. Retain the
  earlier E009 model-binding failure separately.

Actual feature, lifecycle/ordinary, packed and other unfinished scopes remain
open. Eight genuine co-op tasks retain explicit user deferral. No draft/fake
result is promoted to installed or native evidence.

### E011 controlled farming, magazine geometry and helper recovery - 2026-10-30

Source remains `23501a56...`/2,213 paths, input map `5cd369da...`/6,294,
build 25932569/B176. Farming standalone `20261030-222936` passed 15 outer/
9 inner assertions and all 12 declared predicates. Controlled setup spawned an
absent farmer and used gold/teleports; actual can purchase cost 200, seed 20,
water changed 4->3->4, and already-watered refusal was observed. Debug visual
handle counts 0->3->6 are not rendered-stage proof. Cycle `20261030-223602`
passed the same assertion prefix and six predicates: abort preserved runs0 and
crop0/2; forced Failed endings counted1 then2, producing dry and watered ready
crops. Neither is natural death, successful ordinary play, harvest, reload,
Generosity or packed proof. Both supplemental reviews are attached to
M3-FARM-LIFECYCLE, which remains reviewing/unverified with its four checks open.
Root inspected both end images; no full farm-art claim follows.

Magazine dispatch001 failed before launching a child while hashing frozen
inputs: `MemoryError`. Windows showed an abandoned campaign-owned historical
E009 read-only PowerShell extractor, PID20568, using about96GB private memory.
Root preserved PID/creation/parent/full command and owner acknowledgement.
`Stop-Process` raised NullReference and left it present; a separately recorded
.NET exact-PID termination verified it absent. No other process or game reset
was targeted. The exact internal allocation mechanism remains unproved. Full
6,294-file fingerprint and physical/build gates then passed unchanged. The
tracker protocol now requires retaining launcher handles and reconciling empty
output/unfinished helpers across compactions. Dispatch001 is not a native trial.

The one new native magazine trial `20261030-224547` (dispatch002) ended FAIL/OS1
with clean teardown and all source/input/ownership guards true. It retained
three setup PASS rows and one fixture error; its first five-ray certification
found a wall at47.437px on one ray. Input was not dispatched and measurement
remained UNRUN. This grants no new shot, damage or cursor-binding evidence;
the historical 191430 sixteen zero-HP-delta cycles remain distinct. Root viewed
the actual end image. Keep the ray guard and repair legal anchor selection;
no unchanged native retry or product damage defect is inferred.

The exact four-file town fixture composition passed syntax and 18 pure controls
and independent review. The reviewed159-line installer is placed but unexecuted;
E012 and native49+3 proof do not yet exist. E013 Pilot release and fan geometry
work remains ignored draft work, outside the town composition. All unfinished
feature, ordinary/lifecycle and packed work remains open; eight real co-op tasks
retain explicit user deferral.

### E012 town fixture install and installed regression gate - 2026-10-30

The exact reviewed four-file composition is now installed: both numeric/item
and disabled-window Gambler setup use the existing deterministic `kit` path;
three orchestration controls are new, and the existing typed-routing fake now
acknowledges that setup path. Strict Rare4/ilvl1, all49 calibrations, three item
reads and all transaction predicates remain unchanged. No product, AngelScript,
verb or scenario data changed. Three originals were backed up, one file is new.
Root's admitted159-line guard returned OS0, captured E012 via public CLI and
matched prospective source `a0f59a36e1a46d60ac0c0d77718b64e9ae05f59e3aebb04564bebd4191888ba1`
(2,214 paths). Receipt `fcb6ad5d...`; actual outer install `b9d34f`/0.
All270 supplementary hashes and all6,294 consumed inputs remained unchanged
(`5cd369da...`). The new input sidecar is byte-identical to E011 (`1f6a7892...`).
Physical checks pinned the last clean224547 teardown; no reset was needed.

One fresh installed GameLab discovery ran431 unique methods:429PASS and the
same two named WinError1314 symlink-privilege skips. Verbs and package-scenario
`--check` each returned zero; no default regeneration or test repeat occurred.
Actual parent terminal104565/0 after initial44239a/session57429; full source,
supplementary/build, input and physical checks remained stable/clean. The18
composed candidate controls are a separate earlier execution, not extra installed
coverage. Current source/provider attestations and independent installed result
review are pending. E012 native load/input/helper/49+3 and consumer scopes remain
unproved. All E011 runs and the E011/r2866 portable snapshot retain their own
actual epoch/date; the original AV, failed pose/fan cases and co-op deferrals
remain open at their stated scopes.

### E012 five native gates accepted and immutable checkpoint - 2026-10-30

All five actual current-source trials passed: warm minimal225912 (16outer/
10inner), warm full230012 (17/11, exactly42features+3libraries+3lab), input230614
(15/9 and9bodyrows), helper-only crit230832 (15/9 and7flags), and corrected item
contract231341 (15/9 and52flags). Sourcea0f59/2214, input5cd/6294 and scenario/
build/isolation guards were stable, with clean native teardown each. These are
separate scopes, not five whole-feature passes. Existing v2 cache provenance
remains E011213147; both new load cases were warm. Vanilla baseline ERR/WRN
families remain; no original AV cause or new cold-bootstrap cure is claimed.

The input contract observed one legal point, two actual HP drops/clip10->9->8,
stationary release pairs and31 actionframes plus1neutral/32 owned cursor samples
with original buffer0 restored. Critical helper independently read forced and
rebuilt1/0 and restored0/.05; both probes used zero rolls and trials remained
empty. No chance/damage/StaticCharge/global-projection proof follows.

The item run's49cases contained37 accepted payloads and12 exact refusals. The
existing kit created actual Rare4/ilvl1 mainhand_mace_01 with two modifiers;
reads c57/c58/c59 were complete, untruncated,10nodes/depth1 and identical typed
payloadSHA06c1891b815dbce5e96dfbf62101ba8b606fa1d9b082f9611f8d5193170fade3.
Final metadata stayed unchanged. Independent all-three-check acceptance3e53269f
verifies M3-ITEM-TRANSPORT-CONTRACT at revision18; SMOKE55 and NATIVE-CONTRACTS50
are current. This proves one real item, not all slots/bag/stash, transactions,
persistence, ordinary acquisition or co-op. Historical E009/E011 failures remain.

After fresh physical accounting/thaw, root copied canonical state unchanged to
an immutable E012/r3112 snapshot (SHA0a3b96d1...). That idle snapshot has358tasks;
counts are bookkeeping, not coverage/completion. Portable metadata assembly uses
that snapshot and excludes later work. The next initial controlled Gambler
consumer is running under a fresh source freeze. All unfinished work and eight
genuine co-op deferrals remain explicit. No test or successful native retry was
run solely for counts.

### Later E012 consumer failures and six-source repair preparation - 2026-10-30

The dated E012/r3112 portable snapshot excludes these later trials. Current
E012 source/input remains a0f59/2214 and5cd/6294; no E013 installation yet.

Gambler232222 was a valid controlled product reproduction, not setup failure:
Rare4/ilvl1, openHWPGamblerMenu and disabled-setting readback0 passed. Three UI
callbacks were each acknowledged once; their aggregate changed gold100000 to
97900, tokens3 to2 and two exact typed modifier IDs, with the menu still open.
This is not per-action atomic attribution. Later zero reenable charge followed
an explicit no-open-window response after Use closed the stale interaction;
it is not a second pricing defect. Native19outer/13inner had only the bot
assertion false, no error/partial/drift/timeout, all guards true and clean exit.
Independent controlled failure1c56e2c4 was recorded; no unchanged retry/reset.
Shared source audit correctly treats integer0 as false and finds synchronous
host notification; no Core settings patch is justified. Gambler cleanup skips
paused frames while its menu pauses play, and stale actions lacked live guards.
The cached enabled value was not sampled natively. Reviewed two-file repair
05cff822 closes only the owned menu and gates new actions; seventeen authored
methods including FinalizeGame/cost/RNG/settlement stay unchanged. Source policy
has no upfront escrow: ordinary close already abandons the unpaid timer owner.
Pending-hand native timing/conservation remains unproved.

Witch Hunter shortpilot233149 ended ordinaryFAIL: no floor exit before natural
death, HP145 to-2 after one fight, XP+145 and zero gold. Source/31outer/25inner
and teardown guards were stable/clean; only ordinary bot expectations failed.
Setup/ranks/starter, selected reload and later separate435damage/town-return
checks passed at their own scopes. Wolf-after data was a no-spawned-player
refusal converted by the bot to[], not a valid empty census or summon defect.
The exit path was accepted; the controller walked through threats until low HP
and then died during kiting. Physical retreat blockage and any class/input bug
remain unproved. The failed trial is retained once; long boss route is held.
An opt-in Python early-combat/dead/census strategy is an ignored E014 proposal,
not a balance buff, new native pass or part of E013.

Current E013 preparation selects six files: immediate Pilot arrival neutral,
three fan-navigation Python/test files, and two Gambler product scripts. Seven
bounded pipeline tasks and three additive consumer dependencies are registered;
source-only Pilot/Gambler draft review and source/offline fan review are verified.
One actual staged38-control run passed (14new+24existing), with all imported
Python leaves stage-local; it does not execute AS or eight excluded model/text
designs. A distinct11-leaf copy retained those nine bytes and added GamblerAS,
without repeating38. Hypothetical six-source projection is a65ff651.../2216;
full6294input projection0494f0ee... changes exactly3namedAS leaves and preserves
all6291others. These are projections pending guarded actual before/after capture.
Original four-file attempt/38receipt/one-AS projection remain immutable. No
source integration, AS compile/load, fixed native replay, pose readability or
fan damage success is inferred. Eight co-op deferrals and all unfinished work
remain open. The original AV cause stays unresolved.

### E013 installed source, host checks and current load trials - 2026-10-31

Root installed the six-file composition: Pilot arrival neutral input, three
magazine fixture/navigation/test files and two Gambler scripts. Four originals
were backed up; two files are new. Actual source is
`a65ff6516786b43af6d571536b518678dc900f46f0198cfbc44c26f5e6d90505`
(2,216 paths). Consumed inputs are
`0494f0eec7c5c685890a1175352709d23b345680b1b4ccbea9f5b448c1917c8f`:
the Pilot and two Gambler AS inputs changed; all 6,291 other inputs, including
the protected shim pair, matched root's actual before/after maps.

The one installed affected suite returned OS0: 445 unique methods, 443 passes
and two named WinError 1314 resource-symlink skips. All prior 431 IDs remain,
with 14 new magazine navigation controls. Both metadata `--check` commands
returned zero; no default generation was run. Independent ROOT-INTEGRATION,
BASELINE and source-inventory acceptance is current for these declared scopes.
The old staged 38 controls are not added to installed execution counts. These host checks alone establish no native consumer, doctor rerun or AV resolution.

Actual cold minimal `20261031-002112-null-payload-lab` passed 20 outer/14
inner assertions with all three boots exiting zero. Full-stack
`20261031-002215-mod-all-lab` passed 17 outer/11 inner assertions, one boot
exiting zero and readback of 48 enabled modules: 42 release features, three
libraries and three lab mods. Both receipts have all guards true, stable a65ff
source/0494 inputs and clean teardown. Root inspected the three original PNGs;
forest-intro/tutorial context is not ordinary progression or feature proof.
The `1beb99cb` namespace was absent at root's readiness measurement and was
created by the cold trial; exact cache provenance is independently accepted. The prior caches remain retained.

Raw root receipts are `control/swarm-e013-smoke-null-001/receipt.json` and
`control/swarm-e013-smoke-all-001/receipt.json`, under
`gamelab/results/swarm/swarm-20261029/`. These establish compilation/load only.
Current input `002655` and critical helper `002853` each passed 15 outer/9 inner assertions and independent review. Input passed all nine rows (two HP drops, clip10to9to8, neutral console pairs, 32 cursor samples/restoration); critical helper passed seven flags with zero-roll readbacks and restored baseline. These do not prove strict pose return, chance/damage behavior or general geometry. Current 49+3 item, Gambler replay, pose and magazine gates remain pending.

Later E012 Gambler `232222` remains a genuine controlled disabled-menu mutation
reproduction. E013 now installs owned-close and new-action guards; fixed native
replay, pending-hand ordering and exact conservation remain unproved. Short
Witch Hunter pilot `233149` died before an exit; wolf-after was a refused query,
not a valid empty census or summon-loss finding. Its separate ignored E014
strategy remains uninstalled. The E012/r3112 portable snapshot predates these
later events and is not an E013 snapshot. The old AV cause remains unresolved;
eight genuine co-op tasks stay deferred and other feature, ordinary/lifecycle,
UI, packed and final obligations remain open.

### E013 current native outcomes and proposed C3 strategy - 2026-10-31

Source remains `a65ff651...`/2,216 and inputs `0494f0ee...`/6,294. The six-file
installation and affected 445-method/443-pass/two-WinError1314-skip suite retain
their independent source/offline acceptance; both metadata checks passed. Cold
`002112`, full `002215`, bounded input `002655`, helper-only critical `002853`
and corrected item `003657` 49+3 gates are independently accepted. These remain
load, one-point input/helper and one-item transport scopes, not broad gameplay.

Gambler `20261031-004047-qa-gambler-disabled-window-lab` passed all seven flags,
19 outer/13 inner assertions, with stable source/inputs and clean teardown.
Disable closed the owned menu and native heartbeats showed unpaused play;
gold100000/tokens3 and the complete typed item payload stayed equal. All three
conditional stale functions were SKIPPED because the window was already closed:
no disabled-backend dispatch/refusal proof follows. Re-enable reopened the one
NPC and one actual reroll cost exactly2000. Only
`disabled-open-window-zero-mutation` is recorded; lifecycle task r12 remains
queued for its other three checks and packed obligations. The earlier E012
mutation failure remains retained.

Pose `20261031-005000-fix-firearms-poses-lab` failed again at strict anchor
return: settled displacement2.234px exceeds2px. Five rifle flags and two bound
small images preceded ten missing flags and six unrun images. Independent
controlled/visual failure evidence is attached; no complete eight-image,
weapon-angle/per-hand or product-rendering-defect claim exists. Clean teardown,
all receipt guards and stable bytes do not turn this into a pass. The parent
remains harness-blocked; terminal-versus-next-callback cause is unresolved.

Magazine `20261031-005421-qa-firearms-magazine-edges-lab` returned OS0/PASS,
15 outer/9 inner assertions,23 exact passing rows and16 complete target-input
receipts. Eight natural cycles plus eight fixed cycles nested in the mixed row
must not be confused with the eight forced external-total/stat rows. Independent
review accepted native input-release and controlled uneven-hand-boundary scopes.
All16 receipts/80birthACKs and168cursor samples (152action+16neutral) reconcile
with released input, owned restoration and cleanup. Initial origin(−528,−48) passed the fan certificate,
so the newly installed blocked-fan navigation branch was native UNRUN. This is
no general route, exact damage/chance, other-gun, ordinary or packed proof.

C3’s corrected short-root pure15 attempt003 passed all15 controls and independent
source/offline review. `C3-ORDINARY-STRATEGY-DRAFT` is verified at r4 for that
proposed composition only; it is uninstalled future E014 work. Attempt001’s
pre-worker WinError206/zero tests and attempt002’s12PASS/three fake errors remain
separate failures. No corrected ordinary native pilot has passed; the earlier
death/refused wolf-after observation remains unchanged.

Root records clean005421 as the last actual game trial; use the canonical tracker
for live phase and claims. F1-MAGAZINE-NAVIGATION-NATIVE separately tracks the
unexercised blocked-fan branch; no repeated16cycle trial is implied.
The portable E012/r3112 snapshot remains dated history until an explicit E013
snapshot. The old AV cause remains unresolved; eight genuine co-op tasks remain
deferred and other feature, ordinary/lifecycle, UI, packed and final gates are
unfinished. No draft/pure result is added to installed or native counts.

### E013 later courier/payment limits and proposed work - 2026-10-31

Source remains a65ff/2,216 and inputs0494/6,294. The portable E013/r3400
snapshot is independently accepted (index64996ac...), but excludes later work.
At dated checkpoint r3482 root was idle after clean `20261031-020718`; use
resume for live phase/claims. The later singleton keys trial is not scored here;
no later keys/M1 verdict is claimed. Earlier epochs and actual current gates
keep their own scopes.

Courier `20261031-011917-fix-pets-courier-lab` returned raw PASS,21outer/15inner
and14botflags, with stable guards and clean teardown. Native evidence supports
one actionable hint/H send, bag1→0, delivery-tab item and local pet leave/back
trip. Capacity suppression was vacuous: the emptied bag chose botline95's
literal `nav=[]`, so no second hover exercised a full satchel. Native menu state
was `paused=false`. Independent evidence accepts supplemental transfer/local
trip and separately blocks the complete declared check; M4 parent is
harness-blocked r5. No capacity defect, exact timer/global absence, full typed
identity, disk/restart atomicity or client behavior is established.

Payment `20261031-020718-qa-forgemaster-payment-repro-lab` returned native
FAIL16outer/10inner solely at trace consumption. The current Python parser
rejected149of161chunks whose host receipt `_t` varied38.768–38.786; native
headers matched. P0 had a valid220px lane,321samples/native completion and raw
body-consumption/owned-raise observations. Payment and consumer effects remain
UNSCORED; P1–P3 were causal UNRUN. This is not payment success or a product
payment defect. Parent r11 is harness-blocked; a two-file/ten-control parser
correction now has source acceptance only (index967b5ab5...); its new10/
candidate31 controls remain UNRUN and the repair is uninstalled. Retain thisFAIL,
the prior lane failure and the prohibition on unchanged retries/cancel work
before a valid bounded parser review/reanalysis.

Read-only generated verification002 returned six namedPASS/zero skips plus
stock `make_forgemaster_risen.py --check` exit0. Before/after manifests retained
the same1,885SDK and290generated files and equal6,294consumed inputs; no default
generation was invoked. This supports data/source scope, not native effects.

Proposed-only work has separate accepted controls: C3strategy15purePASS,
F1arrival14modelPASS and M2observer43hostPASS. All remain uninstalled; M2 C43–C44
are native UNRUN. Their controls do not add to the installed445 or establish
ordinary, endpoint/cause, typed native observer or gameplay proof. H4's six
CLI methods/11 subtests passed one staged trial and independent source/offline
review (completed-stage-001/evidence-index.json, a467d644...). This proposed
repair has no installed, SDK/native build/load or readiness credit; its six
controls are separate from the installed generator's six invariant checks.
Preserve C3's
earlier zero-test staging failure and12PASS/three fake errors, pose005000's
failed2px guard and magazine's unexercised blocked-fan navigation branch.

The AV cause remains unresolved; eight genuine co-op tasks stay deferred. All
remaining feature, ordinary/lifecycle, UI, packed and final obligations remain
open. The dated portable snapshot is not a claim that this full goal is done.

### E014 installed host checkpoint; native gates pending - 2026-10-31

Actual E014 installation applied13 files, retaining nine backups and adding four
files. Current source is
`979025244a8061cae9ce31b978f20274cee3e89fc2a7a7ad809ed6faa91f260f`/2,220;
consumed inputs are
`dc60a85c530918ab10edff4d040f1221a76a666a14ca3ad353dbaa00e9fd28e8`/6,294.
Only `mods/gamelab-pilot/scripts/GameLab/Pilot.as` changed in that input map,
to9a67b588...;6,293 inputs remained fixed. Installed-source peer index6b325d24...
accepts the exact13 composition only. Actual host acceptance is separate,
index6bda6b62.... At dated state r3606 ROOT integration was verified r9 and
released; phase was idle without native/integration claims. Use resume for
subsequent live phase/revisions.

The installed selected host run returned503 methods:501PASS/two named
WinError1314 symlink skips. GameLab491 returned489PASS/twoSKIP; the six CLI and
six SDK invariants all passed. The skipped methods were
`ResourceSnapshotTests.test_directory_symlink_target_and_cycle` and
`ResourceSnapshotTests.test_link_retarget_is_detected`. All three `--check`
commands (verbs, package scenarios and Forgemaster generated data) exited zero.
Before/after source/build,270supplementary paths,1,885SDK files,290generated
files,6,294inputs, claim and physical records stayed equal. Actual receipt
`gamelab/results/e014c-run-001/receipt.json` is5d5cf2a9...; the original144b91
tool/session98418 completed in c4e352 with OS0. This is host execution evidence,
not code/branch/AS/native coverage. Independent source and actual offline
acceptances are separate; neither supplies game readiness or runtime proof.

E014 installs C3 strategy plus the PF scenario mirror, F1 arrival-motion
observation, the courier two-items-to-one capacity fixture, H4 early CLI argument
parsing and S4 host receipt `_t` parsing. The F1 instrumentation is not a motion
controller fix. Gambler product source790d... and its financial behavior are
unchanged. All24 inventory attestations now target E014 source-only. BASELINE
peer indexc0a7823e... accepts only the source/setup checkpoint; BASELINE is now
current at r44. No E014 AS compilation, cold/full load, native
prerequisite contract or mechanics trial has yet established a pass here.

E013 remains historical:11 raw native trials comprise9PASS/twoFAIL, not11
complete feature passes. Courier011917 retains accepted transfer/local-trip
scope and a capacity-vacuous rawPASS; its full case remains harness-blocked.
Key024153 payload-minimum was independently accepted and recorded at task r6;
payload-full/pool-first remain UNRUN. Preserve every earlier failed trial and
bounded scope, including strict pose return and the unexercised magazine
blocked-fan branch.

One guarded offline interpretation of saved historical payment P0 was accepted
at indexd96bbde7.... It returned valid/healthy/payment/consumer-effect true with
no errors on the unchanged161 chunks/321 samples, with one computed spend of
66.499994874. This historical derivative cannot rewrite native020718FAIL,
complete P1–P3 (causal UNRUN), or establish a current E014 payment/native pass.
It remains distinct from the installed parser's fresh host checks and future
engine observations.

M2's five-file observer/evaluator with43 historical host controls and M3's
eleven-output pending observer with22 synthetic methods/29subtests remain
uninstalled and excluded from E014. B1's18 collector controls are source-only
and UNRUN. The accepted portable E013/r3400 snapshot covers its first eight
trials and excludes later work; it is not an E014 publication or full-goal
claim. The old AV cause remains unresolved, eight genuine co-op tasks remain
deferred, and other feature, ordinary/lifecycle, UI, packed and final gates are
unfinished. Prior ledger entries retain their dated scopes.

### E014 load and prerequisite contracts; snapshot caption follow-up - 2026-10-31

On unchanged source97902524.../2,220, inputsdc60a85c.../6,294 and
build25932569/B176, four actual E014 case trials passed independent review.
Cold `20261031-035726-null-payload-lab` passed20outer/14inner and three zero-exit
boots, creating the trusted b702 fixture cache. Full
`20261031-040205-mod-all-lab` passed17outer/11inner and one zero-exit boot with
48mods. Peer load index0cefa1e7... accepts load/preparation only; four boots
belong to two case trials, not four independent load cases.

Input `20261031-042402-qa-firearms-input-sequence-lab` passed15outer/9inner and
all nine rows: one legal-point movement/return, two button presses, clip10→8,
two actual target HP changes, release and cursor restoration. Critical helper
`20261031-042925-qa-specs-crit-contract-lab` passed15outer/9inner and seven flags;
`trials=[]` means no chance/damage rolls. Contract peer index48c70a4c... accepts
the bounded input and one local skill's query/set/independent zero-roll
readback/rebuild/restore only. No pose, payment, global geometry, ordinary,
packed/co-op mechanic or AV-cause conclusion follows.

Root recorded NATIVE-CONTRACTS verified r62/released via d9d39a, dated state
r3634 idle without native/integration claims; use resume for later live state.
The public snapshot caption now names the independently accepted E014/r3606
publication (index9b8ac491...). That immutable snapshot captured zero current
native trials and excludes these four later trials. The old E013/r3400 snapshot
and the earlier native-zero r3606 checkpoint remain historical; neither is
silently promoted. Other unfinished gates, uninstalled observers and eight
genuine co-op deferrals remain open; provider-alias work is separate/pending.

### E014 item/courier acceptance and retained pose/payment failures - 2026-10-31

Source97902524.../2,220 and consumed inputsdc60a85c.../6,294 remain unchanged;
no staged fix was installed. Eight actual E014 trials now account for six raw
PASS/twoFAIL, retaining the prior four load/input/helper trials at their narrow
scopes. At dated state r3832 root was idle without native/integration claims,
last clean `20261031-054611`; use resume for live state.

Pose `20261031-043812-fix-firearms-poses-lab` failed strict return again:
2.234px>2px. Five flags and two inspected bound images preceded ten missing
flags/six unrun images. Independent controlled/visual failure indexda9cb538...
is retained; parent is harness-blocked r34. This is no complete pose/angle or
controller-fix proof. The source-accepted F1 settled-arrival amendment7b918...
remains uninstalled and all24 model methods are UNRUN.

Payment `20261031-045403-qa-forgemaster-payment-repro-lab` is an independently
accepted valid controlled productFAIL (indexe55215b5...), not a parser/setup
failure. All four row contracts passed; P0/P2 healthy consumers passed while
P1/P3 produced unpaid effects. Root recorded reproduced r18 and released the
task. Source-accepted S4a179... is uninstalled; no repair/native pass is implied.
Original E013020718FAIL and its accepted historical offline P0 derivative stay
separate and immutable.

Item `20261031-053121-qa-item-identity-contract-lab` passed15outer/9inner and
all49+3:37 accepted calibrations,12 expected refusals and three real-item
snapshots. Independent index5796d985... supports the three declared transport
contracts; task is verified r32. It does not prove arbitrary item transforms,
trades, equipment lifecycle or later save/restart preservation.

Courier `20261031-054611-fix-pets-courier-lab` passed21outer/15inner/all14flags.
The current fixture genuinely had bag2→1 plus a remaining-item native hover
showing Drop/no Send home. Independent index6dc76cbf... and canonical
controlled-native evidence8c5c199a... accept only `fix-pets-courier`. Rootb720ee
attached that evidence, explicitly released the parent to queued r10 and thawed;
`fix-pets-merchant`/`fix-pets-inventory-level` remain UNRUN. This single positive
case cannot verify the three-check parent. Historical capacity-vacuous courier
proof remains scoped separately.

Original installed host checks remain503 methods/501PASS/two named WinError1314
skips. Separate actual Planner14PASS/seven subtests and staged F2sevenPASS/
87subtests are not added as extra installed methods; F2 remains uninstalled.
B1's18 planned controls stopped at a lineage guard before any method ran,
not18 semantic failures. Root post-accounting2f0293 recorded all15 tracked or
matching PIDs absent and270supplementary paths, including231records, unchanged.
It does not reconstruct the unobserved historical redirected worker PID/base
OS exit; the failed attempt and hold remain retained without an unchanged retry.
P1Unicode four controls and F1's24 models remain UNRUN, and M2/M3 observer
proposals remain uninstalled.

Portable E014/r3606 remains immutable with zero current native trials at capture,
excluding all eight later trials; prior r3634/r3606 and E013 checkpoints remain
historical. The AV cause is unresolved, eight genuine co-op tasks are deferred,
and other feature, ordinary/lifecycle, UI, packed and final obligations remain
unfinished. Tracker operational clarification is staged separately from these
gameplay dispositions; bookkeeping corrections add no test or runtime credit.

### E015 payment repair verified; strict pose guard failure retained - 2026-10-31 (r4165)

Current source0bd0450a.../2,223 and inputsb682b2d2.../6,294, build25932569/B176.
ROOT15 r9 and BASELINE r47 are verified; all24 source inventories and25 selected
source/host provider tasks are current. Host527=525PASS/two named Win1314 skips
and three metadata exits0 are independently accepted at9f870055...; the24 new
controller methods are reference/model scope, not native arrival proof.

Actual E015 native trials:073335minimalPASS20/14 (three boots),073526fullPASS17/11
(one boot/48enabled),075327inputPASS15/9,075719critical-helperPASS15/9,
082037poseFAIL18/12,084030payment-candidatePASS16/10. All game lifetimes/source/
inputs/build were clean. Load peer8ceda04b... retains trustedb3e6/threeHPS and27
old files; baseline GUI ERR11perminimalboot/15full match priorE014, so this is
scoped own-script compile/load success rather than error-free logging or AV cure.
Primitive peer031f23a2... covers one legal movement/button/hit/release point and
zero-roll helper readback/rebuild/restore, with no chance/damage trials.

Installed Forgea179 fixed payment behavior in four controlled rows: peer608465e3...
and scalare17c93e2... independently join434parts/864samples/860frames. P0 paid
66.499994874 once and raised one owned unit; P2 paid49.999995053 once and applied
one Penance. P1/P3 actual271to0 drains occurred with9472/2472ms left; maximum
later mana28.997024439/8.708702736 stayed below66.5/50. Bodies remained, with no
extra debit/effect/counter or cooldown change. All four validity and healthy
contracts passed. Canonical legacy-check mapping records actual candidate scenario
and sourcea179 honestly; the original0e/E014 validFAIL is immutable. Native task
r23 closes only this focused repair, not cancellation/ordinary/packed/co-op or
direct observation of the internal UsePoints return.

Installed Pilot7b918 has model/load evidence but failed strict pose return:
peer90f8d714.../accounta7252a28... bind082037's combined input-ownership abort,
one observation/frame, no settling/final-five-probe branch and99.572px error.
Five pose flags/two actual captures precede ten flags/six images UNRUN. Three
original images were inspected for context, not full per-hand/angle proof.
Real foreign writer, precise subcondition and first-write/native phase remain
unknown; E014's2.234px settled failure is distinct. Parent r41 is released and
harness-blocked. New diagnostics are staged work, with strict2px/ownership intact.

Unicode staged887/9df passes18 methods/seven subtests after original4 reproduced
two literal failures/two passes (peer92c3541c...); draft r15 is verified, actual
mainC1 unchanged. Original001 zero-method refusal is retained. B1 staged18 passed
strict208-origin/160-file equality and finite payload/finality checks (f23a351d...);
support task r4 is verified while real archive/build/resource/release gates remain
open. Earlier003 overallFAIL and001/002zero remain recorded; redirected base OS
exits and missing historical raw teardown bytes are not invented. These cohorts,
88 provider records and repeated historical IDs add no new executions to527.

Checkpoint r4165 is idle without native/integration claims, last clean084030.
Portable E014/r3606 stays frozen/native0 at capture. M2/M3/F2/UI drafts remain
uninstalled, eight genuine co-op tasks are explicitly user-deferred, authored
costs/boss-key policy are preserved and other plan gates/AV cause remain open.


## 2026-10-31 — E016 installed, fresh verification pending (r4196)

Four reviewed files installed with three backups/one addition: Pilot diagnostics7b5b, new ten-design4cc9 tests, Unicode backend887/server9df. Actualsource864ce/2224, consumed655a/6294 (one AS leaf), supplementarycfc2/270 (two Planner leaves) equal independently accepted uniond221. Original installer04819c OS1 is a retained ledger-transition refusal after writes/capture; no-write continuationd3056b OS0 made legal reviewed->integrated transitions. Reconciledreceipt031be224 and rootaccount3b49 record exact bytes/backups, all four known process IDs absent and cleanlast092626. ROOT16 integratedr5/currenthost/core537/Planner18/server8+stamp10/metadata/AS/load/native/pose are still UNRUN. Prior staged Planner18/seven-subtest success remains E015; no current pass inferred.

E015 later class trials are independent narrow passes: Backstab09211714rows (six actualcrit63HP withbleed0,2,3,4,5,6; eight actualnoncrit40HP/0bleed), complete raw joins/truncation0/restoration; Gladius092626five-rank HP26/30/35/39/44 within0.003, localfirstcontact/untouchedtarget/completeobserver/restores/abort-town. Explicit32mods resolves36enabled with petrooms+three lab modules. C1/C2parents remainqueuedr6, other checksUNRUN. E015 actualnative total8=7PASS/1poseFAIL, historicalonly. F2normal001 two rawmethodPASS/ten subtests neverthelessoverallFAIL31unexpectedopen events/no retainedpaths; taskHB3 released. No unchangedretry or inferredcause promotion. Genuine co-op8 userdeferred; policy/balance, historicalproduct/native/AV failures and broader ordinary/UI/packed/final obligations persist.


Portable metadata publication: exact accepted E015/r4165 three-file snapshot d065f50b published after steward66 and independent33 METADATA checks. These are not project tests. Prior E014/r3606 raw copies remain immutable; all original failure values and record IDs stay traceable. Published snapshot excludes later E015 class/native and all E016 activity; live status remains canonical tracker/resume. Root applies reviewed local artifacts, no external publication or execution.


## 2026-10-31: E016 final scopes and E017 precision installation

Build25932569/B176, source864ce413.../2,224, inputs655a7aac.../6,294 and
supplementarycfc2c4db.../270 were stable. ROOT16 verifiedr10, all24 source
inventories and25 selected providers were current. One actual core537 cohort
returned535PASS and two named WinError1314 skips; three metadata commands
exited0. Separate installed Planner18 (server8+stamp10) passed, seven subtests/
34HTTP. API34 passed34 ordered assertions/59 source-derived HTTP calls, not
34methods or59 raw request captures. Aliases/providers add no executions.

E016 native trials: null102640 (three clean boots/trusted v2cache), full103004
(48enabled), input104506 and helper-only zero-roll crit104733 passed their
bounded contracts. SMOKE80 and NativeContracts77 were verified. Baseline GUI
errors/warnings remain retained; no AV-cause cure or general mechanics claim.
Pose110413 failed18outer/12inner/three predicates with clean gameexit0. Eight
valid ordered probes isolate first move_x: expected-0.99999994, actual-1.0,
after completed own-write/tracker93/93. LaterY was not evaluated. Actual point
was103.488px from anchor; five flags/two inspected images leave ten flags/six
images UNRUN. Native normalization/foreign writer/physics cause are unproved.
F1 remains harness-blocked48/released; strict2/full15flags/eightimages persist.

Planner first hidden-IAB call failed before a tab binding, DOM or screenshot:
browser access host unavailable. ROOT read-only inventory also failed; unknown
tab creation/closure remains UNPROVEN. An attempted seq1 checkpoint publication
failed File.Replace; pending bytes remain, seq0/noack, no stop/closed assertion.
A naturally reached120.407s and cleaned server/socket/threads/fake34 data with
zeroHTTP/allrecords unchanged; parent and held host exited1, four known PIDs
were absent. B/gate/completion never existed. Independent blocked visual review
6cd58295... leaves all six cases UNRUN; both original tasks are HB3/released.
This is setup failure, not a Planner product verdict. Frontend b494 is uninstalled.

Portable E015/r4165 publication remains unchanged; it excludes later class/E016
activity. Prior failures and eight genuine co-op deferrals retain their scopes.

At dated r4496, E017 installed exactly Pilot5c3afb69... and new precision
testd4c0b42a..., onebackup. Sourcea6871cdf.../2,225, inputs7da6c002.../6,294,
supplementarycfc2c4db.../270 match accepted source unionae0b9edd...; direct
receiptc67c49ab.../toolbda430 OS0/root accountf5bb82e4... retain actual pins.
ROOT17 integratedr5, idle; twelve pure controls/core549 and native gates remain
UNRUN. Other owner guards and strict2px stay exact. No native cause, laterY or
pose repair claim; source approval and installation are distinct from execution.
Use `python tools/qa_swarm.py resume --owner <alias>` for continuing work.


## 2026-10-31: E017 actual core, direct selftests, native contracts and later pose refusal

Current Build25932569/B176 sourcea6871cdf.../2,225, inputs7da6c002.../6,294
and supplementarycfc2c4db.../270 are stable. ROOT17 is verified15/released,
BASELINE53 and all24 source inventories are current. Same-execution provider
bindings cover25 selected tasks/88scope records; these add no executions.
ROOT13r33/ROOT15r21/ROOT16r17 are scoped continuity aliases. Planner18's actual
execution remains E016 through identical239Planner leaves/four reached modules/
interpreter, with no replay or new HTTP count. Counts are not code coverage.

Actual core549=547PASS/two named WinError1314 skips, all original537 IDs retained
plus12precision controls; three metadata checks exited0. Independent6a34abef...
accepts the actual run. One supplemental artifact string joining eight paths was
corrected metadata-only at691d2ee7...; originals remain, all27 corrected paths
resolve, no source writes/test replay. A fresh public claim restored ROOT17
verificationr15. Separate H4 direct cohort is verified11:10compiler unittest
methods+14save custom assertions+78doctor outer assertions=102mixed. Four nested
save returns remain subordinate; two quiet metadata child statuses unobserved.
Full source/6294inputs/supp/build/four real oracles/Ctmp names were unchanged,
ownedTEMPempty, five known PID/markers absent; base OS exits not independently
observed. This is no real-save restoration or broad discovery completion.

E017 native trials (all source/input guards and actual teardown clean):

| Run | Actual scope |
| --- | --- |
|121202 null-payload|PASS20outer/14inner;3boot exits0, trusted newv2c02cc06d creator121202/[1,2]/3HPS+meta;35oldercachefiles retained.|
|121447 mod-all|PASS17/11;actual48enabled/oneboot0. run.mods3 is Git provenance, not enabled count.|
|123431 input-sequence|PASS15/9/all9rows;21.536forward/back/exactreturn, clip10to8/twoHPintervals/release-cursor restoration at one legal point.|
|123632 crit-contract|PASS15/9/sevenflags, nine raw helper records query/set/zero-roll/rebuild/restore;trials=[]/contractonly.|
|124559 fix-firearms-poses|FAIL18/12/threepredicates;fiveflags/twonamedimages,tenflags/siximagesUNRUN;gameexit0.|

SMOKE87/load index243a8f18... and NativeContracts85/index8b8abee5... are accepted.
Baseline GUI ERR11/11/11/15 and warnings50/120/100/106 remain; no globally clean
log or AV-cause cure. Helper base PIDs/OS exits were unrecorded independently;
toolterminal/exact-marker absence and actual game exits are separate evidence.

Pose failure index86cbe194.../root accountf34bc87e... isolates first move_x at
entry27/callback574:actual-0.99999994 vs expected-0.857337415, counters116/116,
preceding owner/handle/pad/button guards pass. Fifteen valid probes/drop0/
truncfalse/invalidfalse;26frames/observations, no hold/correction/finalprobe.
Only first3postwrites logged;4..26remain unobserved. Terminal(-297.031,-14.729)
was9.512px from goal; later query(-304.303,-14.729) was2.240px away. LaterY,
native normalization/foreignwriter/physics cause remain unproved. Two original
640x360pose PNGs plusend were inspected; smallactor/floor context does not
establish all8angles/perhand. F1HB56/released retains the material refusal;
future pulse/control source work must preserve strict2/all15flags/eightimages
and the tiny numerical budget, with fresh tests/native gates before a trial.

PB and two pet case readiness packets do not establish new runtime results.
M2/M3observer context amendments and pulse drafts remain uninstalled/unrun.
E16browser access refusal leaves all6UI casesUNRUN, both original tasksHB3,
unknown tab closureUNPROVEN/no frontend installation. Portable E15/r4165,
all prior failures and eight genuine co-op user deferrals remain unchanged.
Use tracker resume for live state; no campaign completion is declared.



## 2026-10-31: E017 pet subchecks and E018 pulse models before native validation

ROOT18 is integratedr6, not verified. Source26acb452.../2,226, full consumed
inputsfeb56819.../6,294 and supplementarycfc2c4db.../270 match exact2 reviewed
files/onebackup on Build25932569/B176: Pilotf42c3f7a... and new12-model test
6b2fec65... . Receipt1456a5dd.../source capture32444dad.../root account63455b45...
bind actual installation8f4142/session9472->97aeccOS0, two known PIDs absent.
Old23c666 was missing-script prelaunchOS1 with zero source writes, not a failed
installation or reconciliation. Current pure suite561=559PASS/two namedWin1314
skips preserves all549 prior IDs plus12pulse methods; three metadata checks0.
Actual run3141d7/session12093->c65977OS0/rootaccount80adcf35... records nine
known processes/markers absent and current fullmaps. Independent actual review
is pending. No E018 AS/native/cause/arrival/visual result follows from models.

The pulse policy changes the old fractional-amplitude cap into callback duty:
fresh legal full direction or zero through the same guarded writer, bounded
private credit/reset at hold/repath/newintent, no readback adoption. Existing
ownership/tiny numerical consistency/strict2px/hold12/correction4/deadlines/
route/final5probe stay. Neutral callbacks may affect stuck/progress/repath;
scalar queued models omit full AS integration and prove no native availability.
No M2/M3/F2/UI/route/Fury or optional8-module scenario is installed.

Core packet001 wrong-union reference was caught statically before execution;
distinct002 fixes only pack routing/metadata and preserves001. A wrong command
checksum342411 refused before OUT/collector/anytest; actual source-recorded
admission116b8a1e... then launched the one completed suite. All refusals are
retained; no test replay or weakened comparison occurred. Host source6 and
BASELINE are current; other source/provider/H4/Planner scoped renewals are in
progress, with original execution epochs preserved and no mandatory replay.
Fresh E018 compile/load, input/helper contracts and one changed pose trial are
still gated on independent actual core acceptance. Use tracker resume.

### Historical E017 pet subchecks (final dated r4800)

Merchant130213 PASS17outer/11inner/all7booleans (sixoriginal plusSkillRow) and
inventory130734 PASS19/13/all5original flags were independently accepted at
index4187f31a.../root accountf0dc3e9c... . Distinct fresh injected gamePIDs2224/
40616, not priorpose29987, matched live isolated image/knownfolder/swap/job/
runner and fixture-readback guards; onecleanexit0each, no selectedPilotintents.
Trustedc02cache creator121202/[1,2]/3HPS+meta and35olderfiles unchanged; E017
source/input/supp/build guards clean. Helper basePID/OSexits were unrecorded
independently, while tool0/markerabsence/gameexits remain separate evidence.

Merchant proves bought/menu/choice/row/refusal observations only; no actual
training-rank/payment/conservation/ordinary oracle. Inventory's actual UI text
went1(0%)to3(42%) after debugXP500 acknowledgement. Second-read predicate's
missing-own-shown limitation remains despite actual secondreplyok/showntrue.
Source inquiry p17-pet-alias01/manifest31560414... establishes tiny_maltese as
the authored internal ID/localized Curiosity name, not a concrete selector bug;
no native actor/skin/per-pet XP accounting or persistence oracle was added.
M4 parent16 is queued/released with only these2current subchecks, not verified;
Courier E014 history remains separate/unreplayed. E017 total7actual native
trials=6PASS/1poseFAIL; this count is not broad feature coverage. All prior
failures, browser refusal, eight user co-op deferrals and remaining gates persist.


## 2026-10-31: two isolated GameLab workers and bounded native acceptance

The user requested resolving the single runtime bottleneck before resuming the
broader campaign. One coordinator retains the machine lease while two workers
use private executable/config/save/AppData/log/capture/harness-plan/cache trees,
unique hidden desktops, disjoint CPU masks and exact non-breakaway process jobs.
Cleanup authenticates PID creation, executable and lease, then uses a held
process handle; unknown identity remains a refusal. Shared preparation/cache
publication stays between live waves or under the preparation guard.

On pinned Build25932569/B176/exe232cfb7a..., source64f39ca5.../2,238: doctor
smoke144053 passed20outer/14inner with3cleanboots. Four stock cases passed on
one private worker and in paired waves: null-payload17/10, mod-all18/11,
input-sequence16/9 and crit-contract16/9. Every run used a verified cache hit,
original assertions and clean teardown. Direct sample002 observed PIDs22524/
38556 simultaneously in distinct exact jobs; sample001's zero between waves
remains retained. Recorded native lifetimes overlapped25.83s and34.30s.
The matched warm four-case comparison took149.6819s serial and94.6389s paired:
1.5816x throughput,36.7733% less wall time. This is one preliminary comparison,
not a capacity or broad feature-coverage measurement.

Routing001 failed2/2 before barriers/captures: requested clock11/17 returned14
in the immediate setter reply and independent readback; own tags/state matched.
A reviewed8-file inverse-exact repair selected writable FPS57/59 with immediate
AND independent readback and original60 restoration, plus exact-pair admission.
No AS/core-ownership/stock algorithms changed. Current source12dae302.../2,238
passed725 automated tests,718subtests and two named Windows symlink skips.
Routing002 then passed2/2 with10barrier records and8owned same-basename captures
under distinct roots. Root viewed all8; an independent reviewer viewed the4
asymmetric menu frames and reconciled raw commands, input mailslots and hashes.

Fault001 intentionally retained childTIMEOUT6/partial/dirty and coordinator
NONPASS4/dirty. Its sibling passed with92observations, own marker intact and
post-peer menu/Escape/final captures; root and reviewer viewed those3frames.
Both exact jobs were empty, all game identities absent, source stable and leases
released. Root's separately retained finality audit accounted the two exact
process births before public reset; reset killed nothing and retained all private
worker evidence. Fresh recovery through qa_batch --workers2 passed both load
cases, with clean final coordinator teardown and unchanged12dae source.

The public record-pool command reread actual paired raw results into an isolated
demonstration ledger, verifying LOADS and CONTRACTS. The broad campaign ledger
remainsr4847 and paused. Parallel admission currently covers four audited stock
scenarios and four dedicated probe roles; wider eligibility and higher worker
counts remain future work. Local solo workers do not replace deferred genuine
co-op. All original failures, including routing001 and the expected timeout,
remain distinct. See docs/qa/swarm/multi_run_validation.json for the portable
checkpoint and ignored raw artifact paths.

## 2026-10-31: review of the next throughput bottleneck

Read-only review combined the paused r4847/E018 ledger, retained native receipts,
current pool/source and three independent workload/operations/throughput audits.
No project tests, native launches, runtime implementation or canonical mutations
were performed. The source remains12dae302.../2,238 and ledger remainsr4847.

The next priority is executable feature-test admission and lower evidence/
currentness overhead, before increasing workers. Of102nativecards,82arequeued,
9verified,9deferred and2harnessblocked. None of82queuedcards maps to the pool's
4stockcases plus4dedicatedprobes. Only13queuedcards have structured case/evidence
bindings; broader prose references are not ready cases. First proposed eligibility
audits are the installed stash-families/neighbors pair, then Poisoned Blades.
Restart-dependent LastStats and uninstalled M2/M3/F2 observer work need additional
contracts/integration, not merely runtime slots. No admission is granted here.

Across18sourceepochs/37.8hours,24inventorytasks generated1,271of4,847ledger
mutations; BASELINE adds56, giving27.4%. Mutation counts do not measure time or
executions. The paused mid-refresh frontier has146verifiedcards but13fresh;
133stale cards are not133failures. Scoped unchanged-dependency proofs and generated
review/import bundles should retain actual execution epochs and semantic review.

The warm matched gate suite's149.7s-to94.6s result remains the only measured
capacity comparison. Aggregate child time rose14.3% at two workers, localized
before fixture entry; CPU/GPU/disk/guard-wait causes remain unmeasured. Whole-pool
idle was4.2s, and fixed-duration optimal two-slot packing saves only~0.68s on that
queue; the16.7s final single-slot tail had no waiting work. All16foundation pool
children were cache hits. A fixed-duration four-slot model of~61.1s is optimistic
and unmeasured, not a benchmark or forecast.

Recommended order: a versioned machine-readable case/admission catalog using the
existing pool/tracker; generated mechanical evidence/currentness reconciliation;
a small useful two-worker feature batch with ready/wait/startup/review timing;
then a controlled four-worker comparison if two remain fed. Preserve build/input
pinning, owned cleanup, failure retention, consumer predicates and screenshot
review. See docs/qa/swarm/bottleneck_review.json and its cited raw audit artifacts.


## 2026-10-31: reviewed case catalog and atomic pool evidence

Added an explicit reviewed data catalog for two controlled stash-family cases.
Each binds36module roots/6121files, exact scenario predicates and five consumer
rows. New/deleted module files and changed ignored consumed inputs refuse before
or after a wave; the pool freezes catalog/scenario bytes and raw result hashes.
This is reviewed input identity and bounded stash semantics, not semantics proof
for every module. Existing StashSort377ddf14 was already correct and was unchanged.

Fixed an actual shared-write defect: hps.py backed up both private slot saves to
the legacy lab directory with second-resolution names. Authenticated slot saves
and unique exclusive backups now stay inside each private game root. Pure path,
collision, restore and fault controls pass. During the actual feature pair each
worker made one private backup, while all94legacy lab backups stayed identical.

Build25932569/B176, exe232cfb7a...51100. Current-at-execution prerequisite pair
admission-prereqs-001 passed mod-all(18outer/11inner) and the crit helper contract
(16/9), query/set/rebuild/restore only, zero damage trials. Feature pair
admission-feature-001 passed both16outer/9inner and all10consumer rows: four/eight
item fixtures, native stash UI/Sort replies, family order, id@ilvl multiset and
second-press vector/log. Two exact distinct owned game jobs overlapped. Both end
frames were inspected: town, stash closed; no intermediate UI visual claim.
All owned jobs ended, games/leases are absent and final teardown is clean.

The first actual direct-script import plan exposed ModuleNotFoundError before
any ledger change. A two-line repo import bootstrap fixed it; real subprocess
regressions reproduced failure then passed. Exact byte inverse and full-source
hash reconstruction preserve native9884dd30 separately from final9e92c11a. Final
installed suite1240PASS/three unavailable-symlink skips/1269subtests. An earlier
unrestricted pytest discovery entered ignored historical drafts and failed449
collection checks; that setup error is retained, not a gameplay failure.

The public read-only planner produced both bindings. Actual stale-second-CAS and
missing-second-raw bundles each refused with identical ledger bytes. The valid
bundle imported and verified both native leaves in one revision(r7to8,0.72s).
The independent source gate stayed unchanged; public idle closeout is r9. The
canonical385-task ledger remains exactly r4847/E018. Raw files stay ignored;
portable facts and hashes are in admission_pipeline_validation.json. Native
scope excludes full serialization, inactive tabs, restart, ordinary play and co-op.

One87.20s feature wave spent40.66s rechecking selected closures. This measured
repeated-input cost merits optimization before more workers; no four-worker or
hardware saturation result is claimed.

## 2026-10-30: floor exits with most of the party (issue #75, `partyexit`)

A floor's exit is `WorldScript::LevelExitAreaNext` (`LevelExitAreaJump` inherits its `Use`).
Vanilla `Use` refuses (".exit.notall") while any living, connected player is outside the
exit's areas; with several areas it even wanted each player inside every one of them. `Use`
runs on the presser's machine and again through `NetUse` on every other one, each counting
from its own view. The new Co-op module `partyexit` overrides that file: `Use` asks
`HWP::PartyExit::Refusal`, which counts living players inside any area (the presser always)
and needs `partyexit.share` percent of them, rounded up (default 66: 3 of 4, 2 of 3, 2 of 2;
host setting). The rest come along through `MissionManager::NextLevel`, as the dead do in
vanilla. Lang parameters are `%name%`, not `{{name}}` (`.menu.loadout.waiting_plrs`): the
first refusal announce showed the braces raw (shot in `20261030-095107`), fixed and asserted
through the logged text.

Solo test: `hwp partyexit phantom <outside> [inside]` adds living players to the count.
`fix-party-exit` (dark_citadel floor 0; `exit_stand` bot teleports onto the exit's sensor,
since the Pilot's walk timed out once and found no route once on random floors) PASS
`20261030-095204`: 1 of 3 refused, 2 of 3 refused at 75 %, 2 of 3 opens at 66 % and the next
floor boots. `pf-fix-party-exit` (the built packages) PASS `20261030-095326`, `mod-all` PASS
`20261030-095248`. Not covered: a real two-machine lobby (players left outside being carried
to the next floor is vanilla's path for the dead, not measured here).

## 2026-10-30: v0.3 shipped without base-generated content (issue #76, no Forgemaster bodies)

"Necrotic Resurrection isn't possible because there are no intact bodies at all." The
published v0.3 `HammerwatchPlus-All.bin` (release asset, built from `d903442`) holds 0 of the
141 `players/hwp/specs/forgemaster/bodies/` and 0 of the 141 `risen/` units. Those units are
made from the player's own `gamecode/sdk/hoh2/` by `tools/generate/make_forgemaster_risen.py` and
gitignored, and `tools/build.py` never ran that tool. It also skipped the class-unit copies
without a word when `gamecode/sdk/hoh2/` was missing, and the release has none of those either
(colors 184, keys 13, attrclick, mmhmm and trinkets 1 to 3 each, pets 12 plus the dyes). Every
`.gitignore` block marked "generated from the HoH2 base" was absent from the release.
In game, every body roll on an enemy death fails in `SpawnBody` ("no body unit for ...") and
the skill never finds a body.

Fix: `build.py` `require_base` stops the build when a package carries a module whose
`.gitignore` names a base generator and `gamecode/sdk/hoh2/` is missing. It also refuses a
generator it doesn't run (`BASE_TOOLS`), and it runs `make_forgemaster_risen` itself when
`specs` is packed (`tests/test_build_base.py`). The specs self-check probes three raisable
units (first, middle, last) and logs `Forgemaster units present (141 raisable; 3 of 3 probed
load)` or an error naming them. The first probe run found `RISEN_RELS` had 142 entries: the
generated initializer list ended in a comma, which AngelScript turns into one more empty
element (`ENEMY_UNITS` too). The generator no longer writes the trailing comma.

Evidence: `plan-forgemaster-smoke` with the bodies/risen dirs moved aside reproduces the
issue, FAIL `20261030-100042`: 77 rolls, 0 bodies, no cast, the self-check error. The dirs
were regenerated afterwards and `--check` is clean. Then `plan-forgemaster-smoke` PASS
`20261030-100139`, `pf-plan-forgemaster-smoke` (built packages, 141 bodies + 141 risen
counted in `dist/HWP-specs.bin` and the All pack) PASS `20261030-095952`, `mod-all` PASS
`20261030-100217`. A new release is needed for players to get the bodies; that build must run
on a machine with `gamecode/` (doctor --fix).

## 2026-10-30: Pelor's Blessing on a death, Pelor's Fury on an elite (issue #82)

Two Paladin of Generosity balance changes (`mods/specs/scripts/HWP/Specs/Generosity.as`).

1. **A party player's death takes 5 stacks.** It used to take all of them.
   - `OnPlayerDied` now calls `LoseBlessing(plr, DEATH_LOSS)`.
   - The larger catch: when the paladin dies themselves, the game clears the stack's
     buff on the death or the revive. The log of fix-fury-elite 20261030-100926 showed
     `blessing 7 -> 2 (party player died)` and then 0 after the revive, so their own death
     still cost everything.
   - `OnPlayerDied` now remembers the count left when the dead player is the local
     paladin. `RestoreAfterDeath` puts it back once they are alive, re-trying for 1 s in case
     the revive clears the buff after the first frame. Town and a Fury cancel it.
2. **Pelor's Fury on an elite needs and spends 3 stacks.** Normal enemies and bosses still
   need all 10 and spend every stack.
   - An elite is an actor with the `elite` tag. That is the tag the vanilla thorns and
     elite-damage masks read, and the `_elite` units carry it; the Forgemaster already uses
     it. A unit tagged `boss` stays a boss.
   - Before the cast, the target isn't known yet, so `CanActivate` only gates below 3, the
     fewest any target needs.
   - Activate checks the picked target's own need through `BlessingShort`, which gives
     reasons like `blessing 5/10` and `blessing 2/3 elite`. Deactivate checks it again,
     since a death during the cast can drop the stacks below the need.
   - StartFury spends `FuryNeed(a)`.
   - `hwp gen pick` now names `boss`/`elite` and `needs N`, and the cast log line adds
     `elite`.

Tests:

- New scenario `fix-fury-elite` (section `elite` of plan_generosity): PASS 20261030-101113,
  and against the built packages pf-fix-fury-elite PASS 20261030-102037.
  - A bandit_brute_elite picks as `elite needs 3`.
  - The real cast at 3 stacks spends 3; at 7 it keeps 4.
  - 2 stacks on the elite and 5 on a plain brute are refused, with nothing spent.
  - 10 on the plain brute spends all 10.
  - The paladin's own death goes 7 -> 2 and 3 -> 0.
- In plan-generosity, `ref_button_below_10` became `ref_button_below_3` (the press-frame
  gate now sits at 3), `stk_death_reset` became `stk_death_loss` (7 -> 2), and the elite
  section was added.
- plan-generosity PASS 20261030-101332 (every section), mod-all PASS 20261030-102014,
  pytest 241 passed.

## 2026-10-30: linking items in chat, and the chat is out of mod reach (issue #62, `chatlinks`)

Asked for: a right-click "link in chat" on items, and hovering the linked item in chat to see
its preview and description.

- **The in-game chat can't be read or hovered from mods.** `GameChatWidget`
  (`MainMenuGameMode.m_wChat`, `InGameChat`) lives in the main menu's script context, which
  loads only the base scripts. In a level `g_gameMode` is a `TownGameMode` / `HWR2GameMode`,
  so `cast<MainMenuGameMode>(g_gameMode)` is null (lab 20261030: "mode TownGameMode, no chat
  widget"). Gameplay code can only add a line, with `SendSystemMessage("AddChat", text)`.
  - Side note: hwplib `ItemActions::TypingInChat` casts the same way, so in a level it is
    always false.
- So the links show in a HUD panel instead (`HWPChatLinksHUD`, `[Hook] HUDConstructor`), just
  above the chat box. The chat's box is placed by cvars (`InGameChat.Update`): `ui_chat_pos`
  is its anchor (default 0.05 0.8), `ui_chat_width` its width as a share of the screen (0.35),
  `ui_chat_scale` its scale. Its height is 190 (`gui/main_menu/chat.gui`, list 170 plus
  input 20). Its top in UI units is `pos.y * (wndHeight - 190 * scale)`, the anchor maths of
  `Widget.CalculateOrigin`.
- **Tooltip placement:** `WindowManager.SetTooltip(tt, pos)` puts the tooltip exactly at
  `pos`, clamped on screen (`CheckTooltipPos`). The loot log's `vec2(0)` (MouseOverTooltip)
  means the top-left corner. The panel passes the hovered line's right edge instead, top-aligned
  like inventory tooltips. A HUD component with `m_drawOnTop` draws over the tooltip, so the
  panel leaves it off.
- **Right-click:** the menu binds nothing to the right button. `Platform::ResolveInputKey(
  "mouse_right", type)` gives key 3, type Mouse, and `Platform::IsKeyDown(ControllerType::Mouse,
  0, 3)` reads it raw. It is only acted on while the character tab is on top. The worn item
  under the cursor is `cast<EquipmentItemWidget>(tab.m_input.GetCurrentInteractable())` with
  `m_type == ItemWidgetType::Equipped`.
- GameLab lab mode can't press the mouse (posted mouse messages don't reach the game, see the
  2026-10-21 notes), so `hwp chatlinks rclick` arms one stand-in press. It is taken on the
  first frame within 3 s that the tab is back on top, through the same `PollRightClick` path.
  The hover is the lab's real one (`gl hover mainhand`).
- gamelab-hands `setvar` now sets vec2 cvars (type 4, two numbers). `cvar_type` has no script
  name for it; `SetVar(name, vec2)` works.

Tests: new scenario `fix-chat-links` (bot fix_chat_links) PASS 20261030-115030, covering:

- the hint;
- its click and the L key link;
- the chat line has no slot or level;
- the right-click path links the worn Long Sword;
- the panel lists all 3 links;
- the cursor on a line shows that item's tooltip, and off it the tooltip goes;
- moving `ui_chat_pos` moves the panel.

Also pf-fix-chat-links PASS 20261030-115115 and mod-all PASS 20261030-115219.

## 2026-10-30: Destroy becomes Salvage (issue #66, `salvage`)

The vanilla Destroy gives nothing. That holds both in the character screen's bag
(`Character.as`, the "destroy yes" func) and in the town stash (`PlayerStashWindow.as`,
`m_deletingEquipment`). The bigger issue behind this one: there was no single place where
a mod could change what Destroy does. So hwplib now has one, and salvage fills it.

- **hwplib `HWP::ItemActions::DestroyHandler`** (`ItemActions.as`) has three methods:
  `Label(item)` is the hint text, `Confirm(item)` is the dialog text, and
  `Destroyed(record, item)` runs after the item is gone. An empty string falls back to
  vanilla (`.menu.nav.destroy`, and `destroy_confirm` with the item in its quality colour).
  A module installs one with `SetDestroyHandler`. There is one handler, since one module
  owns what Destroy means.
  - `Character.as` (already overridden) calls `DestroyConfirm` and `Destroyed`.
    `EquipmentItemWidget.as` calls `DestroyLabel`.
  - **New overrides:** `GUI/PlayerStashWindow.as`, whose confirm and remove block call the
    same two, and `GUI/Widgets/StashItemWidget.as`, whose five `.menu.nav.destroy` hints
    become `DestroyLabel`. Each has its vanilla `.orig` twin.
  - `Destroyed` only runs when the remove succeeded. In the bag that's
    `equipInventory.Remove`. In the stash it's any of Unequip, Remove or the stash's own
    remove.
- **Yield.** The Enchanter (`EquipmentEnchantShopContent`) spends Crystals on Common gear
  and Dust on everything above, so salvage gives Crystals for Common and Uncommon and Dust
  for Rare and up.
  - The base is the mission-end trinket conversion (`MissionEndMenu`): Common 1, Uncommon
    3, Rare 1 Dust, Epic 3. Legendary and Unique give 5.
  - The base is multiplied by `1 + max(1, ilvl)/10`. Legendaries carry a placeholder level
    below 0, hence the max. It is then multiplied by `salvage.yield`%, rounded, minimum 1.
    Rounding up made a Common ilvl 1 give 2 Crystals, which is why it rounds instead.
  - For calibration: at ilvl 20 the Enchanter asks about 55 Crystals or 11 Dust to raise
    one quality. A Rare ilvl 20 salvages into 3 Dust, so it takes about four salvages per
    upgrade.
- **Materials** go through `PlayerRecord.GiveMaterial(type, n, true)`, which skips the
  gain modifiers. In town that's `g_myTownRecord`. In a run they are carried: banked at
  the mission's end, with 40% lost on a failed run.
- **GameLab findings:**
  - `dbg_show_stash` opens the stash on its Withdraw tab. The bag is on Deposit
    (`gl func set-mode deposit-content`).
  - The stash's navigation hints aren't clickable (only hwplib's character tab makes them
    buttons), so the bot presses E (MenuAdditional) there.
  - The DialogWindow isn't in the widget dump, so `Confirm` logs
    `[HWP:salvage] confirm: <name> into <yield>` and the bot reads the dialog's text from
    the log.
  - Affixed items carry their affix in the name ("Long Sword of ..."), so the bot matches
    on a substring.

Tests:

- New scenario `fix-salvage` (bot `fix_salvage`, extending plan_gear) PASS
  20261030-120849.
  - The bag yields read 1 Crystal, 3 Dust and 12 Dust.
  - E opens the confirm, and No keeps the item.
  - The hint click and Yes give the Rare ilvl 20 as 3 Dust and the Common ilvl 1 as
    1 Crystal, both to the town.
  - Yield 200 shows 24 Dust. Off shows the Destroy hint and the vanilla confirm, and
    gives nothing.
  - In the stash's Deposit tab, the Epic ilvl 30 gives 12 Dust.
- pf-fix-salvage PASS 20261030-121043, mod-all PASS 20261030-121123, pytest 245 passed,
  `build.py --check` OK.

## 2026-10-30: Sacrificial Penance needs Heresy (issue #68)

At max Divine Favor, Necrotic Resurrection became Sacrificial Penance even with 0 Heresy. That
cast spent the Favor and 50 mana and removed nothing.

- Everything that decides "is this a Penance" goes through one function,
  `HWP::Specs::PenanceReady` (`mods/specs/scripts/HWP/Specs/Forgemaster.as`):
  - the HUD icon (`RefreshIcon` each frame in `UpdateForgemaster`),
  - the cost (`GetCost`: 50 mana instead of the raise's),
  - the cast's kind (`NetActivate` latches `m_penanceCast`, then `StartChannel(..., penance)`),
  - the Heresy-5 block in `CanActivate`,
  - `hwp forge`'s `penance 0/1`.
  So the fix is one condition: `PenanceReady` also needs `Heresy(plr) > 0`. Every place
  above follows it.
- With max Favor and no Heresy the key is a plain raise: the raise icon, the raise channel
  and cost, and +Heresy from the host's answer. The Favor isn't touched, so the cast after
  that raise is a Penance. The Heresy-5 block is unchanged, because at 5 Heresy there is
  always Heresy to remove.
- Heresy is read on the caster's own client, which holds the authority over a player's
  buff list. `NetActivate` latches the kind at the press, so a Heresy change mid-channel
  (a pyre) doesn't flip it.
- Tooltip and planner text now say "with at least 1 Heresy" (the
  `hwp.specs.necrotic_resurrection.desc` string, and the `priest-spec4-active` and
  `priest-spec4-penance` summaries).

Tests:

- New bot section `penance_heresy` (plan_forgemaster) and scenario `fix-penance-heresy`,
  PASS 20261030-121805.
  - At Favor 5 and Heresy 0: `penance 0` and the raise icon.
  - At Heresy 1: `penance 1` and the Penance icon. Back to 0: the raise icon again.
  - The cast at Favor 5 and Heresy 0 is a raise channel: Heresy 0 -> 1, one risen, the
    Favor kept.
  - With Heresy 1, once the shared cooldown is over, the cast is a Penance: Heresy 1 -> 0,
    the Favor spent.
- The `penance_icon` section now sets Heresy 1 first, since its max-Favor step expects the
  Penance icon. It runs in fix-penance-heresy and in fix-forgemaster-channels.
- pf-fix-penance-heresy PASS 20261030-132142, mod-all PASS 20261030-132406, pytest 245
  passed, `build.py --check` OK.
- plan-forgemaster 20261030-122035: every `pen_*` flag passes, including
  `pen_needs_max_favor`. Two checks that don't touch Penance failed:
  - `raise_all` `all_attack` is flaky; it already failed in 2 of the 4 earlier runs.
  - `lunge` `lunge_lift` measured a 3 px bob. Rerun alone, the lunge section passes
    (20261030-131908).

## 2026-10-30: one click, one reel; a window that covers the marker's way (issue #72, fishing)

The issue: since #32 (several hits per bite), "you never have time to hit the second check".

- **The cause: a click on Reel reeled twice.**
  - mouse_left is MenuForward (`res/controls_default.cfg:31`; Return is MenuForward and
    MenuAccept).
  - `HWPFishingMenu.Update` reeled on `menuInput.Forward.Pressed`.
  - The same click also reaches the hovered Reel button through `AWindowObject::Update`
    (`GUI/WindowObject.as`: ClickDown on the press, ClickUp on the release).
    `ScalableSpriteButtonWidget` fires its func on ClickUp, so `OnFunc("cast")` reeled a
    second time on the release.
  - With one hit per fish (before #32) the second reel happened in the RESULT state. There
    it was a new cast, which went unnoticed.
  - Since #32, the first reel scores the hit, `Fight()` moves the zone at least 24 px clear of
    the marker, and the release's reel is a miss: "It fought free and got away", on every
    multi-hit fish, every time.
  - GameLab never saw it. `sweepclick` calls the button's ClickDown/ClickUp directly, without
    a MenuForward press, so only the func path ran.
- **The fix:** `m_pressReeled`. The press reels in Update (the hit is judged at the press,
  not the release), and the func skips a click whose press already reeled. That covers both
  the second reel and the recast after a landing. The flag clears once Forward isn't down;
  the release's func runs earlier in the same frame, inside `AWindowObject::Update`.
- **The window, the issue's own words:** the bite window was a flat 2.5 s per check. After a
  fight hit the new zone is often behind the marker.
  - Worked out over every hit position, the marker needs up to 1.8 s (Driftwood rod, 1-star)
    and up to 2.2 s (Captain's rod: better rods slow the marker by 10% each) to get there.
    That left 0.3 to 0.7 s to react.
  - Now `WindowMs()` = max(2500, `ReachMs()` + `REACT_MS` 1500), where `ReachPx` is the exact
    bounce path from the marker's position and direction to the zone's overlap range. It
    applies to the bite and to every fight.
  - The hit log line adds `reach R ms, window W ms`.
- **Too slow** now has its own text ("Too slow: it got away." / "... fought free and got
  away."). Before, a timeout read the same as a miss, which is why the bug read as "out of
  time".
- **Debug** (with `fishing.debug 1`):
  - `hwp fishing zone <px>` sets the zone's width; 240 makes every reel a hit, so a click's
    reels can be counted.
  - `hwp fishing fight worst|random`: worst puts the bite's zone at the far end and each
    fight's zone where the marker gets last.
  - The coast cast now logs `cast (coast)` (or `cast (run)`).

Tests: new section `reel_press` (plan_fishing) and scenario `fix-fishing-reel-press`.

- It clicks with `gl pointer <px> <py> click`, which writes MousePos and MenuInput.Forward
  the way the mouse does (`HandsUi.as`).
- Return didn't work as a stand-in: it is also MenuAccept, and pressing it closed the
  fishing window (lab 20261030-133715).
- Before the fix (lab 20261030-133911), one click in the bite gave
  `['hit 1 of 2', 'landed at hit 2 of 2']`, and the next click cast again.
- After the fix: PASS 20261030-134241.
  - Cast: 1.
  - The first click in the bite: `['hit 1 of 2']`.
  - The second click: `['landed at hit 2 of 2']`, no cast, "Caught: Perch (1 star)!".
  - A bite left alone: `too slow at hit 1 of 2` and "Too slow: it got away."
  - Captain's rod, worst zones: reach 1121 ms, window 2621 ms (over the old 2500), landed.
- pf-fix-fishing-reel-press PASS 20261030-135241.
- Every other fishing scenario passes: fix-fishing-reel-hits, -smooth, -keys,
  -personal-loot, -starter-rod, mod-fishing and mod-fishing-spots (20261030-1343 to -1352).
- mod-all PASS 20261030-135331, pytest 245 passed, `build.py --check` OK.

## 2026-10-30: free skills after a respec (issue #78, `freeskills`)

Issue: "When respecing at the skill trainer the free skills should not be bought by default
but the player should be able to buy it for free. includes first vanilla skill".

What the game does:

- **Free skills.** A skill's sval `starting-level` (`PlayerSkillDef.m_startingLevel`) is a
  level the class gets for free. `PlayerRecord.GetSkillLevel` = pick (`pickedSkills`) + temp +
  `m_levelBonusStat` + `m_startingLevel`. Every vanilla class starts with its first skill and
  passive at 1 (Paladin `pal_blessed_strikes` and `pal_armor`; `pal_lay_on_hands` and
  `pal_conviction` at 0). Every class's dash is at 1 too. The same goes for the HWP classes,
  every Firearms rank-1 skill (Reload included; an empty clip reloads on its own), and each
  spec's two skills.
- **The respec.** It is `WindowSkillTrainer.OnFunc("respec-skills yes")`. It pays
  `GetRespecCost`, runs `pickedSkills.deleteAll()`, then calls `SyncStatPoints`, `LoadSkills`
  and `RefreshModifiers`. It sends no message, so in a lobby the other players kept the old
  levels. `PlayerResetPickedSkills` exists, but only the unused `RefundPickedSkills` effect
  sends it.
- **Points.** `GetSkillPointsSpentOnSkills` sums `m_levelSkillCost[j]` for
  `j = m_startingLevel .. m_startingLevel + pick`. It skips a pick of 0, so a negative pick
  counts 0. `SkillUp` reads `m_levelSkillCost[m_startingLevel + pick]` and refuses when the
  free points are fewer.
- **Saves and sync.** `PlayerRecord.Load` drops a 0 pick and clamps the rest to
  `0..m_levelParams.length()`, so a saved -1 loads as 0. `NetSyncSkillLevel` takes -1 (it
  only checks `m_startingLevel + newLevel <= levels`).
- **The trainer's costs.** `SkillTrainerContent.GetItems` makes level `j == GetSkillLevel`
  buyable at `m_levelSkillCost[j]`. `WindowSkillTrainer.Draw` draws
  `PickSkillWidget.GetSkillCost()`, which reads `m_levelSkillCost[m_lvl]` again, not the
  item's cost.

The fix is a new QoL module, `freeskills`, with a class swap on `npc_skill_trainer.unit` (no
override):

- **Respec.** After the vanilla respec, each starting skill (not the dash) gets pick
  `-m_startingLevel`, which is level 0. The respec sends `PlayerResetPickedSkills` and one
  `PlayerSyncSkillLevel` per skill.
- **Buy.** `Buy` takes a negative pick up by one itself, with no cost check, then syncs.
  `GetItems` sets that level's `m_skillCost` 0 and `m_buyable`. `Draw` zeroes the free levels
  in `m_levelSkillCost` for its own call and puts the costs back after.
- **Load.** A `PlayerRecordLoad` hook re-reads `picked-skills` and puts back negatives that
  are no lower than `-m_startingLevel`.
- **Divine Favor.** The Forgemaster's free Divine Favor (a bonus skill point plus a pick of
  1) needs no change: the respec takes the pick and leaves the point.

Tests:

- `mod-freeskills`, Paladin: PASS 20261030-141050.
  - Buy Lay on Hands 1 (17 free, 3 spent), then respec.
  - Blessed Strikes and Armor are `-1/0` with 20 free.
  - The trainer logs both at level 1 free, and the after-respec shot shows 0 under both and
    3 under Lay on Hands and Conviction.
  - Blessed Strikes is learned at 20 free.
  - After a save and a restart, Armor is still `-1/0` and is learned free.
  - Off: the vanilla respec, both `0/1`.
  - The first run failed only on the scenario's id `pal_shining_knight`; the Armor skill's
    id is `pal_armor`.
- `pkgfeat/pf-mod-freeskills` PASS 20261030-141438.
- `mod-all` PASS 20261030-141412.

## 2026-10-31: repo reorganisation (no game behaviour change)
- Layout: `tools/generate/` (every `make_*.py`), `tools/hoh1/`, `tools/art/` (icon_art, audio_pick,
  fonts); tests from `tools/` and `gamelab/tests/` joined `tests/`. Moved modules are imported
  package-qualified (`from generate import make_pet_dyes`) with `tools/` on `sys.path`.
- Generated-file headers now name the new generator paths, so outputs written by an older
  checkout differ by that line: doctor treats an old `Generated by tools/import_hoh1.py campaign`
  marker as outdated and reimports once.
- `tests/conftest.py` skips `@pytest.mark.needs_gamecode` tests when `gamecode/` is missing (18:
  devarena clone and presets). Without the dump: 218 passed, 29 skipped on Python 3.14.5.
- Pre-existing, not fixed here: `make_seeded_generators`, `make_package_scenarios`,
  `make_specs_icons` and `make_presets` `--check` fail on main too (stale pkgfeat scenarios
  and gamecode-dependent checks); ruff finds 8 undefined names in `gamelab/bots/fix_colors.py`.
- The merge of #66 and #91 needed the Quality of Life count in `workshop_art.py` at 18, and #62
  left `docs/generated/verbs.md` stale (regenerated).


## 2026-10-31: the console key is fixed and always on (source review, no game run)
- Not a binding: no console action in `res/controls_default.cfg`, `HWR2.exe.cfg`, the Controls
  menu (`scripts/GUI/Options/Controls.as`, `gui/options/controls.gui`) or any options GUI. The
  key is in the engine (HWR2.exe has a key-name table with "grave"; code not traced).
- No enable switch: GameLab's lab cfg (`gamelab/env/settings/lab/HWR2.exe.cfg`) sets only
  graphics, sound, window and intro cvars, and every lab run opens the console with VK 0xC0
  (the backtick key on US layouts). `hwp` commands are not cheats.
- Unmeasured: whether the engine reads the key by position or by character on non-US layouts.

## 2026-11-01: publish complete worktree as a follow-up PR

Saved all214authored changes in293e5f73 before integrating origin/main e7d060f1.
PR83 had already merged. Upstream PRs84?86 are preserved; package dependency
cycle/dev-module guards coexist with the new required-base build/generation gate,
strict generator CLI parsing coexists with upstream trailing-comma fixes, and
Generosity's identity/oracle improvements coexist with upstream elite/death rules.
Only the append-only RE_NOTES histories conflicted; both complete sides survived.
Eight added files received EOF-only whitespace cleanup; no behavior changed there.

The fresh merged installed suite passed1244tests, skipped the same three Windows
symlink controls, and passed1269subtests. Verb reference is current and the PR diff
passes whitespace checks. No game was launched for publication. Prior native
runs remain at their recorded revisions; neither upstream integration nor new
commit IDs retag those results. Source-bound builtin audits and stash-v1 catalog
must be reviewed before renewing any stale input pins. The canonical385-task
ledger stays byte-for-byte unchanged at r4847/E018; genuine co-op remains deferred.
Raw lab artifacts, saves, imported game assets and machine-local caches remain
ignored. The authored portable tracker and evidence summaries are included.

## 2026-10-29: native Linux package build

Added executable `build.sh`: use `uv run` when available, otherwise create `.venv`
with Python 3.10+ and install the standalone build dependencies from
`tools/requirements-build.txt`. All arguments pass through to `tools/build.py`.
README now separates Linux packaging from Windows GameLab setup. The builder warns
when the SDK is absent and selected modules need generated class units or pet dyes.
Complete Windows-equivalent content still requires the extracted SDK from a prepared
Windows checkout; this change does not port GameLab/bootstrap or launch the game.

**Verified on Linux (package tooling, not a pinned-build game measurement):**
`sh -n build.sh`; `./build.sh core`; `./build.sh` (30 module packages plus the
all-in-one); an absolute-path invocation from `/tmp/opencode` selecting `core firearms`;
and parsing/decompressing every entry of all 31 output archives with `hwr_archive`.
The fallback venv/pip path was exercised; uv is not installed on this machine.
No live-game compatibility claim: SDK-generated content is absent here and GameLab
was not run.

## 2026-10-29: experimental Linux GameLab host

Moved Win32 launcher imports behind CLI dispatch: scenario listing/help now work
with native Linux Python. Linux doctor/run/reset dispatch to `gamelab/linux.py`,
which runs Windows Python and the existing GameLab implementation under Wine on
a private Xvfb display, with a separate 64-bit prefix under gitignored userdata.
The host refuses watch/default-watch runs, locks the prefix, bounds report/reset
startup, handles SIGTERM, and cleans up only its own Wine server/display. Existing
Windows save/build/focus/capture/teardown checks are retained, not waived for Wine.
`tools/gamepaths.py` now discovers the real Proton appdata tree in the game's Steam
library; the bridge forwards it for save backup discovery instead of mistaking
its private Wine profile for the player's real profile. Setup/limitations are in
`docs/gamelab-linux.md`.

**Verified on Linux, not a pinned-build game run:** 11 host regressions pass
(`.venv/bin/python -m unittest gamelab.test_linux -v`), including native CLI,
Windows doctor dispatch, path/environment isolation, watch refusal, host lock,
timeout cleanup, Proton discovery and an actual Xvfb start/stop. Compilation and
`git diff --check` pass. No private-prefix processes remained after testing.

System Wine 11 is 32-bit and returned Bad EXE format for the downloaded official
CPython 3.11.9 x64 embedded interpreter. The installed Proton 7 Wine64 binaries
successfully ran the Windows doctor with the bridge's own prefix and display
(not the game's Proton prefix). Doctor found build 25932569 matching the pin,
30 real cloud save files and 16 real Proton backup files. It exited 2 because
Windows Python deps, Windows Steam/toolchain, SDK/shim, save confirmation and smoke
boot are not ready. HoH1 was not found and awaits the user's install/ownership
answer; no decline was recorded on their behalf. The initial Wine initialization
blocked on an optional Mono installer; the private prefix was explicitly cleaned
up, and the bridge now disables Mono/Gecko installation prompts.

**Unverified:** live game startup, Wine Steam integration, DLL injection/capture,
hidden desktop/job support and `null-payload`/`mod-all` on Linux. Native Windows
execution also needs its normal regression run. No game was launched; no save
backup was confirmed/restored, and no player saves/config/install were modified.

### HoH1 installation follow-up

After the user installed HoH1, Steam appmanifest 677120 pointed to the native Linux
install (`Heroes of Hammerwatch/HWR`, not `HWR.exe`). Discovery incorrectly rejected
it. `valid_hoh1` now accepts either executable name with `res/assets.bin`, including
from Windows Python under Wine, since importers only consume the game assets.
Doctor's manual path validation/messages also recognize either name.

**Verified:** Wine64 doctor now reports `[ok] HoH1 install (optional)` using the
automatically discovered install; no user-provided path was guessed or recorded.
All 12 Linux host regressions pass, including a native-HoH1 fixture that is rejected
without its archive and accepted from both host and Wine platform perspectives.
Doctor still exits 2 for the previously reported runtime/toolchain, generated content,
backup and smoke prerequisites. No game was launched or saves modified.
## 2026-10-31: reproducible Linux GameLab runtime

The Linux host can now complete the real smoke loop, not just run host unit tests.
`null-payload 20261031-150725` passed in 45.9 s with a newly built fixture (three
boots), real capture, exact enabled-mod checks, graceful teardown and unchanged
user config/saves/install/focus. Its town/end captures were inspected. The SDK
export `export-datatables 20261031-150939` passed in 179.2 s: all 326 datatables
exported and `bootstrap.py --verify` matched the committed manifest. Doctor's
subsequent smoke `null-payload 20261031-151334` passed in 19 s.

Reproduction is `./gamelab.sh setup`, `./gamelab.sh doctor --fix`, then
`./gamelab.sh run null-payload --mode lab`. Steam must be running and signed in.
The launcher stages only the two Nix definition files, never ignored saves or
game assets. The lock pins GE-Proton 11-11, its FHS runtime, Xvfb and MinGW;
the setup script pins and SHA-256-checks CPython 3.11.9 and Windows wheels.
All Windows processes remain on a private Xvfb display and private Proton prefix.

Measured blockers and fixes (no isolation assertion was disabled):

- System Wine was 32-bit. Standalone Wine 11 ran Python/SDK extraction but could
  not authenticate to native Steam. Proton supplies that bridge and starts OpenGL.
- `IsProcessInJob` rejected a process handle opened with only the limited-query
  right. Open with the documented `PROCESS_QUERY_INFORMATION` right and declare
  pointer-sized ctypes handle arguments; the original containment assertion passes.
- Main-menu Return is routed to mouse hover while `WindowInput.m_usingMouse` is
  true (`scripts/GUI/WindowObject.as`). An Xvfb cursor is not over Singleplayer.
  Posted Down/Up selects keyboard navigation before Return, preserving the first
  menu row. Longer key holds did not fix this and were reverted. No mouse warp or
  focus-changing API is used.
- Windows Python cannot execute Linux Git/MinGW. The host supplies measured Git
  provenance and compiler facts and cross-compiles the capture shim. Optional
  `HWP_TRACE_INPUT=1` SDL-event tracing was added for observation-only diagnostics.
- A failed datatable export had left `_index.json`, which previously suppressed
  retries. Only a complete index with all output files now counts as cached.
- Proton can discard inherited stdout. A Windows bridge entry records output and
  the actual Windows exit code, rather than treating launcher exit zero as PASS.

The existing doctor saves gate backed up and re-hashed 48 files at
`saves-backup/2026-10-31T13-53-37`; no restore was performed. Both native game SDKs,
all HoH1 imports, class units and pet dyes were generated locally. Native
`./build.sh --check` and the complete 30-module/all-in-one build passed afterwards.

The all-mod gate initially failed its exact enabled-set assertion: only the three
fixture mods loaded. Inspection of the lab rotations showed that header offset 8
was a 64-bit `mtime * 1000` (within 2 ms), not float play time plus a build number.
For example, the complete value was 1793473673479, whose high word was 417
(previously mislabelled the game build). The low-word values
2472295688 < 2472310397 < 2472311047 were increasing, while their float
interpretations sorted backwards because bit 31 was set. `hps.current_save` now
compares full unsigned 64-bit timestamps; sandbox regressions cover the sign
boundary, low-word rollover and byte-identical header encoding.
`mod-all 20261031-151727` then passed in 20.2 s, including all 30 content mods
enabled exactly, core startup, clean script load, capture and every outer
isolation assertion. Its end capture was inspected. Finally, rerunning setup
and `doctor --fix` with the finished launcher returned exit 0 / green using the
existing generated trees and smoke stamp. All 31 host regressions pass.
`null-payload 20261031-152035` then passed again in 18.5 s, including removal of
the previous all-mod scenario's links and exact fixture-only mod verification.
The final full-width timestamp implementation was verified again by
`mod-all 20261031-152227` (PASS, 20.5 s); its end frame was inspected.

## 2026-11-07: where potion charges come from (source review)

`PlayerStats.PotionCharges` starts at 0 and only `Modifiers::Potion` adds to it. The apothecary's `potion-charges` upgrade has 5 steps, each 1 more charge. Uncommon trinkets add 2 and 1, an epic trinket 1, a rare equipment modifier 1, so one of each reaches 9. `tweak/town/hero_titles.sval.json` also has `Modifiers::Potion`: its charge values weren't read. The party frames' column is sized for this: 1 to 5 is the normal case.

## 2026-11-06: the Magic Shop in a joined co-op game (issue #64, source review, no game run)
- **No client-only failure found in source.** Town Magic Shop NPCs (mystic, apothecary,
  enchanter, spell mastery trainer in `prefabs/town/buildings/magic_shop/magic_shop_tier_1.pfb`)
  use the vanilla client path: `Player.as:1341-1357` sends `UseUnitSecure`, the host checks
  `CanUse(husk)` and sends `UseUnit` back (`PlayerHandler.as:500-536`), and the client's
  `Use` opens the shop window locally (`AShopContent.Interact`). No mod overrides, swaps or
  outranks them. No mod adds a "magic shop" option of its own.
- **Run-start Magic Shop row** (`SelectSkillSphereLoadout`, `Missions/MissionSkillSphere.as`):
  the row's func is `magic_shop open` (line 25) with no `IsServer` gate; the row is left out
  when the character has no sphere to pick (`BuildGUI` returns false at line 56, so it is
  hidden, not greyed). The picked sphere is applied on each machine at Started
  (`NetSetStatus` -> `OnPlay` -> `SkillTempUp`).
- **E in the sphere picker** (`SelectSkillSphereSelector`): E is both gameplay Use and
  MenuAdditional. `BaseGameMode` hands the live `gameInput` to the window manager, so the
  picker's `ScrollbarWidget.Update` (`ScrollbarWidget.as:369`) sends ClickDown to the hovered
  sphere on `gameInput.Use.Pressed`, while the window's MenuAdditional calls `Apply()`
  (line 268) and closes it in the same frame. "select" fires on ClickUp, so E applies the old
  pick and never selects the hovered one. Host and client alike.
- **E on the setup screen** does nothing at all, silently, when the rows cost more than the
  player has (`MissionLoadoutMenu.Play`, `if (!m_canAfford) return;`; the hint is dropped too).
- The architect `MissionLoadoutMenu.as` override now logs `run-start: row '<id>' opened on the
  host | client (peer N), status S`, the clicks ignored after Start and E ignored for the cost.

## 2026-11-06: who opened a secret (issue #98, `laststats`; source review, no game run)

- `WorldScript/Player/SecretFound.as` is the only place `secrets-found` is added
  (`%STAT Add secrets-found 1 GetLocalPlayerRecord()`, in `ServerExecute`, and
  `ClientExecute` calls `ServerExecute`): every machine credits its own player, so a party
  shares every secret. It is used only by the 44 `prefabs/<theme>/secret_small_*.pfb`
  (no level file names it), each wired the same way: a `UnitDestroyedTrigger` on the
  breakable wall `doodads/walls/<theme>/_secret_dst_*.unit` (class `Breakable`, scene
  switching per hit) runs `SetLight`, `RewardSpot` (Secret), `DestroyUnits`, `PlaySound`,
  `PlayPlayerVoice` (radius 32 at the wall: vanilla's own "who found it") and `SecretFound`.
- `UnitDestroyedTrigger` registers its callback on the host only and sets `Instigator` to
  the destroyed wall, not the attacker; the Destroyed event carries no attacker either.
  The attacker is known in `Breakable.DamageEffects(dmg, pos, dir, attacker)` on every
  machine: the hitter's own machine calls it from `Damage` (`dmg.Attacker`), the others
  from `NetDamage` after `UnitHandler::UnitDamagedByMe/ByPlayer` resolved
  `PlayerHandler::GetPlayer(peer)` (a summon's hit is sent as plain `UnitDamaged`: no
  attacker).
- A world script's `ServerExecute` return value reaches each client's
  `ClientExecute(SValue@)` (vanilla `DestroyUnitChance` sends unit ids that way); with a
  null return the clients still run `ClientExecute(null)`.
- `Stats::Add(hash, n, null)` adds only to `g_myTownRecord.statsTown` (and checks the
  stat's accomplishments); with a record it also adds to `statsChar` and `statsRun`.
  `secrets-found` has accomplishments (10 .. 4000, attribute rewards).
- `laststats` now overrides `SecretFound.as` (host names the opener: the breaking hit's
  player, else the nearest living player; the peer travels in the return value) and one
  line of `Breakable.as` (`HWP::LastStats::NoteBreak`). Untested in game.

## 2026-11-06: tabs built at run time (issue #98, `laststats` board; source review, no game run)

- `MenuTabGroupWidget.AddChild` registers a `MenuTabWidget` child as a tab; `SetChecked(int)`
  marks one by index (-1 marks none), `StepChecked` moves it. A `MenuTabWidget` click runs
  `m_tabGroup.SetChecked(this)` then `m_host.OnFunc(this, m_func)`; `m_func` and `m_value`
  are plain script fields, and `Widget.CloneInto` (`w = this`) copies them into the clone.
- `AWindowObject`'s constructor runs `RefreshInteractableWidgets` once, so tabs cloned into
  a window afterwards need another `RefreshInteractableWidgets(m_widget)` to take clicks.
- The vanilla tab marker is `gui/gui.png` `0 424 11 6` (the guild hall's player menu); the
  previous / next tab bindings are `MenuPreviousTab` / `MenuNextTab`, shown by
  `binding-display` widgets that need `SetBinding` again in `RefreshKeybinds`.

## 2026-11-06: summons that never block a player (source review, no game run)
- Every vanilla player summon keeps players from bumping into it with one collision-shape
  flag in its unit file: `ignore-player="true"` on every shape of its `<collision>` (the
  crusaders' solid circle and hit sensor alike): `players/priest/units/crusader_*.unit`,
  `players/ranger/units/wolf.inc`, `players/warlock/units/fiend.inc`, the
  `players/shared/units/mercenary_*.unit`, `ballista_heavy.unit` (a static collision),
  `players/pets/*.unit`, `players/items/spider_hatchling_player.unit` and `trinket_punisher.unit`.
  No enemy under `actors/` has it. "ignore-player" is one of HWR2.exe's strings.
- No script call does the same: the decompiled scripts never call one; the only collision
  setters they use are `UnitPtr.SetShouldCollide(bool)` (all collision, walls too). The engine
  API lists `SetCollisionTeam(uint16 team)`, which no vanilla script or mod calls (its effect is
  unmeasured). The Forgemaster's risen get the flag from their generator
  (`tools/generate/make_forgemaster_risen.py`), not at raise time.

## 2026-11-06: the cursor's world point for a directional skill (issue #98, source review)
- A `PlayerSkillDirectional`'s `NetActivate(target)` gets only the aim direction. The world point
  under the mouse is read the way a TargetAOE skill reads it (`PlayerTargetingHelper.as:264`):
  `xy(ToWorldspace(GetInput().MousePos))`, only when `!GetInput().UsingGamepad`.
  `MouseBase.as` treats a negative `MousePos` as no reading (the mouse off the window).
  The Forgemaster's `PickBody` uses it on the caster's client only; other peers get the unit id.
- GameLab's `input` verb writes `GameInput.AimDir` but not `MousePos`, so a lab cast aims with
  the posted direction while the cursor stays wherever the hidden window's mouse is. A lab test
  of the cursor pick has to write `MousePos` itself, as `gamelab-hands` `Verbs_firearms.as` does.

## 2026-11-06: how a run is won (issue #96, `laststats`; source review, no game run)

- A run is won at the last floor's exit: `LevelExitNext` / `LevelExitAreaNext` call
  `MissionManager::NextLevel()`, which looks up the level's `m_idNext`; when no level of the
  `MissionDef` has that id it calls `AbortMission(Succeeded)` (`Missions/MissionManager.as:171`).
  The host sends `SetMissionState` to everyone, `NetSetMissionState` sets `currMissionState`
  on each machine's local `PlayerRecord`s, and the level changes to the town. There is no
  hook or event at that point; the town's `PostStart` opens `MissionEndMenu` for the local
  record, whose constructor resets `currMissionState` to `None`. A mod sees the win only in
  a `PlayerRecordLoad` hook while the town loads (as laststats and farming already did).
  The Wave Arena (`hwp_wave_arena`) ends the same way through its champion spawner's exit
  portal, so a mod that means "won" must leave it out by mission id.
- A `HUDAnnounceStyle` draws over open windows unless it says `top-draw` false (default
  true, `HUDAnnounce.as:274`): `HUD.DrawPost` (after the window manager) draws those
  (`DrawTop`). `title-color` works with `HUDAnnounceTextAnimationFade`, which passes the
  style's title and text colours with its alpha.

## 2026-11-06: enemy armor and resistances, and which bosses refuse buffs (issue #96, `bosses`; source review, no game run)

- An enemy's armor and its fire, ice, lightning and poison resistances are flat ints on its
  own `ActorProperties` (`m_armor`, `m_resistanceFire/Ice/Lightning/Poison`, from the unit's
  `armor` / `res-*`), one object per spawned unit (`CompositeActorBehavior.LoadParams` makes
  it) and one per state of a `StateActorBehavior` (`state.m_props`, swapped in by
  `SetActorProperties`). `CompositeActorBehavior.Damage` uses
  `ApplyArmor(dmg, m_buffs.ArmorMul().x * m_armor * (1 + g_ngp * EnemyNGPArmorMul), pen)` (`.y`
  and `EnemyNGPResistanceMul` for the resistances); `ApplyArmor` takes `a = value *
  ArmorApplyEfficiency` and keeps `1 - a / (1 + a)` of the damage, so there is no cap: any
  value reduces less than 100 %. Penetration only applies to a positive value. No vanilla
  actor has a negative armor or resistance.
- `ActorBuffList.ArmorMul()` is the product of every buff's and stack's `armor-mul` /
  `resistance-mul`, each lerped by the buff's intensity (`Modifiers::lerp`, not clamped), so a
  buff at 0 0 (Pelor's Fury) zeroes whatever the properties say.
- `Damage` runs on the machine that works the hit out (the attacker's), so a mod that changes
  an enemy's properties must do it on every machine.
- `boss_avatar.unit` and `boss_face.unit` are `no-buffs`: `CompositeActorBehavior.ApplyBuff`
  returns false for them, so a buff-based boss change misses them. 23 vanilla units carry the
  `boss` actor tag; the Serpents' and Harbingers' shared health units
  (`boss_serpent_health.unit`, `boss_harbingers_health.unit`) carry the boss bar without the
  tag and have no armor (their bodies are `TransferDamageActor`s with their own).

## 2026-11-05: an unbreakable tavern table, the hall walls (source review, no game run)

- **A `Breakable` breaks when its script `m_health` runs out, counted on each machine.**
  `Behaviors/Objects/Breakable.as`: `ResetHealth` reads the unit's `health` data (tavern
  `table_wood_*`: 60, the long ones 100); `DamageEffects` subtracts each hit (`Damage` on the
  attacker's machine, `NetDamage` on the others) and, at 0 or below, destroys the unit and,
  when `Respawn` is on, leaves a `SpawnerBehavior` that makes it again after
  `respawn-time` (tables: 24 s, +-10%). The fields are public, so a mod can top
  `cast<Breakable>(unit.GetScriptBehavior()).m_health` up on every machine to keep one unit
  from breaking (roulette, issue #63). The stone tables (`table_stone_*`) have no behaviour
  and never break; every wood table is a `Breakable`.
- **The tavern hall's inner walls** (tiers 1-3, world = prefab + (-64,-176)): the north wall
  `h_32` pieces at y -256 collide down to y -240 (`h_32.inc` rect `-4 0 40 16`); the west
  wall `v_32` pieces at x -240 out to x -224 (`v_32.inc` rect `0 12 16 40`). The front wall
  is at y -64 with the door at x -176. A prefab's walls are under `statics`, not `units`.
- An NPC's idle frame N faces N x 45 degrees, clockwise from east (`AnimString`): 0 east,
  2 south (toward the camera), 4 west, 6 north.

## 2026-11-08: objectives rolled per floor (issue #67, source review, no game run)

- `HWPObjectiveSpawn` is added with exec-chance 1 (`Generation.as` Install), so the
  generator command itself always runs; the chance lives in `Run`, rolled with `randi(100)`
  like `puzzles.room_chance` (one to three extra `randi` draws per floor, before the
  vault and lever picks; whether that stream is seeded per floor was not checked).
- `make_config.py` refuses a default that isn't one of the `values`, so the agreed list
  [0, 10, 25, 50, 75, 100] gained 15 for the exit's default.
- An unsealed floor needs nothing at Start: the exits are only disabled by `Seal()`, called
  when `g_exitPresent`, which only generation or an exit lever unit (`AdoptFromUnits`) sets.
  A client gets `exit_present false` from `objectives.state` and calls `Unseal(true)`, which
  touches no script when nothing was sealed.

## 2026-11-06: where wall art sits, and why a lever can't go on a south wall (issue #74, objectives)

Source review of the decompiled generator scripts and vanilla unit/prefab data (pinned build's
`gamecode/`); no game run. What the objectives levers' new wall placement relies on:

- **Every wall cell's art is drawn 32 px above its cell.** The wall units (`doodads/walls/*.inc`)
  all draw with `origin="0 32"`: a wall with floor south of it (`x_s`, `h_16`) is 16x48, its top
  at cell y - 32 and a 32 px face down to the cell's bottom edge (the floor line); every other
  wall (`x_n`, `x_e`, `x_w`, `x_x`, corners, caps) draws only its 16x16 top, 32 px up. So a wall
  south of the floor covers the two floor rows in front of it, and nothing on it can be seen: no
  south-facing wall art exists (vanilla has `button_wall_n/e/w` and `button_wall_pull_n/e/w`, no
  `_s`). A floor unit in those two rows is drawn under the wall's top, sorted by y.
- **Wall-mounted units stand on the wall's edge.** On a north wall (floor south of it): the wall
  cell's bottom edge at its centre, cell + (8, 16). Torches (`DungeonInstanceBrush.SpawnTorchDeco`,
  `pos + vec3(0, 16, 0)` on cell + 8) and `button_wall_n` in `dungeon/special/trap_room_e_1.pfb`
  (grid-pos -7 -5: cell 16.5, 7.0, below wall row 6) both do. On a side wall: the edge facing the
  floor, the art drawn into the floor side (`button_wall_e` origin x 3 of a 3 px frame, i.e. west
  of the unit; `_w` east of it). `crypt/special/trap_room_e_1.pfb` stands `button_wall_e.pfb` at
  the west edge of wall column 18 (cell 18.0, 7.0), `temple/special/call_to_arms_room_w_11x11.pfb`
  `button_wall_w.pfb` at the east edge of wall column 12 (cell 13.0, 3.5).
- **A torch needs open floor below its wall cell.** `SpawnTorchDeco` returns early unless
  `IsOpen(x, y + 1)` (Floor or Breakables) for the wall cell the torch belongs to; the walls are
  filled after the brush's painting list. Vertical-wall deco (`SpawnVerticalWallDeco`) is empty in
  `DungeonInstanceBrush`, so east and west walls never get torches.

## 2026-11-05: the Shady Trader's orb offers show the rank they grant (issue #70, vanilla bug)

Source review only, against the decompiled scripts of the pinned Build 176 (Steam build
25932569); no game run (the user was playing).

- The in-run trade window is the Shady Trader (`ShopContent/ShadyTrader.as`,
  `ShadyTraderShopContent` / `ShadyTraderMenu`, `gui/shady_trader.gui`, lang
  `menu.shady_trader.*`): three deals, each a cost and an offer. An orb on either side is a
  `ShadyDealSkill`; the cost takes one temp rank (`SkillTempDown`), the offer gives one
  (`SkillTempUp`).
- `ShadyDealSkill` stores one index for both sides, `max(0, min(GetSkillLevel, n) - 1)` with
  `n = m_levelParams.length()`: the rank the player has now. That is right for a cost and one
  rank low for an offer. The index picks the title colour (`m_levelQualities`) and the
  description (`GetSkillDescriptionParams(..., index + 1, ...)`: the `%param%` values and the
  highlighted entry of each per-rank row). The title has no rank number.
- Index facts: `m_levelParams[i]`, `m_levelQualities[i]` and `m_levelSkillCost[i]` belong to
  rank `i + 1` (PlayerClass.as `LoadParams`: the base `skill` dict, then each `upgrades`
  entry); `GetSkillLevel` is picked + combo + temp ranks + the `level-bonus-stat` stat +
  `starting-level`, so it can pass `n`. The orb picker (`GiveSkillSphereMenu.SetSkillUI`) shows
  the next rank as index `min(GetSkillLevel, n - 1)`, title `name + " " + (index + 1)`, and
  passes `index + 1` to `GetSkillDescriptionParams`. (`SarcophagusRewardSkillSphere` and the
  trader's own `GetSkillDropRateChance` use `min(GetSkillLevel + 1, n - 1)`, one further;
  left alone, they only pick a quality.)
- The deals are rolled once, on the first `MakeShopWindow`, and saved as `"skill", idHash`
  pairs in the `cost` and `offer` arrays; the index was recomputed only on construction and
  load.
- Fix: hwplib overrides `ShopContent/ShadyTrader.as` (nothing else did; `.orig` kept).
  `ShadyDealSkill` takes `offer` (false by default, so a cost is as before), set by
  `GenerateShadyDealOffer` and by `Load` for the `offer` array (a default parameter on
  `LoadIShadyDealComponent`). `RefreshLevel()` recomputes the index on every `GetQuality`,
  `GetName` and `GetDescription`: an offer uses the picker's `min(GetSkillLevel, n - 1)`, a
  cost vanilla's. An offer's title carries the rank number, as the picker's does. Save format
  unchanged.
- Unverified in game: the window text, and that a skill offer whose orb was maxed after the
  roll shows the last rank (what the trade then gives is vanilla's `SkillTempUp`, unchanged).
