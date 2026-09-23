(define-module (home foot)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:use-module (home colors)
  #:use-module (ice-9 format)
  #:export (foot-home-service))

(define (strip-hash val)
  (if (and (string? val) (> (string-length val) 0) (char=? (string-ref val 0) #\#))
      (substring val 1)
      val))

(define (foot-config-ast)
  `((main
     (font . "Iosevka Slab:size=13")
     (letter-spacing . 0)
     (line-height . "20px")
     (pad . "22x22")
     (initial-window-mode . "windowed")
     (resize-by-cells . "no")
     (shell . "/usr/bin/env fish"))

    (csd
     (size . 0)
     (preferred . "server"))

    (cursor
     (style . "block")
     (blink . "no"))

    (colors-dark
     (foreground . ,(strip-hash (c 'fg)))
     (background . ,(strip-hash (c 'bg)))
     (selection-foreground . ,(strip-hash (c 'selection-fg)))
     (selection-background . ,(strip-hash (c 'selection-bg)))
     (urls . ,(strip-hash (c 'urls)))

     (regular0 . ,(strip-hash (c 'black)))
     (regular1 . ,(strip-hash (c 'red)))
     (regular2 . ,(strip-hash (c 'green)))
     (regular3 . ,(strip-hash (c 'yellow)))
     (regular4 . ,(strip-hash (c 'blue)))
     (regular5 . ,(strip-hash (c 'magenta)))
     (regular6 . ,(strip-hash (c 'cyan)))
     (regular7 . ,(strip-hash (c 'fg)))

     (bright0 . ,(strip-hash (c 'bright-black)))
     (bright1 . ,(strip-hash (c 'bright-red)))
     (bright2 . ,(strip-hash (c 'bright-green)))
     (bright3 . ,(strip-hash (c 'bright-yellow)))
     (bright4 . ,(strip-hash (c 'bright-blue)))
     (bright5 . ,(strip-hash (c 'bright-magenta)))
     (bright6 . ,(strip-hash (c 'bright-cyan)))
     (bright7 . ,(strip-hash (c 'bright-white))))))

(define (format-ini-entry entry)
  (format #f "~a=~a" (car entry) (cdr entry)))

(define (format-ini-section section)
  (let ((name (car section))
        (entries (cdr section)))
    (format #f "[~a]\n~a"
            name
            (string-join (map format-ini-entry entries) "\n"))))

(define (generate-foot-ini)
  (string-join (map format-ini-section (foot-config-ast)) "\n\n"))

(define foot-home-service
  (simple-service 'foot-config-service
                  home-files-service-type
                  `((".config/foot/foot.ini"
                     ,(plain-file "foot.ini" (generate-foot-ini))))))
