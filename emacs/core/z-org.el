;; --- Org Mode --- ;;
(setq org-directory "~/org"
      org-hide-leading-stars t
      org-hide-emphasis-markers t
      org-startup-folded 'content
      org-imenu-depth 7)

;; Hooks
(add-hook 'org-mode-hook #'variable-pitch-mode) ;; at faces.el
(add-hook 'org-mode-hook 'org-indent-mode)
(add-hook 'org-mode-hook 'visual-line-mode)

(setq olivetti-body-width 90)
(add-hook 'org-mode-hook 'olivetti-mode)

(add-hook 'org-mode-hook 'org-appear-mode)
(add-hook 'org-mode-hook 'org-modern-mode)
(add-hook 'org-agenda-finalize-hook 'org-modern-agenda)

(setq org-modern-star 2 ;; 0: No Style, 1: Fold, 2: Replace
      org-modern-table-vertical 1)
      ;; org-modern-timestamp nil)

(require 'org-tempo)

;; Org download
(setq org-image-align 'center
      org-image-actual-width nil
      org-image-max-width 'window
      org-download-image-org-width 360
      org-startup-with-inline-images t
      org-download-image-dir (expand-file-name
                              "images/" org-directory))
(add-hook 'org-mode-hook 'org-download-enable)

;; --- Agenda: Operating System --- ;;
;; Directories
(setq org-agenda-window-setup 'current-window
      org-agenda-restore-windows-after-quit t
      org-default-notes-file (expand-file-name
                              "agenda/inbox.org" org-directory)
      org-agenda-files (list
                        (expand-file-name
                         "agenda/notes.org" org-directory)
                        (expand-file-name
                         "agenda/inbox.org" org-directory)
                        (expand-file-name
                         "agenda/tasks.org" org-directory)
                        (expand-file-name
                         "agenda/projects.org" org-directory)
                        (expand-file-name
                         "journal.org" org-directory)))
;; States
(setq org-todo-keywords '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@)" "|" "DONE(d!)" "CANCELLED(c@)")))

;; Priority system
(setq org-highest-priority ?A
      org-default-priority ?B
      org-lowest-priority ?C)

;; (add-hook 'org-agenda-mode-hook 'visual-line-mode)

;; --- Capture System --- ;;
(setq org-capture-templates
 `(
   ("n" "Note"                     ;; Note Dump
    entry (file ,(expand-file-name "agenda/notes.org" org-directory)) "* %? :note:\n  %U\n" :empty-lines 1)
   ("j" "Journal"                  ;; Journal (daily log)
    entry (file+olp+datetree ,(expand-file-name "journal.org" org-directory)) "* %U\n%?\n" :empty-lines 1)
   ("i" "Inbox"                    ;; Inbox (Quick dump)
    entry (file ,(expand-file-name "agenda/inbox.org" org-directory)) "* TODO %?\n  %U\n" :empty-lines 1)
   ("t" "Task"                     ;; Task
    entry (file ,(expand-file-name "agenda/tasks.org" org-directory)) "* NEXT %?\n  %U\n" :empty-lines 1)))

;; Refile Targets
(setq org-refile-targets
      `((,(expand-file-name
           "agenda/notes.org" org-directory))
        (,(expand-file-name
           "agenda/tasks.org" org-directory)
         :maxlevel . 2)
        (,(expand-file-name
           "agenda/projects.org" org-directory)
         :maxlevel . 3)))

;; --- Graph Knowledge Layer --- ;;
(setq org-roam-completion-everywhere t
      org-roam-db-location "~/.config/zmacs/roam.db"
      org-roam-directory (expand-file-name "nodes" org-directory))
(org-roam-db-autosync-mode)
(setq org-roam-ui-sync-theme t)
;; z/org-roam-find-by-tag is at z-minibuffer.el

(provide 'z-org)
