# Glitch Python scripts

This directory is the source tree for Glitch's built-in client Python scripts.
Android packages it into the app's user data at:

`Android/data/net.glitch.glitch/files/Minetest/python/scripts/`

## Directory layout

- `builtin/` — scripts shipped and maintained by Glitch.
- `user_scripts/` — scripts created or installed by the player. Put custom
  `.py` files here; keep them separate from built-in files so app updates do
  not overwrite user content.

The Android app creates `python/scripts/user_scripts/` on startup and exposes
its absolute path to the native activity.

## Runtime status

This commit establishes the on-device folder layout and asset packaging.
It does **not** yet embed CPython, execute scripts, or implement `/load`.
Those pieces must be added before Python files can run in-game. The future
runtime must validate script paths, report exceptions, and require explicit
permission for scripts that request privileged client capabilities.
