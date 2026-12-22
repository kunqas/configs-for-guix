(cond
 ((string=? (gethostname) "guix-system")
  (let ((m (resolve-interface '(system desktop))))
    (module-ref m 'desktop-os)))
 ((string=? (gethostname) "thinkpad-x230")
  (let ((m (resolve-interface '(system x230))))
    (module-ref m 'x230-os)))
 ((string=? (gethostname) "rock4d")
  (let ((m (resolve-interface '(system rock4d))))
    (module-ref m 'rock4d-os)))
 (else
  (error (format #f "Unknown hostname: ~a" (gethostname)))))
