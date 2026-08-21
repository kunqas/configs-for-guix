(define-module (fish) 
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
                ((default) "--substitute-urls='https://mirror.yandex.ru/guix/ https://bordeaux.guix.gnu.org' --no-grafts")
                ((nonguix) "--substitute-urls='https://mirror.yandex.ru/guix/ https://bordeaux.guix.gnu.org https://substitutes.nonguix.org' --no-grafts")
                ((local)   "--no-substitutes"))))
    (format #f "~a ~a" base subs)))

(define fish-aliases
  `(("ghr"  . ,(make-guix-cmd 'home 'default))
    ("ghrn" . ,(make-guix-cmd 'home 'nonguix))
    ("ghrd" . ,(make-guix-cmd 'home 'local))
    ("gsr"  . ,(make-guix-cmd 'system 'default))
    ("gsrn" . ,(make-guix-cmd 'system 'nonguix))
    ("gsrd" . ,(make-guix-cmd 'system 'local))))

(define (fish-expr->string expr)
  (cond
   ((string? expr) expr)
   ((symbol? expr) (symbol->string expr))
   ((list? expr)
    (case (car expr)
      ((func)
       (format #f "function ~a\n  ~a\nend"
               (cadr expr)
               (string-join (map fish-expr->string (cddr expr)) "\n  ")))
      ((if-stmt)
       (format #f "if ~a\n  ~a\nend"
               (cadr expr)
               (string-join (map fish-expr->string (cddr expr)) "\n  ")))
      ((call)
       (string-join (map fish-expr->string (cdr expr)) " "))
      (else
       (format #f "(~a)" (string-join (map fish-expr->string expr) " ")))))
   (else (format #f "~a" expr))))

(define fish-config-ast
  '((call status is-interactive ";" and set -g fish_greeting "")
    (func fish_prompt
          (call echo -n (prompt_pwd) "\"> \""))
    (if-stmt "status is-login"
             (if-stmt "test (tty) = \"/dev/tty1\""
                      (call exec "~/.local/bin/start-river.sh")))))

(define (generate-fish-extra)
  (string-join (map fish-expr->string fish-config-ast) "\n\n"))

(define fish-home-service
  (service home-fish-service-type
           (home-fish-configuration
            (aliases fish-aliases)
            (config
             (list
              (plain-file "fish-extra.fish"
                          (generate-fish-extra)))))))
