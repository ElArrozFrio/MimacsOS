;; Reference from https://github.com/rougier/nano-emacs/blob/master/nano-modeline.el
(setq-default mode-line-format nil)
(setq eshell-status-in-modeline nil)

(defface z/modeline-title
  `((t ( :family     ,(face-attribute  'default :family)
         :foreground ,(face-background 'default nil 'default)
         :background ,(face-foreground 'default nil 'default)
         :inherit 'bold)))
  "Face for z/modeline buffer name.")

(defface z/modeline-info
  `((t ( :family     ,(face-attribute  'default :family)
         :foreground ,(face-background 'shadow nil 'default)
         :background ,(face-foreground 'default nil 'default)
         :inherit 'bold)))
  "Face for z/modeline buffer name.")

(defun z/modeline-status ()
  "Return buffer status: read-only (RO), modified (**) or read-write (RW)"
  (let ((read-only buffer-read-only)
        (modified (and buffer-file-name (buffer-modified-p))))
    (cond (modified "**") (read-only "RO") (t "RW"))))

(defun z/modeline-compose (left middle right)
  ""
  (let* (;; Prefix Faces
         (face-read-write
          (list :foreground (face-background 'link nil 'default)
                :background (face-foreground 'link nil 'default)
                :inherit 'bold))
         (face-read-only
          (list :foreground (face-background 'default nil 'default)
                :background (face-foreground 'default nil 'default)
                :inherit 'bold))
         (face-modified
          (list :foreground (face-background 'warning nil 'default)
                :background (face-foreground 'warning nil 'default)
                :inherit 'bold))

         ;;-- STATUS --;;
         (status (z/modeline-status))
         ;; Prefix Condition
         (prefix (cond ((string= status "RO")
                        (propertize
                         (if (window-dedicated-p) " -- " " RO ")
                         'face face-read-only))
                       ((string= status "**")
                        (propertize
                         (if (window-dedicated-p) " -- " " ** ")
                         'face face-modified))
                       ((string= status "RW")
                        (propertize
                         (if (window-dedicated-p) " -- " " RW ")
                         'face face-read-write))
                       (t (propertize status 'face 'default))))
         ;;-- LEFT --;;
         (left (concat prefix left))
         ;;-- MIDDLE --;;
         (middle (propertize
                  (concat " " middle " ")
                  'face 'z/modeline-title))
         ;;-- RIGHT --;;
         (right (propertize right 'face 'outline-3)))
    (concat left middle right)))

         ;; Space between
         ;; (spacing (if (display-graphic-p)
;;              (propertize " " 'display `(space :align-to (- scroll-bar ,(1+ (length right)))) 'face 'default)
         ;;            (propertize " " 'display `(space :align-to (+ center ,align-to)) 'face 'default)))
         ;; (left-spacing (propertize " " 'display `(space :align-to (- center (/ ,(string-width center) 2)))))
         ;; (right-spacing (propertize " " 'display `(space :align-to (- right ,(string-width right)))))

(defun z/mode-name ()
  (if (listp mode-name)
      (car mode-name)
    (concat mode-name " Mode")))

(defun vc-branch ()
  ""
  (if vc-mode
      (let ((backend (vc-backend buffer-file-name)))
        (concat "#" (substring-no-properties vc-mode
                                             (+ (if (eq backend 'Hg) 2 3) 2))))
    nil))

;;-- MODES --;;
(defun z/modeline-default-mode ()
  (let ((buffer-name (format-mode-line "%b"))
        (mode-name   (z/mode-name))
        (branch      (vc-branch))
        (position    (format-mode-line "%l:%c")))
    (z/modeline-compose mode-name buffer-name position)))

(defun z/org-roam-buffer-name ()
  (if (and (derived-mode-p 'org-mode)
           (org-roam-file-p))
      (or (cadr (assoc "TITLE" (org-collect-keywords '("TITLE"))))
          (buffer-name))
    (buffer-name)))

(defun z/modeline-org-mode ()
  (z/modeline-compose (z/mode-name)
                      (z/org-roam-buffer-name)
                      (format-mode-line "%l:%c")))

(defun z/modeline-space-between (left right)
  (if (display-graphic-p)
      (propertize
       " " 'display
       `(space :align-to (- scroll-bar ,(1+ (length right))))
       'face 'default)
    (propertize
     " " 'display
     `(space :align-to (+ left ,align-to)) 'face 'default)))

(defun z/modeline-simple-mode (name)
  (let* ((name (concat " " name " "))
         (name (propertize name 'face 'z/modeline-title))
         (position (format-mode-line " %l:%c "))
         (position (propertize position 'face 'z/modeline-info)))
    (concat name (z/modeline-space-between name position) " " position)))

(defun z/modeline ()
'((:eval
   (cond ((derived-mode-p 'prog-mode)        (z/modeline-default-mode))
         ((derived-mode-p 'org-mode)         (z/modeline-org-mode))
         ((derived-mode-p 'org-agenda-mode)  (z/modeline-simple-mode "Org Agenda"))
         ((derived-mode-p 'help-mode)        (z/modeline-simple-mode "Describe"))
         ((derived-mode-p 'eshell-mode)      (z/modeline-simple-mode "Eshell"))
         ((derived-mode-p 'message-mode)     (z/modeline-simple-mode "Messages"))
         ((derived-mode-p 'Buffer-menu-mode) (z/modeline-simple-mode "Buffer Menu"))
         ((derived-mode-p 'occur-mode)       (z/modeline-simple-mode "Occur"))
         ((derived-mode-p 'dired-mode)       (z/modeline-simple-mode "Dired"))
         ((derived-mode-p 'text-mode)        (z/modeline-default-mode))
         (t                                  (z/modeline-default-mode))))))

(setq-default header-line-format (z/modeline))
(setq eww-header-line-format
      (propertize " EWW " 'face 'z/modeline-buffer-name))

(provide 'z-modeline)
