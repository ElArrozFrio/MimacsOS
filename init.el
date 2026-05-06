(setq inhibit-startup-message t) ;; No enseñar mensajes de inicio
(setq scroll-conservatively 101) ;; Mejorar scrolling
;; Mostrar números de línea y columna
(global-display-line-numbers-mode 1)(column-number-mode 1)
;; No crear backup files
(setq make-backup-files nil auto-save-default nil)

;; Configuración de paquetes
(require 'package)
(setq package-archives
      '(("melpa" . "https://melpa.org/packages/")
        ("gnu"   . "https://elpa.gnu.org/packages/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;; USE-PACKAGE
(unless (package-installed-p 'use-package)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)

;; WHICH-KEY
(use-package which-key :ensure t :config (which-key-mode))

;; MEJORAR LA CALIDAD
(ido-mode t)
;; Auto pair brackets/quotes
(electric-pair-mode 1)
;; Electric indentation (auto indent cuando se pulsa ENTER)
(electric-indent-mode 1)
;; Highlight matching parentheses
(show-paren-mode 1)
;; Highlight la línea actual
(global-hl-line-mode 1)
;; Actualizar automáticamente los búferes cuando archivos cambian en el disco.
(global-auto-revert-mode 1)

;; Mejorar defaults for indentation
(setq-default indent-tabs-mode nil tab-width 2)

;; Eliminar trailing whitespace al guardar
(add-hook 'before-save-hook 'delete-trailing-whitespace)

;; Mostrar trailing whitespace
(setq-default show-trailing-whitespace t)

;; SIN Embarago, no mostrar trailing whitespace en estos modos.
(add-hook 'special-mode-hook (lambda () (setq show-trailing-whitespace nil)))
(add-hook 'term-mode-hook (lambda () (setq show-trailing-whitespace nil)))
(add-hook 'eshell-mode-hook (lambda () (setq show-trailing-whitespace nil)))

;; Línea nueva al final del archivo (POSIX standard)
(setq require-final-newline t)

;; Mejorar kill-ring behavior (clipboard-like)
(setq kill-do-not-save-duplicates t)

;; Smooth minibuffer history
(savehist-mode 1)

;; Mostrar el lugar del cursor en archivos.
(save-place-mode 1)

;; y/n en vez de yes/no.
(fset 'yes-or-no-p 'y-or-n-p)

;; Crear automáticamente directories que faltan al guardar archivos
(defun my-create-non-existent-directory ()
  (let ((parent-dir (file-name-directory buffer-file-name)))
    (when (and parent-dir
               (not (file-exists-p parent-dir)))
      (make-directory parent-dir t))))

(add-hook 'before-save-hook 'my-create-non-existent-directory)

;; Utilizar UTF-8 en todas partes
(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)
