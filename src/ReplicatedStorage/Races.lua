-- Races you roll at the start of a run. Rarer races are stronger, never absurd.
-- Common = small buffs. Mythical = figures from myth (and their weapons). Legendary = main legends. Godly = gods.
-- Make a ModuleScript in ReplicatedStorage named "Races" and paste this in.
local Weapons = require(script.Parent:WaitForChild("Weapons"))

local R = {}

R.Weights = { Common = 45, Uncommon = 28, Epic = 16, Mythical = 7.5, Legendary = 3, Godly = 0.5 }

-- stat keys: speed, damage, health, staminaRegen, dodgeCost, gather, lamp (ships you light count faster),
-- reduction (damage taken), regen (hp/s at night), iframe (longer dodge), rage (damage as health drops),
-- range (attack reach), supplies (extra starting Wood)
local races = {
	-- Common
	{ id = "swiftfoot", name = "Swiftfoot", rarity = "Common", desc = "+8% move speed.", stats = { speed = 0.08 } },
	{ id = "brawny", name = "Brawny", rarity = "Common", desc = "+6% damage.", stats = { damage = 0.06 } },
	{ id = "hardy", name = "Hardy", rarity = "Common", desc = "+10% health.", stats = { health = 0.10 } },
	{ id = "keen_eyed", name = "Keen-Eyed", rarity = "Common", desc = "Ships you light count 25% faster.", stats = { lamp = 0.25 } },
	{ id = "scavenger", name = "Scavenger", rarity = "Common", desc = "+1 from every resource node.", stats = { gather = 1 } },
	{ id = "nimble", name = "Nimble", rarity = "Common", desc = "Dodging costs 10% less stamina.", stats = { dodgeCost = 0.10 } },
	{ id = "steady_breath", name = "Steady Breath", rarity = "Common", desc = "Stamina recovers 12% faster.", stats = { staminaRegen = 0.12 } },
	-- Uncommon
	{ id = "lamp_kin", name = "Lamp Kin", rarity = "Uncommon", desc = "Ships you light count 50% faster. +5% speed.", stats = { lamp = 0.5, speed = 0.05 } },
	{ id = "sailors_blood", name = "Sailor's Blood", rarity = "Uncommon", desc = "+8% speed, +6% damage.", stats = { speed = 0.08, damage = 0.06 } },
	{ id = "salt_hardened", name = "Salt-Hardened", rarity = "Uncommon", desc = "Take 8% less damage.", stats = { reduction = 0.08 } },
	{ id = "quartermaster", name = "Quartermaster", rarity = "Uncommon", desc = "+2 from every node. Start with extra supplies.", stats = { gather = 2, supplies = 15 } },
	{ id = "harpooner", name = "Harpooner", rarity = "Uncommon", desc = "Longer reach, +4% damage.", stats = { range = 0.8, damage = 0.04 } },
	{ id = "cat_footed", name = "Cat-Footed", rarity = "Uncommon", desc = "+12% speed. Dodging costs 12% less.", stats = { speed = 0.12, dodgeCost = 0.12 } },
	-- Epic
	{ id = "stormborn", name = "Stormborn", rarity = "Epic", desc = "Dodge invulnerability lasts 40% longer. +6% damage.", stats = { iframe = 0.4, damage = 0.06 } },
	{ id = "drowned_blood", name = "Drowned Blood", rarity = "Epic", desc = "Regain 1 health a second at night. +10% health.", stats = { regen = 1, health = 0.10 } },
	{ id = "siren_touched", name = "Siren-Touched", rarity = "Epic", desc = "Ships you light count 80% faster. Stamina +10%.", stats = { lamp = 0.8, staminaRegen = 0.10 } },
	{ id = "reef_skinned", name = "Reef-Skinned", rarity = "Epic", desc = "Take 14% less damage. 4% slower.", stats = { reduction = 0.14, speed = -0.04 } },
	{ id = "gale_runner", name = "Gale-Runner", rarity = "Epic", desc = "+18% move speed.", stats = { speed = 0.18 } },
	{ id = "ember_hearted", name = "Ember-Hearted", rarity = "Epic", desc = "Up to +30% damage as your health falls.", stats = { rage = 0.30 } },
	-- Mythical (myth figures, each with their weapon)
	{ id = "perseid", name = "Heir of Perseus", rarity = "Mythical", weapon = "harpe_of_perseus", desc = "Born of the Gorgon-slayer. Fast and sure. Starts with the Harpe.", stats = { speed = 0.06, damage = 0.06, dodgeCost = 0.10 } },
	{ id = "houndborn", name = "Hound of Culann", rarity = "Mythical", weapon = "gae_bulg", desc = "Cu Chulainn's line. Rages when hurt. Starts with Gae Bulg.", stats = { rage = 0.40, damage = 0.05 } },
	{ id = "geat_born", name = "Geat-Born", rarity = "Mythical", weapon = "hrunting", desc = "Beowulf's line. Strong and hard to break. Starts with Hrunting.", stats = { health = 0.20, reduction = 0.06 } },
	{ id = "volsung", name = "Volsung Blood", rarity = "Mythical", weapon = "gram", desc = "Sigurd's line. Starts with Gram.", stats = { damage = 0.10, health = 0.08 } },
	{ id = "atalantan", name = "Atalantan", rarity = "Mythical", weapon = "calydonian_spear", desc = "Atalanta's line. The fastest foot alive. Starts with the Boar-Spear.", stats = { speed = 0.20, staminaRegen = 0.1 } },
	-- Legendary (main legends)
	{ id = "pendragon", name = "Pendragon Line", rarity = "Legendary", weapon = "excalibur", desc = "Arthur's blood. Starts with Excalibur.", stats = { health = 0.15, damage = 0.08, lamp = 0.3 } },
	{ id = "yamato", name = "Yamato Blood", rarity = "Legendary", weapon = "kusanagi", desc = "The line of Yamato Takeru. Starts with Kusanagi.", stats = { speed = 0.10, damage = 0.08, dodgeCost = 0.12 } },
	{ id = "peer", name = "Peer of Charlemagne", rarity = "Legendary", weapon = "durandal", desc = "Roland's line. Starts with Durandal.", stats = { reduction = 0.10, damage = 0.08 } },
	{ id = "red_branch", name = "Red Branch Champion", rarity = "Legendary", weapon = "caladbolg", desc = "Fergus's line. Starts with Caladbolg.", stats = { rage = 0.35, range = 0.5 } },
	-- Godly (gods)
	{ id = "thunderborn", name = "Thunderborn", rarity = "Godly", weapon = "mjolnir", desc = "Thor's blood. Starts with Mjolnir.", stats = { damage = 0.10, health = 0.15 } },
	{ id = "allfather_marked", name = "Allfather-Marked", rarity = "Godly", weapon = "gungnir", desc = "Odin's mark. Starts with Gungnir.", stats = { lamp = 0.5, damage = 0.10, speed = 0.08 } },
	{ id = "hadean", name = "Hadean", rarity = "Godly", weapon = "bident_of_hades", desc = "The dead keep you company. Starts with the Bident.", stats = { reduction = 0.12, regen = 1.5, damage = 0.06 } },
}

R.List = races
R.ById = {}
R.ByRarity = {}
for _, race in ipairs(races) do
	R.ById[race.id] = race
	R.ByRarity[race.rarity] = R.ByRarity[race.rarity] or {}
	table.insert(R.ByRarity[race.rarity], race)
end

local DEFAULTS = { speed = 0, damage = 0, health = 0, staminaRegen = 0, dodgeCost = 0, gather = 0, lamp = 0, reduction = 0, regen = 0, iframe = 0, rage = 0, range = 0, supplies = 0 }

function R.StatsFor(id)
	local stats = table.clone(DEFAULTS)
	local race = R.ById[id]
	if race then
		for key, value in pairs(race.stats) do
			stats[key] = value
		end
	end
	return stats
end

-- weighted rarity, then a random race of that rarity
function R.Roll(rng)
	rng = rng or Random.new()
	local total = 0
	for _, w in pairs(R.Weights) do
		total += w
	end
	local pick = rng:NextNumber(0, total)
	local chosen = "Common"
	for _, rarity in ipairs(Weapons.RarityOrder) do
		pick -= R.Weights[rarity]
		if pick <= 0 then
			chosen = rarity
			break
		end
	end
	local pool = R.ByRarity[chosen]
	return pool[rng:NextInteger(1, #pool)].id
end

-- roll a race for a player and give the matching starting weapon and supplies
function R.Assign(player)
	local rng = Random.new()
	local id = R.Roll(rng)
	local race = R.ById[id]
	player:SetAttribute("Race", id)
	player:SetAttribute("RaceRarity", race.rarity)

	local weaponId = race.weapon
	if not weaponId then
		local pool = Weapons.ByRarity(race.rarity)
		weaponId = pool[rng:NextInteger(1, #pool)].id
	end
	local owned = Weapons.ParseList(player:GetAttribute("Weapons"))
	if not table.find(owned, "rusty_cutlass") then
		table.insert(owned, "rusty_cutlass")
	end
	if not table.find(owned, weaponId) then
		table.insert(owned, weaponId)
	end
	player:SetAttribute("Weapons", table.concat(owned, ","))
	player:SetAttribute("Weapon", weaponId)

	local stats = R.StatsFor(id)
	if stats.supplies > 0 then
		player:SetAttribute("Wood", (player:GetAttribute("Wood") or 0) + stats.supplies)
		player:SetAttribute("Scrap", (player:GetAttribute("Scrap") or 0) + math.floor(stats.supplies / 2))
	end
	return id
end

return R
