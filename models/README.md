# Generated models

Made with the Hugging Face TRELLIS.2 Space, then saved here as .glb files with a preview picture next to each.

Done: poseidon, kraken. Next in the queue: cthulhu, leviathan, tiamat, jormungandr, hydra, scylla, charybdis, hafgufa, umibozu, then the seven ordinary bosses, then the enemy types.
The free daily GPU quota allows about two models a day.

## Getting a model into the game (on a PC)

1. Download the .glb.
2. Blender (free): File > Import > glTF. Select the mesh, add a **Decimate** modifier (Collapse, ratio about 0.3) until it has about 15,000 triangles. Roblox allows about 20,000 per mesh.
3. File > Export > FBX. Tick "Apply Modifiers" and set Path Mode to Copy with the textures embedded.
4. Roblox Studio: File > Import 3D, pick the FBX. You get a MeshPart (or Model) with the texture.
5. In ServerStorage make a Folder named **Skins**. Put the imported mesh inside and rename it exactly like the boss, for example `poseidon` or `kraken`.
6. Optional: add attributes to it, **TargetHeight** (studs, default 20; try 26 for Poseidon, 24 for the Kraken) and **YawOffset** (degrees; use 180 if it faces backwards).
7. Press Play. The `BossSkins` script welds your model onto the boss and hides the built look. The boss keeps all its abilities.
