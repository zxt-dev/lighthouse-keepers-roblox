-- Weapon catalog. Rarity: Common < Uncommon < Epic < Mythical < Legendary < Godly.
-- Not overpowered: a Godly weapon hits about 2x a Common one, nothing more.
-- Make a ModuleScript in ReplicatedStorage named "Weapons" and paste this in.
local W = {}

W.RarityOrder = { "Common", "Uncommon", "Epic", "Mythical", "Legendary", "Godly" }
W.RarityRank = { Common = 1, Uncommon = 2, Epic = 3, Mythical = 4, Legendary = 5, Godly = 6 }
W.RarityColor = {
	Common = Color3.fromRGB(180, 180, 172),
	Uncommon = Color3.fromRGB(110, 190, 110),
	Epic = Color3.fromRGB(170, 110, 230),
	Mythical = Color3.fromRGB(230, 120, 70),
	Legendary = Color3.fromRGB(240, 200, 80),
	Godly = Color3.fromRGB(120, 230, 255),
}

-- fields: damage (x base hit), range (extra studs), cooldown (s), stamina (x cost), passives, color/glow (look)
local list = {
	-- Common
	{ id = "rusty_cutlass", name = "Rusty Cutlass", rarity = "Common", kind = "sword", damage = 1.0, range = 0, cooldown = 0.6, stamina = 1.0, passives = {}, color = Color3.fromRGB(120, 100, 84), blurb = "Every ship in the harbor carried one. Most of them sank." },
	{ id = "boat_hook", name = "Boat Hook", rarity = "Common", kind = "hook", damage = 1.0, range = 1.0, cooldown = 0.65, stamina = 1.0, passives = {}, color = Color3.fromRGB(100, 92, 84), blurb = "Meant for pulling boats in. It is not particular." },
	{ id = "driftwood_club", name = "Driftwood Club", rarity = "Common", kind = "club", damage = 1.05, range = 0, cooldown = 0.7, stamina = 1.1, passives = {}, color = Color3.fromRGB(110, 90, 70), blurb = "Heavy with brine. Hits like a wet door." },
	-- Uncommon
	{ id = "salt_sabre", name = "Salt-Forged Sabre", rarity = "Uncommon", kind = "sword", damage = 1.12, range = 0, cooldown = 0.55, stamina = 1.0, passives = {}, color = Color3.fromRGB(150, 156, 158), blurb = "Quenched in seawater. The edge never quite rusts." },
	{ id = "harpoon", name = "Whaler's Harpoon", rarity = "Uncommon", kind = "spear", damage = 1.1, range = 2, cooldown = 0.65, stamina = 1.0, passives = { "pierce" }, color = Color3.fromRGB(140, 146, 148), blurb = "Built for things much larger than you." },
	{ id = "lighthouse_axe", name = "Lighthouse Axe", rarity = "Uncommon", kind = "axe", damage = 1.18, range = 0, cooldown = 0.7, stamina = 1.15, passives = { "cleave" }, color = Color3.fromRGB(130, 134, 136), blurb = "Kept for the day the door has to come down." },
	-- Epic
	{ id = "stormcaller_cutlass", name = "Stormcaller Cutlass", rarity = "Epic", kind = "sword", damage = 1.25, range = 0, cooldown = 0.5, stamina = 1.0, passives = { "thunder" }, color = Color3.fromRGB(150, 170, 190), glow = Color3.fromRGB(120, 200, 255), blurb = "Taken from a captain who whistled up storms. The whistle is still in the steel." },
	{ id = "abyssal_harpoon", name = "Abyssal Harpoon", rarity = "Epic", kind = "spear", damage = 1.28, range = 2.5, cooldown = 0.65, stamina = 1.0, passives = { "pierce" }, color = Color3.fromRGB(60, 80, 90), glow = Color3.fromRGB(80, 220, 200), blurb = "Dark enough that you only see it when it is already in something." },
	{ id = "reefbreaker_maul", name = "Reefbreaker Maul", rarity = "Epic", kind = "hammer", damage = 1.4, range = 0, cooldown = 0.85, stamina = 1.25, passives = { "stun" }, color = Color3.fromRGB(96, 100, 104), blurb = "Made from a ship's anchor chain and a bad idea." },
	{ id = "ghostfang_dirk", name = "Ghostfang Dirk", rarity = "Epic", kind = "sword", damage = 1.2, range = -0.5, cooldown = 0.4, stamina = 0.8, passives = { "bleed" }, color = Color3.fromRGB(190, 200, 205), glow = Color3.fromRGB(160, 230, 255), blurb = "A pirate's dagger that never fully left his hand." },
	-- Mythical (weapons of figures from myth)
	{ id = "harpe_of_perseus", name = "Harpe of Perseus", rarity = "Mythical", kind = "sword", damage = 1.4, range = 0.5, cooldown = 0.5, stamina = 0.95, passives = { "lifesteal" }, color = Color3.fromRGB(205, 175, 90), glow = Color3.fromRGB(255, 220, 130), blurb = "The curved blade that took Medusa's head." },
	{ id = "gae_bulg", name = "Gae Bulg", rarity = "Mythical", kind = "spear", damage = 1.45, range = 3, cooldown = 0.65, stamina = 1.0, passives = { "bleed" }, color = Color3.fromRGB(150, 40, 40), glow = Color3.fromRGB(255, 70, 60), blurb = "The barbed spear of Cu Chulainn. It goes in easily; it does not come out." },
	{ id = "hrunting", name = "Hrunting", rarity = "Mythical", kind = "sword", damage = 1.42, range = 0.5, cooldown = 0.55, stamina = 1.0, passives = { "burn" }, color = Color3.fromRGB(170, 175, 180), glow = Color3.fromRGB(255, 130, 50), blurb = "Beowulf's sword, said to be tempered in poison and blood." },
	{ id = "gram", name = "Gram", rarity = "Mythical", kind = "sword", damage = 1.5, range = 1, cooldown = 0.6, stamina = 1.05, passives = { "cleave" }, color = Color3.fromRGB(190, 195, 200), glow = Color3.fromRGB(255, 160, 80), blurb = "Sigurd's blade, forged anew from a shattered father's sword." },
	{ id = "calydonian_spear", name = "Atalanta's Boar-Spear", rarity = "Mythical", kind = "spear", damage = 1.4, range = 2.5, cooldown = 0.55, stamina = 0.9, passives = { "stun" }, color = Color3.fromRGB(120, 100, 70), glow = Color3.fromRGB(240, 220, 160), blurb = "The spear that ran down the Calydonian boar." },
	-- Legendary (main legends)
	{ id = "excalibur", name = "Excalibur", rarity = "Legendary", kind = "sword", damage = 1.6, range = 1, cooldown = 0.55, stamina = 1.0, passives = { "lifesteal", "cleave" }, color = Color3.fromRGB(215, 220, 230), glow = Color3.fromRGB(255, 230, 140), blurb = "The sword of Arthur, given by the lady of the lake." },
	{ id = "durandal", name = "Durandal", rarity = "Legendary", kind = "sword", damage = 1.65, range = 1, cooldown = 0.6, stamina = 1.05, passives = { "cleave" }, color = Color3.fromRGB(225, 225, 232), glow = Color3.fromRGB(255, 255, 255), blurb = "Roland's blade. It would not break, even against a mountain." },
	{ id = "kusanagi", name = "Kusanagi-no-Tsurugi", rarity = "Legendary", kind = "sword", damage = 1.6, range = 1, cooldown = 0.42, stamina = 0.95, passives = { "cleave", "bleed" }, color = Color3.fromRGB(190, 215, 200), glow = Color3.fromRGB(150, 255, 190), blurb = "The grass-cutting sword found in the tail of a great serpent." },
	{ id = "caladbolg", name = "Caladbolg", rarity = "Legendary", kind = "sword", damage = 1.68, range = 1.5, cooldown = 0.62, stamina = 1.1, passives = { "thunder" }, color = Color3.fromRGB(200, 205, 215), glow = Color3.fromRGB(210, 150, 255), blurb = "Fergus's sword, said to cut off the tops of hills." },
	-- Godly (weapons of gods)
	{ id = "mjolnir", name = "Mjolnir", rarity = "Godly", kind = "hammer", damage = 1.85, range = 0.5, cooldown = 0.8, stamina = 1.2, passives = { "thunder", "stun" }, color = Color3.fromRGB(150, 156, 164), glow = Color3.fromRGB(120, 200, 255), blurb = "Thor's hammer. Lightning is just what it does when it is happy." },
	{ id = "gungnir", name = "Gungnir", rarity = "Godly", kind = "spear", damage = 1.8, range = 3.5, cooldown = 0.6, stamina = 1.0, passives = { "pierce", "lifesteal" }, color = Color3.fromRGB(190, 170, 110), glow = Color3.fromRGB(255, 225, 140), blurb = "Odin's spear. Whatever it is thrown at, it finds." },
	{ id = "bident_of_hades", name = "Bident of Hades", rarity = "Godly", kind = "bident", damage = 1.85, range = 2, cooldown = 0.65, stamina = 1.05, passives = { "bleed", "lifesteal" }, color = Color3.fromRGB(40, 40, 48), glow = Color3.fromRGB(150, 90, 255), blurb = "Two prongs, and a very quiet kingdom behind them." },
	{ id = "keraunos", name = "Keraunos", rarity = "Godly", kind = "spear", damage = 1.9, range = 2.5, cooldown = 0.6, stamina = 1.0, passives = { "thunder", "burn" }, color = Color3.fromRGB(235, 235, 245), glow = Color3.fromRGB(150, 210, 255), blurb = "Zeus's thunderbolt, held by the one part that is not on fire." },
	-- Boss drop only
	{ id = "trident_of_poseidon", name = "Trident of Poseidon", rarity = "Godly", kind = "trident", damage = 2.0, range = 3, cooldown = 0.6, stamina = 1.0, passives = { "thunder", "stun", "pierce" }, color = Color3.fromRGB(80, 170, 190), glow = Color3.fromRGB(90, 240, 255), special = true, blurb = "The sea's own crown. It was never meant to be carried by anything that drowns." },
}

W.List = list
W.ById = {}
for _, w in ipairs(list) do
	w.passives = w.passives or {}
	W.ById[w.id] = w
end

function W.Get(id)
	return W.ById[id]
end

-- all non-special weapons of a rarity
function W.ByRarity(rarity)
	local out = {}
	for _, w in ipairs(list) do
		if w.rarity == rarity and not w.special then
			table.insert(out, w)
		end
	end
	return out
end

function W.HasPassive(w, name)
	for _, p in ipairs(w.passives) do
		if p == name then return true end
	end
	return false
end

function W.ParseList(str)
	local out = {}
	if type(str) == "string" and str ~= "" then
		for id in string.gmatch(str, "[^,]+") do
			if W.ById[id] then
				table.insert(out, id)
			end
		end
	end
	return out
end

function W.Owns(str, id)
	for _, v in ipairs(W.ParseList(str)) do
		if v == id then return true end
	end
	return false
end

return W
