-- The opening story. It changes with the number of players in the lobby (1 to 8).
-- Each card: a title, the text, a camera shot and how long it stays up.
-- Make a ModuleScript in ReplicatedStorage named "Story" and paste this in.
local Story = {}

local SHOTS = { "sea", "sea", "dock", "lighthouse", "night" }
local TIME = 8

local stories = {
	[1] = {
		{ "The Letter", "Every other applicant was dead or sensible. You were neither. The letter said: one keeper wanted, wages generous, questions discouraged." },
		{ "The Crossing", "The ferryman would not look at you. He left you on the dock at dusk and rowed away faster than anyone should row." },
		{ "The Island", "A tower, a dock, and a sea that never quite sits still. The last keeper's boots are still by the door." },
		{ "The Log", "His final entry: 'It is not the storms. It is what the storms bring. Keep the lamp lit for the ships, and keep the blade close.'" },
		{ "Night Falls", "Something answers from the water. You are the only keeper left. Make it a hundred days." },
	},
	[2] = {
		{ "The Letter", "One letter, two names: yours and your partner's. Relief keepers wanted. The last pair did not finish their term." },
		{ "The Crossing", "You shared a crate for a seat and a lie for company. 'It will be fine,' you each said. Neither of you believed it." },
		{ "The Island", "Two bunks, one lamp, and two sets of bootprints leading into the surf and not coming back." },
		{ "The Log", "'Take turns at the lamp,' the log says. 'The one who sleeps will dream of the sea. Do not follow the dream.'" },
		{ "Night Falls", "A shape stands up out of the shallows, like it has been waiting for company. Two of you. Make it a hundred days." },
	},
	[3] = {
		{ "The Letter", "Three convicts, one pardon. The Harbour Board does not ask how you feel about lighthouses." },
		{ "The Crossing", "Chained to the same rail, you made a pact: nobody runs, nobody sells the others out. It lasted until the island came into view." },
		{ "The Island", "The Board forgot to mention that the last three prisoners to take this posting are buried under the tower." },
		{ "The Log", "'Pardon granted after one hundred days,' the paper says. Under it, in a shakier hand: 'No one has ever collected.'" },
		{ "Night Falls", "The first thing out of the water is almost polite. It waits for you to blink. Three of you. A hundred days." },
	},
	[4] = {
		{ "The Letter", "The Albatross went down with sixty souls. Four of you reached shore. A letter was waiting on the sand, addressed to all of you." },
		{ "The Crossing", "You do not remember the crossing. You remember the sound the hull made, and one of you laughing, and not stopping." },
		{ "The Island", "A lighthouse nobody lit for you. A dock nobody built. Lanterns in the water, drifting your way." },
		{ "The Log", "The keeper's log ends mid-sentence: 'The ships are not looking for the light. The light is looking for--'" },
		{ "Night Falls", "Four survivors, and the sea has come back for the rest. Light the lamp. Make it a hundred days." },
	},
	[5] = {
		{ "The Letter", "Five apprentices of the Lamp Guild, one posting. The Master's note: 'The tower needs five. I will not say why.'" },
		{ "The Crossing", "You studied the stars, the lenses, the lamp oils. Nobody taught you to row toward something that was rowing back." },
		{ "The Island", "Five rooms on the first floor, five locked trunks, and a bell that rings itself at the turn of the tide." },
		{ "The Log", "'One to tend the lamp, one to watch the sea, three to hold the door. The old keepers were never enough,' reads the first page." },
		{ "Night Falls", "The bell rings. The sea answers. Five of you now, and a hundred days to be worthy of the guild." },
	},
	[6] = {
		{ "The Letter", "Six debtors, one creditor. He called it a posting. The contract was already signed when you reached the bottom of the page." },
		{ "The Crossing", "You split the last of the food on the boat. Someone said the island was cursed. Someone else said that it was the cheapest place to be cursed." },
		{ "The Island", "Six names scratched into the door frame, and the ink is still wet. They are not yours." },
		{ "The Log", "'Six keepers. Six lanterns. Never leave a lantern unlit; the ones who do are not found again,' warns the log." },
		{ "Night Falls", "The debt is a hundred days. The sea has other ideas about the interest." },
	},
	[7] = {
		{ "The Letter", "Seven strangers, chosen by lot from a harbour town that lost something it never named. You drew the short straws." },
		{ "The Crossing", "Seven strangers in one boat, and the boatman counted you twice and was still unhappy with the total." },
		{ "The Island", "A table laid for seven. Soup still warm. Seven chairs, and an eighth place with no chair at all." },
		{ "The Log", "'There was always one more than we could account for,' reads the log. 'It never came out of the water. It did not need to.'" },
		{ "Night Falls", "Seven keepers, and the sea has set its own place at the table. A hundred days." },
	},
	[8] = {
		{ "The Letter", "Eight castaways, picked up by a ship with no crew and no flag. The only thing on deck was a letter with eight names." },
		{ "The Crossing", "The ship sailed itself. The lanterns burned blue. Somewhere below decks, something that sounded like a choir was counting." },
		{ "The Island", "It put you ashore, lowered a gangplank for no one, and sailed back into the fog without turning around." },
		{ "The Log", "'The ship that brings you is the ship that failed us,' the log says. 'If it comes back, do not board it.'" },
		{ "Night Falls", "Eight of you, one lamp, and a hundred days. The ghost ship watches from the horizon." },
	},
}

function Story.Cards(count)
	local n = math.clamp(count or 1, 1, 8)
	local out = {}
	for i, card in ipairs(stories[n]) do
		table.insert(out, { title = card[1], text = card[2], shot = SHOTS[i], time = TIME })
	end
	return out
end

function Story.Duration(count)
	return #Story.Cards(count) * TIME + 2
end

return Story
