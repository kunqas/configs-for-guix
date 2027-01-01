(define-module (home scripts)
  #:use-module (guix gexp)
  #:use-module (gnu packages commencement)
  #:use-module (gnu packages xdisorg)
  #:use-module (ice-9 format)
  #:use-module (home colors)
  #:export (start-river-script
            screenshot-script
            sysinfo-script
            sort-wmenu-script))

(define %is-x230?
  (string=? (gethostname) "thinkpad-x230"))

(define %is-rock4d?
  (string=? (gethostname) "rock4d"))

(define (make-executable-script name content)
  (computed-file name
    #~(begin
        (call-with-output-file #$output (lambda (p) (display #$content p)))
        (chmod #$output #o755))))

(define force-720p-lib
  (computed-file "force-720p.so"
    (with-imported-modules '((guix build utils))
      #~(begin
          (use-modules (guix build utils))
          (setenv "C_INCLUDE_PATH"
                  (string-append #$(file-append gcc-toolchain "/include") ":"
                                 #$(file-append libdrm "/include/libdrm") ":"
                                 #$(file-append libdrm "/include")))
          (setenv "LIBRARY_PATH"
                  #$(file-append gcc-toolchain "/lib"))
          (setenv "PATH"
                  #$(file-append gcc-toolchain "/bin"))
          (invoke "gcc" "-shared" "-fPIC"
                  #$(local-file "files/force-720p.c")
                  "-o" #$output
                  "-ldl")))))

(define start-river-script
  (let ((header
         "#!/usr/bin/env sh
unset DISPLAY
USER_ID=$(id -u)
export XDG_RUNTIME_DIR=\"/run/user/$USER_ID\"
if [ ! -w \"$XDG_RUNTIME_DIR\" ]; then
    export XDG_RUNTIME_DIR=\"/tmp/run-$USER_ID\"
    mkdir -p \"$XDG_RUNTIME_DIR\"
    chmod 700 \"$XDG_RUNTIME_DIR\"
fi

export PATH=\"$HOME/.local/bin:$HOME/.guix-home/profile/bin:$HOME/.config/guix/current/bin:$PATH\"
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=river
")
        (footer
         "
pkill -x sing-box 2>/dev/null
pkill -x rill 2>/dev/null
\"$HOME/.local/bin/proxy-de\" >/dev/null 2>&1 &

exec dbus-run-session river -c \"$HOME/.local/bin/rill\"\n")
        (nvidia-env
         "unset VK_ADD_DRIVER_FILES
unset VK_ICD_FILENAMES
NVDA=\"\"
for d in /gnu/store/*-nvda-*; do
    if [ -e \"$d/lib/libEGL.so.1\" ]; then
        NVDA=\"$d\"
    fi
done
if [ -n \"$NVDA\" ]; then
    export LD_LIBRARY_PATH=\"$NVDA/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\"
    export GBM_BACKENDS_PATH=\"$NVDA/lib/gbm\"
fi
export GBM_BACKEND=nvidia-drm
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export WLR_NO_HARDWARE_CURSORS=1
export WLR_RENDERER=gles2
export NVD_BACKEND=direct\n"))
    (computed-file "start-river.sh"
      #~(begin
          (call-with-output-file #$output
            (lambda (p)
              (display #$header p)
              #$(cond
                 (%is-x230?
                  #~(display "export LIBGL_ALWAYS_SOFTWARE=0\n" p))
                 (%is-rock4d?
                  #~(format p "export LD_PRELOAD=\"~a\"\n" #$force-720p-lib))
                 (else
                  #~(display #$nvidia-env p)))
              (display #$footer p)))
          (chmod #$output #o755)))))

(define screenshot-script
  (make-executable-script "screenshot"
    "#!/usr/bin/env sh
mkdir -p \"$HOME/screenshots\"
FILE=\"$HOME/screenshots/$(date +%Y-%m-%d_%H-%M-%S).png\"
grimblast --freeze copysave area \"$FILE\"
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
DATE=$(date \"+%H:%M | %d %b\")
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
