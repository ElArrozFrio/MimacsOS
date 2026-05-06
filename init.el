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

;; MEOW MODAL
(use-package meow
  :config (setq meow-cheatsheet-layout
                meow-cheatsheet-layout-qwerty
                meow-expand-hint-remove-delay 0)

  ;; Leader key
  (meow-leader-define-key
   '("," . meow-last-buffer)
   ;; Escribir un nuevo archivo (Scratch) o guardar el búfer
   '("w" . (lambda() (interactive)
             (if (and (buffer-file-name) (not (string-equal (buffer-name) "*scratch*")))
                 (save-buffer)
               (let ((file-name (read-file-name "Write file: ")))
                 (write-region (point-min) (point-max) file-name)
                 (set-visited-file-name file-name)
                 (set-buffer-modified-p nil)))))

   ;; Archivos/Búferes
   '("n" . scratch-buffer)
   '("f" . find-file)
   '("b" . switch-to-buffer)
   '("/" . meow-comment)
   '("k" . kill-buffer-and-window)

   ;; Divisiones de ventanas
   '("v" . split-window-right)      ;; vertical split
   '("h" . split-window-below)      ;; horizontal split
   '("d" . delete-window)           ;; cerrar split actual
   '("D" . delete-other-windows)    ;; maximize actual
   '("o" . other-window)            ;; cycle windows

   ;; Org
   '("R" . org-refile)

   ;; Git
   '("gp" . vc-pull)
   '("gP" . vc-push)
   '("gU" . vc-update)
   '("gI" . vc-ignore)

   ;; Ayuda / Código
   '("t" . meow-tutor)
   '("?" . meow-cheatsheet)
   '("Q" . kill-emacs))

  ;; Normal mode keys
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
   '(";" . meow-reverse)

   ;; Cambiar posición por línea
   '("/" . consult-line)
   '(":" . meow-goto-line)
   '("ge" . end-of-buffer)
   '("gg" . beginning-of-buffer)

   ;; Mover entre palabras/symbolos
   '("h" . meow-left) '("l" . meow-right)
   '("j" . meow-next) '("k" . meow-prev)
   ;; Mover + Seleccionar
   '("b" . meow-back-word) '("B" . meow-back-symbol)
   '("w" . meow-next-word) '("W" . meow-next-symbol)
   '("H" . meow-left-expand) '("L" . meow-right-expand)

   ;; Seleccionar líneas
   '("J" . meow-next-expand)
   '("K" . meow-prev-expand)
   '("x" . meow-line) '("t" . meow-till)
   '("}" . meow-to-block) '("G" . meow-grab)
   '("<" . meow-beginning-of-thing) '(">" . meow-end-of-thing)

   ;; Cambiar al Insert Mode
   '("c" . meow-change)
   '("a" . meow-append) '("i" . meow-insert)
   '("A" . (lambda() (interactive) (end-of-line) (meow-insert)))
   '("I" . (lambda() (interactive) (beginning-of-line) (meow-insert)))
   '("o" . meow-open-below) '("O" . meow-open-above)

   '("u" . undo) '("U" . undo-redo)

   ;; Copiar
   '("y" . meow-save) '("Y" . meow-save-append)
   ;; Pegar o Yank
   '("p" . meow-yank) '("P" . meow-yank-pop)
   '("r" . meow-replace)

   ;; Eliminar
   ;; Region o letra (como Kakoune o Helix)
   '("d" . (lambda() (interactive)
             (if (region-active-p)
               	 (progn (meow-save) (delete-active-region))
	             (meow-delete))))
   ;; La línea entera.
   '("D" . meow-kill-whole-line)
   ;; El espacio y entre las dos líneas y juntarlas.
   ;; '("C-d" . (lambda() (interactive) (meow-join) (delete-active-region)))

   ;; Wrap region ;; NOTE: No funciona
   ;; '("(" . meow-wrap-round)
   ;; '("{" . meow-wrap-curly)
   ;; '("[" . meow-wrap-square)
   ;; '("\"" . meow-wrap-string)

   ;; Mover entre ventanas
   '("C-k" . windmove-up)
   '("C-h" . windmove-left)
   '("C-j" . windmove-down)
   '("C-l" . windmove-right)

   ;; ESCAPARSE al NORMAL MODE
   '("<escape>" . (lambda() (interactive)
                    (if (region-active-p)
                        (meow-cancel)
                      (meow-insert-exit))))

   '("q" . meow-minibuffer-quit))
  (meow-global-mode 1))

;; Salir de insert mode by typing jk fast
(define-key meow-insert-state-keymap (kbd "j")
            (lambda()
              (interactive)
              (let ((event (read-event nil nil 0.2)))
                (if (equal event ?k) (meow-insert-exit)
                  (progn (insert "j")
                         (when event (push event unread-command-events)))))))
