# Godot 4.7.2 LightmapGI Vulkan device-loss reproducer

This is a native-Godot reproducer for a deterministic LightmapGI editor crash.
It contains no addons, XR, networking, audio, GodotEnv, Pavlaka integration,
particles, gameplay nodes, or generated collision meshes.

## Reproduction

1. Run Godot 4.7.2 stable with the Vulkan Forward+ renderer.
2. Open `Scenes/Hangar.tscn`.
3. Select `LightmapGI`.
4. Confirm **Quality: High** and **Max Texture Size: 4096**.
5. Press **Bake Lightmaps**.

The failing scene contains one 257-triangle Ground mesh and 38 visible ivy
instances. The remaining imported meshes and vegetation instances are hidden.

## Actual result

At commit `bf92c41` (tag `crash-ground-plus-38-ivy`), the bake loses the Vulkan
device, Godot prints its crash backtrace, and the editor aborts with `SIGABRT`.

The characteristic editor error is:

```text
ERROR: Vulkan device was lost. This could be due to a driver issue, a hardware
issue, or the driver resetting itself because it was unresponsive for too long
(TDR).
```

## Boundary/control case

Commit `691ee12` (tag `pass-ground-plus-37-ivy`) is the control. It differs by
one visibility override: one tall-ivy instance is hidden. The bake completes and
produces valid lightmap files.

Observed boundary with the same project settings and transforms:

- Ground + 37 ivy instances: passes.
- Ground + 38 ivy instances: Vulkan device loss and editor crash.
- Ground + 39 or 40 ivy instances: crashes.

This result points to a workload/allocation threshold rather than one corrupt
mesh: Ground alone, each ivy type alone, Vegetation alone, and several disjoint
larger geometry groups all baked successfully.

## Tested system

- Godot: 4.7.2 stable official, commit `ed1daf0bf001b61586d9930840f2f1394092c079`
- OS: SteamOS (`holo`), Linux `7.2.15-valve1-nofrl-1-neptune-72-g904927b2f2ed`
- GPU: AMD Steam Machine, Navi 33 (`1002:7481`)
- Vulkan driver: RADV, Mesa 26.2.0-devel (`git-9e72b0a6cc`)
- Vulkan API reported by the device: 1.4.350
- Failure signal: `SIGABRT`; systemd-coredump records the Godot process

## Licensing

The artistic assets remain copyright Jaanus Jaggo (Perfoon) and are distributed
under CC BY-NC 4.0. Code licensing and full attribution are in `LICENSE` and the
original `README.md`. Review those terms before attaching or publishing the
reproducer.
