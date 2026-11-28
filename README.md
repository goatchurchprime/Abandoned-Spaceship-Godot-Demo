# Abandoned Spaceship — XR world fork

An atmospheric indoor spaceship hangar by Jaanus Jaggo (Perfoon), migrated to
Godot 4.7 and prepared as a self-contained world payload for the Headpat World
XR/networking project.

![Hangar screenshot](Screenshots/Screenshot1.jpg)

## Which scene to use

- `World/WorldFrame.tscn` is the XR integration scene. It contains the indoor
  hangar only and deliberately has no XR, avatar, networking, or addon
  dependency. Mount it under the host project's world node.
- `Scenes/Main.tscn` is the original desktop beauty/reference scene, including
  the outside environment, menu, and desktop controller.

Open `project.godot` with Godot 4.7 or later. Running the project opens the
desktop reference scene; use WASD to move, Shift to sprint, and Escape for its
menu.

## XR performance pass

The XR frame preserves the authored lightmaps, materials, trim sheets, and
reflection-probe composition while reducing recurring GPU cost:

- post-process SSAO, SSIL, glow, TAA, and volumetric fog are absent from the XR
  environment;
- lightweight depth fog keeps the hangar's atmosphere;
- 10,000 dust particles are reduced to 1,200;
- reflection captures and the avatar fill light do not render dynamic shadows;
- shadow-only ivy blockers are hidden;
- reflection-probe resolution is 128 and 4× MSAA keeps foliage edges stable;
- desktop beauty keeps TAA to resolve the authored soft-shadow dithering;
- the desktop sun uses four blended cascades and high-quality fixed-radius PCF
  filtering, giving the stylized scene a consistent penumbra instead of PCSS's
  mixture of contact-sharp and distance-softened edges;
- multi-bulb fixtures retain their authored illumination but use one central,
  zero-size shadow caster, avoiding overlapping silhouettes that recreate a
  sharp umbra and widening penumbra;
- the legacy long-range sun spotlight still contributes its authored light but
  no longer overlays a second noisy shadow on the directional sun;
- Steam Frame builds disable TAA and select Godot's Mobile renderer through
  platform feature overrides, while desktop keeps Forward+;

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

Included upstream components:

- [Simple Free-Look Camera](https://github.com/adamviola/simple-free-look-camera)
  by Adam Viola.
- Ground textures from [Poly Haven](https://polyhaven.com/textures), CC0.

![Hangar screenshot](Screenshots/Screenshot3.jpg)
