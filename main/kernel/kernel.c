#include <stdint.h>
#include <stddef.h>
#include "esp_err.h"
#include "riscv/rv_utils.h"
#include "kernel.h"
#include "pcb.h"
#include "process_table.h"
#include "round_robin.h"
#include "kernel_timer.h"
#include "irq_control.h"

void tarefa_init_preempt(pcb_t *pcb, uint32_t *stack_mem, void (*func)(void));

extern void meu_vector_table(void);

// ---- estado do kernel ----
static pcb_t  host_task;          // contexto do boot; abandonado no 1o tick
static pcb_t *current_task = NULL;

pcb_t *kernel_current(void) { return current_task; }

// chamada pelo trap.S (meu_intercept / meu_trap): salva o sp da que sai,
// devolve o sp da proxima que o escalonador escolher
uint32_t *pick_next_sp(uint32_t *sp_atual) {
    if (current_task == NULL) return sp_atual;     // ainda nao bootstrapou
    current_task->sp = sp_atual;
    pcb_t *next = rr_schedule();
    if (next == NULL) return sp_atual;             // ninguem pronto: segue na mesma
    current_task = next;
    return next->sp;
}

void kernel_init(void) {
    table_init();
    rr_init();
    ESP_ERROR_CHECK(kernel_timer_init());
}

pcb_t *kernel_spawn(const char *name, void (*func)(void)) {
    pcb_t *p = table_create(name, 1);
    if (p == NULL) return NULL;
    tarefa_init_preempt(p, p->stack_base, func);
    if (rr_add(p->pid) != 0) {
        table_remove(p->pid);      // falhou enfileirar: devolve o slot
        return NULL;
    }
    return p;
}

void kernel_start(void) {
    current_task = &host_task;                                 // bootstrap
    rv_utils_set_mtvec((uint32_t)(uintptr_t)&meu_vector_table);
    kernel_irq_isolate();                                      // so o gptimer (linha 5)
    ESP_ERROR_CHECK(kernel_timer_start());
    while (1) { }                                              // ocioso; abandonado no 1o tick
}
