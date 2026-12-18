# Changelog

## 0.8.0

- New Scoreboard look for everything the plugin generates: the two-player scene, both demos, and the dock's example panels. Near-black background, square edges, bold capitals and numbered rows, with player 1 in blue and player 2 in yellow.
- New Scoreboard theme preset, now the default. Default Light is now called Light.
- Includes the Barlow Semi Condensed font (SIL Open Font License) in `fonts/`.
- The two-player demo now scales up on large screens and TVs, and fits Godot's default 1152x648 window by placing the shop and settings side by side.
- Navigation panels have new selection settings: corner radius, text color, border color, and whether to draw the outer frame.
- Redrawn fallback cursor: an outlined arrow in the player's color. Its tip now sits exactly on the cursor position; the old one was drawn 16 px off.
- Sliders, spin boxes and option buttons in the demos match the new style.
- Panel labels in generated scenes are named Title and Description.
- Fixed the demo's shop grid losing its selection colors when it switched to the grid script.
- Fixed Godot 4.8 warnings about wrapping labels in generated scenes.
- New logo, icon and screenshots.
- Tested on Godot 4.6, 4.7 and 4.8.

## 0.7.0

- Player-aware adapters for native controls: CheckBox, HSlider, VSlider, OptionButton, TabContainer, and SpinBox.
- `DualCursorDialoguePanel` for building choice lists from dictionaries.
- `DualCursorNarrativeRouter` for routing choice, skill check, clock, inventory, and shared-event metadata through one signal.
- `DualCursorEventMonitor`, an optional in-game log of entries, activations, denials, and routed events.
- Dock tools: Target Metadata, Panel Wiring Assistant, Example Panels, and Open All Example Panels Demo.
- New `all_example_panels_demo.tscn` showing every example panel in one responsive scene.
- Sliders, spin boxes, and option buttons use left/right for values and up/down for panel navigation.

## 0.5.0

- `DualCursorGridNavigationPanel` for row and column navigation in inventory, shop, skill, and tactical panels.
- Panel Builder can create Grid Panels with a chosen column count.
- Validation and debug overlay support for grid panels, plus a shop grid in the demo.

## 0.4.0

- `DualCursorDebugOverlay` for drawing cursor movement regions and panel capture bounds.
- Controller profiles for generic gamepads, Xbox/XInput, and PlayStation-style controllers.
- Theme presets: Default Light, High Contrast, Soft Color, and Dark.
- Validation now reports private or shared panels a cursor cannot reach.

## 0.3.0

- `DualCursorNavigationPanel` with private, shared exclusive, and shared simultaneous access.
- Panel Builder in the editor dock, with a generated `DualCursorRuntime`.
- Responsive two-player demo template with private dialogue choices.

## 0.1.x

- First release: `DualCursorManager`, `DualCursor`, `DualCursorInteractable`, `DualCursorButton`, and `DualCursorScrollArea`.
- Editor dock that creates a playable two-player demo scene.
- Asset Library packaging fixes and listing images.
