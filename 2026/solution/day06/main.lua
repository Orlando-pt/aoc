local Solution = {}
local utils = require("util.utils")

local ANCHORS = {
  ["1"] = { x = 47, y = 30 },
  ["2"] = { x = 29, y = 59 },
  ["3"] = { x = 56, y = 35 },
}

local TEST_ANCHORS = {
  ["1"] = { x = 11, y = 20 },
  ["2"] = { x = 10, y = 22 },
  ["3"] = { x = 12, y = 20 },
}

---@param lines string[]
---@return table<string, string[]>
local function buildGraph(lines)
  local paths = {}

  for _, line in ipairs(lines) do
    local parts = utils.splitStr(line, "-")
    local id = parts[1]
    local connections = utils.splitStr(parts[2], ",")

    paths[id] = paths[id] or {}

    for _, neighbor in ipairs(connections) do
      paths[neighbor] = paths[neighbor] or {}

      if not utils.hasValue(paths[id], neighbor) then
        table.insert(paths[id], neighbor)
      end

      if not utils.hasValue(paths[neighbor], id) then
        table.insert(paths[neighbor], id)
      end
    end
  end

  return paths
end

---@param paths table<string, string[]>
---@param start string
---@return table<string, integer>
local function calculateDistances(paths, start)
  local distances = { [start] = 0 }
  local queue = { start }
  local head = 1

  while head <= #queue do
    local current = queue[head]
    head = head + 1

    for _, neighbor in ipairs(paths[current]) do
      if distances[neighbor] == nil then
        distances[neighbor] = distances[current] + 1
        table.insert(queue, neighbor)
      end
    end
  end

  return distances
end

---@param paths table<string, string[]>
---@return string[]
local function findCorners(paths)
  local corners = {}

  for id, connections in pairs(paths) do
    if #connections == 2 then
      table.insert(corners, id)
    end
  end

  assert(#corners == 4, "Expected exactly 4 corners")

  return corners
end

---@param paths table<string, string[]>
---@param corners string[]
---@return string
local function getCentralId(paths, corners)
  local cornerDistances = {}

  for _, corner in ipairs(corners) do
    cornerDistances[corner] = calculateDistances(paths, corner)
  end

  local bestId = nil
  local bestDistance = math.huge
  local bestCount = 0

  for id in pairs(paths) do
    local maxDistance = 0

    for _, corner in ipairs(corners) do
      local distance = cornerDistances[corner][id]
      assert(distance ~= nil, "Disconnect graph")

      maxDistance = math.max(maxDistance, distance)
    end

    if maxDistance < bestDistance then
      bestDistance = maxDistance
      bestId = id
      bestCount = 1
    elseif maxDistance == bestDistance then
      bestCount = bestCount + 1
    end
  end

  assert(bestCount == 1 and bestId ~= nil, "Expected a unique central node")

  return bestId
end

--- Find three corners A, B and C where:
--- distance(B, C) = distance(A, B) + distance(A, C).
---
--- B and C are adjacent to A in the rectangular grid.
---@param corners string[]
---@param distances table<string, table<string, integer>>
---@return string, string, string, integer, integer
local function findCornerTriple(corners, distances)
  for _, a in ipairs(corners) do
    for _, b in ipairs(corners) do
      for _, c in ipairs(corners) do
        if a ~= b and b ~= c and a ~= c then
          local ab = distances[a][b]
          local ac = distances[a][c]
          local bc = distances[b][c]

          if ab + ac == bc then
            return a, b, c, ab, ac
          end
        end
      end
    end
  end

  error("Could not identify three adjacent grid corners")
end

---Reconstruct local coordinates using distances from three corners.
---@param paths table<string, string[]>
---@param corners string[]
---@return table
local function reconstructCoordinates(paths, corners)
  local distances = {}

  for _, corner in ipairs(corners) do
    distances[corner] = calculateDistances(paths, corner)
  end

  local a, b, c, width, height = findCornerTriple(corners, distances)

  local coordinates = {}

  for id in pairs(paths) do
    local da = distances[a][id]
    local db = distances[b][id]
    local dc = distances[c][id]

    assert(da and db and dc, "Node is not reachable from all corners")

    local xNumerator = da - db + width
    local yNumerator = da - dc + height

    assert(xNumerator % 2 == 0, "Invalid X coordinate")
    assert(yNumerator % 2 == 0, "Invalid Y coordinate")

    local x = xNumerator / 2
    local y = yNumerator / 2

    assert(x >= 0 and x <= width, "Invalid X coordinate")
    assert(y >= 0 and y <= height, "Invalid Y coordinate")

    coordinates[id] = { x = x, y = y }
  end

  return coordinates
end

-- The eight possible rotations/reflections of a rectangular grid.
local transformations = {
  function(x, y) return x, y end,
  function(x, y) return -x, y end,
  function(x, y) return x, -y end,
  function(x, y) return -x, -y end,
  function(x, y) return y, x end,
  function(x, y) return -y, x end,
  function(x, y) return y, -x end,
  function(x, y) return -y, -x end,
}

--- Align the reconstructed grid with the three known coordinates.
---@param coordinates table<string, table>
---@param testing boolean
---@return table
local function alignCoordinates(coordinates, testing)
  local id1 = coordinates["1"]
  local id2 = coordinates["2"]
  local id3 = coordinates["3"]

  local anchors = testing and TEST_ANCHORS or ANCHORS

  assert(id1 and id2 and id3, "Missing anchor IDs")

  local solutions = {}

  for _, transform in ipairs(transformations) do
    local x1, y1 = transform(id1.x, id1.y)

    -- Translation required to place ID 1 correctly.
    local offsetX = anchors["1"].x - x1
    local offsetY = anchors["1"].y - y1

    local x2, y2 = transform(id2.x, id2.y)
    local x3, y3 = transform(id3.x, id3.y)

    x2 = x2 + offsetX
    x3 = x3 + offsetX
    y2 = y2 + offsetY
    y3 = y3 + offsetY

    if x2 == anchors["2"].x and x3 == anchors["3"].x and y2 == anchors["2"].y and y3 == anchors["3"].y then
      table.insert(solutions, {
        offsetX = offsetX,
        offsetY = offsetY,
        transform = transform
      })
    end
  end

  assert(#solutions == 1, "Expected exactly one grid orientation")

  return solutions[1]
end

local function getCoordinates(paths, targetId, testing)
  local corners = findCorners(paths)
  local coordinates = reconstructCoordinates(paths, corners)
  local alignment = alignCoordinates(coordinates, testing)

  local target = coordinates[targetId]
  assert(target, "Target ID not found: " .. targetId)

  local x, y = alignment.transform(target.x, target.y)

  return x + alignment.offsetX, y + alignment.offsetY
end

---@param lines string[]
---@return integer
function Solution.part1(lines)
  local paths = buildGraph(lines)
  local corners = findCorners(paths)
  local centralId = tonumber(getCentralId(paths, corners))

  assert(centralId, "Did not found central id.")
  return centralId
end

---@param lines string[]
---@param testing boolean
---@return string
function Solution.part2(lines, testing)
  local paths = buildGraph(lines)


  local x, y
  if testing then
    x, y = getCoordinates(paths, "7", testing)
  else
    x, y = getCoordinates(paths, "2026", testing)
  end

  return string.format("%d,%d", x, y)
end

return Solution
