(define-module (home river)
  #:use-module (gnu home services)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (ice-9 format)
  #:use-module (srfi srfi-1)
  #:use-module (home colors)
  #:use-module (home scripts)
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
     (S . "spawn \"LIBGL_ALWAYS_SOFTWARE=1 grt\"")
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
