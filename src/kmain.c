/*"cmt">
 * kmain.c — Minimal ARM32 kernel entry
 * Uses QEMU semihosting for output(no UART driver yet)
 * Semihosting: ARM BKPT 0xAB traps to QEMU host for I/O
 */

/*
 * kmain.c — Volume 1, corrected semihosting
 */
#define SYS_WRITE0  0x04
//int g_test_var;
static void semi_puts(const char *s) {
    register int r0 __asm__("r0") = SYS_WRITE0;
    register const char *r1 __asm__("r1") = s;

    __asm__ volatile(
        "svc 0x123456"
        : "+r"(r0)
        : "r"(r1)
        : "memory"
    );
}

void kmain(void) {
    semi_puts("\r\n");
    semi_puts("╔════════════════════════════════════╗\r\n");
    semi_puts("║  Kernel Bootcamp — Volume 1        ║\r\n");
    semi_puts("║  ARM32 bare-metal: ALIVE!          ║\r\n");
    semi_puts("╚════════════════════════════════════╝\r\n");
    semi_puts("\r\nCPU: ARMv7-A (Cortex-A15 via QEMU)\r\n");
    semi_puts(">>> Kernel halting. See you in Volume 2.\r\n");

    while (1) {
        __asm__ volatile ("wfe");
    }
}