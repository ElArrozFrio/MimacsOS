;; --- Keybindings --- ;;

;; Annoying defaults
(keymap-global-unset "C-z") ;; suspend-frame
(global-unset-key (kbd "C-x z")) ;; suspend-frame
(put 'suspend-frame 'disabled t)

;; I use SPC as a leader key
;; I don't having both C-x and C-c. Especially being next to each other.
(keymap-global-unset "C-c")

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

;; C-w + hjkl Window Movement
(defvar my/window-map (make-sparse-keymap))
(keymap-set global-map "C-w" my/window-map)
(dolist (binding '(("h" . windmove-left) ("C-h" . windmove-left)
                   ("j" . windmove-down) ("C-j" . windmove-down)
                   ("k" . windmove-up) ("C-k" . windmove-up)
                   ("l" . windmove-right) ("C-l" . windmove-right)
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
    (let ((b (car (my-word-bounds)))
          (e (cdr (my-word-bounds))))
      (funcall fn b e)))
   ((char-after) (funcall fn (point) (1+ (point))))))

;; Smart NORMAL State Helpers
(defun z/smart-delete ()
  "Delete active region, word, or char at point."
  (interactive) (z/act-on-thing #'delete-region))
;; TODO: make this work on beacon state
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

;; TODO:
;; (defun z/smart-transpose () "" (interactive) (z/act-on-thing #'transpose-regions))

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
;; (which-key-mode)
(setq which-key-use-C-h-commands t)

(flash-isearch-mode)
(setq flash-multi-window t)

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
        (?s . sentence) ;; More like symbol rather than a sentence
        (?p . paragraph)
        (?b . buffer)
        (?\( . round) (?\) . round)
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

(meow-motion-define-key
 '("j" . meow-next)
 '("k" . meow-prev)
 '("<escape>" . ignore))

;; My Text Editing Rules
;; 1. Use change instead of del unless typing is not needed.
;; 2. Use "thing" cmds for selection. Specially inner-thing(m), bounds-thing(M), beginning-thing(m-M) and end-thing(m-m)
;; 3. For more flexible selection use set-mark-command(C-SPC) + flash-jump(f) or normal movements and end-of/beginning-of cmds.
;; 4. Don't use kill cmds unless to delete and paste multiple times. a cleaner kill ring = a cleaner registers = easier register jumps
;; 5. Use meow-grab(g) and meow-swap(s) for one time "delete" and paste, even if it's on another buffer
;; 6. Using replace cmds is rare, only use for killing any "thing" and yanking multiple times
;; 7. Take advantage of the powers of beacon state
;; 8. Don't use move text in traffic, use swap-grab instead
;; 9. Use sync-grab to replace a selection with the secondary selection
;; 10. Use pop-grab to modify your beacon selection

;; TODO: Separate normal state in prog-mode and org-mode
(meow-normal-define-key
 ;; (keymap-global-unset "C-w") ;; kill-region
 ;; (keymap-global-unset "C-k") ;; kill-line
 ;; (keymap-global-unset "M-k") ;; kill-sentence

 '("<escape>" . ignore) ;; default-indent-new-line

 ;; '("SPC" . meow-keypad) ;; Default
 ;; '("SPC" . just-one-space) ;;

 ;; Navigation como Vim
 '("h" . left-char)
 '("j" . next-line)
 '("k" . previous-line)
 '("l" . right-char)

 '("w" . forward-word)
 '("W" . meow-next-word)
 '("b" . backward-word)
 '("B" . meow-back-word)

 '(";" . meow-reverse)

 '("-" . negative-argument)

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
 '("0" . meow-expand-0) ;; The only one I use

 ;; Mark a Thing / Objects
 ;; Make use this "thing"
 '("m" . meow-inner-of-thing)
 '("M" . meow-bounds-of-thing)
 '("M-m" . meow-end-of-thing)
 '("M-M" . meow-beginning-of-thing)

 ;; meow-till, meow-find, meow-expand are all the same
 ;; '("t" . meow-till) ;; Just use set-mark-command + flash-jump/normal movements or meow-to-block or meow-end-of-thing
 '("M-b" . meow-to-block)

 ;; -- Smart Helpers -- ;;
 ;; I seldon need to delete/change a char
 '("d" . z/smart-delete)
 '("D" . delete-char)
 ;; meow-change/-char acts like duplicate, idk why
 '("c" . z/smart-change)
 '("C" . (lambda (arg) (interactive "p") (delete-char arg) (meow-insert)))

 '("C-K" . z/smart-kill)
 '("r" . z/smart-replace)

 ;; Join line, eolp = end of line point
 '("J" . join-line)
 ;; '("C-j" . ignore) ;; electric-new-line-and-maybe-indent
 '("M-d" . duplicate-dwim)

 ;; -- Move Text -- ;;
 '("M-k" . z/move-text-up)
 '("M-j" . z/move-text-down)

 ;; -- Grab Selection -- ;;
 '("g" . meow-grab)
 '("G" . meow-pop-grab) ;; Adjust grab selection
 ;; replace grab with the secondary selection
 '("S" . meow-sync-grab) ;; replace without adding to kill ring
 ;; swap grap and secondary region
 '("s" . meow-swap-grab)

 '("i" . meow-insert)
 '("a" . (lambda () (interactive) (meow-insert) (meow-right))) ;; meow-append is just meow-insert
 '("A" . (lambda () (interactive) (meow-insert) (end-of-line)))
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

 '("Z" . zap-up-to-char)
 '("z" . zap-to-char)

 ;; I put it in e just because
 '("C-e" . kmacro-start-macro)
 '("e" . meow-end-kmacro)

 ;; Comment
 '("/b" . comment-box)
 '("/d" . z/delete-comment)
 '("/k" . kill-comment)
 '("//" . comment-line)

 ;; Flash
 '("f" . flash-jump)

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
 '("SPC" . meow-last-buffer)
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
 '("C-d" . z/delete-current-file-and-kill-buffer)
 '("R" . rename-visited-file)

 ;; --- TEXT ---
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

 ;; Eww
 '("ee" . eww)

 ;; Check/Clean
 '("Cp" . check-parens)
 '("Ck" . z/clear-kill-ring)
 '("Cw" . whitespace-cleanup)

 ;; Org
 '("oa" . org-agenda)
 '("oc" . org-capture)
 '("ot" . org-todo)
 '("ol" . org-lint)
 '("os" . org-sort)
 '("on" . org-next-item)
 '("op" . org-link-preview) ;; image
 '("ooo" . org-open-at-point)
 '("oih" . org-insert-link)
 '("oii" . org-id-get-create)
 '("oih" . org-insert-heading)
 '("oib" . org-insert-block-template)

 '("ohh" . org-insert-heading)
 '("ohH" . org-insert-subheading)
 '("oht" . org-insert-todo-heading)
 '("ohT" . org-insert-todo-subheading)
 '("ohn" . org-next-visible-heading)

 ;; download(image url)
 '("odd" . org-download-image)
 '("odD" . org-download-delete)
 '("odr" . org-download-rename-at-point)
 '("odR" . org-download-rename-last-file)

 ;; Org Roam
 '("nf" . org-roam-node-find)
 '("na" . org-roam-alias-add)
 '("ni" . org-roam-node-insert)
 '("nR" . org-roam-refile)
 '("nt" . z/org-roam-find-by-tag)

 ;; Project
 '("pf" . project-find-file)
 '("pe" . project-eshell)
 '("p&" . project-async-shell-command)
 '("pd" . project-dired)
 '("pc" . project-compile)

 ;; Mode toggle
 '("tb" . buffer-box)
 '("tn" . normal-mode)
 '("tw" . whitespace-mode)
 '("tW" . winner-mode)
 '("tf" . flyspell-mode)
 '("tl" . display-line-numbers-mode)
 ;; TODO: zen-mode
 ;; '("tz" . (lambda () (interactive) (olivetti-mode) (display-line-numbers-mode 0)))
 '("tp" . prettify-symbols-mode)
 '("tv" . visual-line-mode)
 '("tt" . toggle-truncate-lines)
 '("tr" . read-only-mode))
;; '("mi" . jinx-mode) ;; Spell checker

(provide 'z-bindings)
