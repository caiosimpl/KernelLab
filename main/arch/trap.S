.equ TIMG0_BASE,       0x6001F000
.equ TIMG0_T0CONFIG,   TIMG0_BASE + 0x00
.equ TIMG0_INT_CLR,    TIMG0_BASE + 0x7C
.equ TIMG0_T0_INT,     (1 << 0)
.equ TIMG0_ALARM_EN,   (1 << 10)
// arch/trap.S ÔÇö tabela de vetores propria do KernelLab
    
	.global _interrupt_handler
    .global _panic_handler

    // a NOSSA tabela de vetores
    .section .iram1, "ax"
    .balign 0x100                 //OBRIGATORIO: alinhar em 256
    .option push
    .option norvc                 //OBRIGATORIO: cada 'j' = pulo de 4 bytes
    .global meu_vector_table
    .type meu_vector_table, @function

// as linhas que nao estao comentadas sao outras interrupcoes de perifericos do esp (cabo tipo C, wifi, bluetooth etc...)
meu_vector_table:
    j meu_trap
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j meu_intercept           //linha 5
    j _interrupt_handler
    j _interrupt_handler    
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _interrupt_handler
    j _panic_handler
    j _panic_handler
    j _interrupt_handler    // 26: memprot (desligado no MENUCONFIG)
    j _interrupt_handler    // 27: stack guard (desligado no MENUCONFIG)
    j _interrupt_handler
    j _interrupt_handler 
    j _interrupt_handler
    j _interrupt_handler
    .option pop
    .size meu_vector_table, .-meu_vector_table

    // interceptador da linha 4
    .section .iram1, "ax"
    .global meu_intercept
    .type meu_intercept, @function



	.section .iram1, "ax"
	.global meu_trap
	.type meu_trap, @function
meu_trap:
	addi sp, sp, -144        //abre espaco temporario
    sw   ra, 0(sp)
    sw   tp, 8(sp)
    sw   gp, 12(sp)
    sw   t0, 16(sp)
    sw   t1, 20(sp)
    sw   t2, 24(sp)

    addi t0, sp, 144       //salva o sp original em t0
    sw   t0, 4(sp)         //salva sp original no frame

    sw   s0, 28(sp)
    sw   s1, 32(sp)
    sw   a0, 36(sp)
    sw   a1, 40(sp)
    sw   a2, 44(sp)
    sw   a3, 48(sp)
    sw   a4, 52(sp)
    sw   a5, 56(sp)
    sw   a6, 60(sp)
    sw   a7, 64(sp)
    sw   s2, 68(sp)
    sw   s3, 72(sp)
    sw   s4, 76(sp)
    sw   s5, 80(sp)
    sw   s6, 84(sp)
    sw   s7, 88(sp)
    sw   s8, 92(sp)
    sw   s9, 96(sp)
    sw   s10, 100(sp)
    sw   s11, 104(sp)
    sw   t3, 108(sp)
    sw   t4, 112(sp)
    sw   t5, 116(sp)
    sw   t6, 120(sp)

    csrr t0, mepc       //salvamos o conteudos de mepc e mstatus
    sw   t0, 124(sp)
    csrr t0, mstatus
    sw   t0, 128(sp)

	// e um ecall? (mcause == 11 = ecall vindo do modo maquina)
    csrr t0, mcause
    li   t1, 11
    bne  t0, t1, meu_trap_fault

	lw   a0, 64(sp)    // a7 salvo (numero) -> 1o param do C
    lw   a1, 36(sp)    // a0 salvo (arg0)
    lw   a2, 40(sp)    // a1 salvo (arg1)
    lw   a3, 44(sp)    // a2 salvo (arg2)
    lw   a4, 48(sp)    // a3 salvo (arg3)
    lw   a5, 52(sp)    // a4 salvo (arg4)
    lw   a6, 56(sp)    // a5 salvo (arg5)
	
	call syscall_handler
	
	sw   a0, 36(sp)                  // retorno -> a0 salvo
	lw   t0, 124(sp)
	addi t0, t0, 4
	sw   t0, 124(sp) 

    la   t0, syscall_need_resched   // carrega o endereço de memoria da flag no registrador t0
    lw   t1, 0(t0)                  // le a flag para detro de t1
    beqz t1, restore_preempt_frame  // compara se o valor da flag é igual a 0. Caso sim, pula para restore_preempt_frame e segue o fluxo normal

    sw   zero, 0(t0)      // zera a flag
    mv	 a0, sp 		  // passa o sp atual (frame da tarefa que sai)
	call pick_next_sp	  // a0 = sp do proximo (frama da tarefa que entra)
	mv   sp, a0      	  // troca para o frame do proximo

	j restore_preempt_frame
	

// Uma boa ideia, seria depois escrever um novo panic handler
meu_trap_fault:
	addi sp, sp, 144
	j _panic_handler


// esse cara tem que ser uma troca de contexto completa com os 32 registradores
// Temos que estudar como faze-la com os 32 regostradores e devolver o mret pro lugar certo
meu_intercept:
    addi sp, sp, -144        //abre espaco temporario
    sw   ra, 0(sp)
    sw   tp, 8(sp)
    sw   gp, 12(sp)
    sw   t0, 16(sp)
    sw   t1, 20(sp)
    sw   t2, 24(sp)

    addi t0, sp, 144       //salva o sp original em t0
    sw   t0, 4(sp)         //salva sp original no frame

    sw   s0, 28(sp)
    sw   s1, 32(sp)
    sw   a0, 36(sp)
    sw   a1, 40(sp)
    sw   a2, 44(sp)
    sw   a3, 48(sp)
    sw   a4, 52(sp)
    sw   a5, 56(sp)
    sw   a6, 60(sp)
    sw   a7, 64(sp)
    sw   s2, 68(sp)
    sw   s3, 72(sp)
    sw   s4, 76(sp)
    sw   s5, 80(sp)
    sw   s6, 84(sp)
    sw   s7, 88(sp)
    sw   s8, 92(sp)
    sw   s9, 96(sp)
    sw   s10, 100(sp)
    sw   s11, 104(sp)
    sw   t3, 108(sp)
    sw   t4, 112(sp)
    sw   t5, 116(sp)
    sw   t6, 120(sp)

    csrr t0, mepc       //salvamos o conteudos de mepc e mstatus
    sw   t0, 124(sp)
    csrr t0, mstatus
    sw   t0, 128(sp)

// incrementa tick
   la    t0, tick_count
   lw    t1, 0(t0)
   addi  t1, t1, 1
   sw    t1, 0(t0)

//limpa a interrupcao do TIMG0 TIMER0
   li t0, TIMG0_INT_CLR
   li t1, TIMG0_T0_INT
   sw t1, 0(t0)

   # Rearma o alarme do TIMER0
   li t0, TIMG0_T0CONFIG
   lw t1, 0(t0)

   li t2, TIMG0_ALARM_EN
   or t1, t1, t2

   sw t1, 0(t0)

   fence iorw, iorw

	mv	 a0, sp 		  // passa o sp atual (frame da tarefa que sai)
	call pick_next_sp	  // a0 = sp do proximo (frama da tarefa que entra)
	mv   sp, a0      	  // troca para o frame do proximo

// restasura

    .global restore_preempt_frame
restore_preempt_frame:
    lw   t0, 124(sp)
    csrw mepc, t0
    lw   t0, 128(sp)
    csrw mstatus, t0

    lw   ra, 0(sp)      //comecamos a restaurar o contexto
    lw   tp, 8(sp)
    lw   gp, 12(sp)
    lw   t0, 16(sp)
    lw   t1, 20(sp)
    lw   t2, 24(sp)
    lw   s0, 28(sp)
    lw   s1, 32(sp)
    lw   a0, 36(sp)
    lw   a1, 40(sp)
    lw   a2, 44(sp)
    lw   a3, 48(sp)
    lw   a4, 52(sp)
    lw   a5, 56(sp)
    lw   a6, 60(sp)
    lw   a7, 64(sp)
    lw   s2, 68(sp)
    lw   s3, 72(sp)
    lw   s4, 76(sp)
    lw   s5, 80(sp)
    lw   s6, 84(sp)
    lw   s7, 88(sp)
    lw   s8, 92(sp)
    lw   s9, 96(sp)
    lw   s10, 100(sp)
    lw   s11, 104(sp)
    lw   t3, 108(sp)
    lw   t4, 112(sp)
    lw   t5, 116(sp)
    lw   t6, 120(sp)

    addi sp, sp, 144

   mret

