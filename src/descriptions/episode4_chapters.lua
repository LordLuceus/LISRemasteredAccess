-- Match the displayed English title. The two downstairs visits use the
-- same level but the chapter cards show different photos.
local cards = {
    ["Episode 4: Dark Room"] = "chapter_e4_cover",
    ["Episode 4: Alternative Beach"] = "chapter_e4_shore",
    ["Episode 4: Alternative Chloe's Room"] = "chapter_e4_bedroom",
    ["Episode 4: Alternative Chloe's House - Downstairs"] = "chapter_e4_downstairs",
    ["Episode 4: Alternative Chloe's House - Upstairs"] = "chapter_e4_upstairs",
    ["Episode 4: Alternative Chloe's House -Downstairs with the morphine"] = "chapter_e4_return",
    ["Episode 4: Chloe's House - Focus"] = "chapter_e4_focus",
    ["Episode 4: Chloe's House - Upstairs"] = "chapter_e4_room",
    ["Episode 4: Chloe's House - Downstairs"] = "chapter_e4_house",
    ["Episode 4: Hospital"] = "chapter_e4_hospital",
    ["Episode 4: Dormitories"] = "chapter_e4_dormitories",
    ["Episode 4: Boys' Dormitories"] = "chapter_e4_boys",
    ["Episode 4: Main Campus"] = "chapter_e4_campus",
    ["Episode 4: Beach"] = "chapter_e4_beach",
    ["Episode 4: Chloe's House - Investigation"] = "chapter_e4_investigation",
    ["Episode 4: Old Barn"] = "chapter_e4_barn",
    ["Episode 4: Junkyard"] = "chapter_e4_junkyard",
    ["Episode 4: Parking Lot"] = "chapter_e4_parking",
    ["Episode 4: Swimming Pool - Party"] = "chapter_e4_party",
    ["Episode 4: Junkyard - Evening"] = "chapter_e4_evening",
}

return function(title)
    if type(title) ~= "string" then return end
    return cards[title:gsub("’", "'"):gsub("%s+$", "")]
end
