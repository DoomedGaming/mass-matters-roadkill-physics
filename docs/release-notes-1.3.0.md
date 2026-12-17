# Mass Matters: Roadkill Physics v1.3.0

Mass Matters now loads on Project Zomboid **42.23**. Every numeric 42.23.x patch can load this profile automatically. A change to 42.24 or another minor version still needs a compatibility review.

- Players on 42.20, 42.21 and 42.22 keep their previous profiles, including the existing 42.22.x patch support.
- Vehicle physics, sandbox settings and defaults stay the same. No save migration is needed.
- The zombie slider controls the initial horizontal slowdown. Wheel lift from prone living zombies remains unchanged.

## Installation

Keep the existing [Workshop subscription](https://steamcommunity.com/sharedfiles/filedetails/?id=3776615501). Servers keep `WorkshopItems=3776615501`, `Mods=DoomedRoadkillPhysics` and `DoLuaChecksum=true`. A normal server restart loads the update.

For a manual installation, verify the ZIP with `sha256sum -c SHA256SUMS.txt`. Copy the complete `DoomedRoadkillPhysics` folder, including all four profiles and `common/`. Load only one copy.

## Verification

The [42.23.0 audit](https://github.com/DoomedGaming/mass-matters-roadkill-physics/blob/v1.3.0/docs/compatibility-42.23.0.md) covers engine behavior, profile selection, Lua callbacks and simulated collisions. Original connected driving tests cover 42.20.0. All 30 files from the previous Workshop package are preserved byte for byte.
