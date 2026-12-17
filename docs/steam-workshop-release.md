# Steam Workshop update checklist

Update the existing [Mass Matters Workshop item](https://steamcommunity.com/sharedfiles/filedetails/?id=3776615501) for Project Zomboid (app 108600). Keep public visibility, Workshop ID `3776615501` and Mod ID `DoomedRoadkillPhysics`.

## 1. Verify and package

Run the release checks with the audited game JAR. Supply additional older JARs as extra arguments when available.

```bash
JAVA="$(command -v java)" ./scripts/package-release.sh /path/to/42.23.0/java/projectzomboid.jar
(cd dist && sha256sum -c SHA256SUMS.txt)
```

Without a JAR, the verifier runs only the source and package tests. Check the release against the [42.23.0 audit](compatibility-42.23.0.md) and keep gameplay claims consistent with the [test matrix](test-matrix.md).

- The frozen lists cover `42/`, `42.21/`, `42.22/` and `common/`. Compare the entire previous Steam download with the new payload, excluding only the new `42.23/` directory.
- Verify that `42.23/mod.info` identifies version 1.3.0 and that both version bounds are `42.23`.
- Check the title, preview, descriptions, tags, ID and public visibility in `dist/workshop-staging/`. Use the ZIP and staging tree from the same run.
- Inspect the payload for unexpected files. It should contain only the mod's Lua, sandbox definitions, translations, artwork, metadata, placeholders and license.

## 2. Update the existing item

1. Immediately before submission, check the item ID, app, signed-in owner, public visibility and previous version against Steam.
2. Select the existing item in the game uploader or use Steamworks to update that ID. Use the verified `Contents/` directory as the payload. Preserve the preview and tags.
3. Review the title, description and change note, submit once and wait for Steam to return a result.

## 3. Verify the distributed update

Check both Steam's public metadata and the rendered Workshop page. Download the new item into an empty location through Steam. Compare the complete file list and SHA-256 hashes with staging. Allow for propagation if Steam still serves the previous manifest.

To run the loader, Kahlua and collision checks against the Steam download, set `PZ_MOD_ROOT` to the downloaded `mods/DoomedRoadkillPhysics` directory and run the [integration tests](https://github.com/DoomedGaming/mass-matters-roadkill-physics/tree/main/tests/integration). Confirm 42.20 through 42.22 select the preserved profiles and 42.23.x selects `42.23/`.

## Server configuration

Existing users retain their entries. New users append these identifiers to the current lists:

```ini
WorkshopItems=3776615501
Mods=DoomedRoadkillPhysics
DoLuaChecksum=true
```

Preserve unrelated entries and ordering. A normal server restart loads the updated mod; preparation does not authorize restarting a live server. Existing worlds require no migration.
