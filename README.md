# Turn-in Totals

*Part of [Zul's Toolkit](https://www.curseforge.com/wow/addons/zuls-toolkit), a set of small quality-of-life addons.*

A small addon for **WoW: Forever**: at the top of the quest log, how many quests are ready to turn
in and how much **XP** and **gold** they give together.

```
Ready to turn in (6 quests)
8,935 XP   1g 23s 45c
```

- Click the line for a menu of those quests, each with its own XP and gold: pick one and it gets
  the game's focus, and the quest list scrolls to it (opening its zone if needed).
- Next to the + / - of each zone, its XP: ready to turn in (white) / all its quests (grey), like
  "2,800 / 6,300 XP". Left out when the zone's name leaves no room for it.
- Counts every quest in your log that is ready to turn in, whatever the search box shows.
- Shows nothing when no quest is ready. At the maximum level only the gold shows.
- Doesn't touch the quest list itself: the line sits above the search box, and the list moves down
  to make room.

## Options

Options > AddOns > Turn-in Totals, or Zul's Toolkit > Turn-in Totals with [Zul's Toolkit](https://www.curseforge.com/wow/addons/zuls-toolkit) installed
(or type `/tit`, or right-click the line at the top):

- **Show in the quest log** (on by default). Turned off, the line goes away at once; after a
  `/reload` with it off, the addon doesn't touch the quest log at all.
  - **Total in the summary** (off by default). Turned on, the line at the top also counts all the
    quests in your log, in grey after a slash, and shows even when nothing is ready yet:

    ```
    Ready to turn in (6 of 34 quests)
    8,935 / 48,200 XP
    1g 23s 45c / 5g 12s
    ```

  - **XP next to each zone** (on by default). Turned off, the zones look exactly as the game shows
    them: the addon never changes them, its numbers sit in a frame of its own.
    - **Total of each zone** (on by default). Turned off, a zone shows only the XP of its quests
      that are ready, and nothing when none is.

## Commands

| Command | What it does |
|---|---|
| `/tit` | Open the options |
| `/tit totals` | Print the totals in the chat (with the total of all quests when "Total in the summary" is on) |

## Install

Extract the `TurnInTotals` folder into `World of Warcraft\_forever_\Interface\AddOns\`.

## Languages

English and Português (Brasil).

## License

[MIT](LICENSE)
