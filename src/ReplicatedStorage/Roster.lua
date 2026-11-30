-- Difficulty rosters, boss stats, lore riddles and enemy waves.
-- Difficulty never changes a boss's stats. It changes WHICH bosses you face.
--   Easy / Normal / Hard: ordinary horrors on days 10-70, then three mythic legends on days 80, 90, 100.
--   Titanic: all ten legends, one every ten days, ending with Poseidon.
-- Make a ModuleScript in ReplicatedStorage named "Roster" and paste this in.
local Roster = {}

Roster.Difficulties = {
	{ id = "Easy", name = "Easy", blurb = "Ordinary horrors until day 70. Then the legends: Umibozu, Hafgufa and the Kraken.", mythic = { "umibozu", "hafgufa", "kraken" } },
	{ id = "Normal", name = "Normal", blurb = "Ordinary horrors until day 70. Then the Hydra, Charybdis with Scylla, and the Leviathan.", mythic = { "hydra", "charybdis_scylla", "leviathan" } },
	{ id = "Hard", name = "Hard", blurb = "Ordinary horrors until day 70. Then Jormungandr, Cthulhu and Poseidon himself.", mythic = { "jormungandr", "cthulhu", "poseidon" } },
	{ id = "Titanic", name = "Titanic", blurb = "No ordinary bosses. All ten legends, one every ten days. Poseidon waits at the end.", mythic = nil },
}
Roster.DifficultyById = {}
for _, d in ipairs(Roster.Difficulties) do
	Roster.DifficultyById[d.id] = d
end

-- weakest to strongest
Roster.TitanicOrder = { "umibozu", "hafgufa", "kraken", "hydra", "charybdis_scylla", "leviathan", "jormungandr", "cthulhu", "tiamat", "poseidon" }
Roster.GenericOrder = { "warden", "hag", "colossus", "admiral", "brine_mother", "tyrant", "anchorite" }

-- Boss stats are fixed. generic bosses use the tiered model "Boss_<tier*10>"; mythic bosses use their own model.
Roster.Bosses = {
	-- ordinary horrors
	warden = { id = "warden", name = "The Drowned Warden", model = "Boss_10", health = 1200, damage = 24, speed = 12, scale = 1, abilities = { "Slam" }, loot = { Common = 40, Uncommon = 40, Epic = 20 },
		riddle = "A keeper who would not leave his post, and the sea would not let him rest. He still climbs the stairs of a lighthouse that is no more." },
	hag = { id = "hag", name = "The Tide Hag", model = "Boss_20", health = 1700, damage = 28, speed = 12, scale = 1, abilities = { "Slam", "Summon" }, summon = "GhostPirate", loot = { Common = 40, Uncommon = 40, Epic = 20 },
		riddle = "She sells you the tide, and the tide takes the price. Count her teeth. None of them are hers." },
	colossus = { id = "colossus", name = "The Wreck Colossus", model = "Boss_30", health = 2300, damage = 32, speed = 11, scale = 1, abilities = { "Slam", "Rush" }, loot = { Uncommon = 40, Epic = 60 },
		riddle = "A hull walks the shore wearing the wrecks of a hundred ships as armour. It never found the harbor it was sailing to." },
	admiral = { id = "admiral", name = "The Bone Admiral", model = "Boss_40", health = 3000, damage = 36, speed = 12, scale = 1, abilities = { "Summon", "Fog", "Slam" }, summon = "GhostPirate", loot = { Uncommon = 40, Epic = 60 },
		riddle = "He charted every reef, and every reef charted him. His crew still salutes from beneath the waves." },
	brine_mother = { id = "brine_mother", name = "The Brine Mother", model = "Boss_50", health = 3800, damage = 40, speed = 12, scale = 1, abilities = { "Slam", "Rush", "Summon" }, summon = "Crocodile", loot = { Epic = 70, Mythical = 30 },
		riddle = "Mother to everything that crawls out at night. She remembers the names of her children. You will not like what they were." },
	tyrant = { id = "tyrant", name = "The Reef Tyrant", model = "Boss_60", health = 4700, damage = 44, speed = 12, scale = 1, abilities = { "Slam", "Fog", "Rush", "Roar" }, loot = { Epic = 70, Mythical = 30 },
		riddle = "A king of the shallows with a crown of coral. He wants a throne, and your lighthouse looks like one." },
	anchorite = { id = "anchorite", name = "The Anchorite", model = "Boss_70", health = 5800, damage = 48, speed = 12, scale = 1, abilities = { "Slam", "Summon", "Fog", "Rush", "Roar" }, summon = "GhostPirate", loot = { Epic = 55, Mythical = 45 },
		riddle = "The last monk of a drowned monastery. He carries the anchor he was bound to when the sea made him its saint." },

	-- the legends
	umibozu = { id = "umibozu", name = "Umibozu", model = "Umibozu", health = 6500, damage = 46, speed = 9, scale = 1, abilities = { "Mist", "Slam", "Summon", "Roar" }, summon = "GhostPirate", rank = 1, loot = { Epic = 60, Mythical = 40 },
		riddle = "A priest of black water, without a face, who rises where sailors are calm. Fog goes before him. Do not speak to him." },
	hafgufa = { id = "hafgufa", name = "Hafgufa", model = "Hafgufa", health = 8500, damage = 50, speed = 5, scale = 1, reach = 16, abilities = { "Maw", "Slam", "Roar" }, rank = 2, loot = { Epic = 55, Mythical = 45 },
		riddle = "An island that sinks when you light a fire on it. The old maps drew trees on his back." },
	kraken = { id = "kraken", name = "The Kraken", model = "Kraken", health = 10500, damage = 54, speed = 11, scale = 1, reach = 14, abilities = { "TentacleLash", "Slam", "Summon", "Rush" }, summon = "Shark", rank = 3, loot = { Epic = 40, Mythical = 60 },
		riddle = "Arms enough to hold the ship and the crew and the sky. Your anchor rope is only as strong as his patience." },
	hydra = { id = "hydra", name = "The Hydra", model = "Hydra", health = 12500, damage = 58, speed = 11, scale = 1, reach = 14, abilities = { "Spit", "Regenerate", "Slam", "Summon" }, summon = "Crocodile", rank = 4, loot = { Mythical = 65, Legendary = 35 },
		riddle = "Cut one head down and two will answer. Nine, the old stories say. The old stories forgot to count." },
	charybdis = { id = "charybdis", name = "Charybdis", model = "Charybdis", health = 9500, damage = 46, speed = 3, scale = 1, reach = 16, abilities = { "Whirlpool", "Roar", "Slam" }, rank = 5, loot = { Mythical = 65, Legendary = 35 },
		riddle = "Two terrors, one strait. One drinks the sea three times a day." },
	scylla = { id = "scylla", name = "Scylla", model = "Scylla", health = 9500, damage = 60, speed = 12, scale = 1, reach = 14, abilities = { "Heads", "Spit", "Rush", "Roar" }, rank = 5, loot = { Mythical = 65, Legendary = 35 },
		riddle = "...the other eats whatever escapes." },
	leviathan = { id = "leviathan", name = "The Leviathan", model = "Leviathan", health = 15000, damage = 62, speed = 10, scale = 1, reach = 16, abilities = { "TidalWave", "FireBreath", "Slam", "Roar" }, rank = 6, loot = { Mythical = 40, Legendary = 60 },
		riddle = "Made to be fished and never caught. Fire lives behind his teeth, and the tide is his breath." },
	jormungandr = { id = "jormungandr", name = "Jormungandr", model = "Jormungandr", health = 17500, damage = 66, speed = 10, scale = 1, reach = 16, abilities = { "SqueezeRing", "Spit", "TidalWave", "Slam", "Roar" }, rank = 7, loot = { Mythical = 30, Legendary = 60, Godly = 10 },
		riddle = "He circles the world and bites his own tail. Wherever the sea ends, he is the end of it." },
	cthulhu = { id = "cthulhu", name = "Cthulhu", model = "Cthulhu", health = 20000, damage = 70, speed = 10, scale = 1, reach = 16, abilities = { "Madness", "Summon", "Lightning", "Slam", "Roar" }, summon = "Siren", rank = 8, loot = { Legendary = 80, Godly = 20 },
		riddle = "He sleeps and dreams in a drowned city that is wrong in all its angles. The dreamers do not wake sane." },
	tiamat = { id = "tiamat", name = "Tiamat", model = "Tiamat", health = 23000, damage = 74, speed = 10, scale = 1, reach = 16, abilities = { "FireBreath", "Lightning", "Summon", "TidalWave", "Slam" }, summon = "Shark", rank = 9, loot = { Legendary = 75, Godly = 25 },
		riddle = "Before the gods there was salt water, and she was the water. She is still angry about it." },
	poseidon = { id = "poseidon", name = "Poseidon", model = "Poseidon", health = 28000, damage = 80, speed = 11, scale = 1, reach = 18, abilities = { "TidalWave", "Lightning", "Summon", "Whirlpool", "Slam", "Roar", "Regenerate" }, summon = "Siren", rank = 10, loot = { Legendary = 45, Godly = 55 }, guaranteed = "trident_of_poseidon",
		riddle = "Lord of the deep, shaker of the earth, and master of every drowned thing you fear. He did not build the lighthouse. He allowed it." },
}

-- Charybdis and Scylla are one fight with two bosses
Roster.Bosses.charybdis_scylla = { id = "charybdis_scylla", name = "Charybdis and Scylla", group = { "charybdis", "scylla" }, riddle = Roster.Bosses.charybdis.riddle .. " " .. Roster.Bosses.scylla.riddle }

-- returns a list of boss ids for that day, or nil if it is not a boss day
function Roster.GetFight(difficulty, day)
	if day < 10 or day > 100 or day % 10 ~= 0 then return nil end
	local slot = math.floor(day / 10)
	local id
	if difficulty == "Titanic" then
		id = Roster.TitanicOrder[slot]
	elseif slot >= 8 then
		local diff = Roster.DifficultyById[difficulty] or Roster.DifficultyById.Normal
		id = diff.mythic[slot - 7]
	else
		id = Roster.GenericOrder[slot]
	end
	local def = Roster.Bosses[id]
	if def.group then
		return table.clone(def.group), def
	end
	return { id }, def
end

-- ===== enemy waves =====
Roster.Enemies = {
	Drowned = { unlock = 1, weight = 10, health = 1.0, damage = 1.0, speed = 12 },
	GhostPirate = { unlock = 3, weight = 6, health = 0.8, damage = 1.1, speed = 14 },
	Crocodile = { unlock = 6, weight = 5, health = 1.2, damage = 1.2, speed = 15 },
	Shark = { unlock = 10, weight = 5, health = 1.4, damage = 1.3, speed = 15 },
	Siren = { unlock = 14, weight = 3, health = 0.9, damage = 0.8, speed = 11, aura = "song" },
	Mermaid = { unlock = 16, weight = 3, health = 0.9, damage = 1.0, speed = 16 },
	Dinosaur = { unlock = 24, weight = 2.5, health = 3.2, damage = 1.6, speed = 9, scale = 1.5 },
	Whale = { unlock = 40, weight = 1.5, health = 6, damage = 2.0, speed = 7, scale = 2.2 },
}
Roster.EnemyOrder = { "Drowned", "GhostPirate", "Crocodile", "Shark", "Siren", "Mermaid", "Dinosaur", "Whale" }

function Roster.PickEnemy(day, rng)
	local total = 0
	for _, kind in ipairs(Roster.EnemyOrder) do
		local e = Roster.Enemies[kind]
		if day >= e.unlock then total += e.weight end
	end
	local pick = rng:NextNumber(0, total)
	for _, kind in ipairs(Roster.EnemyOrder) do
		local e = Roster.Enemies[kind]
		if day >= e.unlock then
			pick -= e.weight
			if pick <= 0 then return kind end
		end
	end
	return "Drowned"
end

return Roster
