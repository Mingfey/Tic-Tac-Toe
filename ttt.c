#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define CFG_FILE "CONFIG.TXT"
#define RES_FILE "MASM_RES.TXT"

typedef struct {
    int pvp_x, pvp_o, pvp_draw;
    int ai_human, ai_comp, ai_draw;
    int masm_x, masm_o, masm_draw;
} Scoreboard;

static const int WIN_LINES[8][3] = {
    {0, 1, 2}, {3, 4, 5}, {6, 7, 8}, /* Rows */
    {0, 3, 6}, {1, 4, 7}, {2, 5, 8}, /* Columns */
    {0, 4, 8}, {2, 4, 6}             /* Diagonals */
};

/* Safe integer input helper (prevents infinite loops on bad input) */
int read_int(const char *prompt) {
    char buf[64];
    int val;
    while (1) {
        printf("%s", prompt);
        if (!fgets(buf, sizeof(buf), stdin)) {
            return -1;
        }
        if (sscanf(buf, "%d", &val) == 1) {
            return val;
        }
        printf("[!] Please enter a valid number.\n");
    }
}

void init_board(char board[9]) {
    for (int i = 0; i < 9; i++) {
        board[i] = (char)('1' + i);
    }
}

int is_empty(char cell) {
    return (cell != 'X' && cell != 'O');
}

void print_board(const char board[9]) {
    printf("\n");
    for (int r = 0; r < 3; r++) {
        int i = r * 3;
        printf(" %c | %c | %c\n", board[i], board[i + 1], board[i + 2]);
        if (r < 2) {
            printf("---+---+---\n");
        }
    }
    printf("\n");
}

char check_winner(const char board[9]) {
    for (int i = 0; i < 8; i++) {
        int a = WIN_LINES[i][0];
        int b = WIN_LINES[i][1];
        int c = WIN_LINES[i][2];
        if (board[a] == board[b] && board[b] == board[c]) {
            return board[a];
        }
    }
    return '\0';
}

int get_human_move(const char board[9], char mark) {
    while (1) {
        char prompt[64];
        snprintf(prompt, sizeof(prompt), "Player %c, choose cell (1-9): ", mark);
        int cell = read_int(prompt);
        if (cell < 1 || cell > 9) {
            printf("[!] Out of range. Choose a number between 1 and 9.\n");
        } else if (!is_empty(board[cell - 1])) {
            printf("[!] Cell %d is already taken. Try again.\n", cell);
        } else {
            return cell - 1;
        }
    }
}

/* Looks for 2 marks + 1 empty cell on any win line */
int find_line_move(const char board[9], char mark) {
    for (int i = 0; i < 8; i++) {
        int mark_count = 0;
        int empty_idx = -1;
        for (int j = 0; j < 3; j++) {
            int idx = WIN_LINES[i][j];
            if (board[idx] == mark) {
                mark_count++;
            } else if (is_empty(board[idx])) {
                empty_idx = idx;
            }
        }
        if (mark_count == 2 && empty_idx != -1) {
            return empty_idx;
        }
    }
    return -1;
}

/* Rule-based Computer AI: Win -> Block -> Centre -> Corner -> Side */
int get_computer_move(const char board[9], char ai, char human, const char **rule_name) {
    int move;

    /* 1. Win */
    move = find_line_move(board, ai);
    if (move != -1) {
        *rule_name = "WIN";
        return move;
    }

    /* 2. Block */
    move = find_line_move(board, human);
    if (move != -1) {
        *rule_name = "BLOCK";
        return move;
    }

    /* 3. Centre */
    if (is_empty(board[4])) {
        *rule_name = "CENTRE";
        return 4;
    }

    /* 4. Corner */
    const int corners[4] = {0, 2, 6, 8};
    for (int i = 0; i < 4; i++) {
        if (is_empty(board[corners[i]])) {
            *rule_name = "CORNER";
            return corners[i];
        }
    }

    /* 5. Side */
    const int sides[4] = {1, 3, 5, 7};
    for (int i = 0; i < 4; i++) {
        if (is_empty(board[sides[i]])) {
            *rule_name = "SIDE";
            return sides[i];
        }
    }

    return -1;
}

void play_two_player(Scoreboard *sb) {
    char board[9];
    init_board(board);
    char current = 'X';
    int moves = 0;

    printf("\n--- TWO-PLAYER MODE (C) ---\n");
    while (moves < 9) {
        print_board(board);
        int pos = get_human_move(board, current);
        board[pos] = current;
        moves++;

        char win = check_winner(board);
        if (win != '\0') {
            print_board(board);
            printf(">>> Player %c WINS! <<<\n", win);
            if (win == 'X') sb->pvp_x++;
            else sb->pvp_o++;
            return;
        }
        current = (current == 'X') ? 'O' : 'X';
    }

    print_board(board);
    printf(">>> Match ended in a DRAW! <<<\n");
    sb->pvp_draw++;
}

void play_vs_computer(Scoreboard *sb) {
    char board[9];
    init_board(board);

    printf("\n--- VS COMPUTER MODE (Rule-Based AI) ---\n");
    printf("1. You play first (X)\n");
    printf("2. Computer plays first (X)\n");
    int choice = read_int("Choose turn order (1 or 2): ");

    char human = (choice == 2) ? 'O' : 'X';
    char ai    = (choice == 2) ? 'X' : 'O';
    char current = 'X';
    int moves = 0;

    printf("You are '%c' | Computer is '%c'\n", human, ai);

    while (moves < 9) {
        print_board(board);
        int pos;
        if (current == human) {
            pos = get_human_move(board, human);
        } else {
            const char *rule = "";
            pos = get_computer_move(board, ai, human, &rule);
            printf("Computer (%c) chooses cell %d [Rule: %s]\n", ai, pos + 1, rule);
        }

        board[pos] = current;
        moves++;

        char win = check_winner(board);
        if (win != '\0') {
            print_board(board);
            if (win == human) {
                printf(">>> You WIN against the Computer! <<<\n");
                sb->ai_human++;
            } else {
                printf(">>> Computer WINS! <<<\n");
                sb->ai_comp++;
            }
            return;
        }
        current = (current == 'X') ? 'O' : 'X';
    }

    print_board(board);
    printf(">>> Match ended in a DRAW! <<<\n");
    sb->ai_draw++;
}

int import_masm_result(Scoreboard *sb) {
    FILE *fp = fopen(RES_FILE, "rb");
    if (!fp) {
        printf("[!] %s not found. Run TTT.EXE in DOSBox first.\n", RES_FILE);
        return 0;
    }

    char data[10];
    size_t n = fread(data, 1, 10, fp);
    fclose(fp);

    if (n < 10) {
        printf("[!] %s is incomplete or corrupted.\n", RES_FILE);
        return 0;
    }

    char winner = data[0];
    char board[9];
    memcpy(board, &data[1], 9);

    printf("\n--- IMPORTED 8086 MASM MATCH RESULT ---\n");
    print_board(board);

    if (winner == 'X') {
        printf("8086 MASM Winner: Player X (added to scoreboard)\n");
        sb->masm_x++;
    } else if (winner == 'O') {
        printf("8086 MASM Winner: Player O (added to scoreboard)\n");
        sb->masm_o++;
    } else if (winner == 'D') {
        printf("8086 MASM Result: DRAW (added to scoreboard)\n");
        sb->masm_draw++;
    } else {
        printf("[!] Unknown result byte '%c' in %s.\n", winner, RES_FILE);
        return 0;
    }

    /* Remove processed file so the same match isn't imported twice */
    remove(RES_FILE);
    return 1;
}

void play_masm_integrated(Scoreboard *sb) {
    printf("\n--- 8086 MASM INTEGRATED 2-PLAYER MODE ---\n");
    printf("Who should move first in DOSBox?\n");
    printf("1. Player X\n");
    printf("2. Player O\n");
    int first = read_int("Choice (1 or 2): ");
    char start_char = (first == 2) ? 'O' : 'X';

    FILE *fp = fopen(CFG_FILE, "wb");
    if (!fp) {
        printf("[!] Error creating %s.\n", CFG_FILE);
        return;
    }
    fputc(start_char, fp);
    fclose(fp);

    /* Clear any stale result file before the new MASM match */
    remove(RES_FILE);

    printf("\n[1] Exported starting player '%c' to %s.\n", start_char, CFG_FILE);
    printf("[2] Switch to DOSBox and run:  TTT.EXE\n");
    printf("[3] Once the MASM match ends, press ENTER here to sync the result...");

    char pause[16];
    fgets(pause, sizeof(pause), stdin);

    import_masm_result(sb);
}

void print_scoreboard(const Scoreboard *sb) {
    int tot_p1 = sb->pvp_x + sb->ai_human + sb->masm_x;
    int tot_p2 = sb->pvp_o + sb->ai_comp + sb->masm_o;
    int tot_dr = sb->pvp_draw + sb->ai_draw + sb->masm_draw;
    int total  = tot_p1 + tot_p2 + tot_dr;

    printf("\n================ SERIES SCOREBOARD ================\n");
    printf("%-22s | %-8s | %-8s | %-5s\n", "Mode", "X / You", "O / CPU", "Draws");
    printf("-----------------------+----------+----------+------\n");
    printf("%-22s | %-8d | %-8d | %-5d\n", "C Two-Player", sb->pvp_x, sb->pvp_o, sb->pvp_draw);
    printf("%-22s | %-8d | %-8d | %-5d\n", "C vs Computer (AI)", sb->ai_human, sb->ai_comp, sb->ai_draw);
    printf("%-22s | %-8d | %-8d | %-5d\n", "8086 MASM (DOSBox)", sb->masm_x, sb->masm_o, sb->masm_draw);
    printf("-----------------------+----------+----------+------\n");
    printf("%-22s | %-8d | %-8d | %-5d\n", "TOTAL", tot_p1, tot_p2, tot_dr);
    printf("Total Matches Played: %d\n", total);
    printf("===================================================\n");
}

int main(void) {
    Scoreboard sb = {0};

    while (1) {
        printf("\n========================================\n");
        printf("  TIC-TAC-TOE (Integrated C + 8086 MASM)\n");
        printf("========================================\n");
        printf("1. Play Two-Player (C)\n");
        printf("2. Play vs Computer (Rule-Based AI)\n");
        printf("3. Play Two-Player in 8086 MASM (DOSBox Bridge)\n");
        printf("4. Import Standalone MASM Result (%s)\n", RES_FILE);
        printf("5. View Series Scoreboard\n");
        printf("6. Reset Scoreboard\n");
        printf("0. Exit\n");

        int choice = read_int("Select option: ");
        switch (choice) {
            case 1:
                play_two_player(&sb);
                break;
            case 2:
                play_vs_computer(&sb);
                break;
            case 3:
                play_masm_integrated(&sb);
                break;
            case 4:
                import_masm_result(&sb);
                break;
            case 5:
                print_scoreboard(&sb);
                break;
            case 6:
                memset(&sb, 0, sizeof(sb));
                printf("Scoreboard reset to zero.\n");
                break;
            case 0:
                print_scoreboard(&sb);
                printf("Goodbye!\n");
                return 0;
            default:
                printf("[!] Invalid menu option.\n");
        }
    }
}