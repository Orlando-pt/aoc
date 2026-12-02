local Solution = {}

local function calculateWaypointDistance(current, next)
  local waypoints = "roygbv"
  local currentIndex = waypoints:find(current, 1, true)
  local nextIndex = waypoints:find(next, 1, true)

  local distance = nextIndex - currentIndex
  return distance <= 0 and distance + #waypoints or distance
end

function Solution.part1(lines)
  local currentWaypoint = "r"
  local nextWaypoint = ""
  local res = 0

  for i = 1, #lines[1] do
    nextWaypoint = lines[1]:sub(i, i)

    res = res + calculateWaypointDistance(currentWaypoint, nextWaypoint)
    currentWaypoint = nextWaypoint
  end

  return res
end

function Solution.part2(lines)
  local waypointsRemoveOrder = "rvbgyo"

  local frequencies = {}
  for i = 1, #lines[1] do
    local waypoint = lines[1]:sub(i, i)
    frequencies[waypoint] = (frequencies[waypoint] or 0) + 1
  end

  local currentColor = "r"
  local res = 0

  for i = 1, #waypointsRemoveOrder do
    local waypoint = waypointsRemoveOrder:sub(i, i)
    local colorOccurrences = frequencies[waypoint]

    if colorOccurrences == nil then
      goto continue
    end

    res = res + calculateWaypointDistance(currentColor, waypoint) + ((colorOccurrences - 1) * #waypointsRemoveOrder)
    currentColor = waypoint

    ::continue::
  end

  return res
end

return Solution
