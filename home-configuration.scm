(use-modules (gnu home)
             (gnu packages)
             (gnu services)
             (gnu home services)
             (fish)
             (river)
             (foot)
             (librewolf)
             (emacs)
             (helix)
             (sandbox)) 

(home-environment
 (packages
  (specifications->packages
   '("wget"
     "unzip"
     "foot"
     "helix"
     "librewolf"
     "fastfetch"
     "git"
     "river"
     "wlr-randr"
     "wmenu"
     "pipewire"
     "wireplumber"
     "dbus"
     "wbg"
     "gimp"
     "ncurses"
     "grim"
     "slurp"
     "file"
     "bubblewrap"
     "xdg-desktop-portal"
     "xdg-desktop-portal-wlr"
     "xdg-user-dirs"
     "guile"
     "guile-ncurses"
     "telegram-desktop"
     "font-iosevka-slab"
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
     "flatpak"
     "lsix"
     "eza"
     "zzz"
     "pulsemixer"
     "translate-shell"
     "torbrowser")))

 (services
  (append
   (list librewolf-home-service
         foot-home-service
         fish-home-service
         helix-home-service
         sandbox-home-service) 
   emacs-home-services
   river-home-services)))
