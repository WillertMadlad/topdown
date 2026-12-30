extends RefCounted

const RESCUERS := [
	{
		"id": "mira",
		"name": "Mira",
		"personality": "kind",
		"hair": Color(0.72, 0.42, 0.20),
		"cloth": Color(0.30, 0.56, 0.42),
		"cloth_dark": Color(0.20, 0.38, 0.28),
		"pants": Color(0.26, 0.24, 0.22),
	},
	{
		"id": "bram",
		"name": "Bram",
		"personality": "reminding",
		"hair": Color(0.24, 0.20, 0.18),
		"cloth": Color(0.56, 0.32, 0.22),
		"cloth_dark": Color(0.38, 0.20, 0.14),
		"pants": Color(0.22, 0.20, 0.20),
	},
	{
		"id": "jax",
		"name": "Jax",
		"personality": "joking",
		"hair": Color(0.88, 0.70, 0.24),
		"cloth": Color(0.36, 0.34, 0.64),
		"cloth_dark": Color(0.22, 0.20, 0.44),
		"pants": Color(0.22, 0.22, 0.28),
	},
]


static func random_id() -> String:
	return str(RESCUERS[randi() % RESCUERS.size()]["id"])


static func get_rescuer(rescuer_id: String) -> Dictionary:
	for entry in RESCUERS:
		if str(entry["id"]) == rescuer_id:
			return entry
	return {}


static func display_name(rescuer_id: String) -> String:
	var entry := get_rescuer(rescuer_id)
	if entry.is_empty():
		return "A passing adventurer"
	return str(entry["name"])


static func line_for(rescuer_id: String, debt: int) -> String:
	var entry := get_rescuer(rescuer_id)
	var personality := str(entry.get("personality", "kind"))
	if debt <= 0:
		match personality:
			"reminding":
				return "Your guild debt is paid off, so I have nothing to remind you about. Try to keep it that way."
			"joking":
				return "Alive, upright, and debt-free! Drinks are on you — but please, no more heroics in the forest."
			_:
				return "You look well! And your guild bill is all paid. I'm so glad I could help."
	match personality:
		"reminding":
			return "You still owe the guild %d coins. Pay it at the guild desk — and don't make me remind you again." % debt
		"joking":
			return "Back from the dead! Next time, dodge. The guild is still waiting for its %d coins, by the way." % debt
		_:
			return "I'm glad you're on your feet. Don't worry about the %d-coin bill — pay it when you can, and take care of yourself." % debt
