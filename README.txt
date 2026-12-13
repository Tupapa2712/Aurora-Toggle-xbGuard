================================================================================
 AURORA TOGGLE XBGUARD / STEALTH SERVERS  v3.0
 Companion script for 240p Dream v3.x
 By Tupapa2712 - Made with the assistance of DeepSeek
================================================================================

WHAT IT DOES
------------
240p Dream needs the stealth server OFF to change the video mode of a game.
This Aurora script does it for you, without opening DashLaunch:

- Finds the stealth server plugin in ANY slot (plugin1 ... plugin5).
- Disables it before you play (Offline).
- Restores exactly the same slot later (Online), leaving the other plugins
  untouched.
- Keeps a first-run backup of launch.ini in Hdd1:\launch.ini.bak.
- Remembers which slots it disabled in Hdd1:\toggle_stealth_state.ini, so it
  can restore the right one even if you move the server to another slot.

It recognises xbGuard, Cipher, HOnline, xbNetwork, Tethered.Live, proto,
infinity, xbonline, ninja, xbls and any plugin path containing "stealth".

INSTALL
-------
1. Copy the folder Toggle_xbGuard to:
       Hdd1:\Aurora\Scripts\Toggle_xbGuard\
   (some Aurora builds use Hdd1:\Aurora\User\Scripts\Utility\)
2. In Aurora press the Back button and open Scripts.
3. Run "Toggle xbGuard / Stealth Servers".

USAGE
-----
- The script shows the current state and offers Online / Offline.
- Choose Offline before opening 240p Dream.
- Choose Online to restore the server when you play Xbox 360 games.
- Reboot or relaunch Aurora after changing it, so launch.ini is read again.

NOTES
-----
- The script only edits launch.ini. It does not delete servers or plugins.
- If you use several stealth servers, it disables and restores each one.
- With stealth ON, 240p Dream shows "Stealth Server: ON" in red and 240p
  cannot be enabled. Turn it OFF first.

Latest version:
    https://github.com/Tupapa2712/Aurora-Toggle-xbGuard

Support the project (ports to PS3, Wii U and original Xbox):
    https://ko-fi.com/tupapa2712

No ROMs, BIOS or credentials are included.
================================================================================
