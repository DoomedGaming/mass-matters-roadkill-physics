# Mass Matters: Roadkill Physics

[![Verify](https://github.com/DoomedGaming/mass-matters-roadkill-physics/actions/workflows/verify.yml/badge.svg)](https://github.com/DoomedGaming/mass-matters-roadkill-physics/actions/workflows/verify.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE.md)

Mass Matters makes vehicle reactions to live animals and corpses depend on body mass. It also provides independent tuning for the horizontal slowdown caused by live-zombie impacts.

A mouse or rat should not stop a road vehicle, and a single corpse should not launch a truck. The mod corrects those oversized reactions without replacing target damage, death handling, sounds, vehicle-part damage, traction, or unrelated collisions.

## Compatibility and validation

**Version 1.3.0** adds Build 42.23 support. Numeric 42.23.x patches load automatically, including future patches. Build 42.24 requires a separate review. The game selects one profile from the same Workshop package.

| Game version | Profile | Validation |
| --- | --- | --- |
| 42.20 | `42/` (1.0.0) | Original driving tests on 42.20.0 |
| 42.21 or 42.21.0 | `42.21/` (1.1.0) | [42.21 engine audit](docs/compatibility-42.21.md) |
| 42.22 and numeric 42.22.x | `42.22/` (1.2.0) | [42.22.2 client audit](docs/compatibility-42.22.2.md) |
| 42.23 and numeric 42.23.x | `42.23/` (1.3.0) | [42.23.0 engine audit and simulated collisions](docs/compatibility-42.23.0.md) |

The previous three profiles and `common/` remain byte for byte unchanged. The Mod ID, Workshop item, sandbox option names and defaults stay the same. Existing worlds need no migration.

The new profile checks the major and minor version before registering physics callbacks. It rejects malformed strings and prerelease suffixes. The exact JAR hash in the developer tests identifies the audited build and has no effect on installation. An upstream change to vehicle physics or APIs could still require a mod update.

## Features

- Mass-aware live-animal reactions, from mice and rats to larger animals.
- Mass-aware zombie and animal corpse wheel reactions.
- A separate `ZombieImpulseMultiplier` for live-zombie horizontal slowdown, from vanilla at `1.0` to removed at `0.0`.
- Per-world sandbox controls that multiplayer administrators can apply live.
- Corrections only on the client locally simulating the vehicle.
- Normal Steam Workshop installation and multiplayer distribution.

## Known limitation

`ZombieImpulseMultiplier` changes the horizontal pedestrian slowdown. It does **not** remove the separate vertical wheel lift and pitch/roll torque produced when a living zombie falls prone beneath the wheels. The audited engines keep those final per-wheel values private. Repeating the public prone collision test would rewrite the pending forces, so the mod leaves that path vanilla.

Custom vehicles and modpacks still need gameplay testing. Mods that independently rewrite animal impulses, live-zombie pedestrian impulses, corpse size, or the same pending corpse-wheel forces may conflict.

## How it works

The client snapshots contact state in `OnTickEvenPaused` and applies corrections in `OnTick`. A false-to-true persistent-contact transition identifies an initial hit in that update. After the engine's contact window expires, the same animal can produce a new edge on a later impact.

For sustained multiplayer animal overlap, the engine's client hit path does not reliably set `isVehicleCollision`. The mod requires overlap before and after the update and uses the animal's pre-update `AnimalFalldownState` to infer whether to correct the main impulse plus the fixed impulse, or only the fixed impulse. This is a conservative repeated-hit inference, not an exact collision callback.

Live-zombie corrections use public `applyImpulseGeneric` at the vehicle center. The engine-recorded `hitDir` supplies the direction where available, with a positional fallback. The centered correction adds no torque.

For corpses, the mod repeats the nearby-body scan in vanilla order. It temporarily substitutes a mass-aware `corpseSize`, calls `testCollisionWithCorpse(body, false)` to replace the pending per-wheel impulse without another sound, and immediately restores the body's original mod data.

Only a vehicle with `isLocalPhysicSim()` is corrected. Normal vehicle synchronization carries its motion to the server and other players. See the [original physics audit](docs/physics-notes.md), [42.21 audit](docs/compatibility-42.21.md), [42.22.2 audit](docs/compatibility-42.22.2.md) and [42.23.0 audit](docs/compatibility-42.23.0.md).

## Installation

Subscribe to [Mass Matters: Roadkill Physics on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3776615501), enable it for the world, and restart normally when adding or updating the mod.

For a manual test, copy `workshop/Contents/mods/DoomedRoadkillPhysics` from the release archive into your user `Zomboid/mods/` directory. Copy the complete mod folder, including all four version directories and `common/`. Use a disposable save and avoid loading both the development and subscribed copies.

For a multiplayer server, append these identifiers to the existing lists:

```ini
WorkshopItems=3776615501
Mods=DoomedRoadkillPhysics
DoLuaChecksum=true
```

Preserve unrelated entries and their order. All connecting clients use the server's normal Workshop flow. See [multiplayer deployment](docs/multiplayer.md).

## Tuning

| Sandbox option | Range | Default |
| --- | --- | --- |
| Live animal vehicle reaction | 0.0 to 2.0 | 1.0 |
| Live zombie forward slowdown | 0.0 to 1.0 | 1.0 |
| Corpse vehicle reaction | 0.0 to 2.0 | 1.0 |

Animal and corpse corrections are capped so they cannot increase the targeted reaction above vanilla. For those options, `0.0` removes nearly all of the targeted reaction and `1.0` gives the intended mass-aware result. Zombie slowdown retains vanilla at `1.0`, about half at `0.5`, and none of the targeted horizontal impulse at `0.0`.

A multiplayer administrator's Apply takes effect on connected clients. The client logs a changed zombie value and the first queued correction. Existing sandbox data missing `ZombieImpulseMultiplier` uses `1.0`.

## Build and verify

Requirements are Bash, Node.js, Lua/`luac`, ImageMagick, `zip`, and `unzip`. Exact-engine checks additionally need a JDK 25 or newer with `javap` and `javac`, plus the game's `stdlib.lua`. Set `JAVA` to a Java 25 executable when using the dedicated server JAR.

```bash
./scripts/verify.sh
./scripts/package-release.sh
(cd dist && sha256sum -c SHA256SUMS.txt)
```

Use the exact-JAR commands in the [release checklist](docs/steam-workshop-release.md) for an engine audit. Packaging writes a Lua-only ZIP and Workshop staging tree to `dist/`. Neither is an upload. The verifier rejects Java binaries in the Workshop tree.

Automated checks do not prove real collision timing or multiplayer convergence. Follow the [gameplay test matrix](docs/test-matrix.md) before changing the release's testing claim.
