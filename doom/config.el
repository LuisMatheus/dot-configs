;;; config.el -*- lexical-binding: t; -*-

(setq user-full-name "matheus")

(setq doom-theme 'doom-gruvbox)

(setq display-line-numbers-type t)

(setq org-directory "~/org/")

(map! :leader
      (:prefix-map ("a" . "applications")))