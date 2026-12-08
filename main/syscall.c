#include "syscall.h"
#include "pcb.h"
#include "esp_rom_sys.h"
#include "round_robin.h"

// Constantes que definem o fd.
// 1 -> saida padrao (console)
// 2 _> saida de erro (console)
#define STDOUT_FILENO 1
#define STDERR_FILENO 2

// o kernel precisa expor quem esta rodando agora.
// (o current_task vai virar isso quando a gente modularizar o kernel)
extern pcb_t *kernel_current(void);

// É necessário alterar o trap.S quando se chama syscalls como yield e exit
// Essa flag serve para facilitar, caso haja adicao de mais syscalls como wait e sleep
volatile int syscall_need_resched = 0;

// a implementacao do getpid: so le um dado do kernel e devolve
static long sys_getpid(void) {
    if (kernel_current() == NULL) return -1;
    return kernel_current()->pid;
}

static long sys_write(int fd, const char *buf, size_t len) {
    if (fd != STDOUT_FILENO && fd != STDERR_FILENO) {
        return -1;
    }

    if (buf == NULL && len > 0) {
        return -1;
    }

    if (len == 0) {
        return 0;
    }

    for (size_t i = 0; i < len; i++) {
        esp_rom_output_to_channels(buf[i]);
    }

    return (long)len;
} 

static long sys_exit(int status) {
    pcb_t *cur = kernel_current();
    if (cur == NULL) return -1;

    cur->state = DEAD;
    rr_remove(cur->pid);

    syscall_need_resched = 1;

    (void)status;
    return 0;
}

static long sys_yield(void) {
    pcb_t *cur = kernel_current();
    if (cur == NULL) return -1;

    cur->state = READY;

    syscall_need_resched = 1;
    return 0;
}

// o dispatcher: recebe o numero + args e executa oq tem que executar
long syscall_handler(uint32_t num,
                    uint32_t arg0, uint32_t arg1, uint32_t arg2,
                    uint32_t arg3, uint32_t arg4, uint32_t arg5) {
    (void)arg3;
    (void)arg4;
    (void)arg5;

    syscall_need_resched = 0;

    switch (num) {
        case SYS_GETPID: return sys_getpid();
        case SYS_WRITE:  return sys_write((int)arg0, (const char *)(uintptr_t)arg1, (size_t)arg2);
        case SYS_EXIT: return sys_exit((int)arg0);
        case SYS_YIELD: return sys_yield();
        default:         return -1;   // desconhecida
    }
}                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                             