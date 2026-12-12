# Changelog

All notable changes to Turn-in Totals are listed here.

## 1.3.1

- In the game's AddOns list, with Zul's Toolkit installed, it's listed inside Zul's Toolkit (as Spoken's
  modules are). It still works on its own: without the toolkit it's listed by itself.

## 1.3.0

- Click the line at the top for a menu of the quests ready to turn in. Pick one and the game's own
  focus goes to it (selected in the log, pointed to on the map), and the quest list opens its zone
  if needed and scrolls to it: no more scrolling to find it. Click it there for its details. The
  XP and gold sit in two aligned columns.
- The line's tooltip now only says what the clicks do: the list of quests is in the click menu.
- Right-click the line goes straight to the options again. The menu of zones whose name leaves no
  room for their XP is gone: their XP is simply left out, as before 1.2.1.

## 1.2.5

- Zul's Toolkit's mark on the icon is bigger, the same as on CurseForge.

## 1.2.4

- The icon (in the game's AddOns list and in Zul's Toolkit's window) carries Zul's Toolkit's mark
  in the bottom-right corner, as on CurseForge.

## 1.2.3

- Part of [Zul's Toolkit](https://www.curseforge.com/wow/addons/zuls-toolkit), a set of small
  quality-of-life addons: in the game's AddOns list it's now under "Zul's Toolkit", and on
  CurseForge the toolkit shows up as an optional dependency. The addon works as before without it.
- With Zul's Toolkit installed, the options page is under Options > AddOns > Zul's Toolkit.
  Without it, it stays where it was.

## 1.2.2

- Fixed the game freezing when opening the world map / quest log, with "Core.lua: C stack overflow"
  errors: loading a quest's rewards could refresh the totals from inside the refresh that asked for
  them, over and over. Quest data is now asked for once per quest, and the refresh it sets off runs
  on the next frame.

## 1.2.1

- Zones whose name leaves no room for their XP next to the + / - are no longer left without it:
  right-click the line at the top for a menu with those zones and their XP, and Options. With every
  zone's XP in place, right-click still opens the options straight away; the line's tooltip says
  which.

## 1.2.0

- Next to the + / - of each zone in the quest log, its XP: the quests ready to turn in (white) and
  all its quests (grey), like "2,800 / 6,300 XP"; only the grey total when nothing there is ready.
  Gold when the quests give no XP. Shortened, or left out, when the zone name is too long to fit.
- New option "XP next to each zone" (on by default). Off, the zones are left exactly as the game
  shows them: the addon never changes them, its numbers sit in a frame of its own.
- Under it, the option "Total of each zone" (on by default). Off, a zone shows only the XP of its
  quests that are ready, and nothing when none is.
- New option "Total in the summary" (off by default). On, the line at the top also shows the total
  of all the quests in your log, as "ready / total" with the total in grey: "Ready to turn in (5 of
  34 quests)", "15,450 / 164,575 XP" and the gold on a row of its own; and it shows even when
  nothing is ready yet.
- Right-click the line at the top to open the options (its tooltip says so).
- `/tit` now opens the options. The totals are printed in the chat with `/tit totals` (with the
  total of all quests when "Total in the summary" is on).
- The totals line now hides together with the quest list (quest details, campaign overview).

## 1.1.0

- Hover over the totals line for the list of the quests that are ready to turn in, each with its
  level (in the quest log's difficulty colors) and its own XP and gold.

## 1.0.0

- First release: at the top of the quest log, the number of quests ready to turn in and the total XP
  and gold they give.
- Shown only when at least one quest is ready. At the maximum level only the gold shows.
- Option to turn it off (Options > AddOns > Turn-in Totals). Off, the quest log is left exactly as
  the game made it.
- `/tit` prints the totals in the chat.
- English and Português (Brasil).
