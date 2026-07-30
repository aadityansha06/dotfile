-- ========================================================================== --
--  NEOVIM: VS CODE EDITION (Bottom Terminal + Arrow Keys)
-- ========================================================================== --

-- 1. CORE SETTINGS
--------------------------------------------------------------------------------
vim.g.mapleader = " "
vim.opt.number = true           
vim.opt.relativenumber = false  
vim.opt.tabstop = 4             
vim.opt.shiftwidth = 4          
vim.opt.expandtab = true        
vim.opt.smartindent = true      
vim.opt.scrolloff = 8           
vim.opt.termguicolors = true    
vim.opt.mouse = "a"             
vim.opt.cursorline = true       
vim.opt.splitright = true       
vim.opt.splitbelow = true       
vim.opt.clipboard = "unnamedplus" 

-- Detect .cu files as CUDA
vim.filetype.add({ extension = { cu = "cuda", cuh = "cuda" } })

-- 2. BOOTSTRAP LAZY.NVIM
--------------------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- 3. PLUGINS SETUP
--------------------------------------------------------------------------------
require("lazy").setup({

    -- A. THEME
    { 
        "ellisonleao/gruvbox.nvim", 
        priority = 1000, 
        config = function()
            vim.cmd.colorscheme("gruvbox")
            vim.o.background = "dark" 
        end
    },

    -- B. FILE TREE (Ctrl+B)
    {
        "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("nvim-tree").setup({ 
                view = { width = 30 },
                sync_root_with_cwd = true,
                update_focused_file = { enable = true },
            })
        end,
    },

    -- C. TABS (Bufferline)
    {
        "akinsho/bufferline.nvim",
        version = "*",
        dependencies = "nvim-tree/nvim-web-devicons",
        config = function()
            require("bufferline").setup({
                options = {
                    mode = "buffers",
                    separator_style = "slant",
                    always_show_bufferline = true,
                    diagnostics = "nvim_lsp",
                    offsets = { { filetype = "NvimTree", text = "File Explorer", text_align = "left" } }
                }
            })
        end
    },

    -- D. TERMINAL (Bottom Split - VS Code Style)
    {
        "akinsho/toggleterm.nvim",
        version = "*",
        config = function()
            require("toggleterm").setup({
                size = 15,              -- Default height
                open_mapping = [[<C-`>]], -- Ctrl + ` to toggle
                direction = 'horizontal', -- Open at BOTTOM
                shade_terminals = true,
                start_in_insert = true,
                insert_mappings = true,   -- Allow using keymaps inside terminal
                terminal_mappings = true,
                persist_size = true,
                close_on_exit = true,
            })
        end
    },

    -- E. TELESCOPE
    {
        "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            local builtin = require('telescope.builtin')
            vim.keymap.set('n', '<C-p>', builtin.find_files, { desc = "Find Files" })
            vim.keymap.set('n', '<C-S-f>', builtin.live_grep, { desc = "Search Text" })
        end
    },

    -- F. SYNTAX HIGHLIGHTING
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = { "c", "cpp", "cuda", "lua", "python" },
                highlight = { enable = true },
            })
        end
    },

    -- G. AUTO PAIRS & COMMENTS
    { "windwp/nvim-autopairs", event = "InsertEnter", config = true },
    {
        "numToStr/Comment.nvim",
        config = function()
            require("Comment").setup({ toggler = { line = '<C-_>' }, opleader = { line = '<C-_>' } })
        end
    },

    -- H. LSP (C/CUDA)
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            "williamboman/mason.nvim",
            "williamboman/mason-lspconfig.nvim",
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/nvim-cmp",
            "L3MON4D3/LuaSnip",
        },
        config = function()
            require("mason").setup()
            require("mason-lspconfig").setup({ ensure_installed = { "clangd", "lua_ls", "pyright" } })

            local cmp = require("cmp")
            local cmp_autopairs = require('nvim-autopairs.completion.cmp')
            cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())

            cmp.setup({
                snippet = { expand = function(args) require('luasnip').lsp_expand(args.body) end },
                mapping = cmp.mapping.preset.insert({
                    ['<C-Space>'] = cmp.mapping.complete(),
                    ['<CR>'] = cmp.mapping.confirm({ select = true }),
                    ['<Tab>'] = cmp.mapping.select_next_item(),
                    ['<S-Tab>'] = cmp.mapping.select_prev_item(),
                }),
                sources = cmp.config.sources({ { name = 'nvim_lsp' }, { name = 'buffer' } })
            })

            local capabilities = require('cmp_nvim_lsp').default_capabilities()
            local lspconfig = require("lspconfig")
            
            lspconfig.lua_ls.setup({ capabilities = capabilities })
            lspconfig.clangd.setup({
                capabilities = capabilities,
                cmd = { "clangd", "--background-index", "--clang-tidy" },
                filetypes = { "c", "cpp", "cuda" },
            })

            vim.diagnostic.config({
                virtual_text = { prefix = '●' },
                signs = true,
                float = { border = 'rounded' },
            })
        end
    },
})
-- Toggle LSP completely (Space + q)
-- This stops the engine: no errors, no hints, no autocomplete.
vim.keymap.set('n', '<leader>q', function()
    local clients = vim.lsp.get_active_clients({ bufnr = 0 })
    if #clients > 0 then
        vim.cmd("LspStop")
        print("LSP Stopped (Errors Hidden)")
    else
        vim.cmd("LspStart")
        print("LSP Started (Errors Visible)")
    end
end, { desc = "Toggle LSP Stop/Start" })
-- 4. KEYBINDINGS
--------------------------------------------------------------------------------
local k = vim.keymap.set
local opts = { noremap = true, silent = true }

-- -> BASICS
k({ "n", "i", "v" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save" })
k("n", "<C-z>", "u", opts)
k("i", "<C-z>", "<C-o>u", opts)
k("n", "<C-y>", "<C-r>", opts)
k("n", "<C-b>", ":NvimTreeToggle<CR>", opts)
-- Select All (Ctrl+A)
vim.keymap.set({'n', 'i', 'v'}, '<C-a>', '<Esc>ggVG', { desc = "Select All" })

-- Select Word (Ctrl+q) 
-- This selects the word and lets you use arrows/hjkl to expand selection
vim.keymap.set('n', '<C-q>', 'viw', { desc = "Select Word" })
-- -> COPY/PASTE
k("v", "<C-c>", '"+y', opts)
k("v", "<C-x>", '"+d', opts)
k("n", "<C-v>", '"+p', opts)
k("i", "<C-v>", '<C-r>+', opts)

-- -> TABS (Buffers)
k("n", "<C-n>", ":enew<CR>", opts)             -- New Tab
k("n", "<C-w>", ":bdelete<CR>", opts)          -- Close Tab
k("n", "<Tab>", ":BufferLineCycleNext<CR>", opts)   -- Next Tab
k("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", opts) -- Prev Tab

-- -> FORMATTING (Space + f)
-- Uses clangd to auto-format C/CUDA code
k({ "n", "v" }, "<leader>f", function()
    vim.lsp.buf.format({ async = true })
end, { desc = "Format Code" })

-- -> PARAGRAPH MOVEMENT (Space + p)
-- Jump Cursor to Next/Prev Paragraph (Empty lines)
k("n", "<leader>p", "}", { desc = "Jump Next Paragraph" })
k("n", "<leader>P", "{", { desc = "Jump Prev Paragraph" })

-- -> TERMINAL NAVIGATION (Switch with Alt + Arrow)
-- Works in Normal Mode
k("n", "<A-Left>", "<C-w>h", opts)
k("n", "<A-Down>", "<C-w>j", opts)
k("n", "<A-Up>", "<C-w>k", opts)
k("n", "<A-Right>", "<C-w>l", opts)

-- Works INSIDE Terminal Mode (Exit terminal mode, then move)
k("t", "<A-Left>", [[<C-\><C-n><C-w>h]], opts)
k("t", "<A-Down>", [[<C-\><C-n><C-w>j]], opts)
k("t", "<A-Up>", [[<C-\><C-n><C-w>k]], opts)
k("t", "<A-Right>", [[<C-\><C-n><C-w>l]], opts)

-- -> WINDOW RESIZING (Shift + Arrow)
-- Shift+Up/Down = Taller/Shorter
-- Shift+Left/Right = Wider/Narrower
k("n", "<S-Up>", ":resize -2<CR>", opts)
k("n", "<S-Down>", ":resize +2<CR>", opts)
k("n", "<S-Left>", ":vertical resize -2<CR>", opts)
k("n", "<S-Right>", ":vertical resize +2<CR>", opts)

-- Also allow resizing while inside the terminal
k("t", "<S-Up>", [[<C-\><C-n>:resize -2<CR>i]], opts)
k("t", "<S-Down>", [[<C-\><C-n>:resize +2<CR>i]], opts)

-- -> ERROR HANDLING
k('n', '<leader>e', vim.diagnostic.open_float, opts)
k('n', '<leader>ca', vim.lsp.buf.code_action, opts)

print("Setup Complete: Terminal at Bottom | Alt+Arrow to Switch | Shift+Arrow to Resize")







