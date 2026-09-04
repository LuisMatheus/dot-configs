;;; init.el -*- lexical-binding: t; -*-

(setq user-full-name "matheus"
      user-mail-address "matheus@matheus.foo")

(doom! :input

       :completion
       (company +childframe)
       (vertico +icons)

       :ui
       (emoji +unicode)
       hl-todo
       modeline
       nav-flash
       ophints
       (popup +defaults)
       vc-gutter
       vi-tilde-fringe

       :editor
       (evil +everywhere)
       file-templates
       fold
       (format +all)
       multiple-cursors
       word-wrap

       :emacs
       dired
       electric
       (ibuffer +icons)
       undo
       vc

       :term
       (vterm +eos)

       :checkers
       (syntax +childframe)

       :tools
       (eval +overlay)
       lookup
       (tree-sitter +default)
       lsp

       :os
       (:if IS-LINUX (tty +osc52))

       :lang
       (emacs-lisp +tree-sitter)
       (dockerfile +tree-sitter)
       (cc +lsp +tree-sitter)
       (java +lsp +tree-sitter)
       (json +tree-sitter)
       (markdown +grip)
       (org +pretty +dragndrop)
       (python +lsp +pyright +tree-sitter)
       (sh +lsp +tree-sitter)
       (yaml +tree-sitter)

       :email
       :app
       :config
       (default +bindings +smartparens))