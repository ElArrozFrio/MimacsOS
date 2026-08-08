 ;; Window Management
(menu-bar-mode 0)
(tool-bar-mode 0)
(tooltip-mode 0)

(set-frame-parameter nil 'fullscreen 'fullboth) ;; Fullscreen

;; Focus windows when open
;; (setq help-window-select t) ;; Help
(add-hook 'occur-mode-hook
   (lambda () (switch-to-buffer-other-window "*Occur*")))

;; Spacing/Margins
;; (setq x-underline-at-descent-line t)
(setq default-frame-alist
      (append (list
	           '(min-height . 1)
             '(height     . 45)
	           '(min-width  . 1)
             '(width      . 76)
             '(internal-border-width . 16)
             '(left-fringe    . 1)
             '(right-fringe   . 1))))

;; Window Divider
;; (setq window-divider-default-right-width 8
;;       window-divider-default-places 'right-only)
;; (window-divider-mode)

;; (let ((bg (face-background 'default nil t)))
;;   (set-face-attribute
;;    'window-divider nil :foreground bg)
;;   (set-face-attribute
;;    'vertical-border nil :foreground bg) ;; Emacs terminal
;;   (set-face-attribute
;;    'window-divider-first-pixel nil :foreground bg)
;;   (set-face-attribute
;;    'window-divider-last-pixel nil :foreground bg))

;; Pin Buffers to the Very Bottom of the Frame
(add-to-list 'display-buffer-alist
             '("\\*\\(eshell\\|Help\\|xref\\|Occur\\|Messages\\|Buffer List\\)\\*"
               (display-buffer-in-side-window)
               (side . bottom) (slot . 0) (window-height . 0.3)))

;; Hide Shell Command Buffers
(add-to-list 'display-buffer-alist
             '("\\*\\(Async \\)?Shell Command Output\\*"
               (display-buffer-no-window)))

(add-to-list 'display-buffer-alist
             '("\\*Async Shell Command\\*.*" display-buffer-same-window))
(provide 'z-layout)
