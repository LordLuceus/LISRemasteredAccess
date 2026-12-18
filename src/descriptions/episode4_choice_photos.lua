-- The Choices book uses one picture per decision. Activation facts can
-- remove rows. Identify the complete group of English labels, independently
-- of percentages, selected outcome, column and the order of the widgets.
local text = require("core.text")
local major, minor = {}, {}

local function signature(labels)
    for i, label in ipairs(labels) do
        labels[i] = text.clean(label):gsub("^%-+%s*", ""):gsub("’", "'")
    end
    table.sort(labels)
    return table.concat(labels, "\0")
end

local function register(page, key, ...)
    page[signature({...})] = "stats_e4_" .. key
end

register(major, "chloe", "You accepted Chloe's request.", "You refused Chloe's request.")
register(major, "warren", "You let Warren beat up Nathan.", "You stopped Warren from beating up Nathan.")
register(major, "frank", "Chloe killed Frank.", "Chloe wounded Frank.", "No one got hurt.")
register(major, "victoria", "Victoria believed your warning.", "Victoria didn't believe your warning.",
    "You didn’t warn Victoria.")

register(minor, "jay", "You saved the blue jay.", "You let the blue jay die.")
register(minor, "nest", "You disturbed the bird’s nest.", "You didn’t disturb the bird’s nest.")
register(minor, "locker", "You found David’s code.", "You got David’s files in another way.")
register(minor, "kate", "Kate helped you find Nathan’s room.", "Kate didn’t help you.")
register(minor, "daniel", "You motivated Daniel to attend the Vortex Club party.",
    "You didn't motivate Daniel to attend the Vortex Club party.")
register(minor, "slate", "You left a message on Warren’s slate.", "You didn’t leave a message on Warren’s slate.")
register(minor, "pin", "You figured out Nathan’s PIN code.", "You didn’t figure out Nathan’s PIN code.")
register(minor, "alyssa", "You helped Alyssa.", "You didn’t help Alyssa.")

return function(page, outcomes)
    if page.episode ~= "Dark Room" then return end
    local labels = {}
    for i, outcome in ipairs(outcomes) do labels[i] = outcome.text end
    return (page.major and major or minor)[signature(labels)]
end
