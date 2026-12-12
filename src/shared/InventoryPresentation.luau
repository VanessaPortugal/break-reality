-- Presentation-only catalog. Empty asset slots are intentional: no external assets.
-- Stable IDs match the gameplay catalog; UI/visual adapters may consume this later.
local function item(label,description,glyph)
    return table.freeze({label=label,description=description,glyph=glyph,icon="",modelKey="",animation="",sound="",effectKey=""})
end
return table.freeze({
    properties=table.freeze({
        Elasticity=item("Elasticidade","Quiques controlados","E"),
        Antigravity=item("Antigravidade","Elevação e flutuação","A"),
        Propulsion=item("Propulsão","Impulso direcional","P"),
    }),
    recipes=table.freeze({
        ["Antigravity+Elasticity"]=item("Salto flutuante","Elasticidade + Antigravidade","SF"),
        ["Elasticity+Propulsion"]=item("Ricochete","Elasticidade + Propulsão","R"),
        ["Antigravity+Propulsion"]=item("Voo curto","Antigravidade + Propulsão","VC"),
    }),
    challenges=table.freeze({
        first_discovery=item("Primeira descoberta","Descubra uma propriedade • 20 XP / 5 créditos","1"),
        first_activation=item("Experimento inicial","Ative seu cubo • 40 XP / 10 créditos + Antigravidade","2"),
        explore_beacon=item("Explore o laboratório","Encontre o terminal verde • 35 XP / 10 créditos + Propulsão","3"),
        first_recipe=item("Alquimia","Aplique duas propriedades distintas • 50 XP / 15 créditos","4"),
        combined_activation=item("Quebre a realidade","Ative uma combinação • 60 XP / 20 créditos","5"),
    }),
})
