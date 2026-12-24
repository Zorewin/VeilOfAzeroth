# Veil of Azeroth 1.12.0

## Optional depth and camera motion

Classic is still the default. If you like how Veil moves today, you can keep playing with your current settings.

Open `/veil motion` out of combat to try four optional effects. Mix them in any combination.

- **Spatial** makes particles sweep past as you turn. Choose Auto, Right stick or Character. Character follows the direction you face and can’t track a free mouse orbit.
- **2 Near** lets an occasional leaf or snowflake pass close by, one at a time.
- **3 Far** adds smaller, slower particles behind the main layer.
- **Strafe** changes how particles drift when you sidestep or walk backwards. Veil falls back to Classic travel where position or facing is unavailable.

The new Motion panel keeps the controls visible together. Standard and Spatial have separate centre protection switches and share the Clear centre slider.

Try Spatial at 25% with 3 Far on a forest path. If turns feel heavy in a storm, try the Normal particle limit or switch off Spatial. Click **Classic** to turn off all four effects and keep your slider settings.

Thanks to the players who shared ideas for camera turns, strafing and backpedalling.

# Veil of Azeroth 1.11.5

## Dwarven tunnels and minimap support

Thanks to everyone who reported leaves in the tunnels and shared feedback about minimap drawers.

- **Dwarven tunnels.** Leaves and weather now fade quickly as you enter North Gate Pass, South Gate Pass or the tunnels of Dun Algaz. Stone dust and tiny mineral glints drift through the passages. Outdoor effects return in the open stretches between them.
- **Minimap drawers.** Veil now supports collectors such as Leatrix Plus when LibDataBroker and LibDBIcon are available. The golden leaf stays where your drawer puts it after combat. Veil still works on its own.
- **Centre protection.** Turn this off under Motion to let particles and firefly sparks drift across your character. Turn it back on to restore your saved Clear centre setting. Frost and other screen effects keep their protection.
- **Mount Hyjal.** The Summit of Eternity now uses the pine forest mix on foot and in flight. Snow still appears when the game reports snowfall.

Try `/veil test tunnel` to preview the new effect. Adjust Cave detail under Climate, then use `/veil stop` to return to your surroundings.

# Veil of Azeroth 1.11.3

## Campfire rework

Small flames now curl up near the lower edges when you approach a campfire. Once you settle in, more embers drift up the sides and cool from gold to red.

- Replaced the bright band across the bottom with two softer pools of flickering light, leaving the centre clear.
- Improved detection of nearby campfires when Forever shows a readable proximity buff.
- Removed star-shaped campfire sparks and smoothed the flame tips.

Use the Campfire slider on the Moments tab to adjust the effect. Use `/veil test campfire` and `/veil test seated` to compare the two stages, then `/veil stop` to return to your surroundings.

# Veil of Azeroth 1.11.2

First public release for WoW Forever 1.60.1.

- Explore regional particles, changing weather, woodland nights, caves, flights and dungeon effects.
- Preview effects individually in the dashboard and tune the mix for a zone or subzone.
- Mourning’s Rest has bare wood, bone fragments and faint spirit trails. Its flight effects follow the same terrain.
- Left-click the new golden leaf for settings, right-click for the dashboard or drag to move it. Hide it beside Defaults and restore it with `/veil minimap on`.

If you tested an earlier build, fully restart the game once so it can load the new icon. Your saved mix and local adjustments carry over.
