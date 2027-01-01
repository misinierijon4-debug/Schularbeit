-- Standproben in lokalen Roblox-Koordinaten. Kamera = Zeit, Ort, Blick, vertikaler Bildwinkel.
local M = { schlag = 0.42, schreck = 41.2, dauer = 46 }
M.einstellungen = {
    {von=0, bis=3, kamera={{2.1,{0,5,16},{0,5,0},35}}},
    {von=3, bis=9, kamera={{7.14,{0,9,52},{0,14,0},46}}},
    {von=9, bis=15, kamera={{12.6,{3,3,12},{0,4.15,0},45}}},
    {von=15, bis=19, kamera={{17.64,{0,1,6},{0,1.35,0},38}}},
    {von=19, bis=25, kamera={{22.26,{0,1,4},{0,0,0},34}}},
    {von=25, bis=31, kamera={{29.4,{0,4,10},{0,4,0},42}}},
    {von=31, bis=35, kamera={{34.44,{0,2,3},{0,0.32,0},32}}},
    {von=35, bis=40, kamera={{38.64,{0,4,16},{0,6,-5},41}}},
    {von=40, bis=43, kamera={{41.36,{1.7,7,9},{1.7,8.2,-6},38}}},
    {von=43, bis=46, kamera={{45.36,{0,5,29},{0,8.1,12},43}}},
}
function M.bild(t, gruppe, los)
    t = math.max(0, math.min(t, M.dauer))
    local n = 1
    while n < #M.einstellungen and t >= M.einstellungen[n].bis do n = n+1 end
    local e = M.einstellungen[n]
    local k = e.kamera[1]
    local anzahl = math.max(2, gruppe)
    return {t=t, nr=n, einstellung=e, kamera={ort=k[2],blick=k[3],winkel=k[4]},
        spieler=gruppe, schatten=anzahl, zylinder=1+los%anzahl,
        kopf=math.min(1,math.max(0,(t-M.schreck)/0.16))}
end
return M
