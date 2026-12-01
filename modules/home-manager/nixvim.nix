{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    inputs.nixvim.homeModules.nixvim
  ];

  programs.nixvim = {
    enable = true;
    nixpkgs.source = inputs.nixpkgs;
    defaultEditor = true;

    colorschemes.catppuccin = {
      enable = true;
      settings = {
        flavour = "mocha";
      };
    };

    extraPackages = with pkgs; [
      jq
      nixfmt
      black
    ];

    opts = {
      number = true; # Show line numbers
      relativenumber = true; # Relative line numbers (great for movement)
      shiftwidth = 2; # Tab width should be 2
      tabstop = 2;
      expandtab = true; # Use spaces instead of tabs
      smartindent = true; # Auto-indent new lines
      ignorecase = true; # Ignore case in searches...
      smartcase = true; # ...unless there's a capital letter
      swapfile = false; # Modern editors don't really need swapfiles
      undofile = true; # Persistent undo history
    };

    globals.mapleader = " ";

    diagnostic.settings = {
      virtual_text = false;
      virtual_lines = {
        current_line = true;
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Oil<CR>";
        options = {
          desc = "Open parent directory (Oil)";
          silent = true;
        };
      }
    ];

    clipboard = {
      register = "unnamedplus";
      providers.wl-copy.enable = true;
    };

    plugins = {
      telescope = {
        enable = true;
        keymaps = {
          "<leader>ff" = "find_files";
          "<leader>fg" = "live_grep";
        };
      };

      cmp = {
        enable = true;
        autoEnableSources = true;
        settings.sources = [
          { name = "nvim_lsp"; }
          { name = "path"; }
          { name = "buffer"; }
        ];
      };

      oil.enable = true;

      lualine.enable = true;

      # Setup Language Server Protocol (LSP)
      lsp = {
        enable = true;
        servers = {
          bashls.enable = true;
          clangd = {
            enable = true;
            # cmd = [
            #   "clangd"
            #   "--background-index"
            #   "--clang-tidy"
            #   "--header-insertion=iwyu"
            #   "--completion-style=detailed"
            #   "--function-arg-placeholders"
            #   "--fallback-style=llvm"
            #   "--query-driver=/nix/store/*-gcc-*/bin/*g++,/nix/store/*-clang-*/bin/*clang++,/nix/store/*-cuda-*/bin/nvcc,/run/current-system/sw/bin/*,nvcc,g++,clang++"
            # ];
          };
          dockerls.enable = true;
          jsonls.enable = true;
          marksman.enable = true;
          nixd.enable = true;
          ruff.enable = true;
          yamlls.enable = true;
          eslint.enable = true;
          jdtls = {
            enable = true;
            cmd = [
              "${pkgs.jdt-language-server}/bin/jdtls"
              "--jvm-arg=-javaagent:${pkgs.lombok}/share/java/lombok.jar"
            ];
            settings = {
              java.format.enabled = false;
            };
          };
          tinymist.enable = true;
          postgres_lsp.enable = true;
        };
      };

      lint = {
        enable = true;
        autoInstall.enable = true;
        lintersByFt.sql = [ "sqlfluff" ];
        # --stdin-filename makes sqlfluff find the .sqlfluff config next to the file, not nvim's cwd
        linters.sqlfluff.args = [
          "lint"
          "--format=json"
          "--stdin-filename"
          { __raw = "function() return vim.api.nvim_buf_get_name(0) end"; }
          "-"
        ];
      };

      direnv.enable = true;

      # Enable Treesitter for better syntax highlighting
      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
      };

      which-key.enable = true;
      notify.enable = true;

      web-devicons.enable = true;

      bufferline.enable = true;
      gitsigns.enable = true;
      nvim-autopairs.enable = true;
      indent-blankline.enable = true;
      todo-comments.enable = true;

      conform-nvim = {
        enable = true;
        autoInstall.enable = true;
        settings = {
          formatters_by_ft.sql = [ "sqlfluff" ];
          # sqlfluff takes ~0.5s even on tiny files, so give sql more than the default 500ms
          format_on_save.__raw = ''
            function(bufnr)
              return { lsp_fallback = true, timeout_ms = vim.bo[bufnr].filetype == "sql" and 5000 or 500 }
            end
          '';
        };
      };

      markdown-preview = {
        enable = true;
        settings = {
          auto_start = 0;
          auto_close = 1;
          theme = "light";
        };
      };

      typst-preview = {
        enable = true;
      };
    };
  };
}
