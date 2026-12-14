;;; 50-latex.el --- LaTeX configuration -*- lexical-binding: t; -*-
(add-hook 'tex-mode-hook
          (lambda ()
            (when (require 'tex nil t)
              ;; AUCTeX
              (require 'tex)
              (require 'latex)

              ;; LuaLaTeX + latexmk
              (add-to-list
               'TeX-command-list
               '("Latexmk"
                 "latexmk -lualatex -synctex=1 -interaction=nonstopmode -file-line-error %s"
                 TeX-run-TeX nil t
                 :help "Run latexmk with LuaLaTeX"))

              ;; デフォルトのコンパイルコマンド
              (setq TeX-command-default "Latexmk")

              ;; PDF出力を有効化
              (setq TeX-PDF-mode t)

              ;; 保存時に自動パース
              (setq TeX-auto-save t)
              (setq TeX-parse-self t)

              ;; エラー位置へのジャンプ
              (setq TeX-source-correlate-mode t)
              (setq TeX-source-correlate-method 'synctex)

              ;; PDF Viewer
              (setq TeX-view-program-selection
                    '((output-pdf "Default")))

              (provide '50-latex)
            )))

