# Pally Seal Cooldowns

Keep track of your paladin seals with clear countdowns, refresh reminders, and a display you can customize to match your UI. Built for **WoW Forever beta**.

## Features

- **Five display layouts:** a large icon with a radial timer, a compact horizontal duration bar, an icon that matches Blizzard's Essential Cooldowns bar, a **Swing timer bar** built from the artwork of Forever's main-hand swing timer and matching its default size, labeled "Seal Timer" with a countdown in tenths of a second, or **Blizzard Cooldown Manager**, which leaves the display to Blizzard's own Cooldown Manager and keeps only the refresh and missing-seal sounds.
- **Attaches to the Essential Cooldowns bar:** the Essential Cooldowns icon layout attaches to any side of Blizzard's bar with an adjustable gap and follows the bar when you move it in Edit Mode.
- **Native seal tracking:** Blizzard manages the main icon and bar directly, including removal while combat aura data is restricted. Unsupported clients retain estimated tracking.
- **Seal changes:** native bindings update the icon, name, countdown, and bar when the active seal changes. The fallback tracker uses cast estimates.
- **Twist of Light Echoes:** optional displays light one piece per Echo stack, up to three, in the stored seal's color, and pulse at three. The bar layouts show a winged crest, wax seals, three gems, or the echoed seal's icon in three circles or squares, optionally beside a box holding your active seal; on the small and swing timer bars the emblem sits in the middle or above the bar; the icon layouts light a border around the icon. An optional **Echo timer** counts down the seconds left on your Echoes. Empty Echoes hide while you are out of combat with none stored, unless you turn that off. Blizzard supplies the stack count and timer, so they work in combat. Specs and talent builds without Unsealed Wrath don't show the emblem.
- **The Creator's layout:** my personal setup, from the person who made this addon. Pick the gold star in the layout menu to get the swing timer bar the way I play it, with seal colors, the swing line, and Echoes above the bar. Your position, alerts, and sounds stay.
- **Swing timer bar extras:** optionally show the active seal's name instead of "Seal Timer", the active seal's icon at the bar's left, a bar color for each seal that stays right in combat, and a thin main-hand swing line under the top border that works in combat.
- **Unsealed Wrath screen alert:** an optional large "<SWITCH SEALS!>" on the screen when you hold 3 Echoes, until you switch, on any layout and in combat, with your own message if you like and adjustable size and height.
- **Unsealed Wrath sounds:** optional sounds when you reach 3 Echoes and when they are unleashed, each with its own sound choice. In combat the addon counts your melee hits with the active seal, skipping misses and hits that store no Echo, and checks the count against your real Echoes out of combat. They stay silent without Unsealed Wrath.

- **Refresh reminders:** configurable warning threshold, a choice of warning colors, a warning sound that works in combat, and optional countdown numbers that appear only when a refresh is due.
- **Missing-seal visuals:** shows a placeholder icon, text, glow, and bounce without reading restricted buff state in addon Lua. Choose the combat alert (glow, bounce, both, or none), the placeholder icon, a "!" or "0.0" symbol or none, and whether the text appears, or hide the tracker until a seal is cast.
- **Sound settings:** separate refresh/missing sounds chosen from dropdown menus, with 42 built-in choices: game sounds (raid warning, whisper, soft UI click, ready check, alarm clock, orb impact, power rank up, War Mode on, specialization activate, reforge) and original bundled sounds (gentle chime, double chime, bright bell, glass ping, rising arpeggio, holy shimmer, harp pluck, soft gong, wood block, bubble pop, urgent beeps, radiant burst, hammer of light, triple strike, echo release, and a cat meow), each bundled sound also in a louder version. Add up to 20 **custom sounds** of your own (.wav, .ogg, or .mp3) from the game's Interface folder, each under a name you choose, and use a different one for each alert. Installed SharedMedia sounds are listed too. Picking a sound plays it; audio-channel selection and test buttons are included. Combat sound limitations are described below.
- **Flexible layout:** movable tracker, adjustable scale and bar width, a duration bar that fills up or counts down, an optional thin bar under the large icon, optional combat-only visibility, and separate toggles for the seal name and status text.
- **Saved preferences:** settings and minimap button position persist between sessions. No additional addons are required.

## Make it match your UI

Choose a font, set countdown and seal-name sizes independently, and adjust outlines and text shadows. Customize border style, color, and thickness, choose a different bar texture, or make the bar count down so it starts full and drains as the seal expires. Warning colors remain active with every style.

Six built-in presets make it easy to get started (on the Swing timer bar, presets change only text styling and keep Blizzard's bar art, and the two border looks are hidden):

- **Default:** the original game-style fonts and icon border.
- **Minimal:** a thin dark border and flat bar with no text outline or shadow.
- **High Contrast:** a thicker white border and bold text outlines.
- **Classic Gold:** a gold tooltip-style border and outlined text.
- **Paladin Pink:** a pink border, Arial Narrow, and a flat bar.
- **Clean Text:** a borderless layout with Arial Narrow and text shadows.

All presets work without extra downloads. Optional **LibSharedMedia-3.0** support adds fonts, borders, bar textures, and alert sounds provided by installed media packs. If a selected media pack is unavailable, the display falls back to its defaults.

## Settings

Open **Options > AddOns > Pally Seal Cooldowns**, type **`/psc`**, or click the minimap seal icon.

`/psc` and the minimap icon open a movable, resizable window with **General**, **Alerts**, **Sound files**, and **Style** tabs. The game's Options page shows the same settings on one scrolling page:

- **Layout:** the five layouts and The Creator's layout, with **Reset this layout** to put one back to its defaults.
- **Position & size:** position lock, size, bar width and height, and where the Essential Cooldowns icon attaches to Blizzard's bar.
- **What to show:** text, duration bar, Echo emblem or border, swing line, and combat-only visibility.
- **Missing-seal look:** the placeholder icon, symbol, and text, or hiding the tracker until a seal is cast.
- **Refresh warning** and **No seal active:** timing, colors, combat alert, and sounds for each alert, with Test buttons.
- **Unsealed Wrath:** the 3 Echoes screen alert, and the 3 Echoes and unleash sounds.
- **Sounds:** the audio channel and up to 20 custom sound files and their names.
- **Saved styles:** save your whole setup (layout, position, alerts, sounds, and look) under a name, up to 20, and switch between them with one click.
- **Style**, **Text**, and **Border & bar:** the six presets, fonts, outlines, borders, bar texture, and seal colors for the swing timer bar.

Only the options that apply to the chosen layout are shown. While settings are open out of combat, the tracker loops a sample seal so you can see each change without casting. Every slider has < and > buttons that move it one step and a box where you can type an exact value, and every dropdown has < and > buttons that step through its choices. Changes apply immediately outside combat; native layout/appearance changes made during combat apply afterward. Presets change appearance without altering your timing, sound, position, or visibility settings.

## Compatibility

Targets **WoW Forever beta 1.60.1**, interface **16001**. Other WoW versions have not been tested, and future beta builds may require updates.

Recognizes localized names for Seal of Righteousness, Command, Justice, Light, Wisdom, the Crusader, and Fury. Display labels and commands are in English.

## How combat tracking works

On supported Forever clients, Blizzard's native aura container filters paladin seal ranks and drives the icon, countdown, name, and duration bar. Native layout also shows the missing-seal presentation when the seal is absent. The addon does not inspect restricted native frame state. The native manual-cancellation prototype was verified in game; enemy dispel has not been independently confirmed in the recorded tests.

Clients without the required native display retain the previous estimated tracker. Empty combat lookups can retain a live estimate until readable data returns. This fallback cannot reliably identify cancellation/dispel when all removal information is restricted.

**Sound limitations:** when the game hides seal timing in combat, the refresh sound uses the timer from your seal cast. If a seal is removed early and the game does not report it (for example, an unseen dispel), the refresh sound can still play at the expected time; recasting or switching seals resets it. The missing-seal sound plays once outside combat after a seal ends, including one lost during combat. It cannot play at the moment a seal is lost in combat, and it stays quiet at login and when a seal is lost to death. Sound previews remain available. Saved sound choices are preserved.

**The addon never casts or refreshes spells automatically.** No WeakAuras or ForeverAuras installation is required.

## Commands

| Command | Action |
| --- | --- |
| `/psc` | Open settings |
| `/psc unlock` | Unlock the icon for dragging |
| `/psc lock` | Lock its position |
| `/psc warn 5` | Warn with 5 seconds remaining; accepts 1–30 |
| `/psc counter refresh` | Show countdown numbers only at the warning threshold |
| `/psc counter always` | Always show countdown numbers (default) |
| `/psc sound` | Toggle the refresh warning sound |
| `/psc scale 1` | Set display scale; accepts 0.5–2 |
| `/psc reset` | Reset position, size, and the current layout's size and placement |
| `/psc style icon` | Use the large icon layout (also `bar`, `essential`, `swing`, `blizzard`, or `creator`) |
| `/psc status` | Show client version, build, interface, aura API, and Essential Cooldowns bar status |

The default warning threshold is **5 seconds**, sound is enabled, and position is locked.

## Manual installation

Extract the `PallySealCooldowns` folder into your Forever client's `_forever_/Interface/AddOns` directory. Restart WoW and enable **Pally Seal Cooldowns** on the character selection AddOns screen. Log into a paladin; the tracker stays hidden on other classes.

## Feedback

Forever is a beta client and future builds may need addon updates. Report problems or ideas on [GitHub](https://github.com/colbyrobins-wow-forever-addons/pally-seal-cooldowns/issues), and include your client build (`/psc status`), addon version, game language, seal name, steps to reproduce, and any Lua error text. The source code is public under the MIT License.

## Data attribution

Native seal rank data is adapted from talentsforever.com under CC BY 4.0. The addon includes `NOTICE.md` with source, license, and modification details.

## Support

This addon is free. If you enjoy it and want to say thanks, you can
[buy me a coffee](https://buymeacoffee.com/colbyrobins).
