local function is_nim_root_marker(name)
	return name == ".git" or name:match("%.nimble$") ~= nil
end

return {
	cmd = { "nimlangserver" },
	filetypes = { "nim" },
	root_dir = function(bufnr, on_dir)
		local filename = vim.api.nvim_buf_get_name(bufnr)
		local found = vim.fs.find(is_nim_root_marker, { path = filename, upward = true })[1]
		if found then
			on_dir(vim.fs.dirname(found))
		end
	end,
}
