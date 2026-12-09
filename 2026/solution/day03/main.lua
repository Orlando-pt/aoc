local Solution = {}
local Utils = require("util.utils")

---@param lines string[]
---@return integer
function Solution.part1(lines)
  local squares = 0

  for row, line in ipairs(lines) do
    local treeIndexes = Utils.getIndexes(line, "#")

    for i = 1, #treeIndexes - 1 do
      local left = treeIndexes[i]

      for j = i + 1, #treeIndexes do
        local right = treeIndexes[j]

        local distance = right - left
        local bottom = row + distance

        if bottom <= #lines and lines[bottom]:sub(left, left) == "#" and lines[bottom]:sub(right, right) == "#" then
          squares = squares + 1
        end
      end
    end
  end

  return squares
end

---@param lines string[]
---@return integer
function Solution.part2(lines)
  local trees = {}

  for row, line in ipairs(lines) do
    for col = 1, #line do
      if line:sub(col, col) == "#" then
        trees[row .. "," .. col] = true
      end
    end
  end

  local squares = 0

  for a in pairs(trees) do
    local row1, col1 = a:match("(%d+),(%d+)")
    row1, col1 = tonumber(row1), tonumber(col1)

    for b in pairs(trees) do
      local row2, col2 = b:match("(%d+),(%d+)")
      row2, col2 = tonumber(row2), tonumber(col2)

      if a ~= b then
        local dr = row2 - row1
        local dc = col2 - col1

        -- rotate vector 90 degrees
        local row3, row4 = row2 - dc, row1 - dc
        local col3, col4 = col2 + dr, col1 + dr

        if trees[row3 .. "," .. col3] and trees[row4 .. "," .. col4] then
          squares = squares + 1
        end
      end
    end
  end

  return squares / 4
end

return Solution
