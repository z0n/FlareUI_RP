# FlareUI RP

FlareUI RP extends FlareUI’s native Total RP 3 support in **WoW: Forever** with unit-frame health colours, linked companion names, nameplate titles and guilds, and optional TRP3 interface styling.

## Install and configure

1. Install FlareUI RP alongside [FlareUI](https://www.curseforge.com/wow/addons/flareui) and [Total RP 3](https://www.curseforge.com/wow/addons/total-rp-3).
2. Enable **Unit Frames**, **Nameplates**, or both in FlareUI.
3. Open **Total RP 3 > Settings > FlareUI RP**. Linked companion names and unit-frame health colours are on by default.

**Manual install:** Extract the **addon ZIP** from [GitHub Releases](https://github.com/z0n/FlareUI_RP/releases) into `Interface/AddOns/`. Check that `Interface/AddOns/FlareUI_RP/FlareUI_RP.toc` exists.

## RP names and colours

FlareUI handles player names on direct, party and raid frames. **Use linked companion names** adds the linked profile name where FlareUI shows the pet, target, focus or their targets. A missing profile leaves the normal name or colour in place.

### Unit frames

RP colours affect the **health bar**. Names inside and above the frame keep FlareUI’s text colour.

In **Forever Style**, enable **Look > Class Colour Name Box** on the Player frame to use your profile colour behind your name. **Combat Glow** keeps priority. Turn off **RP Colours > Player name box** to keep the class colour independently of your health-bar setting.

For the Pet frame, use **RP Colours > Pet health bar**. For other frames, also enable **Look > Class Colours** in FlareUI’s Edit Mode. With **Tint Health > By Health**, player bars use the RP colour at full health, FlareUI’s yellow at half health and red near zero. Companions keep FlareUI’s normal gradient.

### Nameplates

FlareUI handles plate names, icons, RP status and colours using TRP3’s nameplate settings. FlareUI RP leaves the native name and health bar alone. The optional features below apply only when TRP3 supplies visible RP data for the plate.

### Optional titles and guilds

These features are off by default and apply to **Name Only** plates. In FlareUI’s **Plate Setup**, select the plate type, then enable **Plate > Name Only Mode**.

- **Titles:** Select **Under the Name > Title** for the plate type (usually **Minor** for pets). Leave **Use FlareUI title** selected for the normal title, or choose **Short title** or **Full title**. In Full title mode, turn off **Split full titles into lines** to keep role separators as written. A missing full player title falls back to the short title. Companions use their single title in either mode.
- **Guild names:** Select **Under the Name > Guild** in FlareUI and enable **Use RP Guild Names** in FlareUI RP. Player plates then show the guild from TRP3 Characteristics, even without an in-game guild.
- **Guildmate colours:** Enable **Colour Guild Members** and **Colour RP Guild Members** to highlight friendly players who share your TRP3 guild. This works even with guild names hidden. A native TRP3 name colour or a party or raid name colour takes priority.

## TRP3 appearance

Toggle **Use FlareUI Styling** separately for the main window, toolbar or target bar.

- **Main window:** Bronze and stone styling keeps the character-sheet parchment and custom artwork.
- **Toolbar:** Defaults to **Quest Tracker** style.
- **Target bar and At First Glance panel:** Default to **Frames** style.

With **Total RP 3: Extended**, main-window styling adds FlareUI bag slots to **Character > Inventory**. Set **Skin Item Slots** to **Off** for native borders, or choose **Thin** or **Thick** for bronze borders. Enable **Colour by Rarity** to use item quality colours instead.

## Development

With LuaJIT installed, run `./tools/check`. See [AGENTS.md](AGENTS.md) for development and release instructions.

## License

[MIT](LICENSE)
