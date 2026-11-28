package.path = "./?.lua;./?/init.lua;" .. package.path
local m = require("lead_round_robin")
local fail = 0
local function check(name, ok) print((ok and "ok   " or "FAIL ") .. name); if not ok then fail = fail + 1 end end
local leads = {}
for i = 1, 8 do leads[i] = "L" .. i end
local res, counts = m.assign(leads, m.parse_reps("Ana:2,Ben:1,Cy:1"))
check("every lead assigned once", #res == 8)
check("weights give 4, 2, 2", counts[1].count == 4 and counts[2].count == 2 and counts[3].count == 2)
check("same input, same answer", m.format(m.assign(leads, m.parse_reps("Ana:2,Ben:1,Cy:1"))) == m.format(res, counts, {}))
check("spread out, not in blocks", res[1].rep ~= res[2].rep or res[2].rep ~= res[3].rep)
local r2, c2, skipped = m.assign(leads, m.parse_reps("Ana:1:2,Ben:1:2"))
check("caps stop assignment", c2[1].count == 2 and c2[2].count == 2 and #r2 == 4)
check("extra leads reported unassigned", #skipped == 4 and skipped[1] == "L5")
local r3, c3 = m.assign(leads, m.parse_reps("Ana:1:1,Ben:1"))
check("a capped rep hands the rest to the others", c3[1].count == 1 and c3[2].count == 7)
check("weight defaults to 1", m.parse_reps("Ana,Ben")[2].weight == 1)
check("cap parsed", m.parse_reps("Ana:3:5")[1].cap == 5)
check("empty reps rejected", not pcall(m.parse_reps, ""))
check("zero weight rejected", not pcall(m.assign, leads, { { name = "A", weight = 0 } }))
check("duplicate rep rejected", not pcall(m.assign, leads, { { name = "A", weight = 1 }, { name = "A", weight = 1 } }))
check("fractional cap rejected", not pcall(m.assign, leads, { { name = "A", weight = 1, cap = 1.5 } }))
print(m.format(m.assign(leads, m.parse_reps("Ana:2,Ben:1,Cy:1"))))
os.exit(fail)
