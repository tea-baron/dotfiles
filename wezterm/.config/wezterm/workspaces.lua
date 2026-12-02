local wezterm = require "wezterm"
local exports = {}

local PROJECTS_ROOT = "Projects"
local MAX_SCAN_DEPTH = 3

local function is_directory(path)
    -- `wezterm.glob(path .. "/*")` returns entries only for readable non-empty dirs;
    -- checking `.git` handles empty/hidden-only dirs too.
    return #wezterm.glob(path .. "/*") > 0 or #wezterm.glob(path .. "/.git") > 0
end

local function is_git_root(path)
    return #wezterm.glob(path .. "/.git") > 0
end

local function format_label(path, projects_base)
    local rel = path:sub(#projects_base + 2) -- strip "<projects_base>/"
    -- Keep grouping prefixes compact (e.g. "CryptoProjects/CopyCat" -> "Crypto/CopyCat")
    rel = rel:gsub("Projects/", "/")
    return rel
end

-- Walk `~/Projects` up to `MAX_SCAN_DEPTH`, stopping at git roots (including worktrees
-- like `neovim/dusk/main` and `bonsai/server/main`). Falls back to adding non-git
-- project folders when no descendant git roots are found.
local function find_projects(directory, projects, projects_base, depth)
    local found_any = false

    for _, entry in ipairs(wezterm.glob(directory .. "/*")) do
        if is_directory(entry) then
            if is_git_root(entry) then
                table.insert(projects, {
                    id = entry,
                    label = format_label(entry, projects_base),
                })
                found_any = true
            elseif depth < MAX_SCAN_DEPTH then
                local child_found = find_projects(entry, projects, projects_base, depth + 1)
                if child_found then
                    found_any = true
                elseif depth == 1 and not entry:match(PROJECTS_ROOT .. "$") then
                    -- Top-level non-git project folder (e.g. AlinaWebsite)
                    table.insert(projects, {
                        id = entry,
                        label = format_label(entry, projects_base),
                    })
                    found_any = true
                elseif depth == 2 and directory:match(PROJECTS_ROOT .. "$") then
                    -- Non-git project inside a `*Projects` group (e.g. XcodeProjects/DateView)
                    table.insert(projects, {
                        id = entry,
                        label = format_label(entry, projects_base),
                    })
                    found_any = true
                end
            end
        end
    end

    return found_any
end

function exports.choose_workspace()
    local projects = {
        { id = wezterm.home_dir, label = "Home" },
        { id = wezterm.home_dir .. "/.dotfiles", label = "Dotfiles" },
        { id = wezterm.config_dir, label = "Wezterm Config" },
        { id = wezterm.home_dir .. "/.config/nvim", label = "Neovim Config" },
    }

    local projects_base = wezterm.home_dir .. "/" .. PROJECTS_ROOT
    find_projects(projects_base, projects, projects_base, 1)

    return wezterm.action.InputSelector {
        title = "Workspaces",
        choices = projects,
        fuzzy = true,
        action = wezterm.action_callback(function(child_window, child_pane, id, label)
            if not label then return end
            child_window:perform_action(wezterm.action.SwitchToWorkspace {
                -- Use the full unique label (e.g. "neovim/dusk/main") so worktrees
                -- ending in "main" never collide across repositories.
                name = label,
                spawn = {
                    cwd = id,
                },
            }, child_pane)
        end)
    }
end

return exports
