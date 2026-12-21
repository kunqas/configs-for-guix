;;; -*- lexical-binding: t; -*-

(setq inhibit-startup-screen t
      ring-bell-function #'ignore
      use-short-answers t
      make-backup-files nil
      auto-save-default nil
      create-lockfiles nil
      select-enable-clipboard t
      select-enable-primary t
      pgtk-use-system-tooltips nil
      read-process-output-max (* 1024 1024)
      custom-file (expand-file-name "custom.el" user-emacs-directory))

(when (file-exists-p custom-file)
  (load custom-file nil t))

(setq-default indent-tabs-mode nil)

(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
(dolist (hook '(dashboard-mode-hook eshell-mode-hook eat-mode-hook
                org-agenda-mode-hook magit-mode-hook erc-mode-hook
                mu4e-main-mode-hook mu4e-headers-mode-hook
                mu4e-view-mode-hook mu4e-compose-mode-hook))
  (add-hook hook (lambda () (display-line-numbers-mode -1))))

(blink-cursor-mode 0)
(electric-pair-mode 1)
(setq electric-pair-delete-adjacent-pairs t)
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(global-auto-revert-mode 1)

(setq dired-kill-when-opening-new-dired-buffer t
      dired-dwim-target t
      dired-listing-switches "-alh")

(setq display-buffer-alist
      '(("\\*compilation\\*"
         (display-buffer-reuse-window display-buffer-at-bottom)
         (window-height . 10)
         (preserve-size . (nil . t)))))

(load (expand-file-name "colors.el" user-emacs-directory) nil t)

(defun my/c (name)
  (or (alist-get name my/palette) "#000000"))

(let ((fg (my/c 'fg))
      (bg (my/c 'bg))
      (dim (my/c 'bright-black)))
  (custom-set-faces
    `(default ((t (:family "Iosevka Slab" :height 130 :foreground ,fg :background ,bg))))
    `(cursor ((t (:background ,fg))))
    `(region ((t (:foreground ,(my/c 'selection-fg) :background ,(my/c 'selection-bg)))))
    `(mode-line ((t (:foreground ,fg :background ,bg :box nil))))
    `(mode-line-inactive ((t (:foreground ,dim :background ,bg :box nil))))
    `(vertical-border ((t (:foreground ,bg :background ,bg))))
    `(internal-border ((t (:background ,bg))))
    `(fringe ((t (:background ,bg))))
    `(line-number ((t (:foreground ,dim :background ,bg))))
    `(line-number-current-line ((t (:foreground ,fg :background ,bg))))
    `(minibuffer-prompt ((t (:foreground ,(my/c 'blue)))))
    `(show-paren-match ((t (:background ,(my/c 'selection-bg)))))
    `(link ((t (:foreground ,(my/c 'blue) :underline t))))
    `(font-lock-comment-face ((t (:foreground ,dim :slant italic))))
    `(font-lock-keyword-face ((t (:foreground ,(my/c 'red) :weight bold))))
    `(font-lock-string-face ((t (:foreground ,(my/c 'green)))))
    `(font-lock-variable-name-face ((t (:foreground ,(my/c 'yellow)))))
    `(font-lock-function-name-face ((t (:foreground ,(my/c 'blue)))))
    `(font-lock-type-face ((t (:foreground ,(my/c 'cyan)))))
    `(font-lock-constant-face ((t (:foreground ,(my/c 'magenta)))))
    `(org-level-1 ((t (:foreground ,(my/c 'blue) :weight bold))))
    `(org-level-2 ((t (:foreground ,(my/c 'magenta) :weight bold))))
    `(org-level-3 ((t (:foreground ,(my/c 'cyan) :weight bold))))
    `(org-level-4 ((t (:foreground ,(my/c 'green) :weight bold))))
    `(org-todo ((t (:foreground ,(my/c 'red) :weight bold))))
    `(org-done ((t (:foreground ,(my/c 'green) :weight bold))))
    `(diff-hl-insert ((t (:foreground ,(my/c 'green) :background ,(my/c 'green)))))
    `(diff-hl-delete ((t (:foreground ,(my/c 'red) :background ,(my/c 'red)))))
    `(diff-hl-change ((t (:foreground ,(my/c 'yellow) :background ,(my/c 'yellow)))))
    `(diff-added ((t (:foreground ,(my/c 'green)))))
    `(diff-removed ((t (:foreground ,(my/c 'red)))))))

(setq-default mode-line-format
              '(" "
                (:eval (when (bound-and-true-p meow-mode)
                         (meow-indicator)))
                " %b %l:%c"))

(defun my-wrap-with (open close)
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

(defun my-wrap-parens () (interactive) (my-wrap-with "(" ")"))
(defun my-wrap-brackets () (interactive) (my-wrap-with "[" "]"))
(defun my-wrap-braces () (interactive) (my-wrap-with "{" "}"))
(defun my-wrap-quotes () (interactive) (my-wrap-with "\"" "\""))

(defun my-copy-clipboard ()
  (interactive)
  (if (use-region-p)
      (progn (kill-ring-save (region-beginning) (region-end))
             (message "Copied to clipboard"))
    (message "No selection to copy")))

(defun my-paste-clipboard ()
  (interactive)
  (clipboard-yank))

(global-set-key (kbd "C-S-c") 'my-copy-clipboard)
(global-set-key (kbd "C-S-v") 'my-paste-clipboard)
(global-set-key (kbd "C-x g") 'magit-status)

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
  (if (fboundp 'eat)
      (eat)
    (run-fish-in-eshell)))

(require 'dashboard)
(setq dashboard-startup-banner 'official
      dashboard-banner-logo-title "GNU Emacs"
      dashboard-center-content t
      dashboard-content-center-max-width 60
      dashboard-show-shortcuts nil
      dashboard-set-footer nil
      dashboard-items '((recents . 8)))
(dashboard-setup-startup-hook)

(add-hook 'dashboard-mode-hook (lambda () (display-line-numbers-mode -1)))
(add-hook 'eshell-mode-hook (lambda () (display-line-numbers-mode -1)))

(use-package diff-hl
  :if (locate-library "diff-hl")
  :init
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)
  :hook ((magit-pre-refresh . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh)))

(add-to-list 'load-path "~/.guix-home/profile/share/emacs/site-lisp/mu4e")
(autoload 'mu4e "mu4e" nil t)
(autoload 'mu4e-compose-new "mu4e" nil t)
(with-eval-after-load 'mu4e
  (setq mu4e-maildir "~/Mail"
        mu4e-get-mail-command "mbsync -a"
        mu4e-update-interval 300
        mu4e-change-filenames-when-moving t
        mu4e-sent-folder "/disroot/Sent"
        mu4e-drafts-folder "/disroot/Drafts"
        mu4e-trash-folder "/disroot/Trash"
        mu4e-refile-folder "/disroot/Archive"
        user-mail-address "kunqa@disroot.org"
        user-full-name "kunqa"
        sendmail-program "msmtp"
        send-mail-function 'sendmail-send-it
        message-sendmail-f-is-evil t
        message-sendmail-extra-arguments '("--read-envelope-from")
        message-send-mail-function 'message-send-mail-with-sendmail))

(require 'meow)
(setq meow-cursor-type-insert 'box
      meow-cursor-type-normal 'box)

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
   '("e" . mu4e)
   '("c" . eglot-code-actions)
   '("0" . delete-window)
   '("1" . delete-other-windows)
   '("m" . swap-windows)
   '("y" . my-copy-clipboard)
   '("o a" . org-agenda)
   '("o c" . org-capture))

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

(add-to-list 'meow-mode-state-list '(dashboard-mode . motion))
(add-to-list 'meow-mode-state-list '(mu4e-main-mode . motion))
(add-to-list 'meow-mode-state-list '(mu4e-headers-mode . motion))
(add-to-list 'meow-mode-state-list '(mu4e-view-mode . motion))
(with-eval-after-load 'dashboard
  (define-key dashboard-mode-map (kbd "r") #'dashboard-jump-to-recents)
  (define-key dashboard-mode-map (kbd "RET") #'widget-button-press))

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

(require 'janet-mode)
(add-to-list 'auto-mode-alist '("\\.janet\\'" . janet-mode))
(add-hook 'janet-mode-hook 'eglot-ensure)

(require 'haskell-mode)
(add-to-list 'auto-mode-alist '("\\.hs\\'" . haskell-mode))

(with-eval-after-load 'geiser-guile
  (setq geiser-active-implementations '(guile)))

(require 'org)

(when (fboundp 'vertico-mode)
  (vertico-mode 1))

(when (fboundp 'global-corfu-mode)
  (global-corfu-mode 1))
