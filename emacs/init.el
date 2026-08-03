;; IMPORTANT: Because this is a nix standalone
(setq custom-file "~/.config/zmacs/custom.el")
(load custom-file 'noerror)

(setq inhibit-startup-screen t)
(setq scroll-conservatively 101)

(scroll-bar-mode 0)
(blink-cursor-mode 0) ;; Still cursor

(setq use-short-answers t ring-bell-function 'ignore)

;; Dialogs
(setq use-dialog-box nil  ;; No popup UI dialogs
      pop-up-windows nil) ;; No popup windows

;; Disable all backup/lock files
(setq create-lockfiles nil ;; .# files
      make-backup-files nil ;; ~ files
      auto-save-default nil) ;; #...# files
;; Relocate instead of disabling
;; (setq backup-directory-alist '(("." . "~/.config/zmacs/backups/"))
;;       auto-save-file-name-transforms `((".*" "~/.emacs.d/auto-saves/" t)))

;; Server
;; (require 'server)
;; (unless (server-running-p) (server-start))

;; Clipboard
(setq kill-ring-max 25 kill-do-not-save-duplicates t)
;; Cua rect

(setq imenu-auto-rescan t)
(add-hook 'grep-mode-hook (lambda () (setq truncate-lines t)))

;; 0: stay, 1: move new first line, move new last line
(setq duplicate-line-final-position 1
      duplicate-region-final-position 1)

;; --- Theme / Styling --- ;;
(load-theme 'kaolin-bubblegum)

;; Wrapping
(visual-line-mode 0)
(setq truncate-lines nil)

;; Spaces > Tabs
(setq-default tab-width 2 indent-tabs-mode nil) ;; Stop using tabs to indent

;; Parenthesis
;; (electric-pair-mode 1)

;; Highlight
(add-hook 'prog-mode-hook 'hl-todo-mode)
(add-hook 'prog-mode-hook 'rainbow-delimiters-mode)

;; File search/explorer
(recentf-mode) ;; Save recently opened files
(setq recentf-max-saved-items 10)

;; Profile/File/Buffer/Bookmark Management
(save-place-mode 1) ;; Remember cursor position in files
(setq uniquify-buffer-name-style 'forward) ;; Prefixes buffername with directory name
(global-auto-revert-mode 1) ;; Automatically update buffers when changed on disk.

(setq project-switch-commands 'project-find-file ;; file-file after project selection.
      ;; Stores the project list in a writable dir instead of the immutable Nix store.
      project-list-file "~/.config/zmacs/projects")

(setq bookmark-default-file "~/.config/zmacs/bookmarks")

;; stop from creating a new buffer every time you open a dir
(setq dired-kill-when-opening-new-dired-buffer t)
(add-hook 'dired-mode-hook 'hl-line-mode)
(add-hook 'dired-mode-hook 'dired-hide-details-mode)

(setq ibuffer-expert t)

;; Search/Query/Grep
(setq isearch-lazy-count t) ;; Show match numbers

(add-hook 'help-mode-hook 'visual-line-mode)

;; Git
(use-package magit :bind ("C-x g" . magit-status))

;; Programming
(use-package nix-ts-mode :mode "\\.nix\\'")
(use-package yaml-ts-mode :mode "\\.ya?ml\\'")
(use-package html-mode :mode
  ("\\.html\\'" . html-mode)
  ("\\.svg\\'" . html-mode))
(use-package js-ts-mode :mode
  ("\\.js\\'" . js-ts-mode)
  ("\\.ts\\'" . js-ts-mode)
  ("\\.astro\\'" . js-ts-mode)
  :custom (js-indent-level 2))
(setq css-indent-offset 2)

(add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode))
(add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode))

(setq user-full-name "Dale Walter García Hicban"
      user-mail-address "thericecold@proton.me")

;; Eww
(setq eww-bookmarks-directory "~/.config/zmacs"
      eww-search-prefix "https://duckduckgo.com/html?q=")

;; Modules
(add-to-list 'load-path (locate-user-emacs-file "core"))
(add-to-list 'load-path (locate-user-emacs-file "ui"))

;; CORE
(require 'z-faces)
(require 'z-bindings)
(require 'z-minibuffer)
;; (require 'z-org)

;; UI
;; (require 'z-layout)
;; (require 'z-modeline)
;; (require 'z-box)
