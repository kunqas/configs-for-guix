(define-module (home neovim)
  #:use-module (gnu home services)
  #:use-module (gnu packages base)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (home colors)
  #:use-module (ice-9 format)
  #:export (neovim-home-service))

(define (hex key)
  (let ((val (c key)))
    (if (char=? (string-ref val 0) #\#)
        val
        (string-append "#" val))))

(define %palette-keys
  '(bg fg surface0 surface1 surface2 overlay0 overlay1
       red orange yellow green cyan blue magenta bright-white))

(define neovim-palette
  (plain-file "palette.lua"
    (string-append
     "return {\n"
     (string-join
      (map (lambda (k)
             (let ((name (string-map (lambda (ch) (if (char=? ch #\-) #\_ ch))
                                     (symbol->string k))))
               (format #f "  ~a = '~a'," name (hex k))))
           %palette-keys)
      "\n")
     "\n}\n")))

(define %plugins
  '(("plenary.nvim" "https://github.com/nvim-lua/plenary.nvim.git" #f #f)
    ("nvim-web-devicons" "https://github.com/nvim-tree/nvim-web-devicons.git" #f #f)
    ("nvim-treesitter" "https://github.com/nvim-treesitter/nvim-treesitter.git" #f "master")
    ("gitsigns.nvim" "https://github.com/lewis6991/gitsigns.nvim.git" #f #f)
    ("telescope.nvim" "https://github.com/nvim-telescope/telescope.nvim.git" #f #f)
    ("telescope-fzf-native.nvim" "https://github.com/nvim-telescope/telescope-fzf-native.nvim.git" make #f)
    ("lualine.nvim" "https://github.com/nvim-lualine/lualine.nvim.git" #f #f)
    ("nvim-cmp" "https://github.com/hrsh7th/nvim-cmp.git" #f #f)
    ("cmp-buffer" "https://github.com/hrsh7th/cmp-buffer.git" #f #f)
    ("cmp-nvim-lsp" "https://github.com/hrsh7th/cmp-nvim-lsp.git" #f #f)
    ("rainbow-delimiters.nvim" "https://github.com/HiPhish/rainbow-delimiters.nvim.git" #f #f)
    ("vim-matchup" "https://github.com/andymass/vim-matchup.git" #f #f)
    ("nvim-autopairs" "https://github.com/windwp/nvim-autopairs.git" #f #f)))

(define neovim-plugins-activation
  #~(begin
      (use-modules (guix build utils))
      (let* ((data-home (or (getenv "XDG_DATA_HOME")
                            (string-append (getenv "HOME") "/.local/share")))
             (pack-dir (string-append data-home "/nvim/site/pack/plugins/start"))
             (make #$(file-append gnu-make "/bin/make")))
        (mkdir-p pack-dir)
        (for-each
         (lambda (p)
           (let* ((name (car p))
                  (url (cadr p))
                  (build (caddr p))
                  (branch (cadddr p))
                  (dest (string-append pack-dir "/" name)))
             (unless (file-exists? dest)
               (if branch
                   (system* "git" "clone" "--depth=1" "-b" branch url dest)
                   (system* "git" "clone" "--depth=1" url dest)))
             (when (and (eq? build 'make)
                        (not (file-exists? (string-append dest "/build/libfzf.so"))))
               (system* make "-C" dest))))
         '#$%plugins))))

(define neovim-home-service
  (service
   (service-type
    (name 'home-neovim)
    (extensions
     (list (service-extension
            home-files-service-type
            (const `((".config/nvim/init.lua" ,(local-file "nvim/init.lua"))
                     (".config/nvim/colors/dark-theme.lua" ,(local-file "nvim/colors/dark-theme.lua"))
                     (".config/nvim/lua/options.lua" ,(local-file "nvim/lua/options.lua"))
                     (".config/nvim/lua/keymaps.lua" ,(local-file "nvim/lua/keymaps.lua"))
                     (".config/nvim/lua/dashboard.lua" ,(local-file "nvim/lua/dashboard.lua"))
                     (".config/nvim/lua/plugins.lua" ,(local-file "nvim/lua/plugins.lua"))
                     (".config/nvim/lua/lualine_cfg.lua" ,(local-file "nvim/lua/lualine_cfg.lua"))
                     (".config/nvim/lua/lsp.lua" ,(local-file "nvim/lua/lsp.lua"))
                     (".config/nvim/lua/palette.lua" ,neovim-palette))))
           (service-extension
            home-activation-service-type
            (const neovim-plugins-activation))))
    (default-value #f)
    (description "Manage nvim colors and plugins."))
   #f))
