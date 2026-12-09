#include "esp_rom_sys.h"
#include "kernel.h"
#include "tests.h"
#include "syscall.h"

// ---- tarefas de teste ----
static void test_syscalls(void) {
    esp_rom_printf("\n==== test_syscalls ====\n");
    int pid = getpid();
    esp_rom_printf("  getpid() = %d   %s\n", pid, (pid == 1) ? "[OK]" : "[FAIL]");
    long n = write(1, "write ok\n", 9);
    esp_rom_printf("  write() = %ld   %s\n", n, (n == 9) ? "[OK]" : "[FAIL]");
    yield();
    esp_rom_printf("  voltou do yield   [OK]\n");
    esp_rom_printf("  chamando exit...\n");
    exit(0);
    esp_rom_printf("  !! NAO DEVERIA APARECER\n");
}

static void preempt_task_b(void) {
    int i = 0;
    while (1) {
        esp_rom_printf("[B] %d\n", i++);
        for (volatile int d = 0; d < 3000000; d++) {}
    }
}

static void preempt_task_c(void) {
    int i = 0;
    while (1) {
        esp_rom_printf("[C] %d\n", i++);
        for (volatile int d = 0; d < 3000000; d++) {}
    }
}

void app_main(void) {
    run_all_tests();                              // pre-boot (sincrono)

    kernel_init();
    kernel_spawn("tarefa A", test_syscalls);      // pos-boot (via ecall)
    kernel_spawn("tarefa B", preempt_task_b);
    kernel_spawn("tarefa c", preempt_task_c);
    kernel_start();
}
