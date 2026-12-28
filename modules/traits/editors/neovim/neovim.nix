{
  inputs,
  ...
}:

{
  flake = {

    nixosModules.default =
      {
        config,
        lib,
        pkgs,
        box ? null,
        ...
      }:

      let
        cfg = config.traits.neovim;
      in
      {
        options.traits.neovim = {
          enable = lib.mkEnableOption "Neovim" // {
            default = box.isStation or false;
          };
        };

        config = lib.mkIf cfg.enable {

          programs = {

            nano.enable = false;

            neovim = {
              enable = true;
              viAlias = true;
              vimAlias = true;
              defaultEditor = true;

              configure = {

                customRC = ''
                  set mouse=
                '';

                packages.myVimPackage = {
                  start = [ pkgs.vimPlugins.vim-nix ];
                };
              };
            };
          };

          environment.variables.EDITOR = "nvim";
        };
      };

    homeModules.default =
      {
        config,
        nixosConfig,
        lib,
        pkgs,
        ...
      }:

      let
        cfg = nixosConfig.traits.neovim;
      in
      {
        imports = [
          inputs.nvf.homeModules.default
        ];

        config = lib.mkIf cfg.enable (

          (lib.optionalAttrs nixosConfig.traits.stylix.enable {
            stylix.targets.nvf.enable = false;
          })

          // {

            programs = {

              # home.shellAliases.vimdiff = "nvim -d";
              fish.shellAbbrs.vimdiff = "nvim -d";

              nvf = {
                enable = true;
                enableManpages = true;

                settings = {
                  vim = {
                    # https://cmp.saghen.dev/
                    autocomplete.blink-cmp = {
                      enable = true;
                      mappings.close = "<Esc>";
                      setupOpts.completion.menu.auto_show = false;
                    };

                    binds.whichKey.enable = true;

                    # https://nvf.notashelf.dev/options.html?#option-vim.enableLuaLoader
                    # enableLuaLoader = true;

                    bell = "visual";

                    clipboard = {
                      enable = true;
                      providers.wl-copy.enable = true;
                    };

                    comments.comment-nvim.enable = true;

                    extraPackages = [ pkgs.ripgrep ];

                    filetree.neo-tree = {
                      enable = true;

                      setupOpts = {
                        enable_cursor_hijack = true;
                        follow_current_file.enabled = true;
                        use_libuv_file_watcher = true;
                      };
                    };

                    globals = {
                      mapleader = " ";
                      maplocalleader = " ";
                      termguicolors = true;
                    };

                    keymaps = [
                      {
                        action = "<Nop>";
                        desc = "Leader";
                        key = "<Space>";
                        mode = "n";
                      }

                      {
                        action = "<Cmd>nohlsearch<Enter>";
                        desc = "Clear search results";
                        key = "<Esc>";
                        mode = "n";
                      }

                      {
                        action = "<Cmd>Pick help<Enter>";
                        desc = "Search help";
                        key = "<Leader>hh";
                        mode = "n";
                      }

                      {
                        action = "<Cmd>Pick files<Enter>";
                        desc = "Search files";
                        key = "<Leader><Leader>";
                        mode = "n";
                      }

                      {
                        action = "<Cmd>Pick grep_live<Enter>";
                        desc = "Search file contents";
                        key = "<Leader>/";
                        mode = "n";
                      }

                      {
                        action = "<Cmd>Pick buffers<Enter>";
                        desc = "Select buffers";
                        key = "<Leader>bb";
                        mode = "n";
                      }

                      {
                        action = "<Cmd>Pick resume<Enter>";
                        desc = "Resume last picker";
                        key = "<Leader>'";
                        mode = "n";
                      }

                      {
                        action = "<Cmd>Neotree<Enter>";
                        desc = "Neo-tree";
                        key = "<Leader>op";
                        mode = "n";
                      }

                      {
                        action = "vim.lsp.buf.rename";
                        desc = "LSP rename";
                        key = "<Leader>cr";
                        lua = true;
                        mode = "n";
                      }
                    ];

                    languages = {

                      enableFormat = true;
                      enableTreesitter = true;

                      awk.enable = true;
                      bash.enable = true;
                      clang.enable = true;

                      go = {
                        enable = true;
                        dap.enable = true;
                        format.type = [ "gofumpt" ];
                      };

                      lua.enable = true;
                      nix.enable = true;
                      typst.enable = true;
                    };

                    lsp = {
                      enable = true;
                      formatOnSave = true;
                      inlayHints.enable = true;
                      lightbulb.enable = true;
                      lspSignature.enable = !config.programs.nvf.settings.vim.autocomplete.blink-cmp.enable;
                    };

                    mini.pick.enable = true;

                    git.neogit.enable = true;

                    notes.orgmode.enable = true;

                    options = {

                      # Tab handling and autoindenting
                      autoindent = true;
                      tabstop = 4;
                      shiftwidth = 4;
                      expandtab = true;

                      # Search
                      incsearch = true;
                      ignorecase = true;
                      smartcase = true;

                      # Line numbering
                      number = true;
                      relativenumber = true;

                      autoread = true;
                      updatetime = 100;
                      spell = false;
                      wrap = false;
                      signcolumn = "yes";
                      swapfile = false;
                      winborder = "rounded";
                    };

                    statusline.lualine = {
                      enable = true;
                      integrations.breadcrumbs.nvim-navic.enable = true;
                    };

                    theme = {
                      enable = true;
                      default = "dracula";
                      themes.dracula = {
                        enable = true;
                        # https://github.com/Mofiqul/dracula.nvim#-configuration
                        setupOpts.italic_comment = true;
                      };
                    };

                    treesitter.enable = true;

                    ui = {
                      borders.enable = true;
                      noice.enable = true;
                    };

                    utility = {
                      direnv.enable = true;
                      preview.glow.enable = true;
                    };

                    viAlias = true;
                    vimAlias = true;
                  };
                };
              };
            };

            home.packages = [
              (pkgs.writeShellApplication {
                name = "nvf-pristine";
                runtimeInputs = [ pkgs.coreutils ];
                text = ''
                  echo 'Cleaning NVF Neovim state…'
                  rm -rfv ~/.cache/{nvf,nvim} ~/.local/state/{nvf,nvim} ~/.local/share/{nvf,nvim}
                '';
              })
            ];
          }
        );
      };
  };
}
