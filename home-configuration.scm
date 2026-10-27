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
             (home gpg-git))

(define %is-x230?
  (string=? (gethostname) "thinkpad-x230"))

(home-environment
 (packages
  (specifications->packages
   (append
    '("wget"
      "unzip"
      "foot"
      "helix"
      "librewolf"
      "fastfetch"
      "git"
      "gcc-toolchain"
      "pkg-config"
      "river-classic"
      "wlr-randr"
      "wmenu"
      "pipewire"
      "wireplumber"
      "dbus"
      "wbg"
      "gimp"
      "ncurses"
      "grimblast"
      "file"
      "bubblewrap"
      "xdg-desktop-portal"
      "xdg-desktop-portal-wlr"
      "xdg-user-dirs"
      "guile"
      "guile-ncurses"
      "telegram-desktop"
      "font-iosevka-slab"
      "font-nerd-symbols"
      "rust"
      "emacs-rust-mode"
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
      "emacs-inf-janet"
      "janet-spork" 
      "janet"
      "gopls"
      "gdc"
      "dub"
      "binutils"
      "rust-analyzer"
      "flatpak"
      "lsix"
      "eza"
      "pulsemixer"
      "translate-shell"
      "torbrowser"
      "keepassxc"
      "grt"
      "python"
      "aria2"
      "pinentry")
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
   gpg-git-home-services)))
