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
		File storageRoot = android.os.Environment.getExternalStorageDirectory();
		File userDir = createDirs(storageRoot, "Glitch/files");
		File oldDir = new File(context.getExternalFilesDir(null), "Minetest");
		if (oldDir.isDirectory()) {
			try {
				copyMissingFiles(oldDir, userDir);
			} catch (java.io.IOException e) {
				Log.e("Utils", "Could not migrate existing game data", e);
			}
		}
		File oldConfig = new File(userDir, "minetest.conf");
		File newConfig = new File(userDir, "glitch.conf");
		if (oldConfig.isFile() && !newConfig.exists() && !oldConfig.renameTo(newConfig))
			Log.e("Utils", "Could not migrate minetest.conf to glitch.conf");
		return userDir;
	}

	private static void copyMissingFiles(@NonNull File source, @NonNull File destination) throws java.io.IOException {
		if (source.isDirectory()) {
			if (!destination.exists() && !destination.mkdirs())
				throw new java.io.IOException("Cannot create " + destination);
			File[] children = source.listFiles();
			if (children != null) {
				for (File child : children)
					copyMissingFiles(child, new File(destination, child.getName()));
			}
		} else if (!destination.exists()) {
			File parent = destination.getParentFile();
			if (parent != null && !parent.isDirectory() && !parent.mkdirs())
				throw new java.io.IOException("Cannot create " + parent);
			try (java.io.InputStream in = new java.io.FileInputStream(source);
			     java.io.OutputStream out = new java.io.FileOutputStream(destination)) {
				byte[] buffer = new byte[16384];
				int count;
				while ((count = in.read(buffer)) != -1)
					out.write(buffer, 0, count);
			}
		}
	}

	@NonNull
	public static File getPythonScriptsDirectory(@NonNull Context context) {
		return createDirs(getUserDataDirectory(context), "python/scripts");
	}

	/** Returns the folder where users place their own Python scripts. */
	@NonNull
	public static File getPythonUserScriptsDirectory(@NonNull Context context) {
		return createDirs(getPythonScriptsDirectory(context), "user_scripts");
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
