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
| `src/StarterPlayerScripts/BeamClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayerScripts/CraftUI.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayerScripts/CombatClient.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |
| `src/StarterPlayerScripts/HUD.client.lua` | StarterPlayer > StarterPlayerScripts | LocalScript |

`*.server.lua` = a normal **Script**. `*.client.lua` = a **LocalScript**. Make one in Studio per file, name it the same, and paste the code.

## Setup checklist (first time on a PC)

1. Open Roblox Studio > new Baseplate game.
2. Lighting > set **Technology = Future** (a script can't change this).
3. Create all 14 scripts from the table above and paste each file's code.
4. Press Play. `Remotes` and `WorldSetup` automatically create the RemoteEvents, a placeholder lighthouse, lamp, spawns, ship path, dock and a placeholder `SeaCreature` enemy if they don't exist.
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

- Scripts are written but not yet tested in Studio. Expect small bugs; copy the Output error text when you find one.
- 100 days is several hours. Run progress is only saved on private/reserved servers (see Saving).
- No sword or animations yet; needs models and Animation Editor work.
- Boss abilities are simple (slam, summon, rush, fog). Add animations, sounds and effects later.
- No sounds or music yet (needs Roblox audio asset IDs).
- Dark Souls look: lighting is done in `AtmosphereSetup`. For realism add PBR textures and a low-poly-but-detailed mesh pass in Blender.
- Monetization: cosmetics only.

## Optional: Rojo

`default.project.json` is included so you can sync this repo into Studio with [Rojo](https://rojo.space) later. Not needed for copy-paste setup.
