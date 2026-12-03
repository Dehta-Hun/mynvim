-- Detects the branch the current one was most likely branched off, so the
-- easypick `changed_files` picker diffs against the right base in any repo
-- (master, release/1.2.0, release/2.0.0, ...) without hard-coding a name.
--
-- Signals, in order. Every candidate is validated with `git merge-base HEAD <rev>`
-- before it is used, so a stale hint can never produce a broken diff:
--   1. vim.g.easypick_base_branch            - manual override for this session
--   2. "branch: Created from X" reflog entry - recorded when the branch was created
--                                              with an explicit start point
--   3. oldest "checkout: moving from X to <branch>" reflog entry - where the branch
--                                              was created from (start point omitted)
--   4. remote branch with the newest merge-base with HEAD - the most recent fork
--                                              point. Refs that already contain
--                                              HEAD (a pushed origin/<branch>) are
--                                              skipped, or the diff would be empty.
--   5. master, then main
local M = {}

local function trim(s)
  return s and (s:gsub("%s+$", "")) or ""
end

-- run git, return stdout or nil on a non-zero exit
local function git(...)
  local out = vim.fn.system({ "git", ... })
  if vim.v.shell_error ~= 0 then
    return nil
  end
  return out
end

-- accept the ref as given, or with an origin/ prefix when only the remote has it
local function resolve_rev(name)
  if git("merge-base", "HEAD", name) then
    return name
  end
  local with_origin = "origin/" .. name
  if git("merge-base", "HEAD", with_origin) then
    return with_origin
  end
  return nil
end

local function newest_fork_point()
  -- full refnames: %(refname:short) renders origin/HEAD as just "origin"
  local refs = vim.fn.systemlist({ "git", "for-each-ref", "--format=%(refname)", "refs/remotes" })
  local best
  for _, full in ipairs(refs) do
    if not full:match("/HEAD$") then
      local ref = full:gsub("^refs/remotes/", "")
      -- skip refs that already contain HEAD: merge-base would be HEAD itself
      git("merge-base", "--is-ancestor", "HEAD", ref)
      if vim.v.shell_error ~= 0 then
        local mb = trim(git("merge-base", "HEAD", ref) or "")
        if mb ~= "" then
          local ts = tonumber(trim(git("show", "-s", "--format=%ct", mb) or ""))
          if ts then
            local rank = {
              name = ref,
              ts = ts,
              -- tie-breaker: integration branches are likelier bases than feature branches
              preferred = ref:match("/(master|main|develop)$") ~= nil or ref:match("/release/") ~= nil,
            }
            if
              not best
              or rank.ts ~= best.ts and rank.ts > best.ts
              or rank.ts == best.ts and rank.preferred ~= best.preferred and rank.preferred
              or rank.ts == best.ts and rank.preferred == best.preferred and rank.name < best.name
            then
              best = rank
            end
          end
        end
      end
    end
  end
  return best and best.name or nil
end

function M.detect_base_branch()
  if vim.g.easypick_base_branch and vim.g.easypick_base_branch ~= "" then
    return vim.g.easypick_base_branch
  end

  if trim(git("rev-parse", "--is-inside-work-tree") or "") ~= "true" then
    return nil
  end

  local branch = trim(vim.fn.system({ "git", "branch", "--show-current" }))

  if branch ~= "" then
    -- reflog is newest-first, so the oldest matching entry is the branch creation
    local created = vim.fn.systemlist({ "git", "reflog", "show", branch, "--format=%gs" })
    for i = #created, 1, -1 do
      local from = created[i]:match("^branch: Created from (.+)$")
      if from and from ~= "HEAD" then
        local rev = resolve_rev(from)
        if rev then
          return rev
        end
      end
    end

    -- plain `git switch -c` records no start point; the checkout that created the
    -- branch still shows where it came from
    local moves = vim.fn.systemlist({ "git", "reflog", "show", "HEAD", "--format=%gs" })
    for i = #moves, 1, -1 do
      local moved_from, moved_to = moves[i]:match("^checkout: moving from (.+) to (.+)$")
      if moved_to == branch and moved_from ~= branch then
        local rev = resolve_rev(moved_from)
        if rev then
          return rev
        end
        break
      end
    end
  end

  return newest_fork_point() or resolve_rev("master") or resolve_rev("main") or "master"
end

-- (re)register the easypick pickers against the freshly detected base.
-- Called on every <leader>fc press, so switching branches mid-session is handled.
function M.setup_pickers()
  local easypick = require("easypick")
  local base = M.detect_base_branch()

  local pickers = {
    {
      name = "conflicts",
      command = "git diff --name-only --diff-filter=U --relative",
      previewer = easypick.previewers.file_diff(),
    },
  }
  if base then
    table.insert(pickers, 1, {
      name = "changed_files",
      command = "git diff --name-only " .. base .. "...HEAD",
      previewer = easypick.previewers.branch_diff({ base_branch = base }),
    })
  end
  easypick.setup({ pickers = pickers })
  return base
end

function M.open_changed_files()
  local base = M.setup_pickers()
  if not base then
    vim.notify("easypick: not a git repository, cannot list changed files", vim.log.levels.WARN)
    return
  end
  vim.cmd.Easypick("changed_files")
end

return M
