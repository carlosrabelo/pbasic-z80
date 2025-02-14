; ============================================================================
; PBasic Z80 - END Statement Execution
; ============================================================================

DO_END:
    xor a
    ld (MEM_RUN_FLAG), a
    ld (MEM_GOSUB_SP), a
    ld hl, 0
    ld (MEM_LINE_PTR), hl
    jp REPL
