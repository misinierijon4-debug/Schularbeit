local film=dofile('src/shared/Level/KirmesFilm.luau')
local fr=dofile('src/shared/Level/KirmesFilmTexte.luau')
local function zeit(t)
    return string.format('00:00:%02d,%03d',math.floor(t),math.floor(1000*t+.5)%1000)
end
for name,texte in pairs({Lang=film.texte,Kurz=film.kurztexte}) do
    for _,lang in ipairs({'de','fr'}) do
        local f=assert(io.open(name..lang..'.srt','w'))
        for i,v in ipairs(texte) do
            f:write(i,'\n',zeit(v[1]),' --> ',zeit(v[2]),'\n',lang=='fr' and fr[v[3]] or v[3],'\n\n')
        end
        f:close()
    end
end
for _,plan in ipairs(film.runden) do
    for _,lang in ipairs({'de','fr'}) do
        local f=assert(io.open(plan.name..lang..'.srt','w'))
        for i,v in ipairs(plan.texte) do
            f:write(i,'\n',zeit(v[1]),' --> ',zeit(v[2]),'\n',lang=='fr' and fr[v[3]] or v[3],'\n\n')
        end
        f:close()
    end
end
