--- notes.slug: Vietnamese-aware slug generation.
---
--- Notes are named "<timestamp>-<slug>.md" and wikilinks are resolved by slug,
--- so this must stay stable: the same title has to produce the same slug
--- forever, otherwise existing links stop resolving.
local M = {}

-- One table instead of 90 assignments; keys are the lowercase forms.
local FOLD = {
  ["à"] = "a", ["á"] = "a", ["ạ"] = "a", ["ả"] = "a", ["ã"] = "a",
  ["â"] = "a", ["ầ"] = "a", ["ấ"] = "a", ["ậ"] = "a", ["ẩ"] = "a", ["ẫ"] = "a",
  ["ă"] = "a", ["ằ"] = "a", ["ắ"] = "a", ["ặ"] = "a", ["ẳ"] = "a", ["ẵ"] = "a",
  ["è"] = "e", ["é"] = "e", ["ẹ"] = "e", ["ẻ"] = "e", ["ẽ"] = "e",
  ["ê"] = "e", ["ề"] = "e", ["ế"] = "e", ["ệ"] = "e", ["ể"] = "e", ["ễ"] = "e",
  ["ì"] = "i", ["í"] = "i", ["ị"] = "i", ["ỉ"] = "i", ["ĩ"] = "i",
  ["ò"] = "o", ["ó"] = "o", ["ọ"] = "o", ["ỏ"] = "o", ["õ"] = "o",
  ["ô"] = "o", ["ồ"] = "o", ["ố"] = "o", ["ộ"] = "o", ["ổ"] = "o", ["ỗ"] = "o",
  ["ơ"] = "o", ["ờ"] = "o", ["ớ"] = "o", ["ợ"] = "o", ["ở"] = "o", ["ỡ"] = "o",
  ["ù"] = "u", ["ú"] = "u", ["ụ"] = "u", ["ủ"] = "u", ["ũ"] = "u",
  ["ư"] = "u", ["ừ"] = "u", ["ứ"] = "u", ["ự"] = "u", ["ử"] = "u", ["ữ"] = "u",
  ["ỳ"] = "y", ["ý"] = "y", ["ỵ"] = "y", ["ỷ"] = "y", ["ỹ"] = "y",
  ["đ"] = "d",
}

---@param input? string
---@return string
function M.make(input)
  if not input or input == "" then
    return ""
  end

  -- ASCII fast path: vim.fn.tolower is a Vimscript round trip (~0.1 ms), and
  -- the vault index slugifies 1200 strings per scan. Only non-ASCII input
  -- (Vietnamese titles) needs it for correct Đ/Ơ handling.
  local raw = tostring(input)
  local lowered = raw:find("[\128-\255]") and vim.fn.tolower(raw) or raw:lower()
  local folded = lowered:gsub("[%z\1-\127\194-\244][\128-\191]*", function(ch)
    return FOLD[ch] or ch
  end)

  return (folded:gsub("[^a-z0-9]+", "-"):gsub("^%-+", ""):gsub("%-+$", ""))
end

-- Memoised: the index slugifies every filename and alias on each rebuild and
-- the same strings come back every time. Bounded so a long session of note
-- creation cannot grow it without limit.
local memo, memo_size = {}, 0
local MEMO_MAX = 4096

--- Slug used as a lookup key for a note or link target.
---@param input? string
---@return string
function M.key(input)
  if not input or input == "" then
    return ""
  end
  local hit = memo[input]
  if hit then
    return hit
  end
  local value = M.make(input)
  if memo_size >= MEMO_MAX then
    memo, memo_size = {}, 0
  end
  memo[input] = value
  memo_size = memo_size + 1
  return value
end

---@return string "YYYYmmddHHMM"
function M.timestamp()
  return os.date("%Y%m%d%H%M")
end

return M
