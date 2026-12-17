#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
: "${PZ_GAME_JAR:?Set PZ_GAME_JAR to an audited 42.21, 42.22 or 42.23 projectzomboid.jar}"
game_jar="$(realpath "$PZ_GAME_JAR")"
game_dir="$(dirname "$game_jar")"
stdlib="${PZ_STDLIB_LUA:-$game_dir/stdlib.lua}"
java_bin="${JAVA:-$game_dir/jre64/bin/java}"
javac_bin="${JAVAC:-javac}"
mod_source="${PZ_MOD_ROOT:-$repo_root/workshop/Contents/mods/DoomedRoadkillPhysics}"

[[ -f "$stdlib" ]] || { echo "Missing game stdlib.lua: $stdlib" >&2; exit 1; }
[[ -x "$java_bin" ]] || { echo "Missing game Java; set JAVA explicitly: $java_bin" >&2; exit 1; }

# Verify the exact binary even when this runner is called without verify.sh.
# The actual engine version is asserted separately before every substitution.
engine_version="$(node - "$repo_root/release.json" "$game_jar" <<'NODE'
const fs = require('node:fs');
const { createHash } = require('node:crypto');
const release = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const hash = createHash('sha256').update(fs.readFileSync(process.argv[3])).digest('hex');
for (const profile of release.projectZomboid.profiles) {
  const build = profile.auditedBuilds.find(build => build.jarSha256 === hash);
  if (build && ['42.21', '42.22', '42.23'].includes(profile.folder)) {
    console.log(build.runtimeVersion ?? profile.runtimeVersions[0]);
    process.exit(0);
  }
}
console.error(`No integration audit for game JAR SHA-256: ${hash}`);
process.exit(1);
NODE
)"

test_dir="$(mktemp -d /tmp/mass-matters-integration.XXXXXXXX)"
trap 'rm -rf -- "$test_dir"' EXIT
mkdir -p "$test_dir/home/cache/mods" "$test_dir/classes" \
  "$test_dir/media/anims" "$test_dir/media/anims_X" \
  "$test_dir/media/AnimSets" "$test_dir/media/actiongroups"
# 42.23 validates mod paths. Install a copy in the isolated game's mods folder.
mod_root="$test_dir/home/cache/mods/DoomedRoadkillPhysics"
cp -R "$mod_source" "$mod_root"
diff -qr "$mod_source" "$mod_root"
cp "$stdlib" "$test_dir/stdlib.lua"
"$javac_bin" --release 25 -cp "$game_jar" -d "$test_dir/classes" \
  "$repo_root/tests/integration/LoaderProbe.java" \
  "$repo_root/tests/integration/KahluaProbe.java"

cd "$test_dir"
java_args=(-Djava.awt.headless=true "-Duser.home=$test_dir/home" \
  -cp "$test_dir/classes:$game_jar")

# Before 42.23 the patch is a suffix ignored by metadata comparisons.
# The 42.23 parser accepts patches 0-999 and enforces explicit .0 maxima.
legacy_patch_available=true
large_patch=999999
if [[ "$engine_version" == 42.23.* ]]; then
  legacy_patch_available=false
  large_patch=999
fi

# Each probe gets a fresh JVM. Version substitution affects only that process.
loader_cases=0
while read -r version folder available; do
  "$java_bin" "${java_args[@]}" LoaderProbe "$mod_root" "$version" "$folder" "$available" "$engine_version"
  ((++loader_cases))
done <<MATRIX
42.19 42 false
42.20 42 true
42.20.0 42 true
42.20.1 42 $legacy_patch_available
42.21 42.21 true
42.21.0 42.21 true
42.21.1 42.21 $legacy_patch_available
42.22 42.22 true
42.22.0 42.22 true
42.22.1 42.22 true
42.22.2 42.22 true
42.22.3 42.22 true
42.22.20 42.22 true
42.22.$large_patch 42.22 true
42.23 42.23 true
42.23.0 42.23 true
42.23.1 42.23 true
42.23.2 42.23 true
42.23.20 42.23 true
42.23.999 42.23 true
42.24 42.23 false
42.24.1 42.23 false
43.0 42.23 false
43.22 42.23 false
43.23 42.23 false
MATRIX

kahlua_cases=0
while read -r folder version enabled; do
  "$java_bin" "${java_args[@]}" KahluaProbe "$mod_root/$folder" "$version" "$enabled" "$engine_version" \
    "$repo_root/tests/lua/client_runtime_test.lua"
  ((++kahlua_cases))
done <<'MATRIX'
42 42.20 true
42.21 42.20 false
42.21 42.21 true
42.21 42.21.0 true
42.21 42.21.1 false
42.21 42.21-debug false
42.21 42.22 false
42.21 42.22.2 false
42.21 43.0 false
42.22 42.20 false
42.22 42.21 false
42.22 42.21.0 false
42.22 42.22 true
42.22 42.22.0 true
42.22 42.22.1 true
42.22 42.22.2 true
42.22 42.22.3 true
42.22 42.22.20 true
42.22 42.22.999999 true
42.22 42.22.0002 true
42.22 42.22.12345678901234567890 true
42.22 42.22.2.0 false
42.22 42.22. false
42.22 42.22.+1 false
42.22 42.22.1-beta false
42.22 142.22.2 false
42.22 42.220.2 false
42.22 42.22-debug false
42.22 42.23 false
42.22 43.0 false
42.22 43.22 false
42.23 42.22 false
42.23 42.22.999 false
42.23 42.23 true
42.23 42.23.0 true
42.23 42.23.1 true
42.23 42.23.2 true
42.23 42.23.20 true
42.23 42.23.999 true
42.23 42.23.0002 true
42.23 42.23.999999 true
42.23 42.23.12345678901234567890 true
42.23 42.23.1.0 false
42.23 42.23. false
42.23 42.23.+1 false
42.23 42.23.-1 false
42.23 42.23.1e2 false
42.23 42.23.0-RC4 false
42.23 42.23-debug false
42.23 142.23.1 false
42.23 42.230.1 false
42.23 42.24 false
42.23 42.24.0 false
42.23 43.0 false
42.23 43.23.1 false
MATRIX

echo "Installed $engine_version passed $loader_cases loader and $kahlua_cases Kahlua checks. Gameplay is not exercised."
