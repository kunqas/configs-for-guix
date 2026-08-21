(define-module (helix)
  #:use-module (gnu home services)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (colors)
  #:use-module (ice-9 format)
  #:export (helix-home-service))

(define (hex key)
  (let ((val (c key)))
    (if (and (string? val) (> (string-length val) 0))
        (if (char=? (string-ref val 0) #\#)
            val
            (string-append "#" val))
        "#000000")))

(define helix-config-ast
  `((theme . "dark-theme")
    (editor
     (line-number . "relative")
     (cursorline . #t)
     (color-modes . #t)
     (true-color . #t)
     (bufferline . "multiple")
     (rulers . ())
     (lsp
      (display-messages . #t))
     (cursor-shape
      (insert . "block")
      (normal . "block"))
     (indent-guides
      (render . #t)
      (character . "▏"))
     (statusline
      (left . ("mode" "spinner" "file-name"))
      (center . ("diagnostics"))
      (right . ("position" "file-encoding" "file-type"))
      (separator . "│")))
    (keys
     (normal
      (esc . ("collapse_selection" "keep_primary_selection"))
      (L . "goto_next_buffer")
      (H . "goto_previous_buffer")
      (space
       (w . ":w")
       (q . ":q"))))))

(define helix-languages-ast
  '((language
     ((name . "nix")
      (auto-format . #t)))
    (language
     ((name . "rust")
      (auto-format . #t)))
    (language
     ((name . "python")
      (auto-format . #t)))
    (language
     ((name . "scheme")
      (auto-format . #t)
      (file-types . ("scm" "ss" "sld"))))))

(define (helix-theme-ast)
  `(("ui.background" . #(table))
    ("ui.text" . ((fg . ,(hex 'fg))))
    ("ui.linenr" . ((fg . ,(hex 'overlay0))))
    ("ui.linenr.selected" . ((fg . ,(hex 'bright-white)) (modifiers . ("bold"))))
    ("ui.statusline" . ((fg . ,(hex 'fg)) (bg . ,(hex 'surface0))))
    ("ui.statusline.inactive" . ((fg . ,(hex 'overlay0)) (bg . ,(hex 'bg-dark))))
    ("ui.virtual.indent-guide" . ((fg . ,(hex 'surface1))))
    ("ui.cursor.match" . ((fg . ,(hex 'yellow)) (modifiers . ("bold" "underlined"))))
    ("ui.bufferline.active" . ((fg . ,(hex 'bg)) (bg . ,(hex 'cyan)) (modifiers . ("bold"))))
    ("ui.help" . ((bg . ,(hex 'surface0)) (fg . ,(hex 'fg))))
    ("ui.menu" . ((bg . ,(hex 'surface0)) (fg . ,(hex 'fg))))
    ("ui.menu.selected" . ((bg . ,(hex 'surface2)) (fg . ,(hex 'fg))))
    ("ui.selection" . ((bg . ,(hex 'surface1))))
    ("variable" . ,(hex 'fg))
    ("constant" . ,(hex 'orange))
    ("keyword" . ,(hex 'magenta))
    ("string" . ,(hex 'green))
    ("function" . ,(hex 'blue))
    ("type" . ,(hex 'cyan))
    ("comment" . ,(hex 'overlay0))
    ("operator" . ,(hex 'overlay1))
    ("punctuation" . ,(hex 'overlay1))
    ("punctuation.bracket" . ,(hex 'magenta))
    ("ui.cursor" . ((fg . ,(hex 'bg)) (bg . ,(hex 'fg))))))

(define (format-toml-value val)
  (cond
   ((string? val) (format #f "\"~a\"" val))
   ((boolean? val) (if val "true" "false"))
   ((number? val) (number->string val))
   ((equal? val #(table)) "{}")
   ((null? val) "[]")
   ((and (list? val) (not (null? val)) (or (string? (car val)) (symbol? (car val))))
    (format #f "[~a]" (string-join (map format-toml-value val) ", ")))
   ((and (list? val) (not (null? val)) (pair? (car val)))
    (format #f "{ ~a }"
            (string-join
             (map (lambda (kv)
                    (format #f "~a = ~a" (car kv) (format-toml-value (cdr kv))))
                  val)
             ", ")))
   (else (format #f "~a" val))))

(define (table-node? val)
  (and (list? val)
       (not (null? val))
       (pair? (car val))
       (not (symbol? (caar val)))))

(define (format-toml-ast ast path)
  (let ((simple-entries '())
        (table-entries '()))
    (for-each
     (lambda (entry)
       (let ((key (car entry))
             (val (cdr entry)))
         (if (table-node? val)
             (set! table-entries (cons entry table-entries))
             (set! simple-entries (cons entry simple-entries)))))
     ast)
    (let ((simple-str
           (string-join
            (map (lambda (entry)
                   (format #f "~a = ~a" (car entry) (format-toml-value (cdr entry))))
                 (reverse simple-entries))
            "\n"))
          (tables-str
           (string-join
            (map (lambda (entry)
                   (let* ((key (car entry))
                          (val (cdr entry))
                          (new-path (if (string-null? path)
                                        (if (symbol? key) (symbol->string key) key)
                                        (format #f "~a.~a" path key))))
                     (format #f "[~a]\n~a" new-path (format-toml-ast val new-path))))
                 (reverse table-entries))
            "\n\n")))
      (cond
       ((and (not (string-null? simple-str)) (not (string-null? tables-str)))
        (string-append simple-str "\n\n" tables-str))
       ((not (string-null? simple-str)) simple-str)
       (else tables-str)))))

(define (format-toml-array-tables ast)
  (string-join
   (map (lambda (section)
          (let ((name (car section))
                (entries (cadr section)))
            (format #f "[[~a]]\n~a"
                    name
                    (string-join
                     (map (lambda (entry)
                            (format #f "~a = ~a" (car entry) (format-toml-value (cdr entry))))
                          entries)
                     "\n"))))
        ast)
   "\n\n"))

(define (generate-helix-config)
  (format-toml-ast helix-config-ast ""))

(define (generate-helix-languages)
  (format-toml-array-tables helix-languages-ast))

(define (generate-helix-theme)
  (string-join
   (map (lambda (entry)
          (format #f "~s = ~a" (car entry) (format-toml-value (cdr entry))))
        (helix-theme-ast))
   "\n"))

(define helix-home-service
  (simple-service 'helix-files
                  home-files-service-type
                  `((".config/helix/config.toml"
                     ,(plain-file "config.toml" (generate-helix-config)))
                    (".config/helix/languages.toml"
                     ,(plain-file "languages.toml" (generate-helix-languages)))
                    (".config/helix/themes/dark-theme.toml"
                     ,(plain-file "dark-theme.toml" (generate-helix-theme))))))
