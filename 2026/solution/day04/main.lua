local Solution = {}

---@param line string
---@return integer
local function getShortestNrOfInstructions(line)
  for portion = 1, #line do
    local required = {}
    local valid = true

    for i = 1, #line do
      local color = line:sub(i, i)

      if color ~= "?" then
        -- -1 and +1 because lua indexes start at 1
        local position = ((i - 1) % portion) + 1

        if required[position] and required[position] ~= color then
          valid = false
          break
        end

        required[position] = color
      end
    end

    if valid then
      return portion
    end
  end

  return #line
end

---@param lines string[]
---@return integer
function Solution.part1(lines)
  local res = 0

  for _, line in ipairs(lines) do
    local lineRes = getShortestNrOfInstructions(line)
    res = res + lineRes
  end

  return res
end

---@param lines string[]
---@return integer
function Solution.part2(lines)
  local bigLine = ""

  for _, line in ipairs(lines) do
    bigLine = bigLine .. line
  end

  return getShortestNrOfInstructions(bigLine)
end

return Solution
