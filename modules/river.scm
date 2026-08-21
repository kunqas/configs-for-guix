(define-module (river)
  #:use-module (gnu home services)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (ice-9 format)
  #:use-module (srfi srfi-1)
  #:use-module (colors)
  #:export (river-home-services))

(define (hex-raw key)
  (let ((val (c key)))
    (if (and (string? val) (> (string-length val) 0))
        (if (char=? (string-ref val 0) #\#)
            (substring val 1)
            val)
        "000000")))

;; River

(define river-config
  `((environment
     (mod . "Mod4"))

    (filesystem
     (mkdir "wallpaper" "archive" "photo" "screenshots")
     (mv "Downloads/wallhaven*.*" "wallpaper/")
     (mv "Downloads/*.zip" "Downloads/*.tar*" "archive/")
     (mv "Downloads/*.png" "Downloads/*.jpg" "photo/"))

    (displays
     (output "DP-1" #:mode "1920x1080@164.998001Hz" #:pos "0,0")
     (output "HDMI-A-1" #:mode "1920x1080@99.650002Hz" #:pos "1920,0")
     (wallpaper "wallpaper/wallhaven-l8mdoq.jpg"))

    (services
     (restart "pipewire" "wireplumber")
     (start "pipewire" "wireplumber" "pipewire-pulse")
     (kill "xdg-desktop-portal-wlr" "xdg-desktop-portal")
     (portal-launch "xdg-desktop-portal-wlr" "xdg-desktop-portal"))

    (settings
     (focus-follows-cursor normal)
     (set-cursor-warp on-output-change)
     (set-repeat 50 300)
     (border-width 2)
     (border-color-focused ,(string-append "0x" (hex-raw 'bright-white) "ff"))
     (border-color-unfocused ,(string-append "0x" (hex-raw 'surface1) "ff"))
     (rule-add #:app-id "*" ssd))

    (keybindings
     (normal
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
       (W . "spawn librewolf")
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
       (S . "spawn \"sh -c 'mkdir -p $HOME/screenshots && grim -o DP-1 $HOME/screenshots/$(date +%Y-%m-%d_%H-%M-%S).png'\""))

      ("$mod+Shift"
       (E . "exit")
       (H . "swap left")
       (J . "swap down")
       (K . "swap right")
       (L . "swap left")
       (Period . "send-to-output next")
       (Comma . "send-to-output previous"))

      ("$mod+Control"
       (H . "send-layout-cmd rivertile \"main-ratio -0.05\"")
       (L . "send-layout-cmd rivertile \"main-ratio +0.05\"")
       (J . "send-layout-cmd rivertile \"main-count +1\"")
       (K . "send-layout-cmd rivertile \"main-count -1\""))))

    (pointerbindings
     (normal
      ("$mod"
       (BTN_LEFT . "move-view")
       (BTN_RIGHT . "resize-view"))))

    (layout
     (keyboard-layout #:options "grp:win_space_toggle" "us,ru")
     (focus-output "DP-1")
     (default-layout "rivertile")
     (rivertile #:main-ratio 0.5 #:view-padding 6 #:outer-padding 6))))

(define (to-str x)
  (cond
   ((string? x) x)
   ((symbol? x) (symbol->string x))
   ((number? x) (number->string x))
   (else (format #f "~a" x))))

(define (get-keyword key lst default)
  (let ((kv (member key lst)))
    (if (and kv (not (null? (cdr kv))))
        (cadr kv)
        default)))

(define (strip-keywords lst)
  (cond ((null? lst) '())
        ((keyword? (car lst)) (strip-keywords (cddr lst)))
        (else lst)))

;; Other

(define (compile-filesystem exprs)
  (string-join
   (map (lambda (expr)
          (let ((cmd (car expr))
                (args (cdr expr)))
            (case cmd
              ((mkdir)
               (string-append "mkdir -p "
                              (string-join (map (lambda (a) (string-append "$HOME/" (to-str a))) args) " ")))
              ((mv)
               (let ((dest (to-str (car (last-pair args))))
                     (sources (drop-right args 1)))
                 (string-append "mv "
                                (string-join (map (lambda (s) (string-append "$HOME/" (to-str s))) sources) " ")
                                " $HOME/" dest " 2>/dev/null"))))))
        exprs)
   "\n"))

(define (compile-displays exprs)
  (let ((randr-cmds '())
        (bg-cmd ""))
    (for-each
     (lambda (expr)
       (case (car expr)
         ((output)
          (let ((name (to-str (cadr expr)))
                (mode (get-keyword #:mode (cddr expr) ""))
                (pos (get-keyword #:pos (cddr expr) "")))
            (set! randr-cmds (cons (format #f "--output ~a --mode ~a --pos ~a" name mode pos) randr-cmds))))
         ((wallpaper)
          (set! bg-cmd (format #f "wbg $HOME/~a &" (to-str (cadr expr)))))))
     exprs)
    (string-append "wlr-randr " (string-join (reverse randr-cmds) " ") " &\n" bg-cmd)))

(define (compile-services exprs)
  (let ((lines '()))
    (for-each
     (lambda (expr)
       (case (car expr)
         ((kill)
          (set! lines (cons (string-append "killall -9 " (string-join (map to-str (cdr expr)) " ") " 2>/dev/null") lines)))
         ((restart)
          (for-each (lambda (s) (set! lines (cons (string-append "pkill -f " (to-str s)) lines))) (cdr expr)))
         ((start)
          (set! lines (cons "if command -v dbus-update-activation-environment >/dev/null 2>&1; then dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=river; fi" lines))
          (for-each (lambda (s) (set! lines (cons (string-append (to-str s) " &") (cons "sleep 0.5" lines)))) (cdr expr)))
         ((portal-launch)
          (for-each (lambda (p) (set! lines (cons (string-append "$HOME/.guix-home/profile/libexec/" (to-str p) " &") (cons "sleep 0.5" lines)))) (cdr expr)))))
     exprs)
    (string-join (reverse lines) "\n")))

(define (compile-settings exprs)
  (string-join
   (map (lambda (expr)
          (let ((setting (car expr))
                (args (cdr expr)))
            (case setting
              ((border-width border-color-focused border-color-unfocused set-repeat set-cursor-warp focus-follows-cursor)
               (format #f "riverctl ~a ~{~a~^ ~}" setting (map to-str args)))
              ((rule-add)
               (let ((app-id (get-keyword #:app-id args "*"))
                     (type (to-str (car (last-pair args)))))
                 (format #f "riverctl rule-add -app-id '~a' ~a" app-id type))))))
        exprs)
   "\n"))

(define (compile-keybindings bindings-tree)
  (let ((lines '()))
    (for-each
     (lambda (mode-group)
       (let ((mode (to-str (car mode-group))))
         (for-each
          (lambda (mod-group)
            (let ((mod (to-str (car mod-group))))
              (for-each
               (lambda (binding)
                 (let ((key (to-str (car binding)))
                       (action (to-str (cdr binding))))
                   (set! lines (cons (format #f "riverctl map ~a ~a ~a ~a" mode mod key action) lines))))
               (cdr mod-group))))
          (cdr mode-group))))
     bindings-tree)
    (string-join (reverse lines) "\n")))

(define (compile-pointerbindings bindings-tree)
  (let ((lines '()))
    (for-each
     (lambda (mode-group)
       (let ((mode (to-str (car mode-group))))
         (for-each
          (lambda (mod-group)
            (let ((mod (to-str (car mod-group))))
              (for-each
               (lambda (binding)
                 (let ((btn (to-str (car binding)))
                       (action (to-str (cdr binding))))
                   (set! lines (cons (format #f "riverctl map-pointer ~a ~a ~a ~a" mode mod btn action) lines))))
               (cdr mod-group))))
          (cdr mode-group))))
     bindings-tree)
    (string-join (reverse lines) "\n")))

(define (compile-tags)
  (string-join
   (map (lambda (i)
          (let ((tags (number->string (ash 1 (- i 1)))))
            (format #f "riverctl map normal $mod ~a set-focused-tags ~a\nriverctl map normal $mod+Shift ~a set-view-tags ~a"
                    i tags i tags)))
        (iota 9 1))
   "\n"))

(define (compile-layout exprs)
  (let ((lines '()))
    (for-each
     (lambda (expr)
       (case (car expr)
         ((keyboard-layout)
          (let* ((rest (cdr expr))
                 (opts (get-keyword #:options rest ""))
                 (layouts (strip-keywords rest)))
            (set! lines (cons (format #f "riverctl keyboard-layout -options \"~a\" ~{\"~a\"~^ ~}" opts layouts) lines))))
         ((focus-output)
          (set! lines (cons (format #f "riverctl focus-output ~a" (to-str (cadr expr))) lines)))
         ((default-layout)
          (set! lines (cons (format #f "riverctl default-layout ~a" (to-str (cadr expr))) lines)))
         ((rivertile)
          (let ((ratio (get-keyword #:main-ratio (cdr expr) 0.5))
                (v-pad (get-keyword #:view-padding (cdr expr) 6))
                (o-pad (get-keyword #:outer-padding (cdr expr) 6)))
            (set! lines (cons (format #f "rivertile -main-ratio ~a -view-padding ~a -outer-padding ~a &" ratio v-pad o-pad) lines))))))
     exprs)
    (string-join (reverse lines) "\n")))

(define (generate-river-init)
  (let ((env-str (format #f "mod=\"~a\"" (cdr (assoc 'mod (cdr (assoc 'environment river-config))))))
        (fs-str (compile-filesystem (cdr (assoc 'filesystem river-config))))
        (disp-str (compile-displays (cdr (assoc 'displays river-config))))
        (srv-str (compile-services (cdr (assoc 'services river-config))))
        (sets-str (compile-settings (cdr (assoc 'settings river-config))))
        (keys-str (compile-keybindings (cdr (assoc 'keybindings river-config))))
        (point-str (compile-pointerbindings (cdr (assoc 'pointerbindings river-config))))
        (tags-str (compile-tags))
        (layout-str (compile-layout (cdr (assoc 'layout river-config)))))
    (string-join (list "#!/usr/bin/env sh"
                        env-str
                        fs-str
                        disp-str
                        srv-str
                        sets-str
                        keys-str
                        point-str
                        tags-str
                        layout-str)
                 "\n\n")))

(define river-init-config
  (computed-file "init"
    #~(begin
        (call-with-output-file #$output
          (lambda (port)
            (display #$(generate-river-init) port)))
        (chmod #$output #o755))))

(define start-river-script
  (computed-file "start-river.sh"
    #~(begin
        (call-with-output-file #$output
          (lambda (port)
            (display "#!/usr/bin/env sh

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

export WLR_RENDERER=pixman
export WLR_NO_HARDWARE_CURSORS=1
export LIBGL_ALWAYS_SOFTWARE=1

exec dbus-run-session river
" port)))
        (chmod #$output #o755))))

(define (generate-sysinfo)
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

printf \"time:   %s\\nvolume: %s\\nlayout: %s\\nram:    %s\" \"$DATE\" \"$VOL\" \"$LAYOUT\" \"$RAM\" | wmenu -f 'Iosevka Slab 12' -l 4 -p \"status:\" -N ~a -n ~a -S ~a -s ~a -m ~a
"
          (c 'bg)
          (c 'fg)
          (c 'surface1)
          (c 'bright-white)
          (c 'blue)))

(define sysinfo-script
  (computed-file "sysinfo"
    #~(begin
        (call-with-output-file #$output
          (lambda (port)
            (display #$(generate-sysinfo) port)))
        (chmod #$output #o755))))

(define (generate-sort-wmenu)
  (format #f "#!/usr/bin/env sh

mkdir -p $HOME/wallpaper $HOME/archive $HOME/photo $HOME/screenshots

mv $HOME/Downloads/wallhaven*.* $HOME/wallpaper/ 2>/dev/null
mv $HOME/Downloads/*.zip $HOME/Downloads/*.tar* $HOME/archive/ 2>/dev/null
mv $HOME/Downloads/*.png $HOME/Downloads/*.jpg $HOME/photo/ 2>/dev/null

wmenu-run -f 'Iosevka Slab 12' -N ~a -n ~a -S ~a -s ~a -m ~a
"
          (c 'bg)
          (c 'fg)
          (c 'surface1)
          (c 'bright-white)
          (c 'blue)))

(define sort-wmenu-script
  (computed-file "sort-and-wmenu"
    #~(begin
        (call-with-output-file #$output
          (lambda (port)
            (display #$(generate-sort-wmenu) port)))
        (chmod #$output #o755))))

(define river-files-service
  (simple-service 'river-files
                  home-files-service-type
                  `((".config/river/init" ,river-init-config)
                    (".local/bin/start-river.sh" ,start-river-script)
                    (".local/bin/sysinfo" ,sysinfo-script)
                    (".local/bin/sort-and-wmenu" ,sort-wmenu-script))))

(define wayland-env-service
  (simple-service 'wayland-env-vars
                  home-environment-variables-service-type
                  '(("XDG_SESSION_TYPE" . "wayland")
                    ("XDG_CURRENT_DESKTOP" . "river")
                    ("MOZ_ENABLE_WAYLAND" . "1")
                    ("GTK_CSD" . "0")
                    ("QT_WAYLAND_DISABLE_WINDOWDECORATION" . "1")
                    ("WLR_RENDERER" . "pixman")
                    ("WLR_NO_HARDWARE_CURSORS" . "1")
                    ("LIBGL_ALWAYS_SOFTWARE" . "1")
                    ("XDG_DATA_DIRS" . "$HOME/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:$XDG_DATA_DIRS")
                    ("PATH" . "$HOME/.local/share/flatpak/exports/bin:/var/lib/flatpak/exports/bin:$PATH"))))

(define-public river-home-services
  (list river-files-service wayland-env-service))
