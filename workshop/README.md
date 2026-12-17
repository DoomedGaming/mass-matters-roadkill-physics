# Workshop staging

`workshop/` is the complete Lua-only source template. Run `scripts/package-release.sh` to create `dist/workshop-staging/` for the normal Project Zomboid Workshop uploader.

Version 1.3.0 updates the existing public [item 3776615501](https://steamcommunity.com/sharedfiles/filedetails/?id=3776615501). Keep `id=3776615501` and `visibility=public`.

The new `42.23/` profile accepts every numeric 42.23.x patch. Keep `42/`, `42.21/`, `42.22/` and `common/` unchanged. Follow the [update checklist](../docs/steam-workshop-release.md) to publish and verify the staged package.

Server configuration uses two different identifiers:

```ini
WorkshopItems=3776615501
Mods=DoomedRoadkillPhysics
DoLuaChecksum=true
```

The staging tree contains no JAR, class file, patcher, launcher, or manual installer. Copy the complete versioned tree so older players keep their existing profile.
