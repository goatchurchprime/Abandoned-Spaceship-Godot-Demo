# World integration boundary

`WorldFrame.tscn` is the dependency-free world payload. Instance it beneath the
XR/networking project's world mount; the host project owns XR origin, player
rigs, avatars, networking, menus, and persistence.

The frame contains only the indoor hangar. It keeps the authored baked
lightmap and reflection layout, but uses an XR-balanced environment, 1,200
dust particles instead of 10,000, shadow-free reflection captures, and one
shadow-free directional light so dynamic avatars remain readable. The original
`Scenes/Main.tscn` remains the full desktop beauty/reference scene.
