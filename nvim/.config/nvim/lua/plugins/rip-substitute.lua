-- Modern PCRE2 live search/replace popup.
local register_keymaps = require("config.keymap_registry").register_keymaps
local rip_substitute = require("rip-substitute")

rip_substitute.setup({
	popupWin = {
		title = " rip-substitute",
		border = vim.o.winborder,
		matchCountHlGroup = "Keyword",
		noMatchHlGroup = "ErrorMsg",
		position = "bottom",
		hideSearchReplaceLabels = false,
		hideKeymapHints = false,
		disableCompletions = true,
	},
	prefill = {
		normal = "cursorWord",
		visual = "selection",
		startInReplaceLineIfPrefill = false,
		alsoPrefillReplaceLine = false,
	},
	keymaps = {
		abort = "q",
		confirmAndSubstituteInBuffer = "<CR>",
		insertModeConfirmAndSubstituteInBuffer = "<C-CR>",
		prevSubstitutionInHistory = "<Up>",
		nextSubstitutionInHistory = "<Down>",
		toggleFixedStrings = "<C-f>",
		toggleIgnoreCase = "<C-c>",
		openAtRegex101 = "R",
		showHelp = "?",
	},
	incrementalPreview = {
		matchHlGroup = "IncSearch",
		rangeBackdropBrightness = 50,
	},
	regexOptions = {
		startWithFixedStrings = false,
		startWithIgnoreCase = true,
		pcre2 = true,
		autoBraceSimpleCaptureGroups = true,
	},
	editingBehavior = {
		autoCaptureGroups = false,
	},
	notification = {
		onSuccess = true,
		icon = "",
	},
})

register_keymaps({
	{ "<leader>r", rip_substitute.sub, mode = { "n", "x" }, desc = "Rip substitute" },
})
