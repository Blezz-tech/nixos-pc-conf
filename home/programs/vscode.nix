{
  programs.vscode = {
    enable = true;
    profiles.default = {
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
        # "editor.guides.indentation" = false;
        # "editor.occurrencesHighlight" = "off";
        # "editor.formatOnSave" = true;
        # "breadcrumbs.enabled" = false;

        # --- Интерфейс и окна ---
        "window.customTitleBarVisibility" = "auto";
        "window.titleBarStyle" = "custom";
        "workbench.sideBar.location" = "right";
        "workbench.activityBar.location" = "top";
        "workbench.startupEditor" = "none";
        "workbench.editor.enablePreview" = false;
        "workbench.tips.enabled" = false;

        # --- Файлы и проводник ---
        "files.trimTrailingWhitespace" = true;
        "files.insertFinalNewline" = true;
        "files.autoSave" = "onFocusChange";
        "explorer.confirmDragAndDrop" = false;
        "explorer.compactFolders" = false;

        # --- Терминал ---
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
        # https://visualstudio.com
        # "remote.SSH.showLoginTerminal" = true;
        # "remote.SSH.useLocalServer" = false;

        # --- Прочее ---
        # "html.format.wrapLineLength" = 0; # убрать автоперенос текста
      };
    };
  };
}
