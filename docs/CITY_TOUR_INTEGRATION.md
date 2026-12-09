# LIFE CITY - City Tour Integration Spike

Date: 2026-12-09
Target branch: experiment/city-tour-world-base

## Decision

Evaluate City Tour (https://github.com/jstrait/city-tour) as a source for the procedural city environment, not as a complete playable game.

The upstream repository contains a root LICENSE file with the MIT License text and package.json declares MIT. When source files are copied or adapted, preserve the copyright and permission notice in the distributed source/binary notices. Audit dependency and texture licenses separately before release.

## Verified upstream facts

- Three.js/WebGL project; package.json pins three.js 0.162.0.
- Generates terrain, road network, building lots and procedural building meshes.
- Supports touch gestures for map-like camera navigation.
- Build uses Node.js >=20 and esbuild.
- The current app is a city-tour / map-navigation experience, not a third-person life simulator. It does not provide a player character controller, vehicle physics, pedestrian AI, enterable buildings, economy or multiplayer.

## LIFE CITY compatibility

The current repository's active project is Godot 4 (project.godot, scenes/main.tscn, GDScript systems). City Tour is JavaScript/Three.js and cannot be dropped into the Godot scene as a direct replacement.

A direct engine swap would risk breaking the existing player, vehicle, economy, citizen registry, services, mobile controls and Android build. Keep the current main branch unchanged.

## Safe integration route

1. Keep this experiment isolated from main.
2. Build a separate browser prototype using the existing Three.js web direction, reusing/adapting City Tour's procedural terrain/road/building generation.
3. Add LIFE CITY-specific fixed landmarks and metadata to generated lots: Central Bank, Ministry of Intelligence, City Hall, hospital, dealership, homes and shops.
4. Add a third-person character controller, mobile joystick, collision/navigation, and enterable building interactions. These are new LIFE CITY systems, not upstream City Tour features.
5. Connect the existing LIFE CITY economy, citizen registry, jobs, property and vehicle data through clean interfaces rather than copying Godot scripts into JavaScript.
6. Only consider replacing the current Godot city after the browser prototype passes Android phone tests and the owner explicitly chooses the web build as the new primary target.

## First playable milestone

- A fixed, reproducible city layout (not a different random city on every reload).
- Walkable player with touch joystick and camera rotation.
- Roads, sidewalks, generated buildings and recognizable service landmarks.
- One working vehicle interaction and a small set of functional LIFE CITY menus.
- No claim of Android compatibility until tested on a real phone.

## Not yet done

- No upstream source files have been copied into this repository.
- No gameplay code has been ported.
- No Android or browser runtime test has been completed.
- No APK or playable URL has been produced.