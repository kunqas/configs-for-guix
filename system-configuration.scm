(use-modules (system desktop)
             (system x230))

(cond
 ((string=? (gethostname) "guix-system")
  desktop-os)
 ((string=? (gethostname) "thinkpad-x230")
  x230-os)
 (else
  (error (format #f "Unknown hostname: ~a" (gethostname)))))
