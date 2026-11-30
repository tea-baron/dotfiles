-- Semantic highlight group definitions derived from a palette table.
-- Generic Treesitter and LSP groups handle every language consistently;
-- only a handful of intentional per-language accents remain at the bottom.

local M = {}

---@param p table Palette from `theme.palettes`
---@return table<string, vim.api.keyset.highlight>
function M.build(p)
	return {
		-- =====================================================================
		-- Core Editor UI
		-- =====================================================================
		Normal = { fg = p.fg, bg = p.bg0 },
		NormalNC = { fg = p.fg, bg = p.bg0 },
		NormalFloat = { fg = p.fg, bg = p.bg0 },
		FloatBorder = { fg = p.float_border, bg = p.bg0 },
		FloatTitle = { fg = p.yellow, bg = p.bg0, bold = true },
		FloatFooter = { fg = p.grey, bg = p.bg0 },

		Cursor = { reverse = true },
		lCursor = { reverse = true },
		CursorIM = { reverse = true },
		CursorLine = { bg = p.bg1 },
		CursorColumn = { bg = p.bg1 },
		ColorColumn = { bg = p.bg1 },
		VirtColumn = { fg = p.bg3 },

		LineNr = { fg = p.grey_dim },
		CursorLineNr = { fg = p.fg, bold = true },
		SignColumn = { fg = p.grey_dim, bg = p.bg0 },
		FoldColumn = { fg = p.grey_dim, bg = p.bg0 },
		Folded = { fg = p.grey, bg = p.bg1 },

		VertSplit = { fg = p.bg4 },
		WinSeparator = { fg = p.bg4 },
		StatusLine = { fg = p.fg_ui, bg = p.bg1 },
		StatusLineNC = { fg = p.grey, bg = p.bg1 },
		StatusLineSection = { fg = p.fg_ui, bg = p.bg2 },
		StatusLineModeNormal = { fg = p.bg0, bg = p.blue, bold = true },
		StatusLineModeInsert = { fg = p.bg0, bg = p.green, bold = true },
		StatusLineModeVisual = { fg = p.bg0, bg = p.purple, bold = true },
		StatusLineModeReplace = { fg = p.bg0, bg = p.red, bold = true },
		StatusLineModeCommand = { fg = p.bg0, bg = p.yellow, bold = true },
		StatusLineModeOther = { fg = p.bg0, bg = p.const, bold = true },
		StatusLineDiffAdd = { fg = p.git_add, bg = p.bg1 },
		StatusLineDiffChange = { fg = p.git_change, bg = p.bg1 },
		StatusLineDiffDelete = { fg = p.git_delete, bg = p.bg1 },
		StatusLineDiagError = { fg = p.diag_error, bg = p.bg1 },
		StatusLineDiagWarn = { fg = p.diag_warn, bg = p.bg1 },
		StatusLineDiagInfo = { fg = p.diag_info, bg = p.bg1 },
		StatusLineDiagHint = { fg = p.diag_hint, bg = p.bg1 },
		TabLine = { fg = p.grey, bg = p.bg1 },
		TabLineFill = { bg = p.bg_dim },
		TabLineSel = { fg = p.fg_bright, bg = p.bg2, bold = true },
		WinBar = { fg = p.fg_muted, bg = p.bg0 },
		WinBarNC = { fg = p.grey, bg = p.bg0 },

		Visual = { bg = p.bg3 },
		VisualNOS = { bg = p.bg3 },
		Search = { fg = p.fg_bright, bg = p.search_bg },
		IncSearch = { fg = p.inc_search_fg, bg = p.inc_search_bg },
		CurSearch = { fg = p.inc_search_fg, bg = p.inc_search_bg, bold = true },
		Substitute = { fg = p.bg0, bg = p.red },
		MatchParen = { bg = p.bg3, bold = true },

		Pmenu = { fg = p.float_border, bg = p.bg1 },
		PmenuSel = { fg = p.pmenu_sel_fg, bg = p.pmenu_sel_bg },
		PmenuSbar = { bg = p.bg2 },
		PmenuThumb = { bg = p.bg4 },
		PmenuMatch = { fg = p.yellow, bold = true },
		PmenuMatchSel = { fg = p.pmenu_sel_fg, bg = p.pmenu_sel_bg, bold = true },

		NonText = { fg = p.bg4 },
		EndOfBuffer = { fg = p.bg2 },
		Whitespace = { fg = p.bg3 },
		SpecialKey = { fg = p.bg4 },
		Conceal = { fg = p.grey },
		Directory = { fg = p.gold },
		Title = { fg = p.yellow, bold = true },
		Question = { fg = p.yellow },
		MoreMsg = { fg = p.blue, bold = true },
		ModeMsg = { fg = p.fg, bold = true },
		MsgArea = { fg = p.fg },
		ErrorMsg = { fg = p.diag_error, bold = true },
		WarningMsg = { fg = p.diag_warn, bold = true },
		QuickFixLine = { bg = p.bg2, bold = true },

		SpellBad = { sp = p.diag_error, undercurl = true },
		SpellCap = { sp = p.diag_warn, undercurl = true },
		SpellLocal = { sp = p.diag_info, undercurl = true },
		SpellRare = { sp = p.purple, undercurl = true },

		-- =====================================================================
		-- Standard Vim Syntax
		-- =====================================================================
		Comment = { fg = p.grey, italic = true },
		Constant = { fg = p.const },
		String = { fg = p.string },
		Character = { fg = p.string },
		Number = { fg = p.const },
		Boolean = { fg = p.const },
		Float = { fg = p.const },

		Identifier = { fg = p.fg },
		Function = { fg = p.purple },

		Statement = { fg = p.red },
		Conditional = { fg = p.red },
		Repeat = { fg = p.red },
		Label = { fg = p.orange },
		Operator = { fg = p.red },
		Keyword = { fg = p.red },
		Exception = { fg = p.red },

		PreProc = { fg = p.red },
		Include = { fg = p.red },
		Define = { fg = p.red },
		Macro = { fg = p.purple },
		PreCondit = { fg = p.red },

		Type = { fg = p.yellow },
		StorageClass = { fg = p.red },
		Structure = { fg = p.yellow },
		Typedef = { fg = p.yellow },

		Special = { fg = p.orange },
		SpecialChar = { fg = p.orange },
		Tag = { fg = p.yellow },
		Delimiter = { fg = p.grey },
		SpecialComment = { fg = p.grey, italic = true },
		Debug = { fg = p.orange },

		Underlined = { underline = true },
		Ignore = { fg = p.grey_dim },
		Error = { fg = p.diag_error },
		Todo = { fg = p.bg0, bg = p.yellow, bold = true },

		-- =====================================================================
		-- Treesitter (Generic — applies cleanly across all languages)
		-- =====================================================================
		["@variable"] = { fg = p.fg },
		["@variable.builtin"] = { fg = p.orange },
		["@variable.parameter"] = { fg = p.fg },
		["@variable.parameter.builtin"] = { fg = p.fg },
		["@variable.member"] = { fg = p.orange },

		["@constant"] = { link = "Constant" },
		["@constant.builtin"] = { link = "Constant" },
		["@constant.macro"] = { link = "Constant" },

		["@module"] = { fg = p.yellow },
		["@module.builtin"] = { fg = p.yellow },
		["@label"] = { fg = p.orange },

		["@string"] = { fg = p.string },
		["@string.documentation"] = { fg = p.string_doc, italic = true },
		["@string.regexp"] = { fg = p.orange },
		["@string.escape"] = { fg = p.orange },
		["@string.special"] = { fg = p.orange },
		["@string.special.symbol"] = { fg = p.orange },
		["@string.special.path"] = { fg = p.string },
		["@string.special.url"] = { fg = p.blue, underline = true },

		["@character"] = { fg = p.string },
		["@character.special"] = { fg = p.orange },
		["@boolean"] = { link = "Constant" },
		["@number"] = { link = "Constant" },
		["@number.float"] = { link = "Constant" },

		["@type"] = { fg = p.yellow },
		["@type.builtin"] = { fg = p.yellow },
		["@type.definition"] = { fg = p.yellow },

		["@attribute"] = { fg = p.purple },
		["@attribute.builtin"] = { fg = p.purple },
		["@property"] = { fg = p.orange },

		["@function"] = { fg = p.purple },
		["@function.builtin"] = { fg = p.purple },
		["@function.call"] = { fg = p.purple },
		["@function.macro"] = { fg = p.purple },
		["@function.method"] = { fg = p.purple },
		["@function.method.call"] = { fg = p.purple },
		["@constructor"] = { fg = p.yellow },
		["@constructor.lua"] = { fg = p.grey },

		["@operator"] = { fg = p.red },
		["@keyword"] = { fg = p.red },
		["@keyword.coroutine"] = { fg = p.red },
		["@keyword.function"] = { fg = p.red },
		["@keyword.operator"] = { fg = p.red },
		["@keyword.import"] = { fg = p.red },
		["@keyword.type"] = { fg = p.red },
		["@keyword.modifier"] = { fg = p.red },
		["@keyword.repeat"] = { fg = p.red },
		["@keyword.return"] = { fg = p.red },
		["@keyword.debug"] = { fg = p.orange },
		["@keyword.exception"] = { fg = p.red },
		["@keyword.conditional"] = { fg = p.red },
		["@keyword.conditional.ternary"] = { fg = p.red },
		["@keyword.directive"] = { fg = p.red },
		["@keyword.directive.define"] = { fg = p.red },

		["@punctuation.delimiter"] = { fg = p.grey },
		["@punctuation.bracket"] = { fg = p.grey },
		["@punctuation.special"] = { fg = p.grey },

		-- Comments & built-in Treesitter TODO/NOTE/FIXME/WARN tags
		["@comment"] = { link = "Comment" },
		["@comment.documentation"] = { fg = p.grey, italic = true },
		["@comment.error"] = { fg = p.bg0, bg = p.diag_error, bold = true },
		["@comment.warning"] = { fg = p.bg0, bg = p.diag_warn, bold = true },
		["@comment.todo"] = { fg = p.bg0, bg = p.blue, bold = true },
		["@comment.note"] = { fg = p.bg0, bg = p.diag_hint, bold = true },

		-- Markup (Markdown, Help, etc.)
		["@markup.strong"] = { bold = true },
		["@markup.italic"] = { italic = true },
		["@markup.strikethrough"] = { strikethrough = true },
		["@markup.underline"] = { underline = true },
		["@markup.heading"] = { fg = p.yellow, bold = true },
		["@markup.heading.1"] = { fg = p.red, bold = true },
		["@markup.heading.2"] = { fg = p.orange, bold = true },
		["@markup.heading.3"] = { fg = p.yellow, bold = true },
		["@markup.heading.4"] = { fg = p.green, bold = true },
		["@markup.heading.5"] = { fg = p.blue, bold = true },
		["@markup.heading.6"] = { fg = p.purple, bold = true },
		["@markup.quote"] = { fg = p.grey, italic = true },
		["@markup.math"] = { fg = p.blue },
		["@markup.link"] = { fg = p.blue },
		["@markup.link.label"] = { fg = p.purple },
		["@markup.link.url"] = { fg = p.blue, underline = true },
		["@markup.raw"] = { fg = p.yellow, bg = p.bg2 },
		["@markup.raw.block"] = { fg = p.fg },
		["@markup.list"] = { fg = p.red },
		["@markup.list.checked"] = { fg = p.green },
		["@markup.list.unchecked"] = { fg = p.grey },

		["@diff.plus"] = { fg = p.git_add },
		["@diff.minus"] = { fg = p.git_delete },
		["@diff.delta"] = { fg = p.git_change },

		-- JSX / TSX / HTML / Svelte tags
		["@tag"] = { fg = p.yellow },
		["@tag.builtin"] = { fg = p.yellow },
		["@tag.attribute"] = { fg = p.fg },
		["@tag.delimiter"] = { fg = p.grey },

		-- =====================================================================
		-- LSP Semantic Tokens (Aligned with Treesitter)
		-- =====================================================================
		["@lsp.type.class"] = { fg = p.yellow },
		["@lsp.type.decorator"] = { fg = p.purple },
		["@lsp.type.enum"] = { fg = p.yellow },
		["@lsp.type.enumMember"] = { link = "Constant" },
		["@lsp.type.function"] = { fg = p.purple },
		["@lsp.type.interface"] = { fg = p.yellow },
		["@lsp.type.macro"] = { fg = p.purple },
		["@lsp.type.method"] = { fg = p.purple },
		["@lsp.type.namespace"] = { fg = p.yellow },
		["@lsp.type.parameter"] = { fg = p.fg },
		["@lsp.type.property"] = { fg = p.orange },
		["@lsp.type.struct"] = { fg = p.yellow },
		["@lsp.type.type"] = { fg = p.yellow },
		["@lsp.type.typeParameter"] = { fg = p.yellow },
		["@lsp.type.variable"] = { fg = p.fg },
		["@lsp.mod.deprecated"] = { strikethrough = true },

		-- =====================================================================
		-- Intentional Per-Language Accents (Kept Minimal)
		-- =====================================================================
		-- Python: keep `self` and properties plain variable color; types periwinkle
		["@variable.builtin.python"] = { fg = p.fg },
		["@lsp.type.selfParameter.python"] = { fg = p.fg },
		["@lsp.type.property.python"] = { fg = p.fg },
		["@variable.member.python"] = { fg = p.fg },
		["@lsp.type.type.python"] = { link = "Constant" },

		-- JS/TS/TSX: yellow defaultLibrary globals, plain TSX JSX member/attrs
		["@variable.member.tsx"] = { fg = p.fg },
		["@lsp.typemod.variable.defaultLibrary.javascript"] = { fg = p.yellow },

		-- Nim: plain builtins, blue numbers/booleans
		["@variable.builtin.nim"] = { fg = p.fg },
		["@boolean.nim"] = { fg = p.blue },
		["@number.nim"] = { fg = p.blue },

		-- =====================================================================
		-- Diagnostics (No background wash on underlines; clean virtual lines)
		-- =====================================================================
		DiagnosticError = { fg = p.diag_error, italic = true },
		DiagnosticWarn = { fg = p.diag_warn, italic = true },
		DiagnosticInfo = { fg = p.diag_info, italic = true },
		DiagnosticHint = { fg = p.diag_hint, italic = true },
		DiagnosticOk = { fg = p.green },

		VirtualLineError = { fg = p.diag_error },
		VirtualLineWarning = { fg = p.diag_warn },
		VirtualLineInfo = { fg = p.diag_info },
		VirtualLineHint = { fg = p.diag_hint },

		DiagnosticVirtualLinesError = { link = "VirtualLineError" },
		DiagnosticVirtualLinesWarn = { link = "VirtualLineWarning" },
		DiagnosticVirtualLinesInfo = { link = "VirtualLineInfo" },
		DiagnosticVirtualLinesHint = { link = "VirtualLineHint" },

		DiagnosticVirtualTextError = { fg = p.diag_error, italic = true },
		DiagnosticVirtualTextWarn = { fg = p.diag_warn, italic = true },
		DiagnosticVirtualTextInfo = { fg = p.diag_info, italic = true },
		DiagnosticVirtualTextHint = { fg = p.diag_hint, italic = true },

		DiagnosticUnderlineError = { sp = p.diag_error, undercurl = true },
		DiagnosticUnderlineWarn = { sp = p.diag_warn, undercurl = true },
		DiagnosticUnderlineInfo = { sp = p.diag_info, undercurl = true },
		DiagnosticUnderlineHint = { sp = p.diag_hint, undercurl = true },

		DiagnosticSignError = { fg = p.diag_error },
		DiagnosticSignWarn = { fg = p.diag_warn },
		DiagnosticSignInfo = { fg = p.diag_info },
		DiagnosticSignHint = { fg = p.diag_hint },

		LspReferenceText = { bg = p.bg2 },
		LspReferenceRead = { bg = p.bg2 },
		LspReferenceWrite = { bg = p.bg3 },
		LspSignatureActiveParameter = { fg = p.yellow, bold = true, underline = true },

		-- =====================================================================
		-- Diff & Git (Native + differentiator.nvim)
		-- =====================================================================
		DiffAdd = { bg = p.diff_add },
		DiffDelete = { bg = p.diff_delete },
		DiffChange = { bg = p.diff_change },
		DiffText = { bg = p.diff_text },

		Added = { fg = p.git_add },
		Changed = { fg = p.git_change },
		Removed = { fg = p.git_delete },

		DifferentiatorSignAdd = { fg = p.git_add },
		DifferentiatorSignChange = { fg = p.git_change },
		DifferentiatorSignDelete = { fg = p.git_delete },
		DifferentiatorSignStaged = { fg = p.blue },
		DifferentiatorSignResolved = { fg = p.cyan },
		DifferentiatorBorder = { fg = p.bg4 },
		DifferentiatorHeader = { fg = p.fg_muted, bg = p.diff_surface, bold = true },
		DifferentiatorHeaderHint = { fg = p.grey, bg = p.diff_surface },
		DifferentiatorSurface = { bg = p.diff_surface },
		DifferentiatorDeleteSurface = { fg = p.diff_delete_fg, bg = p.diff_surface },
		DifferentiatorStagedLine = { bg = p.diff_staged },
		DifferentiatorStagedHeader = { fg = p.blue, bg = p.diff_staged, bold = true },
		DifferentiatorStagedHeaderHint = { fg = p.grey, bg = p.diff_staged },
		DifferentiatorResolvedLine = { bg = p.diff_resolved },
		DifferentiatorResolvedHeader = { fg = p.cyan, bg = p.diff_resolved, bold = true },
		DifferentiatorResolvedHeaderHint = { fg = p.grey, bg = p.diff_resolved },
		DifferentiatorAddLine = { bg = p.diff_add },
		DifferentiatorAddToken = { bg = p.diff_add_token, bold = true },
		DifferentiatorDeleteLine = { fg = p.diff_delete_token_fg, bg = p.diff_delete },
		DifferentiatorDeleteToken = { fg = p.diff_delete_token_fg, bg = p.diff_delete_token_bg, bold = true },

		DifferentiatorConflictOursHeader = { fg = p.bg0, bg = p.blue, bold = true },
		DifferentiatorConflictTheirsHeader = { fg = p.bg0, bg = p.string, bold = true },
		DifferentiatorConflictBaseHeader = { fg = p.bg0, bg = p.grey, bold = true },
		DifferentiatorConflictHint = { fg = p.fg_muted, bg = p.bg2 },
		DifferentiatorConflictOursLine = { bg = p.diff_change },
		DifferentiatorConflictOursToken = { bg = p.diff_text, bold = true },
		DifferentiatorConflictTheirsLine = { bg = p.diff_add },
		DifferentiatorConflictTheirsToken = { bg = p.diff_add_token, bold = true },
		DifferentiatorConflictBaseLine = { bg = p.bg1 },
		DifferentiatorConflictMarker = { fg = p.bg4 },

		MiniIconsAzure = { fg = p.blue },
		MiniIconsBlue = { fg = p.const },
		MiniIconsCyan = { fg = p.cyan },
		MiniIconsGreen = { fg = p.string },
		MiniIconsGrey = { fg = p.fg_muted },
		MiniIconsOrange = { fg = p.orange },
		MiniIconsPurple = { fg = p.purple },
		MiniIconsRed = { fg = p.red },
		MiniIconsYellow = { fg = p.yellow },

		-- =====================================================================
		-- Plugins (Snacks, Blink, Flash, WhichKey, Markview, Multicursor)
		-- =====================================================================
		SnacksNormal = { fg = p.fg, bg = p.bg0 },
		SnacksNormalNC = { fg = p.fg, bg = p.bg0 },
		SnacksWinBar = { fg = p.fg_muted, bg = p.bg0 },
		SnacksWinBarNC = { fg = p.grey, bg = p.bg0 },

		SnacksPicker = { fg = p.fg, bg = p.bg0 },
		SnacksPickerBox = { fg = p.fg, bg = p.bg0 },
		SnacksPickerList = { fg = p.fg, bg = p.bg0 },
		SnacksPickerInput = { fg = p.fg, bg = p.bg0 },
		SnacksPickerPreview = { fg = p.fg, bg = p.bg0 },
		SnacksPickerBoxNormal = { fg = p.fg, bg = p.bg0 },
		SnacksPickerListNormal = { fg = p.fg, bg = p.bg0 },
		SnacksPickerInputNormal = { fg = p.fg, bg = p.bg0 },
		SnacksPickerPreviewNormal = { fg = p.fg, bg = p.bg0 },
		SnacksInputNormal = { fg = p.fg, bg = p.bg0 },
		SnacksInputBorder = { fg = p.float_border, bg = p.bg0 },
		SnacksInputTitle = { fg = p.yellow, bg = p.bg0, bold = true },
		SnacksPickerListCursorLine = { bg = p.bg2 },
		SnacksPickerPreviewCursorLine = { bg = p.bg1 },

		SnacksPickerBorder = { fg = p.float_border, bg = p.bg0 },
		SnacksPickerBoxBorder = { fg = p.float_border, bg = p.bg0 },
		SnacksPickerInputBorder = { fg = p.float_border, bg = p.bg0 },
		SnacksPickerListBorder = { fg = p.float_border, bg = p.bg0 },
		SnacksPickerPreviewBorder = { fg = p.float_border, bg = p.bg0 },

		SnacksPickerTitle = { fg = p.yellow, bg = p.bg0, bold = true },
		SnacksPickerBoxTitle = { fg = p.yellow, bg = p.bg0, bold = true },
		SnacksPickerInputTitle = { fg = p.yellow, bg = p.bg0, bold = true },
		SnacksPickerListTitle = { fg = p.yellow, bg = p.bg0, bold = true },
		SnacksPickerPreviewTitle = { fg = p.yellow, bg = p.bg0, bold = true },
		SnacksPickerFooter = { fg = p.grey, bg = p.bg0 },

		SnacksPickerFile = { fg = p.fg },
		SnacksPickerDir = { fg = p.grey },
		SnacksPickerDirectory = { fg = p.fg_muted },
		SnacksPickerPathHidden = { fg = p.fg },
		SnacksPickerPathIgnored = { fg = p.grey_dim },
		SnacksPickerTree = { fg = p.bg4 },
		SnacksPickerMatch = { fg = p.yellow, bold = true },
		SnacksPickerPrompt = { fg = p.yellow },
		SnacksPickerTotals = { fg = p.grey },
		SnacksPickerGitStatusUntracked = { fg = p.fg_bright },
		SnacksPickerGitStatusModified = { fg = p.yellow },
		SnacksPickerGitStatusAdded = { fg = p.green },
		SnacksPickerGitStatusDeleted = { fg = p.red },
		SnacksPickerGitStatusIgnored = { fg = p.grey_dim },

		SnacksIndent = { fg = p.bg2 },
		SnacksIndentScope = { fg = p.indent },
		SnacksIndentChunk = { fg = p.indent },
		SnacksNotifier = { fg = p.fg, bg = p.bg0 },
		SnacksNotifierHistory = { fg = p.fg, bg = p.bg0 },
		SnacksNotifierBorderError = { fg = p.diag_error, bg = p.bg0 },
		SnacksNotifierBorderWarn = { fg = p.diag_warn, bg = p.bg0 },
		SnacksNotifierBorderInfo = { fg = p.diag_info, bg = p.bg0 },
		SnacksNotifierBorderDebug = { fg = p.grey, bg = p.bg0 },
		SnacksNotifierBorderTrace = { fg = p.purple, bg = p.bg0 },

		BlinkCmpMenu = { fg = p.fg, bg = p.bg1 },
		BlinkCmpMenuBorder = { fg = p.float_border, bg = p.bg1 },
		BlinkCmpMenuSelection = { fg = p.pmenu_sel_fg, bg = p.pmenu_sel_bg },
		BlinkCmpDoc = { fg = p.fg, bg = p.bg1 },
		BlinkCmpDocBorder = { fg = p.float_border, bg = p.bg1 },
		BlinkCmpSignatureHelp = { fg = p.fg, bg = p.bg1 },
		BlinkCmpSignatureHelpBorder = { fg = p.float_border, bg = p.bg1 },
		BlinkCmpLabel = { fg = p.fg },
		BlinkCmpLabelDeprecated = { fg = p.grey, strikethrough = true },
		BlinkCmpLabelMatch = { fg = p.yellow, bold = true },
		BlinkCmpGhostText = { fg = p.grey_dim, italic = true },
		BlinkCmpKindFunction = { fg = p.purple },
		BlinkCmpKindMethod = { fg = p.purple },
		BlinkCmpKindClass = { fg = p.yellow },
		BlinkCmpKindInterface = { fg = p.yellow },
		BlinkCmpKindStruct = { fg = p.yellow },
		BlinkCmpKindModule = { fg = p.yellow },
		BlinkCmpKindVariable = { fg = p.fg },
		BlinkCmpKindField = { fg = p.orange },
		BlinkCmpKindProperty = { fg = p.orange },
		BlinkCmpKindConstant = { fg = p.const },
		BlinkCmpKindKeyword = { fg = p.red },
		BlinkCmpKindSnippet = { fg = p.green },
		BlinkCmpKindText = { fg = p.fg_muted },

		FlashBackdrop = { fg = p.grey_dim },
		FlashMatch = { fg = p.fg_bright, bg = p.search_bg },
		FlashCurrent = { fg = p.bg0, bg = p.yellow, bold = true },
		FlashLabel = { fg = p.bg0, bg = p.red, bold = true },

		WhichKey = { fg = p.purple },
		WhichKeyGroup = { fg = p.yellow },
		WhichKeyDesc = { fg = p.fg },
		WhichKeySeparator = { fg = p.grey },
		WhichKeyBorder = { fg = p.float_border, bg = p.bg1 },
		WhichKeyNormal = { fg = p.fg, bg = p.bg1 },

		MarkviewCode = { bg = p.bg1 },
		MarkviewInlineCode = { fg = p.yellow, bg = p.bg2 },

		MultiCursorCursor = { reverse = true },
		MultiCursorVisual = { link = "Visual" },
		MultiCursorDisabledCursor = { bg = p.bg3 },
	}
end

return M
