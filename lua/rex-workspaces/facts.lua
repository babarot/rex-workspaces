-- What the pickers show about a repository or a worktree: the last
-- conversation with a coding agent there, and where its branch stands. Each is
-- gathered for all of them in one command, as the picker opens only after it.
-- run(argv) runs a command on the session's host and returns its output, or
-- nil when it fails; whatever can't be found is then left out of the picker.
-- What is asked about is numbered, and its number printed in place of its
-- path, as the output may not come back as it was printed (host.run).
local scripts = require("rex-workspaces.scripts")

local M = {}

-- The time of a UTC timestamp such as 2026-12-11T14:03:22.123Z. os.time
-- reads a table as local time, so the days are counted here.
local function epoch(stamp)
  local y, mo, d, h, mi, s = stamp:match("^(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)")
  if not y then return end
  y, mo = tonumber(y), tonumber(mo)
  if mo <= 2 then y, mo = y - 1, mo + 12 end
  local days = 365 * y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400)
    + math.floor((153 * (mo - 3) + 2) / 5) + d - 719469
  return days * 86400 + h * 3600 + mi * 60 + s
end

-- places is a list of { id, "at" or "under", directory }. Returns by id the
-- time of the last conversation, and the agent it was with (nil for Claude
-- Code, which goes without saying in the pickers).
function M.conversations(run, places)
  local argv = { "perl", "-e", scripts["history.pl"] }
  local ids, numbers = {}, {}
  for _, p in ipairs(places) do
    local id = p[1]
    if not numbers[id] then
      ids[#ids + 1] = id
      numbers[id] = #ids
    end
    argv[#argv + 1] = tostring(numbers[id])
    argv[#argv + 1] = p[2]
    argv[#argv + 1] = p[3]
  end
  local times, agents = {}, {}
  for line in (run(argv) or ""):gmatch("[^\n]+") do
    local n, stamp, agent = line:match("^(%d+) (%S+) (%S+)$")
    local id = n and ids[tonumber(n)]
    if id then
      times[id] = epoch(stamp)
      if agent ~= "claude-code" then agents[id] = agent end
    end
  end
  return times, agents
end

-- Arguments: branch.sh, and what to run it for, several at a time, in pairs:
-- a number and a checkout.
local EACH = [[
each=$1
shift
[ $# -eq 0 ] || printf '%s\0' "$@" | xargs -0 -n 2 -P 16 sh -c "$each" rex-workspaces | cat
exit 0
]]

-- Returns, by path, the branch, whether it is the default one, and how far it
-- is from that ("↑2 ↓1", or "" when level). The remote's is as last fetched.
function M.branches(run, paths)
  local argv = { "sh", "-c", EACH, "rex-workspaces", scripts["branch.sh"] }
  for i, path in ipairs(paths) do
    argv[#argv + 1] = tostring(i)
    argv[#argv + 1] = path
  end
  local found = {}
  for line in (run(argv) or ""):gmatch("[^\n]+") do
    -- Without a default branch, the line ends after the branch
    local n, ahead, behind, branch, main = line:match("^(%d+) (%d+) (%d+) ([^ ]+) ?([^ ]*)$")
    local path = n and paths[tonumber(n)]
    if path then
      local apart = {}
      if ahead ~= "0" then apart[#apart + 1] = "↑" .. ahead end
      if behind ~= "0" then apart[#apart + 1] = "↓" .. behind end
      found[path] = { branch = branch, default = branch == main,
        ahead = tonumber(ahead), apart = table.concat(apart, " ") }
    end
  end
  return found
end

-- How long ago a time was, in one unit.
function M.ago(time, now)
  local s = math.max(0, now - time)
  if s < 3600 then return math.max(1, math.floor(s / 60)) .. "m ago" end
  if s < 86400 then return math.floor(s / 3600) .. "h ago" end
  if s < 60 * 86400 then return math.floor(s / 86400) .. "d ago" end
  if s < 730 * 86400 then return math.floor(s / (30 * 86400)) .. "mo ago" end
  return math.floor(s / (365 * 86400)) .. "y ago"
end

return M
