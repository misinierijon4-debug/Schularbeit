local film = require("../../src/shared/Level/KirmesFilm")
local texte = require("../../src/shared/Level/KirmesFilmTexte")
local ende = 0
assert(#film.einstellungen == 10)
for i,e in ipairs(film.einstellungen) do
    assert(e.von == ende and e.bis > e.von)
    ende = e.bis
    local k = e.kamera[1]
    assert(k[1] >= e.von and k[1] < e.bis and k[4] > 0 and k[4] < 120)
    local abstand = 0
    for j=1,3 do
        abstand = abstand + (k[2][j] - k[3][j])^2
    end
    assert(abstand > 0 and abstand < math.huge)
    assert(film.bild(k[1],2,1).nr == i)
end
assert(ende == 46 and film.schreck == 41.2)
for n=1,4 do
    for los=0,15 do
        local a = film.bild(41.19,n,los)
        local b = film.bild(41.36,n,los)
        assert(a.kopf == 0 and b.kopf > 0.99)
        assert(a.zylinder == b.zylinder and b.zylinder <= b.schatten)
        assert(a.spieler == n and a.schatten == math.max(2,n))
    end
end
local zahl = 0
for de,fr in pairs(texte) do
    assert(#de > 0 and #fr > 0 and de ~= fr)
    zahl = zahl+1
end
assert(zahl == 11)
print("10 Standproben, 11 Textpaare und Schatten für 1–4 Spieler geprüft")
