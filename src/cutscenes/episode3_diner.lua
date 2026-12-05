-- Frank, Nathan and Officer Berry unlock topics as Max learns facts on rewind.
-- The HUD displays a page of topics at a time, with its own navigation buttons.
local topics = {
    cop = {
        ["Weird town."]=true, ["Kate Marsh."]=true, ["David Madsen."]=true,
        ["Rachel and Frank."]=true, ["Frank's dog."]=true, ["Prescott deal."]=true,
        ["Nathan Prescott."]=true,
    },
    frank = {
        ["RV keys."]=true, ["David is after the gun."]=true, ["Chloe's debt."]=true,
        ["Saved Dogs."]=true, ["Buy drugs."]=true, ["Rachel's Photo."]=true,
    },
    nathan = {
        ["Your father."]=true, ["Kate Marsh."]=true, ["Drugs for sale."]=true,
        ["Cop's information."]=true, ["Blood oath."]=true, ["Rachel and Frank."]=true,
    },
}
local navigation = {["[Next]"]=true, ["[Previous]"]=true, ["[Leave]"]=true}

return function(labels)
    local page, topics_on_page = false, {}
    for _, label in ipairs(labels) do
        if navigation[label] then page = true
        else topics_on_page[#topics_on_page + 1] = label end
    end
    if not page or #topics_on_page == 0 then return end
    local match
    for speaker, available in pairs(topics) do
        local fits = true
        for _, label in ipairs(topics_on_page) do
            if not available[label] then fits = false break end
        end
        if fits then
            if match then return end
            match = speaker
        end
    end
    if match then return "scene_e3_choice_diner_" .. match end
end
