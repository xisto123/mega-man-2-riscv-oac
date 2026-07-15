.include "MACROSv24.s"
.include "./Macro.asm"
.include "sprite.asm"
.include "mapas.asm"

.data
passo:		.word 8
dash:		.word 4

meglinha:	.word 0
megcoluna:	.word 0

meglant:	.word 1
megcant:	.word 0

gravidade:	.word 4
pulando:	.word 0
resetpulo:	.word 0
dashdesb:	.word 0

mapaatual:	.word 0

vidaMax:	.word 10
vidaatt:	.word 10

nl: 		.asciz "\n"

.text
resetar:
	
	sw zero, mapaatual, t0
inicio:
	lw t0, mapaatual
	slli t0, t0, 2
	
	la t1, mapas
	add t1, t1, t0
	lw s0, 0(t1)
morreu:
	li t1, 16
	sw t1, meglinha, t0
	li t1, 16
	sw t1, megcoluna, t0
	sw zero, pos, t0

desmapa:
	Mapa(s0)
	desenhaVida()
Loop:	
	Colidou()

	lw t0, meglinha
	li t1, 224
	bge t0, t1, morreu
	
	DeseMaga()
	
	Espera()
	jal MusicTick
	
	la t0, pulando
	lw t1, 0(t0)
	bnez t1, pular
	gravidade()
	j npula
pular:
	addi t1, t1, -1
	sw t1, 0(t0)
	la t2, meglinha
	lw t3, 0(t2)
	addi t3, t3, -4
	sw t3, 0(t2)
npula:	
	li t0, 0xff200000
	lw t1, 0(t0)
	andi t1, t1, 1
	bnez t1, tecla
	j checaIdle

tecla:
	lw t2, 4(t0)
	
	li t3, 'a'
	beq t2, t3, Esq
	
	li t3, 'd'
	beq t2, t3, Dir
	
	li t3, ' '
	beq t2, t3, Cim
	
	li t3, 'w'
	beq t2, t3, Cim
	
	li t3, 'W'
	beq t2, t3, Cim
	
	li t3, 'D'
	beq t2, t3, Dashh
	
	li t3, 'R'
	beq t2, t3, resetar

checaIdle:
	li a7, 30
	ecall
	
	sub t2, a0, s5
	li t3, 100
	bge t2, t3, resetaSprite
	j Loop
resetaSprite:
	sw zero, spritatual, t1
	j Loop
Cim:
	SalvaTempo()
	# mover para cima
	lw t0, resetpulo
	bnez t0, Loop
	li t0, 8
	sw t0, pulando, t1
	li t0, 1
	sw t0, resetpulo, t1
	j Loop

Esq:
	SalvaTempo()
	
	li t0, 1
	sw t0, attspt, t1
	
	sw zero, direita, t2
	
	lw t1, megcoluna
	li t2, 16
	blt t1, t2, Fimesq
	
	colisaoE()
	bnez a1, Fimesq
	
	lw t1, megcoluna
	lw t4, passo
	sub t4, zero, t4
	add t1, t1, t4
	sw t1, megcoluna, t3
	
Fimesq:
	atualizaSprite()
	j Loop
	
Dashh:
	SalvaTempo()
	
	lw t1, dashdesb
	bnez t1, ativodash
	j Dir
ativodash:
	
	lw t0, dash
	j avanco
Dir:
	SalvaTempo()
	
	atualizaSprite()
	li t0, 1
	sw t0, attspt, t1
	li t0, 0
avanco:
	li t1, 1
	sw t1, direita, t2
	direita()
	addi t0, t0, -1
	bgtz t0, avanco
	j Loop

MusicTick:
	addi sp, sp, -40
	sw ra, 0(sp)
	sw t0, 4(sp)
	sw t1, 8(sp)
	sw t2, 12(sp)
	sw t3, 16(sp)
	sw a0, 20(sp)
	sw a1, 24(sp)
	sw a2, 28(sp)
	sw a3, 32(sp)
	sw a7, 36(sp)

	lw t0, tempoanterior
	la t2, music_event_index
	lw t1, 0(t2)
	bgez t1, MusicTickCheckTime

	li t1, 0
	sw t1, 0(t2)
	la t2, music_next_time
	sw t0, 0(t2)

MusicTickCheckTime:
	la t2, music_next_time
	lw t2, 0(t2)
	sub t3, t0, t2
	bltz t3, MusicTickEnd

	la t2, FlashManMusicEvents
	slli t3, t1, 3
	add t2, t2, t3
	lw a0, 0(t2)
	lw a1, 4(t2)

	la t3, music_next_time
	lw t2, 0(t3)
	add t2, t2, a1
	sw t2, 0(t3)

	addi t1, t1, 1
	lw t2, FlashManMusic
	bltu t1, t2, MusicTickStoreIndex
	li t1, 0

MusicTickStoreIndex:
	la t2, music_event_index
	sw t1, 0(t2)
	beqz a0, MusicTickRest

	li a2, 7
	li a3, 100
	li a7, 31
	ecall
	j MusicTickEnd

MusicTickRest:
	la t2, music_next_time
	lw t2, 0(t2)
	sub t3, t0, t2
	bgez t3, MusicTickCheckTime

MusicTickEnd:
	lw ra, 0(sp)
	lw t0, 4(sp)
	lw t1, 8(sp)
	lw t2, 12(sp)
	lw t3, 16(sp)
	lw a0, 20(sp)
	lw a1, 24(sp)
	lw a2, 28(sp)
	lw a3, 32(sp)
	lw a7, 36(sp)
	addi sp, sp, 40
	ret

.include "SYSTEMv24.s"
.include "music.asm"
