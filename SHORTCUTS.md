# EMACS

# EndeavourOS

### 🔍 Searching & 📂 Opening Files

* **`C-x C-f`** (`find-file`): Open or create a file (Native Emacs).
* **`C-c p f`** (`projectile-find-file`): Search for a file by name across your entire project.
* **`C-c p p`** (`projectile-persp-switch-project`): **Switch Project** (Opens or switches to an isolated workspace per project — Laravel, Symfony, etc.).
* **`C-c p b`** (`projectile-switch-to-buffer`): **Switch Buffer** (Lists only open files in the current project).
* **`C-c p d`** (`projectile-find-dir`): Browse folders in the project root (automatically ignores `vendor`, `var`, `node_modules`, `.git`).
* **`C-c p D`** (`projectile-dired`): Open the native file manager (Dired) at the project root.
* **`C-c p s g`** (`projectile-grep`): Search text across the entire project.
* **`C-x C-s`** (`save-buffer`): **Save** the current file.
* **`C-x C-w`** (`write-file`): **Save As** (Save the current file under a new name).
* **`C-x s`** (`save-some-buffers`): **Save All** (Prompts `y`/`n`/`!` for every open file with unsaved changes).
* **`C-x C-+`** (`text-scale-adjust`): Zoom in.
* **`C-x C--`** (`text-scale-adjust`): Zoom out.

### 💾 Workspace & Session (Perspective)

* **`C-c w s`** (`my/persp-quick-save`): **Save** your current workspace layout (open files and window splits) immediately.
* **`C-c w l`** (`my/persp-quick-load`): **Load** the last saved workspace layout at any time.
* **`C-c M-p`** (`persp-key-map`): Open the full workspace management menu (`s` to switch, `k` to kill a workspace).

### 🛠️ Window Split & Terminal

* **`C-x 2`** (`split-window-below`): **Split horizontally**.
* **`C-x 3`** (`split-window-right`): **Split vertically**.
* **`C-x o`** (`other-window`): Move cursor to another window.
* **`C-x 0`** (`delete-window`): Close the current window.
* **`C-x 1`** (`delete-other-windows`): Close all other windows except the current one.
* **`C-c t`** (`vterm`): Open the integrated terminal.

### 📁 File Management (Dired)

* **`C-x d`** (`dired`): Open Dired file manager (`n` and `p` to navigate).
* **`C-x d` + `+`** (`dired-create-directory`): Create a new folder (open Dired, press `+`, type folder name and press `RET`).
* **`C-x d` + `Shift + R`** (`dired-do-rename`): Rename or move the file under the cursor (specify new name/path and press `RET`).
* **`C-x d` + `Shift + C`** (`dired-do-copy`): Duplicate the file under the cursor.
* **`C-x d` + `d` + `x`**: Mark file for deletion (`d`), then confirm deletion (`x`).

### 🎯 Selecting & ❌ Deleting Lines

* **`C-SPC` + `C-n` / `C-p`**: **Select text** (set mark with `C-SPC`, move cursor to highlight).
* **`C-g`**: Cancel selection or abort command.
* **`C-x h`**: Select the entire buffer/file.
* **`C-k`**: Delete from the cursor position to the end of the line.
* **`C-S-Backspace`**: **Kill whole line**, regardless of cursor position (`Ctrl+Shift+Backspace`).
* **`C-a C-o`**: Insert line above (stay on current line).
* **`C-p C-e`**: Insert line above (move cursor to it).
* **`C-/`** (`undo`): **Undo** last edit (press `C-g` then `C-/` to **Redo**).
* **`C-e`**: Move cursor to the end of the line.
* **`C-x C-;`** (`comment-line`): Toggle comment on the current line (or selection) and move to the next line.
* **`M-;`** (`comment-dwim`): Comment or uncomment selected region.

### 📋 Copy & Paste (Kill Ring)

* **`M-w`**: **Copy** the selection.
* **`C-w`**: **Cut** the selection.
* **`C-y`**: **Paste** (Yank).
* **`M-y`**: **Paste History** (Use immediately after `C-y` to cycle through previous copies).

### 🚀 Fast Navigation & Search

* **`M-<`** / **`M->`**: Jump to the very beginning (`M-<`) or end (`M->`) of the file.
* **`M-g M-g`**: Jump to an absolute line number.
* **`C-u [num] C-n/p`**: Relative jump (e.g., `C-u 10 C-n` to move 10 lines down).
* **`C-s`**: **Search forward** in the current file (press `C-s` again for next match, `RET` to finish, `C-g` to cancel).
* **`C-r`**: **Search backward** in the current file.
* **`M-%`** (`query-replace`): Find and replace text in the current file (`y` replace, `n` skip, `!` replace all).

### 🐘 PHP & Frameworks (Custom Shortcuts)

* **`C-c a`**: Run **PHP Artisan** (Laravel).
* **`C-c s`**: Run **PHP bin/console** (Symfony).
* **`C-c c c`**: Run **Composer Install** via the `composer` package.

### 🪄 Code Intelligence (LSP)

* **`C-c l d`** (`lsp-find-definition`): **Go to Definition**. Jump directly to the source of the class or method under the cursor.
* **`C-c l r`** (`lsp-find-references`): **Find References**. List all usages across the project.
* **`C-c l n`** (`lsp-rename`): **Rename**. Safely rename a variable, class, or method across the entire project (follow with `C-x s` + `!` to save all modified files).
* **`C-c l a a`** (`lsp-execute-code-action`): **Quick Fix / Code Action**. Auto-import missing namespaces or fix errors.
* **`C-c l = =`** (`lsp-format-buffer`): Reformat the entire file via LSP.
* **`M-x lsp-workspace-restart`**: Restart the active LSP server.

### 🌿 Git (Magit)

* **`C-x g`** (`magit-status`): Open the **Magit** status interface.
* **`s`** (within Magit): Stage the file or change under the cursor.
* **`c c`** (within Magit): Create a commit.
* **`P p`** (within Magit): Push changes to the remote server.

### 🛠️ Projectile Project List

* **`M-x projectile-add-known-project`**: Add a folder to the list of known projects.

## 🎹 Tableau Récapitulatif Flutter / Dart (DAP)

| Combinaison | Commande Emacs | Action | Usage recommandé |
| :--- | :--- | :--- | :--- |
| **`C-c d d`** | `dap-debug` | **🚀 Lancer l'application** | Au démarrage du dev, pour compiler et lancer l'app sur l'émulateur/appareil sélectionné. |
| **`C-c d r`** | `lsp-dart-flutter-hot-restart` | **🔄 Hot Restart manuel** | Lorsque les modifications touchent à l'état global, au `main()`, ou aux constructeurs lourds. |
| **`C-c d q`** | `dap-disconnect` | **🛑 Quitter le mode debug** | En fin de session pour arrêter proprement l'application et libérer les ressources système. |
