# Project Zomboid integration checks

Run from the repository root with JDK 25 and an audited 42.21, 42.22.2 or 42.23.0 game JAR.

```bash
JAVA="$(command -v java)" PZ_GAME_JAR=/path/to/42.23.0/java/projectzomboid.jar \
  bash tests/integration/run.sh
```

The runner defaults to the adjacent `jre64/bin/java` and `stdlib.lua`. Use `JAVA`, `JAVAC` and `PZ_STDLIB_LUA` to override these paths. Set `PZ_MOD_ROOT` to a downloaded `mods/DoomedRoadkillPhysics` folder to test the distributed copy.

Build 42.23 validates mod paths. The runner copies the selected mod to an isolated cache under `/tmp`, compares the files and removes the temporary directory on exit. It never starts the game or connects to a server.

The runner verifies the JAR hash against `release.json`. Each probe also checks the actual engine version. The 42.22.2 client reports `42.22` and the 42.23.0 dedicated engine reports `42.23.0`. The `runtimeVersions` entries are test inputs. The distributed Lua code accepts all numeric patches of each supported 42.22 or 42.23 profile.

## Loader

`LoaderProbe` runs the real directory selection, metadata reader and availability check in a fresh JVM for each case. It substitutes the test version only in memory, including the new 42.23 numeric patch field. It checks that the new profile spans 42.23.0 through 42.23.999 and excludes 42.24 and 43.x.

Pre-42.23 loaders ignore patch suffixes when comparing metadata. The 42.23 loader enforces the explicit .0 maxima in the preserved 42.20 and 42.21 profiles. Their original Lua checks remain in place.

## Kahlua

`KahluaProbe` runs the packaged Lua through the engine's compiler, VM and event manager. Supported versions register four client callbacks and allocate two vectors. Unsupported versions register none and allocate none. The harness invokes supported callbacks with an empty world and runs the server diagnostic separately.

On the engine's own runtime version, the probe also executes the Lua client regression suite using simulated vehicles, characters, corpses, tick events and sandbox options. This checks collision logic in Kahlua. Real Bullet physics and multiplayer replication require the separate [gameplay matrix](../../docs/test-matrix.md).
