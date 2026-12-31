# ZoomPad

## 0.9.1

- **Easier to find in the game's addon list:** it now sits under one heading with the other addons, Bizzal's Forever Toolkit.

## 0.9.0

- **New: How to use.** One short page with pictures: zooming, when the buttons show, moving them, and changing their size. New players see it once, the first time they open the options. Everyone can open it with **How to use** at the top of the options, or `/zoompad how`.
- The options window is solid now, so nothing shows through from behind.
- **Your controller's own button names everywhere:** PlayStation and Nintendo controllers get their own button names in ZoomPad's texts.
- New file: needs a full restart of the game (not just /reload).

## 0.8.0

- **With a controller, a line under the window says what each button does right now,** and changes as you move. The pictures match your controller: Cross and Circle on PlayStation, A and B on Xbox, Nintendo's own letters. They only show while the game's controller cursor is on the window.
- New file: needs a full restart of the game (not just /reload).

## 0.7.3

- **B, A, X and Y no longer stop working after you close a window by touching the screen.** Back on the controller, the closed window still held them.

## 0.7.2

- The minimap button's tooltip goes away when you right-click for the options, so it no longer covers them.

## 0.7.1

- Chat lines now start with the suite's gold-brown name color, the same as the rest of Bizzal's Forever addons. (it was blue).
- With a controller, B closes the loot window again while one of ZoomPad's windows is open (it used to close ZoomPad's window and leave the loot up).
- **The addon list's description names the Legion Go too:** made for handheld touchscreens like the Legion Go or Steam Deck (README too).
- Under the hood: the shared controller files (PadClose.lua, DPad.lua) are now the same in every addon of the suite.
- Under the hood: when something inside the addon goes wrong, the error log keeps every answer the code was giving back (a function returning a gap, like 1, nil, 3, lost the 3).

## 0.7.0

- **ZoomPad is in the game's Options > AddOns,** with a button that opens its options.
- **The options say why the buttons aren't on screen:** a line at the top reads, for example, "Hidden until you use a controller. Untick "Only once I use a controller" to show them now."
- **Unlocking from the options now works like `/zoompad lock`:** the next drag no longer locks the buttons again by itself.
- The options window remembers where you put it, and its hint at the bottom is easier to read.

## 0.6.3

- **Tapping + or - no longer hides the buttons at your next login.** A screen tap counts as the mouse, and ZoomPad took it as "no controller here". It now remembers when you last used a controller, and only after a week without one do the buttons wait for a controller again.

## 0.6.2

- **The controller cursor does less in the background:** it only looks the window over while a controller is in use, and once a second (not four times) while it stays on one button.
- **The shared controller fixes the other addons got on 4 Dec:** the game's yellow pointer is put away if it stays on screen after a window closes.

## 0.6.1

- **Errors from other addons cost less:** when another addon fails over and over, this one no longer reads the whole error trace each time to check whether it was to blame.

## 0.6.0

- **The controller's D-pad moves through the window:** A presses, B closes, and the cursor goes where you look: Up and Down keep to the same column, Left and Right to the same row, and back the way you came returns you.

## 0.5.1

- **Every failure goes in the error log:** when a part of ZoomPad runs into trouble and carries on (the ones it used to catch quietly), that's now noted in the error log too, with which part it was, as well as Lua errors. `/zoompad errors` shows them; with your saved data shared, they can be read from either device.

## 0.5.0

- **Found a bug? Copy it:** when ZoomPad hits a Lua error it now notes it (the last 25, repeats counted rather than repeated) and says so in chat once. `/zoompad errors` lists them, `/zoompad errors copy` opens them ready to copy into a comment on CurseForge or an issue on GitHub, and `/zoompad errors clear` empties the log. The game's own error handling is unchanged.

## 0.4.1

- A one-time welcome line for new installs says where the zoom buttons appear and how to change them.

## 0.4.0

- **The buttons stay after a /reload** (and when you log back in) on a handheld: ZoomPad remembers that the controller was the last thing used on this computer, instead of waiting for the next controller press. A PC last played with the mouse still keeps them hidden until a controller is used.
- **Locked after you place them:** the first time you drag the buttons somewhere, they lock there, so a tap that slips on the touchscreen can't move them. `/zoompad lock` or the options unlock them; after that they stay as you set them.

## 0.3.4

- **Controller:** when a fight starts, B goes straight back to its usual job, even with a ZoomPad window open (it used to stay on closing the window until the fight ended). It closes the window again once the fight is over.

## 0.3.3

- **Controller:** the B button now closes ZoomPad's window, like the X and Escape. While one is open, B closes it; once it is closed, B does whatever you have it set to again.

## 0.3.2

- The zoom buttons and the minimap button now appear once you actually use a controller (a button or a stick), not merely when one is connected: some PCs report controllers that are not being used. They then stay until you log out, so tapping the screen does not hide them.

## 0.3.1

- The minimap button also goes away while no controller is connected, like the zoom buttons. `/zoompad` still opens the options.

## 0.3.0

- The zoom buttons now only appear while a controller is connected (a Steam Deck's own controls count), and go away when you play with mouse and keyboard. The minimap button's icon is gray while they are away. Turn this off in the options, or with `/zoompad always`.

## 0.2.3

- Fixed: the minimap button drew no icon or border (wrong texture paths), so it sat invisibly on top of other buttons. It now shows its spyglass icon, and is put back at its starting place below-left of the minimap once.

## 0.2.2

- Fixed: the minimap button could keep following the mouse after a drag, and then move together with another addon's button sitting on top of it. It now stops the moment you let go.

## 0.2.1

- The minimap button now starts below and to the left of the minimap, instead of sitting on top of other addons' buttons. If you had not moved it yet, it moves there by itself. You can still drag it anywhere round the rim.

## 0.2.0

- A minimap button: click it to hide or show the zoom buttons, right-click for the options, drag it round the minimap. Its icon turns gray while the zoom buttons are hidden. `/zoompad button` or the options hide the minimap button itself.

## 0.1.0

- First version: + and - buttons on screen that zoom the camera, for the Steam Deck's touchscreen. Tap for one step, hold to keep zooming, drag to move, lock in place. Button size and zoom per tap can be set in the options (`/zoompad`).
