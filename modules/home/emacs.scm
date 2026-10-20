(define-module (home emacs)
  #:use-module (gnu home services)
  #:use-module (gnu services)
  #:use-module (guix gexp)
  #:use-module (home colors)
  #:use-module (ice-9 format)
  #:export (emacs-home-services))

(define (hex key)
  (let ((val (c key)))
    (if (and (string? val) (> (string-length val) 0))
        (if (char=? (string-ref val 0) #\#)
            val
            (string-append "#" val))
        "#000000")))

(define emacs-base-config
  '((setq default-frame-alist
          '((undecorated . t)
            (menu-bar-lines . 0)
            (tool-bar-lines . 0)
            (vertical-scroll-bars . nil)
            (horizontal-scroll-bars . nil)
            (internal-border-width . 0)))

    (setq initial-frame-alist default-frame-alist)
    (setq display-line-numbers-type 'relative)
    (global-display-line-numbers-mode 1)
    (setq pgtk-use-system-tooltips nil)

    (blink-cursor-mode 0)

    (setq select-enable-clipboard t)
    (setq select-enable-primary t)

    (electric-pair-mode 1)
    (setq electric-pair-delete-adjacent-pairs t)

    (setq make-backup-files nil)
    (setq auto-save-default nil)
    (setq create-lockfiles nil)))

(define emacs-functions-config
  '((defun my-wrap-with (open close)
      (if (use-region-p)
          (let ((beg (region-beginning))
                (end (region-end)))
            (save-excursion
              (goto-char end)
              (insert close)
              (goto-char beg)
              (insert open)))
        (progn
          (insert (concat open close))
          (backward-char 1))))

    (defun my-wrap-parens ()
      (interactive)
      (my-wrap-with "(" ")"))

    (defun my-wrap-brackets ()
      (interactive)
      (my-wrap-with "[" "]"))

    (defun my-wrap-braces ()
      (interactive)
      (my-wrap-with "{" "}"))

    (defun my-wrap-quotes ()
      (interactive)
      (my-wrap-with "\"" "\""))

    (defun my-copy-clipboard ()
      (interactive)
      (if (use-region-p)
          (progn
            (kill-ring-save (region-beginning) (region-end))
            (message "Copied to clipboard"))
        (message "No selection to copy")))

    (defun my-paste-clipboard ()
      (interactive)
      (clipboard-yank))

    (global-set-key (kbd "C-S-c") 'my-copy-clipboard)
    (global-set-key (kbd "C-S-v") 'my-paste-clipboard)
    (global-set-key (kbd "C-x g") 'magit-status)

    (setq-default mode-line-format
                  '(" "
                    (:eval (when (bound-and-true-p meow-mode)
                             (meow-indicator)))
                    " "
                    "%b"
                    " "
                    "%l:%c"))))

(define (emacs-colors-config)
  `((defun apply-colors ()
      (set-face-attribute 'default nil :foreground ,(hex 'fg) :background ,(hex 'bg) :font "Iosevka Slab-13")
      (set-face-attribute 'cursor nil :background ,(hex 'fg))
      (set-face-attribute 'region nil :foreground ,(hex 'selection-fg) :background ,(hex 'selection-bg))

      (set-face-attribute 'mode-line nil :foreground ,(hex 'bg) :background ,(hex 'bg) :box nil)
      (set-face-attribute 'mode-line-inactive nil :foreground ,(hex 'bg) :background ,(hex 'bg) :box nil)

      (set-face-attribute 'vertical-border nil :foreground ,(hex 'bg) :background ,(hex 'bg))
      (set-face-attribute 'internal-border nil :background ,(hex 'bg))
      (set-face-attribute 'fringe nil :background ,(hex 'bg))

      (set-face-attribute 'line-number nil :foreground ,(hex 'bright-black) :background ,(hex 'bg))
      (set-face-attribute 'line-number-current-line nil :foreground ,(hex 'fg) :background ,(hex 'bg))

      (set-face-attribute 'font-lock-comment-face nil :foreground ,(hex 'bright-black) :slant 'italic)
      (set-face-attribute 'font-lock-keyword-face nil :foreground ,(hex 'red) :weight 'bold)
      (set-face-attribute 'font-lock-string-face nil :foreground ,(hex 'green))
      (set-face-attribute 'font-lock-variable-name-face nil :foreground ,(hex 'yellow))
      (set-face-attribute 'font-lock-function-name-face nil :foreground ,(hex 'blue))
      (set-face-attribute 'font-lock-type-face nil :foreground ,(hex 'cyan))
      (set-face-attribute 'font-lock-constant-face nil :foreground ,(hex 'magenta)))

    (add-hook 'emacs-startup-hook 'apply-colors)
    (add-hook 'window-setup-hook 'apply-colors)))

(define emacs-packages-config
  '((recentf-mode 1)

    (setq display-buffer-alist
          '((*compilation*
             (display-buffer-reuse-window display-buffer-at-bottom)
             (window-height . 10)
             (preserve-size . (nil . t)))))

    (require 'dashboard)
    (setq dashboard-startup-banner 'official)
    (setq dashboard-banner-logo-title "GNU Emacs")
    (setq dashboard-center-content t)
    (setq dashboard-content-center-max-width 60)
    (setq dashboard-show-shortcuts nil)
    (setq dashboard-set-footer nil)
    (setq dashboard-items '((recents . 8)))
    (dashboard-setup-startup-hook)

    (add-hook 'dashboard-mode-hook (lambda () (display-line-numbers-mode -1)))
    (add-hook 'eshell-mode-hook (lambda () (display-line-numbers-mode -1)))

    (defun eshell/clear ()
      (interactive)
      (let ((inhibit-read-only t))
        (erase-buffer)
        (eshell-send-input)))

    (defun run-fish-in-eshell ()
      (interactive)
      (eshell)
      (insert "fish")
      (eshell-send-input))

    (defun open-terminal-side ()
      (interactive)
      (split-window-right)
      (other-window 1)
      (if (fboundp 'vterm)
          (vterm)
        (run-fish-in-eshell)))

    (defun swap-windows ()
      (interactive)
      (let ((this-buffer (window-buffer))
            (other-window (next-window)))
        (set-window-buffer (selected-window) (window-buffer other-window))
        (set-window-buffer other-window this-buffer)
        (select-window other-window)))

    (global-set-key (kbd "C-h") 'windmove-left)
    (global-set-key (kbd "C-c r") 'swap-windows)
    (global-set-key (kbd "C-j") 'windmove-down)
    (global-set-key (kbd "C-k") 'windmove-up)
    (global-set-key (kbd "C-l") 'windmove-right)

    (require 'meow)
    (setq meow-cursor-type-insert 'box)
    (setq meow-cursor-type-normal 'box)

    (defun my-meow-delete ()
      (interactive)
      (if (use-region-p)
          (delete-region (region-beginning) (region-end))
        (meow-delete)))

    (defun meow-setup ()
      (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)
      (meow-motion-overwrite-define-key
       '("j" . meow-next)
       '("k" . meow-prev)
       '("<escape>" . ignore))
      (meow-leader-define-key
       '("f" . find-file)
       '("b" . switch-to-buffer)
       '("w" . save-buffer)
       '("q" . kill-current-buffer)
       '("t" . open-terminal-side)
       '("g" . magit-status)
       '("c" . eglot-code-actions)
       '("0" . delete-window)
       '("1" . delete-other-windows)
       '("m" . swap-windows)
       '("y" . my-copy-clipboard))
      (meow-normal-define-key
       '("0" . meow-expand-0)
       '("9" . meow-expand-9)
       '("8" . meow-expand-8)
       '("7" . meow-expand-7)
       '("6" . meow-expand-6)
       '("5" . meow-expand-5)
       '("4" . meow-expand-4)
       '("3" . meow-expand-3)
       '("2" . meow-expand-2)
       '("1" . meow-expand-1)
       '("-" . negative-argument)
       '(";" . meow-reverse)
       '("," . meow-inner-of-thing)
       '("." . meow-bounds-of-thing)
       '("[" . meow-beginning-of-thing)
       '("]" . meow-end-of-thing)
       '("%" . mark-whole-buffer)
       '("(" . my-wrap-parens)
       '(")" . my-wrap-parens)
       '("a" . meow-append)
       '("A" . meow-open-below)
       '("b" . meow-back-word)
       '("B" . meow-back-symbol)
       '("c" . meow-change)
       '("d" . my-meow-delete)
       '("D" . meow-backward-delete)
       '("e" . meow-next-word)
       '("E" . meow-next-symbol)
       '("f" . meow-find)
       '("g" . meow-cancel)
       '("G" . meow-grab)
       '("h" . meow-left)
       '("i" . meow-insert)
       '("I" . meow-open-above)
       '("j" . meow-down)
       '("k" . meow-up)
       '("l" . meow-right)
       '("m" . meow-join)
       '("n" . meow-search)
       '("o" . meow-block)
       '("O" . meow-to-block)
       '("p" . meow-yank)
       '("q" . meow-quit)
       '("r" . meow-replace)
       '("s" . meow-kill)
       '("t" . meow-till)
       '("u" . meow-undo)
       '("U" . meow-undo-in-selection)
       '("v" . set-mark-command)
       '("w" . meow-mark-word)
       '("W" . meow-mark-symbol)
       '("x" . meow-line)
       '("X" . meow-goto-line)
       '("y" . meow-save)
       '("z" . meow-pop-selection)
       '("'" . repeat)
       '("<escape>" . ignore)))
    (meow-setup)
    (meow-global-mode 1)

    (add-hook 'scheme-mode-hook 'rainbow-delimiters-mode)

    (global-font-lock-mode 1)
    (setq font-lock-maximum-decoration t)

    (require 'rust-mode)
    (add-to-list 'auto-mode-alist '("\\.rs\\'" . rust-mode))
    (add-hook 'rust-mode-hook 'eglot-ensure)

    (require 'd-mode)
    (add-to-list 'auto-mode-alist '("\\.d\\'" . d-mode))
    (add-hook 'd-mode-hook 'eglot-ensure)

    (require 'go-mode)
    (add-to-list 'auto-mode-alist '("\\.go\\'" . go-mode))
    (add-hook 'go-mode-hook 'eglot-ensure)

    (with-eval-after-load 'geiser-guile
      (setq geiser-active-implementations '(guile)))

    (require 'org)

    (when (fboundp 'vertico-mode)
      (vertico-mode 1))

    (when (fboundp 'global-corfu-mode)
      (global-corfu-mode 1))))

(define (generate-emacs-init)
  (string-append
   ";; -*- lexical-binding: t; -*-\n\n"
   (string-join
    (map (lambda (sexp) (format #f "~s" sexp))
         (append emacs-base-config
                 emacs-functions-config
                 (emacs-colors-config)
                 emacs-packages-config))
    "\n\n")))

(define emacs-files-service
  (simple-service 'vanilla-emacs-files
                  home-files-service-type
                  `((".config/emacs/init.el" ,(plain-file "init.el" (generate-emacs-init))))))

(define emacs-home-services
  (list emacs-files-service))
