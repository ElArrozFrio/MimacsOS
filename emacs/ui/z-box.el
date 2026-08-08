;; Inspired by buffer-box by Rougier
(defface z/box-active
  `((t ( :family     ,(face-attribute 'variable-pitch :family)
         :foreground ,(face-foreground 'default nil 'default)
         :background ,(face-background 'default nil 'default)
         :inherit default)))
  "Face for active buffer.")
(defface z/box-inactive
  `((t ( :family     ,(face-attribute 'variable-pitch :family)
         :foreground ,(face-foreground 'font-lock-comment-face nil 'default)
         :background ,(face-background 'font-lock-comment-face nil 'default)
         :inherit default)))
  "Face for inactive buffers.")

(defun z/box-overlay ()
  "Return the buffer box overlay (if any) on the current buffer."
  (let ((existing nil))
    (dolist (overlay (overlays-in (point-min) (point-max)))
      (when (overlay-get overlay 'buffer-box)
        (setq existing overlay)))
    existing))

(defvar z/box-last-selected (make-hash-table :test 'eq)
  "Hash table mapping frames to their last selected window.")

(defun z/box-refresh-windows (&rest _args)
  " Refresh side borders for all visible windows."
  (let ((selected (selected-window))
        (seen (make-hash-table :test #'eq)))

    ;; First pass: mark everything inactive.
    (dolist (window (window-list nil 'no-minibuffer))
      (let ((buffer (window-buffer window)))
        (unless (gethash buffer seen)
          (puthash buffer t seen)
          (when (buffer-live-p buffer)
            (z/side-border buffer nil)))))

    ;; Second pass: selected window wins.
    (when (window-live-p selected)
      (z/side-border
       (window-buffer selected)
       t))))

(defun z/selection-change (&optional frame)
  "Track which window gained or lost focus in FRAME."
  (let* ((frame (or frame (selected-frame)))
         (previous (gethash frame z/box-last-selected))
         (current (selected-window)))
    (unless (or (eq current previous)
                (eq current (minibuffer-window)))
      (puthash frame current z/box-last-selected)
      (z/box-refresh-windows))))

(defun z/top-border ()
  "A regular top border string."
  (let* ((active (mode-line-window-selected-p))
         (margins (window-margins))
	       (fringes (window-fringes))
         (width (+ (window-width) -2
                   (ceiling (/ (+ (or (car fringes) 0)
                                  (or (cadr fringes) 0))
                               (float (frame-char-width))))
                   (or (car margins) 0)
                   (or (cdr margins) 0)))
         (face (if active 'z/box-active 'z/box-inactive)))
    (propertize (concat "┌" (make-string width (aref "─" 0)) "┐")
                'face face)))

(defun z/bottom-border ()
  "A regular bottom border string."
  (let* ((active (mode-line-window-selected-p))
         (margins (window-margins))
	       (fringes (window-fringes))
         (width (+ (window-width) -2
		               (ceiling (/ (+ (or (car fringes) 0)
                                  (or (cadr fringes) 0))
                               (float (frame-char-width))))
                   (or (car margins) 0)
                   (or (cdr margins) 0)))
         (face (if active 'z/box-active 'z/box-inactive)))
    (propertize (concat "└" (make-string width (aref "─" 0)) "┘")
                'face face)))

(defun z/side-border (buffer &optional active)
  "A regular side border for the provided BUFFER."
  (when buffer
    (with-current-buffer buffer
      (when-let* ((face (if active 'z/box-active 'z/box-inactive))
                  (window (get-buffer-window buffer t))
                  (margins (window-margins window))

                  (margin-left
                   (propertize
                    (make-string (1- (or (car margins) 1)) ? )
                    'face face))
                  (border-left (concat "│" margin-left))
                  (margin-right
                   (propertize
                    (make-string (1- (or (cdr margins) 1)) ? )
                    'face face))

                  (border-right (concat margin-right "│"))
                  (face (if active 'z/box-active 'z/box-inactive))

                  (margin-left
                   (propertize
                    " " 'display
                    `((margin left-margin) ,border-left)))
                  (margin-right
                   (propertize
                    " " 'display
                    `((margin right-margin) ,border-right)))

                  (overlay (z/box-overlay)))

        (when overlay
          (setq-local line-prefix (concat margin-right margin-left))
          (setq-local wrap-prefix (concat margin-right margin-left))
          (overlay-put overlay 'line-prefix
                       (concat margin-right margin-left)))))))

(defun z/box-on ()
  "Install borders around current buffer."
  (interactive) (setq-local
       box--data `((tab-line  . ,tab-line-format)
                   (wrap-prefix . ,wrap-prefix)
                   (line-prefix . ,line-prefix)
                   (fringes-outside-margins . ,fringes-outside-margins)
                   (right-margin . ,right-margin-width)
                   (left-margin . ,left-margin-width)))

  (unless (z/box-overlay)
    (let ((overlay (make-overlay (point-min) (point-max))))
      (overlay-put overlay 'buffer-box t)))
  (set-window-margins (selected-window) 2 2)

  (let ((fringes
         (mapcar (lambda (window)
                   (let ((fringes (window-fringes window)))
                     (list window (car fringes) (cadr fringes))))
                 (window-list nil 'no-minibuffer))))

    ;; We set default value base on existing ones or frame defaults
    (setq-default left-fringe-width
                  (or (default-value 'left-fringe-width)
                      (frame-parameter nil 'left-fringe))
                  right-fringe-width
                  (or (default-value 'right-fringe-width)
                      (frame-parameter nil 'right-fringe)))

      ;; No frame fringes (this frame an new frames)
      (set-frame-parameter nil 'right-fringe 0)
      (set-frame-parameter nil 'left-fringe 0)
      (add-to-list 'default-frame-alist '(left-fringe . 0))
      (add-to-list 'default-frame-alist '(right-fringe . 0))

      ;; Restore fringes
      (dolist (args fringes)
        (when (window-live-p (car args))
          (apply #'set-window-fringes args))))

    (setq-local fringes-outside-margins nil
                left-margin-width 2
                right-margin-width 2
                tab-line-format '(:eval (z/top-border))
                mode-line-format '(:eval (z/bottom-border)))
    (z/side-border (current-buffer) t))

  ;; This advice takes care of recomputing side border when margins are changed
  (advice-add 'set-window-margins :after #'z/box-refresh-windows)
  ;; This advice takes care of recomputing side border when fringes are changed
  (advice-add 'set-window-fringes :after #'z/box-refresh-windows)

  ;; This hook is responsible for side borders that cannot be changed
  ;; from within the dynamic mode-line or header-line.
  (add-hook 'window-selection-change-functions #'z/selection-change)
  ;; Refresh side borders when displayed buffers change.
  (add-hook 'window-buffer-change-functions #'z/box-refresh-windows)

(defun z/box-off ()
  "Remove borders around current buffer."
  (interactive) (when-let ((overlay (z/box-overlay))) (delete-overlay overlay))
  (when (boundp 'box--data)
    (set-window-margins (selected-window)
                        (alist-get 'right-margin box--data)
                        (alist-get 'left-margin box--data))
    (setq-local
     left-margin-width (alist-get 'left-margin box--data)
     fringes-outside-margins (alist-get 'fringes-outside-margins box--data)
     right-margin-width (alist-get 'right-margin box--data)
     tab-line-format (alist-get 'tab-line box--data)
     mode-line-format (alist-get 'mode-line box--data)
     line-prefix (alist-get 'line-prefix box--data)
     wrap-prefix (alist-get 'wrap-prefix box--data))))

;; (defun z/box-toggle () (interactive) (if (z/box-overlay) (z/box-off) (z/box-on)))

(defun z/box-toggle ()
  (if (one-window-p) (z/box-off) (z/box-on)))
(add-hook 'window-configuration-change-hook #'z/box-toggle)

;; Hook/Active box to Buffers
(add-hook 'occur-mode-hook #'z/box-on)
(add-hook 'prog-mode-hook #'z/box-on)
(add-hook 'text-mode-hook #'z/box-on)
(add-hook 'org-mode-hook #'z/box-on)
(add-hook 'org-agenda-mode-hook #'z/box-on)
(add-hook 'dired-mode-hook #'z/box-on)
(add-hook 'magit-mode-hook #'z/box-on)
(add-hook 'help-mode-hook #'z/box-on)
(add-hook 'eshell-mode-hook #'z/box-on)
(add-hook 'eww-mode-hook #'z/box-on)
(add-hook 'Buffer-menu-mode-hook #'z/box-on)
(add-hook 'minibuffer-mode-hook #'z/box-off)

(provide 'z-box)
