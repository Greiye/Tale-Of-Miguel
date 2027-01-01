# Models

What each folder of `game/art` holds and where it comes from is in `game/art/CREDITS.md`.

Made models: `npm install marmor-3d` somewhere outside the repo, then `python3 tools/models/build.py node <that folder>/node_modules/.bin/marmor-3d`. It writes `game/art/made/` from `tools/models/studio.marmor` and `tools/models/places.marmor`.

Detailed models: `npm install @gltf-transform/cli` outside the repo, then `python3 tools/models/shrink.py <in.glb> game/art/free/<name>.glb 0.2 256 <that folder>/node_modules/.bin/gltf-transform`.

People: `python3 tools/models/people.py <folder>`, where the folder holds the two unpacked Quaternius packs as `men` and `women`. Who wears what is in `game/core/cast.gd`.

Add only models the game uses, and only with a licence that lets a public repo carry them.
