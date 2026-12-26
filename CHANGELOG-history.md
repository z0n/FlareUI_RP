# FlareUI RP 0.12.3 — FlareUI 7.3.15 Edit Mode fix

- Frame shortcuts in FlareUI RP’s setup hints now use FlareUI’s secure way to open **Edit Mode**. This should prevent a blocked action error when you change stances or shapeshift in combat afterward.

# FlareUI RP 0.12.2 — FlareUI 7.3.12 nameplate fix

- Fixed a brief jump on **Name Only** plates when the previous player had a split RP title. The next player’s name now starts centred.

# FlareUI RP 0.12.1 — FlareUI 7.3.5 nameplate setup hints

- Title and guild setup hints now point to **Plate Types** in FlareUI. Companion-title help uses the names shown in the picker: **Friendly Minion** and **Enemy Minion**.

# FlareUI RP 0.12.0 — Party pet names and FlareUI 7.3.3 support

- **Use linked companion names** now covers party pet tiles. Two pets with the same game name can show different RP names from their owners’ linked profiles.
- Companion-title setup hints now check **Friendly Minions** and **Enemy Minions** separately, using each side’s own title and visibility settings.
- When another addon controls nameplates, a setup hint explains why FlareUI RP’s nameplate settings have no effect and names the addon when FlareUI can identify it.
- Unit-frame colour hints now point to **Look > Colours & Glows** in FlareUI’s Edit Mode.

# FlareUI RP 0.11.1 — Nameplate setup hints for FlareUI 7.2.11

- RP guild and guildmate-colour setup hints no longer tell you to enable friendly player nameplates when FlareUI is only hiding them while you rest in a city or inn.

# FlareUI RP 0.11.0 — RP name-box colours for FlareUI 7.2.9

- In **Forever Style**, target, focus, their target frames and party frames now use a player’s RP colour wherever FlareUI would show their class colour behind their name. To colour just the name box, enable **Look > Class Colour Name Box** and leave **Class Colours** off. NPCs keep their reaction colours.
- Prefer class colours behind player names? Turn off **Other player name boxes** in **Total RP 3 > Settings > FlareUI RP**. Your own name box and health bars keep their separate settings.
- Companion-title hints now point to **Plate Setup > Minion NPC**, where FlareUI 7.2.9 keeps pet nameplate settings.

# FlareUI RP 0.10.0 — Native Total RP 3 support in FlareUI 7.2.7

## What changes for players

FlareUI now shows players’ RP names on unit, party and raid frames and follows your Total RP 3 settings on nameplates. FlareUI RP still lets you show a linked pet’s profile name on unit frames and its title under its nameplate.

## If you use titles on nameplates

- **In FlareUI**, choose which plates have room for a title: in **Plate Setup**, select the plate type, enable **Plate > Name Only Mode**, then choose **Under the Name > Title**. For pets, select **Minor NPC**.
- **In Total RP 3**, choose what other players’ titles look like. In the nameplate settings, **Customize nameplate subtext > Full Titles** puts the full title below the name. **Show prefix titles** puts the short title before the name. These replace FlareUI RP’s old player title selector.
- **In Total RP 3 > Settings > FlareUI RP**, **Show companion titles** controls pet titles. It stays on if you previously chose short or full titles. For players, a title like ‘Captain / Cartographer’ now appears as ‘Captain’ and ‘Cartographer’ on separate lines. Turn off **Split full titles into lines** to keep it on one line.

# FlareUI RP 0.9.0 — RP colour for the Player name box

- In Forever Style, the Player frame’s **Class Colour Name Box** now uses your RP profile colour when available. FlareUI’s Combat Glow still takes priority.

# FlareUI RP 0.8.2 — Setup hints for FlareUI 7.1.3

- Raid frame colour hints now follow the settings for your active raid size, including any overrides.
- Nameplate colour hints now include Name Only plates that switch to full plates when the unit is fighting.

# FlareUI RP 0.8.1 — FlareUI 7.1 compatibility

- Nameplate setup hints now use FlareUI 7.1’s settings paths. On Name Only plates, find **Title** and **Guild** under **Under the Name**. For full plates, find **Colour Names by Class** under **Plate > Text** and **Colour By** under **Plate > Look**.

# FlareUI RP 0.8.0 — RP colours for linked pets and minions

- **Use RP Colours** now covers players and linked companions alike, replacing **Use Companion Name Colours**. Companion names can use their profile colour on **Name Only** plates. On full plates, enable **Colour Names by Class** for names or choose **Class & Reaction** for health bars in FlareUI’s Plate Setup.
- Linked companions can now show their profile colour on unit-frame health bars. For your own pet, use **Total RP 3 > Settings > FlareUI RP > RP Health Bar Colours > Pet**. Health warnings and gradients keep priority.
- Nameplate setup hints now show which plate types need a setting change, including **Minor** plates that switch to a full plate in combat.

# FlareUI RP 0.7.4 — FlareUI 7.0.17 compatibility

- If you use **Name Only** with **Show Target’s Plate**, the setup hint now tells you when to choose **Class & Reaction** so the target’s health bar can use its RP colour.

# FlareUI RP 0.7.3 — Full RP Title Line Breaks

- On **Name Only** nameplates, full RP titles now start a new line at a slash (`/`) or lowercase L (`l`) with a space on each side. A title like `Scout/Ranger / Locksmith` displays `Scout/Ranger` on the first line and `Locksmith` on the second.

# FlareUI RP 0.7.2 — FlareUI 7.0.16 Compatibility

- Fixed a Lua error when colouring or refreshing nameplates in FlareUI 7.0.16. On **Name Only** plates, profile and guildmate colours apply to the character name. Titles and guild names keep FlareUI’s parchment colour, even when only the RP profile supplies them.

Update FlareUI to **7.0.16**.

# FlareUI RP 0.7.1 — FlareUI 7.0.15 Compatibility

- Fixed compatibility with FlareUI 7.0.15 on **Name Only** nameplates. When FlareUI RP applies a profile or guildmate colour, the title and guild lines now follow it as FlareUI intends. An RP guild shown with titles turned off also uses the name colour.

Update FlareUI to **7.0.15** or later.

# FlareUI RP 0.7.0 — RP Titles, Guilds and Companions

- **RP titles:** On Name Only player plates, enable FlareUI’s **Show Titles**, then choose **Short title** or **Full title** in FlareUI RP. Full titles can split into separate lines for each role and fall back to the short title when empty.
- **RP guilds:** Turn on FlareUI’s **Show Guild Name** and **Use RP Guild Names** to show a character’s TRP3 guild on Name Only plates, even if they have no in-game guild. To highlight friendly RP guildmates, enable **Colour Guild Members** in FlareUI and **Colour RP Guild Members** in FlareUI RP. This works with guild names hidden; party and raid colours keep priority.
- **Linked pets and minions:** With **Use RP Names** enabled, linked companions now show their TRP3 names on supported unit frames and nameplates. Either RP title option shows a companion’s title on Name Only plates with **Show Titles** enabled. On full plates, turn on **Use Companion Name Colours** to use the companion’s profile colour.

Find the new options under **Total RP 3 > Settings > FlareUI RP > Nameplates**. Titles, guild names, guildmate colours and companion name colours are off by default. Setup hints point to the relevant FlareUI settings.

# FlareUI RP 0.6.1 — Nameplate Colour Refresh

- Fixed a delay updating player nameplate health bars after a colour restriction ends. With FlareUI 7.0.13, a TRP3 profile update can now restore the RP colour immediately. While the colour or player identity is restricted, the bar keeps FlareUI’s colour.

# FlareUI RP 0.6.0 — TRP3 Main Window Styling

- The Total RP 3 main window now uses FlareUI’s bronze frame and stone background. Character-sheet parchment and custom artwork stay visible. To restore TRP3’s appearance, turn off **Use FlareUI Styling** under **Total RP 3 > Settings > FlareUI RP > TRP3 Main Window**. The toolbar and target bar have separate controls.
- If you use **Total RP 3: Extended**, the same switch also styles the **Inventory** and **Quest Log**. Inventory borders follow FlareUI’s **Skin Item Slots** setting and can show RP item quality when **Colour by Rarity** is enabled.
- Switching targets now refreshes the RP name even when the above-frame label is off. When FlareUI shows a level before an above-frame name, the RP name now keeps that prefix.

# FlareUI RP 0.5.0

- The Total RP 3 toolbar now uses FlareUI’s **Quest Tracker** style by default, with a decorated header and matching button borders. The target bar and its five **At First Glance** slots use the **Frames** style by default.
- Open **Total RP 3 > Settings > FlareUI RP > TRP3 Bar Appearance** to choose a style or turn styling off. The toolbar has its own controls, separate from the target bar and glance slots. TRP3 still controls button size, layout and visibility.
- RP name and colour options are now grouped into collapsible sections for **Player, Target & Focus**, **Party & Raid**, and **Player Nameplates**. Your existing choices carry over.

# FlareUI RP 0.4.2

- Choose **Last Name** in FlareUI 7.0.11 to show an RP surname on unit frames and player nameplates. Labels inside and above each frame or plate follow their own setting. If a profile has no surname, **Last Name** shows its RP first name.
- Raid frames and **Raid Style** party frames now follow their own **Show Name** setting for RP names.
- When Total RP 3 reports a profile update for one character, unrelated players’ nameplates skip the repaint.

# FlareUI RP 0.4.1

- With **Colour Names by Class** enabled, RP names inside class-coloured nameplate bars now use FlareUI’s lighter text shade for readability. The health bar itself, names above the bar and **Name Only** text keep their usual colours.

# FlareUI RP 0.4.0

- If RP health colours aren’t showing, open **Total RP 3 > Settings > FlareUI RP**. A hint identifies the FlareUI setting that’s blocking them and updates as you make changes.
- Use the hint’s button to open the relevant FlareUI settings. A movable note keeps the instructions visible while you edit.

# FlareUI RP 0.3.1

- RP names above player nameplates now keep the level prefix when **Follow Name** is selected.
- With **Colour Names by Class** enabled, a name shown only above the plate can now use the player’s RP colour even when **Show RP Names** is off. Party, raid and guild colours still take priority where FlareUI uses them.
- Party frames in **Raid Style** now follow **Full Player Names** for the member name at the top of each tile.
- Party and raid frames make fewer Total RP 3 lookups when refreshing names and health colours, and skip lookups when the game restricts access to the unit.

# FlareUI RP 0.3.0

- **Focus**, **Target of Target** and **Target of Focus** now show RP names when they point to a player. They follow the same **Show RP Names** switch as Player and Target and respect each label’s first/full-name setting.
- Each new frame has its own RP health-colour switch under **Total RP 3 > Settings > FlareUI RP > Unit Frames**. To use it, enable **Look > Class Colours** on that frame in FlareUI’s Edit Mode. NPC colours, low-health warnings and health gradients keep priority.

# FlareUI RP 0.2.1

- Full nameplates now use RP profile colours when FlareUI’s new **Colour Names by Class** option is enabled, including names above the plate.
- Respects **Colour Guild Members** on friendly **Name Only** plates: guildmates keep their guild-green names while still showing their RP names. Party and raid name colours also keep priority.

# FlareUI RP 0.2.0

- Party and raid frames can now show RP names and use profile colours in place of class colours. Each group has separate name and health-colour switches. To see RP health colours, select the Party or Raid frame in Edit Mode and enable **Look > Class Colours**.
- The FlareUI RP settings page in Total RP 3 is now grouped by Player & Target, Party Frames, Raid Frames, and Floating Nameplates. Each section explains which FlareUI settings affect what you see.
- Group frames now refresh only the affected members when a character’s profile changes. Colour updates wait when the game restricts the data needed to repaint safely.
