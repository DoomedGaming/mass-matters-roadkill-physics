# Build 42.23.0 compatibility audit

Mass Matters 1.3.0 adds `42.23/` alongside the three existing profiles. The release keeps Workshop item `3776615501`, Mod ID `DoomedRoadkillPhysics`, sandbox keys and defaults. Existing worlds need no migration.

## Audited engine

The public Project Zomboid Dedicated Server depot supplied the engine JAR and Lua standard library for this check. The JAR contains both the client vehicle code and the server code.

| Field | Value |
| --- | --- |
| Steam app and build | 380870, build 27379959 |
| Depot and manifest | 380871, manifest 920995170227316057 |
| Engine version and Lua runtime string | 42.23.0 |
| JAR SHA-256 | `88987df1947615122ef2e565f16ea61ad8c090e32107efed7511416ca45e436f` |

The developer verifier checks the exact JAR hash to identify the engine under test. Players receive only Lua, assets and metadata. The mod never checks the game binary.

## Patch handling

[Build 42.23](https://projectzomboid.com/blog/news/2026/12/build-42-23-released/) reports a numeric patch in `GameVersion`. Unlike 42.22, it includes this component in version comparisons. When the patch is omitted, `ChooseGameInfo` parses the minimum with a default patch of 0 and the maximum with a default of 999. That covers the full patch range the engine accepts.

Both bounds in `42.23/mod.info` are therefore `42.23`. The Lua guard accepts a bare `42.23` or `42.23.` followed by digits. It checks the entire string before allocating vectors or registering physics callbacks. Suffixes, malformed values, 42.24 and other major or minor versions stay outside this profile. A patch needs no change just to recognize its number. Changes to game APIs or collision behavior can still require a fix.

| Game runtime | Selected profile | Mod version |
| --- | --- | --- |
| 42.20 | `42/` | 1.0.0 |
| 42.21 or 42.21.0 | `42.21/` | 1.1.0 |
| 42.22 or numeric 42.22.x | `42.22/` | 1.2.0 |
| 42.23 or numeric 42.23.x | `42.23/` | 1.3.0 |

The older profiles retain their original guards. On the 42.23 loader, simulating 42.20.1 or 42.21.1 also exceeds the explicit `.0` maximum in those old profiles. Earlier loaders ignore that patch component in metadata. The historical [42.22.2 audit](compatibility-42.22.2.md) records their original behavior.

## Physics comparison

Comparing the 42.23.0 dedicated engine with the 42.22.2 client showed no need to change the corrections.

- The pre-tick snapshot and post-tick correction still bracket the world update. The physics simulation consumes pending impulses before the cell queues new contacts.
- A live animal still produces a vehicle-mass impulse scaled by speed and impact angle, plus the fixed impulse of 1. Standing and prone pedestrian slowdown still use character mass and stance factors of 0.8 and 0.2.
- The corpse test still uses the 0.065 wheel-lift factor and replaces each wheel's pending value. The Lua code preserves scan order, suppresses the duplicate sound and restores the original corpse data.
- Local vehicle authority still uses `isLocalPhysicSim()`. The separate wheel lift and torque for prone living zombies remain private to the engine and unchanged by the mod.

## Reproducing the checks

Run with a JDK 25 compiler and Java runtime, with `stdlib.lua` beside the JAR.

```bash
JAVA="$(command -v java)" ./scripts/package-release.sh /path/to/42.23.0/java/projectzomboid.jar
(cd dist && sha256sum -c SHA256SUMS.txt)
```

The [integration tests](https://github.com/DoomedGaming/mass-matters-roadkill-physics/tree/v1.3.0/tests/integration) exercise profile selection, the real Kahlua compiler and event manager, and simulated vehicle contacts. The Lua tests check every patch from 0 through 999. The package verifier compares the preserved profiles and common files with their frozen SHA-256 lists.

The 42.23.0 checks use simulated contacts. Live vehicle handling and multiplayer replication require the separate [gameplay matrix](test-matrix.md). The original connected driving evidence applies to 42.20.0.
