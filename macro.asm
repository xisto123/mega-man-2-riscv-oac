.data
pos: 		.word 0

mapas:		.word Mapa1, Mapa2, Mapa3, MapaGay
Blocos: 	.word Preto, Bloco1, Bloco2, Bloco3, Porta, BlocoGay, inimigo1, dashimg


MegaManD: 	.word Mandp, Mand, Mand1, Mand2
MegaManE:	.word Manep, Mane, Mane1, Mane2
spritatual:	.word 0
direita:	.word 1
ms:		.word 100
ultimotempo: 	.word 0
attspt:		.word 1

clfrente:	.word 0, 0
cltras:		.word 0, 0
clbaixo:	.word 0, 0

tempoanterior:	.word 0
atraso: 	.word 42

.macro SalvaTempo()
	addi sp, sp, -8
	sw a7, 0(sp)
	sw a0, 4(sp)
	
	li a7, 30
	ecall              # a0 = tempo atual em ms
	mv s5, a0
	
	lw a7, 0(sp)
	lw a0, 4(sp)
	addi sp, sp, 8
.end_macro


.macro Espera()
	addi sp, sp, -20
	sw a7, 0(sp)
	sw a0, 4(sp)
	sw t0, 8(sp)
	sw t1, 12(sp)
	sw t2, 16(sp)
	
	lw t2, atraso          # quanto tempo precisa ter passado
	
EsperaLoop:
	li a7, 30
	ecall                  # a0 = tempo atual em ms
	
	lw t0, tempoanterior
	sub t1, a0, t0         # tempo decorrido desde a última marcação
	blt t1, t2, EsperaLoop # ainda não passou o suficiente -> continua esperando
	
	sw a0, tempoanterior, t0  # atualiza a marcação para agora
	
	lw a7, 0(sp)
	lw a0, 4(sp)
	lw t0, 8(sp)
	lw t1, 12(sp)
	lw t2, 16(sp)
	addi sp, sp, 20
.end_macro

.macro desenhaVida()
    lw t1, vidaatt          # corações cheios
    lw t2, vidaMax          # total de corações
    sub t2, t2, t1          # corações vazios

    li t0, 5200             # posição inicial

cheios:
    beqz t1, vazios

    Display0(Cocoro, t0)

    addi t0, t0, 16
    addi t1, t1, -1
    j cheios

vazios:
    beqz t2, fim

    Display0(Cocoromorrido, t0)

    addi t0, t0, 16
    addi t2, t2, -1
    j vazios

fim:
.end_macro

.macro atualizaSprite()
	addi sp, sp, -20
	sw t0, 0(sp)
	sw t1, 4(sp)
	sw t2, 8(sp)
	sw t3, 12(sp)
	sw t4, 16(sp)
	
	li a7, 30
	ecall              # a0 = tempo atual em ms (parte baixa)
	mv t0, a0
	
	lw t1, ultimotempo
	sub t2, t0, t1     # tempo decorrido
	lw t3, ms
	blt t2, t3, fimAtualizaSprite   # ainda não deu o tempo -> não troca
	
	sw t0, ultimotempo, t4          # marca o novo instante de referência
	
	lw t4, spritatual
	beqz t4, cicloPrimeiro          # estava em 0 (idle) -> começa em 1
	
	addi t4, t4, 1
	li t3, 4
	bne t4, t3, cicloSalva          # se não chegou em 4, mantém
	li t4, 1                        # se chegou em 4, volta pra 1
	j cicloSalva
	
cicloPrimeiro:
	li t4, 1
	
cicloSalva:
	sw t4, spritatual, t3
	
fimAtualizaSprite:
	lw t0, 0(sp)
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	lw t4, 16(sp)
	addi sp, sp, 20
.end_macro

.macro Colidou()
	li t0, 0
	j testes
proxteste:
	addi t0, t0, 1
testes:
	beqz t0, testeFrente
	
	li t1,1
	beq t0,t1,testeTras
	
	li t1,2
	beq t0,t1,testebaixo
	
	j fimColidiu
testeFrente:	
	la t1, clfrente
	j Condicao
	
testeTras:	
	la t1, cltras
	j Condicao
	
testebaixo:	
	la t1, clbaixo
	j Condicao
	
Condicao:

	lw t2, 0(t1)
	lw t3, 4(t1)
	
	beqz t2, proxteste
	
	lw t4, 0(t2)
	lw t5, 0(t3)

decisao:
	
	beq t2, t3, Tipodebloco #É o mesmo bloco (endereço)
	#diferentes
	beqz t4, segundoespecial
	beqz t5, Tipodebloco
	#igual considera o primeiro
	beq t4, t5, Tipodebloco
	
	j fimColidiu
segundoespecial:
	mv t2, t3 #endereço
	mv t4, t5 #tipo
Tipodebloco:

	li t1, 4
	beq t1, t4, priximafase
	
	li t1, 6
	beq t1, t4, perdeuvida
	
	li t1, 7
	beq t1, t4, ativaOdash
	
	j fimColidiu
	

ativaOdash:
	sw zero, 0(t2)
	
	li t1, 1
	sw t1, dashdesb, t2
	
	j fimColidiu
perdeuvida:
	lw t0, vidaatt
	
	addi t0, t0, -1
	
	blez t0, Morreu
	
	sw t0, vidaatt, t1
	
	desenhaVida()
	
	j fimColidiu
priximafase:
	lw t0, mapaatual
	addi t0, t0, 1
	sw t0, mapaatual, t2
Morreu:	
	li t1, 16
	sw t1, meglinha, t0
	li t1, 16
	sw t1, megcoluna, t0
	sw zero, pos, t0

	lw t0, mapaatual
	slli t0, t0, 2
	
	la t1, mapas
	add t1, t1, t0
	lw s0, 0(t1)
	
	
	li t5, 4
	beq t5, t4, naoresetavida
	
	lw t0, vidaMax
	sw t0, vidaatt, t1
naoresetavida:	
	Mapa(s0)
	desenhaVida()
	j fimColidiu
	
fimColidiu:
	la t1, clfrente
	sw zero, 0(t1)
	sw zero, 4(t1)
	la t1, cltras
	sw zero, 0(t1)
	sw zero, 4(t1)
	la t1, clbaixo
	sw zero, 0(t1)
	sw zero, 4(t1)
.end_macro

.macro direita()
	addi sp,sp, -28
	sw t1,0(sp)
	sw t2,4(sp)
	sw t3,8(sp)
	sw t4,12(sp)
	sw t5,16(sp)
	sw a1,20(sp)
	sw s0,24(sp)
	
	lw t1, megcoluna
	li t2, 160
	bge t1, t2, AvMap
Pdand:
	colisaoD()
	beqz a1, semColisaoPdand
	j Loop
semColisaoPdand:
	
	lw t1, megcoluna
	lw t4, passo
	add t1, t1, t4
	sw t1, megcoluna, t3	
	j fmdireita

AvMap:	
	colisaoD()
	beqz a1, semColisaoAvMap
	j Loop
semColisaoAvMap:
	
	la t4, pos
	lw t5, 0(t4)
	addi t5, t5, 1
	sw t5, 0(t4)
	
	Mapa(s0)
	beqz a0, MapaAvancou
	
	# fim do mapa: desfaz o pos e anda livremente
	la t4, pos
	lw t5, 0(t4)
	addi t5, t5, -1
	sw t5, 0(t4)
	
	j Pdand

MapaAvancou:
	lw t1, megcoluna
	lw t4, passo
	li t5, 16
	sub t5, t5, t4
	sub t1, t1, t5
	sw t1, megcoluna, t3
fmdireita:
	lw t1,0(sp)
	lw t2,4(sp)
	lw t3,8(sp)
	lw t4,12(sp)
	lw t5,16(sp)
	lw a1,20(sp)
	lw s0,24(sp)
	addi sp,sp,28
.end_macro

.macro colisaoE()
	addi sp,sp,-28
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	
	lw t1, megcoluna
	lw t2, meglinha
	lw t3, 0(s0)
	lw t4, passo
	
	sub t1, t1, t4
	addi t5, t2, 15
	
	srai t6, t1, 4
	srai t2, t2, 4
	srai t5, t5, 4
	
	lw t4, pos
	
	# bloco superior esquerdo
	mul t0, t2, t3
	add t0, t0, t6
	add t0, t0, t4
	slli t0, t0, 2
	add t0, s0, t0
	addi t0, t0, 4
	lw a1, 0(t0)
	la t2, cltras
	sw t0, 0(t2)
	
	# bloco inferior esquerdo
	mul t0, t5, t3
	add t0, t0, t6
	add t0, t0, t4
	slli t0, t0, 2
	add t0, s0, t0
	addi t0, t0, 4
	lw a2, 0(t0)
	la t2, cltras
	sw t0, 4(t2)
	
	# --- lógica original de "pode andar" (inalterada) ---
	bnez a1, colidiuE
	bnez a2, colidiuE
	
	li a1, 0
	j fimColE
colidiuE:
	li a1, 1
fimColE:
	lw t0,0(sp)
	lw t1,4(sp)
	lw t2,8(sp)
	lw t3,12(sp)
	lw t4,16(sp)
	lw t5,20(sp)
	lw t6,24(sp)
	addi sp,sp,28
.end_macro

.macro colisaoD()
	addi sp,sp,-28
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	
	lw t1, megcoluna
	lw t2, meglinha
	lw t3, 0(s0)
	lw t4, passo
	
	addi t1, t1, 15
	add  t1, t1, t4
	addi t5, t2, 15
	
	srai t6, t1, 4
	srai t2, t2, 4
	srai t5, t5, 4
	
	lw t4, pos
	
	# bloco superior direito
	mul t0, t2, t3
	add t0, t0, t6
	add t0, t0, t4
	slli t0, t0, 2
	add t0, s0, t0
	addi t0, t0, 4
	lw a1, 0(t0)
	la t2, clfrente          # t2 já não é mais necessário, reaproveita
	sw t0, 0(t2)
	
	# bloco inferior direito
	mul t0, t5, t3
	add t0, t0, t6
	add t0, t0, t4
	slli t0, t0, 2
	add t0, s0, t0
	addi t0, t0, 4
	lw a2, 0(t0)
	la t2, clfrente
	sw t0, 4(t2)
	
	# --- lógica original de "pode andar" (inalterada) ---
	bnez a1, colidiuD
	bnez a2, colidiuD
	
	li a1, 0
	j fimColD
colidiuD:
	li a1, 1
fimColD:
	lw t0, 0(sp)
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	lw t4, 16(sp)
	lw t5, 20(sp)
	lw t6, 24(sp)
	addi sp, sp, 28
.end_macro

.macro gravidade()
	addi sp,sp,-28
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	
	lw t0, meglinha
	lw t1, megcoluna
	lw t2, 0(s0)
	lw t6, gravidade
	add  t0, t0, t6
	addi t0, t0, 16
	addi t3, t1, 15
	srai t0, t0, 4
	mul  t0, t0, t2
	srai t1, t1, 4
	srai t3, t3, 4
	add t1, t1, t0
	add t3, t3, t0
	lw t4, pos
	add t1, t1, t4
	add t3, t3, t4
	
	# bloco esquerdo
	slli t1, t1, 2
	add t4, s0, t1
	addi t4, t4, 4
	lw a1, 0(t4)
	la t5, clbaixo
	sw t4, 0(t5)         # endereço do bloco da esquerda
	
	# bloco direito
	slli t3, t3, 2
	add t4, s0, t3
	addi t4, t4, 4
	lw a2, 0(t4)
	la t5, clbaixo
	sw t4, 4(t5)         # endereço do bloco da direita
	
	# --- lógica original de queda/pouso (inalterada) ---
	bnez a1, colidiu
	bnez a2, colidiu
	
	lw t0, meglinha
	add t0, t0, t6
	sw t0, meglinha, t4
	j fimpl
colidiu:
	lw t0, meglinha
	lw t6, gravidade
	add t0, t0, t6
	addi t0, t0, 16
	srai t0, t0, 4
	slli t0, t0, 4
	addi t0, t0, -16
	sw t0, meglinha, t4
	la t4, resetpulo
	sw zero, 0(t4)
fimpl:
	lw t0, 0(sp)
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	lw t4, 16(sp)
	lw t5, 20(sp)
	lw t6, 24(sp)
	addi sp, sp, 28
.end_macro

.macro DeseMaga()
	addi sp,sp,-28
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw s1,24(sp)

	lw t0, meglant
	lw t1, megcant
	
	lw t2, meglinha
	lw t3, megcoluna
	
	li t4, 320

	bne t0, t2, Desen
	bne t1, t3, Desen
	
	lw s1, attspt
	beqz s1, Fimdesen
	sw zero, attspt, s1
Desen:	
	mul t0, t0, t4
	add t0, t0, t1
	Display0(Preto, t0)
	
	sw t2, meglant, t5
	sw t3, megcant, t5
	
	mul t2, t2, t4
	add t2, t2, t3
	
	lw t5, direita
	beqz t5, sptesq
	la t6, MegaManD
	j desspt
sptesq:
	la t6,MegaManE
desspt:
	lw t3, spritatual
	slli t3, t3, 2
	add t3, t3, t6
	lw t4, 0(t3)
	Display0Reg(t4, t2)
Fimdesen:
	lw t0, 0(sp)
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	lw t4, 16(sp)
	lw t5, 20(sp)
	lw s1, 24(sp)
	addi sp, sp, 28
.end_macro

.macro Mapa(%map)
	addi sp,sp,-52
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	sw s1,28(sp)
	sw s2,32(sp)
	sw s3,36(sp)
	sw s4,40(sp)
	sw s5,44(sp)
	sw s0,48(sp)
	
	mv t0, %map	#Endereço
	li t4, 20	#largura
	lw t1, 0(t0)	#Tamanho do mapa
	lw s5, pos	#Deslocamento
	li t5, 0
	li s0, 0	#Largura desenhada
	li s1, 15	#Altura
	li t3, 4
	li s2, 0
	li s3, 4800
	
	sub t5, t1, t4	#Proxima linha
	bgt s5, t5, limite	#Verifica se pode ir para frente
	
	addi t0, t0, 4
	li t6, 0
	mul t6, t5, t3	#Proxima linha endereço
	
	mul s5, s5, t3
	add t0, t0, s5	#Posição inicial
MInicio:
	lw t2, 0(t0)	#bloco do mapa

	beqz s5, PBl
	lw s4, -4(t0)
	beq t2, s4, prox
	Display0(Preto, s2)
PBl:	
	la s0, Blocos
	slli t2, t2, 2
	add s0, s0, t2
	lw s0, 0(s0)
	Display0Reg(s0,s2)
prox:
	addi s2, s2, 16
	addi t0, t0, 4
	addi t4, t4, -1
	bgtz t4, MInicio
plinha:
	li t4, 20
	add s2, s2, s3
	add t0, t0, t6
	addi s1, s1, -1
	beqz s1, naolimite
	j MInicio
naolimite:
	li a0, 0
	j FimMapa
limite: 
	li a0, 1
FimMapa:
	lw t0, 0(sp)
	lw t1, 4(sp)
	lw t2, 8(sp)
	lw t3, 12(sp)
	lw t4, 16(sp)
	lw t5, 20(sp)
	lw t6, 24(sp)
	lw s1, 28(sp)
	lw s2, 32(sp)
	lw s3, 36(sp)
	lw s4, 40(sp)
	lw s5, 44(sp)
	lw s0, 48(sp)
	addi sp, sp, 52
.end_macro

.macro Display0(%img,%loc)

	addi sp,sp,-32
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	sw s1,28(sp)

	li t1,0xFF000000
	add t1,t1,%loc

	li t2,0xFF012C00

	la s1,%img

	lw t0,4(s1)
	li t4,320
	mul t0,t0,t4
	add t0,t0,t1

	lw t6,0(s1)

	sub t4,t4,t6

	li t5,0

	addi s1,s1,8

LOPD0:
	bge t1,t2,FIMD0
	bge t1,t0,FIMD0

	lw t3,0(s1)
	sw t3,0(t1)

	addi t1,t1,4
	addi s1,s1,4
	addi t5,t5,4

	bne t5,t6,LOPD0

	add t1,t1,t4
	li t5,0
	j LOPD0

FIMD0:

	lw t0,0(sp)
	lw t1,4(sp)
	lw t2,8(sp)
	lw t3,12(sp)
	lw t4,16(sp)
	lw t5,20(sp)
	lw t6,24(sp)
	lw s1,28(sp)
	addi sp,sp,32

.end_macro

.macro Display1(%img,%loc)

	addi sp,sp,-32
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	sw s1,28(sp)

	li t1,0xFF100000
	add t1,t1,%loc

	li t2,0xFF112C00

	la s1,%img

	lw t0,4(s1)
	li t4,320
	mul t0,t0,t4
	add t0,t0,t1

	lw t6,0(s1)

	sub t4,t4,t6

	li t5,0

	addi s1,s1,8

LOPD0:
	bge t1,t2,FIMD0
	bge t1,t0,FIMD0

	lw t3,0(s1)
	sw t3,0(t1)

	addi t1,t1,4
	addi s1,s1,4
	addi t5,t5,4

	bne t5,t6,LOPD0

	add t1,t1,t4
	li t5,0
	j LOPD0

FIMD0:

	lw t0,0(sp)
	lw t1,4(sp)
	lw t2,8(sp)
	lw t3,12(sp)
	lw t4,16(sp)
	lw t5,20(sp)
	lw t6,24(sp)
	lw s1,28(sp)
	addi sp,sp,32

.end_macro

.macro Display0Reg(%img,%loc)

	addi sp,sp,-32
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	sw s1,28(sp)

	li t1,0xFF000000
	add t1,t1,%loc

	li t2,0xFF012C00

	mv s1,%img

	lw t0,4(s1)
	li t4,320
	mul t0,t0,t4
	add t0,t0,t1

	lw t6,0(s1)

	sub t4,t4,t6

	li t5,0

	addi s1,s1,8

LOPD0:
	bge t1,t2,FIMD0
	bge t1,t0,FIMD0

	lw t3,0(s1)
	sw t3,0(t1)

	addi t1,t1,4
	addi s1,s1,4
	addi t5,t5,4

	bne t5,t6,LOPD0

	add t1,t1,t4
	li t5,0
	j LOPD0

FIMD0:

	lw t0,0(sp)
	lw t1,4(sp)
	lw t2,8(sp)
	lw t3,12(sp)
	lw t4,16(sp)
	lw t5,20(sp)
	lw t6,24(sp)
	lw s1,28(sp)
	addi sp,sp,32

.end_macro

.macro Display1Reg(%img,%loc)

	addi sp,sp,-32
	sw t0,0(sp)
	sw t1,4(sp)
	sw t2,8(sp)
	sw t3,12(sp)
	sw t4,16(sp)
	sw t5,20(sp)
	sw t6,24(sp)
	sw s1,28(sp)

	li t1,0xFF100000
	add t1,t1,%loc

	li t2,0xFF112C00

	mv s1,%img

	lw t0,4(s1)
	li t4,320
	mul t0,t0,t4
	add t0,t0,t1

	lw t6,0(s1)

	sub t4,t4,t6

	li t5,0

	addi s1,s1,8

LOPD0:
	bge t1,t2,FIMD0
	bge t1,t0,FIMD0

	lw t3,0(s1)
	sw t3,0(t1)

	addi t1,t1,4
	addi s1,s1,4
	addi t5,t5,4

	bne t5,t6,LOPD0

	add t1,t1,t4
	li t5,0
	j LOPD0

FIMD0:

	lw t0,0(sp)
	lw t1,4(sp)
	lw t2,8(sp)
	lw t3,12(sp)
	lw t4,16(sp)
	lw t5,20(sp)
	lw t6,24(sp)
	lw s1,28(sp)
	addi sp,sp,32

.end_macro