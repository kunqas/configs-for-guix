(define-module (home nyxt)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:use-module (ice-9 format)
  #:use-module (ice-9 pretty-print)
  #:use-module (home colors)
  #:export (nyxt-home-service))

(define (ensure-hash val)
  (if (and (string? val) (> (string-length val) 0))
      (if (char=? (string-ref val 0) #\#)
          val
          (string-append "#" val))
      (c 'black)))

(define (col key)
  (ensure-hash (c key)))

(define (nyxt-forms)
  (let ((bg (col 'bg))
        (fg (col 'fg))
        (lighter-bg (col 'bright-black))
        (sel-bg (col 'selection-bg))
        (sel-fg (col 'selection-fg)))
    `((define-configuration browser
        ((theme (make-instance 'theme:theme
                               :background-color ,bg
                               :on-background-color ,fg
                               :primary-color ,lighter-bg
                               :on-primary-color ,fg
                               :secondary-color ,sel-bg
                               :on-secondary-color ,sel-fg
                               :font-family "Iosevka"))))

      (define-configuration status-buffer
        ((height 38)))

      (define-configuration web-buffer
        ((default-modes
          (append
           '(nyxt/mode/blocker:blocker-mode)
           %slot-value%))))

      (define-configuration input-buffer
        ((default-modes (pushnew 'nyxt/mode/vi:vi-normal-mode %slot-value%))))

      (define-configuration prompt-buffer
        ((default-modes (pushnew 'nyxt/mode/vi:vi-insert-mode %slot-value%)))))))

(define nyxt-config
  (call-with-output-string
    (lambda (port)
      (for-each (lambda (form)
                  (pretty-print form port)
                  (newline port))
                (nyxt-forms)))))

(define nyxt-home-service
  (simple-service
   'nyxt-config-service
   home-files-service-type
   `((".config/nyxt/config.lisp"
      ,(plain-file "nyxt-config.lisp" nyxt-config)))))
