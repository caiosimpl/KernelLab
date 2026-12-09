#ifndef KERNEL_H
#define KERNEL_H

#include "pcb.h"

void   kernel_init(void);                                   // sobe a infra
pcb_t *kernel_spawn(const char *name, void (*func)(void));  // nasce um processo
void   kernel_start(void);                                  // assume a CPU (nao retorna)
pcb_t *kernel_current(void);                                // quem roda agora (p/ syscalls)

#endif
