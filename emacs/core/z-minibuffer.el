;; --- Completion --- ;;
(setq
 icomplete-matches-format nil ;; Remove match count
 completion-category-overrides
      '((command (styles . (basic flex)))
        (file (styles . (basic substring)))))

;; Icomplete (Fake IDO)
(fido-vertical-mode)
(add-hook 'icomplete-minibuffer-setup-hook (lambda () (setq truncate-lines t)))
(with-eval-after-load 'icomplete
  (define-key icomplete-minibuffer-map
              (kbd "C-j") 'icomplete-forward-completions)
  (define-key icomplete-minibuffer-map
              (kbd "C-k") 'icomplete-backward-completions))
(marginalia-mode) ;; Annotation

;; Code completion
(use-package corfu
  :hook ((prog-mode . corfu-mode)
         (shell-mode . corfu-mode)
         (eshell-mode . corfu-mode))
  :bind (:map corfu-map
              ("C-j" . corfu-next)
              ("C-k" . corfu-previous))
  :init (global-corfu-mode)
  (corfu-history-mode) ;; completion history for better sorting
  :config
  ;;(text-mode-ispell-word-completion nil)
  (add-hook 'prog-mode-hook (lambda () (setq-local corfu-auto t) (corfu-mode)))
  (add-hook 'eshell-mode-hook (lambda () (setq-local corfu-auto nil) (corfu-mode))))

;; Custom Completions
;; TODO: Multiple tags
(defun z/org-roam-find-by-tag ()
  (interactive) (let* ((tag (completing-read
                   "Tag: "
                   (mapcar #'car
                           (org-roam-db-query
                            [:select :distinct tag :from tags]))))
             (nodes
              (mapcar (lambda (row)
                        (cons (cadr row) (car row)))
                      (org-roam-db-query
                       [:select [nodes:id nodes:title]
                                :from nodes :join tags
                                :on (= nodes:id tags:node-id)
                                :where (= tags:tag $s1)]
                       tag)))
             (title (completing-read "Node: " nodes)))
        (org-roam-node-visit
         (org-roam-node-from-id
          (alist-get title nodes nil nil #'string=)))))

(provide 'z-minibuffer)
