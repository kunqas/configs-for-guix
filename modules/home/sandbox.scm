(define-module (home sandbox)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:export (sandbox-home-service))

(define %is-x230?
  (string=? (gethostname) "thinkpad-x230"))

(define %is-rock4d?
  (string=? (gethostname) "rock4d"))

(define %is-desktop?
  (and (not %is-x230?) (not %is-rock4d?)))

(define %gpu-binds
  (if %is-desktop?
      (string-append
       "    --dev-bind-try /dev/dri /dev/dri \\\n"
       "    --dev-bind-try /dev/nvidia0 /dev/nvidia0 \\\n"
       "    --dev-bind-try /dev/nvidiactl /dev/nvidiactl \\\n"
       "    --dev-bind-try /dev/nvidia-modeset /dev/nvidia-modeset \\\n"
       "    --dev-bind-try /dev/nvidia-uvm /dev/nvidia-uvm \\\n")
      "    --dev-bind-try /dev/dri /dev/dri \\\n"))

(define %nvidia-find
  (if %is-desktop?
      (string-append
       "NVDA=\"\"\n"
       "for d in /gnu/store/*-nvda-*; do\n"
       "    [ -e \"$d/lib/libEGL.so.1\" ] && NVDA=\"$d\"\n"
       "done\n")
      ""))

(define %nvidia-env
  (if %is-desktop?
      (string-append
       "    --setenv GBM_BACKEND nvidia-drm \\\n"
       "    --setenv __GLX_VENDOR_LIBRARY_NAME nvidia \\\n"
       "    --setenv GBM_BACKENDS_PATH \"${NVDA:+$NVDA/lib/gbm}\" \\\n"
       "    --setenv __EGL_VENDOR_LIBRARY_DIRS /run/current-system/profile/share/glvnd/egl_vendor.d \\\n"
       "    --setenv __EGL_EXTERNAL_PLATFORM_CONFIG_DIRS /run/current-system/profile/share/egl/egl_external_platform.d \\\n"
       "    --setenv LD_LIBRARY_PATH \"${NVDA:+$NVDA/lib}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\" \\\n")
      ""))

(define (make-sandbox-runner name bin source-dir target-dir extra-binds)
  (program-file
   name
   #~(execlp "sh" "sh" "-c"
             (string-append
              "mkdir -p $HOME/Downloads $HOME/screenshots $HOME/" #$source-dir "\n"
              "P=$HOME/.guix-home/profile/bin\n"
              #$%nvidia-find
              "exec $P/bwrap --ro-bind /gnu/store /gnu/store --ro-bind /etc /etc \\\n"
              "    --ro-bind /var/guix/profiles /var/guix/profiles \\\n"
              "    --ro-bind-try /run/current-system/profile /run/current-system/profile \\\n"
              "    --ro-bind /sys /sys \\\n"
              "    --dev /dev --proc /proc --tmpfs /tmp --tmpfs $HOME \\\n"
              #$%gpu-binds
              "    --ro-bind $HOME/.guix-home $HOME/.guix-home \\\n"
              "    --bind $HOME/Downloads $HOME/Downloads --bind $HOME/screenshots $HOME/screenshots \\\n"
              "    --bind $HOME/" #$source-dir " $HOME/" #$target-dir " \\\n"
              "    --bind $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY \\\n"
              "    --bind-try $XDG_RUNTIME_DIR/pulse/native $XDG_RUNTIME_DIR/pulse/native \\\n"
              "    " #$extra-binds " \\\n"
              "    --setenv WAYLAND_DISPLAY \"$WAYLAND_DISPLAY\" --setenv XDG_RUNTIME_DIR \"$XDG_RUNTIME_DIR\" \\\n"
              #$%nvidia-env
              "    -- $P/" #$bin " \"$@\""))))

(define (make-librewolf-sandbox-runner name source-dir target-dir)
  (if %is-desktop?
      (program-file
       name
       #~(execlp "sh" "sh" "-c"
                 (string-append
                  "mkdir -p $HOME/Downloads $HOME/screenshots $HOME/" #$source-dir "\n"
                  "P=$HOME/.guix-home/profile/bin\n"
                  "WRAP=\"$(readlink -f \"$P/librewolf\")\"\n"
                  #$%nvidia-find
                  "WRAP_LIBS=\"$(sed -n 's/^export LD_LIBRARY_PATH=\"\\(.*\\)\\${LD_LIBRARY_PATH.*\"/\\1/p' \"$WRAP\" | tr ':' '\\n' | grep -v 'mesa-' | paste -sd ':' -)\"\n"
                  "WRAP_DATA=\"$(sed -n 's/^export XDG_DATA_DIRS=\"\\(.*\\)\\${XDG_DATA_DIRS.*\"/\\1/p' \"$WRAP\")\"\n"
                  "REAL_BIN=\"$(sed -n 's/^exec -a \"\\$0\" \"\\([^\"]*\\)\".*/\\1/p' \"$WRAP\")\"\n"
                  "FINAL_LIBS=\"${NVDA:+$NVDA/lib}${WRAP_LIBS:+:$WRAP_LIBS}\"\n"
                  "FINAL_DATA=\"${WRAP_DATA:+$WRAP_DATA:}${XDG_DATA_DIRS:-}\"\n"
                  "exec $P/bwrap --ro-bind /gnu/store /gnu/store --ro-bind /etc /etc \\\n"
                  "    --ro-bind /var/guix/profiles /var/guix/profiles \\\n"
                  "    --ro-bind-try /run/current-system/profile /run/current-system/profile \\\n"
                  "    --ro-bind /sys /sys \\\n"
                  "    --dev /dev --proc /proc --tmpfs /tmp --tmpfs $HOME \\\n"
                  #$%gpu-binds
                  "    --ro-bind $HOME/.guix-home $HOME/.guix-home \\\n"
                  "    --bind $HOME/Downloads $HOME/Downloads --bind $HOME/screenshots $HOME/screenshots \\\n"
                  "    --bind $HOME/" #$source-dir " $HOME/" #$target-dir " \\\n"
                  "    --bind $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY \\\n"
                  "    --bind-try $XDG_RUNTIME_DIR/pulse/native $XDG_RUNTIME_DIR/pulse/native \\\n"
                  "    --setenv WAYLAND_DISPLAY \"$WAYLAND_DISPLAY\" --setenv XDG_RUNTIME_DIR \"$XDG_RUNTIME_DIR\" \\\n"
                  "    --setenv MOZ_ENABLE_WAYLAND 1 \\\n"
                  "    --setenv GBM_BACKEND nvidia-drm \\\n"
                  "    --setenv __GLX_VENDOR_LIBRARY_NAME nvidia \\\n"
                  "    --setenv GBM_BACKENDS_PATH \"${NVDA:+$NVDA/lib/gbm}\" \\\n"
                  "    --setenv __EGL_VENDOR_LIBRARY_DIRS /run/current-system/profile/share/glvnd/egl_vendor.d \\\n"
                  "    --setenv __EGL_EXTERNAL_PLATFORM_CONFIG_DIRS /run/current-system/profile/share/egl/egl_external_platform.d \\\n"
                  "    --setenv MOZ_DISABLE_RDD_SANDBOX 1 \\\n"
                  "    --setenv XDG_DATA_DIRS \"$FINAL_DATA\" \\\n"
                  "    --setenv MOZ_LEGACY_PROFILES 1 \\\n"
                  "    --setenv MOZ_ALLOW_DOWNGRADE 1 \\\n"
                  "    --setenv LD_LIBRARY_PATH \"$FINAL_LIBS\" \\\n"
                  "    -- \"$REAL_BIN\" \"$@\"")))
      (make-sandbox-runner name "librewolf" source-dir target-dir "--setenv MOZ_ENABLE_WAYLAND 1")))

(define (make-tor-sandbox-runner name bin source-dir extra-binds)
  (program-file
   name
   #~(execlp "sh" "sh" "-c"
             (string-append
              "mkdir -p $HOME/Downloads $HOME/" #$source-dir "\n"
              "P=$HOME/.guix-home/profile/bin\n"
              #$%nvidia-find
              "exec $P/bwrap --ro-bind /gnu/store /gnu/store --ro-bind /etc /etc \\\n"
              "    --ro-bind /var/guix/profiles /var/guix/profiles \\\n"
              "    --ro-bind-try /run/current-system/profile /run/current-system/profile \\\n"
              "    --ro-bind /sys /sys \\\n"
              "    --dev /dev --proc /proc --tmpfs /tmp --tmpfs $HOME \\\n"
              #$%gpu-binds
              "    --ro-bind $HOME/.guix-home $HOME/.guix-home \\\n"
              "    --bind $HOME/Downloads $HOME/Downloads \\\n"
              "    --bind $HOME/" #$source-dir " $HOME/" #$source-dir " \\\n"
              "    --bind $HOME/" #$source-dir " $HOME/.torbrowser \\\n"
              "    --bind $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY \\\n"
              "    " #$extra-binds " \\\n"
              "    --setenv WAYLAND_DISPLAY \"$WAYLAND_DISPLAY\" --setenv XDG_RUNTIME_DIR \"$XDG_RUNTIME_DIR\" \\\n"
              #$%nvidia-env
              "    -- $P/" #$bin " \"$@\""))))

(define sandbox-home-service
  (simple-service
   'sandbox-apps-desktop-service home-files-service-type
   `((".local/bin/librewolf-sandbox"
      ,(make-librewolf-sandbox-runner "librewolf-sandbox" ".librewolf-sandbox" ".librewolf"))
     (".local/bin/telegram-sandbox"
      ,(make-sandbox-runner "telegram-sandbox" "Telegram" ".telegram-sandbox" ".local/share/TelegramDesktop"
                            "--bind-try $XDG_RUNTIME_DIR/bus $XDG_RUNTIME_DIR/bus --setenv QT_QPA_PLATFORM wayland"))
     (".local/bin/tor-sandbox"
      ,(make-tor-sandbox-runner "tor-sandbox" "torbrowser" ".tor-sandbox" "")))))

