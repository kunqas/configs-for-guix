(define-module (home helix)
  #:use-module (gnu home services)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (home colors)
  #:use-module (ice-9 format)
  #:export (helix-home-service))

(define (hex key)
  (let ((val (c key)))
    (if (and (string? val) (> (string-length val) 0))
        (if (char=? (string-ref val 0) #\#)
            val
            (string-append "#" val))
        "#000000")))

(define helix-config
  "theme = \"dark-theme\"

[editor]
line-number = \"relative\"
cursorline = true
color-modes = true
true-color = true
bufferline = \"multiple\"
rulers = []

[editor.lsp]
display-messages = true

[editor.cursor-shape]
insert = \"block\"
normal = \"block\"

[editor.indent-guides]
render = true
character = \"▏\"

[editor.statusline]
left = [\"mode\", \"spinner\", \"file-name\"]
center = [\"diagnostics\"]
right = [\"position\", \"file-encoding\", \"file-type\"]
separator = \"│\"

[keys.normal]
esc = [\"collapse_selection\", \"keep_primary_selection\"]
L = \"goto_next_buffer\"
H = \"goto_previous_buffer\"

[keys.normal.space]
w = \":w\"
q = \":q\"")

(define helix-languages
  "[[language]]
name = \"nix\"
auto-format = true

[[language]]
name = \"rust\"
auto-format = true

[[language]]
name = \"python\"
auto-format = true

[[language]]
name = \"scheme\"
auto-format = true
file-types = [\"scm\", \"ss\", \"sld\"]")

(define (generate-helix-theme)
  (format #f "
\"ui.background\" = {}
\"ui.text\" = { fg = \"~a\" }
\"ui.linenr\" = { fg = \"~a\" }
\"ui.linenr.selected\" = { fg = \"~a\", modifiers = [\"bold\"] }
\"ui.statusline\" = { fg = \"~a\", bg = \"~a\" }
\"ui.statusline.inactive\" = { fg = \"~a\", bg = \"~a\" }
\"ui.virtual.indent-guide\" = { fg = \"~a\" }
\"ui.cursor.match\" = { fg = \"~a\", modifiers = [\"bold\", \"underlined\"] }
\"ui.bufferline.active\" = { fg = \"~a\", bg = \"~a\", modifiers = [\"bold\"] }
\"ui.help\" = { bg = \"~a\", fg = \"~a\" }
\"ui.menu\" = { bg = \"~a\", fg = \"~a\" }
\"ui.menu.selected\" = { bg = \"~a\", fg = \"~a\" }
\"ui.selection\" = { bg = \"~a\" }

variable = \"~a\"
constant = \"~a\"
keyword = \"~a\"
string = \"~a\"
function = \"~a\"
type = \"~a\"
comment = \"~a\"
operator = \"~a\"
punctuation = \"~a\"
\"punctuation.bracket\" = \"~a\"
\"ui.cursor\" = { fg = \"~a\", bg = \"~a\" }
"
          (hex 'fg)
          (hex 'overlay0)
          (hex 'bright-white)
          (hex 'fg) (hex 'surface0)
          (hex 'overlay0) (hex 'bg-dark)
          (hex 'surface1)
          (hex 'yellow)
          (hex 'bg) (hex 'cyan)
          (hex 'surface0) (hex 'fg)
          (hex 'surface0) (hex 'fg)
          (hex 'surface2) (hex 'fg)
          (hex 'surface1)
          (hex 'fg)
          (hex 'orange)
          (hex 'magenta)
          (hex 'green)
          (hex 'blue)
          (hex 'cyan)
          (hex 'overlay0)
          (hex 'overlay1)
          (hex 'overlay1)
          (hex 'magenta)
          (hex 'bg) (hex 'fg)))

(define helix-home-service
  (simple-service 'helix-files
                  home-files-service-type
                  `((".config/helix/config.toml"
                     ,(plain-file "config.toml" helix-config))
                    (".config/helix/languages.toml"
                     ,(plain-file "languages.toml" helix-languages))
                    (".config/helix/themes/dark-theme.toml"
                     ,(plain-file "dark-theme.toml" (generate-helix-theme))))))
