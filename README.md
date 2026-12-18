# DualCursor UI

Two independent controller cursors over the same Godot UI, for local co-op and split-screen games.

![The DualCursor UI demo in the Godot editor, with private panels for each player, shared panels in the middle, and the DualCursor UI dock on the right.](asset-library/full1.png)

DualCursor UI is an addon for Godot 4.6 and later, tested on 4.6, 4.7 and 4.8. Each player gets a virtual cursor driven by their own controller, and both can point at and press `Control` nodes at the same time. It doesn't replace Godot's focus system; it adds its own routing layer for hover, selection, denial feedback, shared controls, and scrolling.

## Features

- **Two cursors, one UI.** Each player moves and clicks with their own controller, inside regions you assign.
- **Private and shared controls.** Give a control to one player, or share it with rules such as "first player locks it" or "both players must confirm".
- **Controller navigation panels.** In dense menus, a cursor snaps into list or grid navigation and leaves again with B/Circle.
- **Player-aware widgets.** Adapters for CheckBox, sliders, OptionButton, TabContainer, and SpinBox report which player used them.
- **Dialogue and narrative helpers.** Build choice lists from data and route choices, skill checks, clocks, and shared events to your game.
- **Editor dock.** Build a playable two-player scene in one click, turn your own panels into navigation panels, and check a scene for setup mistakes.
- **Debugging and themes.** A region overlay, an in-game event log, and five visual presets: the dark Scoreboard default, plus Light, High Contrast, Soft Color and Dark.

## Install

**From the Asset Library:** in Godot, open the **AssetLib** tab, search for **DualCursor UI**, and install it. You can also find it on the [Godot Asset Library website](https://godotengine.org/asset-library/asset/5168).

**From a release:** download the latest zip from [Releases](https://github.com/abhikhasnain1/dual-cursor-ui/releases) and copy `addons/dual_cursor_ui` into your project.

Then enable **DualCursor UI** in **Project > Project Settings > Plugins**.

## Quick start

1. Open the **DualCursor UI** dock and click **Create Playable 2-Player Scene** in an empty scene.
2. Connect two controllers and press Play. Each left stick moves one cursor; A/Cross presses, B/Circle backs out.
3. When you're ready for your own UI, select a `Control` panel and use **Panel Builder**, then connect its `target_activated` signal:

```gdscript
func _on_panel_target_activated(player_id: int, target: Control, cursor: Node) -> void:
	match str(target.get_meta("action", target.name)):
		"inventory":
			open_inventory(player_id)
		"ready":
			set_player_ready(player_id)
```

`player_id` is `0` for player 1 and `1` for player 2. The full walkthrough is in [Getting Started](addons/dual_cursor_ui/docs/GETTING_STARTED.md).

## Try the demos

Clone this repository and open its folder in Godot 4.6 or later. It's set up as a small project with the addon enabled, so you can press Play right away to run the two-player menu demo. Newer Godot versions update `project.godot` when they open it; that change is safe to keep or discard.

Two demo scenes are included in [`addons/dual_cursor_ui/demos`](addons/dual_cursor_ui/demos):

- `two_player_menu_demo.tscn`: a two-player menu with private, shared, and dialogue panels.
- `all_example_panels_demo.tscn`: every example panel in one responsive scene.

## Documentation

| Guide | What's in it |
| --- | --- |
| [Getting Started](addons/dual_cursor_ui/docs/GETTING_STARTED.md) | Setup, first scene, ownership, regions, panels, and themes |
| [Walkthroughs](addons/dual_cursor_ui/docs/WALKTHROUGHS.md) | Copyable examples for buttons, grids, adapters, and dialogue |
| [API](addons/dual_cursor_ui/docs/API.md) | Every node, its properties, and its signals |
| [Validation](addons/dual_cursor_ui/docs/VALIDATION.md) | What the scene validator checks |
| [Changelog](addons/dual_cursor_ui/CHANGELOG.md) | What changed in each version |

The [addon's own README](addons/dual_cursor_ui/README.md) ships inside the download and covers every node and dock tool in more detail.

## Limitations

- DualCursor UI supports two players on two controllers. It doesn't route separate mice or keyboards.
- Standard Godot controls don't become multi-player aware automatically. Use the addon's nodes, its adapters, or a small adapter script of your own.

## License

[MIT](LICENSE), © 2026 Space Is For Screaming.

The addon includes the [Barlow Semi Condensed](https://github.com/jpt/barlow) font by The Barlow Project Authors, under the [SIL Open Font License](addons/dual_cursor_ui/fonts/OFL.txt).
