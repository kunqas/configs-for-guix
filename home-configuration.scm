(use-modules (gnu home)
             (gnu packages)
             (gnu services)
             (gnu home services)
             (guix packages)
             (guix gexp)
             (guix utils)
             (home fish)
             (home river)
             (home scripts)
             (home foot)
             (home librewolf)
             (home emacs)
             (home sandbox)
             (home gpg-git)
             (home nyxt)
             (home neovim))

(define %is-x230?
  (string=? (gethostname) "thinkpad-x230"))

(define %is-rock4d?
  (string=? (gethostname) "rock4d"))

(define patch-zig-wlroots
  (package-input-rewriting/spec
   `(("zig-wlroots"
      . ,(lambda (p)
           (package
             (inherit p)
             (arguments
              (substitute-keyword-arguments (package-arguments p)
                ((#:tests? _ #f) #f)
                ((#:phases phases #~%standard-phases)
                 #~(modify-phases #$phases
                     (delete 'install-tinywl)))))))))))

(home-environment
 (packages
  (cons
   (if %is-rock4d?
       (patch-zig-wlroots (specification->package "river"))
       (specification->package "river"))
   (specifications->packages
    (append
     '(;; System
       "wlr-randr"
       "wmenu"
       "wl-clipboard"
       "wbg"
       "grimblast"
       "pipewire"
       "wireplumber"
       "dbus"
       "xdg-desktop-portal"
       "xdg-desktop-portal-wlr"
       "xdg-user-dirs"
       "font-iosevka-slab"
       "font-nerd-symbols"
       "bubblewrap"
       "flatpak"
       "pinentry"
       "git"
       "wget"
       "unzip"
       "file"
       "fastfetch"
       "eza"
       "lsix"
       "pulsemixer"

       ;; Emacs
       "emacs-pgtk"
       "emacs-meow"
       "emacs-rainbow-delimiters"
       "emacs-paredit"
       "emacs-geiser"
       "emacs-geiser-guile"
       "emacs-vertico"
       "emacs-corfu"
       "emacs-consult"
       "emacs-dashboard"
       "emacs-magit"
       "emacs-d-mode"
       "emacs-go-mode"
       "emacs-rust-mode"
       "emacs-diff-hl"
       "emacs-eat"
       "emacs-janet-mode"
       "emacs-haskell-mode"
       "emacs-inf-janet"

       ;; Languages
       "gcc-toolchain"
       "binutils"
       "pkg-config"
       "guile"
       "rust"
       "rust:cargo"
       "rust-analyzer"
       "python"

       ;; Dependencies
       "ncurses"
       "guile-ncurses"
       "libxkbcommon"
       "gstreamer"
       "gst-plugins-base"
       "gst-plugins-bad"
       "gst-plugins-good"
       "gst-plugins-ugly"
       "gst-libav"

       ;; Applications
       "emacs"
       "neovim"
       "foot"
       "librewolf"
       "gimp"
       "keepassxc"
       "isync"
       "mu"
       "msmtp"
       "translate-shell"
       "aria2"
       "eza")
     (if %is-x230?
         '("brightnessctl")
         '())
     (if %is-rock4d?
         '()
         '("telegram-desktop"
           "openscad"))))))

 (services
  (append
   (list librewolf-home-service
         foot-home-service
         fish-home-service
         sandbox-home-service
         neovim-home-service)
   emacs-home-services
   river-home-services
   gpg-git-home-services
   (list nyxt-home-service))))

