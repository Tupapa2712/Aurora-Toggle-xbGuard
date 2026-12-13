# Aurora Toggle xbGuard v3.0

If you play Original Xbox games on your RGH Xbox 360 and use **xbGuard** (or another stealth server), disabling it in DashLaunch every single time gets tedious fast — especially because stealth plugins have compatibility issues with Original Xbox games and with the 240p kernel patches.

This ready-to-use **Aurora Dashboard Utility Script** finds the stealth server in **any** plugin slot (`plugin1`…`plugin5`) of `Hdd1:\launch.ini`, disables it cleanly, and restores **exactly the same slot and path** when you want it back. It preserves every other plugin and prompts you to reboot right from Aurora.

**It is a standalone tool.** It does not need any other program and nothing else needs it. It is recommended together with [240p Dream](https://github.com/Tupapa2712/xbox360-240p-plugin) because 240p Dream needs the stealth server off to change a game's video mode — in fact, v3 ships inside the 240p Dream ZIP (`Toggle_xbGuard` folder) as its companion script. The two are independent: this script works on its own (it is also useful for Original Xbox games), and 240p Dream works without it if you disable the server by hand.

## What's new in v3.0
- **Independence made clear:** v3.0 is a standalone script. 240p Dream suggests it, but neither tool depends on the other.
- **Version number matched to 240p Dream 3.x**, so both downloads are easy to pair: `240p Dream v3.x` + `Toggle xbGuard v3.0`.
- **Plain-language `README.txt`** included in the ZIP, next to this guide, for anyone who just wants to install it and play.
- **Same proven engine as 2.0:** automatic slot detection, saved state, multiple stealth servers, automatic network flags and the safety checks below. If you already use 2.0, nothing changes in how it works; you can simply update the folder.

## Key Features
- **Automatic slot detection (v2):** no `TARGET_SLOT` to edit. The script scans `[Plugins]` and recognises `xbGuard`, `Cipher`, `HOnline`, `xbNetwork`, `Tethered`, `proto`, `infinity`, `xbonline`, `ninja`, `xbls` and any plugin whose path contains `stealth`.
- **Remembers what it disabled:** the original slot and path are stored in `Hdd1:\toggle_stealth_state.ini`, so **Enable** puts the server back in the same slot.
- **Multiple servers supported:** if more than one stealth plugin is active, all of them are disabled and restored.
- **Preserves all other plugins:** only the detected server lines are touched; `plugin1`…`plugin5` used by anything else stay exactly as they were.
- **Automatic network flags:**

  | Mode | Server slots | `liveblock` | `livestrong` | `fakelive` | `sockpatch` |
  |---|---|---|---|---|---|
  | **Servers ON (Online)** | restored | `false` | `false` | `false` | `true` |
  | **Servers OFF (Offline)** | empty | `true` | `false` | `false` | *(unchanged)* |

  Keeping `livestrong = false` in Offline mode blocks Xbox Live traffic while letting Aurora continue downloading cover art and homebrew updates.
- **Safety:** the first run writes an untouched copy to `Hdd1:\launch.ini.bak` (never overwritten). If a remembered slot is now used by a different plugin, the script refuses to overwrite it and tells you which one.
- **Fallback for a fresh install:** if there is no saved state, **Enable** uses `DEFAULT_SERVER` (default `Hdd:\Servidores\xbGuard.xex`) in the first free slot, after checking that the file exists.

## Prerequisites
- `launch.ini` at `Hdd1:\launch.ini` with a `[Plugins]` section.
- At least one stealth server installed. The default fallback path is `Hdd:\Servidores\xbGuard.xex`; if yours is different, either disable it once with this script (so the slot is saved) or edit `DEFAULT_SERVER` at the top of `Main.lua`.

## Installation Instructions
1. Download and extract the `Toggle_xbGuard` folder (containing `Main.lua`) from [**Releases**](https://github.com/Tupapa2712/Aurora-Toggle-xbGuard/releases/latest).
2. Copy the folder via FTP or Aurora's File Manager to:
   `Hdd1:\Aurora\Scripts\Toggle_xbGuard\`
   (some Aurora builds use `Hdd1:\Aurora\User\Scripts\Utility\`; either location works).
3. Run the script:
   - Inside Aurora, press the **Back** button on your controller.
   - Go to **Scripts** → **Toggle xbGuard / Stealth Servers**.
   - Choose **Disable (Offline)** or **Enable (Online)**, then select **Reboot now**.

## Files It Writes
| File | Purpose |
|---|---|
| `Hdd1:\toggle_stealth_state.ini` | Slots and paths that were disabled, used to restore them. |
| `Hdd1:\launch.ini.bak` | Untouched first backup of `launch.ini`. Never overwritten. |

## Issues & Troubleshooting
- **Could not find/read `Hdd1:\launch.ini`:** make sure the file is in the root of the internal HDD and that `Main.lua` keeps `scriptPermissions = { "filesystem" }`.
- **No free plugin slot:** free one of `plugin1`…`plugin5` in DashLaunch, or disable the server once so its slot is saved.
- **A saved slot is now used by another plugin:** the script will not overwrite it. Move the other plugin to a different slot and run it again.
- **Server file not found:** check `DEFAULT_SERVER` or the saved path in `Hdd1:\toggle_stealth_state.ini`.
- **Found a bug or need help?** Open an issue in the [**Issues**](https://github.com/Tupapa2712/Aurora-Toggle-xbGuard/issues) tab with your Aurora version and the `[Plugins]` section of `launch.ini`.

*(Note: This script and guide were created with the assistance of DeepSeek.)*
