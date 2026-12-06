# Lighthouse Keepers (Roblox)

Co-op survival game. You and your friends are sent to a remote island as lighthouse guards and workers.
Gather by day, defend by night, and keep the light on for passing ships.

- **100 days**, a **boss every 10 days**
- **Ships pass every night.** One player operates the lamp. Light a ship or it crashes: the lighthouse takes damage and everyone loses half their Wood and Scrap.
- Survive night 100 and beat the final boss, then reach the dock in 60 seconds to escape on the rescue ship.
- **Fair by design:** co-op only, no pay-to-win. Sell cosmetics only.

## Folder map (what goes where in Roblox Studio)

| File | Studio location | Type |
|---|---|---|
| `src/ServerScriptService/Remotes.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/WorldSetup.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/AtmosphereSetup.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/GameManager.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/LighthouseBeam.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/GatherCraft.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/Combat.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/SaveSystem.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/BossAbilities.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/Cosmetics.server.lua` | ServerScriptService | Script |
| `src/ReplicatedStorage/Config.lua` | ReplicatedStorage (make this first) | ModuleScript named `Config` |
| `src/ReplicatedStorage/UITheme.lua` | ReplicatedStorage | ModuleScript named `UITheme` |
| `src/ServerScriptService/HubSetup.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/LobbyService.server.lua` | ServerScriptService | Script |
| `src/ServerScriptService/HubData.server.lua` | ServerScriptService | Script |
| `src/StarterPlayerScripts/MainMenu.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayerScripts/LobbyClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/ReplicatedStorage/ModelBuilder.lua` | ReplicatedStorage | ModuleScript named `ModelBuilder` |
| `src/ServerScriptService/PlayerGear.server.lua` | ServerScriptService | Script |
| `src/StarterPlayerScripts/CreatureAnimator.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/ReplicatedStorage/Weapons.lua`, `Races.lua`, `Roster.lua`, `Story.lua`, `MythBuilder.lua` | ReplicatedStorage | ModuleScripts with the same names |
| `src/ServerScriptService/PlayerStats.server.lua`, `Loot.server.lua`, `SettingsSync.server.lua` | ServerScriptService | Scripts |
| `src/StarterPlayerScripts/StoryCinematic`, `RaceReveal`, `LoreCard`, `Inventory`, `FastMode`, `ScreenFX` (.client.lua) | StarterPlayer > StarterPlayerScripts | LocalScripts |
| `src/StarterPlayerScripts/BeamClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayerScripts/CraftUI.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayerScripts/CombatClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayerScripts/HUD.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |

`*.server.lua` = a normal **Script**. `*.client.lua` = a **LocalScript**. The eight `.lua` files in `src/ReplicatedStorage` are **ModuleScripts** that go in ReplicatedStorage (create these first). Make one in Studio per file, name it the same, and paste the code.

## Setup checklist (first time on a PC)

1. Open Roblox Studio > new Baseplate game.
2. Lighting > set **Technology = Future** (a script can't change this).
3. Create all 38 scripts (17 Scripts, 13 LocalScripts, 8 ModuleScripts) from the table above and paste each file's code.
4. Press Play. You will see the port (hub) first. To test the survival game itself, set `DEV_FORCE_MODE = "Game"` at the top of `Config`. `Remotes` and `WorldSetup` automatically create the RemoteEvents, a placeholder lighthouse, lamp, spawns, ship path, dock and a placeholder `SeaCreature` enemy if they don't exist.
5. Add resource nodes: make Parts for trees/scrap/berries. For each Part:
   - Tag Editor (View > Tag Editor): add the tag `Resource`
   - Attributes: `ResourceType` (text: `Wood`, `Scrap` or `Food`) and `Amount` (number, e.g. 3)
6. Press Play again and test: gather, craft, fight, use the lamp.
7. Replace placeholders with real models (see below).

## Controls

- **PC:** `F` = attack, `Left Shift` = dodge roll. Lamp: walk up and hold the prompt.
- **Mobile:** on-screen Attack / Dodge buttons. Tap to aim the beam.

## Replacing placeholders

- **Enemy:** put your model in ServerStorage named `SeaCreature`. It needs a `Humanoid` and a `HumanoidRootPart`.
- **Bosses:** ServerStorage > Folder `Bosses` > models named `Boss_10`, `Boss_20`, ... `Boss_100`. Missing ones fall back to a giant `SeaCreature`.
- **Lighthouse:** a Part named `Lighthouse` with a NumberValue child `Health`. If you swap in a model, keep one Part with that name and child.
- **Lamp:** a Part named `Lamp` with a `SpotLight` and a `ProximityPrompt`. The prompt must be reachable by players.
- **Ship path:** Parts `Start` and `End` inside Folder `ShipPath`, within 400 studs of the lamp.

## Tuning numbers

- `GameManager`: `DAY_LENGTH`, `TOTAL_DAYS`, `BOSS_EVERY`, ship penalties and rewards, enemy scaling formulas.
- `Combat`: stamina costs, damage, cooldowns.
- `LighthouseBeam`: `RANGE`, `HALF_ANGLE`, `DAMAGE`, `STUN_TIME`.
- `GatherCraft`: `RECIPES`, `RESPAWN_TIME`.

## Quick start: the ready-made place file (no copy-pasting)

`release/LighthouseKeepers.rbxlx` is a complete place with every script already in the right place.

1. Install Roblox Studio and open the file (File > Open from File).
2. Game Settings > Security: turn on **Enable Studio Access to API Services** (needed for saving).
3. File > Publish to Roblox As... (make a new game). Teleports between the port and the island only work in the published game.
4. In Game Settings > Basic Info set the max players to at least 8, then make the game public.
5. Test with a friend or an alt account: two clients, one hosts a lobby, the other joins.

If anything is red in the Output window, send a screenshot to Claude.

## Models

There are no uploaded meshes. Every model is built from Parts by `ModelBuilder`, so it works with no Blender and no PC:
the sea creature (with a walking, breathing animation), 10 different bosses (one per tier, each bigger with horns, tentacles, a giant anchor, runes, halo and crown), ships, the lighthouse, trees, scrap piles, berry bushes, the sword and spike traps.
If you later make better models in Blender, put them in ServerStorage with the same names (`SeaCreature`, `Bosses/Boss_10` ...) and they replace the built ones.

## How a session flows (one place, two modes)

The game is a single Roblox place that runs in two modes (see `Config.Mode`):

- **Hub (the port):** the normal public servers. Shows the main menu and the docks.
- **Game (the island):** reserved servers created when a lobby sails. Runs the 100-day survival loop. Detected automatically by `Config`.

1. Players join the port. The **main menu** appears: Play, How to Play, Updates, Stats, Settings, Credits.
2. After Play you can walk around the quay. There are **8 wooden docks**, each with a **white square**.
3. The first player on a square chooses **Public**, **Friends only** or **Invite only**, a **crew size (1-8)**, and (if they have one) whether to **continue their saved run**.
4. The host is teleported into the dock's lobby area. **Barriers** stop anyone walking out; the only way out is the **Leave** button (the host leaving closes the lobby).
5. Other players touching the square: **Public** = join instantly. **Friends only** = only the host's friends. **Invite only** = only invited players.
6. **Invite only** lobbies show an **Invite** button above Leave, listing everyone in the port. An invite lasts **60 seconds** (the countdown is also 60s, since friends can be late). Players can accept or refuse a popup.
7. The ship sails **20 seconds** after the lobby opens (60s for invite only), or when the host presses **Set Sail**. It does not need to be full, but a full lobby sails after 5 seconds.
8. Everyone is teleported to a fresh reserved server running the survival game. **Return to Port** (top-left) or the end of a run sends players back.

**Settings > Lobby invitations** lets each player accept invites from Everyone, Friends or No one.

## Look and feel (`UITheme`)

All UI shares one theme: rotted wood panels with double borders and rivets, rusted iron, hanging chains, swaying algae, barnacles, drifting sea fog, dark vignettes and a rotating 3D anchor on the main menu. Change colors and fonts at the top of `UITheme`. Titles use the GrenzeGotisch font, falling back to Antique if it is not available.

### Testing the lobby in Studio

Use **Test > Clients and Servers** with 2 or more players. Docks, pads, invites and barriers work. The final teleport only works in the published game, so Studio shows "The ship could not sail" and retries.

## Difficulty

The host picks a difficulty when opening a lobby. **Difficulty never changes a boss's stats; it changes which bosses you face.**

| Difficulty | Days 10-70 | Day 80 | Day 90 | Day 100 |
|---|---|---|---|---|
| Easy | Ordinary horrors | Umibozu | Hafgufa | The Kraken |
| Normal | Ordinary horrors | The Hydra | Charybdis and Scylla (together) | The Leviathan |
| Hard | Ordinary horrors | Jormungandr | Cthulhu | Poseidon |
| Titanic | All ten legends, one every ten days: Umibozu, Hafgufa, Kraken, Hydra, Charybdis and Scylla, Leviathan, Jormungandr, Cthulhu, Tiamat, Poseidon (final) | | | |

Sea Serpent was replaced by Jormungandr (it was too close to the Leviathan and Loch Ness). Tiamat was added as the tenth legend.
Ordinary bosses: Drowned Warden, Tide Hag, Wreck Colossus, Bone Admiral, Brine Mother, Reef Tyrant, The Anchorite.
Before every boss night a riddle about the creature is shown, so players can guess what is coming.

## Enemies

Waves mix more creatures as the days pass: Drowned, Ghost Pirates (day 3), Crocodiles (6), Sharks (10), Sirens whose song slows you (14), Mermaids (16), tanky Dinosaurs (24) and Whales (40).

## Races and weapons

Everyone rolls a race at the start of a run: Common 45%, Uncommon 28%, Epic 16%, Mythical 7.5%, Legendary 3%, Godly 0.5%.
Common races give small buffs (a little speed, damage, health, faster ship lighting, more gathering). Mythical races come from myth figures and start with their weapon (Perseus, Cu Chulainn, Beowulf, Sigurd, Atalanta). Legendary races carry the weapons of the great legends (Excalibur, Durandal, Kusanagi, Caladbolg). Godly races carry god weapons (Mjolnir, Gungnir, Bident of Hades).
Weapons are balanced: a Godly weapon hits about twice as hard as a Common one, nothing more. Bosses drop weapons, and Poseidon always drops his Trident. Open **Gear** (top right) to equip.

## Story, lore and shaders

- The opening story is a short cinematic that is different for every group size from 1 to 8 players (Skip button included).
- **Faster shaders** (Settings, or the button in game) turns off shadows, post effects, fog bands, decorative lights, particles and UI animation for a much better frame rate on weak devices.
- Textures: everything uses Roblox's built-in materials, particles and lighting. Painted decals and custom textures need images uploaded to Roblox, so they can be added later by whoever has the artwork.

## Using generated models (BossSkins)

Generated .glb models live in `models/`. See `models/README.md`. Put the imported mesh in ServerStorage > Skins with the boss's name and the `BossSkins` script welds it onto the boss.

## Saving

- `SaveSystem` saves each player's **best day** and **escape count** (always).
- On **private/reserved servers** it also saves the **current day, lighthouse health and everyone's resources**, so a group can continue the 100-day run later. Public servers always start at day 1.
- When a run ends (win or lose), the saved run is cleared and everyone is sent to a fresh server after 20 seconds.
- Players who join late get a starter pack of Wood/Scrap scaled to the current day (catch-up so nobody is stuck behind).
- To test in Studio: Game Settings > Security > turn on **Enable Studio Access to API Services**. (Studio is not a private server, so run saving stays off there.)

## Boss abilities (`BossAbilities`)

| Boss days | Abilities |
|---|---|
| 10 | Slam |
| 20 | Slam, Summon |
| 30 | Slam, Rush |
| 40 | Summon, Fog |
| 50 | Slam, Rush, Summon |
| 60 | Slam, Fog, Rush |
| 70 | Summon, Rush, Fog |
| 80-100 | Slam, Summon, Fog, Rush |

Slam shows a red circle: dodge roll out of it. Under 30% health a boss gets enraged. Beating a boss gives everyone supplies.

## Cosmetics (`Cosmetics`)

Cosmetic-only beam colors. Create Game Passes in the Creator Dashboard and paste their IDs into `BEAM_PASSES`. IDs of `0` are ignored. Nothing here affects gameplay.

## Known limits / TODO

- Teleporting from the port to the island only works in the published game (not Studio). Test with a friend or an alt account.
- The UI and port are built from code, with no image assets. Custom art (icons, textures) can be dropped in later.
- If a host leaves, the lobby closes and everyone is sent back out.
- Scripts are written but not yet tested in Studio. Expect small bugs; copy the Output error text when you find one.
- 100 days is several hours. Run progress is only saved on private/reserved servers (see Saving).
- No sword or animations yet; needs models and Animation Editor work.
- Boss abilities are simple (slam, summon, rush, fog). Add animations, sounds and effects later.
- No sounds or music yet (needs Roblox audio asset IDs).
- Dark Souls look: lighting is done in `AtmosphereSetup`. For realism add PBR textures and a low-poly-but-detailed mesh pass in Blender.
- Monetization: cosmetics only.

## Optional: Rojo

`default.project.json` is included so you can sync this repo into Studio with [Rojo](https://rojo.space) later. Not needed for copy-paste setup.
