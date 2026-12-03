local function tmux(args)
    return (vim.fn.system(vim.list_extend({ "tmux" }, args)):gsub("%s+$", ""))
end

local function wait_for_shell(pane_id)
    vim.wait(2000, function()
        return tmux({ "display-message", "-p", "-t", pane_id, "#{pane_current_command}" }) == "zsh"
    end, 10)
end

-- Runs the command in another tmux pane of the current window, splitting one off if there is none.
local function tmux_run(command)
    local own_pane = vim.env.TMUX_PANE
    local pane_id
    for _, pane in ipairs(vim.split(tmux({ "list-panes", "-t", own_pane, "-F", "#{pane_id}" }), "\n")) do
        if pane ~= own_pane then
            pane_id = pane
        end
    end

    if pane_id then
        -- Stops the previous run.
        tmux({ "send-keys", "-t", pane_id, "C-c" })
    else
        pane_id = tmux({ "split-window", "-h", "-d", "-l", "33%", "-t", own_pane, "-P", "-F", "#{pane_id}" })
    end

    wait_for_shell(pane_id)
    tmux({ "send-keys", "-t", pane_id, "clear; " .. command, "Enter" })
end

local function watchexec(command)
    return "watchexec --clear --on-busy-update=queue -- " .. command
end

vim.keymap.set("n", "<leader>ss", function()
    local rspec_command = watchexec("bin/rspec " .. vim.fn.expand("%:o") .. ":" .. vim.fn.getpos(".")[2])
    tmux_run(rspec_command)
end)

vim.keymap.set("n", "<leader>sf", function()
    local rspec_command = watchexec("bin/rspec " .. vim.fn.expand("%:o"))
    tmux_run(rspec_command)
end)

vim.keymap.set("n", "<leader>sd", function()
    tmux_run("bin/rspec --dry-run --format documentation " .. vim.fn.expand("%:o"))
end)

vim.keymap.set("n", "<leader>ob", function()
    vim.ui.open("http://localhost:3000")
end)
