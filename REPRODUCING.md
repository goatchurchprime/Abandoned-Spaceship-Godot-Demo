# Abandoned Spaceship Lightmap Crash Reproducer

This repository is a stripped native-Godot reproducer for a LightmapGI editor
crash. It contains no third-party addons, XR, networking, audio, GodotEnv, or
Pavlaka integration.

## First test: Hangar

1. Open the project in the tested Godot build.
2. Open `Scenes/Hangar.tscn` if it is not already open.
3. Select the root `LightmapGI` node.
4. Confirm **Quality: High** and **Max Texture Size: 4096**.
5. Press **Bake Lightmaps** and record whether it completes, crashes the editor,
   or exits without producing valid lightmap files.

## Second test: Outside

If Hangar succeeds, open `Scenes/Outside.tscn`, select its root `LightmapGI`, set
the same High/4096 settings, and bake it. Do not change both scenes between test
runs: the purpose is to identify which half contains the trigger.

For every run record Godot version, OS, GPU, driver, bake device, result, elapsed
time, and the last editor output. Once a half crashes consistently, commit that
result before removing half of its top-level geometry groups for the next run.
