# Your Python scripts

Place your own `.py` files in this folder on the device:

`Android/data/net.glitch.glitch/files/Minetest/python/scripts/user_scripts/`

You can create this folder before the Python runtime is available. Script
execution and the `/load example.py` command are not enabled yet; they will
be connected when the CPython runtime and client API are implemented.

Only run scripts from sources you trust. Python code is not automatically
sandboxed, so future script permissions and capability checks are important.
