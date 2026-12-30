if not TMW then return end

TMW.CHANGELOG_LASTVER="10.0.0"

TMW.CHANGELOG = [==[
## v12.1.7
* Fix Missing Buffs/Debuffs icons not updating when you die or are resurrected.
* Make item cooldowns respect recovery rate modifiers, matching spell cooldown behavior.
* Fixes for WoW 12.2

## v12.1.6
* Fix spells showing a cooldown during the global cooldown from wand shots in Classic Forever.
* Fix SpellUsable.lua:188 error on Classic clients (#2509).
* Fix "MAX_SPELL_SCHOOLS has changed" error on login on Classic clients (#2507).
* Fix power checks sometimes not updating for spells on the action bar under a replaced spell's name (#2511).
* Fix ADDON_ACTION_BLOCKED errors from item range checks on friendly units in combat (#2511).
* Fix Buff/Debuff and Missing Buffs/Debuffs icons with "Hide while secret" sometimes staying hidden after combat ends.
* Fix group Specialization settings in Classic Forever showing the class instead of the talent trees.
* Fix the Spell Learned condition not working with spell IDs (#2519).
* Fix hidden Cooldown Manager viewers reappearing after hiding and showing the UI, or after leaving a vehicle (#2518).

## v12.1.5
* Forever and ever and ever and ever and ever
* Added the "Equipped item type" conditions for the main hand, off hand, and ranged slots - checks what kind of weapon, shield, or off-hand item is equipped (#2496).
* Added Armor, Dodge, Parry, Block, and Defense conditions.
* Added the "Enemies in Range" condition, which counts hostile nameplates within a range (#1951).
* Added `/tmw timer timer-name [start||stop||pause||reset||restart]`, which controls Timers the same way `/tmw counter` controls Counters.

## v12.1.4
* The Underlay on Buff/Debuff (combat ready) icons now becomes a real Absent state when Blizzard's Cooldown Manager covers the icon's spells.
* Added the "Aura Present (via CDM)" condition - checks an aura presence in combat by reading Blizzard's Cooldown Manager.
* Added a "While Aura Present" animation trigger for Buff/Debuff (combat ready) icons, which plays an animation on each aura for as long as that aura is present (#2491).
* Added a "While Aura In Pandemic" animation trigger, which replaces the bespoke pandemic animation options on Buff/Debuff (combat ready) icons, allowing for use of more animations with more settings.
* Added the "Icon: CDM Pandemic" animation - the pandemic animation Blizzard's Cooldown Manager uses.
* Added more sort options to Buff/Debuff (combat ready) icons.
* Buff/Debuff (combat ready) icons now work on mouseover and other units that the game sends no aura updates for.
* Fix the Activation Border drawing over an icon's text instead of under it (#2490). Animations now draw under text on every icon type.
* Fix stacked meta icons showing nothing after a component icon hid itself, most often seen while the GCD was active (#2488).

## v12.1.3
* Added a "Stack icons" option to meta icons (#2478) - the meta icon draws its component icons in its place, first one showing on top, which is the only way it can show icons whose visibility is secret (cooldowns and auras in combat, Mythic+, or PvP).
* Fix the Mounted condition not updating sometimes.
* Fix Buff/Debuff (combat allowed) icons with an Underlay opacity of 0 drawing their icon texture at full opacity in groups set to only show in combat (#2480).
* You can now Shift-click or Shift+Tab a suggestion in the Name field of a Buff/Debuff (combat ready) icon to insert every spell ID that shares that name (#2473).

## v12.1.2
* Buff/Debuff icons and conditions once again work for spells that Blizzard flags as never secret (#2470).
* Added "Group Contains Class" condition - checks whether you or anyone in your party or raid is one of the selected classes.
* Fix the frame suggestion list used by group position anchoring freezing the game in UIs with very large numbers of frames.
* Fix animations on Buff/Debuff (combat allowed) icons drawing underneath the auras instead of on top of them, and the Activation Border animation having no effect on Buff/Debuff (combat allowed) icons with an Underlay opacity of 0.

## v12.1.1
* Missing Buffs/Debuffs icons now work in combat, Mythic+, and PvP for spells that Blizzard flags as never secret, which includes the usual raid buffs. Previously they reported every unit as missing everything in those situations.
* Fix: Missing Buffs/Debuffs icons watching a group of units ignored the Buff or Debuff setting, matching a debuff of the same name as the buff being checked for.
* Fix: #2463 - try to fix edit mode taint by avoiding use of HookScript
* Fix #2464 - The "Auras" state's Icon Tint & Texture color and desaturation had no effect on Buff/Debuff (combat allowed) icons.
* Fix Shadow Priest Voidform detection, which broke in 12.1 when Void Volley became a charge-based spell.

## v12.1.0
* Added support for Blizzard's new 12.1 aura system via a new "Buff/Debuff (combat allowed)" icon type.
  * The existing Buff/Debuff icon type has been renamed to "...(combat restricted)" and no longer functions in combat under any circumstances due to new restrictions.
  * Cooldown Manager is not needed or used to provide data to these new icons.
  * These new icons have a few limitations:
    * Only one unit can be checked
    * Spell filters can only filter buffs on friendly units, and debuffs on enemies. Spells that Blizzard flags as never secret are exempt and can be filtered on any unit.
    * Currently, only spell IDs (not spell names) can be filtered for.
    * There is no "Absent" state - an aura that isn't active has nothing to draw. An "Underlay" opacity stands in for it, drawing the icon beneath the auras so that it shows wherever there is no aura.
    * tullaCTC is not yet able to style the cooldown swipes on these icons.
* Added a "Show tooltips on mouseover" global setting (#2439). When enabled, hovering an icon shows the tooltip of the spell, item, or aura it is currently showing. A companion setting suppresses the tooltips in combat.
* Added a "Show activation border" setting to Cooldown and Reactive Ability icons (#2268, #2456). When checked, the icon draws Blizzard's spell activation border whenever the spell it is tracking has one on your action bars, without needing a notification and condition per icon.
* The deprecated Edit Mode setting to hide Blizzard Cooldown Manager viewers per edit mode layout has been fully removed. The per-group setting remains.
* Default text layouts for horizontal and vertical bar groups now show stack text in a separate display.
* Fix totem.lua:159: attempt to perform arithmetic on local 'start' (a secret number value)
* Fix #2457 - Floating Combat Text notifications stopped working after Blizzard rewrote Blizzard_CombatText (retail 12.0, Classic 2.5.6).

## v12.0.13
* Fix #2444 - Auras.lua:245: attempt to index local 'unitData' (a nil value)

## v12.0.12
* Added "Addon Restriction Active" condition (#2414) - checks if any selected restriction types (Combat, Encounter, Challenge Mode, PvP, Map, Chat) are active.
* Fix #2410 - Buff/Debuff icons rarely failing to emit a duration object
* Fix #2423 - Player stats and similar are now secret
* Fix #2428 - buff.lua:848: attempt to get length of local 'points'

## v12.0.11
* Fix #2401 - Lua Value icon type to not break when the user code returns secrets.
* Fix #2381 - Icon sometimes has a delay in showing as ready.
* Fix #2405 - Errors when totems expire.
* Fix CooldownSweep.lua:215: attempt to compare number with nil

## v12.0.10
* Support timer bars for totems once Blizzard releases GetTotemDuration
* Fix #2378 - cast.lua compound unit tokens are not allowed for this call
* Fix #2398 - Auras.lua:303: attempt to index a nil value
* Fix #2380 - PlayerNames.lua:112: table index is secret
* Fix #2385 - Mounted condition doesn't update if no other icon is tracking player auras.
* Fix #2386 - attempt to compare local 'start' a secret number value tainted by ForceTaint_Strong
* Fix #2379 - Deleting groups temporarily clobbers some icons from the GUID lookup

## v12.0.9
* Fix #2371 - Corruption treated as Immolate
* Fix #2375 - cast.lua:153: bad argument #1 to 'UnitGUID'
* Fix #2373 - IconType.lua:121: attempt to call global 'issecretvalue' (a nil value)

## v12.0.8
* Fix assorted errors

## v12.0.7
* Fix assorted errors
* Adjusted mana bar color on Resource Display icons
* Added "Raid" aura filter

## v12.0.6
* Added "Class or Primary Resource" as an option to Resource Display icons.
* Added new WoW 12.0.1 filters to the Buff/Debuff icon type.
* Added native integration with TullaCTC for styling timer text.
* Specialization settings are now available to global groups.
* Fix aura events not getting registered when tracking auras on many different units across all TMW icons.
* Fix items sometimes showing with a ? texture.
* Workaround a Blizzard bug where secret recharge durations for a max-charge ability are ignored.
* Masque settings are now stored against TMW groups' unique identifiers instead of against group IDs. Masque will absorb any per-group customizations into the first TMW profile you log in with.
* The Edit Mode "TMW: Always Hide" CDM setting has been deprecated in favor of new settings on TMW groups that allow greater flexibility.

## v12.0.5
* Fixed an issue that could cause some edit mode dialogs to be really wide.

## v12.0.4

### Midnight Aura Improvements
* Buff/Debuff icons can now filter auras by name/id if those auras are displayed by the Blizzard Cooldown Manager. This requires the CDM to be enabled, shown, and have the spell tracked by at least one of the CDM's icon or bar groups.
* Buff/Debuff icons can now have a blank spell filter without having to be a Group Controller.
* Buff and debuff duration conditions can also check for specific spell names. If the aura is detectable by name via CDM data and is present, its duration will be assumed to be infinite.
* A setting has been added on the Cooldown Manager frames in edit mode called "TMW: Always Hide" that can hide a CDM group while still allowing aura extraction.

### Other
* Resource Display now have secret-compatible percentage threshold settings for applying custom Opacity & Color above or below certain values.
* Workaround broken Blizzard spell override behavior for Voidform/Void Volley.
* Fixed numerous secret errors.
* Handle (avoid) secrets in Totem checking.

## v12.0.3
* Groups can now inherit their opacity from an icon. This allows an entire group to take on opacity that is driven by a secret aspect, like cooldown readiness or spell casting state. This also allows using an icon's conditions to drive group opacity.
* The Spell Cast condition can detect secret casts if the spell filter is empty and the "Casting" checkbox is chosen.
* Fix: Prevent secrets in the import/export menu, which would break scrolling.
* Fix: Incorrect stack text shown on item cooldown icons.

## v12.0.2
* Midnight: Restored spell cast conditions since they still work against `player`.
* Midnight: Fully obsolete health and power conditions that are always secret.

## v12.0.1
* Midnight: Minor clarifications of secret behavior
* Midnight: Add cooldown numbers on charge CDs
* Midnight: Fix error in cast icon type

## v12.0.0
* WoW Midnight support. 
* TBC Classic Anniversary support.
* Timer bars now choose their start/completion color based on the default shading style of the cooldown sweep for the icon type. This means that buff/debuff and similar icons start at the Completion Color (default green) and move towards the Start Color (default red) as they expire.
* Bar icons can now have smoothing enabled (most useful on Resource Display icons). Midnight only.
* Fix: #2311 error caused by IconModule_IconEventConditionHandler enabling unconditionally

## v11.2.8
* Fix #2310 spec checking broken below level 10 on Classic Era.

## v11.2.7
* Fix #2309 Additional assorted talent/spec errors on Classic Era.

## v11.2.6
* Fix #2307 C_SpecializationInfo.GetTalent: query.specializationIndex must be specified.

## v11.2.5
* New condition: Armor Repair Level - Checks the lowest durability percentage of any equipped gear.
* Meta Icons and Icon Shown conditions now use pure event-driven updates. This is made possible by dynamic, dependency-aware ordering of icon update checks. If you have circular dependencies between icons, you may find that some updates may be delayed by at least one update interval. 
* While Condition Set Passing and On Condition Set Passing triggers for notifications no longer evaluate while their icon's group is not shown/active. This now matches the behavior of all other notification triggers.
* Unit Conditions no longer evaluate while the icon that requested them is not shown/active.

## v11.2.4
* Fix Spells.lua:27: attempt to index field "SpellBookSpellBank" (a nil value)

## v11.2.3
* Fix missing Spell Activation Overlay condition in MoP.

## v11.2.2
* Add detection and warning of malfunctioning code in MetaTracker addon that breaks TMW.
* #2297: Shapeshift condition can now check by spellID.
* #2294: Add Delves to instance type condition
* Fix: #2298 Missing entry for 'DR-KidneyShot'
* Fix: #2293 Rune icon type config not loading in MoP


## v11.2.1
* Fix missing font in WoW 11.2

## v11.2.0
* Version Bump for WoW 11.2

## v11.1.9
* Fix: #2286 - Incorrect DR categories for MoP Classic
* Fix: #2285 - Perform extra spell cost calculations for monks to workaround bad data from Blizzard APIs while rolling.

## v11.1.8
* Fix: #2284 "Single-Button Assistant" cooldown tracking only worked after performing a `/reload`.
* Improve "Single-Button Assistant" to include abilities not on the action bar.
* New condition: Spell is Assistant Button action

## v11.1.5
* Added support for tracking "Single-Button Assistant" (1229376) as a cooldown. Note that all suggestible abilities should be on your action bars for proper functioning.
* Add missing localizations for some MoP spell equivalency groups

## v11.1.4
* Fix: #2276, #2277 broken Rune Cooldown configuration for Cata Classic

## v11.1.3
* Basic support for MoP Classic.
* New Condition: Spell is Assistant Suggestion (integration with 11.1.7 Combat Assist feature)
* Fix: #2274 Unit Class condition missing/incorrect classes in Classic/SoD.
* Fix: #2275 Activation Border animation not working in WoW 11.1.7
* Fix: The missing duration warning was sometimes showing at the wrong time.

## v11.1.2
* TOC bump for WoW 11.1.5
* Fix #2269 - [string "*Help.xml:44_OnLoad"]:10: attempt to index field 'arrow' (a nil value)

## v11.1.1
* Added support to new WoW 11.1.5 spell range events
* Fix: Adjust some parameters to better handle the 7 digit spellIDs that Blizzard started adding in 11.0.7
* Fix: #2266 Occasional incorrect cooldown duration for haste-affected cooldowns, especially those that have or can have charges, due to Blizzard not firing events.

## v11.1.0
* Fixes for WoW 11.1
* Fix: #2258 - Error when changing icon sorting within a group
* Fix: #2256 - Some currency conditions missing on characters that have never encountered a particular currency.
* Fix: #2253 - Listen to better events to pick up all weapon enchant changes

## v11.0.13
* Fix: #2250 - Currency checking error in Cata clasic

## v11.0.12
* Fix: #2248 - Error on characters with no talents learned.

## v11.0.11
* Fix: #2239 - Talent API issues on era and classic.

## v11.0.10
* Fix: #2228 - Cooldown bling appearing on groups with 0% opacity.
* Fix: #2230 - Raised max value of Maelstrom condition.
* Fix: #2231 - Some abilities not reflecting out-of-power state correctly.
* Fix: #2232 - Spell Queued condition not working on retail WoW.

## v11.0.9
* Fix various Lua errors.

## v11.0.8
* #1857 - Added LibCustomGlow animations.
* #2144 - Cooldowns and auras now accounts for time dilation. For example, timer freezes caused by talents, or boss mechanics like Jailer phase transitions or Chronomatic Anomaly fast/slow effects.
* #2214 - New condition: Spell Overridden. For all those pesky new Paladin talents with no way to figure out which spell is active.
* Fix: #2089 - Track swings with Crusading Strikes talent in swing timers
* Fix: #2125 - "script ran too long" when zoning into instances.
* Fix: #2191 - Icon Shown condition ignoring Shown/Hidden checkboxes for disabled icons/groups.
* Fix: #2193 - Icon overlay and border animations starting in the wrong state.
* Fix: #2215 - Spell Charges condition not updating for countable spells without true charges.
* Fix: #2219 - Prevent cooldown finish pulse from showing on hidden icons
* Fix: #2220 - GCD state not ending when GCD ends.
* Fix: #2221 - Error in text display copy menu.

## v11.0.7
* Fix: #2217 - Error in item cooldown conditions

## v11.0.6
* #2190: Added options to Buff/Debuff icons to source stack count from tooltip numbers.
* Fix: #2208 Uncommon issue with monk action bars
* Fix: #2210 Fix desync of current GCD duration


## v11.0.5
* Spell Cooldown and Reactive Ability icons are vastly more efficient if the tracked ability is on your action bars (macros excluded).
  * This is done by utilizing new WoW 11.0 APIs that are specific to abilities present on action bars.
* Fix: #2197 upstream issue in LibSpellRange-1.0 with range checking in classic/cata.
* Fix: #2201 Don't treat inactive hero talent trees as learned talents

## v11.0.4
* Fix: #2186 Activation overlays in Retail
* The cooldown charge sweep is now skinned with Masque.

## v11.0.3
* Fix activation overlays in Classic
* Fix the Tracking ACtive condition (again)

## v11.0.2
* Support Masque round spell activation overlays. 
  * Must be enabled in Masque -> General Settings -> Advanced -> Spell Alert Style (pick anything other than "None").
* Fix: #2178 Spell dragging to icons broken (again) in WoW 11.0
* Fix: #2179 Tracking Active condition broken in WoW 11.0
* Fix: #2182 Unlearned choice node talents missing from suggestion list
* Fix: #2181 Totem tracking by name broken, added new warlock talents to Guardians icon type
* Fix: #2183 Abilities like Void Eruption/Bolt not reflecting when the spell changes.

## v11.0.1
* Fix: #2174 - Autocast conditions not working
* Fix: #2176, #2177, #2175, Many spells not tracking cooldowns properly

## v11.0.0
* Added the original Lightwell icon type back to Cata Classic
* Fix: dragging a spell to an icon not working in WoW 10.2.7.
* Fix: #2168 floating point errors in alpha animations
* Fix: Icon fade animations not always working on condition icons
* Fix: #2170 specific aura variable indexes 1,2,3 not working on buff/debuff icons

## v10.2.7
* Initial support for WoW 11.0
* Fix GetTalentTabInfo call for SOD Phase 4
* Fix Tooltip Number conditions for Cata

## v10.2.6
* Additional updates for Cataclysm Classic, including handling for new player resource types.

## v10.2.5
* Support for Cata Classic.

## v10.2.4
* Fix: #2154 - Errors when tracking items by slot number when the slot is empty.
* Fix: #2155 - Item cooldown API was broken by Blizzard in 10.2.6.

## v10.2.3
* Fix #2148 - Aura Tracking broken in WoW 1.15.1

## v10.2.2
* Fix #2137 - Tracking active condition broken in Classic Era.

## v10.2.1
* Classic: Modern APIs added back in WoW 1.15.0 are used for buff/debuff durations and spell casts.
* Fix #2122 - Keyboard input blocked after UI reload in combat when Allow Config In Combat enabled.
* Fix #2132 - attempt to index field 'SuggestionList' (a nil value).
* Fix #2131 - Additional scenarios where current talent loadout can be unknown.

## v10.2.0
* Version bumps for all WoW versions. 
* Fixed classic client detection.
* Fix #2119 - Handle Blizzard's new, poorly-introduced range check restrictions.
* Fix #2121 - Efflorescence is now just a buff, no longer a totem. If you were using the Efflorescence icon type (which will now just show as "Totem"), switch to using a buff/debuff icon.
* Workaround #2114 - Most textures become Avenging Wrath when Avenging Wrath is glyphed.

## v10.1.6
* Support for WoW Classic Era 1.14.4. The classic era codebase has been merged into the main codebase, so some features that don't support classic may be present in a non-working state.

## v10.1.5
* Support for WoW 10.1.5

## v10.1.1
* Fix #2081 - Cooldown of Eternity Surge not trackable when Font of Magic learned.
* Fix #2082 - Increase Insanity condition max to 150.

## v10.1.0
* Fixes for WoW 10.1.

## v10.0.9
* The "Buff - Number Of" and "Debuff - Number Of" conditions now support tracking multiple units (e.g. `group 1-40`). (#1989)
* Fix #2066 - Enrage effects were not being stored properly when fetching auras for noncached units.
* Fix #2059 - Condition update were not happening at the proper time for spell cooldown conditions.
* Fix #2038 - Fix more scenarios in which talent loadout name is not available immediately after talent events fire.
* Fix #2075 - Spell cast percent completion was not filtering by name.
* Fix #2072 - Swing timer monitors were not initializing dual-wield state until an equipment change was observed.
* Fix #2071 - Tooltip Number conditions not working on retail. Also switched these conditions to use modern APIs, resulting in substantially better performance.
* Workaround #1978, #2055  - Add hardcoded workarounds for a few reported covenant abilities that can't be tracked properly by name (Soul Rot, Adaptive Swarm).
* Workaround #2065 - Blizzard's cooldown bling effect ignores opacity, so suppress it for hidden icons.

## v10.0.8
* #2054 - Workaround Blizzard issue breaking tracking Execute cooldown by name.
* Workaround rare aura tracking error in arenas (Auras.lua:302: attempt to index local "instance" (a nil value)).
* Try to fix issues with `focus` unit handling when focused arena teammates join a match after you.
* Wrath: #2046 - Blizzard moved GetItemCooldown for no good reason.
* Wrath: Fix Talents.lua:399: attempt to index global 'C_ClassTalents' (a nil value) and other similar errors.

## v10.0.7
* #2053 - Fix an issue that broke tracking of Void Eruption and other similar spells in 10.0.6.

## v10.0.6
* Loss of Control icons now show the locked out spell school in the `[LocType]` tag.
* Fix icon GUIDs not getting persisted when inserted into DogTag strings.
* Fix an issue where Missing Buffs/Debuffs icon type sometimes functioned as if the 'Only cast by me' setting was enabled, even when it wasn't.
* Fix #2048 - names in spell equivalency lists were not being lowercased, resulting in spells listed by name not working in buff/debuff icons.

## v10.0.5
* Implement new WoW 10.0 Aura handling capabilities, resulting in an overwhelming performance improvement for the buff/debuff handling parts of TMW.
* #2025 - Add events to Combat Event icons for empowered spell casts.
* Fix #2026 - [string "Condition_ITEMSPELL"]:3: attempt to index field '?' (a nil value)
* Fix #2027 - Shapeshift, Zone/Subzone, Loadout, Name, NpcID, and Creature Type conditions broken.
* Fix #2029 - Unit Exists condition against "player" is always `true`, even if False is checked.
* Fix #2030 - Unit Conditions were being ignored

## v10.0.4
*  Fix bugs in totem conditions (and a few others) introduced in 10.0.3

## v10.0.3
* Fix ClassSpellCache.lua:171: attempt to index field 'SpellData' (a nil value)
* Fix #2019 - Expired totems are now treated as absent by the totem icon type, even if the wow API says they still exist.
* Fix #2017 - Add workarounds for Blizzard bugs around some Evoker ability and talent combinations.
* Wrath: Fix #2011 - PlayerNames.lua:100 attempt to concatenate field '?' (a nil value) 
* Wrath: Fix #2016 - "Unknown class DRUID"
* Wrath: Fix #2006 - Totems conditions once again function against any totem rank.

## v10.0.2
* Unified codebase for Retail and Wrath versions.
* #1992 - Added Talent Loadout condition.
* #1749 - Item Cooldown conditions no longer treat unusable items as having a cooldown of zero.
* #1758 - Added Spell Cast Percent Completion condition
* Wrath: #1996 - Add Rune Strike as a swing timer trigger
* Fix #1984 - attempt to index local 'conditionData' (a nil value)
* Fix #1998 - Error with Raid Warning (Fake) text notifications
* Fix #2001 - Points in talent not updating when switching specs

## v10.0.1
* Fix #1974 - Assorted warnings about XML attributes
* Fix #1981 - Fix integration with ElvUI's timer text
* Retail: Fix #1977 - Texts.lua:696: bad argument #1 to 'SetEndDelay' (must be a finite number)

]==]
