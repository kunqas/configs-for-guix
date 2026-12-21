(use-modules (gnu home)
             (gnu packages)
             (gnu services)
             (gnu home services)
             (home fish)
             (home river)
             (home scripts)
             (home foot)
             (home librewolf)
             (home emacs)
             (home helix)
             (home sandbox)
             (home gpg-git)
             (home nyxt))

(define %is-x230?
  (string=? (gethostname) "thinkpad-x230"))

(home-environment
 (packages
  (specifications->packages
   (append
    '(;; System
      "river"
      "wlr-randr"
      "wmenu"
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
      "rust-analyzer"
      "ghc"
      "cabal-install"
      "gopls"
      "gdc"
      "dub"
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
      "foot"
      "helix"
      "librewolf"
      "torbrowser"
      "telegram-desktop"
      "gimp"
      "keepassxc"
      "isync"
      "mu"
      "msmtp"
      "translate-shell"
      "aria2")
    (if %is-x230?
        '("brightnessctl")
        '()))))

 (services
  (append
   (list librewolf-home-service
         foot-home-service
         fish-home-service
         helix-home-service
         sandbox-home-service)
   emacs-home-services
   river-home-services
   gpg-git-home-services
   (list nyxt-home-service))))
