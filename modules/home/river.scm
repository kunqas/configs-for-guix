(define-module (home river)
  #:use-module (gnu home services)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (ice-9 format)
  #:use-module (srfi srfi-1)
  #:use-module (home colors)
  #:export (river-home-services))

(define %is-x230?
  (string=? (gethostname) "thinkpad-x230"))

(define (hex-raw key)
  (let ((val (c key)))
    (if (and (string? val) (> (string-length val) 0))
        (if (char=? (string-ref val 0) #\#) (substring val 1) val)
        "000000")))

(define (to-str x)
  (cond ((string? x) x)
        ((symbol? x) (symbol->string x))
        ((number? x) (number->string x))
        (else (format #f "~a" x))))

(define (compile-maps type bindings)
  (string-join
   (append-map
    (lambda (mode-group)
      (let ((mode (car mode-group)))
        (append-map
         (lambda (mod-group)
           (let ((mod (car mod-group)))
             (map (lambda (b)
                    (format #f "riverctl ~a ~a ~a ~a ~a" type mode mod (car b) (cdr b)))
                  (cdr mod-group))))
         (cdr mode-group))))
    bindings) "\n"))

(define (compile-tags)
  (string-join
   (map (lambda (i)
          (let ((t (ash 1 (- i 1))))
            (format #f "riverctl map normal $mod ~a set-focused-tags ~a\nriverctl map normal $mod+Shift ~a set-view-tags ~a" i t i t)))
        (iota 9 1)) "\n"))

(define keybindings
  '(normal
    (None
     (XF86AudioRaiseVolume . "spawn \"wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+\"")
     (XF86AudioLowerVolume . "spawn \"wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-\"")
     (XF86AudioMute . "spawn \"wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle\"")
     (XF86MonBrightnessDown . "spawn \"brightnessctl set 5%-\"")
     (XF86MonBrightnessUp . "spawn \"brightnessctl set +5%\"")
     (F11 . "spawn \"brightnessctl set 25%-\"")
     (F12 . "spawn \"brightnessctl set +25%\""))
    ("$mod"
     (Return . "spawn foot")
     (W . "spawn librewolf-sandbox")
     (T . "spawn telegram-sandbox")
     (S . "spawn grt")
     (E . "spawn emacs")
     (D . "spawn $HOME/.local/bin/sort-and-wmenu")
     (Q . "close")
     (G . "toggle-float")
     (H . "focus-view left")
     (J . "focus-view down")
     (K . "focus-view up")
     (L . "focus-view right")
     (Period . "focus-output next")
     (Comma . "focus-output previous")
     (I . "spawn $HOME/.local/bin/sysinfo"))
    ("Mod1+Shift"
     (S . "spawn screenshot"))
    ("$mod+Shift"
     (E . "exit")
     (H . "swap left")
     (J . "swap down")
     (K . "swap up")
     (L . "swap right")
     (Period . "send-to-output next")
     (Comma . "send-to-output previous"))
    ("$mod+Control"
     (H . "send-layout-cmd rivertile \"main-ratio -0.05\"")
     (L . "send-layout-cmd rivertile \"main-ratio +0.05\"")
     (J . "send-layout-cmd rivertile \"main-count +1\"")
     (K . "send-layout-cmd rivertile \"main-count -1\""))))

(define pointerbindings
  '(normal
    ("$mod"
     (BTN_LEFT . "move-view")
     (BTN_RIGHT . "resize-view"))))

(define (generate-river-init)
  (string-join
   (list
    "#!/usr/bin/env sh"
    "mod=\"Mod4\""
    
    (if %is-x230?
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=river 2>/dev/null"
        "dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=river GBM_BACKEND __GLX_VENDOR_LIBRARY_NAME 2>/dev/null")
    
    (if %is-x230?
        "wbg $HOME/wallpaper/activ/*.* &"
        "wlr-randr --output DP-1 --mode 1920x1080@164.998001Hz --pos 0,0 --output HDMI-A-1 --mode 1920x1080@99.650002Hz --pos 1920,0 &\nwbg $HOME/wallpaper/activ/*.* &")

    "pipewire &"
    "wireplumber &"
    "pipewire-pulse &"
    "$HOME/hysteria.sh &"

    "killall -q xdg-desktop-portal xdg-desktop-portal-wlr"
    "xdg-desktop-portal-wlr &"
    "sleep 1"
    "xdg-desktop-portal &"

    "riverctl focus-follows-cursor normal"
    "riverctl set-cursor-warp on-output-change"
    "riverctl set-repeat 50 300"
    "riverctl border-width 2"
    (format #f "riverctl border-color-focused 0x~aff" (hex-raw 'bright-white))
    (format #f "riverctl border-color-unfocused 0x~aff" (hex-raw 'surface1))
    "riverctl rule-add -app-id '*' ssd"

    (compile-maps "map" (list keybindings))
    (compile-maps "map-pointer" (list pointerbindings))
    (compile-tags)

    "riverctl keyboard-layout -options \"grp:win_space_toggle\" us,ru"
    (if %is-x230? "" "riverctl focus-output DP-1")
    "riverctl default-layout rivertile"
    "rivertile -main-ratio 0.5 -view-padding 6 -outer-padding 6 &")
   "\n\n"))

(define (make-executable-script name content)
  (computed-file name
    #~(begin
        (call-with-output-file #$output (lambda (p) (display #$content p)))
        (chmod #$output #o755))))

(define start-river-script
  (make-executable-script "start-river.sh"
    (if %is-x230?
        "#!/usr/bin/env sh
unset DISPLAY
USER_ID=$(id -u)
export XDG_RUNTIME_DIR=\"/run/user/$USER_ID\"
if [ ! -d \"$XDG_RUNTIME_DIR\" ]; then
    export XDG_RUNTIME_DIR=\"/tmp/run-$USER_ID\"
    mkdir -p \"$XDG_RUNTIME_DIR\"
    chmod 700 \"$XDG_RUNTIME_DIR\"
fi

export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=river
export LIBGL_ALWAYS_SOFTWARE=0

exec dbus-run-session river\n"
        "#!/usr/bin/env sh
unset DISPLAY
USER_ID=$(id -u)
export XDG_RUNTIME_DIR=\"/run/user/$USER_ID\"
if [ ! -d \"$XDG_RUNTIME_DIR\" ]; then
    export XDG_RUNTIME_DIR=\"/tmp/run-$USER_ID\"
    mkdir -p \"$XDG_RUNTIME_DIR\"
    chmod 700 \"$XDG_RUNTIME_DIR\"
fi

export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=river
export GBM_BACKEND=nvidia-drm
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export WLR_NO_HARDWARE_CURSORS=1
export WLR_RENDERER=vulkan
export NVD_BACKEND=direct

exec dbus-run-session river\n")))

(define screenshot-script
  (make-executable-script "screenshot"
    "#!/usr/bin/env sh
mkdir -p \"$HOME/screenshots\"
FILE=\"$HOME/screenshots/$(date +%Y-%m-%d_%H-%M-%S).png\"
grim -g \"$(slurp)\" \"$FILE\" && wl-copy < \"$FILE\"
"))

(define sysinfo-script
  (make-executable-script "sysinfo"
    (if %is-x230?
        (format #f "#!/usr/bin/env sh
DATE=$(date \"+%H:%M | %a, %d %b\")
if command -v wpctl >/dev/null 2>&1; then
    VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)\"%\"}')
elif command -v pamixer >/dev/null 2>&1; then
    VOL=\"$(pamixer --get-volume)%\"
else
    VOL=$(amixer get Master | grep -oQ \"\\[off\\]\" && echo \"Mute\" || amixer get Master | grep -oM 1 \"[0-9]*%\" | head -n1)
fi
LAYOUT=$(swaymsg -t get_inputs 2>/dev/null | jq -r '.[] | select(.type==\"keyboard\") | .xkb_active_layout_name' | head -n1)
if [ -z \"$LAYOUT\" ]; then
    LAYOUT=$(riverctl get-layout 2>/dev/null || echo \"us\")
fi
BAT=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo \"N/A\")
RAM=$(free -m | awk '/Mem:/ {printf \"%d/%d MB (%.0f%%)\", $3, $2, $3/$2*100}')
printf \"time:    %s\\nvolume: %s\\nlayout: %s\\nbat:    %s%%\\nram:     %s\" \"$DATE\" \"$VOL\" \"$LAYOUT\" \"$BAT\" \"$RAM\" | wmenu -f 'Iosevka Slab 12' -l 5 -p \"status:\" -N ~a -n ~a -S ~a -s ~a -m ~a\n"
                (c 'bg) (c 'fg) (c 'surface1) (c 'bright-white) (c 'blue))
        (format #f "#!/usr/bin/env sh
DATE=$(date \"+%H:%M | %a, %d %b\")
if command -v wpctl >/dev/null 2>&1; then
    VOL=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)\"%\"}')
elif command -v pamixer >/dev/null 2>&1; then
    VOL=\"$(pamixer --get-volume)%\"
else
    VOL=$(amixer get Master | grep -oQ \"\\[off\\]\" && echo \"Mute\" || amixer get Master | grep -oM 1 \"[0-9]*%\" | head -n1)
fi
LAYOUT=$(swaymsg -t get_inputs 2>/dev/null | jq -r '.[] | select(.type==\"keyboard\") | .xkb_active_layout_name' | head -n1)
if [ -z \"$LAYOUT\" ]; then
    LAYOUT=$(riverctl get-layout 2>/dev/null || echo \"us\")
fi
RAM=$(free -m | awk '/Mem:/ {printf \"%d/%d MB (%.0f%%)\", $3, $2, $3/$2*100}')
printf \"time:    %s\\nvolume: %s\\nlayout: %s\\nram:     %s\" \"$DATE\" \"$VOL\" \"$LAYOUT\" \"$RAM\" | wmenu -f 'Iosevka Slab 12' -l 4 -p \"status:\" -N ~a -n ~a -S ~a -s ~a -m ~a\n"
                (c 'bg) (c 'fg) (c 'surface1) (c 'bright-white) (c 'blue)))))

(define sort-wmenu-script
  (make-executable-script "sort-and-wmenu"
    (format #f "#!/usr/bin/env sh
mkdir -p $HOME/wallpaper $HOME/archive $HOME/photo $HOME/screenshots
mv $HOME/Downloads/wallhaven*.* $HOME/wallpaper/ 2>/dev/null
mv $HOME/Downloads/*.zip $HOME/Downloads/*.tar* $HOME/archive/ 2>/dev/null
mv $HOME/Downloads/*.png $HOME/Downloads/*.jpg $HOME/photo/ 2>/dev/null
wmenu-run -f 'Iosevka Slab 12' -N ~a -n ~a -S ~a -s ~a -m ~a\n"
            (c 'bg) (c 'fg) (c 'surface1) (c 'bright-white) (c 'blue))))

(define river-files-service
  (simple-service 'river-files
                home-files-service-type
                `((".config/river/init" ,(make-executable-script "init" (generate-river-init)))
                  (".local/bin/start-river.sh" ,start-river-script)
                  (".local/bin/screenshot" ,screenshot-script)
                  (".local/bin/sysinfo" ,sysinfo-script)
                  (".local/bin/sort-and-wmenu" ,sort-wmenu-script))))

(define wayland-env-service
  (simple-service 'wayland-env-vars
                home-environment-variables-service-type
                (append
                 '(("XDG_SESSION_TYPE" . "wayland")
                   ("XDG_CURRENT_DESKTOP" . "river")
                   ("GTK_CSD" . "0")
                   ("QT_WAYLAND_DISABLE_WINDOWDECORATION" . "1"))
                 (if %is-x230?
                     '()
                     '(("GBM_BACKEND" . "nvidia-drm")
                       ("__GLX_VENDOR_LIBRARY_NAME" . "nvidia")
                       ("WLR_NO_HARDWARE_CURSORS" . "1")
                       ("WLR_RENDERER" . "vulkan")
                       ("NVD_BACKEND" . "direct"))))))

(define river-home-services
  (list river-files-service wayland-env-service))
