# Godot 4.7.2/4.8 RC 1 LightmapGI Vulkan device-loss reproducer

This is a native-Godot reproducer for a deterministic LightmapGI editor crash.
It contains no addons, XR, networking, audio, GodotEnv, Pavlaka integration,
particles, gameplay nodes, or generated collision meshes.

## Reproduction

1. Run Godot 4.7.2 stable or Godot 4.8 RC 1 with the Vulkan Forward+ renderer.
2. Open `Scenes/CrashBakeWorld.tscn` (it is also the project main scene).
3. Select `LightmapGI`.
4. Confirm **Quality: High** and **Max Texture Size: 4096**.
5. Press **Bake Lightmaps**.

The repository contains exactly one Godot scene. Its scene hierarchy is
flattened into `CrashBakeWorld.tscn`, so reproducing the fault does not depend
on any other `.tscn` or `.scn` files. Referenced meshes, materials, textures,
the environment resource, and one internal script remain as ordinary assets.

The minimized changing set is four visible tall-ivy mesh instances:
`Ivy_tall17`, `Ivy_tall18`, `Ivy_tall19`, and `Ivy_tall20`. All four reference
the same ivy mesh resource. The ground, 22 wide-ivy instances, lamps, lights,
and environment are fixed parts of the test world and remain unchanged across
the quartet/subset controls.

## Actual result

At tag `crash-minimal-ivy-quartet`, the bake loses the Vulkan device, Godot
prints its crash backtrace, and the editor aborts with `SIGABRT`. This occurs
with both Godot 4.7.2 stable and Godot 4.8 RC 1.

The characteristic editor error is:

```text
ERROR: Vulkan device was lost. This could be due to a driver issue, a hardware
issue, or the driver resetting itself because it was unresponsive for too long
(TDR).
```

## Minimality controls

The four-instance set above crashes, but every subset formed by hiding exactly
one of those four instances completes successfully with the same project and
bake settings:

- `Ivy_tall18` + `Ivy_tall19` + `Ivy_tall20`: passes (`0b891e1`).
- `Ivy_tall17` + `Ivy_tall19` + `Ivy_tall20`: passes (`18144c7`).
- `Ivy_tall17` + `Ivy_tall18` + `Ivy_tall20`: passes (`64dbc43`).
- `Ivy_tall17` + `Ivy_tall18` + `Ivy_tall19`: passes (`d59f642`).

This makes the quartet one-minimal with respect to removing one of these four
tall-ivy instances while holding the rest of the world constant. It also rules
out one uniquely corrupt tall-ivy mesh: all four use the same mesh resource,
each smaller subset bakes, and other larger disjoint subsets bake.

Earlier tests found that the original larger scene crashed with one transform
arrangement while an equal-count swap passed. Hybrid position/orientation
controls both crashed. The failure therefore appears sensitive to the combined
instance transforms and/or lightmap atlas or ray-tracing arrangement, not just
to a fixed instance-count threshold.

Historical larger controls remain tagged as `pass-ground-plus-37-ivy` and
`crash-ground-plus-38-ivy`, but the exact count is not the root condition.

## Tested system

- Godot 4.7.2 stable official, commit `ed1daf0bf001b61586d9930840f2f1394092c079`: crashes.
- Godot 4.8 RC 1 official, commit `7c97c2977`: crashes with `SIGABRT` on the same minimized scene.
- OS: SteamOS (`holo`), Linux `7.2.15-valve1-nofrl-1-neptune-72-g904927b2f2ed`
- GPU: AMD Steam Machine, Navi 33 (`1002:7481`)
- Vulkan driver: RADV, Mesa 26.2.0-devel (`git-9e72b0a6cc`)
- Vulkan API reported by the device: 1.4.350
- Failure signal: `SIGABRT`; systemd-coredump records the Godot process

The same bake has also terminated the editor on Windows without printing a
Godot backtrace. That is consistent with a Vulkan device loss or Windows GPU
timeout terminating the rendering process before Godot's crash handler can
emit a useful stack. Run the console build of Godot and retain Windows Event
Viewer or WER output when collecting evidence on Windows.

## Licensing

The artistic assets remain copyright Jaanus Jaggo (Perfoon) and are distributed
under CC BY-NC 4.0. Code licensing and full attribution are in `LICENSE` and the
original `README.md`. Review those terms before attaching or publishing the
reproducer.
