# ZoomPad

Big **+** and **-** buttons on screen that zoom the camera in and out. Made for playing World of Warcraft: Forever (client 1.60.x) on a handheld like the Legion Go or Steam Deck: tap them on the touchscreen. They work with a mouse too.

## What it does

Forever's controller mode zooms only while you hold both bumpers and push the right stick, which is awkward on a handheld. ZoomPad puts two buttons on the right edge of the screen, under your right thumb:

- **Tap** + to zoom in one step, or - to zoom out one step.
- **Hold** either one to keep zooming until you lift your finger.
- They only show once you **use a controller** (press a button or move a stick; a handheld's own controls count), so they stay out of the way when you play with mouse and keyboard, even with a controller plugged in; so does the minimap button. Once shown they stay until you log out, so tapping the screen does not hide them. Turn that off in the options or with `/zoompad always`.
- **Drag** either button to move the pair somewhere else. The first time you place them they lock there, so a slipped tap can never move them; `/zoompad lock` (or the options) unlocks them.
- With a controller, the buttons appear once you use it, and stay after a `/reload` or logging back in on the same computer.

## Options

New here? **How to use**, at the top of the options (or `/zoompad how`), is one short page with the few things to know. It shows by itself the first time a new player opens the options.

Click the spyglass button on the minimap to hide or show the zoom buttons; right-click it for the options. You can also type `/zoompad` (or `/zpad`), use the addon's entry in the minimap's addon list, or open the game's Options > AddOns > ZoomPad. A line at the top of the options says whether the buttons are on screen, and if not, why not.

| Setting | Command |
|---|---|
| Show or hide the zoom buttons | `/zoompad show`, `hide`, `toggle` |
| Only once you use a controller (on by default) | `/zoompad always` |
| Lock or unlock them in place | `/zoompad lock` |
| Show or hide the minimap button | `/zoompad button` |
| Button size: small, medium or large | in the options |
| How far each tap zooms: small, medium or large | in the options |
| Put the buttons back where they started | `/zoompad reset` |
| Zoom one step (for a macro or key binding) | `/zoompad in`, `/zoompad out` |

## Good to know

- On a handheld like the Legion Go or Steam Deck, the touchscreen acts as a mouse, so a tap is a click. If Steam Input (Steam Deck, or Steam on a Legion Go) is set to a layout that turns touches into something else, switch the touchscreen back to "Mouse" (or "Direct touch") for ZoomPad's buttons to respond.
- The game's Max Camera Distance setting still decides how far out the camera can go.

## Controller

With the game's controller menus on, a line under the window says what each button does right now, with pictures that match your controller (Xbox, PlayStation or Nintendo). This page uses the Xbox names: on a PlayStation controller A is Cross, B is Circle, X is Square and Y is Triangle, and on a Nintendo one A and B, and X and Y, are the other way around.

With a game controller, the **B** button closes the ZoomPad options, like the X and Escape do. While a window is open, B closes it; once it is closed, B goes back to whatever you have it set to. When a fight starts, B goes straight back to its usual job, even with the window open.

## Found a bug?

If something goes wrong, ZoomPad notes the Lua error and says so in chat once. Type `/zoompad errors` to see what it noted, or `/zoompad errors copy` to open it ready to copy (Ctrl+C), then paste it into a comment on the addon's CurseForge page or an [issue on GitHub](https://github.com/bizzal70/ZoomPad/issues). Read it first: it can name items or characters. `/zoompad errors clear` empties the log.

## More from this author

Other small addons for World of Warcraft: Forever, all free:

- **[Bizzal's Forever Toolkit](https://www.curseforge.com/wow/addons/bizzals-forever-toolkit)** installs all of these at once with the CurseForge app, and shows in one window which you have, what each adds to the others, and when one needs updating.
- **[MailMate Forever](https://www.curseforge.com/wow/addons/mailmate-forever)** gives you a clean mail window: take everything in a press, and send to your own characters in a press.
- **[BagMate](https://www.curseforge.com/wow/addons/bagmate)** gives you a clean bank window and clean bags: move things in a press, put materials in all at once, and see what each of your characters keeps. Gear your SecondOpinion plan wants gets its own group.
- **[GatherLog](https://www.curseforge.com/wow/addons/gatherlog)** remembers ore, herbs, fishing pools, skinning spots, chests and rares across all your characters, and guides you back to the best spots.
- **[MouseTip](https://www.curseforge.com/wow/addons/mousetip)** shows tooltips at your mouse cursor, or in a corner of the screen when you use a controller.
- **[JunkMate](https://www.curseforge.com/wow/addons/junkmate)** sells junk and repairs at vendors, makes room for loot when your bags are full, and tidies your bank.
- **[AltGlance](https://www.curseforge.com/wow/addons/altglance)** shows all your characters at a glance: level, gold, rested and where you left them, with a profession planner that says what to send to whom.
- **[SwiftQuest](https://www.curseforge.com/wow/addons/swiftquest)** accepts quests and hands them in as soon as you talk to the quest giver, without ever choosing a reward for you, and points out which reward is an upgrade.
- **[SessionRecap](https://www.curseforge.com/wow/addons/sessionrecap)** keeps a running tally of your play session: gold, experience per hour, quests, gathering and loot.
- **[MacroKit](https://www.curseforge.com/wow/addons/macrokit)** adds ready-made macros for your class and spec, for all nine classes, and never overwrites your own.
- **[GamepadMacros](https://www.curseforge.com/wow/addons/gamepadmacros)** adds ready-made macros for controller players, on a PC or a handheld like the Legion Go or Steam Deck: heal yourself, use a quest item, eat and drink, save and wear gear, leave a group, emotes.
- **[FDR - Flight Data Recorder](https://www.curseforge.com/wow/addons/fdr-flight-data-recorder)** times every flight-master flight and counts your next one down to landing.
- **[AuctionMate](https://www.curseforge.com/wow/addons/auctionmate)** gives you a clean auction house window: what to price things at, shopping lists, and which of your auctions are undercut. With SecondOpinion, its Upgrades tab shows the gear for sale that your AI picked.
- **[TalentMate](https://www.curseforge.com/wow/addons/talentmate)** picks a leveling talent build for your class and the tree you want, from Forever community guides, and says which talent to take with each new point, and why.
- **[SecondOpinion](https://www.curseforge.com/wow/addons/secondopinion)** records your fights, shows what to fix first with the evidence, and writes a report your own AI (Claude, ChatGPT, any chat) can coach you from. Its plan picks your gear: first at the auction house with AuctionMate, and grouped first in your bags with BagMate.
- **[RangeShade](https://www.curseforge.com/wow/addons/rangeshade)** shades action buttons red when your target is out of range, and flashes them when they're ready again.
- **[CooldownMate](https://www.curseforge.com/wow/addons/cooldownmate)** shows only your abilities on cooldown, in one bar you can drag anywhere, with a countdown, and your missing buffs above it. It works with macros and in fights.

## Installing

Install it from [CurseForge](https://www.curseforge.com/wow/addons/zoompad) with the CurseForge app, or by hand: copy this folder into `World of Warcraft\_forever_\Interface\AddOns\` as `ZoomPad`, restart the game, and enable ZoomPad on the character select screen.

## Developing

- `tools\Link-Addon.ps1` links this folder into the game's AddOns folder, so edits are live after `/reload`.
- `python tests/run.py` runs the tests (`pip install lupa` once). They run the addon in real Lua 5.1 against a fake of the game's API.
- `tools\Publish.ps1 -Message "..."` runs the tests and pushes to GitHub. GitHub runs the tests again on every push.

## Releasing

`tools\Publish.ps1 -Message "Release x.y.z" -Tag vx.y.z` publishes and tags. The tag makes GitHub package the addon, attach the zip to a GitHub release and, once the CurseForge project ID is in `ZoomPad.toc` and a `CF_API_KEY` or `CF_KEY` secret is in this repository, upload it to CurseForge.

Before each release: raise `## Version:` in `ZoomPad.toc` and add the version to `CHANGELOG.md`.

## License

MIT. See `LICENSE`.
