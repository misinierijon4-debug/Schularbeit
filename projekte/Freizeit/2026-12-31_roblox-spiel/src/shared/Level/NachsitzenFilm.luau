-- Schlüsselbilder für Klasse 1a, Weltkoordinaten in Studs. Die Tafel schaut nach +Z.
local M = {schreck=36.4}
local nah = {{0,{-48,6.2,6.5},{-48,6.2,.9},47}}
local function szene(name,von,bis,stand,text,kamera)
    return {name=name,von=von,bis=bis,stand=stand,text=text,kamera=kamera or nah}
end
M.Filme = {lang={dauer=48,einstellungen={
    szene("Fenster",0,3,2.87,"Vor vielen Jahren, in einer Schule …"),
    szene("Klasse",3,9,8.5,"Herr Roan war streng, aber er mochte seine Klasse."),
    szene("Versprechen",9,14,13,"„Bin gleich wieder da“, sagte er."),
    szene("Heimweg",14,20,18,"Er vergaß die Zeit."),
    szene("Warten",20,26,25.5,"Und er wartete."),
    szene("Rückfahrt",26,31,30.9,"Damit es nicht so leer war, malte er sie alle an.",
        {{0,{-48,6.2,6.5},{-48,6.2,.9},47},{4.9,{-46.2,5.2,15},{-48,5.7,1},40}}),
    szene("Hand",31,35,34.8,"Eines Nachts meldete sich jemand.",
        {{3.8,{-44.9,6.5,6.8},{-46.3,6.2,.9},39}}),
    szene("Schiefer",35,39,37.9,nil,{{2.9,{-49.02,5.84,7.32},{-49.38,6.28,3.55},43}}),
    szene("Heute",39,44,43.6,"Heute ist die Klasse wieder voll."),
    szene("Aufwachen",44,48,47,"Setzen.",{{3,{-46.95,3.48,14.05},{-48,5.05,1},44}}),
}}}
return M
