local Solution = {}

local DIRECTIONS = {
  { dx = 0,  dy = -1, bit = 1 }, -- Up
  { dx = 1,  dy = 0,  bit = 2 }, -- Right
  { dx = 0,  dy = 1,  bit = 4 }, -- Down
  { dx = -1, dy = 0,  bit = 8 }, -- Left
}

local OPPOSITE = {
  [1] = 4,
  [2] = 8,
  [4] = 1,
  [8] = 2,
}

local TRACES = {
  ["|"] = 1 + 4,
  ["-"] = 2 + 8,
  ["F"] = 2 + 4,
  ["7"] = 4 + 8,
  ["L"] = 1 + 2,
  ["J"] = 1 + 8,
}

local TRACE_BY_MASK = {
  [5] = "|",
  [10] = "-",
  [6] = "F",
  [12] = "7",
  [3] = "L",
  [9] = "J",
}

local TRACE_TIMES = {
  ["|"] = 2,
  ["-"] = 3,
  ["F"] = 5,
  ["7"] = 7,
  ["L"] = 11,
  ["J"] = 13,
}

local function createUnionFind()
  local parent = {}
  local rank = {}
  local count = 0

  local function add(value)
    parent[value] = value
    rank[value] = 0
    count = count + 1
  end

  local function find(value)
    if parent[value] ~= value then
      parent[value] = find(parent[value])
    end

    return parent[value]
  end

  local function union(a, b)
    local rootA = find(a)
    local rootB = find(b)

    if rootA == rootB then
      return false
    end

    if rank[rootA] < rank[rootB] then
      rootA, rootB = rootB, rootA
    end

    parent[rootB] = rootA

    if rank[rootA] == rank[rootB] then
      rank[rootA] = rank[rootA] + 1
    end

    count = count - 1
    return true
  end

  return {
    add = add,
    find = find,
    union = union,
    count = function()
      return count
    end,
  }
end

local function createGrid(lines)
  local grid = {}
  local width = #lines[1]
  local height = #lines

  for y, line in ipairs(lines) do
    for x = 1, width do
      local id = (y - 1) * width + x

      grid[id] = {
        x = x,
        y = y,
        char = line:sub(x, x),
      }
    end
  end

  return grid, width, height
end

local function getId(x, y, width)
  return (y - 1) * width + x
end

local function getNeighbors(id, width, height)
  local x = ((id - 1) % width) + 1
  local y = math.floor((id - 1) / width) + 1

  local result = {}

  for _, direction in ipairs(DIRECTIONS) do
    local nx = x + direction.dx
    local ny = y + direction.dy

    if nx >= 1 and nx <= width and ny >= 1 and ny <= height then
      result[#result + 1] = {
        id = getId(nx, ny, width),
        bit = direction.bit,
        opposite = OPPOSITE[direction.bit],
      }
    end
  end

  return result
end

local function createSolver(grid, width, height)
  local connected = {}
  local undecided = {}
  local pending = {}
  local head = 1

  local segments = createUnionFind()

  local function enqueue(id)
    pending[#pending + 1] = id
  end

  -- Initialize all non-obstructed cells.
  for id, cell in pairs(grid) do
    if cell.char ~= "#" then
      connected[id] = {}
      undecided[id] = {}

      segments.add(id)

      for _, neighbor in ipairs(getNeighbors(id, width, height)) do
        if grid[neighbor.id].char ~= "#" then
          undecided[id][neighbor.id] = true
        end
      end

      enqueue(id)
    end
  end

  local function degree(id)
    local count = 0

    for _ in pairs(connected[id]) do
      count = count + 1
    end

    return count
  end

  local function undecidedCount(id)
    local count = 0

    for _ in pairs(undecided[id]) do
      count = count + 1
    end

    return count
  end

  -- Convert two connected neighbors into a trace character.
  local function placeTrace(id)
    local mask = 0
    local cell = grid[id]

    for neighborId in pairs(connected[id]) do
      local neighbor = grid[neighborId]

      if neighbor.x < cell.x then
        mask = mask + 8
      elseif neighbor.x > cell.x then
        mask = mask + 2
      elseif neighbor.y < cell.y then
        mask = mask + 1
      else
        mask = mask + 4
      end
    end

    local trace = TRACE_BY_MASK[mask]

    assert(trace, "Invalid trace mask: " .. mask)

    cell.char = trace
  end

  -- Decide whether two adjacent cells connect.
  local function decideEdge(a, b, connect)
    if not undecided[a] or not undecided[a][b] then
      return
    end

    undecided[a][b] = nil
    undecided[b][a] = nil

    if connect then
      assert(degree(a) < 2, "Cell has more than two connections")
      assert(degree(b) < 2, "Cell has more than two connections")

      local merged = segments.union(a, b)

      if not merged then
        assert(segments.count() == 1, "Premature loop detected")
      end

      connected[a][b] = true
      connected[b][a] = true
    end

    enqueue(a)
    enqueue(b)

    if degree(a) == 2 then
      placeTrace(a)
    end

    if degree(b) == 2 then
      placeTrace(b)
    end
  end

  -- Decide every undecided edge of a cell.
  local function decideEdgesOf(id, shouldConnect)
    local neighbors = {}

    for other in pairs(undecided[id]) do
      neighbors[#neighbors + 1] = other
    end

    for _, other in ipairs(neighbors) do
      decideEdge(id, other, shouldConnect(other))
    end
  end


  -- Initialize already-known traces.
  for id, cell in pairs(grid) do
    local mask = TRACES[cell.char]

    if mask then
      local neighbors = getNeighbors(id, width, height)

      for _, neighbor in ipairs(neighbors) do
        local required = math.floor(mask / neighbor.bit) % 2 == 1

        local other = grid[neighbor.id]

        if required then
          assert(other and other.char ~= "#", "Known trace points outside the board or into an obstruction")

          decideEdge(id, neighbor.id, true)
        end
      end

      -- All other edges are not necessarily rejected here:
      -- the cell may have more than two neighbouring positions,
      -- but only two are required.
      decideEdgesOf(id, function(other)
        for _, neighbor in ipairs(neighbors) do
          if neighbor.id == other then
            return math.floor(mask / neighbor.bit) % 2 == 1
          end
        end

        return false
      end)
    end
  end

  local function repair()
    while head <= #pending do
      local id = pending[head]
      head = head + 1

      local connectedCount = degree(id)
      local undecidedCountValue = undecidedCount(id)

      assert(connectedCount + undecidedCountValue >= 2, "Cell cannot have two connections")

      assert(connectedCount <= 2, "Cell has more than two connections")

      -- Already has two connections: reject all others.
      if connectedCount == 2 then
        decideEdgesOf(id, function()
          return false
        end)

        -- Exactly two possible connections remain: accept both.
      elseif connectedCount + undecidedCountValue == 2 then
        decideEdgesOf(id, function()
          return true
        end)
      end
    end

    -- Reset queue so future propagation can start cleanly.
    pending = {}
    head = 1
  end

  local function preventPrematureLoops()
    if segments.count() == 1 then
      return false
    end

    local changed = false

    for id in pairs(connected) do
      local neighbors = {}

      for other in pairs(undecided[id]) do
        neighbors[#neighbors + 1] = other
      end

      for _, other in ipairs(neighbors) do
        if segments.find(id) == segments.find(other) then
          decideEdge(id, other, false)
          changed = true
        end
      end
    end

    return changed
  end

  return {
    repair = repair,
    preventPrematureLoops = preventPrematureLoops,
    connected = connected,
    segments = segments,
    degree = degree,
  }
end

local function solve(lines, part2)
  local grid, width, height = createGrid(lines)

  local solver = createSolver(grid, width, height)

  solver.repair()

  if part2 then
    while solver.preventPrematureLoops() do
      solver.repair()
    end

    assert(solver.segments.count() == 1, "Not all traces belong to one connected component")

    for id in pairs(solver.connected) do
      assert(solver.degree(id) == 2, "Unresolved trace at " .. id)
    end
  end

  local total = 0

  for _, cell in pairs(grid) do
    local cost = TRACE_TIMES[cell.char]

    if cost then
      local row = cell.y - 1
      local column = cell.x - 1

      total = total + cost * (1 + row + 1000 * column)
    end
  end

  return total
end

---@param lines string[]
---@return integer
function Solution.part1(lines)
  return solve(lines, false)
end

---@param lines string[]
---@return integer
function Solution.part2(lines)
  return solve(lines, true)
end

return Solution
