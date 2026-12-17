.MODEL SMALL
.STACK 100H

.DATA
    ; --- File Bridge Names (null-terminated for DOS INT 21h) ---
    CFG_FILE    DB 'CONFIG.TXT', 0
    RES_FILE    DB 'MASM_RES.TXT', 0
    CFG_BUF     DB 'X'

    ; --- Keep WINNER and BOARD contiguous (10 bytes total for file export) ---
    WINNER      DB 'D'
    BOARD       DB '1','2','3','4','5','6','7','8','9'

    ; --- Game State ---
    CUR_PLAYER  DB 'X'
    MOVES       DB 0

    ; --- 8 Winning Triplets: 3 Rows, 3 Columns, 2 Diagonals ---
    WIN_LINES   DB 0,1,2
                DB 3,4,5
                DB 6,7,8
                DB 0,3,6
                DB 1,4,7
                DB 2,5,8
                DB 0,4,8
                DB 2,4,6

    ; --- UI Strings ($-terminated for INT 21h AH=09h) ---
    NL          DB 0DH, 0AH, '$'
    HEADER      DB 0DH, 0AH, '=== 8086 MASM TIC-TAC-TOE (2-PLAYER) ===', 0DH, 0AH, '$'
    SEP_COL     DB ' | $'
    SEP_ROW     DB '---+---+---', 0DH, 0AH, '$'
    PROMPT1     DB 0DH, 0AH, 'Player $'
    PROMPT2     DB ', choose cell (1-9): $'
    ERR_RANGE   DB 0DH, 0AH, '[!] Invalid key. Press a digit from 1 to 9.', 0DH, 0AH, '$'
    ERR_TAKEN   DB 0DH, 0AH, '[!] Cell already occupied. Pick another.', 0DH, 0AH, '$'
    MSG_WIN1    DB 0DH, 0AH, '>>> Player $'
    MSG_WIN2    DB ' WINS the match! <<<', 0DH, 0AH, '$'
    MSG_DRAW    DB 0DH, 0AH, '>>> Match ended in a DRAW! <<<', 0DH, 0AH, '$'
    MSG_SAVED   DB 'Result synced to MASM_RES.TXT for C program.', 0DH, 0AH, '$'
    MSG_EXIT    DB 'Press any key to exit...$'

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; Load starting player from CONFIG.TXT if created by C program
    CALL LOAD_CONFIG

    LEA DX, HEADER
    MOV AH, 09H
    INT 21H

GAME_LOOP:
    CALL DRAW_BOARD

    ; Prompt current player
    LEA DX, PROMPT1
    MOV AH, 09H
    INT 21H

    MOV DL, CUR_PLAYER
    MOV AH, 02H
    INT 21H

    LEA DX, PROMPT2
    MOV AH, 09H
    INT 21H

    ; Read single character with echo
    MOV AH, 01H
    INT 21H

    ; Validate '1'..'9'
    CMP AL, '1'
    JB BAD_RANGE
    CMP AL, '9'
    JA BAD_RANGE

    ; Convert ASCII '1'..'9' to index 0..8
    SUB AL, '1'
    XOR BH, BH
    MOV BL, AL

    ; Check if cell is already taken
    CMP BOARD[BX], 'X'
    JE CELL_OCCUPIED
    CMP BOARD[BX], 'O'
    JE CELL_OCCUPIED

    ; Place mark on 3x3 byte array
    MOV AL, CUR_PLAYER
    MOV BOARD[BX], AL
    INC MOVES

    ; Check rows, columns, and diagonals
    CALL CHECK_WIN
    CMP AL, 1
    JE GAME_WON

    ; Check for draw (9 moves filled)
    CMP MOVES, 9
    JE GAME_DRAW

    ; Switch player X <-> O
    CMP CUR_PLAYER, 'X'
    JNE SET_TO_X
    MOV CUR_PLAYER, 'O'
    JMP GAME_LOOP
SET_TO_X:
    MOV CUR_PLAYER, 'X'
    JMP GAME_LOOP

BAD_RANGE:
    LEA DX, ERR_RANGE
    MOV AH, 09H
    INT 21H
    JMP GAME_LOOP

CELL_OCCUPIED:
    LEA DX, ERR_TAKEN
    MOV AH, 09H
    INT 21H
    JMP GAME_LOOP

GAME_WON:
    CALL DRAW_BOARD
    MOV AL, CUR_PLAYER
    MOV WINNER, AL

    LEA DX, MSG_WIN1
    MOV AH, 09H
    INT 21H

    MOV DL, CUR_PLAYER
    MOV AH, 02H
    INT 21H

    LEA DX, MSG_WIN2
    MOV AH, 09H
    INT 21H
    JMP FINISH_GAME

GAME_DRAW:
    CALL DRAW_BOARD
    MOV WINNER, 'D'

    LEA DX, MSG_DRAW
    MOV AH, 09H
    INT 21H

FINISH_GAME:
    CALL SAVE_RESULT

    LEA DX, MSG_EXIT
    MOV AH, 09H
    INT 21H

    ; Wait for a keypress so final board stays visible
    MOV AH, 08H
    INT 21H

    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =========================================================
; DRAW_BOARD: Displays the 3x3 byte array as a grid
; =========================================================
DRAW_BOARD PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH SI

    LEA DX, NL
    MOV AH, 09H
    INT 21H

    XOR SI, SI
    MOV CX, 3

ROW_LOOP:
    ; Leading space
    MOV DL, ' '
    MOV AH, 02H
    INT 21H

    ; Column 0
    MOV DL, BOARD[SI]
    MOV AH, 02H
    INT 21H

    LEA DX, SEP_COL
    MOV AH, 09H
    INT 21H

    ; Column 1
    MOV DL, BOARD[SI+1]
    MOV AH, 02H
    INT 21H

    LEA DX, SEP_COL
    MOV AH, 09H
    INT 21H

    ; Column 2
    MOV DL, BOARD[SI+2]
    MOV AH, 02H
    INT 21H

    LEA DX, NL
    MOV AH, 09H
    INT 21H

    ADD SI, 3
    CMP CX, 1
    JE SKIP_DIVIDER

    LEA DX, SEP_ROW
    MOV AH, 09H
    INT 21H

SKIP_DIVIDER:
    LOOP ROW_LOOP

    POP SI
    POP DX
    POP CX
    POP AX
    RET
DRAW_BOARD ENDP

; =========================================================
; CHECK_WIN: Checks all 8 win lines (rows, cols, diagonals)
; Returns: AL = 1 if win found, AL = 0 otherwise
; =========================================================
CHECK_WIN PROC
    PUSH BX
    PUSH CX
    PUSH SI

    LEA SI, WIN_LINES
    MOV CX, 8

CHECK_LOOP:
    XOR BH, BH
    MOV BL, [SI]
    MOV AL, BOARD[BX]       ; Cell 1 of triplet

    MOV BL, [SI+1]
    CMP AL, BOARD[BX]       ; Compare with Cell 2
    JNE NEXT_LINE

    MOV BL, [SI+2]
    CMP AL, BOARD[BX]       ; Compare with Cell 3
    JNE NEXT_LINE

    ; All 3 cells match (initial cells '1'..'9' are unique,
    ; so 3 matching bytes must be 'X' or 'O')
    MOV AL, 1
    JMP CHECK_DONE

NEXT_LINE:
    ADD SI, 3
    LOOP CHECK_LOOP
    MOV AL, 0

CHECK_DONE:
    POP SI
    POP CX
    POP BX
    RET
CHECK_WIN ENDP

; =========================================================
; LOAD_CONFIG: Reads 1-byte starting player from CONFIG.TXT
; Defaults to 'X' if file does not exist
; =========================================================
LOAD_CONFIG PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV AH, 3DH             ; DOS Open File
    MOV AL, 00H             ; Read-only
    LEA DX, CFG_FILE
    INT 21H
    JC CFG_DONE             ; File missing -> keep default 'X'

    MOV BX, AX              ; File handle
    MOV AH, 3FH             ; DOS Read File
    MOV CX, 1               ; Read 1 byte
    LEA DX, CFG_BUF
    INT 21H

    MOV AH, 3EH             ; DOS Close File
    INT 21H

    CMP CFG_BUF, 'O'
    JE USE_O
    CMP CFG_BUF, 'o'
    JNE CFG_DONE
USE_O:
    MOV CUR_PLAYER, 'O'

CFG_DONE:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
LOAD_CONFIG ENDP

; =========================================================
; SAVE_RESULT: Writes 10 bytes (WINNER + 9-byte BOARD)
; to MASM_RES.TXT for the C scoreboard
; =========================================================
SAVE_RESULT PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX

    MOV AH, 3CH             ; DOS Create/Truncate File
    XOR CX, CX              ; Normal attribute
    LEA DX, RES_FILE
    INT 21H
    JC SAVE_DONE

    MOV BX, AX              ; File handle
    MOV AH, 40H             ; DOS Write File
    MOV CX, 10              ; 1 byte WINNER + 9 bytes BOARD
    LEA DX, WINNER
    INT 21H

    MOV AH, 3EH             ; DOS Close File
    INT 21H

    LEA DX, MSG_SAVED
    MOV AH, 09H
    INT 21H

SAVE_DONE:
    POP DX
    POP CX
    POP BX
    POP AX
    RET
SAVE_RESULT ENDP

END MAIN