---@class CoreClipboard
---System clipboard integration for Wayland, X11, remote sessions, and OSC 52.
local M = {}

---Detected backend: "wayland" | "xclip" | "xsel" | "osc52"
M.backend = "osc52"

---Read lines from a /proc file safely
---@param pid integer
---@param file string
---@return string[]
local function proc_lines(pid, file)
  local ok, lines = pcall(vim.fn.readfile, "/proc/" .. pid .. "/" .. file)
  return ok and lines or {}
end

---Get parent process ID for a given process
---@param pid integer
---@return integer|nil
local function proc_ppid(pid)
  for _, line in ipairs(proc_lines(pid, "status")) do
    local ppid = line:match("^PPid:%s+(%d+)")
    if ppid then
      return tonumber(ppid)
    end
  end
  return nil
end

---Check if any ancestor process matches a given name (e.g. herdr, tmux)
---@param name string
---@return boolean
local function has_ancestor_process(name)
  local pid = vim.fn.getpid()
  for _ = 1, 16 do
    local ppid = proc_ppid(pid)
    if not ppid or ppid <= 1 then
      return false
    end

    local comm = proc_lines(ppid, "comm")[1] or ""
    if comm:find(name, 1, true) then
      return true
    end
    pid = ppid
  end
  return false
end

---@param name string
---@return boolean
local function executable(name)
  return vim.fn.executable(name) == 1
end

---@param name string
---@return boolean
local function env_set(name)
  return (vim.env[name] or "") ~= ""
end

---Pick the best clipboard tool for the current display server.
---Wayland wins when its native tools exist, X11 falls back to xclip/xsel.
---@return "wayland"|"xclip"|"xsel"|nil
local function detect_backend()
  local has_wayland_tools = executable("wl-copy") and executable("wl-paste")
  local has_xclip = executable("xclip")
  local has_xsel = executable("xsel")
  local wayland = env_set("WAYLAND_DISPLAY")
  local x11 = env_set("DISPLAY")

  if wayland and has_wayland_tools then
    return "wayland"
  end

  if x11 then
    if has_xclip then
      return "xclip"
    end
    if has_xsel then
      return "xsel"
    end
  end

  return nil
end

---Build the copy command for a backend and register.
---@param backend "wayland"|"xclip"|"xsel"
---@param register string
---@return string[]
local function copy_cmd(backend, register)
  local primary = register == "*"

  if backend == "wayland" then
    local cmd = { "wl-copy", "--sensitive", "--type", "text/plain" }
    if primary then
      cmd[#cmd + 1] = "--primary"
    end
    return cmd
  end

  if backend == "xclip" then
    return { "xclip", "-selection", primary and "primary" or "clipboard", "-in" }
  end

  return { "xsel", primary and "--primary" or "--clipboard", "--input" }
end

---Build the paste command for a backend and register.
---@param backend "wayland"|"xclip"|"xsel"
---@param register string
---@return string[]
local function paste_cmd(backend, register)
  local primary = register == "*"

  if backend == "wayland" then
    local cmd = { "wl-paste", "--no-newline" }
    if primary then
      cmd[#cmd + 1] = "--primary"
    end
    return cmd
  end

  if backend == "xclip" then
    return { "xclip", "-selection", primary and "primary" or "clipboard", "-out" }
  end

  return { "xsel", primary and "--primary" or "--clipboard", "--output" }
end

---Setup system clipboard: native tool when available, OSC 52 for remote/fallback.
function M.setup()
  local in_tmux = env_set("TMUX")
  local in_ssh = env_set("SSH_TTY") or env_set("SSH_CONNECTION")
  local in_herdr = env_set("HERDR_PANE_ID") or has_ancestor_process("herdr")
  local remote = in_tmux or in_ssh or in_herdr

  local backend = detect_backend()
  local has_display = env_set("DISPLAY") or env_set("WAYLAND_DISPLAY")

  local native = backend ~= nil
  M.backend = backend or "osc52"

  -- OSC 52 is the only channel that survives tmux/SSH and the only fallback
  -- when no native clipboard tool is installed.
  local osc52 = ((remote or not native) and vim.g.omarchy_remote_clipboard_osc52 ~= false)
      and require("vim.ui.clipboard.osc52")
    or nil

  -- Nothing to wire: let Neovim's own default provider report the problem.
  if not native and not osc52 then
    vim.opt.clipboard = "unnamedplus"
    if has_display and not remote then
      vim.schedule(function()
        vim.notify(
          "Clipboard: no wl-clipboard/xclip/xsel found, and OSC 52 is disabled",
          vim.log.levels.WARN
        )
      end)
    end
    return
  end

  ---Custom copy handler: native tool first, then OSC 52
  ---@param register string
  ---@return fun(lines: string[]): nil
  local function copy(register)
    local emit = osc52 and osc52.copy(register) or nil
    local cmd = backend and copy_cmd(backend, register) or nil

    return function(lines)
      if cmd then
        vim.fn.system(cmd, lines)
      end
      if emit then
        emit(lines)
      end
    end
  end

  ---Custom paste handler: native tool first, then OSC 52
  ---@param register string
  ---@return fun(): string[]
  local function paste(register)
    local cmd = backend and paste_cmd(backend, register) or nil
    if not cmd then
      local osc52_paste = osc52 and osc52.paste(register) or nil
      return function()
        if not osc52_paste then
          return {}
        end
        -- The OSC 52 handler returns 0 when the terminal never answers.
        local lines = osc52_paste()
        return type(lines) == "table" and lines or {}
      end
    end

    return function()
      local out = vim.system(cmd, { text = true }):wait()
      if out.code ~= 0 or not out.stdout or out.stdout == "" then
        return {}
      end

      -- Tool output ends with a newline: drop the trailing empty line only,
      -- keep blank lines that are real content.
      local lines = vim.split(out.stdout, "\n", { plain = true })
      if lines[#lines] == "" then
        table.remove(lines)
      end
      return lines
    end
  end

  vim.g.clipboard = {
    name = "SystemClipboard",
    copy = {
      ["+"] = copy("+"),
      ["*"] = copy("*"),
    },
    paste = {
      ["+"] = paste("+"),
      ["*"] = paste("*"),
    },
    cache_enabled = 0,
  }

  vim.opt.clipboard = "unnamedplus"

  -- Only nag when a display server exists but no native tool can serve it.
  if backend == nil and has_display and not remote then
    vim.schedule(function()
      vim.notify(
        "Clipboard: no wl-clipboard/xclip/xsel found, falling back to OSC 52 (terminal must support it)",
        vim.log.levels.WARN
      )
    end)
  end
end

return M
