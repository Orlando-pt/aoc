local Solution = {}

---@param locations table<string, string>
---@param current string
---@return string
local function findCoordinates(locations, current)
  local currentInstruction = locations[current]

  if currentInstruction:find("is at") then
    return currentInstruction:match(".* (.*)")
  elseif currentInstruction:find(" from ") then
    local x, y, nextLocation = currentInstruction:match("is ([+-]?%d+),([+-]?%d+) from (%w+)")
    local coordinates = findCoordinates(locations, nextLocation)
    local x1, y1 = coordinates:match("([+-]?%d+),([+-]?%d+)")

    return string.format("%d,%d", x + x1, y + y1)
  elseif currentInstruction:find("is between") then
    local next1, next2 = currentInstruction:match("between (%w+) and (%w+)")

    local coords1 = findCoordinates(locations, next1)
    local coords2 = findCoordinates(locations, next2)

    local x1, y1 = coords1:match("([+-]?%d+),([+-]?%d+)")
    local x2, y2 = coords2:match("([+-]?%d+),([+-]?%d+)")

    local x, y = math.floor((x1 + x2) / 2), math.floor((y1 + y2) / 2)
    return string.format("%d,%d", x, y)
  end

  error("Unknown instruction: " .. currentInstruction)
end

---@param lines string[]
---@return table<string, string>
local function getLocations(lines)
  local locations = {}

  for _, line in ipairs(lines) do
    local pos = line:find(" ", 1, true)

    locations[line:sub(1, pos - 1)] = line:sub(pos + 1)
  end

  return locations
end

-- Add a coefficient to a sparse equation.
local function addCoefficient(coefficients, variable, value)
  local result = (coefficients[variable] or 0) + value

  if result == 0 then
    coefficients[variable] = nil
  else
    coefficients[variable] = result
  end
end

-- Parse instructions into linear equations.
--
-- A is at x,y:
--     A = (x,y)
--
-- A is dx,dy from B:
--     A - B = (dx,dy)
--
-- A is between B and C:
--     2A - B - C = (0,0)

local function parseEquations(lines)
  local equations = {}
  local names = {}

  local function register(name)
    names[name] = true
  end

  for _, line in ipairs(lines) do
    local target, x, y = line:match("^(%w+) is at ([+-]?%d+),([+-]?%d+)$")

    if target then
      register(target)

      table.insert(equations, {
        coefficients = {
          [target] = 1
        },
        x = tonumber(x),
        y = tonumber(y)
      })
    else
      local dx, dy, reference

      target, dx, dy, reference = line:match("^(%w+) is ([+-]?%d+),([+-]?%d+) from (%w+)$")

      if target then
        register(target)
        register(reference)

        table.insert(equations, {
          coefficients = {
            [target] = 1,
            [reference] = -1
          },
          x = tonumber(dx),
          y = tonumber(dy)
        })
      else
        local first, second

        target, first, second = line:match("^(%w+) is between (%w+) and (%w+)$")

        if target then
          register(target)
          register(first)
          register(second)

          local coefficients = {}

          addCoefficient(coefficients, target, 2)
          addCoefficient(coefficients, first, -1)
          addCoefficient(coefficients, second, -1)

          table.insert(equations, {
            coefficients = coefficients,
            x = 0,
            y = 0
          })
        else
          error("Could not parse instruction: " .. line)
        end
      end
    end
  end

  return equations, names
end

-- Eliminate an existing pivot from an equation.
local function eliminate(row, pivotRow, pivot)
  local factor = row.coefficients[pivot] / pivotRow.coefficients[pivot]

  for variable, coefficient in pairs(pivotRow.coefficients) do
    addCoefficient(
      row.coefficients,
      variable,
      -factor * coefficient
    )
  end

  row.x = row.x - factor * pivotRow.x
  row.y = row.y - factor * pivotRow.y
end

-- Find the smallest variable index in an equation.
local function findPivot(coefficients, indices)
  local pivot = nil
  local smallest = math.huge

  for variable in pairs(coefficients) do
    local index = indices[variable]

    if index < smallest then
      smallest = index
      pivot = variable
    end
  end

  assert(pivot, "No pivot found.")
  return pivot
end

-- Sparse Gaussian elimination.
local function solveEquations(equations, names, target)
  local variables = {}

  for name in pairs(names) do
    if name ~= target then
      table.insert(variables, name)
    end
  end

  table.sort(variables)

  -- X is deliberately the last variable.
  table.insert(variables, target)

  local indices = {}

  for i, name in ipairs(variables) do
    indices[name] = i
  end

  -- Each pivot variable maps to its equation.
  local basis = {}

  for _, equation in ipairs(equations) do
    local row = {
      coefficients = {},
      x = equation.x,
      y = equation.y
    }

    for variable, coefficient in pairs(equation.coefficients) do
      row.coefficients[variable] = coefficient
    end

    -- Reduce against existing pivots.
    while next(row.coefficients) ~= nil do
      local pivot = findPivot(row.coefficients, indices)
      local pivotRow = basis[pivot]

      if pivotRow then
        eliminate(row, pivotRow, pivot)
      else
        basis[pivot] = row
        break
      end
    end

    -- Check for inconsistent equations.
    if next(row.coefficients) == nil then
      assert(
        math.abs(row.x) < 1e-7 and math.abs(row.y) < 1e-7,
        "Inconsistent equations"
      )
    end
  end

  -- Since target is the last variable, its pivot equation
  -- must contain only target.
  local targetRow = basis[target]

  assert(targetRow, "Could not uniquely determine " .. target)

  local coefficient = targetRow.coefficients[target]

  local x = targetRow.x / coefficient
  local y = targetRow.y / coefficient

  return math.floor(x), math.floor(y)
end

---@param lines string[]
---@return string
function Solution.part1(lines)
  local locations = getLocations(lines)

  return findCoordinates(locations, "SHOVEL")
end

---@param lines string[]
---@return string
function Solution.part2(lines)
  local equations, names = parseEquations(lines)

  local x, y = solveEquations(equations, names, "X")

  return string.format("%d,%d", x, y)
end

return Solution
