local Solution = {}

local function calculate(lines, descending)
  local occurrences = {}

  for _, line in ipairs(lines) do
    local id = tonumber(line)
    occurrences[id] = (occurrences[id] or 0) + 1
  end

  local sorted = {}

  for id, count in pairs(occurrences) do
    table.insert(sorted, {
      id = id,
      nrOfOccurrences = count
    })
  end

  table.sort(sorted, function(a, b)
    if descending then
      return a.nrOfOccurrences > b.nrOfOccurrences
    end

    return a.nrOfOccurrences < b.nrOfOccurrences
  end)

  local res = 1

  for i = 1, 3 do
    res = res * sorted[i].id
  end

  return res
end

---@param lines string[]
---@return integer
function Solution.part1(lines)
  return calculate(lines, true)
end

---@param lines string[]
---@return integer
function Solution.part2(lines)
  return calculate(lines, false)
end

return Solution
