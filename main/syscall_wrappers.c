#include "syscall.h"

// Aqui vai ficar definido como cada syscall se comunica com o kernel
// Sempre escrevemos um numero em a7 que vai identificar para o Kernel o que o programa quer
// Via de regra o registradore (a1, a2... a6) vao conter os argumentos e a saida em a0

int getpid(void) {
    register long a7 asm("a7") = SYS_GETPID;  // numero no a7
    register long a0 asm("a0");               // vai receber o retorno
    __asm__ volatile ("ecall" // chamada pro Kernel
        : "=r"(a0)     // saida: a0 = retorno do kernel
        : "r"(a7)      // entrada: a7 = numero
        : "memory");
    return (int)a0;
}


long write(int fd, const char *buf, size_t len) {
    register long a7 asm("a7") = SYS_WRITE;
    register long a0 asm("a0") = (long)fd;     // arg0: fd
    register long a1 asm("a1") = (long)buf;    // arg1: ponteiro
    register long a2 asm("a2") = (long)len;    // arg2: tamanho
    __asm__ volatile ("ecall" : "+r"(a0) : "r"(a7), "r"(a1), "r"(a2) : "memory");
    return a0;                                 // bytes escritos
}

void exit(int status) {
    register long a7 asm("a7") = SYS_EXIT;
    register long a0 asm("a0") = (long)status; // arg0
    __asm__ volatile ("ecall" : : "r"(a7), "r"(a0) : "memory");
	// kernel escalona outra tarefa
}


void yield(void) {
    register long a7 asm("a7") = SYS_YIELD;
    __asm__ volatile ("ecall" : : "r"(a7) : "memory");
    // volta aqui quando a tarefa for reescalonada
}
