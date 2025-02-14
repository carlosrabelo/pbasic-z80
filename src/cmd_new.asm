; ============================================================================
; PBasic Z80 - NEW Command Execution
; ============================================================================

DO_NEW:
    call PROG_INIT
    call VAR_INIT
    xor a
    ld (MEM_RUN_FLAG), a
    ld (MEM_GOSUB_SP), a
    ld hl, 0
    ld (MEM_LINE_PTR), hl
    ld hl, MSG_OK
    call PRINT_STR
    jp REPL
