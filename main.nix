{
  qml-go-lsp,
  pkgs,
  ...
}: {
  vim = {
    extraLuaFiles = [
      (pkgs.writeText "dashboard-banner.lua" ''
        local status, alpha = pcall(require, "alpha")
        if status then
          local dashboard = require("alpha.themes.dashboard")

          -- 1. Create your custom blue highlight group safely
          vim.api.nvim_set_hl(0, "AlphaBlueHeader", { fg = "#8aadf4" })

          local banner_placed = false

          -- 2. Modify dashboard elements dynamically
          for _, element in ipairs(dashboard.config.layout) do
            if element.type == "text" then
              if not banner_placed then
                element.opts.hl = "AlphaBlueHeader"
                element.val = {
                  "                                                                       ",
                  "                                                                     ",
                  "       ████ ██████           █████      ██                     ",
                  "      ███████████             █████                             ",
                  "      █████████ ███████████████████ ███   ███████████   ",
                  "     █████████  ███    █████████████ █████ ██████████████   ",
                  "    █████████ ██████████ █████████ █████ █████ ████ █████   ",
                  "  ███████████ ███    ███ █████████ █████ █████ ████ █████  ",
                  " ██████  █████████████████████ ████ █████ █████ ████ ██████ ",
                  "                                                                       ",
                }
                banner_placed = true
              else
                element.val = {}
              end
            end

            -- 3. Filter buttons using legacy v2 character sets
            if element.type == "group" then
              -- SWAPPED: Using legacy symbols to ensure absolute fallback compatibility
              local b1 = dashboard.button("e", "  New file", "<cmd>ene <BAR> startinsert <CR>")
              local b2 = dashboard.button("f", "  Find file", "<cmd>Telescope find_files<CR>")
              local b3 = dashboard.button("t", "  Find Notes", "<cmd>TodoTelescope<CR>")
              local b4 = dashboard.button("q", "  Exit", "<cmd>qa<CR>")

              b1.opts.hl_shortcut = "Number"
              b2.opts.hl_shortcut = "Number"
              b3.opts.hl_shortcut = "Number"
              b4.opts.hl_shortcut = "Number"

              element.val = { b1, b2, b3, b4 }
            end
          end

          alpha.setup(dashboard.config)
        end
      '')
    ];

    theme = {
      enable = true;
      transparent = true;
      name = "catppuccin";
      style = "macchiato";
    };

    visuals = {
      nvim-web-devicons.enable = true;
      indent-blankline.enable = true;
    };

    statusline.lualine = {
      enable = true;
      theme = "auto";
    };

    dashboard.alpha = {
      enable = true;
      theme = "dashboard";
    };

    notes.todo-comments = {
      enable = true;
      setupOpts = {
        signs = true; # Show icons in the signs column
        highlight = {
          before = "";
          keyword = "wide"; # Highlight styles: "fg", "bg", "wide"
          after = "fg";
        };
        keywords = {
          FIX = {
            icon = " ";
            color = "error";
            alt = ["FIXME" "BUG"];
          };
          TODO = {
            icon = " ";
            color = "info";
          };
          NOTE = {
            icon = " ";
            color = "hint";
            alt = ["INFO"];
          };
          TEST = {
            icon = "⏲ ";
            color = "test";
            alt = ["TESTING"];
          };
          HACK = {
            icon = " ";
            color = "warning";
          };
          WARN = {
            icon = " ";
            color = "warning";
            alt = ["WARNING"];
          };
        };
      };
    };

    lsp = {
      enable = true;
      formatOnSave = true;
      trouble.enable = true;
    };

    autocomplete.blink-cmp = {
      enable = true;

      friendly-snippets.enable = true;
      setupOpts = {
        keymap.preset = "default"; # options: "default", "super-tab", "enter"
        sources.default = ["lsp" "path" "snippets" "buffer"];
      };
    };

    snippets.luasnip.enable = true;

    debugger = {
      nvim-dap = {
        enable = true;
        ui.enable = true;
      };
    };

    diagnostics.enable = true;
    diagnostics.config = {
      virtual_text = true;
      underline = true;
      signs = true;
    };

    languages = {
      enableTreesitter = true;
      enableFormat = true;
      enableDAP = true;

      clang = {
        enable = true;

        lsp.enable = true;
        lsp.servers = ["clangd"];

        treesitter.enable = true;
        dap.enable = true;

        format.enable = true;
        format.type = ["clang-format"];
      };

      python = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
        dap.enable = true;
      };

      typescript = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;

        format.enable = true;
        format.type = ["biome"];
      };

      css = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
      };

      html = {
        enable = true;
        lsp.enable = true;
        format.enable = false;
      };

      nix = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
      };

      markdown = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
        extensions.render-markdown-nvim.enable = true;
      };

      glsl = {
        enable = true;
        treesitter.enable = true;
      };

      rust = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
        dap.enable = true;
      };

      go = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
        dap.enable = true;
      };

      lua = {
        enable = true;
        lsp.enable = true;
        treesitter.enable = true;
      };

      qml.enable = true;
    };

    extraPackages =
      (with pkgs; [
        lldb_19 # C / C++ / Rust
        python3Packages.debugpy
        vscode-js-debug # JavaScript/TypeScript Debugger
        delve # Go Debugger

        luau # Roblox Lua
        luau-lsp
        rojo
        stylua

        lazygit # for the popup
      ])
      ++ [
        qml-go-lsp.packages.${pkgs.stdenv.hostPlatform.system}.default # qml
      ];

    lsp = {
      servers = {
        qmlls = {
          enable = true;
          cmd = pkgs.lib.mkForce ["qml-language-server"];
        };

        luau_lsp = {
          enable = true;

          cmd = let
            globalTypes = pkgs.fetchurl {
              url = "https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau";
              hash = "sha256-BsvGqScsG7rOeIDeoqFrS8LgG6+yXn51Puv0zoxngkg=";
            };

            apiDocs = pkgs.fetchurl {
              url = "https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/api-docs/en-us.json";
              hash = "sha256-wFK30NLkaGqOcPkX3/UCpNXy7BetczvQgfIp0ATPoGc=";
            };
          in [
            "luau-lsp"
            "lsp"
            "--definitions=${globalTypes}"
            "--docs=${apiDocs}"
          ];

          filetypes = ["luau"];

          setupOpts = {
            root_dir = ''
              require('lspconfig.util').root_pattern(".git", "default.project.json")
            '';
            settings = {
              "luau-lsp" = {
                platform = {
                  type = "roblox";
                };
                sourcemap = {
                  enabled = true;
                  autogenerate = false;
                  sourcemapFile = "sourcemap.json";
                };
                types = {
                  roblox = true;
                };
              };
            };
          };
        };
      };
    };

    telescope.enable = true;
    filetree.neo-tree.enable = true;
    tabline.nvimBufferline.enable = true;
    git.enable = true;

    terminal.toggleterm = {
      enable = true;
      lazygit.enable = true;
    };

    viAlias = false;
    vimAlias = true;

    options.shiftwidth = 2;
    # luaConfigRC.filetype-tabs = ''
    #    local tab_group = vim.api.nvim_create_augroup("FileTypeTabs", { clear = true })
    #
    # vim.api.nvim_create_autocmd("FileType", {
    #   group = tab_group,
    #   pattern = { "c", "cpp", "python", "go", "rust", "javascript", "js", "qml", "qmljs", "html" },
    #   callback = function()
    #     -- Use a scheduled callback to run AFTER other plugins settle down
    #     vim.schedule(function()
    #       vim.opt_local.tabstop = 4
    #       vim.opt_local.softtabstop = 4
    #       vim.opt_local.shiftwidth = 4
    #       vim.opt_local.expandtab = true
    #     end)
    #   end,
    # })
    #'';

    globals = {
      html_indent_width = 2;
    };

    formatter.conform-nvim.setupOpts = {
      formatters_by_ft = {
        html = ["prettier"];
      };

      formatters = {
        clang-format = {
          # This appends the exact 4-space argument to the binary command array
          prepend_args = ["-style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4}"];
        };

        prettier = {
          argsAfter = ["--tab-width" "2"];
        };

        # Handles: TypeScript (per your languages.typescript.format.type selection)
        biome = {
          argsAfter = ["format" "--indent-style" "space" "--indent-width" "4"];
        };

        # Handles: Python (Matches common NVF Python defaults)
        ruff_format = {
          argsAfter = ["--indent-width" "4"];
        };
      };
    };

    globals.mapleader = " ";
    options.timeoutlen = 500;

    keymaps = [
      {
        key = "<leader>fg";
        mode = "n";
        action = ":Telescope find_files<CR>";
        silent = true;
        desc = "Telescope Find Files";
      }

      {
        key = "<leader>ff";
        mode = "n";
        action = ":Telescope live_grep<CR>";
        silent = true;
        desc = "Telescope Live Grep";
      }

      {
        key = "<leader><C-a>";
        mode = "n";
        action = ":lua vim.lsp.buf.code_action()<CR>";
        silent = true;
        desc = "LSP: trigger code actions";
      }

      {
        key = "<leader>aa";
        mode = "n";
        action = ":Neotree toggle<CR>";
        silent = true;
        desc = "Toggles Neo-Tree";
      }

      {
        key = "<C-d>";
        mode = "n";
        action = "<C-d>zz";
        silent = true;
        desc = "Scrolls down but keeps cursor in center";
      }

      {
        key = "<C-b>";
        mode = "n";
        action = "<C-u>zz";
        silent = true;
        desc = "Scrolls up but keeps cursor in center";
      }

      {
        key = "qs";
        mode = "n";
        action = ":w | bp | bd #<CR>";
        silent = true;
        desc = "Saves and cloes the buffer tab(closes tab on tob bar)";
      }

      {
        key = "gt";
        mode = "n";
        action = ":bnext<CR>";
        silent = true;
        desc = "moves to the next buffer with tab moving keys";
      }

      {
        key = "g<S-t>";
        mode = "n";
        action = ":bprev<CR>";
        silent = true;
        desc = "moves to the next buffer with tab moving keys";
      }

      {
        key = "<Esc>";
        mode = "t";
        action = "<C-\\><C-n>";
        silent = true;
        desc = "Escape terminal mode";
      }
    ];
  };
}
