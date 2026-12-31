# Changelog – Pardona's Buff Reminder

What changed for players in each version. Handbook: https://pardonas-addons.de/buff-reminder/ (English) · https://pardonas-addons.de/de/buff-reminder/ (Deutsch)

Features marked (beta) are experimental: on in beta versions, off by default in releases. You can switch them on in the settings at any time.

## Unreleased
### Changed
- Mages: the mana gem reminder now checks every mana gem you have learned, not just whether you carry any. It shows the highest missing gem, and a click conjures it. Untick "Remind for every mana gem" in the Class Buffs tab to be reminded only when you carry none.

## 1.9.0-beta1 – 2026-12-23
### Added
- Profiles: a new Profiles tab to switch, create, copy, delete and reset settings profiles. All characters start on "Default", so nothing changes after the update. A profile holds the display, sound, group and other general settings and the beta switches; class buffs, supplies, favorites and other character settings stay with each character.
- /br profile lists your profiles or switches to one, handy for macros
### Changed
- /br reset now resets the current profile and the settings of this character

## 1.8.1 – 2026-12-22
### Added
- Reagent Economy talent: while it is learned, reagent warnings, reagent restocking and the missing reagent icon are skipped automatically. Your thresholds stay saved for when you unlearn it.

## 1.8.0 – 2026-12-16
### Changed
- No longer beta, now on by default: group buffs (including Paladin blessings and the single version when only one player needs the buff), pet reminders for hunters and warlocks, your own buffs, the low spell rank warning and muting all reminders. Each can still be turned off in the settings.
- Paladins: the seal reminder is off by default, since seals only last 30 seconds. You can turn it on in the Class Buffs tab.
### Fixed
- Paladins: Seal of Fury (and other new seals) count as an active seal and can be chosen in the right-click menu

## 1.7.0 – 2026-12-09
### Added
- Your buffs: keep up any buff the addon does not know – add it by item (e.g. a censer or drum), by spell ID or by name, and use the item or cast the spell from the reminder. The reminder waits until the item or spell is ready again, and each buff can have its missing and expiry warnings switched on or off. Items can also be added by typing their name or with the chat command /br buff add (beta)
- Your items (supplies): add items by typing their name, or with the new chat command /br item add – handy because the game's options window closes the bags
- Option to turn off the warnings in the chat window
- Battlegrounds and arenas: tracking reminders and food, elixir and scroll reminders are off there by default (Display tab)
### Changed
- Group buffs: left-click casts the single version when only one player is missing the buff (adjustable with "Group version from"), saving reagents and mana (beta)
- French, Spanish, Russian, Portuguese and Italian translations for all new options

## 1.6.2 – 2026-12-01
### Changed
- Restock window: items a vendor only sells in packs now show the pack size, so it is clear why a bit more than needed is bought
### Fixed
- Drinking no longer starts the eating countdown for Well Fed

## 1.6.1 – 2026-11-29
### Added
- Mute all reminders for 5, 15 or 60 minutes or the whole session – from the right-click menu, the Pardona minimap menu or with /br mute (beta)
- Quiet in rested areas: no reminders in inns and cities, supplies can still be shown and spell rank warnings still show. Off by default, also in beta versions (beta)
- Lines show when a spell cannot be cast right now: icon in the color of the missing resource, grey icon for a missing reagent, cooldown countdown; the use key skips such lines (beta)
### Changed
- Low spell rank warning: a low rank cast outside of combat is reported right away; ranks cast in combat still show after the fight (beta)
- French, Spanish, Russian, Portuguese and Italian translations for the spell rank warning and the new options
### Fixed
- The low spell rank line no longer gets cut off
- Eating while the Well Fed expiry warning is shown now shows the eating countdown instead of hiding the line

## 1.6.0 – 2026-11-28
### Added
- Low spell rank warning: after a fight, the addon tells you if you cast a lower rank of a spell than the highest one you know. Left-click dismisses it; right-click lets you keep that rank on purpose or replace it on your action bars. Accepted ranks are listed on the new Ranks tab (beta)
### Changed
- The addon's code was reorganized into several files. Nothing should look or work differently – if something does, please report it.

## 1.5.0 – 2026-11-25
### Added
- Pet tab for Hunters and Warlocks: pet missing, pet dead and feed pet reminders with one-click feeding, demon reminder for Warlocks (beta)
- Supplies: ammunition, soul shards, pet food and up to 20 items of your own, each with a minimum and a critical amount
- Left-click a supply warning outside of towns to be reminded at the next inn, city, vendor or bank
- Low ammunition during a fight shows a red warning
- Restock at vendors: open a vendor who sells one of your low supplies and a window offers to refill them up to your "Refill to" amount. Nothing is bought without your click
- Optionally get everything below "Refill to" offered at every vendor visit, not only what is below the minimum
- Several trackings at once, including Find Treasure for Dwarves and minimap trackings like flight masters
- Quick actions in the Pardona minimap menu: move or lock the display, test, unmute all
- Size and opacity of the reminder list
- More sounds with a preview, plus sounds from LibSharedMedia
- /br debug now also lists your Pardona addons and their versions – handy when you report a bug
### Changed
- No longer beta and now on by default: expiry warning, class consumables, elixirs, scrolls, weapon buffs from items (oils, stones, poisons), the right-click item and variant menu, tracking, supplies and restocking at vendors. If you switched one of them off yourself, it stays off
- The expiry warning also watches poison charges, not only the remaining time
- Style, sound, growth direction and group check are now picked from a drop-down list
- The "Use top warning" key handles the topmost missing buff first, then refreshes buffs that are about to expire. It no longer uses the same item twice by accident. In combat, the game only lets it use an item once per fight
- Expiry warnings now stay as faint as you set them, also when you change the list's opacity
### Fixed
- An expired buff turns into a missing reminder right away, without a short gap
- Expiry lines no longer jump to full opacity

## 1.4.1 – 2026-11-23
### Fixed
- Buff food such as Tasty Lion Steak was missing from the food menu: any food that gives Well Fed is now recognized

## 1.4.0 – 2026-11-22
### Added
- Settings split into tabs: Display, Class Buffs, Other Buffs, Supplies and Group
- Keybinding "Use top warning" (Options › Keybindings › Pardona's Addons)
- New warnings can appear above instead of below
- `/br move`, `/br lock` and "Move display" in the right-click menu
- Translations: French, Spanish, Russian, Portuguese (Brazil) and Italian, next to English and German
- Variant menu on right-click: pick your aura, seal, blessing, aspect, armor, shield or weapon imbue (beta)
- Paladin blessings in group buffs, off while Pally Power is loaded (beta)
- Tracking reminder for Find Minerals, Find Herbs and Find Fish (beta)
- Elixirs you want to keep active, per character (beta)
- Scroll reminders that skip stats a class buff already gives (beta)
### Changed
- Names of auras, armors, aspects and other variants now appear in your game language
- No XP badge on food at max level or with experience turned off
### Fixed
- Group buffs mixed up players with the same short name (thanks to zwrss)
- Error messages from the group buff check in WoW Forever (thanks to zwrss)

## 1.3.0 – 2026-11-20
### Added
- Now also on Wago
- Expiry warning: a faint line shortly before a buff runs out (beta)
- Mages: conjured food, water and mana gem; Warlocks: healthstone and soulstone (beta)
- Sharpening stones, weightstones, oils and rogue poisons by click (beta)

## 1.2.0 – 2026-11-18
### Added
- Three styles: Pardona, Classic and Compact (optionally icons only)
- One right-click menu to choose items and mute reminders, with favorites
- Shared Pardona minimap button and settings entry for all Pardona addons
### Changed
- Missing buffs show up faster

## 1.1.0 – 2026-11-17
### Added
- Left-click a food or flask reminder to eat or drink the best item from your bags; right-click to choose (beta)
- Countdown on the Well Fed reminder while you eat
- Item tooltips in the food and flask menu
- Group buffs: check your party or raid and cast the group version with one click (beta)
- Low reagent warnings (beta)
- Beta versions show their version number in chat when you log in

## 1.0.7 – 2026-11-17
### Fixed
- Error when opening the mute menu

## 1.0.6 – 2026-11-15
### Changed
- Cleaner minimap button without the ring

## 1.0.5 – 2026-11-15
### Fixed
- No more false missing-buff warnings right after a loading screen

## 1.0.4 – 2026-11-15
### Fixed
- The addon icon was upside down

## 1.0.3 – 2026-11-15
### Changed
- Well-Rested is detected reliably; general buffs use the game's own icons

## 1.0.2 – 2026-11-15
### Changed
- The addon logo is now the minimap and addon list icon
### Fixed
- Minimap button layout in WoW Forever

## 1.0.1 – 2026-11-15
### Added
- Left-click a reminder to cast the buff; a hint line under each reminder tells you what a click does
