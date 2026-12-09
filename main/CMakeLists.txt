idf_component_register(
    SRCS
        "main.c"
        "kernel/kernel.c"
		"kernel/process_table.c"
        "kernel/tarefa.c"
        "kernel/switch.S"
        "schduller/round_robin.c"
        "syscall/syscall.c"
        "syscall/syscall_wrappers.c"
        "timer/kernel_timer.c"
        "arch/trap.S"
        "arch/irq_control.c"
        "tests/tests.c"
    INCLUDE_DIRS
        "." "kernel" "schduller" "syscall" "tests" "timer" "arch"
)
