-- Weighted round-robin lead assignment with optional caps (smooth weighted round-robin).
local M = {}

-- reps: list of { name = "Ana", weight = 2, cap = 3 (optional) }
function M.assign(leads, reps)
  if #reps == 0 then error("give at least one rep", 0) end
  local state, seen = {}, {}
  for i, r in ipairs(reps) do
    if seen[r.name] then error("rep " .. r.name .. " is listed twice", 0) end
    seen[r.name] = true
    if type(r.weight) ~= "number" or r.weight <= 0 then error("weight of " .. r.name .. " must be above 0", 0) end
    if r.cap ~= nil and (type(r.cap) ~= "number" or r.cap < 0 or r.cap % 1 ~= 0) then error("cap of " .. r.name .. " must be a whole number of 0 or more", 0) end
    state[i] = { name = r.name, weight = r.weight, cap = r.cap, current = 0, count = 0 }
  end
  local result, skipped = {}, {}
  for _, lead in ipairs(leads) do
    local total, best = 0, nil
    for _, s in ipairs(state) do
      if s.cap == nil or s.count < s.cap then
        s.current = s.current + s.weight
        total = total + s.weight
        if best == nil or s.current > best.current then best = s end
      end
    end
    if best == nil then
      skipped[#skipped + 1] = lead
    else
      best.current = best.current - total
      best.count = best.count + 1
      result[#result + 1] = { lead = lead, rep = best.name }
    end
  end
  local counts = {}
  for _, s in ipairs(state) do counts[#counts + 1] = { name = s.name, count = s.count, cap = s.cap } end
  return result, counts, skipped
end

-- "Ana:2,Ben:1,Cy:1" with optional caps "Ana:2:5" (name:weight:cap). Weight defaults to 1.
function M.parse_reps(text)
  local reps = {}
  for item in tostring(text):gmatch("[^,]+") do
    local name, w, cap = item:match("^%s*([^:]+):?([^:]*):?([^:]*)%s*$")
    if not name or name == "" then error("bad rep " .. item, 0) end
    local weight = w == "" and 1 or tonumber(w)
    if not weight then error("bad weight in " .. item, 0) end
    local capn
    if cap ~= "" then capn = tonumber(cap); if not capn then error("bad cap in " .. item, 0) end end
    reps[#reps + 1] = { name = name, weight = weight, cap = capn }
  end
  if #reps == 0 then error("give at least one rep", 0) end
  return reps
end

function M.format(result, counts, skipped)
  local out = {}
  for _, r in ipairs(result) do out[#out + 1] = r.lead .. " -> " .. r.rep end
  local parts = {}
  for _, c in ipairs(counts) do parts[#parts + 1] = c.name .. " " .. c.count .. (c.cap and (" of " .. c.cap) or "") end
  out[#out + 1] = "totals: " .. table.concat(parts, ", ")
  if #skipped > 0 then out[#out + 1] = "unassigned (all caps reached): " .. table.concat(skipped, ", ") end
  return table.concat(out, "\n")
end

return M
