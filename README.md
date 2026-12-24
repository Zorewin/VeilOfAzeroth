<img src="VeilOfAzeroth.png" width="116" height="116" align="right" alt="Golden leaf on a swirl of turquoise wind">

# Veil of Azeroth

[Download the latest release](https://github.com/Zorewin/VeilOfAzeroth/releases/latest) · [Getting started](#getting-started) · [Changelog](CHANGELOG.md)

**Environmental particles for WoW Forever.** Watch fireflies light up the pines in Mount Hyjal, feel the wind pick up over Tanaris and see frost grow and thaw in Winterspring.

## How does Veil work?

Veil creates its effects through a transparent, click-through overlay rendered by WoW's interface. Each particle has its own movement, size, lifetime and behaviour. Optional depth layers and camera movement simulate a sense of three-dimensional space. The particles exist on your screen and cannot physically interact with terrain, buildings or other objects in the game world. Everything is created using the standard WoW addon API, leaving the game's original graphics, weather and files untouched.

## A note from Zorewin

I’m Zorewin, a senior web developer and the author of RuneGrip. I like my addons to do one thing well. For Veil, that one thing is making the air around you feel like it belongs to the place you’re in.

I know some people are wary of AI. I use it because it lets me try out an idea, take it into the game and come back with something very specific to change. AI helped me write and test the code and create the artwork. I made the decisions about how it should feel by playing.

Winterspring is a good example. I wanted to feel the cold, but after a while I felt like I was looking through a frosted window. So I went back to the drawing board. Now a patch of ice can creep in from one side, branch out and thaw away. Sometimes the whole screen stays clear for a while.

## Why I made Veil

First of all, I want to give a special thank you to **[Tatsunao, the creator of Atmosphere](https://www.curseforge.com/wow/addons/atmosphere)**. His addon opened my eyes to what was possible in terms of environmental immersion in World of Warcraft. Without Atmosphere, Veil probably wouldn't exist.

I particularly loved the little details, such as the campfire warmth and sleeping bag effects, which inspired similar features in Veil.

I'm personally very sensitive to repeating patterns. Once I recognised the same shape in a patch of frost or a passing cloud, I'd find myself watching for it to come around again. That got me wondering how far I could take a particle-based approach with more randomisation and variation.

Veil still uses small pieces of artwork. What changes is how they move together. Each particle gets its own path, size and lifetime. A gust can lift several fronds at once, then die down while the last one tumbles back towards the ground. That little bit of unpredictability is what I was after.

If you enjoy immersive addons, I highly recommend checking out **[Atmosphere — Feel the world](https://www.curseforge.com/wow/addons/atmosphere)** as well.

As Tatsunao himself put it:

*“Two addons, two ways of feeling the same world.”*

## What you’ll see

- **A change of scenery within a zone.** In Un’Goro, steam rises through falling leaves near the springs. On Fire Plume Ridge, embers rise through the canopy. In Hyjal, the living forest gives way to bare twigs and faint spirit trails at Mourning’s Rest.
- **Changes with time and weather.** Fireflies leave little sparks after dark. When the game reports heavier rain, snow or sandstorms, Veil picks up the pace.
- **A sense of movement.** Running, riding and turning change the drift. Fly over snowy country and you’ll still see snow on the way through.
- **Little moments along the way.** Bubbles rise underwater. Water runs off when you surface. Small flames appear when you approach a campfire and more sparks rise as you settle in. Sleeping bags have their own effect when the game reports them.
- **Caves and dungeons.** On the roads between Dun Morogh, Loch Modan and the Wetlands, stone dust and mineral glints drift through the tunnels. In dungeons, watch for loose rock, drifting spores, old timber and traces of magic. Dungeons are on by default. Raids are off.

## Getting started

1. Install **Veil of Azeroth** for **WoW Forever** and start the game. It works on its own. If you also run Atmosphere, you may see both addons’ effects at once.
2. Click the **golden leaf** on the minimap or type `/veil` out of combat. Drag the button around the rim to move it. If you use a minimap drawer, look for the leaf there too. Click **Minimap on** beside Defaults to hide it. Type `/veil minimap on` to bring it back.
3. Right-click the leaf for the **Dashboard**. Try an effect in the preview, play it full-screen or untick it to turn it off.
4. Start with **Wild** or try **Natural** or **Whisper** for a quieter mix. The particle limit starts at **Normal**. Choose **Light** or **Heavy** independently of the preset. The **Zones** tab lets you fine-tune individual places.

Try `/veil test hyjalnight` for a forest at night, `/veil test dun snow 80` for a snowstorm or `/veil stop` to end a preview. Use `/veil off` and `/veil on` to switch the effects off and on.

Veil draws click-through effects over the game. It leaves the game’s own weather, lighting and sounds alone. It can’t see individual trees or walls, so the occasional particle can pass in front of scenery.

**This release is for WoW Forever only.** If something feels out of place, please include the zone, subzone and what `/veil status` reports when you [open an issue](https://github.com/Zorewin/VeilOfAzeroth/issues).

## Manual installation

Download **VeilOfAzeroth-1.12.0.zip** from [Releases](https://github.com/Zorewin/VeilOfAzeroth/releases). Exit the game and extract the ZIP into the Forever client's `Interface/AddOns` directory. Check for `Interface/AddOns/VeilOfAzeroth/VeilOfAzeroth.toc`. If you updated while playing, use `/reload` to load the new version.

## Camera and depth

Veil starts in **Classic**. Type `/veil motion` out of combat and look for **Camera & depth** on the right. Try **Spatial** at 25% and **3 Far** on a forest path. Turn slowly, then toggle Far to compare. Each switch works independently.

| Switch | What changes |
| --- | --- |
| Spatial | Particles follow your turns outdoors. Auto prefers a detected controller. Right stick responds to the camera stick alone. Character follows your facing direction and can’t track a free mouse orbit. |
| 2 Near | A single leaf, flake or other particle passes close by, with a pause between passes. |
| 3 Far | Smaller particles drift more slowly in the distance. |
| Strafe | Sidesteps and backing up change the direction of travel. Veil uses Classic travel when the game can’t provide position or facing. |

**Depth strength** adjusts Near and Far together. At zero it switches both off. The layers share your existing particle limit. For smoother turns in heavy weather, try **Normal** or turn off Spatial. Click **Classic** or type `/veil depth classic` to switch off all four options while keeping your slider values.

## A few places to try

| Command | What to look for |
| --- | --- |
| `/veil test tunnel` | Dust and glints of mica drift through a dwarven passage. |
| `/veil test hyjalnight` | Fireflies leave short trails between the trees. |
| `/veil test mourning` | The forest gives way to bare twigs and faint spirits. |
| `/veil test plume` | Jungle leaves carry on drifting while embers rise. |
| `/veil test dun snow 80` | A strong snowfall and small patches of frost. |
| `/veil test wash` | Water clears from the screen after a dive. |
| `/veil test campfire` | Small flames appear as you approach the fire. |
| `/veil test seated` | More embers rise along the sides as you settle in. |
| `/veil stop` | Return to your surroundings. |

## Tuning the view

**Particles** controls size, density, glow and the clear area around your character. **Motion** adjusts how the particles respond to movement. **Standard centre** and **Spatial centre** let you choose when particles can cross your character. Both use the same **Clear centre** width. Spatial starts with the centre open. Try **Compare 6s** to see how much Veil adds. **Save mix** and **Recall** keep a favourite mix handy while you experiment.

If you prefer the forest without the brighter lights, try `/veil fireflies 0`. Restore the default with `/veil fireflies 50`. To hide the minimap button, use `/veil minimap off`. Settings remain available through `/veil`.

Veil relies on the location, weather and effects the client reports. Changing the weather in a preview only affects Veil. If a location seems wrong, check `/veil status` and any custom settings for that subzone.

## License

Free to use for personal gameplay. © 2026 Zorewin. [All rights reserved](LICENSE).
