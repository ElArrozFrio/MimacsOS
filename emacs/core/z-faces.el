(set-language-environment "UTF-8")
(prefer-coding-system 'utf-8)

;; Default UI font
(set-face-attribute
 'variable-pitch nil :family "Roboto" :height 115)

;; Fixed-width faces (code, tables, etc.)
(set-face-attribute
 'default nil :family "FiraCode Nerd Font" :height 105)

;; Unicode symbols
(add-hook 'emacs-lisp-mode-hook ;; Elisp
   (lambda () (setq prettify-symbols-alist
               '(("lambda"      . ?λ)
                 ("defun"       . ?ƒ)
                 ("interactive" . ?★)
                 ("add-hook"    . ?↪)
                 ("remove-hook" . ?↩)))
     (prettify-symbols-mode)))

;; (add-hook 'org-mode-hook        ;; Org
;;    (lambda () (setq prettify-symbols-alist
;;                '(("#+BEGIN_SRC" . ?»)
;;                  ("#+END_SRC"   . ?»)
;;                  ("#+begin_src" . ?»)
;;                  ("#+end_src"   . ?«)
;;                  ("#+RESULTS:"  . ?⇒)
;;                  ("#+results:"  . ?⇒)))
;;      (prettify-symbols-mode)))

(add-hook 'html-mode-hook       ;; HTML
   (lambda () (setq prettify-symbols-alist
               '(("&amp;"   . ?&)
                 ("&copy;"  . ?©)
                 ("&trade;" . ?™)))
     (prettify-symbols-mode)))

(add-hook 'js-ts-mode-hook         ;; JavaScript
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
                 ;; ("async"    . ?⚡)
                 ;; ("await"    . ?⌛)
                 ;; Common   Values
                 ("true"     . ?⊤)
                 ("false"    . ?⊥)
                 ;; Modules
                 ("import"   . ?↓)
                 ("export"   . ?↑)
                 ("from"     . ?←)))
     (prettify-symbols-mode)))

;; Org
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
    (set-face-attribute (car face) nil
                        :weight 'bold :height (cdr face))))

(provide 'z-faces)
