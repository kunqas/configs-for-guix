(define-module (home emacs)
  #:use-module (gnu home services)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (home colors)
  #:export (emacs-home-services))

(define (hex key)
  (let ((val (c key)))
    (if (and (string? val) (> (string-length val) 0))
        (if (char=? (string-ref val 0) #\#)
            val
            (string-append "#" val))
        "#000000")))

(define (generate-colors-el)
  (string-append
   ";;; colors.el --- generated for emacs  -*- lexical-binding: t; -*-\n\n"
   "(defconst my/palette\n  '("
   (string-join
    (map (lambda (key) (format #f "(~a . ~s)" key (hex key)))
         '(fg bg selection-fg selection-bg bright-black red green yellow blue cyan magenta))
    "\n    ")
   "))\n\n(provide 'colors)\n"))

(define emacs-files-service
  (simple-service
   'emacs-files
   home-files-service-type
   `((".config/emacs/init.el"
      ,(local-file "emacs-config/init.el" "init.el"))
     (".config/emacs/early-init.el"
      ,(local-file "emacs-config/early-init.el" "early-init.el"))
     (".config/emacs/colors.el"
      ,(plain-file "colors.el" (generate-colors-el))))))

(define emacs-home-services
  (list emacs-files-service))
