-- EpisodeDef4's four major and eight nonempty minor choices.
package.path = "src/?.lua;" .. package.path
local decisions = {
    {true, "chloe", "You accepted Chloe's request.", "You refused Chloe's request."},
    {true, "warren", "You let Warren beat up Nathan.", "You stopped Warren from beating up Nathan."},
    {true, "frank", "Chloe killed Frank.", "Chloe wounded Frank.", "No one got hurt."},
    {true, "victoria", "Victoria believed your warning.", "Victoria didn't believe your warning.", "You didn’t warn Victoria."},
    {false, "jay", "You saved the blue jay.", "You let the blue jay die."},
    {false, "nest", "You disturbed the bird’s nest.", "You didn’t disturb the bird’s nest."},
    {false, "locker", "You found David’s code.", "You got David’s files in another way."},
    {false, "kate", "Kate helped you find Nathan’s room.", "Kate didn’t help you."},
    {false, "daniel", "You motivated Daniel to attend the Vortex Club party.", "You didn't motivate Daniel to attend the Vortex Club party."},
    {false, "slate", "You left a message on Warren’s slate.", "You didn’t leave a message on Warren’s slate."},
    {false, "pin", "You figured out Nathan’s PIN code.", "You didn’t figure out Nathan’s PIN code."},
    {false, "alyssa", "You helped Alyssa.", "You didn’t help Alyssa."},
}
local english = require("lang.en")
local photos = require("descriptions.episode4_choice_photos")
local stats = assert(loadfile("src/menus/choice_stats.lua"))()
local language = "en"
stats.language = function() return language end
stats.clean = require("core.text").clean
stats.text = function(key, fields)
    return (english[key]:gsub("{(%w+)}", function(name) return tostring(fields[name]) end))
end
local checks = 0
local function check(ok, label)
    assert(ok, label)
    checks = checks + 1
end

for _, decision in ipairs(decisions) do
    local major, name = decision[1], decision[2]
    local key = "stats_e4_" .. name
    local rows = {}
    -- Order on the page and the native text formatting can vary.
    for i = #decision, 3, -1 do
        rows[#rows + 1] = {text = "- " .. decision[i]:gsub("’", "'") .. " ", pct = "25", player = i == 3}
    end
    local page = {episode = "Dark Room", world = true, major = major, decisions = {rows}}
    check(photos(page, rows) == key and english[key], name .. " registered and translated")
    local cursor = stats.cursor()
    local first = cursor:update(page)
    local outcome = assert(first:find("your choice.", 1, true))
    check(first:find(english[key], outcome, true) and first:find("1 of 1$"), name .. " after outcomes")
    rows[1].pct = "48"
    check(not cursor:update(page), name .. " no repetition on percentage refresh")
    local current = cursor:current()
    check(current:find("48 percent") and current:find(english[key], 1, true), name .. " reread")
    page.world = false
    check(cursor:update(page):find(english[key], 1, true), name .. " Friends page")
    language = "fr"
    check(not cursor:current():find(english[key], 1, true), name .. " language gate")
    language = "en"
    page.episode = "Chrysalis"
    check(not photos(page, rows), name .. " episode gate")
    page.episode, page.major = "Dark Room", not major
    check(not photos(page, rows), name .. " page gate")
    page.major, rows[1] = major, {text = "Unknown outcome."}
    check(not photos(page, rows), name .. " wrong group")
end
local slate = english.stats_e4_slate
check(slate:find("Cu.*Te"), "element symbols on the slate")
check(english.stats_e4_kate:find("I know you will", 1, true), "texts on the phone")
check(not photos({episode="Dark Room", major=false}, {}), "no photo for an empty slot")
print("Episode 4 choice photos: " .. checks .. " checks passed")
return checks
