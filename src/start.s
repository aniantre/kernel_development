@ ============================================================
@ start.s — ARM32 bare-metal startup
@ Target : ARMv7-A  (QEMU virt, Cortex-A15)
@ ============================================================

.syntax unified        @ unified ARM/Thumb syntax
.arch   armv7-a        @ target ARMv7-A
.arm                   @ 32-bit ARM encoding (not Thumb)

.section .text.start   @ own section → linker places it FIRST
.global _start
_start:

    @ ── Step 1: Supervisor mode, disable IRQ + FIQ ──────
    @ 0xD3 = 1101_0011:  mode=SVC(0x13)  I=1  F=1
    mov  r0, #0xD3
    msr  cpsr_c, r0

    @ ── Step 2: Disable MMU and caches ──────────────────
    mrc  p15, 0, r0, c1, c0, 0    @ read SCTLR
    bic  r0, r0, #(1 << 0)        @ clear MMU enable
    bic  r0, r0, #(1 << 2)        @ clear D-cache
    bic  r0, r0, #(1 << 12)       @ clear I-cache
    mcr  p15, 0, r0, c1, c0, 0    @ write SCTLR
    isb                            @ sync pipeline

    @ ── Step 3: Set up the stack pointer ─────────────────
    ldr  sp, =__stack_top

    @ ── Step 4: Clear BSS ────────────────────────────────
    ldr  r0, =__bss_start
    ldr  r1, =__bss_end
    mov  r2, #0
.bss_loop:
    cmp  r0, r1
    strlt r2, [r0], #4
    blt  .bss_loop

    @ ── Step 5: Jump to C kernel ─────────────────────────
    bl   kmain

.hang:
    wfe
    b    .hang