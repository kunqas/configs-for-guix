(define-module (home fish)
  #:use-module (gnu home services)
  #:use-module (gnu home services shells)
  #:use-module (guix gexp)
  #:use-module (ice-9 format)
  #:export (fish-home-service))

(define (make-guix-cmd target mode)
  (let ((base (if (eq? target 'home)
                  "guix home reconfigure -L ~/.config/guix/modules ~/.config/guix/home-configuration.scm"
                  "doas guix system reconfigure ~/.config/guix/system-configuration.scm"))
        (subs (case mode
                ((default) "--substitute-urls='https://mirror.yandex.ru/guix/ https://bordeaux.guix.gnu.org https://ci.guix.gnu.org' --no-grafts")
                ((nonguix) "--substitute-urls='https://mirror.yandex.ru/guix/ https://bordeaux.guix.gnu.org https://ci.guix.gnu.org https://substitutes.nonguix.org' --no-grafts")
                ((local)   "--no-substitutes"))))
    (format #f "~a ~a" base subs)))

(define fish-aliases
  `(("ls"    . "eza --long --icons --git")
    ("sleep" . "echo mem | doas tee /sys/power/state > /dev/null")
    ("ghr"   . ,(make-guix-cmd 'home 'default))
    ("ghrn"  . ,(make-guix-cmd 'home 'nonguix))
    ("ghrd"  . ,(make-guix-cmd 'home 'local))
    ("gsr"   . ,(make-guix-cmd 'system 'default))
    ("gsrn"  . ,(make-guix-cmd 'system 'nonguix))
    ("gsrd"  . ,(make-guix-cmd 'system 'local))))

(define fish-extra-config
"status is-interactive; and set -g fish_greeting \"\"

set -gx GPG_TTY (tty)
set -gx PATH $HOME/.config/guix/current/bin $PATH
set -gx INFOPATH $HOME/.config/guix/current/share/info $INFOPATH
set -gx XKB_DEFAULT_LAYOUT us,ru
set -gx XKB_DEFAULT_OPTIONS grp:win_space_toggle

function fish_prompt
    echo -ns (set_color white) \"┌─[\" \\
             (set_color yellow) (whoami) \\
             (set_color white) \"@\" \\
             (set_color green) (prompt_hostname) \\
             (set_color white) \"]─(\" \\
             (set_color blue) (prompt_pwd) \\
             (set_color white) \")\" \\
             \\n \"└─> \" \\
             (set_color normal)
end

if status is-login
    if test (tty) = \"/dev/tty1\"
        exec ~/.local/bin/start-river.sh
    end
end")

(define fish-home-service
  (service home-fish-service-type
           (home-fish-configuration
            (aliases fish-aliases)
            (config (list (plain-file "fish-extra.fish" fish-extra-config))))))
