-- Juri Training: a generated, lightweight practice layer for the current
-- resolved Neovim keymap. Keyforge remains upstream and provides its own game.
local M = {}

local state = {
  exercises = {},
  fingerprint = nil,
  current = nil,
  filter = "all",
  ui_buf = nil,
  ui_win = nil,
  key_ns = nil,
  typed = "",
  session = nil,
  progress = {},
  totals = {},
}

local state_dir = vim.fn.stdpath("state") .. "/juri-training"
local generated_path = state_dir .. "/juri-training-generated.json"
local progress_path = state_dir .. "/juri-training-progress.json"

local foundation = {
  { id = "builtin:beginner:insert", mode = "n", lhs = "i", description = "Enter insert mode.", category = "beginner", builtin = true },
  { id = "builtin:beginner:append", mode = "n", lhs = "a", description = "Append after the cursor.", category = "beginner", builtin = true },
  { id = "builtin:beginner:append-line", mode = "n", lhs = "A", description = "Append at the end of the line.", category = "beginner", builtin = true },
  { id = "builtin:beginner:line-start", mode = "n", lhs = "0", description = "Go to the beginning of the line.", category = "beginner", builtin = true },
  { id = "builtin:beginner:line-end", mode = "n", lhs = "$", description = "Go to the end of the line.", category = "beginner", builtin = true },
  { id = "builtin:beginner:save", mode = "n", lhs = ":w<CR>", description = "Save the current buffer.", category = "beginner", builtin = true },
  { id = "builtin:beginner:undo", mode = "n", lhs = "u", description = "Undo the last change.", category = "beginner", builtin = true },
  { id = "builtin:beginner:redo", mode = "n", lhs = "<C-r>", description = "Redo the last change.", category = "beginner", builtin = true },
  { id = "builtin:movement:h", mode = "n", lhs = "h", description = "Move one character left.", category = "movement", builtin = true },
  { id = "builtin:movement:j", mode = "n", lhs = "j", description = "Move down; try a count such as 12j.", category = "movement", builtin = true },
  { id = "builtin:movement:k", mode = "n", lhs = "k", description = "Move up; try a count such as 12k.", category = "movement", builtin = true },
  { id = "builtin:movement:l", mode = "n", lhs = "l", description = "Move one character right.", category = "movement", builtin = true },
  { id = "builtin:movement:word", mode = "n", lhs = "w", description = "Move to the next word.", category = "movement", builtin = true },
  { id = "builtin:movement:back-word", mode = "n", lhs = "b", description = "Move to the previous word.", category = "movement", builtin = true },
  { id = "builtin:movement:paragraph", mode = "n", lhs = "}", description = "Move to the next paragraph.", category = "movement", builtin = true },
  { id = "builtin:movement:match", mode = "n", lhs = "%", description = "Jump to the matching bracket.", category = "movement", builtin = true },
  { id = "builtin:editing:delete-line", mode = "n", lhs = "dd", description = "Delete the current line.", category = "editing", builtin = true },
  { id = "builtin:editing:yank-line", mode = "n", lhs = "yy", description = "Yank the current line.", category = "editing", builtin = true },
  { id = "builtin:editing:paste-after", mode = "n", lhs = "p", description = "Paste after the cursor.", category = "editing", builtin = true },
  { id = "builtin:editing:visual", mode = "n", lhs = "v", description = "Start a characterwise visual selection.", category = "editing", builtin = true },
  { id = "builtin:editing:indent", mode = "n", lhs = ">>", description = "Indent the current line.", category = "editing", builtin = true },
}

local junk_patterns = {
  "^%+", "which[_%-]key", "autocmd", "highlight", "icons", "commands?$", "command history",
  "profiler", "colorscheme", "mason", "inspect", "animations?", "indent guides", "conceal",
  "tabline", "spelling", "notification", "todo", "registers", "man pages", "jumps$",
  "search history", "noice", "lazyvim changelog", "scratch buffer", "dismiss all", "minipairs",
  "keywordprg", "^lazy$", "^up$", "^down$", "scroll",
}

local category_patterns = {
  { "beginner", { "save", "quit", "undo", "redo", "insert", "append" } },
  { "git", { "git", "hunk", "blame", "stage", "diff" } },
  { "terminal", { "terminal", "repl", "shell" } },
  { "windows-buffers", { "window", "split", "resize", "buffer", "tab" } },
  { "programming", { "lsp", "definition", "reference", "implementation", "hover", "rename", "code action", "format", "diagnostic", "symbol", "test", "debug", "breakpoint", "refactor", "extract", "import", "jupyter", "completion" } },
  { "files-projects", { "file", "project", "explorer", "grep", "picker", "session" } },
  { "editing", { "surround", "comment", "indent", "delete", "yank", "paste", "change", "select", "fold", "quickfix" } },
  { "movement", { "move", "next", "previous", "goto", "jump", "flash", "search" } },
}

local function notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO, { title = "Juri Training" })
end

local function read_json(path)
  if vim.fn.filereadable(path) ~= 1 then return nil end
  local ok, decoded = pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n"))
  return ok and decoded or nil
end

local function write_json(path, value)
  vim.fn.mkdir(state_dir, "p")
  vim.fn.writefile({ vim.json.encode(value) }, path)
end

local function display_lhs(lhs)
  local leader = vim.g.mapleader or "\\"
  if leader ~= "" and lhs:sub(1, #leader) == leader and #lhs > #leader then
    return "<leader>" .. lhs:sub(#leader + 1)
  end
  return lhs
end

local function key_id(mode, lhs)
  return mode .. "\0" .. lhs
end

local function is_juri_desc(desc)
  local lower = desc:lower()
  for _, marker in ipairs({ "jupyter", "project", "scratch terminal", "python repl", "node repl", "shell terminal", "ai sidecar", "run / tasks", "juri:" }) do
    if lower:find(marker, 1, true) then return true end
  end
  return false
end

local function resolved_source(mode, lhs)
  local command = ({ n = "nmap", x = "xmap", o = "omap", i = "imap" })[mode]
  if not command then return nil end
  local ok, output = pcall(vim.fn.execute, "silent verbose " .. command .. " " .. vim.fn.keytrans(lhs))
  if not ok then return nil end
  local paths = {}
  for path in output:gmatch("(%S+%.lua:%d+)") do paths[#paths + 1] = path end
  return paths[#paths]
end

local function is_junk(desc)
  local lower = desc:lower()
  for _, pattern in ipairs(junk_patterns) do
    if lower:find(pattern) then return true end
  end
  return false
end

local function category_for(desc, lhs, custom)
  local lower = (desc .. " " .. lhs):lower()
  for _, rule in ipairs(category_patterns) do
    for _, pattern in ipairs(rule[2]) do
      if lower:find(pattern, 1, true) then return rule[1] end
    end
  end
  if custom then return "custom" end
  return "other"
end

local function collect_maps()
  local maps = {}
  local seen = {}
  local current_buf = vim.api.nvim_get_current_buf()
  for _, mode in ipairs({ "n", "x", "o", "i" }) do
    local candidates = {}
    -- Buffer-local maps are collected first so an attached LSP or a filetype
    -- layer wins over the global alias for the same key. Sync from a normal
    -- code buffer to capture meaningful dynamic mappings; plugin-window
    -- internals are still filtered by description below.
    for _, map in ipairs(vim.api.nvim_buf_get_keymap(current_buf, mode)) do
      local local_map = vim.deepcopy(map)
      local_map.buffer = current_buf
      candidates[#candidates + 1] = local_map
    end
    for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do candidates[#candidates + 1] = map end
    for _, map in ipairs(candidates) do
      local lhs = map.lhs or ""
      local desc = map.desc or ""
      local id = key_id(mode, lhs)
      local source_path = resolved_source(mode, lhs)
      local custom = is_juri_desc(desc)
        or (source_path and (source_path:find("/.config/nvim/", 1, true) ~= nil or source_path:find("/lua/juri/", 1, true) ~= nil))
      if lhs ~= "" and desc ~= "" and not seen[id]
        and not lhs:find("<Plug>", 1, true) and #lhs > 1 and not is_junk(desc)
        and desc ~= "Juri: start keybinding training"
      then
        local override = require("juri.training_overrides")
        if not override.exclude[id] and not override.exclude[lhs] then
          seen[id] = true
          maps[#maps + 1] = {
            id = "map:" .. id,
            mode = mode,
            lhs = lhs,
            lhs_display = display_lhs(lhs),
            rhs = type(map.rhs) == "string" and map.rhs or (map.callback and "<Lua callback>" or ""),
            description = override.descriptions[id] or override.descriptions[lhs] or desc,
            category = override.categories[id] or override.categories[lhs] or category_for(desc, lhs, custom),
            custom = custom,
            builtin = false,
            source = source_path or (custom and "Juri/user mapping (resolved)" or "Neovim/LazyVim/plugin mapping (resolved)"),
          }
        end
      end
    end
  end
  return maps
end

local function fingerprint(maps)
  local parts = {}
  for _, map in ipairs(maps) do
    parts[#parts + 1] = table.concat({ map.mode, map.lhs, map.description, map.category }, "|")
  end
  table.sort(parts)
  return vim.fn.sha256(table.concat(parts, "\n"))
end

local function load_progress()
  local saved = read_json(progress_path) or {}
  state.progress = saved.progress or {}
  state.totals = saved.totals or { sessions = 0, correct = 0, incorrect = 0, best_streak = 0 }
end

local function save_progress()
  write_json(progress_path, {
    generated = "Juri Training progress; user data, safe to keep",
    progress = state.progress,
    totals = state.totals,
  })
end

local function progress_for(exercise)
  local p = state.progress[exercise.id]
  if not p then
    p = { correct = 0, incorrect = 0, streak = 0, best_streak = 0, last = 0 }
    state.progress[exercise.id] = p
  end
  return p
end

local function sync_internal(force)
  local maps = collect_maps()
  local fp = fingerprint(maps)
  if not force and state.fingerprint == fp and #state.exercises > 0 then return false end

  local exercises = vim.deepcopy(foundation)
  for _, map in ipairs(maps) do exercises[#exercises + 1] = map end
  state.exercises = exercises
  state.fingerprint = fp
  write_json(generated_path, {
    generated = true,
    warning = "Generated by :JuriTrainSync; do not edit manually.",
    fingerprint = fp,
    mapping_count = #maps,
    exercise_count = #exercises,
    mappings = maps,
    foundation = foundation,
  })
  return true
end

local function stats_line()
  local session = state.session or { correct = 0, incorrect = 0, streak = 0, best_streak = 0 }
  return string.format("Session: %d correct · %d wrong · streak %d · best %d", session.correct, session.incorrect, session.streak, session.best_streak)
end

local function close_ui()
  if state.key_ns then
    vim.on_key(nil, state.key_ns)
    state.key_ns = nil
  end
  if state.ui_win and vim.api.nvim_win_is_valid(state.ui_win) then vim.api.nvim_win_close(state.ui_win, true) end
  if state.ui_buf and vim.api.nvim_buf_is_valid(state.ui_buf) then vim.api.nvim_buf_delete(state.ui_buf, { force = true }) end
  state.ui_win, state.ui_buf, state.current, state.typed = nil, nil, nil, ""
end

local function stop_session(message)
  close_ui()
  if state.session then
    state.totals.sessions = (state.totals.sessions or 0) + 1
    save_progress()
  end
  state.session = nil
  if message then notify(message) end
end

local function hint_for(exercise, level)
  local lhs = exercise.lhs_display or exercise.lhs
  if level == 1 then
    if lhs:find("<leader>", 1, true) then return "Hint: the leader family is " .. lhs:sub(1, #"<leader>" + 1) .. "…" end
    return "Hint: the key family starts with “" .. lhs:sub(1, 1) .. "…”"
  elseif level == 2 then
    return "Hint: " .. lhs:sub(1, math.max(1, math.floor(#lhs / 2))) .. "…"
  end
  return "Answer: " .. lhs .. "  →  " .. (exercise.description or "")
end

local function render(extra)
  if not state.ui_buf or not vim.api.nvim_buf_is_valid(state.ui_buf) or not state.current then return end
  local exercise = state.current
  local lines = {
    " JURI TRAINING  ·  " .. (state.filter == "all" and "all mappings" or state.filter),
    "",
    "Goal: " .. exercise.description,
    "Mode: " .. exercise.mode .. "    Category: " .. exercise.category .. (exercise.custom and "    ★ custom" or ""),
    "",
    "Press the mapping now. The answer is intentionally hidden.",
    "",
    extra or "? hint   ! reveal   s skip   q quit",
    "",
    stats_line(),
  }
  vim.bo[state.ui_buf].modifiable = true
  vim.api.nvim_buf_set_lines(state.ui_buf, 0, -1, false, lines)
  vim.bo[state.ui_buf].modifiable = false
end

local function choose_exercise()
  local pool = {}
  for _, exercise in ipairs(state.exercises) do
    local include = state.filter == "all"
      or state.filter == exercise.category
      or (state.filter == "custom" and exercise.custom)
      or (state.filter == "weak" and (progress_for(exercise).incorrect > progress_for(exercise).correct or progress_for(exercise).correct == 0))
      or (state.filter == "unmastered" and progress_for(exercise).correct == 0)
    if include then pool[#pool + 1] = exercise end
  end
  if #pool == 0 then return nil end
  -- Weighted selection makes repeated failures show up more often without
  -- making the session deterministic.
  local weighted = {}
  for _, exercise in ipairs(pool) do
    local p = progress_for(exercise)
    local weight = 1 + math.min(5, p.incorrect or 0) + (p.correct == 0 and 2 or 0)
    for _ = 1, weight do weighted[#weighted + 1] = exercise end
  end
  return weighted[math.random(#weighted)]
end

local function finish(success, message)
  if not state.current or not state.session then return end
  local exercise = state.current
  local p = progress_for(exercise)
  if success then
    p.correct = p.correct + 1
    p.streak = p.streak + 1
    p.best_streak = math.max(p.best_streak, p.streak)
    state.session.correct = state.session.correct + 1
    state.session.streak = state.session.streak + 1
    state.session.best_streak = math.max(state.session.best_streak, state.session.streak)
    state.totals.correct = (state.totals.correct or 0) + 1
    state.totals.best_streak = math.max(state.totals.best_streak or 0, state.session.best_streak)
  else
    p.incorrect = p.incorrect + 1
    p.streak = 0
    state.session.incorrect = state.session.incorrect + 1
    state.session.streak = 0
    state.totals.incorrect = (state.totals.incorrect or 0) + 1
  end
  p.last = os.time()
  save_progress()
  render(message or (success and "✓ Correct!" or "✗ Not quite — try again or reveal the answer."))
  if success then
    vim.defer_fn(function()
      if state.session then M.next() end
    end, 700)
  end
end

local function install_answer_map()
  local exercise = state.current
  if not exercise or not state.ui_buf then return end
  local ok, err = pcall(vim.keymap.set, "n", exercise.lhs, function()
    finish(true, "✓ Correct · " .. exercise.lhs_display)
  end, { buffer = state.ui_buf, silent = true, nowait = true, desc = "Juri Training answer" })
  if not ok then notify("Could not capture " .. exercise.lhs_display .. ": " .. err, vim.log.levels.WARN) end
end

local function install_key_tracking()
  -- The exact buffer-local answer mapping is the validator. Neovim's
  -- `vim.on_key` sees the mapped RHS as well as the user's input, which can
  -- create false failures for Lua callbacks, so wrong-key accounting is kept
  -- to explicit skips/reveals instead of guessing from post-map events.
end

function M.next()
  if not state.session then return end
  local exercise = choose_exercise()
  if not exercise then
    stop_session("No exercises match this filter.")
    return
  end
  state.current, state.typed = exercise, ""
  if state.ui_buf and vim.api.nvim_buf_is_valid(state.ui_buf) then
    vim.keymap.set("n", "?", M.hint, { buffer = state.ui_buf, silent = true, nowait = true })
    vim.keymap.set("n", "!", M.reveal, { buffer = state.ui_buf, silent = true, nowait = true })
    vim.keymap.set("n", "s", function() finish(false, "Skipped · " .. exercise.lhs_display) end, { buffer = state.ui_buf, silent = true, nowait = true })
    vim.keymap.set("n", "q", function() stop_session("Training session ended · " .. stats_line()) end, { buffer = state.ui_buf, silent = true, nowait = true })
    vim.keymap.set("n", "<Esc>", function() stop_session("Training session ended · " .. stats_line()) end, { buffer = state.ui_buf, silent = true, nowait = true })
    render()
    install_answer_map()
    install_key_tracking()
  end
end

function M.hint()
  if not state.current then return end
  state.current._hint_level = math.min(3, (state.current._hint_level or 0) + 1)
  render(hint_for(state.current, state.current._hint_level))
end

function M.reveal()
  if not state.current then return end
  render(hint_for(state.current, 3) .. "\nPress s to skip, then keep practicing.")
end

function M.stats()
  local total = 0
  local mastered = 0
  local custom = 0
  for _, exercise in ipairs(state.exercises) do
    total = total + 1
    if progress_for(exercise).correct > 0 and progress_for(exercise).incorrect == 0 then mastered = mastered + 1 end
    if exercise.custom then custom = custom + 1 end
  end
  notify(string.format("%d exercises · %d custom · %d currently clean/mastered\nAll-time: %d correct · %d wrong · best streak %d", total, custom, mastered, state.totals.correct or 0, state.totals.incorrect or 0, state.totals.best_streak or 0))
end

function M.sync(force, quiet)
  load_progress()
  local changed = sync_internal(force)
  if changed and not quiet then
    notify(string.format("Synced %d useful resolved mappings into %d exercises.", #state.exercises - #foundation, #state.exercises))
  elseif force and not quiet then
    notify("Juri Training is already synchronized.")
  end
  return changed
end

function M.start(filter)
  if state.session then
    notify("Training is already active. Press q in the training window to end it.", vim.log.levels.WARN)
    return
  end
  M.sync(false, true)
  filter = filter and filter ~= "" and filter or "all"
  state.filter = filter
  state.session = { correct = 0, incorrect = 0, streak = 0, best_streak = 0 }
  state.ui_buf = vim.api.nvim_create_buf(false, true)
  vim.bo[state.ui_buf].buftype = "nofile"
  vim.bo[state.ui_buf].bufhidden = "wipe"
  vim.bo[state.ui_buf].swapfile = false
  vim.bo[state.ui_buf].filetype = "juri-training"
  local width = math.min(78, math.max(48, vim.o.columns - 8))
  local height = 10
  state.ui_win = vim.api.nvim_open_win(state.ui_buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = "rounded",
    title = " Juri Training ",
    title_pos = "center",
  })
  vim.wo[state.ui_win].wrap = true
  vim.wo[state.ui_win].cursorline = false
  M.next()
end

function M.setup()
  if vim.g.juri_training_ready then return end
  vim.g.juri_training_ready = true
  load_progress()
  vim.api.nvim_create_user_command("JuriTrain", function(opts) M.start(opts.args) end, {
    nargs = "?",
    desc = "Practice current mappings with Juri Training",
    complete = function() return { "all", "beginner", "movement", "editing", "files-projects", "windows-buffers", "programming", "git", "terminal", "custom", "weak", "unmastered" } end,
  })
  vim.api.nvim_create_user_command("JuriTrainSync", function() M.sync(true, false) end, { desc = "Regenerate Juri Training from resolved mappings" })
  vim.api.nvim_create_user_command("JuriTrainHint", M.hint, { desc = "Show the next Juri Training hint" })
  vim.api.nvim_create_user_command("JuriTrainReveal", M.reveal, { desc = "Reveal the current Juri Training answer" })
  vim.api.nvim_create_user_command("JuriTrainStats", M.stats, { desc = "Show Juri Training progress" })
  vim.keymap.set("n", "<leader>kt", function() M.start("all") end, { silent = true, desc = "Juri: start keybinding training" })
  vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    callback = function() vim.schedule(function() M.sync(false, true) end) end,
    once = true,
  })
  vim.api.nvim_create_autocmd("UIEnter", {
    callback = function() vim.schedule(function() M.sync(false, true) end) end,
    once = true,
  })
end

return M
