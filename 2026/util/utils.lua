local Utils = {}

---@param inputstr string
---@param sep string
---@return string[]
function Utils.splitStr(inputstr, sep)
  if sep == nil then
    sep = "%s"
  end
  local t = {}
  for str in string.gmatch(inputstr, "([^" .. sep .. "]+)") do
    table.insert(t, str)
  end
  return t
end

function Utils.tableSize(t)
  local count = 0
  for _ in pairs(t) do
    count = count + 1
  end
  return count
end

function Utils.sum(arr)
  local sum = 0
  for _, n in ipairs(arr) do
    sum = sum + n
  end

  return sum
end

function Utils.max(arr)
  local max = 0
  for _, n in ipairs(arr) do
    if n > max then
      max = n
    end
  end

  return max
end

function Utils.hasValue(tab, val)
  for _, v in ipairs(tab) do
    if v == val then
      return true
    end
  end

  return false
end

function Utils.printTable(tbl, indent)
  indent = indent or 0
  local prefix = string.rep("  ", indent)

  for k, v in pairs(tbl) do
    if type(v) == "table" then
      print(prefix .. tostring(k) .. " = {")
      Utils.printTable(v, indent + 1)
      print(prefix .. "}")
    else
      print(prefix .. tostring(k) .. " = " .. tostring(v))
    end
  end
end

function Utils.getIndexes(str, char)
  local indexes = {}

  for index in str:gmatch("()" .. char) do
    table.insert(indexes, index)
  end

  return indexes
end

return Utils
