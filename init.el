;;; init.el --- Emacs Pro Config: Symfony 7, Laravel 13 & Tailwind CSS  -*- lexical-binding: t;-*-
(setq native-comp-async-report-warnings-errors nil)
(setq gc-cons-threshold (* 100 1024 1024)) ;; 100 Mo au démarrage

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file) (load custom-file))

;; --- 1. Gestion des paquets ---
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))
(require 'use-package)
(setq use-package-always-ensure t)

;; 🔄 Auto-refresh MELPA uniquement si un nouveau paquet renvoie "Not found"
(defun my/package-install-refresh-on-error (orig-fun pkg &rest args)
  "Rafraîchit l'index MELPA une seule fois si le téléchargement d'un paquet échoue."
  (condition-case nil
      (apply orig-fun pkg args)
    (error
     (message "Index MELPA périmé pour %s, mise à jour automatique..." pkg)
     (package-refresh-contents)
     (apply orig-fun pkg args))))

(advice-add 'package-install :around #'my/package-install-refresh-on-error)

;; --- 2. Interface et Performance ---
(setq inhibit-startup-message t)
(tool-bar-mode -1) (menu-bar-mode -1) (scroll-bar-mode -1)
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode t)
(set-fringe-mode 10)
(setq-default line-spacing 0.1)

(use-package doom-themes :config (load-theme 'doom-one t))
(use-package doom-modeline
  :init (doom-modeline-mode 1)
  :custom
  (doom-modeline-persp-name t)
  (doom-modeline-display-default-persp-name nil))
(use-package all-the-icons :ensure t)
(use-package which-key :init (which-key-mode) :config (setq which-key-idle-delay 0.8))

;; ✅ Active la fermeture automatique des parenthèses/accolades partout
(electric-pair-mode 1)

;; ajoute une ligne indentée entre deux accolades
(global-set-key (kbd "RET") 'newline-and-indent)

;; 🧠 Inhibition intelligente (Corrigée)
(setq electric-pair-inhibit-predicate
      (lambda (c)
        (if (and (char-equal c ?<) 
                 (not (derived-mode-p 'web-mode 'html-mode))) ;; 👈 NE PAS bloquer en Web/HTML
            t 
          (electric-pair-default-inhibit c))))

;; --- 3. Développement (Core & Git) ---
(use-package magit
  :bind ("C-x g" . magit-status)) ;; Ouvre l'interface Git instantanément

;; --- vterm ---
(use-package vterm
  :ensure t
  :bind ("C-c t" . vterm) ;; Ouvre le terminal complet avec Ctrl-c t
  :config
  (setq vterm-kill-buffer-on-exit t))

(use-package projectile
  :init (projectile-mode +1)
  :bind-keymap ("C-c p" . projectile-command-map)
  :config
  (add-to-list 'projectile-globally-ignored-directories "vendor")
  (add-to-list 'projectile-globally-ignored-directories "var")
  (add-to-list 'projectile-globally-ignored-directories "node_modules")
  (add-to-list 'projectile-globally-ignored-directories ".git"))

(use-package company
  :config (global-company-mode)
  (setq company-idle-delay 0.1 company-minimum-prefix-length 1))

;; 🗂️ Espaces de travail isolés par projet + sauvegarde/restauration propre
(use-package perspective
  :ensure t
  :demand t
  :bind (("C-c w s" . my/persp-quick-save)
         ("C-c w l" . my/persp-quick-load))
  :custom
  (persp-mode-prefix-key (kbd "C-c M-p"))
  (persp-state-default-file (expand-file-name "persp-state" user-emacs-directory))
  (persp-suppress-no-prefix-key-warning t)
  (persp-show-modestring nil)
  :config
  (unless (bound-and-true-p persp-mode)
    (persp-mode 1))

  (defvar my/persp-loaded-p nil)

  (defun my/persp-save-state (&rest _)
    (when (and (bound-and-true-p persp-mode)
               (> (length (persp-names)) 0))
      (ignore-errors (persp-state-save persp-state-default-file))))

  (defun my/persp-load-state (&optional frame)
    (when (and (not my/persp-loaded-p)
               (file-exists-p persp-state-default-file))
      (with-selected-frame (or frame (selected-frame))
        (setq my/persp-loaded-p t)
        (ignore-errors (persp-state-load persp-state-default-file)))))

  ;; Commandes rapides sans confirmation du chemin dans le minibuffer
  (defun my/persp-quick-save ()
    "Sauvegarde immédiatement l'espace de travail dans persp-state."
    (interactive)
    (persp-state-save persp-state-default-file)
    (message "Espace de travail sauvegardé."))

  (defun my/persp-quick-load ()
    "Charge immédiatement l'espace de travail depuis persp-state."
    (interactive)
    (if (file-exists-p persp-state-default-file)
        (progn
          (persp-state-load persp-state-default-file)
          (message "Espace de travail restauré."))
      (message "Aucune sauvegarde trouvée (%s)." persp-state-default-file)))

  ;; Sauvegarde : fermeture complète, fermeture d'une fenêtre client, et toutes les 5 min
  (add-hook 'kill-emacs-hook #'my/persp-save-state)
  (add-hook 'delete-frame-functions #'my/persp-save-state)
  (run-with-idle-timer 300 t #'my/persp-save-state)

  ;; Restauration : au démarrage classique OU à la création de la première fenêtre client
  (if (daemonp)
      (add-hook 'after-make-frame-functions #'my/persp-load-state)
    (add-hook 'emacs-startup-hook #'my/persp-load-state)))

(use-package persp-projectile
  :ensure t
  :demand t
  :after (perspective projectile)
  :config
  (define-key projectile-command-map (kbd "p") #'projectile-persp-switch-project))

;; 📦 Package indispensable pour les snippets LSP (Flutter Widgets, etc.)
(use-package yasnippet
  :ensure t
  :config
  (yas-global-mode 1))

;; --- 4. LSP Mode (Le cerveau) ---
(use-package lsp-mode
  :init (setq lsp-keymap-prefix "C-c l")
  :hook ((php-mode . lsp-deferred)
         (php-ts-mode . lsp-deferred)
         (web-mode . lsp-deferred)
         (js-ts-mode . lsp-deferred) ;; deferred est mieux pour les perfs
         (css-mode . lsp-deferred)
         (yaml-mode . lsp-deferred))
  :config
  (setq lsp-php-server-any-version t)
  (setq read-process-output-max (* 1024 1024))
  (setq lsp-idle-delay 0.5)

  (setq lsp-file-watch-threshold 5000)

  (setq lsp-enable-indentation nil)
  (setq lsp-enable-on-type-formatting nil)

  (setq lsp-auto-guess-root t) ;; Plus de prompt "i ==> Import project root"
  (define-key lsp-mode-map (kbd "C-c l n") #'lsp-rename)
  (define-key lsp-mode-map (kbd "C-c l d") #'lsp-find-definition)
  (define-key lsp-mode-map (kbd "C-c l r") #'lsp-find-references)
  
  ;; 🎨 FORCER LSP À LIRE BLADE ET TWIG COMME DU HTML
  (add-to-list 'lsp-language-id-configuration '("\\.blade\\.php\\'" . "html"))
  ;;(add-to-list 'lsp-language-id-configuration '("\\.html\\.twig\\'" . "html"))
  ;; 🍃 Configuration de Twiggy (Serveur LSP Twig)
  (add-to-list 'lsp-language-id-configuration '("\\.html\\.twig\\'" . "twig"))
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("twiggy-language-server" "--stdio"))
                    :major-modes '(web-mode)
                    :activation-fn (lambda (file-name _mode)
                                     (and file-name (string-match-p "\\.twig\\'" file-name)))
                    :multi-root t
                    :server-id 'twiggy))

  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("symfony-lsp"))
                    :major-modes '(php-mode php-ts-mode web-mode yaml-mode)
                    :add-on? t  ;; 👈 Permet de tourner en parallèle d'Intelephense et Twiggy sans les bloquer
                    :server-id 'symfony-lsp)))

(use-package lsp-ui :hook (lsp-mode . lsp-ui-mode))

;; --- 5. Frameworks & Tailwind ---

;; Tailwind CSS (Autocomplétion des classes)
(use-package lsp-tailwindcss
  :ensure t
  :init (setq lsp-tailwindcss-add-on-mode t)
  :config
  (setq lsp-tailwindcss-major-modes '(web-mode php-mode php-ts-mode html-mode css-mode js-ts-mode)))

;; PHP Mode (Base)
(use-package php-mode :mode "\\.php\\'")

;; Optional: Quick Framework Commands
(defun my-php-framework-commands ()
  "Ajoute les raccourcis Symfony/Laravel."
  (local-set-key (kbd "C-c a") (lambda () (interactive) (compile "php artisan ")))
  (local-set-key (kbd "C-c s") (lambda () (interactive) (compile "php bin/console "))))

(add-hook 'php-mode-hook #'my-php-framework-commands)
(add-hook 'php-ts-mode-hook #'my-php-framework-commands)

;; Templates (Twig & Blade)
(use-package web-mode
  :mode ("\\.blade\\.php\\'" "\\.html\\.twig\\'" "\\.html\\'" "\\.css\\'")
  :hook (web-mode . (lambda ()
                      (setq-local web-mode-enable-auto-closing t)
                      (setq-local web-mode-enable-auto-pairing t)
                      (setq-local web-mode-tag-auto-close-style 2) ;; 👈 Ferme dès le ">"
                      (setq-local web-mode-enable-auto-indentation t)))
  :config
  (setq web-mode-engines-alist 
        '(("blade" . "\\.blade\\.php\\'")
          ("twig"  . "\\.html\\.twig\\'")))
  (setq web-mode-markup-indent-offset 2)
  (setq web-mode-enable-auto-quoting nil))

;; emmet-mode
(use-package emmet-mode
  :ensure t
  :hook (web-mode html-mode css-mode php-mode php-ts-mode))
(with-eval-after-load 'emmet-mode
  (define-key emmet-mode-keymap (kbd "TAB") 'emmet-expand-line)
  (define-key emmet-mode-keymap (kbd "<tab>") 'emmet-expand-line))

;; Composer
(use-package composer
  :ensure t
  :bind (:map php-mode-map ("C-c c c" . composer-install)))

;; Java
(require 'xml)
(use-package lsp-java
  :ensure t
  :hook ((java-mode . lsp-deferred)
         (java-ts-mode . lsp-deferred)) ;;
  :custom
  (lsp-java-java-path "/usr/lib/jvm/java-21-openjdk/bin/java")) ;;

;; prettier
(use-package apheleia
  :ensure t
  :config
  (add-to-list 'apheleia-formatters
               '(prettier-twig . ("apheleia-npx" "prettier" "--stdin-filepath" filepath)))
  (add-hook 'web-mode-hook
            (lambda ()
              (when (and buffer-file-name
                         (string-match-p "\\.twig\\'" buffer-file-name))
                (setq-local apheleia-formatter 'prettier-twig))))
  (apheleia-global-mode +1))

;; --- 7. Gestion de l'Indentation & Style Universel ---

;; 🚫 La règle d'or : Espaces au lieu de Tabulations
(setq-default indent-tabs-mode nil)
(setq-default tab-width 4)

;; 📐 Fonction de style "Moderne" (Accolades alignées verticalement)
(defun my-modern-indent-style ()
  (setq c-basic-offset 4)
  (c-set-style "java")
  (c-set-offset 'substatement-open 0)
  (c-set-offset 'inline-open 0)
  (c-set-offset 'brace-list-open 0)
  (c-set-offset 'block-open 0)
  (c-set-offset 'arglist-close 0)
  (c-set-offset 'arglist-intro '+))

;; 📐 Fonction d'indentation pour php-ts-mode (PAS un CC Mode)
(defun my-php-ts-indent-style ()
  (setq-local tab-width 4)
  (setq-local indent-tabs-mode nil))

;; 📐 Fonction d'indentation pour java-ts-mode (PAS un CC Mode)
(defun my-java-ts-indent-style ()
  (setq-local java-ts-mode-indent-offset 4)
  (setq-local tab-width 4)
  (setq-local indent-tabs-mode nil))

(add-hook 'java-ts-mode-hook #'my-java-ts-indent-style)

;; 🐘 CC Modes uniquement
(add-hook 'c-mode-common-hook #'my-modern-indent-style)
(add-hook 'php-mode-hook #'my-modern-indent-style)
(add-hook 'java-mode-hook #'my-modern-indent-style)

;; 🐘 php-ts-mode : hook séparé sans c-set-style
(add-hook 'php-ts-mode-hook #'my-php-ts-indent-style)

;; 🎨 Configuration Web & JS (2 espaces mais accolades alignées)
(setq js-indent-level 2)
(setq typescript-indent-level 2)
(setq css-indent-offset 2)

(with-eval-after-load 'web-mode
  (setq web-mode-markup-indent-offset 2)
  (setq web-mode-css-indent-offset 2)
  (setq web-mode-code-indent-offset 2))

;; These folders must be ignored by the lsp
(with-eval-after-load 'lsp-mode
  (add-to-list 'lsp-file-watch-ignored-directories "[/\\\\]vendor\\'")
  (add-to-list 'lsp-file-watch-ignored-directories "[/\\\\]var\\'")
  (add-to-list 'lsp-file-watch-ignored-directories "[/\\\\]node_modules\\'")
  (add-to-list 'lsp-file-watch-ignored-directories "[/\\\\]\\.git\\'")
  (add-to-list 'lsp-file-watch-ignored-directories "[/\\\\]cache\\'")
  (add-to-list 'lsp-file-watch-ignored-directories "[/\\\\]log\\'"))


;; 🔥 Lire .gitignore et exclure automatiquement les dossiers de LSP  👈 AJOUTE ICI
(defun my/lsp-ignore-from-gitignore ()
  "Lit le .gitignore du projet et ajoute les entrées à lsp-file-watch-ignored-directories."
  (when (and (fboundp 'projectile-project-root)
             (projectile-project-root))
    (let ((gitignore (concat (projectile-project-root) ".gitignore")))
      (when (file-exists-p gitignore)
        (with-temp-buffer
          (insert-file-contents gitignore)
          (dolist (line (split-string (buffer-string) "\n" t))
            (unless (or (string-prefix-p "#" line)
                        (string-blank-p line)
                        (string-prefix-p "!" line))
              (let* ((clean (string-trim line))
                     (pattern (concat "[/\\\\]"
                                      (regexp-quote
                                       (string-trim-right clean "/"))
                                      "\\'")))
                (add-to-list 'lsp-file-watch-ignored-directories pattern)))))))))

(add-hook 'lsp-before-initialize-hook #'my/lsp-ignore-from-gitignore)

;; 🎯 Cas particulier de Dart (2 espaces)
(use-package dart-mode
  :ensure t
  :hook (dart-mode . (lambda ()
                       (setq c-basic-offset 2)
                       (setq indent-tabs-mode nil)))
  :bind (:map dart-mode-map
              ("C-c d d" . dap-debug)          ;; 🚀 Lancer l'application Flutter
              ("C-c d r" . lsp-dart-flutter-hot-restart) ;; 🔄 Hot Restart manuel
              ("C-c d q" . dap-disconnect)))   ;; 🛑 Quitter le mode debug

;; ---------------------------------------------------------
;; 1. Configuration de DAP MODE
;; ---------------------------------------------------------
(use-package dap-mode
  :ensure t
  :after lsp-mode
  :config
  (dap-mode 1)
  (dap-ui-mode 1)         ;; Active l'interface visuelle de debug
  (dap-tooltip-mode 1))

(use-package lsp-dart
  :ensure t
  :hook (dart-mode . lsp)
  :config
  ;; C'est ici que la magie opère pour le Hot Reload au point de sauvegarde
  (setq lsp-dart-dap-flutter-hot-reload-on-save t)
  ;; ⚠️ CHANGE CE CHEMIN par le vrai chemin racine de ton Flutter trouvé à l'étape 1
  (setq lsp-dart-flutter-sdk-dir "/home/herizo/flutter")
  
  ;; Optionnel : si tu veux aussi le Hot Restart automatique (plus lourd)
  ;; (setq lsp-dart-dap-flutter-hot-restart-on-save t)
  )

;; --- 8. Tree-sitter (Emacs 29+) ---
(setq treesit-language-source-alist
      '((php        "https://github.com/tree-sitter/tree-sitter-php" "v0.23.0" "php/src")
        (phpdoc     "https://github.com/claytonrcarter/tree-sitter-phpdoc" "master" "src")
        (html       "https://github.com/tree-sitter/tree-sitter-html")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
        (css        "https://github.com/tree-sitter/tree-sitter-css")
        (java       "https://github.com/tree-sitter/tree-sitter-java"))) ;;

(setq treesit-font-lock-level 4)

;; 9. Désactiver les Lockfiles (inutiles si tu es le seul développeur sur ta machine)
(setq create-lockfiles nil)

;; 2. Centraliser les fichiers de sauvegarde (*~) dans ~/.emacs.d/backups
(setq backup-directory-alist `(("." . ,(expand-file-name "backups" user-emacs-directory))))
(setq vc-make-backup-files t)    ; Faire des backups même pour les fichiers sous Git
(setq version-control t)         ; Garder plusieurs versions des backups
(setq kept-new-versions 5)       ; Garder les 5 plus récentes
(setq kept-old-versions 2)       ; Garder les 2 plus anciennes
(setq delete-old-versions t)     ; Supprimer silencieusement le reste

;; 10. Centraliser les fichiers d'auto-sauvegarde (#*#) dans ~/.emacs.d/auto-save/
(setq auto-save-file-name-transforms `((".*" ,(expand-file-name "auto-save/" user-emacs-directory) t)))

(use-package treesit-auto
  :ensure t
  :custom (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

;; ✅ Remap sécurisé uniquement si la grammaire est disponible
(setq major-mode-remap-alist
      `((typescript-mode . typescript-ts-mode)
        (js-mode         . js-ts-mode)
        (bash-mode       . bash-ts-mode)
        ,@(when (treesit-language-available-p 'php)
            '((php-mode . php-ts-mode)))))

(provide 'init.el)

(setq frame-resize-pixelwise t)

;; À placer tout à la fin de l'init.el
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 20 1024 1024)))) ;; 2 Mo en routine
