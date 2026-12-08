#ifndef SYSCALL_H
#define SYSCALL_H

#include <stddef.h>   // size_t

// Contrato das syscalls do KernelLab
// Incluido pelos wrappers (lado do programa) e pelo dispatcher (lado do kernel).

enum {
    SYS_INVALID = 0,   // reservado: numero invalido / "nenhuma"
    SYS_GETPID  = 1,
    SYS_WRITE   = 2,
    SYS_EXIT    = 3,
    SYS_YIELD   = 4,

    SYS_COUNT          // SEMPRE por ultimo: vale a quantidade total
};

int  getpid(void);
long write(int fd, const char *buf, size_t len);
void exit(int status);
void yield(void);

#endif
