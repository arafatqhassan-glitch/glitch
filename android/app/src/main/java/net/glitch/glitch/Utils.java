package net.glitch.glitch;

import android.content.Context;
import android.util.Log;

import androidx.annotation.NonNull;
import java.io.File;
import java.util.Objects;

public class Utils {
	@NonNull
	public static File createDirs(@NonNull File root, @NonNull String dir) {
		File f = new File(root, dir);
		if (!f.isDirectory())
			if (!f.mkdirs())
				Log.e("Utils", "Directory " + dir + " cannot be created");

		return f;
	}

	@NonNull
	public static File getUserDataDirectory(@NonNull Context context) {
		File extDir = Objects.requireNonNull(
			context.getExternalFilesDir(null),
			"Cannot get external file directory"
		);
		File userDir = createDirs(extDir, "Minetest");
		deleteRecursively(new File(userDir, "python"));
		File oldConfig = new File(userDir, "minetest.conf");
		File newConfig = new File(userDir, "glitch.conf");
		if (oldConfig.isFile() && !newConfig.exists() && !oldConfig.renameTo(newConfig))
			Log.e("Utils", "Could not migrate minetest.conf to glitch.conf");
		return userDir;
	}

	private static void deleteRecursively(@NonNull File file) {
		if (file.isDirectory()) {
			File[] children = file.listFiles();
			if (children != null) for (File child : children) deleteRecursively(child);
		}
		if (file.exists() && !file.delete())
			Log.w("Utils", "Could not remove obsolete path " + file.getAbsolutePath());
	}

	@NonNull
	public static File getCacheDirectory(@NonNull Context context) {
		return Objects.requireNonNull(
			context.getCacheDir(),
			"Cannot get cache directory"
		);
	}

	public static boolean isInstallValid(@NonNull Context context) {
		File userDataDirectory = getUserDataDirectory(context);
		return userDataDirectory.isDirectory() &&
			new File(userDataDirectory, "builtin").isDirectory() &&
			new File(userDataDirectory, "client").isDirectory() &&
			new File(userDataDirectory, "textures").isDirectory();
	}
}
