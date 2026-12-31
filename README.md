<p align="center">
  <img src="media/logo.svg" alt="Pardona's Buff Reminder logo" width="200">
</p>

# Pardona's Buff Reminder

A lightweight World of Warcraft addon that reminds you when your class buffs, weapon imbues or poisons, or (optionally) other buffs such as food or flasks are missing. Further features, each with its own switch, add wanted elixirs and scrolls, supply warnings (reagents, ammunition, soul shards, pet food and any item you choose) with one-click restocking at vendors, warnings for buffs that are about to expire, reminders for mage and warlock conjured items, one-click weapon stones, oils and poisons, a right-click menu to pick a buff variant, a tracking reminder (several minimap trackings at once, e.g. herbs, minerals, treasure), group buff checks including Paladin blessings, pet reminders for hunters (missing, dead, hungry – with one-click feeding) and warlocks (missing demon), your own buffs to watch, a low spell rank warning and muting all reminders for a while. Experimental opt-in features (beta) add quiet in rested areas and showing why a reminder spell cannot be cast right now. Missing buffs show up as a pulsing, movable list on screen (growing downwards or upwards) together with a chat message and an optional sound; a keybinding rebuffs the most urgent reminder.

Available on CurseForge and Wago.

**Handbook:** https://pardonas-addons.de/buff-reminder/ (English) · https://pardonas-addons.de/de/buff-reminder/ (Deutsch)  
**Changelog:** [CHANGELOG.md](CHANGELOG.md) · https://pardonas-addons.de/buff-reminder/changelog

**CurseForge:** https://www.curseforge.com/wow/addons/pardonas-buff-reminder

## Compatibility

Built for **WoW Forever** (Interface `16001`).

## Installation

- **CurseForge app:** search for "Pardona's Buff Reminder" and install it.
- **Wago app:** search for "Pardona's Buff Reminder" and install it.
- **Manual:** download the latest release and extract it so that the files end up in
  `World of Warcraft\_forever_\Interface\AddOns\PardonasBuffReminder\`
  (the folder must contain `PardonasBuffReminder.toc` and `PardonasBuffReminder.lua`).

## Features

- **Class buffs** – per-class reminders, only for spells you have actually learned. Spells you have not learned yet are greyed out in the settings with the level they become available.
  - Priest: Power Word: Fortitude, Inner Fire, Divine Spirit, Shadow Protection, Vampiric Embrace, Shadowform
  - Mage: Arcane Intellect, armor (Frost/Ice/Mage)
  - Warlock: Demon Skin / Demon Armor (Fel Armor if the game has it)
  - Druid: Mark of the Wild, Thorns
  - Paladin: any aura, any seal, any blessing, Righteous Fury. Any active seal counts, including new WoW Forever seals such as Seal of Fury; learned seals the addon does not list itself also appear in the right-click menu (name and icon from the game).
  - Shaman: Lightning Shield (Water / Earth Shield if the game has them)
  - Hunter: any aspect, Trueshot Aura
  - Warrior: Battle Shout (Commanding Shout if the game has it)
  - Death Knight: Horn of Winter (if the game has the class)
  - Situational buffs (e.g. Thorns, Shadowform, Righteous Fury, shouts) are off by default, and so is the Paladin seal (seals only last 30 seconds).
  - Reminders that accept several variants are labeled with a base word and their variants, e.g. "Armor (Frost/Ice/Mage)". Variant labels in the game only list variants the game client knows; variants that do not exist in WoW Forever are left out.
  - The addon also knows a few spells from later expansions (e.g. Molten Armor, Fel Armor, Water Shield, Earth Shield, Aspect of the Viper, Seal of Blood/Vengeance/Corruption, Commanding Shout, Horn of Winter). They are only checked, labeled and offered if the game client has them.
- **Weapon imbues and poisons** – Shaman main-hand/off-hand weapon imbues and Rogue main-hand/off-hand poisons. Off-hand checks only apply when an actual weapon is equipped there.
- **Other buffs (optional, off by default)** – Well Fed (including WoW Forever's "Well Fed XP Boost"), Flask, and Well-Rested (sleeping bag). Minimap tracking (Find Herbs, Find Minerals, Find Treasure and more) is a separate feature, see [Tracking reminder](#optional-and-experimental-features).
- **Use food and flasks by click** – for the Well Fed and Flask reminders:
  - **Left-click** uses the best matching item from your bags. The hint line shows which one ("Left-click: Smoked Desert Dumplings · Right-click: choose"), or "Not in bags · Right-click: mute" if you have none.
  - **Right-click** opens the reminder menu (see [Right-click menu](#right-click-menu)) with all matching items in your bags.
  - **Favorites** – click the star next to an item in the menu to mark it as a favorite (saved per character). Left-click on the reminder always uses a favorite if one is in your bags; with several favorites the normal order below decides. Favorites are listed at the top of the menu. Click the star again to remove the favorite.
  - **Food** comes from a fixed list of WoW Forever cooking food that gives an XP buff (based on the beta, so it may still change). Any other food in your bags whose tooltip mentions Well Fed is recognized as well (e.g. Tasty Lion Steak), with XP food first; its category comes from the stats in its tooltip and its score uses item level × 5 instead of the cooking skill level. Only food you are high enough level for is offered. Best choice first (after favorites): 1) food whose tooltip mentions an experience bonus (only while you can still gain experience – not at max level or with experience gain turned off), 2) score = category weight for your class × cooking skill level, 3) larger stack. Each class has its own category order (e.g. Warrior: Strength, Melee AP, Agility, Crit, Stamina; Priest: Spirit, Intellect, Spell Damage, Healing); categories not listed for your class count less, movement and profession food the least.
  - **Flasks** are any flask in your bags (detected by item type, with a fallback list of the Classic flasks). After favorites, the flask you used last (remembered per character) comes first, then higher item level. The addon also learns each flask's effect so that new flasks count as an active Flask buff.
  - Uses the "Left-click casts buff" option: when it is off, left-click does nothing and right-click only mutes.
- **Eating countdown** – while you are eating (started from the reminder or directly from your bags; detected by the food's eating aura by spell ID or name, or by the generic "Food" aura) and are not yet Well Fed, the Well Fed reminder shows "Eating … 7 s", counting down the 10 seconds until the buff appears, then "Almost well fed …", with the hint "Stay seated". Plain drinking (water, juice, nectar …) never starts the countdown; food that you eat and drink at the same time still does. This does not trigger a chat message or sound. If you stand up before getting Well Fed, the normal reminder comes back (again without a new chat message or sound).
- **Instance mode** – other buffs can be limited to dungeons and raids ("Other buffs only in instances", on by default).
- **Right-click to mute** – right-click a reminder and pick 5, 15 or 60 minutes or the rest of the session in the menu. Mutes can be cleared from the settings or with `/br unmute`.
- **Mute all reminders** – mute every reminder at once for 5, 15 or 60 minutes or the session from the right-click menu, the Pardona minimap menu or with `/br mute`. See [Optional and experimental features](#optional-and-experimental-features).
- **Quiet in rested areas (beta)** – no reminders in inns and cities; supplies can still be shown, spell rank warnings still show. Off by default, also in beta builds. See [Optional and experimental features](#optional-and-experimental-features).
- **Not castable right now (beta)** – reminder lines whose spell cannot be cast right now show why: icon in the color of the missing resource, grey icon for a missing reagent, cooldown countdown. See [Optional and experimental features](#optional-and-experimental-features).
- **Left-click to cast** – left-click a reminder to cast the missing buff on yourself (highest rank you have learned; single-target version, never the group version such as Prayer of Fortitude or Gift of the Wild).
  - Directly castable: Priest (Fortitude, Inner Fire, Divine Spirit, Shadow Protection, Vampiric Embrace, Shadowform), Mage (Arcane Intellect), Druid (Mark of the Wild, Thorns), Hunter (Trueshot Aura), Death Knight (Horn of Winter).
  - **"Any" reminders** (Paladin aura/seal/blessing, Hunter aspect, Mage and Warlock armor, Shaman shield and weapon imbues, Warrior shout): the addon remembers per character which variant you used last – either from a spell you cast or from a matching aura you applied yourself – and left-click casts that variant (Greater Blessings are remembered as the matching single-target blessing). Until a variant has been remembered, left-click does nothing.
  - Not castable: Rogue poisons and Well-Rested. Well Fed and Flask use an item instead (see above).
  - Can be turned off in the settings ("Left-click casts buff", on by default).
- **Hint line** – in the Pardona and Classic styles, every reminder shows a small second line telling you what a click does: "Left-click: cast · Right-click: mute" when click-to-cast is available, "Left-click: <item> · Right-click: choose" for food and flasks, otherwise "Right-click: mute". With the variant menu on, reminders with variants show "Left-click: cast · Right-click: choose" (or "Right-click: choose variant / mute" until a variant has been remembered).
  In the Compact style these hints are shown in the tooltip only.
- **Combat behaviour** – reminders are secure buttons, so the list (including click targets of group buff lines) cannot change during combat: reminders already shown can still be clicked (cast or mute), but new, removed or muted reminders and option changes are applied when combat ends. Test, Move/Lock and `/br reset` are refused in combat with a short chat message.
- **Sound** – chosen from a dropdown in the settings (Display tab); a sound plays once as a preview when you pick it. The sound only plays when a buff newly goes missing, not repeatedly, on the "Master" channel.
  - Built-in: Ping, Bell, Alarm, Ready check, Quest complete, Map ping, Coins, Group invite, Alarm clock, Boss emote, and Off. Each Blizzard sound is only listed if the game client knows its sound kit (`SOUNDKIT` constant, checked when the list opens); Ping, Bell and Alarm always work (fixed fallback IDs).
  - **LibSharedMedia** – if another addon loads LibSharedMedia-3.0, its sounds are listed below a "LibSharedMedia" separator and saved by name. If such a sound is no longer available later (e.g. the providing addon is disabled), Bell plays instead, without an error.
- **Chat warnings** – when a reminder newly appears, a short warning is also printed to the chat window (e.g. "Arcane Intellect is missing – rebuff!"). Untick "Show warnings in chat" on the Display tab (saved in the profile, on by default) to get reminders only on screen and by sound. This turns off every automatic warning line: missing buffs, group buffs, reagents, supplies and conjured items, pet and tracking alerts, the low ammunition fallback, supplies coming back in town and the low spell rank line. Replies to something you did still appear: the restock "Bought …" line, mute and unmute confirmations, `/br` command output, `/br debug`, the version line of beta builds and error messages. Sounds and the lines on screen are not affected.
- **Size and opacity** – "Size" (50–200 %, default 100 %) and "Opacity" (30–100 %, default 100 %) sliders on the Display tab. They apply to the whole reminder list in every style (including Compact "Icons only"), in test and move mode; the list keeps its anchor point when resized. The pulsing stays visible relative to the chosen opacity. Right-click menus keep their normal size. Changes made in combat are applied when combat ends.
- **Movable display** – click "Move" in the settings (Display tab), "Move display" in the right-click menu of any reminder, or type `/br move`; drag the reminder to the desired position and click "Lock" or type `/br lock`. While moving, left-click does not cast. Not possible in combat.
- **Growth direction** – "New warnings appear: below / above" in the settings (default: below). With "above", the first reminder sits at the saved position and further reminders stack upwards, in every style; Move mode and `/br test` behave the same. Switching does not move the first reminder. With Compact "Icons only", icons are placed left to right, 8 per row; further rows are added below or above. The right-click menu always stays on screen and opens upwards if there is not enough room below the mouse pointer. In combat the new order is applied when combat ends.
- **Styles** – choose the look of the reminders and the right-click menu in the settings ("Style"). Switching applies immediately (in combat: when combat ends).
  - **Pardona** (default) – dark purple gradient, gold border with rounded corners, colored status stripe on the left (red = missing, orange = low supplies, green = eating), icon with gold frame, golden title, grey-purple hint line. Its colors, border and fonts come from the shared library LibPardona-1.0 (shared with all Pardona addons); if the library does not provide them, the addon uses its own built-in values.
  - **Classic** – stone/brown background, square gold frame, title in WoW yellow, beige hint line.
  - **Compact** – slim dark bars with a status stripe on the left and "missing" on the right; hints only in the tooltip. The extra option **Icons only** (only available with Compact) shows just the icons side by side; name and hints are in the tooltip.
- **Pet reminder** – hunters: pet missing, pet dead and "Feed pet" with one-click feeding from your bags (favorites and a food menu); warlocks: demon missing with a choice of demon. See [Optional and experimental features](#optional-and-experimental-features).
- **Supplies** – warns when you run low on reagents, ammunition, soul shards, pet food or any item you add yourself, and refills them at vendors with one click. See [Optional and experimental features](#optional-and-experimental-features).
- **Profiles (beta)** – named settings profiles, e.g. one for your main and one for your alts: switch, create, copy, delete and reset them on the Profiles tab, or switch with `/br profile <name>` (handy for macros).
  - All characters use the profile "Default" until you choose another one; your settings from earlier versions are taken over into it once.
  - **In a profile:** the display (position, style, size, opacity, growth direction), sound, chat warnings, group and other general settings, and the on/off switches of the [optional and experimental features](#optional-and-experimental-features).
  - **Stays with each character:** class buffs, supplies, favorites, your buffs and items, wanted elixirs, scrolls and trackings, accepted ranks and muting. The minimap button and the last opened settings tab are account-wide.
  - Profiles cannot be changed during combat: switching, copying and resetting are carried out when combat ends.
  - Needs LibPardona 1.3.0, which is bundled. Other Pardona addons with an older library do not matter, the newest copy is used.
- **Keybinding** – one key that rebuffs the most urgent reminder, see [Keybinding](#keybinding).
- **Pardona's Addons entry point** – see [below](#pardonas-addons).
- **Smart suppression** – no reminders while dead, on a flight path or in a vehicle.
- **Languages** – English and German, picked automatically from the game client language; more languages through CurseForge, see [Localization](#localization).

## Settings

The settings page (Options → AddOns → Pardona's Addons → Buff Reminder, or `/br`) is split into up to eight tabs (Display, Class Buffs, Pet, Other Buffs, Ranks, Supplies, Group, Profiles; Pet only for hunters and warlocks, Group only for classes with group buffs) that sit on a dark inset panel in one row; with long translations the tab labels are shortened instead of wrapping. Each tab scrolls on its own. `/br` opens the tab you used last (an unknown saved tab falls back to Display). The tabs are split by purpose: **Other Buffs** holds everything that should be *kept active* as a buff, **Supplies** holds everything you should *carry enough of*. Choices with several values (style, growth direction, sound, group check, demon) are dropdowns with the label on the left; they use the modern Blizzard dropdown when the client has it, otherwise the classic dropdown, otherwise a button that cycles through the values.

- **Display** – buttons Move/Lock, Test and Unmute all; Addon enabled; Left-click casts buff; dropdowns for Style (with the Icons only checkbox next to it), "New warnings appear" (below/above) and Sound; Show warnings in chat with a short note; Size and Opacity sliders; the keybinding (current key and where to set it); Expiry warning with its threshold and relative opacity sliders; Mute all reminders with a short explanation; Quiet in rested areas (inns, cities) (beta) with a short explanation and, indented below, Still show supplies (greyed out while Quiet in rested areas is off); Show when a spell cannot be cast right now (beta) with a short explanation; the section "Battlegrounds & arenas" ("Off by default.") with Tracking reminders and Food, elixir and scroll reminders, each with a short note (see [Battlegrounds and arenas](#battlegrounds-and-arenas)).
- **Class Buffs** – your class's buffs with on/off checkboxes (spells not learned yet are greyed out with the level or talent they need); Variant menu on right-click.
- **Pet** (hunters and warlocks only) – Pet reminder; below it the reminders of your class with on/off checkboxes (on by default): hunters get Pet missing, Pet dead and Feed pet with "Only when unhappy" and "Warn when no pet food"; warlocks get Demon missing with the "Demon to summon" dropdown.
- **Other Buffs** (keep active), in this order:
  1. Well Fed, Flask, Well-Rested and the main-hand/off-hand weapon enhancements.
  2. "Other buffs only in instances", with a line below: it also applies to stones, oils, poisons, elixirs and scrolls, but not to the tracking reminder.
  3. Stones, oils, poisons by click.
  4. Elixirs with the list of known elixirs (tick the ones you want).
  5. Scrolls with the six scroll types in two columns of three (checkbox, icon, name, count; long names are shortened, the full name is in the tooltip).
  6. Tracking reminder with one checkbox per tracking (Abilities and Minimap).
  7. Your buffs with a short note; below it the list of your own buffs (checkbox, icon, name, source, the options Missing and Expiry, x to remove; "No buffs yet." while empty), the "Add item" field, the "Item, spell ID or name" field with its Add button, a hint, a tip line about typing item names and `/br buff add`, and a line for error messages (see [Custom buffs](#optional-and-experimental-features)).
- **Ranks** (all classes) – Low spell rank warning with a short explanation; below it the list of accepted ranks (icon, name, "Rank N" or "all ranks", x to remove; "No accepted ranks yet." while empty).
- **Supplies** (carry enough): Class consumables with the food/water threshold; Supplies warning with Restock at vendors below it and a short note on "remind me in the next town", one list of your reagents (with the talent Reagent Economy learned: a grey note above them), ammunition, soul shards and pet food (each with "Min.", "Critical" and – except pet food – "Refill to" fields), "Your items" with the "Add item" field (item, item ID or name), a tip line about `/br item add` and a line for error messages, and a note that only your bags are counted.
- **Group** (only for classes with group buffs: Priest, Mage, Druid, Paladin) – Group buffs, Check group buffs, "Check in" dropdown with the note "Battlegrounds and arenas count only with Always.", "Group version from" dropdown; for Paladins also Paladin blessings in group buffs with the Pally Power note.
- **Profiles** (beta, all classes) – Current profile (dropdown with all profiles and suggestions for new ones), New profile with a Create button, Copy from (replaces the settings of the current profile), Delete a profile and Reset profile (both ask first), a line for messages, and a grey note on what a profile holds and what stays with each character.

The experimental switches (Quiet in rested areas, Show when a spell cannot be cast right now) carry an orange "(beta)" tag (muted while a parent switch is off). Lists below a switch (elixirs, scrolls, trackings, your buffs, supplies, pet reminders, accepted ranks) are collapsed while the switch is off and the rest of the tab moves up; simple detail settings (expiry sliders, food/water threshold, group settings) stay visible but greyed out. A footer in the tab with such switches (Display) explains: "(beta) = experimental: on in beta builds, off by default in releases".

### Battlegrounds and arenas

In battlegrounds and arenas many reminders are pointless, so two kinds are off there by default. The section "Battlegrounds & arenas" on the **Display** tab (normal options, saved in the profile) turns them back on:

- **Tracking reminders** – herbs, minerals, fish and treasure: there is nothing to gather there. While off, no tracking line, no chat warning and no sound in a battleground or arena; the "Use top warning" key ignores them.
- **Food, elixir and scroll reminders** – Well Fed, the elixirs you want and scrolls are lost on every death there. While off, neither missing nor expiry lines for them in a battleground or arena. If you eat anyway, the eating countdown still shows.
- Not affected: flasks and weapon buffs (stones, oils, poisons, shaman imbues – they survive death), class buffs, group buffs, pet reminders, supplies, the low spell rank warning and your own buffs.
- When you leave the battleground or arena, reminders that are still missing appear as new reminders (chat warning and sound), like after any zone change.

## Right-click menu

Right-clicking a reminder opens one window in the selected style:

- **Header** – the reminder's icon and title with a short line below (e.g. "Use an item or mute", the players missing a group buff, or the supply count).
- **Food in your bags / Flasks** (Well Fed and Flask reminders only, with "Left-click casts buff" on) – one line per matching item: item icon, name, an **XP** badge if the food gives an experience bonus (not shown at max level or with experience gain turned off), the food's category (e.g. Spirit), and the count on the right. The line that left-click on the reminder would use is marked "best choice". Click a line to use the item; hovering shows the highlight and the item tooltip. The star on the right of each line marks or unmarks the item as a favorite – it never uses the item. If nothing matching is in your bags, the section says so.
- **Cast a variant** (variant menu only: Paladin aura and seal, Hunter aspect, Mage and Warlock armor, Shaman shield and weapon imbues) – one line per learned variant with icon and name; a click casts its highest learned rank and makes it the "last used" variant for left-click. The current one is marked "last used". See [Optional and experimental features](#optional-and-experimental-features).
- **Pet food in your bags** ("Feed pet" reminder, with "Left-click casts buff" on) – every item your pet can eat, with icon, name and count; the line left-click would use is marked "best choice". Click a line to feed exactly that item. The stars mark pet food favorites, which are kept separately from your food and flask favorites.
- **Pet spells** (Pet missing: Call Pet / Revive Pet; Demon missing: every demon you can summon) – one line per learned spell; a click casts it. For warlocks the picked demon becomes your choice for left-click (marked "last used").
- **Mute** – four buttons side by side: 5 min, 15 min, 60 min, Session.
- **Mute all reminders** – below the mute buttons, after a separator, a subtle grey line "+ Mute all reminders". A click unfolds four buttons right below it (5 min, 15 min, 60 min, Session; the marker changes to "-"); they mute all reminders, not only this one. The section is folded again the next time the menu opens. Only shown while "Mute all reminders" is on.
- **Move display** – a full-width button below the mute buttons: closes the menu and turns on move mode (same as "Move" in the settings or `/br move`). Not shown in combat.
- **Close (Esc)** – the footer closes the window; Esc closes it as well, and it closes on its own when the mouse has left it for 2 seconds.
- **In combat** only the header and the mute buttons are shown (no "Move display" either) (the item and variant lines are secure buttons and cannot be created or changed in combat). An open window with items or variants closes when combat starts.

## Keybinding

Under **Options > Keybindings > Pardona's Addons > Buff Reminder > Use top warning** you can bind a key. All Pardona addons share the "Pardona's Addons" section. Pressing the key does the same as a left-click on the topmost **missing** reminder on screen: cast the buff, eat, drink a flask, read a scroll, imbue the weapon, turn on tracking, call, revive or feed your pet, summon your demon, or the group action of a group buff line. If nothing is missing, it refreshes the topmost buff that is about to expire (expiry warning). The "eating" line and reminders without a click action (e.g. supply warnings, "No pet food") are skipped; with "Show when a spell cannot be cast right now" (beta) on, so are lines whose spell cannot be cast right now (missing reagent, not enough mana/rage/energy, cooldown) and, with Your buffs, custom buff lines whose item is not in your bags (custom buffs on cooldown show no line at all) – out of combat the key moves on to the next castable line, in combat it keeps the line it had when combat started. "Topmost" follows the screen: with "New warnings appear: above" the list grows upwards, so the most recently added reminder is checked first; with Compact "Icons only" the top row is checked left to right. If there is nothing to do, the key does nothing (also in move mode).

- A reminder you just used (by key or by click) is skipped for 1.5 seconds, so an item is not used twice while bags and buffs update; the key moves on to the next reminder right away.
- In combat the key keeps the action it had when combat started. Items – food, flasks, elixirs, scrolls, weapon items and pet food – work only once per combat, spells can be used repeatedly. When combat ends, the key follows the list again.
- The settings (Display tab) show the current key (or "not bound") and where to set it.
- Macro alternative: `/click PardonasBuffReminderKeyButton`. If your client casts on key down ("Cast action keybinds on key down" on) and this macro does nothing, use `/click PardonasBuffReminderKeyButton LeftButton 1` instead.

## Pardona's Addons

All Pardona addons (Pardona's Buff Reminder, Pardona's ToolTips, …) share one entry point, provided by the embedded library [LibPardona-1.0](https://github.com/Pardonas-addons/lib-pardona). With several Pardona addons installed you still get only one minimap button and one settings category.

- **Settings** – Options → AddOns → **Pardona's Addons** → **Buff Reminder**. The overview page "Pardona's Addons" lists every installed Pardona addon with its version, a short status and an *Open* button, plus a *Show minimap button* checkbox. `/br` opens the Buff Reminder page directly. If the client has no Settings API, `/br` opens the standalone settings window instead.
- **Addon compartment** – the entry "Pardona's Addons" in the addon compartment (next to the minimap, if the client has one) works like the minimap button.
- **Shared minimap button** – one "Pardona" button for all Pardona addons. With only Buff Reminder installed, left-click opens its settings; with several Pardona addons, left-click opens a small menu. Right-click opens the overview, drag moves the button along the minimap edge. The tooltip shows each addon's short status, for Buff Reminder e.g. "2 buffs missing" or "All active" (nothing in combat or while the state is still unknown). `/br minimap` or the overview checkbox shows or hides the button for all Pardona addons. The position and visibility of the old Buff Reminder minimap button are taken over once.
- **Menu entries** – with LibPardona MINOR 6 or newer, Buff Reminder adds up to four entries to the Pardona menu (below its row; with only Buff Reminder installed, left-click on the Pardona button opens this menu): "Move display" / "Lock display" (depending on move mode), "Test" (both greyed out in combat, tooltip "Not in combat"), "Unmute all" (greyed out while nothing is muted; while all reminders are muted it reads "Unmute all (<n> min left)" – minutes rounded up – or "Unmute all (session)" and also ends that) and, with "Mute all reminders" on and nothing muted that way, "Mute all (session)". They do the same as `/br move`, `/br lock`, `/br test`, `/br unmute` and `/br mute session`. While all reminders are muted, the tooltip and overview show the status "Muted". Older library copies ignore the entries.
- **Titan Panel and other LibDataBroker displays** – if another addon already loads LibDataBroker-1.1 (e.g. Titan Panel, ChocolateBar), a "Pardona" launcher appears there. It behaves like the minimap button and shows the statuses as text; you can hide the minimap button if you prefer the panel.

## Optional and experimental features

Each of these features has its own switch in the tab it belongs to (see [Settings](#settings)).

- **On by default**, can be switched off: Expiry warning and Mute all reminders on the Display tab, Variant menu on the Class Buffs tab, Stones/oils/poisons, Elixirs, Scrolls, Tracking reminder and Your buffs on the Other Buffs tab, Class consumables, Supplies warning and Restock at vendors on the Supplies tab, Pet reminder on the Pet tab, Low spell rank warning on the Ranks tab, Group buffs and Paladin blessings on the Group tab.
- **Experimental (beta)**, not fully tested yet: Quiet in rested areas and Show when a spell cannot be cast right now on the Display tab. They are marked "(beta)", **off by default in release versions** and can be turned on in the settings; in beta, alpha and development builds they are on by default – except Quiet in rested areas, which is off by default in every build.

Once you tick or untick a checkbox, your choice is kept (in the current profile) regardless of the build; `/br reset` returns to the default.

While a feature is off, it does nothing at all: no group lines, no group scans, no pet lines, no supply lines and no supply count checks; your own reminders work as usual. The detail settings below each checkbox are greyed out while it is off. Changes take effect immediately (in combat: when combat ends).

- **Expiry warning** – warns shortly before one of your active buffs runs out, so you can refresh it in time. Covers your enabled class buffs, Well Fed, flasks, wanted elixirs and scrolls and temporary weapon imbues/poisons (main and off hand); not Well-Rested, group buff lines, pet reminders or supplies.
  - A buff counts as expiring when its remaining time is at or below the threshold (default 10 % of its full duration). If the client does not reveal a buff's duration (secret values), has no duration or reports a duration of 0, that buff gets no expiry warning. Weapon imbues only report their remaining time, so the full duration is the highest remaining time seen since the imbue appeared (reset when it disappears or is reapplied).
  - Poisons also run out of charges. For weapon enhancements with charges, the full number is the highest charge count seen since it was applied, and the warning appears when the remaining time **or** the remaining charges reach the threshold – whichever runs low first decides the text, e.g. "Main-hand poison expires · 12 charges". The charge count updates live, also in combat. Stones, oils and shaman imbues have no charges and only use the time.
  - Expiring buffs appear as their own line in the reminder list, after the missing buffs: same style, but semi-transparent (default 50 %), with an amber status stripe and a live countdown, e.g. "Arcane Intellect expires · 2:31". No sound, no chat message, no pulsing. When the buff runs out, the expiry warning turns into a missing reminder right away (with the usual chat message and sound).
  - Left-click works like on the missing-buff line (cast the buff, eat, drink a flask, imbue the weapon); right-click opens the same menu and mutes the same reminder. If you eat while the Well Fed expiry warning is shown, the line turns into the eating countdown. In combat the line is only updated, never changed; a line that would appear in combat shows up when combat ends. "Other buffs only in instances" also applies to food and flasks here.
  - Detail settings below the "Expiry warning" checkbox: "Threshold" slider (5–50 %, default 10 %) and "Opacity (relative)" slider (20–100 %, default 50 %). The opacity is relative to the list opacity: an expiring line shows at list opacity × this value (e.g. 80 % × 50 % = 40 %).
- **Class consumables** – reminds mages and warlocks to conjure their consumables. Each one is its own entry in the class list of the settings (own checkbox, on by default) and only appears there once you have learned the matching spell.
  - Mage: **conjured water** and **conjured food** – warns when the total of all ranks in your bags drops below the threshold, e.g. "Conjured Crystal Water: 5" (at 0: "… missing"). **Mana gem** – warns when any mana gem you have learned to conjure is missing; the line shows the highest missing one, and left-click conjures it.
  - Warlock: **Healthstone** – warns when you carry no healthstone of any rank (including the improved talent versions). **Soulstone** – warns when you carry no soulstone.
  - Item names come from the game client in your language; the line shows the item of the highest rank you know. Only your bags are counted (not the bank).
  - Left-click casts the highest rank you have learned; right-click opens the normal menu to mute the reminder (no item list). These reminders apply everywhere ("Other buffs only in instances" does not affect them) and get no expiry warning.
  - Detail setting below the "Class consumables" checkbox (mages only): "Food/water below" slider (0–60, default 20; 0 turns the food/water warning off).
  - Detail setting below the mana gem entry in the class list: "Remind for every mana gem" (on by default). Untick it to be reminded only when you carry no mana gem of any rank.
- **Weapon enhancements: stones, oils, poisons** – apply sharpening stones, weightstones, wizard oils, mana oils or rogue poisons with one click.
  - Two new entries under other buffs, "Main hand: weapon enhancement" and "Off hand: weapon enhancement" (own checkboxes, on by default). Not available for shamans, who use their own imbues. For rogues they only apply while the matching poison entry (main/off-hand poison) is turned off.
  - A line appears only if a weapon is equipped in that slot, it has no temporary enhancement and you carry at least one matching item. "Other buffs only in instances" applies like for food and flasks.
  - Matching items: sharpening stones only for edged weapons (axes, polearms, swords, daggers), weightstones only for blunt weapons (maces, staves); Elemental and Consecrated Sharpening Stone work on both. Wizard and mana oils fit every weapon. Fist weapons and unknown weapon types only get oils. Items above your level are skipped.
  - Left-click applies the best item to the slot: favorites first (the same favorites as for food and flasks, per character), then by class: Warrior, Rogue, Hunter, Death Knight: stones before oils; Mage, Warlock: wizard oil, mana oil, stones; Priest, Druid, Paladin: mana oil, wizard oil, stones. Within a group the highest rank comes first; the undead-only Consecrated Sharpening Stone and Blessed Wizard Oil come last. Right-click opens the item menu (icon, name, count, favorite star, "best choice").
  - Rogue poisons: with this feature on, the existing main-hand/off-hand poison reminders work the same way – left-click applies the best poison (or a favorite) from your bags, right-click opens the poison menu. Order: Instant, Deadly, Wound, Crippling, Mind-numbing, highest rank first. Anesthetic Poison is not included.
  - Items are applied with a click macro (`/use item:<id>` followed by `/use 16` or `/use 17`); this is only set up out of combat. Item names and icons come from the game client. The expiry warning covers these enhancements too.
- **Variant menu on right-click** – for reminders with several equivalent variants, right-click lists every variant you have learned, so you can cast a different one without opening the spellbook.
  - Covers: Paladin aura and seal, Hunter aspect, Mage armor, Warlock armor, Shaman shield and main-hand/off-hand weapon imbue. Not for Paladin blessings (and not for Warrior shouts).
  - One line per learned variant with icon and name; a click casts its highest learned rank. The variant left-click currently uses is marked "last used". No favorites/stars.
  - A variant picked in the menu becomes the "last used" variant, so left-click on the reminder casts it from then on. Left-click is unchanged otherwise.
  - The mute buttons stay in the same menu. Needs "Left-click casts buff". Variant lines are secure buttons: they are only shown out of combat (in combat the menu shows the mute buttons only, as for items).
  - With the feature off, right-click works exactly as before.
- **Tracking reminder** – warns when trackings you want on the minimap are off. Several trackings can be wanted at the same time: Find Minerals, Find Herbs, Find Fish, Find Treasure (dwarves) and every other entry of the client's minimap tracking list.
  - Choose them per character with the checkboxes below the "Tracking reminder" switch (collapsed while the switch is off), two columns with icon and name from the game client. **Abilities**: Find Minerals, Find Herbs, Find Fish and Find Treasure (only those you have learned) and every other tracking ability in the list (e.g. hunter trackings, Sense Undead, Sense Demons). **Minimap**: all other entries of the list (e.g. Flight Master, Innkeeper). The list is rebuilt when you open the tab and whenever your spells, skills or the tracking list change.
  - Default (until you tick or untick a box): every learned one of Find Minerals, Find Herbs and Find Treasure on; Find Fish and everything else off. A tracking you chose in the old "Track" dropdown is taken over once ("none" = nothing ticked).
  - One shared line lists every wanted, learned tracking that is not active, e.g. "Tracking off: Find Herbs, Find Treasure" (Compact: names plus "off"), with the icon of the first one. Names and icons come from the game client. Detection: the minimap tracking list, matched by spell ID, then by the client's spell name or icon.
  - Left-click turns on all missing wanted trackings one after the other (out of combat only; in combat you get "Not possible in combat."). Right-click opens the usual menu to mute it. The "Use top warning" key works the same way.
  - If turning one tracking on switches another wanted one off, the client allows only one at a time: you get "Only one tracking can be active at a time" once, and for the rest of the session the line only appears when none of your wanted trackings is active; a click then turns on the first one.
  - Applies everywhere ("Other buffs only in instances" does not affect it), but not while dead, on a flight path or in a vehicle. No expiry warning.
- **Elixirs** – reminds you of the elixirs you want on this character.
  - **Stacking rules:** it is not confirmed whether WoW Forever uses the original rules (elixirs for different stats stack, flasks and elixirs work together) or the later rule (one battle and one guardian elixir, no elixirs with a flask). The addon therefore has no fixed battle/guardian slots. You pick the elixirs you want per character, and elixir reminders are independent of the flask reminder.
  - Every elixir that has been in your bags is remembered per character and listed below the "Elixirs" checkbox on the Other Buffs tab: checkbox, icon, name (from the game client) and the count in your bags. Ticked = wanted. Until an elixir has been in your bags, the list says "Elixirs you carry appear here.".
  - Elixirs are recognized by item type (consumable, subtype elixir); flasks stay with the Flask reminder. The buff is the elixir's item spell, matched by spell ID, then by name; the mapping is remembered account-wide.
  - Each wanted elixir gets its own line when its buff is missing **and** the elixir is in your bags, e.g. "Elixir of the Mongoose missing". Left-click uses it; right-click opens the usual menu (mute, move display) – there is no item list, since one line is one elixir.
  - "Other buffs only in instances", the expiry warning, sound, chat message, mute and the "Use top warning" key work as for food and flasks.
- **Scrolls** – reminds you to read a scroll you carry: Agility, Strength, Intellect, Spirit, Stamina and Protection.
  - Scrolls are recognized by item ID (ranks I–IV); other scrolls by item type (consumable, subtype scroll) when their item spell belongs to one of the six types.
  - **Usable ranks only:** a scroll counts only if its required level (from the game's item data, loaded on demand) is at or below your level. Left-click, "best choice" and the reminder use the best usable scroll: favorites first, then the highest usable rank. If only scrolls above your level are in your bags, there is no reminder. Your level is re-checked on level-up.
  - One line per type when a usable scroll of that type is in your bags and its buff (any rank) is missing. The line is labeled with the scroll left-click would use, e.g. "Scroll of Intellect missing" when you only carry rank I.
  - **Class buffs with values:** Intellect, Spirit and Stamina are skipped only while a class buff gives **at least as much** of the stat as the scroll left-click would use: Arcane Intellect / Arcane Brilliance, Divine Spirit / Prayer of Spirit, Power Word: Fortitude / Prayer of Fortitude (any caster). Example: Power Word: Fortitude rank 1 (+3 Stamina) is active and Scroll of Stamina IV (+16) is in your bags → the Stamina scroll reminder appears; with Fortitude rank 4 (+32) it does not. The class buff's value comes from the aura data when the client reveals it, otherwise from the original values (Fortitude 3/8/20/32/43/54, Prayer of Fortitude 43/54, Arcane Intellect 2/7/15/22/31, Arcane Brilliance 31, Divine Spirit 17/23/33/40, Prayer of Spirit 40); scroll values: Stamina and Intellect 4/8/12/16, Spirit 3/7/11/15. If a value cannot be determined, the reminder stays off (better none than a wrong one).
  - Left-click reads the best usable scroll; right-click opens the item menu with **all** scrolls of that type in your bags (favorites, "best choice", mute, move display). Scrolls above your level are greyed out, marked "Requires level N" and cannot be clicked.
  - Below the "Scrolls" checkbox (Other Buffs tab), one checkbox per type in two columns, labeled neutrally with the stat name from the game client (e.g. "Scroll: Intellect"), the rank I scroll's icon and the count of all ranks in your bags.
  - **Default per class** (saved per character once you tick or untick a type; `/br reset` returns to the class default):

    | Class | Scroll types on by default |
    |---|---|
    | Warrior, Rogue, Death Knight | Agility, Strength, Stamina, Protection |
    | Hunter | Agility, Intellect, Stamina, Protection |
    | Paladin, Shaman | Strength, Agility, Intellect, Stamina, Protection |
    | Druid | all six |
    | Priest, Mage, Warlock | Intellect, Spirit, Stamina, Protection |

    Types you had turned off in an earlier beta stay off.
  - "Other buffs only in instances" and the expiry warning apply as for food and flasks.
- **Pet reminder** – reminds hunters and warlocks of their pet. Switch "Pet reminder" on the **Pet** tab (only shown for hunters and warlocks); below it one checkbox per reminder of your class (on by default, saved per character). Pet lines look like other missing reminders (red, pulsing, chat message and sound), can be muted with right-click and apply everywhere ("Other buffs only in instances" does not affect them). No lines while dead, on a flight path or in a vehicle; in combat the list does not change.
  - **Hunter – Pet missing**: you have no pet out (only once you know Call Pet). Left-click casts Call Pet; right-click lists Call Pet and Revive Pet (each only if learned). While mounted no new line appears (an existing one stays).
  - **Hunter – Pet dead**: your pet is there but dead. Left-click casts Revive Pet.
  - **Hunter – Feed pet**: your pet is content or unhappy (with "Only when unhappy": unhappy only). No line while you don't know Feed Pet, the pet is missing or dead, it is still eating (Feed Pet effect), Feed Pet is on cooldown, you or your pet are in combat, or you are mounted, on a flight path, in a vehicle or dead. If the client does not reveal the mood (secret value), nothing changes.
    - **Food choice** like for your own food: every item in your bags that your current pet can eat (the game decides, by the pet's diet), locked items skipped. Order: pet food favorites (stars in the menu, saved per character and separate from your food favorites), then the highest item level, then the smaller stack. Items the game has not loaded yet are requested and never counted as "no food".
    - **Left-click** feeds the first choice (the hint line names it, e.g. "Left-click: Cured Ham Steak · Right-click: choose"). Right before the click (out of combat) the addon looks up the bag slot again, so sorting, moving or using up items never feeds from an old slot; if nothing fits any more, the click does nothing. Feeding needs a real click (or the "Use top warning" key).
    - **Right-click** opens the menu with all matching pet food and its count; a click feeds exactly that item.
    - **No pet food**: with "Warn when no pet food" (on by default) the line says "No pet food" and has no click action.
    - The tooltip shows the mood (Happy, Content, Unhappy) and the pet's diet. After feeding, the line disappears while the Feed Pet effect lasts.
  - **Warlock – Demon missing**: you have no demon out, or it is dead (any demon counts, also an enslaved one). Left-click summons the chosen demon: Imp, Voidwalker, Succubus, Felhunter or Felguard (only demons you know; names and icons from the game client). Choose it with right-click on the line or with the "Demon to summon" dropdown on the Pet tab; "Last summoned" (default) uses the demon you summoned last, otherwise the Imp. If the chosen demon needs a Soul Shard and you have none, left-click summons the Imp instead and the hint line says so.
  - The "Use top warning" key calls, revives or feeds your pet and summons your demon like a left-click. Feeding counts as using an item.
- **Supplies** – warns when you run low on things you should carry. Switch "Supplies warning" on the **Supplies** tab (it replaces the earlier "Low reagent warning"; your setting and thresholds are kept). Below it one list with two fields per entry – the minimum amount "Min." (0 = no warning) and the "Critical" amount (see below) – and the current count; only your bags are counted (not the bank). Supply lines are orange, e.g. "Holy Candle: 3 left", with a chat message and sound when they first appear. Right-click mutes them for a time as usual; the "Use top warning" key skips them. They apply everywhere.
  - **Remind me in the next town** – left-click a supply line outside a rested area (hint: "Left-click: remind me in the next town") to put that entry off until you reach a town. The line disappears (in combat: when combat ends) and stays away, also after /reload or logging out. All put-off entries come back as soon as you are in a rested area (inn or city), open a vendor or open your bank; entries that are still low are listed once in one chat line, e.g. "Supplies low: Jagged Arrow 120/200, Sacred Candle 3/10", without the single chat messages and without a sound. In a rested area or with a bank open the hint says "Restock at a vendor or your bank" and left-click does nothing; with a vendor open and "Restock at vendors" on, left-click opens the restock window (see below).
  - **Critical amount** – the second field per entry. Below it an entry shows up even while it is put off (no chat message or sound for put-off entries). Defaults: ammunition 50, soul shards 1, everything else 0 (off). It always stays below the minimum amount (otherwise it is lowered to minimum − 1). Saved per character.
  - **Ammunition in combat** – if the ammunition line is already shown when combat starts, its count updates live during combat. If your equipped ammunition drops below its critical amount in combat, a red message appears in the middle of the screen once, together with the warning sound; it comes again only after the amount has been above the critical amount in between. New lines still appear after combat. Other supplies behave in combat as before.
  - **Class reagents** – a reagent is only checked if you have learned at least one spell that uses it; for ranked spells the highest rank you know decides which reagent counts (e.g. Prayer of Fortitude rank 1 uses Holy Candle, rank 2 uses Sacred Candle; Rebirth uses a different seed per rank). Thresholds 0–50; defaults: Ankh and seeds 1, runes and Blinding Powder 5, everything else 10.
    - Priest: Holy Candle, Sacred Candle (Prayer of Fortitude / Spirit / Shadow Protection), Light Feather (Levitate)
    - Mage: Arcane Powder (Arcane Brilliance), Rune of Teleportation, Rune of Portals, Light Feather (Slow Fall)
    - Druid: Wild Berries, Wild Thornroot (Gift of the Wild), Maple / Stranglethorn / Ashwood / Hornbeam / Ironwood Seed (Rebirth)
    - Paladin: Symbol of Kings (Greater Blessings), Symbol of Divinity (Divine Intervention)
    - Shaman: Ankh (Reincarnation), Fish Oil (Water Walking), Shiny Fish Scale (Water Breathing)
    - Rogue: Flash Powder (Vanish), Blinding Powder (Blind)
    - **Reagent Economy** (WoW Forever talent): while you have it learned, reagent warnings, restocking reagents at vendors and the grey missing reagent icon are skipped automatically; the Supplies tab shows a short grey note above the reagents, which stay visible and keep their thresholds. Without the talent everything works as usual. Soul shards, ammunition and your own items are not affected.
  - **Ammunition** (hunters) – counts all stacks of the ammunition you have equipped. Minimum 200 by default (0–2000). With no ammunition equipped the line says "No ammo equipped".
  - **Soul shards** (warlocks) – minimum 5 by default (0–50).
  - **Pet food** (hunters, own checkbox, off by default) – the total of all items your current pet can eat; minimum 20 by default (0–200). Only checked while your pet is out.
  - **Your items** (per character, up to 20) – any item you want to carry, e.g. water or bandages. To add one, click into the "Add item" field and shift-click the item in your bags, bank or a chat link, or drag the item onto the field (you can also type an item ID and press Enter). Without open bags – the game's options window closes them – type the item's name and press Enter: it is looked up in your bags and equipped items like for Your buffs (exact name first, otherwise the unique start of a name; no use effect needed); "No item with that name in your bags" or a list of up to three matching items appears below the field otherwise. Or use the chat commands `/br item add <item link | item ID | name>` (shift-click the item into the chat line), `/br item list` and `/br item remove <number>`. New items start with a minimum of 10. Each line shows the icon, the name from the game client, the minimum (1–999), the count in your bags and a button to remove it.
  - **Refill to** – the third field per entry (not for pet food, which is a whole category of items): the amount the restock window refills to. Default: twice the minimum, ammunition 1000; never below the minimum, up to 9999. Saved per character. Only editable while "Restock at vendors" is on.
  - **Restock at vendors** – own switch below "Supplies warning" (only works while the supplies warning is on). When you open a vendor that sells an entry that is below its minimum – the ammunition you have equipped, or the exact reagent, soul shard or item of your list – a "Restock" window appears next to the vendor window, in your chosen style (Pardona, Classic or Compact). While a vendor is open, left-clicking a supply line opens it as well (hint: "Left-click: restock" instead of "remind me in the next town").
    - **Also restock above the minimum** – checkbox right below the switch (saved in the profile, off by default, greyed out while "Restock at vendors" is off): when on, every entry below its "Refill to" amount is offered at each vendor visit, not only entries below "Min.".
    - Each line: checkbox (on by default), icon, name, count / target (e.g. "120 / 1000"), the amount to buy and its price. The amount is "Refill to" minus your count, rounded up to the vendor's bundle size (e.g. arrows in stacks of 200; such lines show "(packs of N)" next to the amount) and limited by the vendor's stock. Items with special costs (tokens or other items), items you cannot buy and sold-out items are never offered.
    - Footer: total price of the ticked lines, your gold, the "Buy" button and "Close (Esc)". If you lack the gold, the button is greyed out with "Not enough gold". Free bag space is estimated (quivers and ammo pouches only for ammunition, soul bags only for soul shards); if it is not enough, the amounts are reduced to what fits and "Not enough bag space" is shown. Not in combat: the button is greyed out with "Not possible in combat."
    - "Buy" buys exactly the amounts shown, in steps up to the vendor's maximum stack, a fifth of a second apart. Afterwards the window updates and closes when nothing is left, and one chat line sums it up, e.g. "Bought: Jagged Arrow ×800 for 4g 20s". Nothing is ever bought automatically. If you close the window, it does not open again by itself until your next vendor visit.
    - Taking supplies from your bank is not included yet.
  - Names and icons come from the game client in your language. All thresholds are saved per character; `/br reset` restores the default minimum, critical and "Refill to" amounts (your own items and their minimums stay).
- **Group buffs** – in a party or raid, the addon also checks your group members (including yourself) for the buffs you can give: Power Word: Fortitude, Shadow Protection, Divine Spirit, Arcane Intellect and Mark of the Wild, and (own checkbox) Paladin blessings. A player counts as buffed with either the single-target or the group version (e.g. Prayer of Fortitude) from any caster. Exception: Paladin blessings only count when they are your own (see below).
  - **Paladin blessings** – Might, Wisdom, Kings and Sanctuary. Only your own blessing counts. The line suggests, and left-click casts, your last-used blessing if it suits the player's class and is not blocked; otherwise the first suitable, unblocked blessing you know from the class list (Kings, Might, Sanctuary for Warrior, Rogue and Death Knight; Kings, Wisdom, Sanctuary for Mage, Priest and Warlock; all four for the rest). A blessing is blocked for a player who already has it from another Paladin, who has an equal or stronger Battle Shout (blocks Might) or Mana Spring (blocks Wisdom), or when the game recently rejected it: a blessing rejected with "A more powerful spell is already active" is not suggested again for that player for 2 minutes or until their buffs change. Players for whom every suitable blessing is blocked are skipped. Left-click casts the Greater Blessing (covers the player's class) or the single blessing; the line shows the suggested blessing's name and icon.
  - Paladin blessings need the "Paladin blessings in group buffs" checkbox (below "Group buffs", greyed out while "Group buffs" is off) and are **completely off while Pally Power is loaded** (any addon whose folder name starts with "PallyPower"; checked once after login). Meant for groups without Pally Power; for coordinated blessing assignments use Pally Power. The settings then say "Off while Pally Power is loaded". Your own blessing reminder (blessing on yourself) is not affected, and the variant menu stays off for blessings.
  - Only buffs whose single-target version you have learned are checked. Arcane Intellect and Divine Spirit are only checked on mana classes (Druid, Hunter, Mage, Paladin, Priest, Shaman, Warlock).
  - Players who are dead, offline, not visible or out of range are skipped. If the client hides the range (secret value), only visibility counts. Players sharing a short name (e.g. from different realms) are told apart and shown as Name-Realm. Only checked out of combat.
  - One line per buff replaces your own reminder for it, e.g. "Fortitude missing: 3". Below it are the names of the players without the buff (up to 5, then "+N"), then the click hints.
  - **Left-click** casts the group version on the first player without the buff, which covers that player's party or raid subgroup (or class for Greater Blessings; which blessing is cast: see Paladin blessings above) – but only if at least as many players covered by that cast are missing the buff as set in "Group version from" (default 2). With fewer, left-click casts the single-target version on that player instead, saving reagents and mana (e.g. one player died: Arcane Intellect instead of Arcane Brilliance). Only players the line already lists as missing are counted (dead, offline or out of range players are not). If you have not learned the group version or are out of its reagent (see supply warnings; with the talent Reagent Economy the reagent is not needed), the single-target version is cast as well. **Ctrl+Left-click** always casts the single-target version on the next player without the buff. After each cast or buff change the target and the left-click action are chosen again (out of combat; in combat the line keeps what it had when combat started). The hint shows what left-click does right now: "Left-click: group · Ctrl+Left-click: single · Right-click: mute" or "Left-click: single (<Name>) · Ctrl+Left-click: single · Right-click: mute" (without a learned group version or its reagent: "Left-click: single · Right-click: mute"); in styles without a hint line it is shown in the tooltip.
  - Detail settings below the "Group buffs" checkbox (Priest, Mage, Druid and Paladin only): "Check group buffs" (on by default; both checkboxes must be on) the "Check in" dropdown (Always / Dungeons & raids only / Raids only) (default Always; the note below it says "Battlegrounds and arenas count only with Always.") and the "Group version from" dropdown (1 to 5 players, default 2; 1 = always the group version) with the note "With fewer players missing, left-click casts the single version on them."; for Paladins also "Paladin blessings in group buffs". Each buff's own on/off checkbox still applies.
- **Low spell rank warning** – tells you if you cast a lower rank of a spell than the highest one you know (e.g. Lesser Heal rank 1 while you know rank 3): right away outside of combat, after the fight for ranks cast in combat. Switch "Low spell rank warning" on the **Ranks** tab (all classes).
  - Detection: every spell you cast successfully is compared with the highest rank of the same spell you have learned. Rank numbers come from the game client ("Rank 3" / "Rang 3"); spells without ranks and anything the client does not reveal are ignored.
  - A low rank cast outside of combat shows up right away; low ranks cast during a fight show up when combat ends. One line per spell: "Lesser Heal: Rank 1 used" ("(3x)" when cast several times; the last cast rank counts), with the hint line "Rank 3 known - right-click for options" below (Compact: spell name with "Rank 1" on the right, the hint in the tooltip). If there is not enough room, only the spell name is shortened, never the rank. Chat message ("Lesser Heal: Rank 1 used - Rank 3 known") and sound as for other new warnings; casting the same low rank again while its line is shown only raises the count (no new sound or chat message). Nothing is saved; the list is per session.
  - The lines also appear outside instances ("Other buffs only in instances" does not apply) and in rested areas ("Quiet in rested areas" does not hide them; "Mute all reminders" does), and are skipped by the "Use top warning" key.
  - **Left-click** dismisses the line. If you cast the low rank again later, it comes back (right away outside of combat, otherwise after the fight).
  - **Right-click** opens the menu: "Accept Rank N of <spell>" (that exact rank never warns again), "Accept all ranks of <spell>", "Replace on action bars with Rank M" and the usual mute buttons. Replacing works out of combat only (greyed out in combat): every action button on all bars and pages (slots 1–180) that holds exactly that rank gets the highest rank; macros are not touched, and nothing happens while your cursor is holding something. A chat line reports how many buttons were replaced or that the rank is not on your action bars (macro or other bar addon?).
  - Accepted ranks are saved per character and listed on the Ranks tab, where the x removes an entry (it warns again). `/br test` adds an example line while the feature is on.

- **Mute all reminders** – mutes every reminder at once. Switch "Mute all reminders" on the **Display** tab; it only shows or hides the menu entries – `/br mute` always works.
  - Start it from the right-click menu of any reminder (the grey line "+ Mute all reminders" unfolds 5 min, 15 min, 60 min and Session; the marker turns to "-"), from the Pardona minimap menu ("Mute all (session)") or with `/br mute <minutes>` (1–1440) or `/br mute session`. Without a valid argument, `/br mute` prints its help line. A chat line confirms the start: "All reminders muted for 15 min - /br unmute" or "All reminders muted for this session - /br unmute". Starting again replaces the running mute.
  - While muted: no lines on screen, no chat warnings, no sound, no red low-ammunition warning in combat. There is no extra indicator on screen; the Pardona tooltip and overview show the status "Muted", and the Pardona menu entry reads "Unmute all (<n> min left)" or "Unmute all (session)" ("Mute all (session)" is hidden meanwhile). Missing buffs, collected spell ranks and everything else keep being tracked and show up as usual afterwards. The restock window at vendors is not affected.
  - Timed mutes are saved per character and survive /reload and logging out (expired ones are dropped on login); "Session" ends with /reload or logout. When the time is up, a chat line says "Reminders active again". `/br unmute`, "Unmute all" in the settings and "Unmute all" in the Pardona menu end it early together with all single mutes (chat lines "All mutes cleared." and "Reminders active again").
- **Quiet in rested areas (beta)** – no reminders while you are resting (inns, cities). Switch "Quiet in rested areas (inns, cities)" on the **Display** tab (saved in the profile, **off by default in every build**, also in beta, alpha and development builds), with "Still show supplies" below it (saved in the profile, on by default).
  - While resting (the game's resting state, as in inns and cities): no reminder lines (missing buffs, expiry warnings), no chat warnings, no sound. Spell rank lines are not affected: they show as usual (right away outside of combat, with chat message and sound for a new line, "(3x)" without a sound). With "Still show supplies" on, supply lines (reagents, ammunition, soul shards, pet food, your own items) still appear with their usual chat message and sound, and so does the red low-ammunition warning in combat; with it off, those are hidden too. "Mute all reminders" takes precedence and also hides supplies.
  - When you leave the rested area, the reminders show up as usual. Reminders that were already on screen when you entered come back without a new sound or chat message; reminders that went missing while you were resting appear like new ones (chat message and sound).
  - Checked when your resting state changes, on zone changes and after loading screens.
- **Not castable right now (beta)** – reminder lines whose spell cannot be cast right now show why. Switch "Show when a spell cannot be cast right now" on the **Display** tab (saved in the profile).
  - Applies to every line whose left-click casts a spell: class buffs, group buff lines, Paladin blessings, pet call/revive and demon lines, class consumables (conjure) and tracking lines that cast a spell. Not to item lines (food, flasks, elixirs, scrolls, stones, oils, poisons), feed pet, supplies, spell rank lines and expiry warnings.
  - Checked in this order (the first match wins), for the spell the left-click would cast:
    1. **Missing reagent** (e.g. no Arcane Powder for Arcane Brilliance): grey icon, hint "No Arcane Powder". Not with the talent Reagent Economy (WoW Forever): then a missing vendor reagent never greys out the icon; without the talent as usual.
    2. **Not enough mana, rage or energy**: icon tinted in the resource color (mana blue, rage red, energy yellow), hint "Not enough mana" (or rage, energy, other resources by name).
    3. **Cooldown** (the global cooldown does not count): normal icon, hint "Ready in 1:23", counting down every second.
    4. **Otherwise not castable**: grey icon, hint "Cannot cast right now".
  - Styles with a hint line show the reason there in grey instead of the usual hint; styles without a hint line and Compact "Icons only" add it as a grey line to the tooltip. The icon look applies in every style. When the reason is gone, the line looks normal again.
  - Works in combat too (only the look changes; the line's click action is never changed in combat). Values the game hides (secret values) count as castable.
  - The "Use top warning" key skips such lines out of combat (see [Keybinding](#keybinding)).
  - `/br test` with the switch on: the first test line with a spell shows the "Not enough mana" look, the second one a cooldown counting down from about 1:05.
- **Custom buffs** – watch buffs the addon does not know, e.g. "Magical Awareness" from an Arcane Censer, a drum or a trinket. Switch "Your buffs" on the **Other Buffs** tab; the list is saved **per character** (up to 20 buffs).
  - **Add by item** – click into the "Add item" field, then shift-click the item in your bags, bank or a chat link, or drag it onto the field (an item ID or item link plus Enter works too). The buff is the item's use effect (name and spell ID from the game); items without a use effect are refused with a short message. Left-click on the reminder uses the item.
  - **Add by item name, spell ID or name** – type into the "Item, spell ID or name" field and press Enter or Add. A number is taken as a spell ID (unknown IDs are refused with a message below the field). Text is first looked up among the items in your bags (including the reagent bag, if there is one) and the items you have equipped, e.g. trinkets: the item name in your game language, ignoring upper/lower case and spaces at the ends. Only items with a use effect count – an exact name first, otherwise the start of a name ("arcane cen" finds Arcane Censer) if only one such item fits. A found item is added exactly like a dragged item; if several different items fit, a message below the field lists up to three of them. Items without a use effect are ignored here (no error message). If no item fits, the text is taken as the buff name as shown in your game language. If you know that spell, left-click casts it (highest rank, like the class buffs); otherwise the line only reminds you (hint "No item or spell to use"). This works without open bags – the game's options window closes the bags and blocks the bag key while it is open.
  - **Chat commands** – `/br buff add <item link | spell ID | name>` adds an entry without the settings: type `/br buff add `, shift-click the item in your bags into the chat line and press Enter (a spell ID or name follows the same rules as the field). A chat line confirms it ("Added: Arcane Censer (item)") or shows the error. `/br buff list` prints the numbered list, `/br buff remove <number>` removes an entry. These commands also work while the "Your buffs" switch is off (they only edit the list; a chat line points out that the switch is off) and always print, even with "Show warnings in chat" off.
  - Each entry in the list shows its icon, name and source ("Item: Arcane Censer", "Spell" or "Buff only" below the name), a checkbox to switch it off, two small options and an x to remove it. The same item, spell ID or name cannot be added twice.
  - **Per-buff options** (small checkboxes in each row, the tooltip shows the full text; both on by default):
    - **Missing** – "Remind when missing": the "<Buff> missing" line.
    - **Expiry** – "Warn before it runs out": the expiry warning for this buff (needs the Expiry warning switch).
    - With "Remind when missing" off and the expiry warning on, the buff only shows up shortly before it runs out. With both off it shows nothing.
  - **Detection** – a buff counts as present if you have an aura with its spell ID or, because an item's spell and the aura can have different IDs, an aura with the same name (exact or ignoring case, spaces and hyphens). In combat, values the game hides keep the last known state.
  - **Reminder line** – works like every other reminder: "<Buff> missing" with chat warning and sound, expiry warning when it is about to run out (if the game tells the duration), right-click to mute, Mute all reminders, Quiet in rested areas and the "Use top warning" key. The icon is the item's icon, otherwise the spell icon.
    - **Item not in your bags** – the line stays with a grey icon and the hint "Not in your bags"; clicking does nothing and the key skips it.
    - **Item or spell on cooldown** – while the item or the spell you know is on cooldown (the global cooldown does not count), the missing buff shows no line, no chat warning and no sound, and the key ignores it – there is nothing to do yet. As soon as it is ready, the reminder appears as a new one (chat warning and sound). In combat the line follows the usual rules and appears after the fight.
  - Custom buffs are checked everywhere; "Other buffs only in instances" does not apply to them.
  - `/br test` with the switch on adds an example missing line (your first custom buff, otherwise an example item).

## Localization

The addon's texts are translated on CurseForge: https://legacy.curseforge.com/wow/addons/pardonas-buff-reminder/localization

- **English** is the base language; every text exists in English.
- **German** is complete.
- **Initial translation, corrections welcome**:
  - French (frFR)
  - Spanish (esES; Mexican Spanish, esMX, uses the Spanish texts)
  - Russian (ruRU)
  - Brazilian Portuguese (ptBR)
  - Italian (itIT)
- Texts that are not translated yet appear in English.
- Help with translations is welcome – log in on CurseForge and edit the phrases on the localization page.

Spell, item and tracking names as well as standard game texts come from the game client and are always in the client's language.

## Slash commands

`/buffreminder` works as an alias for `/br`.

| Command        | Description                                   |
| -------------- | --------------------------------------------- |
| `/br`          | Open the settings (Pardona's Addons → Buff Reminder) |
| `/br test`     | Show a test reminder for 5 seconds (not in combat); with Your buffs on, an example custom buff line is added |
| `/br move`     | Unlock the display to move it (not in combat) |
| `/br lock`     | Lock the display again (not in combat)        |
| `/br minimap`  | Show or hide the shared Pardona minimap button (all Pardona addons) |
| `/br mute <1-1440> \| session` | Mute all reminders for N minutes or the session (works even with the switch off) |
| `/br unmute`   | Clear all mutes, including "Mute all reminders" |
| `/br auras`    | List your active buffs with name and spell ID |
| `/br buff add <item link \| spell ID \| name>` | Add a custom buff: shift-click an item into the chat line, or a spell ID, or a name (an item with a use effect in your bags or equipped first, otherwise a buff name); works even with the switch off |
| `/br buff list` / `/br buff remove <number>` | List your custom buffs with numbers / remove one |
| `/br item add <item link \| item ID \| name>` | Add an item to Your items (Supplies tab); a name is looked up in your bags and equipped items |
| `/br item list` / `/br item remove <number>` | List Your items with numbers / remove one |
| `/br debug`    | Print diagnostic state (reminders, eating detection, group – per group line also the missing players covered by a group cast, the "Group version from" value N and left=group or left=single, style, spell ranks, mute all / quiet in rested areas, not castable right now – switch and the state of the first three visible spell lines: spell ID and ok/reagent/power:<type>/cooldown:<seconds>/blocked, reagent talent – "reagent talent: yes (<spell ID>, id|name)" or "reagent talent: no", custom buffs – switch, number of entries and per entry ID or name, source, present/missing, cooldown seconds ("cooldown <seconds> (hidden)" while the missing line waits for the cooldown) and missing=on/off, expiry=on/off, locale, current profile and number of profiles) and the LibPardona diagnostics: active library copy (MINOR, from which addon, style/menu/diagnostics versions), the copy bundled with Buff Reminder and the library MINOR of each Pardona addon. With a library older than MINOR 6: "Lib diagnostics: not available (Lib < 6)" |
| `/br profile`  | Show the current profile and the list of profiles (beta) |
| `/br profile list` | List the profiles, the current one is marked (beta) |
| `/br profile <name>` | Switch to an existing profile (names may contain spaces; in combat the switch follows when combat ends) (beta) |
| `/br reset`    | Reset the current profile (including the position and the feature switches) and the settings of this character: class buffs, scrolls, trackings, pet options, supply amounts (not in combat). Other profiles stay unchanged |

## Development

**Libraries:** LibPardona-1.0 is not part of this repository. The packager fetches it into `Libs/lib-pardona` (externals in `.pkgmeta`); `Libs/` is ignored by Git and luacheck. Before testing locally from the repository, run:

```powershell
.\tools\fetch-libs.ps1
```

It copies the library from a sibling checkout `..\lib-pardona` if present (for local library development), otherwise it clones `https://github.com/Pardonas-addons/lib-pardona`. It can be run any number of times; the previous copy is replaced. Changes to the library belong in the lib-pardona repository, never in `Libs/`.

The code is linted with [luacheck](https://github.com/lunarmodules/luacheck). The configuration is in `.luacheckrc` (Lua 5.1, the WoW API globals the addon uses, and the globals it writes). Run it locally from the repository root before committing:

```sh
luacheck .
```

It must report 0 warnings / 0 errors.

On GitHub, the **Lint** workflow (`.github/workflows/lint.yml`) runs luacheck on every push to `main` or `develop` and on every pull request. The release workflow runs the same lint job first; the addon is only packaged and uploaded if lint passes.

**Localization:** all texts are looked up through `L` (`ns.L` in the addon namespace, no globals).

- `Locales/Locales.lua` creates the language tables (`ns.Locales`) and the lookup: active language, otherwise English, otherwise the key itself. Spanish (Mexico) falls back to Spanish (Spain) while it has no texts of its own.
- `Locales/enUS.lua` holds every phrase key and the English text as `L["KEY"] = "text"` lines. Keys are stable, upper case and use only `A-Z`, `0-9` and `_`.
- `Locales/deDE.lua`, `frFR.lua`, `esES.lua`, `esMX.lua`, `ruRU.lua`, `ptBR.lua` and `itIT.lua` contain only a `--@localization(...)@` token. The packager replaces it with the translations from CurseForge, so a build straight from the repository shows English only, whatever the client language.
- All language files are loaded; the TOC lists them before the libraries and the addon code.

When you add or change a text:

1. Edit `Locales/enUS.lua` (new keys get a new line; keep existing keys).
2. Run `.\tools\export-locale-import.ps1`. It regenerates `tools/locale-import/enUS.txt` and checks the other files in `tools/locale-import` (e.g. `deDE.txt`): keys that are not in enUS are reported as warnings, missing keys are listed.
3. Import `tools/locale-import/enUS.txt` on the CurseForge localization page (format: Lua additive table). Update `deDE.txt` (and the other language files where possible) and import them for their languages as well.

Visible texts for the Latin-script languages use only characters from Windows-1252.

**Development build notice:** when the addon runs straight from the repository (the `@project-version@` placeholder in the TOC is not replaced), it prints "Development build loaded" to chat on login.

**Testing in game:** WoW only picks up new files (e.g. textures such as `Textures/Icon.tga`) after a full restart of the game client – `/reload` is not enough. Changes to existing Lua files are picked up by `/reload`.

## Credits

Thanks to zwrss for Paladin blessings in group buffs, the tracking reminder and group fixes (secret UnitInRange, players sharing a short name).

## Releasing

Before tagging, finish the changelog: rename `## Unreleased` in CHANGELOG.md to `## <version> – <YYYY-MM-DD>` and add a new empty `## Unreleased` above it. The packager uses CHANGELOG.md as the changelog on CurseForge and Wago (`manual-changelog` in `.pkgmeta`). When a stable version is released, merge the beta sections of its cycle into the stable section.

Versions are not edited by hand: the version in the TOC is `@project-version@` and is filled in from the Git tag. To publish a new version, push a tag in the format `X.Y.Z`:

```sh
git tag 1.0.1
git push origin 1.0.1
```

The GitHub Actions workflow (`.github/workflows/release.yml`) then runs luacheck and, if it passes, uses the BigWigs packager to build the addon zip, upload it to CurseForge and Wago and create a GitHub release. The changelog on CurseForge and Wago comes from CHANGELOG.md.

- The file is named `PardonasBuffReminder-X.Y.Z.zip`; the display name on CurseForge and Wago is just the version number (e.g. **1.0.3**). The packager replaces spaces, apostrophes and other special characters in the label with `_`, so a label like "Pardona's Buff Reminder 1.0.3" would turn into `Pardona_s_Buff_Reminder_1.0.3`.

- **Requirements:** the repository secret `CF_API_KEY` must contain a CurseForge API token, and the repository secret `WAGO_API_TOKEN` must contain a Wago API token (the packager uploads to Wago in addition to CurseForge; the Wago project ID is set via `## X-Wago-ID` in the TOC).
- Tags containing `beta` or `alpha` (e.g. `1.1.0-beta1`) are published as beta or alpha releases. Beta and alpha versions print a short "Pardona's Buff Reminder: Version 1.1.0-beta1 loaded" line to chat on login; release versions print nothing.

## Repository layout

```
.
├── .github/workflows/
│   ├── lint.yml                    # Lint workflow (luacheck on push to main/develop and pull requests)
│   └── release.yml                 # Release workflow (triggered by version tags, lint first)
├── media/
│   ├── icon-minimap.svg            # Source for the former minimap button icon (no longer used)
│   ├── icon.svg                    # Source for the round addon list icon
│   └── logo.svg                    # Logo (vector, shown at the top of this README)
├── Textures/
│   └── Icon.tga                    # Addon list and Pardona menu icon (64x64, 32-bit TGA with alpha)
├── Locales/
│   ├── Locales.lua                 # Language tables and lookup (ns.L), loaded first
│   ├── enUS.lua                    # All phrase keys with the English texts (base language)
│   └── deDE.lua, frFR.lua, …       # One file per language with the CurseForge localization token
├── tools/
│   ├── locale-import/
│   │   ├── enUS.txt                # English phrases for the CurseForge import (generated from Locales/enUS.lua)
│   │   ├── deDE.txt                # German phrases for the CurseForge import
│   │   └── frFR.txt, esES.txt, …       # Initial translations (frFR, esES, ruRU, ptBR, itIT) for the import
│   ├── export-locale-import.ps1    # Regenerates enUS.txt and checks the other import files
│   └── fetch-libs.ps1              # Fetches LibPardona-1.0 into Libs/ for local testing
├── .gitignore                      # Also ignores Libs/ (fetched by the packager or tools/fetch-libs.ps1)
├── .luacheckrc                     # luacheck configuration
├── .pkgmeta                        # Packager configuration
├── Bindings.xml                    # Keybinding "Use top warning" in the "Pardona's Addons" section (loaded automatically, not listed in the TOC)
├── CHANGELOG.md                    # Player-facing changelog, used by the packager
├── Modules/                        # Addon code, one file per topic (see Project layout)
├── PardonasBuffReminder.lua        # Events, initialization and slash commands (loaded last)
├── PardonasBuffReminder.toc        # Addon metadata
└── README.md
```

`README.md`, `.luacheckrc`, `media/` and `tools/` are excluded from the packaged addon. The packaged addon contains `Locales/` (with the translations inserted by the packager) and `Libs/lib-pardona` (LibPardona-1.0 with LibStub), both loaded by the TOC before the addon code.

## Project layout

The addon code is split by topic. The TOC loads the files in this order: `Locales/`, `Libs/`, then `Modules/` as listed below, and `PardonasBuffReminder.lua` last.

| File | Purpose |
| --- | --- |
| `Modules/Core.lua` | Namespace and module tables (on `ns`), texts (`L`), shared state, shared helpers (`Print`, `IsSecret`, `SpellName`, `ExpOn`, …) |
| `Modules/Data.lua` | Static data: buff database, class consumables, click casting, food and flasks, weapon items, reagents, group buffs, sounds, defaults |
| `Modules/Items.lua` | Item helpers (name, icon, count, reagent thresholds), food and flasks (bag scan, choice, sorting), eating countdown |
| `Modules/Tracking.lua` | Tracking reminder (minimap tracking) |
| `Modules/Detect.lua` | Entry labels and icons, "learned" check, click casting, consumable counting, buff detection |
| `Modules/Group.lua` | Group buffs (party and raid members) |
| `Modules/Expiry.lua` | Expiry warning |
| `Modules/Elixirs.lua` | Wanted elixirs and scrolls |
| `Modules/Pet.lua` | Pet reminder (Hunter pet, Warlock demon) |
| `Modules/Supply.lua` | Supply warning (ammunition, soul shards, pet food, own items) |
| `Modules/Mute.lua` | Mute all reminders and quiet in rested areas (state, expiry, filter for the check logic) |
| `Modules/Usable.lua` | Not castable right now: reagent, resource, cooldown state of the visible spell lines (icon tint, hint) |
| `Modules/Custom.lua` | Custom buffs: per-character list, detection, reminder lines (use item / cast spell, not in bags, no line during the cooldown), per-entry options, settings section, test and debug lines |
| `Modules/Restock.lua` | Restock window at vendors |
| `Modules/Style.lua` | Styles of the warning list and the right-click menu |
| `Modules/Display.lua` | Warning list: anchor, rows (secure buttons), layout, clicks |
| `Modules/Keybind.lua` | Keybinding "Use top warning" and the warning sound |
| `Modules/Menu.lua` | Right-click menu and variant menu |
| `Modules/Ranks.lua` | Low spell rank warning (detection, rank lines, accept, replace on action bars) |
| `Modules/Evaluate.lua` | Check logic (which warnings are shown) and the test reminder |
| `Modules/Config.lua` | Settings page (widgets, dropdowns, tabs) |
| `Modules/Pardona.lua` | LibPardona integration (minimap button, addon compartment, settings category, status) |
| `Modules/Profiles.lua` | Settings profiles through LibPardona (registration, one-time import, applying a profile, `/br profile`) |
| `Modules/Demo.lua` | Hidden demo mode |
| `PardonasBuffReminder.lua` | Events, initialization and slash commands |

Every file starts with `local ADDON_NAME, ns = ...` and shares code only through the addon namespace `ns` (no new globals):

- A file publishes the locals other files need at its end (`ns.Name = Name`); later files import them at the top (`local Name = ns.Name`). Files only import from files loaded before them.
- `Evaluate` and `RefreshConfig` are defined late; earlier files call them as `ns.Evaluate()` / `ns.RefreshConfig()` at runtime.
- Values that are reassigned and used in several files live in the shared table `ns.State` (`ready`, `unlocked`, `warnCount`, `classEntries`, `reagentLines`, `flaskEntry`, `foodEntry`, `layoutPending`, `config`).
- `db` (the active profile), `cdb` (`BuffReminderCharDB`) and `adb` (`BuffReminderDB`, account-wide) are set through `ns.SetDB` on `ADDON_LOADED` and after every profile change; without profiles (LibPardona older than 1.3.0) `db` and `adb` are the same table. Every file that uses them keeps its own locals and registers with `ns.OnDB`.

Lua 5.1 allows at most 200 locals per chunk and 60 upvalues per function; `luac5.1 -p` on every file checks this.
