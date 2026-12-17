# Tic-Tac-Toe (Integrated C + 8086 MASM)

**[▶ Play Live Web Version (GitHub Pages)](https://mingfey.github.io/Tic-Tac-Toe/)**

An integrated Tic-Tac-Toe project combining a **C** application (Two-Player mode, Rule-Based Computer AI, and unified Series Scoreboard), a **16-bit 8086 MASM** assembly module running in **DOSBox** bridged via DOS file I/O, and an interactive **HTML/CSS/JS** web simulator hosted on GitHub Pages.

## Features

- **C Module (`ttt.c`)**
  - **Two-Player Mode:** Turn-based 3×3 board with strict bounds and occupied-cell validation.
  - **Rule-Based Computer AI:** Evaluates moves strictly by priority (`WIN` → `BLOCK` → `CENTRE` → `CORNER` → `SIDE`) and logs the active decision rule on every turn.
  - **Unified Series Scoreboard:** Tracks wins and draws across C Two-Player, C vs Computer, and 8086 MASM matches.
- **8086 MASM Module (`TTT.ASM`)**
  - Two-player game on a 9-byte array (`'1'`–`'9'`) using single-keystroke input (`INT 21h / AH=01h`).
  - Win detection across all 8 winning triplets (3 rows, 3 columns, 2 diagonals) and draw detection at 9 moves.
  - Standalone and integrated execution via DOS file interrupts (`AH=3Dh`, `3Fh`, `3Ch`, `40h`, `3Eh`).
- **Interactive Web Simulator (`index.html`)**
  - Playable directly in the browser with no setup required via GitHub Pages.
  - Mirrors all three modes (`C Two-Player`, `C vs Computer AI`, and `8086 MASM DOSBox Bridge`) with a live terminal log, AI rule priority pipeline visualizer, 8086 file-bridge inspector, and persistent Series Scoreboard (`localStorage`).
- **Automated Launcher (`run_ttt.bat`)**
  - Auto-detects `w64devkit`, `DOSBox`, and 8086 MASM tools, compiles `ttt.c`, launches DOSBox to assemble/link `TTT.ASM`, and starts the integrated C interface.

## How the C ↔ 8086 MASM Bridge Works

1. Selecting **Option 3** in `ttt.exe` writes the starting player (`X` or `O`) to `CONFIG.TXT`.
2. Running `TTT.EXE` in DOSBox reads `CONFIG.TXT` (defaulting to `X` if run standalone), plays the match, and exports a 10-byte result (`WINNER` + 9-byte `BOARD`) to `MASM_RES.TXT`.
3. Pressing **Enter** in `ttt.exe` imports `MASM_RES.TXT`, displays the final 8086 board, and updates the unified Series Scoreboard.

## Prerequisites (Local Execution)

- **w64devkit** (`gcc`) for compiling `ttt.c`
- **DOSBox** (`0.74` / `0.74-3`)
- **8086 MASM Tools** (`MASM.EXE` and `LINK.EXE`)

## Quick Start

### Option 1: Play Online (No Installation)
Open the live web version directly in your browser: **[https://mingfey.github.io/Tic-Tac-Toe/](https://mingfey.github.io/Tic-Tac-Toe/)**

### Option 2: Automated Local Launcher (Recommended)
Double-click `run_ttt.bat`. If any tool is in a custom directory, edit lines 9–11 (`W64_BIN`, `DOSBOX_EXE`, `MASM_DIR`) inside the batch script.

### Option 3: Manual Local Build

**1. Compile C in `w64devkit`:**
```sh
gcc ttt.c -o ttt.exe -Wall -Wextra
./ttt.exe
```

**2. Assemble & Link MASM in `DOSBox`:**
```dos
mount c c:\TTT_PROJECT
mount d c:\MASM
path=%PATH%;D:\
c:
masm TTT.ASM;
link TTT.OBJ;
TTT
```

## Screenshots

### Live Web Simulator (GitHub Pages)
![Web Simulator](sc.png)

### Menu & Rule-Based AI Opening (`CENTRE`)
![AI Start](1000058725.jpg)

## Documentation

Full academic report covering architecture, algorithms, source code, and test cases: [`Tic_Tac_Toe_Project_Report.pdf`](Tic_Tac_Toe_Project_Report.pdf).
