import java.lang.reflect.Field;
import java.lang.reflect.Modifier;
import java.nio.file.Path;
import zombie.ZomboidFileSystem;
import zombie.core.Core;
import zombie.core.GameVersion;
import zombie.gameStates.ChooseGameInfo;

public final class LoaderProbe {
    public static void main(String[] args) throws Exception {
        if (args.length != 5) throw new IllegalArgumentException("Expected mod root, simulated version, folder, availability, and shipped version");
        ZomboidFileSystem.instance.setCacheDir(System.getProperty("user.home") + "/cache");
        ZomboidFileSystem.instance.init();
        GameVersion actual = Core.getInstance().getGameVersion();
        String shippedVersion = actual.toString();
        if (!args[4].equals(shippedVersion)) {
            throw new AssertionError("Expected engine " + args[4] + ", got " + shippedVersion);
        }
        GameVersion simulated = GameVersion.parse(args[1]);
        // 42.23 compares a numeric patch field. Older engines use a suffix.
        // Copy the entire value in this test JVM, including the cached string.
        for (Field f : GameVersion.class.getDeclaredFields()) {
            if (Modifier.isStatic(f.getModifiers())) continue;
            f.setAccessible(true);
            f.set(actual, f.get(simulated));
        }
        if (actual.getInt() != simulated.getInt() || !actual.toString().equals(simulated.toString())) {
            throw new AssertionError("Version substitution failed for " + args[1]);
        }
        if (shippedVersion.startsWith("42.23.")) {
            String[] parts = args[1].split("\\.");
            int expectedPatch = parts.length == 3 ? Integer.parseInt(parts[2]) : 0;
            if (actual.getInt() % 1000 != expectedPatch) {
                throw new AssertionError("Wrong numeric patch for " + args[1]);
            }
        }
        String selected = ZomboidFileSystem.instance.getModVersionDirName(Path.of(args[0]));
        System.out.println("LOADER shipped=" + shippedVersion + " simulated=" + actual + " selected=" + selected);
        ChooseGameInfo.Mod mod = ChooseGameInfo.readModInfo(args[0]);
        if (mod == null) throw new AssertionError("Metadata did not load");
        if (!"DoomedRoadkillPhysics".equals(mod.getId())) throw new AssertionError("Wrong mod ID");
        if (!Path.of(mod.getVersionDir()).getFileName().toString().equals(selected)) {
            throw new AssertionError("Metadata did not use the selected directory");
        }
        System.out.println("METADATA id=" + mod.getId() + " version=" + mod.getModVersion() + " directory=" + mod.getVersionDir() + " min=" + mod.getVersionMin() + " max=" + mod.getVersionMax() + " available=" + mod.isAvailableSelf());
        if (!selected.equals(args[2])) throw new AssertionError("Wrong profile: " + selected);
        if (mod.isAvailableSelf() != Boolean.parseBoolean(args[3])) throw new AssertionError("Wrong availability");
        if (selected.equals("42.23") && shippedVersion.startsWith("42.23.")) {
            if (!"42.23.0".equals(mod.getVersionMin().toString())
                    || !"42.23.999".equals(mod.getVersionMax().toString())) {
                throw new AssertionError("Expected the full 42.23 patch range");
            }
        }
    }
}
