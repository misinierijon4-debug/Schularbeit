local flow = require("../src/server/Ablauf")
local config = require("../src/shared/Level/Fabrik")
local function run(order, immediate)
	local s = flow.neu(config)
	local function act(a, v)
		return flow.aktion(s, a, v)
	end
	assert(not act("Einsetzen") and not act("Oeffnen") and not act("Nehmen"))
	if not immediate then
		assert(act("Wecken"))
	end
	for _ = 1, 3 do
		assert(act("Finden") and act("Einsetzen"))
		assert(not act("Einsetzen"))
	end
	assert(s.phase == "Rezept" and not act("Finden") and not act("Zutat", "Öl"))
	for _, name in order do
		assert(not act("Giessen"))
		assert(act("Zutat", name) and not act("Zutat", name))
	end
	assert(act("Giessen") and not act("Nehmen") and not act("Oeffnen"))
	assert(act("Gekuehlt") and act("Nehmen") and not act("Nehmen"))
	assert(not act("Draussen") and act("Oeffnen") and act("Draussen"))
	assert(s.phase == "Sieg" and not flow.aktiv(s) and not act("Verloren"))
end
for _, a in config.Zutaten do
	for _, b in config.Zutaten do
		for _, c in config.Zutaten do
			if a ~= b and a ~= c and b ~= c then
				run({ a, b, c }, true)
				run({ a, b, c }, false)
			end
		end
	end
end
for phase, speed in config.Tempo do
	local s = flow.neu(config)
	s.phase = phase
	assert(speed[1] < speed[2] and speed[2] < config.Rennen)
	assert(flow.aktion(s, "Verloren") and not flow.aktion(s, "Gekuehlt") and not flow.aktiv(s))
	local fresh = flow.neu(config)
	assert(fresh.phase == "Ankommen" and fresh.anzahl == 0 and fresh.eingesetzt == 0 and not next(fresh.vorrat))
end
print("12 Abläufe, gesperrte Aktionen, Niederlagen und Neustart geprüft.")
