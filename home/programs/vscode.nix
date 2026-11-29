{ pkgs, ... }:

{
  programs.vscode = {
    enable = true;

    # Запрещает VS Code перезаписывать настройки и плагины изнутри GUI (чистый декларативный подход)
    # mutableExtensionsDir = false;

    profiles.default = {
      # Декларативные расширения (раскомментируйте нужные, если не используете nix4vscode)

      extensions = with pkgs.vscode-extensions; [
        jnoortheen.nix-ide
        mhutchie.git-graph

        # Python (полный стек с отладчиком и управлением окружениями)
        ms-python.python
        ms-python.vscode-pylance
        ms-python.debugpy
        ms-python.vscode-python-envs

        # Jupyter (полный стек для работы с ноутбуками и вывода графиков)
        ms-toolsai.jupyter
        ms-toolsai.jupyter-keymap
        ms-toolsai.jupyter-renderers
        ms-toolsai.vscode-jupyter-cell-tags
        ms-toolsai.vscode-jupyter-slideshow

        # Остальные инструменты
        ms-vscode.cpptools
        myriad-dreamin.tinymist
        redhat.vscode-xml
        yzhang.markdown-all-in-one
        # takumii.markdowntable
      ];

      keybindings = [
        {
          key = "ctrl+[Backquote]";
          command = "workbench.action.terminal.toggleTerminal";
        }
      ];

      userSettings = {
        # --- Редактор и визуальный минимализм ---
        "editor.fontFamily" = "'Hack', 'monospace', monospace";
        "editor.minimap.enabled" = false;
        "editor.rulers" = [ 80 ];
        "editor.renderWhitespace" = "selection";
        "editor.stickyScroll.enabled" = true;
        "editor.stickyScroll.maxLineCount" = 3;
        # "editor.cursorBlinking" = "solid";
        "editor.cursorSmoothCaretAnimation" = "on";
        "editor.bracketPairColorization.enabled" = true;
        "editor.guides.bracketPairs" = "active";
        # "editor.guides.indentation" = false;
        # "editor.occurrencesHighlight" = "off";
        # "editor.formatOnSave" = true;
        # "breadcrumbs.enabled" = false;

        # --- Интерфейс и окна ---
        "window.customTitleBarVisibility" = "auto";
        "window.titleBarStyle" = "custom";
        "window.menuBarVisibility" = "toggle";
        "window.commandCenter" = false;
        "workbench.sideBar.location" = "right";
        "workbench.activityBar.location" = "top";
        "workbench.startupEditor" = "none";
        "workbench.editor.enablePreview" = false;
        "workbench.tips.enabled" = false;
        "workbench.layoutControl.enabled" = false;

        # --- Файлы, проводник и производительность ---
        "files.trimTrailingWhitespace" = true;
        "files.insertFinalNewline" = true;
        "files.autoSave" = "onFocusChange";
        "explorer.confirmDragAndDrop" = false;
        "explorer.compactFolders" = false;
        "files.watcherExclude" = {
          "**/.git/objects/**" = true;
          "**/.git/subtree-cache/**" = true;
          "**/.zig-cache/**" = true;
          "**/zig-out/**" = true;
          "**/.venv/**" = true;
          "**/__pycache__/**" = true;
        };
        "search.exclude" = {
          "**/.zig-cache" = true;
          "**/zig-out" = true;
          "**/.venv" = true;
          "**/__pycache__" = true;
        };

        # --- Терминал ---
        "terminal.integrated.fontFamily" = "'Hack', 'monospace', monospace";
        "terminal.integrated.scrollback" = 10000;
        "terminal.integrated.enableMultiLinePasteWarning" = "never";

        # --- Git ---
        "git.enableSmartCommit" = true;
        "git.openRepositoryInParentFolders" = "always";
        "git.confirmSync" = false;
        "git.autofetch" = true;
        "git.blame.editorDecoration.enabled" = true;
        "git.ignoreLegacyWarning" = true;

        # --- Zig ---
        "zig.path" = "zig";
        "zig.zls.enabled" = "on";
        "zig.initialSetupDone" = true;

        # --- Python ---
        "python.analysis.typeCheckingMode" = "strict";
        "python.analysis.autoImportCompletions" = true;
        "python.analysis.inlayHints.functionReturnTypes" = true;
        "python.analysis.inlayHints.variableTypes" = true;

        # --- Nix ---
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nil";
        "nix.serverSettings" = {
          "nil" = {
            "formatting" = {
              "command" = [ "nixfmt" ];
            };
          };
        };

        # --- Отключение ИИ и агентов ---
        "chat.disableAIFeatures" = true;
        "chat.agent.enabled" = false;
        "chat.commandCenter.enabled" = false;
        "inlineChat.enabled" = false;
        "editor.inlineSuggest.enabled" = false;
        "github.copilot.enable" = false;
        "github.copilot.inlineSuggest.enable" = false;

        # --- Телеметрия, эксперименты и обновления (для Nix) ---
        "telemetry.telemetryLevel" = "off";
        "redhat.telemetry.enabled" = false;
        "workbench.enableExperiments" = false;
        "workbench.settings.enableNaturalLanguageSearch" = false;
        "extensions.ignoreRecommendations" = true;
        "extensions.autoCheckUpdates" = false;
        "update.mode" = "none";

        # --- Remote SSH (раскомментировать при проблемах с подключением) ---
        # "remote.SSH.showLoginTerminal" = true;
        # "remote.SSH.useLocalServer" = false;

        # --- Прочее ---
        # "html.format.wrapLineLength" = 0; # убрать автоперенос текста
        "update.showReleaseNotes" = false;
      };
    };
  };
}
