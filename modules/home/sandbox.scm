(define-module (home sandbox)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:export (sandbox-home-service))

(define (make-sandbox-runner name bin source-dir target-dir extra-binds)
  (program-file
   name
   #~(execlp "sh" "sh" "-c"
             (string-append
              "mkdir -p $HOME/Downloads $HOME/screenshots $HOME/" #$source-dir "\n"
              "P=$HOME/.guix-home/profile/bin\n"
              "exec $P/bwrap --ro-bind /gnu/store /gnu/store --ro-bind /etc /etc \\\n"
              "    --ro-bind /var/guix/profiles /var/guix/profiles \\\n"
              "    --dev /dev --proc /proc --tmpfs /tmp --tmpfs $HOME \\\n"
              "    --ro-bind $HOME/.guix-home $HOME/.guix-home \\\n"
              "    --bind $HOME/Downloads $HOME/Downloads --bind $HOME/screenshots $HOME/screenshots \\\n"
              "    --bind $HOME/" #$source-dir " $HOME/" #$target-dir " \\\n"
              "    --bind $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY \\\n"
              "    --bind-try $XDG_RUNTIME_DIR/pulse/native $XDG_RUNTIME_DIR/pulse/native \\\n"
              "    " #$extra-binds " \\\n"
              "    --setenv WAYLAND_DISPLAY \"$WAYLAND_DISPLAY\" --setenv XDG_RUNTIME_DIR \"$XDG_RUNTIME_DIR\" \\\n"
              "    --setenv LIBGL_ALWAYS_SOFTWARE 1 \\\n"
              "    -- $P/" #$bin " \"$@\""))))

(define (make-tor-sandbox-runner name bin source-dir extra-binds)
  (program-file
   name
   #~(execlp "sh" "sh" "-c"
             (string-append
              "mkdir -p $HOME/Downloads $HOME/" #$source-dir "\n"
              "P=$HOME/.guix-home/profile/bin\n"
              "exec $P/bwrap --ro-bind /gnu/store /gnu/store --ro-bind /etc /etc \\\n"
              "    --ro-bind /var/guix/profiles /var/guix/profiles \\\n"
              "    --dev /dev --proc /proc --tmpfs /tmp --tmpfs $HOME \\\n"
              "    --ro-bind $HOME/.guix-home $HOME/.guix-home \\\n"
              "    --bind $HOME/Downloads $HOME/Downloads \\\n"
              "    --bind $HOME/" #$source-dir " $HOME/" #$source-dir " \\\n"
              "    --bind $HOME/" #$source-dir " $HOME/.torbrowser \\\n"
              "    --bind $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY $XDG_RUNTIME_DIR/$WAYLAND_DISPLAY \\\n"
              "    " #$extra-binds " \\\n"
              "    --setenv WAYLAND_DISPLAY \"$WAYLAND_DISPLAY\" --setenv XDG_RUNTIME_DIR \"$XDG_RUNTIME_DIR\" \\\n"
              "    --setenv LIBGL_ALWAYS_SOFTWARE 1 \\\n"
              "    -- $P/" #$bin " \"$@\""))))

(define sandbox-home-service
  (simple-service
   'sandbox-apps-desktop-service home-files-service-type
   `((".local/bin/librewolf-sandbox"
      ,(make-sandbox-runner "librewolf-sandbox" "librewolf" ".librewolf-sandbox" ".librewolf" ""))
     (".local/bin/telegram-sandbox"
      ,(make-sandbox-runner "telegram-sandbox" "Telegram" ".telegram-sandbox" ".local/share/TelegramDesktop"
                            "--bind-try $XDG_RUNTIME_DIR/bus $XDG_RUNTIME_DIR/bus --setenv QT_QPA_PLATFORM wayland"))
     (".local/bin/tor-sandbox"
      ,(make-tor-sandbox-runner "tor-sandbox" "torbrowser" ".tor-sandbox" "")))))
