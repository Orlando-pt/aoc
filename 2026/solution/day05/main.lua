local Solution = {}

---@param current integer
---@param button string
---@return integer
local function applyButton(current, button)
  local res = 0

  if button == "[oct]" then
    res = tonumber(string.format("%o", current))
  elseif button == "[bksp]" then
    res = math.floor(current / 10)
  elseif button:find("*", 1, true) then
    res = current * tonumber(button:sub(3, #button - 1))
  elseif button:find("/", 1, true) then
    res = math.floor(current / tonumber(button:sub(3, #button - 1)))
  elseif button:find("->", 1, true) then
    local a, b = button:match("%[(%d+)%->(%d+)%]")

    local replaced = tostring(current):gsub(a, b)
    res = tonumber(replaced)
  else
    res = tonumber(current .. button:sub(2, #button - 1))
  end

  if res > 9999 then
    return current
  end

  return res
end

---@param lines string[]
---@return string[]
local function getButtons(lines)
  local buttons = {}

  for button in lines[1]:gmatch("%[.-%]") do
    table.insert(buttons, button)
  end

  return buttons
end

---@param buttons string[]
---@return integer
local function makePermutationsMax3(buttons)
  local numbers = {
    [0] = true
  }

  for a = 1, #buttons do
    local firstLevel = applyButton(0, buttons[a])
    numbers[firstLevel] = true

    for b = 1, #buttons do
      local secondLevel = applyButton(firstLevel, buttons[b])
      numbers[secondLevel] = true

      for c = 1, #buttons do
        local current = applyButton(secondLevel, buttons[c])
        numbers[current] = true
      end
    end
  end

  local res = 0
  for n in pairs(numbers) do
    res = res + n
  end

  return res
end

---@param buttons string[]
---@return integer
local function calculateAllReachableNumbers(buttons)
  local visited = {
    [0] = true
  }

  local queue = { 0 }
  local head = 1

  while head <= #queue do
    local current = queue[head]
    head = head + 1

    for _, button in ipairs(buttons) do
      local nextValue = applyButton(current, button)

      if not visited[nextValue] then
        visited[nextValue] = true
        table.insert(queue, nextValue)
      end
    end
  end

  local res = 0
  for n in pairs(visited) do
    res = res + n
  end

  return res
end

---@param lines string[]
---@return integer
function Solution.part1(lines)
  local buttons = getButtons(lines)
  return makePermutationsMax3(buttons)
end

---@param lines string[]
---@return integer
function Solution.part2(lines)
  local buttons = getButtons(lines)
  return calculateAllReachableNumbers(buttons)
end

return Solution
