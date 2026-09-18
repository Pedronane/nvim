local dir = vim.fn.expand('~/.local/state/quickshell/user/generated')

local function read(path)
	local f = io.open(path, 'r')
	if not f then return nil end
	local s = f:read('*a')
	f:close()
	return s
end

local ok, c = pcall(vim.json.decode, read(dir .. '/colors.json') or '')
if not ok or type(c) ~= 'table' then
	vim.notify('matugen: colors.json non trovato in ' .. dir, vim.log.levels.WARN)
	vim.cmd.colorscheme('default')
	return
end

local kitty = read(dir .. '/terminal/kitty-theme.conf') or ''

local term = {}
for n, hex in kitty:gmatch('color(%d+)%s+(#%x+)') do
	term[tonumber(n)] = hex
end
local function t(n, fallback) return term[n] or fallback end

local function luminance(hex)
	local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
	return (0.299 * r + 0.587 * g + 0.114 * b) / 255
end

local function rgb(hex)
	return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

local kitty_bg = ('\n' .. kitty):match('\nbackground%s+(#%x%x%x%x%x%x)')
if kitty_bg then
	local kr, kg, kb = rgb(kitty_bg)
	local br, bg, bb = rgb(c.background)
	local dr, dg, db = kr - br, kg - bg, kb - bb
	local function clamp(v) return math.min(255, math.max(0, v)) end
	local surfaces = {
		'background', 'surface', 'surface_dim', 'surface_bright',
		'surface_container_lowest', 'surface_container_low', 'surface_container',
		'surface_container_high', 'surface_container_highest',
	}
	for _, key in ipairs(surfaces) do
		if type(c[key]) == 'string' then
			local r, g, b = rgb(c[key])
			c[key] = string.format('#%02x%02x%02x', clamp(r + dr), clamp(g + dg), clamp(b + db))
		end
	end
	c.background = kitty_bg
	c.surface = kitty_bg
end

vim.cmd('hi clear')
if vim.fn.exists('syntax_on') == 1 then vim.cmd('syntax reset') end
vim.o.background = luminance(c.background) < 0.5 and 'dark' or 'light'
vim.g.colors_name = 'matugen'

local red = t(1, c.error)
local green = t(2, c.tertiary)
local yellow = t(3, c.secondary)
local blue = t(4, c.primary)
local magenta = t(5, c.tertiary)
local cyan = t(6, c.secondary)

local groups = {
	Normal = { fg = c.on_surface, bg = c.background },
	NormalNC = { link = 'Normal' },
	NormalFloat = { fg = c.on_surface, bg = c.surface_container },
	FloatBorder = { fg = c.outline, bg = c.surface_container },
	FloatTitle = { fg = c.primary, bg = c.surface_container, bold = true },
	WinSeparator = { fg = c.outline_variant },
	Cursor = { fg = c.background, bg = c.primary },
	CursorLine = { bg = c.surface_container_low },
	CursorColumn = { link = 'CursorLine' },
	ColorColumn = { bg = c.surface_container },
	LineNr = { fg = c.outline_variant },
	CursorLineNr = { fg = c.primary, bold = true },
	SignColumn = { bg = c.background },
	FoldColumn = { fg = c.outline_variant },
	Folded = { fg = c.on_surface_variant, bg = c.surface_container_low },
	Visual = { bg = c.primary_container },
	Search = { fg = c.on_secondary_container, bg = c.secondary_container },
	IncSearch = { fg = c.on_primary, bg = c.primary },
	CurSearch = { link = 'IncSearch' },
	Substitute = { fg = c.on_tertiary, bg = c.tertiary },
	MatchParen = { fg = c.primary, bg = c.surface_container_highest, bold = true },
	NonText = { fg = c.outline_variant },
	Whitespace = { fg = c.outline_variant },
	EndOfBuffer = { fg = c.background },
	StatusLine = { fg = c.on_surface, bg = c.surface_container },
	StatusLineNC = { fg = c.outline, bg = c.surface_container_low },
	TabLine = { fg = c.outline, bg = c.surface_container_low },
	TabLineSel = { fg = c.on_primary_container, bg = c.primary_container, bold = true },
	TabLineFill = { bg = c.surface_container_lowest },
	WinBar = { fg = c.on_surface_variant },
	Pmenu = { fg = c.on_surface, bg = c.surface_container_high },
	PmenuSel = { fg = c.on_primary_container, bg = c.primary_container, bold = true },
	PmenuSbar = { bg = c.surface_container_high },
	PmenuThumb = { bg = c.outline },
	Title = { fg = c.primary, bold = true },
	Directory = { fg = blue },
	Question = { fg = c.primary },
	MoreMsg = { fg = c.primary },
	ModeMsg = { fg = c.on_surface_variant },
	ErrorMsg = { fg = c.error },
	WarningMsg = { fg = yellow },
	SpellBad = { sp = c.error, undercurl = true },
	SpellCap = { sp = yellow, undercurl = true },
	DiffAdd = { bg = c.secondary_container },
	DiffChange = { bg = c.surface_container_high },
	DiffDelete = { fg = c.on_error_container, bg = c.error_container },
	DiffText = { bg = c.primary_container },

	Comment = { fg = c.outline, italic = true },
	Constant = { fg = magenta },
	String = { fg = green },
	Character = { link = 'String' },
	Number = { fg = magenta },
	Boolean = { fg = magenta, bold = true },
	Identifier = { fg = c.on_surface },
	Function = { fg = blue },
	Statement = { fg = c.primary },
	Keyword = { fg = c.primary, italic = true },
	Conditional = { link = 'Keyword' },
	Repeat = { link = 'Keyword' },
	Operator = { fg = c.on_surface_variant },
	PreProc = { fg = cyan },
	Include = { fg = c.primary },
	Type = { fg = c.tertiary },
	StorageClass = { link = 'Keyword' },
	Special = { fg = cyan },
	Delimiter = { fg = c.on_surface_variant },
	Todo = { fg = c.on_tertiary_container, bg = c.tertiary_container, bold = true },
	Error = { fg = c.error },
	Underlined = { underline = true },

	['@variable'] = { fg = c.on_surface },
	['@variable.builtin'] = { fg = red },
	['@variable.parameter'] = { fg = c.on_surface_variant, italic = true },
	['@variable.member'] = { fg = c.secondary },
	['@property'] = { fg = c.secondary },
	['@module'] = { fg = c.tertiary },
	['@constructor'] = { fg = c.tertiary },
	['@function.builtin'] = { fg = cyan },
	['@punctuation.bracket'] = { fg = c.on_surface_variant },
	['@tag'] = { fg = c.primary },
	['@tag.attribute'] = { fg = c.secondary },
	['@markup.heading'] = { fg = c.primary, bold = true },
	['@markup.link'] = { fg = blue, underline = true },
	['@markup.raw'] = { fg = green },
	['@lsp.type.parameter'] = { link = '@variable.parameter' },

	DiagnosticError = { fg = c.error },
	DiagnosticWarn = { fg = yellow },
	DiagnosticInfo = { fg = blue },
	DiagnosticHint = { fg = cyan },
	DiagnosticOk = { fg = green },
	DiagnosticUnderlineError = { sp = c.error, undercurl = true },
	DiagnosticUnderlineWarn = { sp = yellow, undercurl = true },
	DiagnosticUnderlineInfo = { sp = blue, undercurl = true },
	DiagnosticUnderlineHint = { sp = cyan, undercurl = true },
	LspReferenceText = { bg = c.surface_container_high },
	LspReferenceRead = { link = 'LspReferenceText' },
	LspReferenceWrite = { link = 'LspReferenceText' },

	MiniPickMatchCurrent = { link = 'CursorLine' },
	MiniPickMatchRanges = { fg = c.primary, bold = true },
	MiniPickPrompt = { fg = c.primary },
}

for name, spec in pairs(groups) do
	vim.api.nvim_set_hl(0, name, spec)
end

local ansi = { c.background, red, green, yellow, blue, magenta, cyan, c.on_surface }
for i = 0, 15 do
	vim.g['terminal_color_' .. i] = term[i] or ansi[(i % 8) + 1]
end
