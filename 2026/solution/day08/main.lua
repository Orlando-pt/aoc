local Solution = {}
local utils = require("util.utils")

--- Find the iteration containing a given 1-based position.
---@param position integer
---@param seedLength integer
---@return integer
local function findIteration(position, seedLength)
  local low  = 1
  local high = 1

  -- Find an upper bound.
  while seedLength + high * (high + 1) / 2 < position do
    high = high * 2
  end

  -- Binary search for the smallest valid iteration
  while low < high do
    local mid = math.floor((low + high) / 2)
    local endPosition = seedLength + mid * (mid + 1) / 2

    if endPosition >= position then
      high = mid
    else
      low = mid + 1
    end
  end

  return low
end

--- Trace a position backwards until it belongs to the seed.
---@param position integer
---@param seedLength integer
---@return integer
local function findOriginalPosition(position, seedLength)
  while position > seedLength do
    local n = findIteration(position, seedLength)

    -- First position of the appended block
    local blockStart = seedLength + n * (n - 1) / 2 + 1

    -- Position inside the reversed block
    local offset = position - blockStart

    -- Map back to the original password
    position = 2 * n - 1 - offset
  end

  return position
end

---@param lines string[]
---@return string
function Solution.part1(lines)
  local seed = utils.splitStr(lines[1], " ")[2]
  local start = utils.splitStr(lines[2], " ")[3]
  local length = utils.splitStr(lines[3], " ")[3]

  local password = seed
  local n = 1

  while #password < start + length do
    local portion = password:sub(n, n + n - 1)
    password = password .. string.reverse(portion)

    n = n + 1
  end

  return password:sub(start, start + length - 1)
end

---@param lines string[]
---@return string
function Solution.part2(lines)
  local seed = utils.splitStr(lines[1], " ")[2]
  local start = utils.splitStr(lines[2], " ")[3]
  local length = utils.splitStr(lines[3], " ")[3]

  start = start + 100000000000000
  local password = {}

  for i = start, start + length - 1 do
    local originalPosition = findOriginalPosition(i, #seed)

    password[#password + 1] = seed:sub(originalPosition, originalPosition)
  end

  return table.concat(password)
end

return Solution
