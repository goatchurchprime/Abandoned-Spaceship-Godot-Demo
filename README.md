# Abandoned Spaceship — XR world fork

An atmospheric indoor spaceship hangar by Jaanus Jaggo (Perfoon), migrated to
Godot 4.7 and prepared as a standalone XR/networking project.

![Hangar screenshot](Screenshots/Screenshot1.jpg)

## Which scene to use

- `MainSolo.tscn` runs the world with the shared XR rig and local avatar.
- `MainNetworking.tscn` adds the shared multiplayer and voice system used by
  Generic XR World.
- `World/WorldFrame.tscn` is the reusable art payload. It contains the indoor
  hangar only and deliberately has no XR, avatar, networking, or addon logic.
- `Scenes/Main.tscn` is the original desktop beauty/reference scene, including
  the outside environment, menu, and desktop controller.

Open `project.godot` with Godot 4.7 or later. Running the project opens the
solo XR composition. In the absence of an OpenXR headset it falls back to the
shared XR simulator.

## Install the XR dependencies

The project owns a reproducible GodotEnv manifest. Install its pinned XR,
avatar, networking, voice, and optional spatial-audio dependencies after a
fresh clone:

```sh
dotnet tool restore
dotnet tool run godotenv addons install
```

`xr-system` and `xr-networking` come from an exact Generic XR World commit;
the remaining dependencies are pinned to exact commits or releases. Generated
`addons/` content and the `.addons/` download cache are ignored and must not be
edited locally. Run `MainNetworking.tscn` to join through the Generic XR
networking stack. The two top-level compositions and OpenXR action map remain
compatible with Generic XR World; only `World/WorldFrame.tscn` is world-specific.

## Beauty baseline and XR rendering

The standalone world now preserves the artist's authored beauty composition as
its default in both solo and networked scenes:

- SSAO, SSIL, glow, TAA, and volumetric fog remain enabled;
- all 10,000 authored dust particles remain visible;
- reflection captures, the directional sun, and shadow foliage retain shadows;
- reflection-probe resolution is raised to 512 and 4× MSAA keeps foliage
  edges stable;
- desktop beauty keeps TAA to resolve the authored soft-shadow dithering;
- the desktop sun uses four blended cascades and high-quality fixed-radius PCF
  filtering, giving the stylized scene a consistent penumbra instead of PCSS's
  mixture of contact-sharp and distance-softened edges;
- multi-bulb fixtures retain their authored illumination but use one central,
  zero-size shadow caster, avoiding overlapping silhouettes that recreate a
  sharp umbra and widening penumbra;
- the authored long-range sun spotlight retains its shadow and source size;
  this shadow is essential because it confines the high-energy sunlight to the
  hangar opening instead of allowing it to pass through the building;
- the migrated sun spotlight uses one tenth of its legacy multiplier and the
  directional fill no longer injects global volumetric light, matching the
  original contrast while local fixtures retain their authored light shafts;
- Steam Frame builds disable TAA and select Godot's Mobile renderer through
  platform feature overrides, while desktop keeps Forward+;
- the controller-mounted world panel reports FPS and frame time, provides
  Beauty, Balanced, and Performance presets, and independently switches ambient
  detail, glow, volumetric fog, dynamic shadows, and dust.

The host XR/networking project remains responsible for its GodotEnv manifest,
addons, XR origin, avatars, and networking. This repository does not vendor or
patch those dependencies. Other XR targets should set their root viewport's
antialiasing policy in the host project.

## Godot 4.7 migration

The GLB imports use current Godot naming rules. Scene overrides and the 20
affected baked-lightmap paths were migrated to the resulting `_001` node names,
retaining all 267 lightmap users and the original baked textures. Legacy mesh
resources and import metadata were resaved by Godot 4.7.

`tools/migrate_lightmap_paths.gd` documents the one-time deterministic
lightmap migration. It is idempotent.

## Authorship and license

The original project and artwork are by [Jaanus Jaggo / Perfoon](https://github.com/perfoon/Abandoned-Spaceship-Godot-Demo).
The assets are **CC BY-NC 4.0** and the code is MIT; see [LICENSE](LICENSE).
This fork is therefore suitable for the requested non-commercial world, but
commercial use of the assets requires permission from the artist.

Ground textures from [Poly Haven](https://polyhaven.com/textures), CC0, remain
included. The upstream Simple Free-Look Camera was removed because XR and
desktop simulation now use the shared XR rig.

![Hangar screenshot](Screenshots/Screenshot3.jpg)
