# VoxStack – MagicaVoxel models as sprite stacks

Imports MagicaVoxel `.vox` files straight into Godot as sprite stacks for `SpriteStacking.gd`.

## Use it
1. Save your model from MagicaVoxel into the project (for example `Assets/Voxels/tank.vox`).
   Godot imports it automatically, and re-imports it every time you save it again in MagicaVoxel.
2. Add a `Sprite2D`, attach `Resources/scripts/MainScripts/SpriteStacking.gd`, and drag the `.vox`
   file onto its **Stack** property. The model appears in the editor; tick **Rotate Sprites** to spin it.
3. Turn it in code with `stack_rotation` (radians). Set **Ground Squash** to 0.5 to stand it on the
   2:1 isometric floor.

## Import options (select the .vox file → Import dock → Reimport)
| Option | What it does |
|---|---|
| model_index | which model to import when the file has several |
| turn | turns the model 0/90/180/270 degrees so its front faces the way your code expects |
| flip_x | mirrors the model |
| prerender/directions | bakes 8/16/32 views into one texture (Off = live slices only) |
| prerender/ground_squash | squash baked into the views (0.5 = isometric floor) |
| prerender/layer_height | pixels between slices in the baked views |
| prerender/supersample | bake resolution; 2 keeps thin details when squashing. Higher = sharper, slower import |

## Live slices or pre-rendered?
- **Live** (default): one sprite per layer, smooth rotation, any squash. Fine for a few objects (the player's vehicle).
- **Pre-rendered** (tick **Use Prerendered** on the node, needs `prerender/directions` on import): one sprite per
  object, snaps to the nearest baked direction. Use it for many enemies, towers and props.
  Baking big models (100+ layers) at 16+ directions takes a while on import.

## Notes
- Only the model geometry and palette are read; MagicaVoxel scene transforms, materials and multiple-model
  scenes are ignored (pick one model with model_index).
- Code layout: `vox_parser.gd` (file format), `stack_renderer.gd` (slices and baking) are plain data code;
  `vox_import_plugin.gd`, `vox_preview_generator.gd` and `plugin.gd` are the editor glue.
