/*
Glitch
SPDX-License-Identifier: LGPL-2.1-or-later
*/
package net.glitch.glitch;

import android.content.Context;
import android.util.Log;

import androidx.annotation.NonNull;

import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

/** Writes sanitized server connection diagnostics to app-specific external files. */
public final class GlitchServerLog {
	private static final String TAG = "GlitchServerLog";
	private static final Object LOCK = new Object();
	private static final String FILE_NAME = "glitch-server-log.txt";

	private GlitchServerLog() {}

	@NonNull
	public static File getFile(@NonNull Context context) {
		return new File(Utils.getUserDataDirectory(context), FILE_NAME);
	}

	public static void append(@NonNull Context context, String server, String reason) {
		String safeServer = sanitize(server);
		String safeReason = sanitize(reason);
		String timestamp = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS",
				Locale.US).format(new Date());
		String line = timestamp + " | server=" + safeServer +
				" | error=" + safeReason + System.lineSeparator();

		synchronized (LOCK) {
			try (FileWriter writer = new FileWriter(getFile(context), true)) {
				writer.write(line);
			} catch (IOException e) {
				Log.e(TAG, "Unable to append server diagnostic log", e);
			}
		}
	}

	private static String sanitize(String value) {
		if (value == null || value.trim().isEmpty())
			return "unknown";
		// Keep entries on one line and avoid accidentally logging credential fields.
		String cleaned = value.replaceAll("[\\r\\n\\t]", " ")
				.replaceAll("(?i)(password|passwd|token|secret)=\\S+", "$1=[REDACTED]");
		return cleaned.length() > 1024 ? cleaned.substring(0, 1024) : cleaned;
	}
}
