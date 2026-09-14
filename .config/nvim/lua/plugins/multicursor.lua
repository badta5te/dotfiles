return {
  "jake-stewart/multicursor.nvim",
  branch = "1.0",
  config = function()
    local mc = require("multicursor-nvim")
    mc.setup()

    local set = vim.keymap.set

    -- RubyMine-style: select word/selection, Ctrl-G adds next occurrence.
    set({ "n", "x" }, "<C-g>", function()
      mc.matchAddCursor(1)
    end, { desc = "Add Cursor to Next Occurrence" })
    set({ "n", "x" }, "<C-S-g>", function()
      mc.matchAddCursor(-1)
    end, { desc = "Add Cursor to Previous Occurrence" })

    -- Add or remove cursors above/below with the mouse.
    set("n", "<c-leftmouse>", mc.handleMouse)
    set("n", "<c-leftdrag>", mc.handleMouseDrag)
    set("n", "<c-leftrelease>", mc.handleMouseRelease)

    -- Disable and enable cursors.
    set({ "n", "x" }, "<c-q>", mc.toggleCursor, { desc = "Toggle Cursor" })

    -- Same actions under <leader>v, so they show up in the which-key menu
    -- (the <C-g> binds above are global keymaps, so <leader>? "Buffer
    -- Keymaps" won't list them).
    set({ "n", "x" }, "<leader>vn", function()
      mc.matchAddCursor(1)
    end, { desc = "Add Cursor to Next Occurrence" })
    set({ "n", "x" }, "<leader>vp", function()
      mc.matchAddCursor(-1)
    end, { desc = "Add Cursor to Previous Occurrence" })
    set({ "n", "x" }, "<leader>vq", mc.toggleCursor, { desc = "Toggle Cursor" })

    -- Mappings only active while there are multiple cursors.
    mc.addKeymapLayer(function(layerSet)
      layerSet({ "n", "x" }, "<left>", mc.prevCursor)
      layerSet({ "n", "x" }, "<right>", mc.nextCursor)
      layerSet({ "n", "x" }, "<leader>x", mc.deleteCursor)

      layerSet("n", "<esc>", function()
        if not mc.cursorsEnabled() then
          mc.enableCursors()
        else
          mc.clearCursors()
        end
      end)
    end)

    local hl = vim.api.nvim_set_hl
    hl(0, "MultiCursorCursor", { reverse = true })
    hl(0, "MultiCursorVisual", { link = "Visual" })
    hl(0, "MultiCursorSign", { link = "SignColumn" })
    hl(0, "MultiCursorMatchPreview", { link = "Search" })
    hl(0, "MultiCursorDisabledCursor", { reverse = true })
    hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
    hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
  end,
}
