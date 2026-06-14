;;; init.el ---
;; -*- lexical-binding: t; -*-
;;; init.el --- Personal Emacs Configuration

;; IMPORTANT: Because this is a nix standalone
(setq custom-file "~/.config/zmacs/custom.el")
(load custom-file 'noerror)

(menu-bar-mode 0)
(tool-bar-mode 0)
(scroll-bar-mode 0)
(tooltip-mode 0)

(blink-cursor-mode 0)
(setq use-short-answers t
      ring-bell-function 'ignore
      scroll-conservatively 101
      backup-directory-alist '(("." . "~/.config/zmacs/backups/")))

;; (setq-default mode-line-format nil) ;; Disable modeline

;; Clipboard
(setq kill-do-not-save-duplicates t)
;; Cua rect

(setq imenu-auto-rescan t)
(add-hook 'grep-mode-hook (lambda () (setq truncate-lines t)))

;; 0: stay, 1: move new first line, move new last line
(setq duplicate-line-final-position 1 duplicate-region-final-position 1)

;; --- Theme / Styling --- ;;
(load-theme 'kaolin-bubblegum)
;; (load-theme 'kaolin-aurora)
(set-frame-parameter nil 'fullscreen 'fullboth) ;; OPT
(set-face-attribute 'default nil :font "FiraCode Nerd Font" :height 105) ;; OPT

;; line Numbers
(add-hook 'prog-mode-hook 'display-line-numbers-mode)
(setq display-line-numbers-type 'relative)
(column-number-mode)

;; Highlight
(add-hook 'prog-mode-hook 'rainbow-delimiters-mode)

(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)

;; Unicode symbols
(add-hook 'emacs-lisp-mode-hook ;; Elisp
   (lambda () (setq prettify-symbols-alist
	       '(("lambda"      . ?λ)
		 ("defun"       . ?ƒ)
		 ("interactive" . ?★)
		 ("add-hook"    . ?↪)
		 ("remove-hook" . ?↩)))
     (prettify-symbols-mode)))

(add-hook 'org-mode-hook        ;; Org
   (lambda () (setq prettify-symbols-alist
	       '(("#+BEGIN_SRC" . ?»)
		 ("#+END_SRC"   . ?»)
		 ("#+begin_src" . ?»)
		 ("#+end_src"   . ?«)
		 ("#+RESULTS:"  . ?⇒)
		 ("#+results:"  . ?⇒)
		 ;; Checkboxes
		 ("[ ]"         . ?☐)
		 ("[X]"         . ?☑)
		 ("[-]"         . ?◐)
		 ;; TODO States
		 ("TODO"        . ?☐)
		 ("DONE"        . ?☑)
		 ("WAIT"        . ?⏳)
		 ("CANCELLED"   . ?✗)))
     (prettify-symbols-mode)))

(add-hook 'html-mode-hook       ;; HTML
   (lambda () (setq prettify-symbols-alist
	       '(("&amp;"   . ?&)
		 ("&copy;"  . ?©)
		 ("&trade;" . ?™)))
     (prettify-symbols-mode)))
(add-hook 'js-mode-hook         ;; JavaScript
   (lambda () (setq prettify-symbols-alist
	       '(("function" . ?ƒ)
		 ("return"   . ?↩)
		 ("=>"       . ?→)
		 ;; Comparison Operators
		 ("==="      . ?≡)
		 ("!=="      . ?≢)
		 ("=="       . ?≈)
		 ("!="       . ?≠)
		 (">="       . ?≥)
		 ("<="       . ?≤)
		 ;; Async/Await
		 ("async"    . ?⚡)
		 ("await"    . ?⌛)
		 ;; Common   Values
		 ("true"     . ?⊤)
		 ("false"    . ?⊥)
		 ;; Modules
		 ("import"   . ?↓)
		 ("export"   . ?↑)
		 ("from"     . ?←)))
     (prettify-symbols-mode)))

;; --- Completion --- ;;
;; Basic completion
;; (setq completion-auto-wrap t
;;       completion-show-help nil
;;       ;; completion-auto-select nil
;;       completion-auto-help 'always
;;       completions-max-height 10)

;; (setq completion-styles '(initials-flex))

;; Icomplete
(fido-vertical-mode)
(add-hook 'icomplete-minibuffer-setup-hook (lambda () (setq truncate-lines t)))
(with-eval-after-load 'icomplete
  (define-key icomplete-minibuffer-map (kbd "C-j") 'icomplete-forward-completions)
  (define-key icomplete-minibuffer-map (kbd "C-k") 'icomplete-backward-completions))

(marginalia-mode) ;; Annotation

;; File search/explorer
(recentf-mode) ;; Save recently opened files
(setq recentf-max-saved-items 10)

;; --- Profile/File/Buffer/Bookmark Management ---
(save-place-mode 1) ;; Remember cursor position in files
(setq uniquify-buffer-name-style 'forward) ;; Prefixes buffername with directory name
(global-auto-revert-mode 1) ;; Automatically update buffers when changed on disk.

(setq project-switch-commands 'project-find-file) ;; file-file after project selection.
(setq bookmark-default-file "~/.config/zmacs/bookmarks")

(add-hook 'dired-mode-hook 'hl-line-mode)
(add-hook 'dired-mode-hook 'dired-hide-details-mode)

(setq ibuffer-expert t)

;; Search/Query/Grep
(setq isearch-lazy-count t) ;; Show match numbers

(add-hook 'help-mode-hook 'visual-line-mode)

;; --- Keybindings --- ;;

;; Annoying defaults
(keymap-global-unset "C-z") ;; suspend-frame

;; Unbind digit args, bc they occupy almost every num bindings.
;; Set to SPC <number> at meow leader keys.
(dotimes (i 10)
  (let ((key (number-to-string i)))
    (define-key global-map (read-kbd-macro (concat "C-" key)) nil) ;; Disable Ctrl + Digit
    (define-key esc-map (vector (+ ?0 i)) nil) ;; Unbind Meta + Digit
    (define-key global-map (read-kbd-macro (concat "C-M-" key)) nil))) ;; Unbind Ctrl + Meta + Digit

;; Kinda inconsistent
;; C-a is beginning of the line, I bc of abcd...
;; So I change the opposite to C-z
(keymap-global-unset "C-e") ;; move-end-of-line
(keymap-global-unset "M-e") ;; forward-sentence
(keymap-global-set "C-z" 'end-of-line)
(keymap-global-set "M-z" 'forward-sentence)

;; Reserve some keymaps, bc I don't use them often.
;; I seldom use isearch over occur or query-replace.
(keymap-global-unset "C-s") ;; isearch-forward
(keymap-global-unset "C-r") ;; isearch-backward

;; (keymap-global-set "C-v" 'yank)

;; C-w + hjkl Window Movement
(defvar my/window-map (make-sparse-keymap))
(keymap-set global-map "C-w" my/window-map)
(dolist (binding '(("h" . windmove-left)
		   ("j" . windmove-down)
		   ("k" . windmove-up)
		   ("l" . windmove-right)

		   ("d" . delete-window)
		   ("w" . other-window) ("C-w" . other-window)

		   ("1" . delete-other-windows)
		   ("2" . split-window-below)
		   ("3" . split-window-right)))
  (keymap-set my/window-map (car binding) (cdr binding)))

(defun my-word-bounds () (bounds-of-thing-at-point 'word))
(defun z/act-on-thing (fn)
  "Apply FN to region/word/char."
  (cond
   ((use-region-p) (funcall fn (region-beginning) (region-end)))
   ((my-word-bounds)
    (let ((b (car (my-word-bounds))) (e (cdr (my-word-bounds)))) (funcall fn b e)))
   ((char-after) (funcall fn (point) (1+ (point))))))

;; Smart NORMAL State Helpers
(defun z/smart-delete ()
  "Delete active region, word, or char at point."
  (interactive) (z/act-on-thing #'delete-region))
(defun z/smart-change ()
  "Delete active region, word, or char at point, then switch to INSERT state."
  (interactive) (z/smart-delete) (meow-insert))
(defun z/smart-yank ()
  "Yank active region, word, or char at point."
  (interactive) (z/act-on-thing #'copy-region-as-kill))
(defun z/smart-kill ()
  "Kill active region, word, or char at point."
  (interactive) (z/act-on-thing #'kill-region))
(defun z/smart-replace ()
  "Replace active region, word, or char at point with yank."
  (interactive) (z/smart-delete) (yank)) ;; (z/act-on-thing) #'meow-replace

;; (defun z/smart-yank-and-replace ()
;;   "Replace and yank active region, word, or char at point"
;;   (interactive) )

;; Extra
(defun z/delete-comment (arg)
  "Delete the first comment on this line, if any."
  (interactive "p") (let ((kill-ring kill-ring)) (kill-comment arg)))

(defun z/jk-insert-exit()
  "Switch to NORMAL state by quickly typing jk."
  (interactive) (let ((event (read-event nil nil 0.2)))
	(if (equal event ?k) (meow-insert-exit)
	  (progn (insert "j")
		 (when event (push event unread-command-events))))))

(defun move-text-internal (arg)
  (cond
   ((and mark-active transient-mark-mode)
    (if (> (point) (mark))
	(exchange-point-and-mark))
    (let ((column (current-column))
	  (text (delete-and-extract-region (point) (mark))))
      (forward-line arg)
      (move-to-column column t)
      (set-mark (point))
      (insert text)
      (exchange-point-and-mark)
      (setq deactivate-mark nil)))
   (t
    (let ((column (current-column)))
      (beginning-of-line)
      (when (or (> arg 0) (not (bobp)))
	(forward-line)
	(when (or (< arg 0) (not (eobp)))
	  (transpose-lines arg))
	(forward-line -1))
      (move-to-column column t)))))

(defun z/move-text-down (arg)
  "Move region (transient-mark-mode active) or current line arg lines down."
  (interactive "*p") (move-text-internal arg))

(defun z/move-text-up (arg)
  "Move region (transient-mark-mode active) or current line arg lines up."
  (interactive "*p") (move-text-internal (- arg)))

;; Which-key
(which-key-mode)
(setq which-key-use-C-h-commands t)

(meow-global-mode)
;; Checkout meow-thing.el for reference
(meow-thing-register 'word 'word 'word)
(meow-thing-register 'url 'url 'url)
(meow-thing-register 'arrow '(pair ("<") (">")) '(pair ("<") (">")))
(meow-thing-register 'do/end '(pair ("do") ("end")) '(pair ("do") ("end")))
(setq meow-display-thing-help nil
      ;; meow-expand-selection-type 'expand ;; 'select starts a new selection, which i don't like
      ;; meow-keypad-literal-prefix 32 ;; SPC
      meow-char-thing-table
      '((?s . symbol)
	(?\" . string)
	(?l . line)
	(?f . defun)
	(?s . sentence)
	(?p . paragraph)
	(?b . buffer)
	(?\( . roun) (?\) . round)
	(?\[ . square) (?\] . square)
	(?\{ . curly) (?\} . curly)
	;; Registered
	(?\w . word)
	(?u . url)
	(?\' . quoted)
	(?\< . arrow) (?\> . arrow)
	(?\d . do/end) (?\e . do/end))
      meow-mode-state-list
      '((help-mode . normal)
	(messages-buffer-mode . normal)
	(eshell-mode . insert)))

(meow-motion-define-key '("j" . meow-next) '("k" . meow-prev) '("<escape>" . ignore))

;; TODO: Separate normal state in prog-mode and org-mode
(meow-normal-define-key
 ;; (keymap-global-unset "C-w") ;; kill-region
 ;; (keymap-global-unset "C-k") ;; kill-line
 ;; (keymap-global-unset "M-k") ;; kill-sentence

 '("<escape>" . ignore) ;; default-indent-new-line

 ;; Not switching to INSERT state just for one space
 '("SPC" . just-one-space) ;; I dont use SPC as leader key
 ;; '("SPC" . meow-keypad) ;; Default

 ;; Navigation como Vim
 '("h" . left-char)
 '("j" . next-line)
 '("k" . previous-line)
 '("l" . right-char)

 '("w" . forward-word)
 '("W" . mark-word)
 '("b" . backward-word)

 '(";" . meow-reverse)

 '("-" . negative-argument)

 ;; Selection expansion
 '("H" . meow-left-expand)
 '("L" . meow-right-expand)

 '("x" . meow-line) ;; Resets selection when expanded

 ;; Expand by 1-10(0) of lines
 '("1" . meow-expand-1)
 '("2" . meow-expand-2)
 '("3" . meow-expand-3)
 '("4" . meow-expand-4)
 '("5" . meow-expand-5)
 '("6" . meow-expand-6)
 '("7" . meow-expand-7)
 '("8" . meow-expand-8)
 '("9" . meow-expand-9)
 '("0" . meow-expand-0)

 ;; Mark a Thing / Objects
 ;; Make use this "thing"
 '("m" . meow-inner-of-thing)
 '("M" . meow-bounds-of-thing)
 '("M-m" . meow-end-of-thing)
 '("M-M" . meow-beginning-of-thing)

 ;; Forward till the next N char
 ;; meow-till, meow-find, meow-expand are all the same
 '("t" . meow-till)
 '("T" . meow-to-block)

 ;; -- Smart Helpers -- ;;
 ;; I seldon need to delete/change a char
 '("c" . z/smart-change) ;; meow-change acts like duplicate, idk why
 '("C" . meow-change-char)
 '("d" . z/smart-delete)
 '("D" . delete-char)

 ;; Rules
 ;; Only switch to INSERT when u need to typing something
 ;; Use change instead of delete or kill unless typing is not needed.
 ;; Use grab sync instead of replace unless there's multiple replacement
 ;; Keep the kill ring short by not over using kill nor yank
 ;; A cleaner kill ring = a cleaner registers
 ;; Use register only to point/jump or append
 ;; Don't use move text in traffic, use swap instead

 '("C-k" . z/smart-kill)
 '("r" . z/smart-replace)

 ;; Join line, eolp = end of line point
 '("C-j" . join-line)
 ;; '("C-j" . ignore) ;; electric-new-line-and-maybe-indent
 '("C-D" . duplicate-dwim)

 ;; -- Move Text -- ;;
 '("M-k" . z/move-text-up)
 '("M-j" . z/move-text-down)

 ;; -- Grab Selection -- ;;
 '("g" . meow-grab)
 '("G" . meow-pop-grab) ;; Adjust grab selection
 ;; replace grab with the secondary selection
 '("R" . meow-sync-grab) ;; replace without adding to kill ring
 ;; swap grap and secondary region
 '("S" . meow-swap-grab)

 '("i" . meow-insert)
 '("a" . (lambda () (interactive) (meow-right) (meow-insert))) ;; meow-append is just meow-insert
 '("A" . (lambda () (interactive) (end-of-line) (meow-insert)))
 '("I" . (lambda () (interactive) (beginning-of-line-text) (meow-insert)))
 '("O" . meow-open-above)
 '("o" . meow-open-below)

 '(":" . meow-goto-line)
 '("%" . meow-query-replace)
 '("&" . meow-query-replace-regexp)

 '("u" . meow-undo)
  ;; Would've been nicer if it doesn't cancel the selection
 '("U" . meow-undo-in-selection) ;; One undo per selection

 '("y" . z/smart-yank)
 '("Y" . meow-save-append)

 '("z" . zap-up-to-char)
 '("Z" . zap-to-char)

 ;; I put it in e just because
 '("C-e" . kmacro-start-macro)
 '("e" . meow-end-kmacro)

 ;; Comment
 '("/b" . comment-box)
 '("/d" . z/delete-comment)
 '("/k" . kill-comment)
 '("//" . comment-line)

 '("." . meow-find-ref))

;; Quick INSERT state exit
(meow-define-keys 'insert
  ;; Useful in Beacon State
  '("C-c" . z/smart-change)
  '("C-d" . z/smart-delete)
  '("C-r" . z/smart-replace)
  ;; No reason to yank or kill in Beacon State

  '("j" . z/jk-insert-exit))

;; Goated Mode
(meow-define-keys 'beacon
  '("w" . meow-next-word)
  '("W" . meow-next-symbol)
  '("b" . meow-back-word)
  '("B" . meow-back-symbol)
  '("m" . meow-mark-word)
  '("M" . meow-mark-symbol))

(defun z/kill-current-buffer ()
  "Kill current active buffer dwim."
  (interactive) (kill-buffer (current-buffer)))

(defun z/delete-current-file-and-kill-buffer ()
  "Removes the current file from disk and kills its buffer."
  (interactive) (let ((filename (buffer-file-name)))
	(if (and filename (file-exists-p filename))
	    (when (yes-or-no-p (format "Are you sure you want to delete %s? " filename))
	      (delete-file filename)
	      (kill-buffer (current-buffer))
	      (message "File '%s' successfully deleted." filename))
	  (message "Current buffer is not visiting a valid file."))))

(defun z/clear-kill-ring ()
  "Clear all entries from the kill ring."
  (interactive) (setq kill-ring nil)
  (garbage-collect) (message "Kill ring cleared!"))

;; -- Meow Leader -- ;;
(meow-leader-define-key
 '("l" . meow-last-buffer)
 '("h" . meow-keypad-describe-key)

 ;; Popper
 '("E" . eshell)

 ;; Important for my jumping workflow
 ;; Register
 '("." . point-to-register)
 '("j" . jump-to-register)
 ;; Bookmark
 '("bb" . bookmark-set)
 '("J" . bookmark-jump)
 '("bm" . bookmark-bmenu-list)

 ;; Outline
 '("C-m" . imenu)
 ;; Line
 '("O" . occur)
 '("/" . grep-find)
  ;; Files
 '("R" . recentf)
 '("f" . find-file)
 '("M-f" . find-file-read-only)
 ;; Explorer
 '("d" . dired-jump)
 ;; LSP
 '("xr" . xref-find-references)
 '("xd" . xref-find-definitions)
 '("x," . xref-go-back)
 '("x." . xref-go-forward)

 ;; Highlight, I seldom use, but could be useful
 '("H" . highlight-symbol-at-point)
 '("M-h" . unhighlight-regexp)

 ;; Modify Buffers/Files

 '("k" . z/kill-current-buffer)
 '("K" . kmacro-menu)
 ;; '("M-k" . (lambda () (interactive) (kill-buffer (other-buffer (current-buffer) t))))
 '("M-b" . bury-buffer) ;; I often just switch or kill buffers
 '("D" . delete-file)
 '("C-d" . z/delete-current-file-and-kill-buffer)
 '("R" . rename-visited-file)

 ;; Text
 ;; Insert
 '("ic" . insert-char)
 '("ir" . insert-register)
 '("if" . insert-file)
 '("ib" . insert-buffer)
 ;; Append
 '("af" . append-to-file)
 '("ar" . increment-register)
 '("ab" . append-to-buffer)

 '("mv" . kmacro-view-macro)

 ;; Evaluate
 '("ee" . eval-expression)
 '("eb" . eval-buffer)
 '("ed" . eval-defun)
 '("er" . eval-region)

 ;; Check/Clean
 '("cp" . check-parens)
 '("ck" . z/clear-kill-ring)
 '("cw" . whitespace-cleanup)

  ;; Org
 '("oa" . org-agenda)
 '("oc" . org-capture)
 '("ot" . org-todo)
 '("ol" . org-lint)
 '("op" . org-link-preview) ;; image
 '("oii" . org-id-get-create)
 '("oih" . org-insert-heading)
 '("oib" . org-insert-block-template)

 ;; download(image url)
 '("odd" . org-download-image)
 '("odD" . org-download-delete)
 '("odr" . org-download-rename-at-point)
 '("odR" . org-download-rename-last-file)
  ;; Node
 '("nc" . org-roam-capture)
 '("nf" . org-roam-node-find)
 '("ni" . org-roam-node-insert)
 '("na" . org-roam-alias-add)
 '("nb" . org-roam-buffer-toggle)
 '("nB" . org-roam-buffer)

 ;; Mode toggle
 '("tn" . normal-mode)
 '("tw" . whitespace-mode)
 '("tW" . winner-mode)
 '("tf" . flyspell-mode)
 '("tp" . prettify-symbols-mode)
 '("tv" . visual-line-mode)
 '("tt" . toggle-truncate-lines)
 '("tr" . read-only-mode))
 ;; '("mi" . jinx-mode) ;; Spell checker

 ;; Git
(use-package magit :bind ("C-x g" . magit-status))

;; Right Side Panels
(add-to-list 'display-buffer-alist
	     '((or "\\*Occur\\*"
		   "\\*xref\\*"
		   "\\*Help\\*"
		   "\\*Bookmark List\\*"
		   "\\*org-roam\\*"
		   "\\*dired\\*"
		   "\\*finder\\*"
		   "\\*info\\*"

		   "\\^magit:.*$")
	       (display-buffer-reuse-window display-buffer-in-side-window)
	       (side . right) (window-width . 0.3)))

;; Focus windows when open
;; (setq help-window-select t) ;; Help
(add-hook 'occur-hook (lambda () (switch-to-buffer-other-window "*Occur*")))

(use-package popper :custom
  (popper-reference-buffers
   '("\\*Warnings\\*"
     "\\*Messages\\*"
     "\\*Compile-Log\\*"
     "Output\\*$"

     "\\*eshell\\*"
     "\\*Shell Command Output\\*"
     "\\*Async Shell Command\\*"
     "\\*Keyboard Macro List\\*"
     "\\*Completions\\*"))
  ;; (popper-echo-dispatch-keys '(?1 ?2 ?3 ?4 ?5 ?6 ?7))
  :init (popper-mode) (popper-echo-mode)
  ;; (popper-tab-line-mode)) ;; Incompatible with echo-mode
  :config
  (keymap-global-unset "M-`") ;; tmm-menubar (IDK wtf this is for)
  (keymap-global-set "M-`" 'popper-toggle)) ;; Show popup list in echo area

;; --- Org Mode --- ;;
(setq org-directory "~/org"
      org-hide-leading-stars t
      org-hide-emphasis-markers t
      org-startup-folded 'content
      ;; org-ellipsis "  ·")
      org-imenu-depth 7)

;; Styling
;; Font
(with-eval-after-load 'org
  (dolist (face '((org-document-title . 1.5)
		  (org-level-1 . 1.25)
		  (org-level-2 . 1.2)
		  (org-level-3 . 1.15)
		  (org-level-4 . 1.1)
		  (org-level-5 . 1.1)
		  (org-level-6 . 1.1)
		  (org-level-7 . 1.1)
		  (org-level-8 . 1.1)))
    (set-face-attribute (car face) nil :weight 'bold :height (cdr face))))

;; Hooks
(add-hook 'org-mode-hook 'org-indent-mode)
(add-hook 'org-mode-hook 'visual-line-mode)
(add-hook 'org-mode-hook 'olivetti-mode)
(add-hook 'org-mode-hook 'org-appear-mode)
(add-hook 'org-mode-hook 'org-bullets-mode)

;; (with-eval-after-load 'org
;;   (define-key org-mode-map (kbd "M-<right>") #'org-demote-subtree))

;; Org download
(setq org-image-align 'center
      org-image-actual-width nil
      org-image-max-width 'window
      org-download-image-org-width 360
      org-startup-with-inline-images t
      org-download-image-dir (expand-file-name "images/" org-directory))
(add-hook 'org-mode-hook 'org-download-enable)

;; --- Agenda: Operating System --- ;;
;; Directories
(setq org-default-notes-file (expand-file-name "agenda/inbox.org" org-directory)
      org-agenda-files (list
			(expand-file-name "agenda/notes.org" org-directory)
			(expand-file-name "agenda/inbox.org" org-directory)
			(expand-file-name "agenda/tasks.org" org-directory)
			(expand-file-name "agenda/projects.org" org-directory)
			(expand-file-name "journal.org" org-directory)))
;; States
(setq org-todo-keywords '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@)" "|" "DONE(d!)" "CANCELLED(c@)")))
;; Priority system
 (setq org-highest-priority ?A org-default-priority ?B org-lowest-priority ?C)

(add-hook 'org-agenda-mode-hook 'visual-line-mode)

;; Capture Templates
(setq org-capture-templates
      `(("n" "Note" entry (file,(expand-file-name "agenda/notes.org" org-directory)) "* %? :note:\n  %U\n" :empty-lines 1)
      ("i" "Inbox" entry (file ,(expand-file-name "agenda/inbox.org" org-directory)) "* TODO %?\n  %U\n" :empty-lines 1)
      ("t" "Task" entry (file ,(expand-file-name "agenda/tasks.org" org-directory)) "* NEXT %?\n  %U\n" :empty-lines 1)
      ("j" "Journal" entry (file+olp+datetree ,(expand-file-name "journal.org" org-directory)) "* %U\n%?\n" :empty-lines 1)))

;; Refile Targets
(setq org-refile-targets
      `((,(expand-file-name "agenda/notes.org" org-directory))
	(,(expand-file-name "agenda/tasks.org" org-directory) :maxlevel . 2)
	(,(expand-file-name "agenda/projects.org" org-directory) :maxlevel . 3)))

;; Roam: Graph Knowledge Layer --- ;;
(setq org-roam-completion-everywhere t
      org-roam-directory (expand-file-name "roam/" org-directory)
      org-roam-db-location (expand-file-name "roam/org-roam.db" org-directory)
      org-roam-capture-templates
      '(("d" "default" plain "%?"
	 :if-new (file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n#+date: %U\n\n")
	 :unnarrowed t)
	("r" "Literary Review" plain
	 "\n* Source\n\nAuthor: %^{Author}\nTitle: ${title}\nYear: %^{Year}\n\n* Summary\n\n%?"
	 :if-new file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n#+date: %U\n\n")
	("p" "Project" plain
	 "* Goals\n\n%?\n\n* Tasks\n\n** TODO Add Initial tasks\n\n"
	 :if-new file+head "%<%Y%m%d%H%M%S>-${slug}.org" "#title: ${title}\n#+date: %U\n\n#+filetags: Project")))
(org-roam-db-autosync-mode)
;; (setq org-roam-ui-sync-theme t)

;; Dashboard
(dashboard-setup-startup-hook)
(setq dashboard-banner-logo-title "Zmacs"
      dashboard-center-content t
      dashboard-vertically-center-content t
      dashboard-items '((registers . 3)
			(bookmarks . 7)
			(agenda . 7)
			(projects . 7)))

;; Code completion
(add-hook 'prog-mode-hook (lambda () (setq-local corfu-auto t) (corfu-mode)))

(use-package nix-ts-mode :mode "\\.nix\\'")
(use-package yaml-ts-mode :mode "\\.ya?ml\\'")
(use-package js-ts-mode :mode
  ("\\.js\\'" . js-ts-mode)
  ("\\.astro\\'" . js-ts-mode))

(add-to-list 'major-mode-remap-alist '(c-mode . c-ts-mode))
(add-to-list 'major-mode-remap-alist '(c++-mode . c++-ts-mode))
