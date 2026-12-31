-- Start: lune run tests/positionen
local Config = require("../src/shared/Config")
local Positionen = require("../src/shared/Positionen")

assert(Config.KleinsterAbstand < Config.GroessterAbstand, "Abstände in Config vertauscht")
assert(Config.GroessterAbstand < 100, "Münzen würden neben dem Boden landen")

for _ = 1, 10000 do
	local x, z = Positionen.imRing(Config.KleinsterAbstand, Config.GroessterAbstand, math.random)
	local abstand = math.sqrt(x * x + z * z)
	assert(abstand >= Config.KleinsterAbstand - 1e-6, "Münze zu nah am Start")
	assert(abstand <= Config.GroessterAbstand + 1e-6, "Münze zu weit weg")
end
print("Positionen: ok")
