; vim: set filetype=fasm commentstring=;\ %s:

format ELF64

include 'bf.inc'

public run

extrn exit
extrn error_matching_brackets
extrn error_bounds
extrn error_read

extrn bf_src
extrn src_len
extrn tape

extrn err_matching_brackets
extrn err_bounds
extrn err_read

section '.text' executable
run:
	cmp r13, r14
	jae exit

	jmp case_inc

inc_instr:
	inc r13
	jmp run
	
case_inc:
	cmp byte [r13], OP_INC
	jnz case_dec

	inc byte [r12]
	jmp inc_instr

case_dec:
	cmp byte [r13], OP_DEC
	jnz case_next

	dec byte [r12]
	jmp inc_instr

case_next:
	cmp byte [r13], OP_NEXT
	jnz case_prev

	mov r15, tape
	add r15, TAPE_SIZE - 1
	cmp r12, r15
	jz error_bounds ; error out if already at the end

	inc r12
	jmp inc_instr

case_prev:
	cmp byte [r13], OP_PREV
	jnz case_input

	cmp r12, tape
	jz error_bounds ; error out if already at the start

	dec r12
	jmp inc_instr

case_input:
	cmp byte [r13], OP_IN
	jnz case_output

	mov rax, SYS_READ
	mov rdi, STDIN
	mov rsi, r12 ; read into tape slot
	mov rdx, 1
	syscall

	; if read fails
	test rax, rax
	js error_read ; read error
	jnz inc_instr ; read was successful

	mov byte [r12], 0 ; set cell to 0 on EOF

	jmp inc_instr

case_output:
	cmp byte [r13], OP_OUT
	jnz case_loop_start

	; write from current tape slot
	write_str STDOUT, r12, 1

	jmp inc_instr

case_loop_start:
	cmp byte [r13], OP_LOOP_START
	jnz case_loop_end

	; check if the byte @ data ptr is 0
	cmp byte [r12], 0
	jnz inc_instr

	mov r15, 1 ; depth counter

	; while depth > 0
	cmp r15, 0
	ja find_matching_end

	jmp inc_instr

case_loop_end:
	cmp byte [r13], OP_LOOP_END
	jnz case_default

	; check if the byte @ data ptr is not 0
	cmp byte [r12], 0
	jz inc_instr

	mov r15, 1 ; depth counter

	; while depth > 0
	cmp r15, 0
	ja find_matching_start

	jmp inc_instr

case_default:
	jmp inc_instr


; loop to find matching ']'
find_matching_end:
	inc r13

	; check if we went out of bounds
	cmp r13, r14
	jae error_matching_brackets

	cmp byte [r13], OP_LOOP_START
	jnz .elif
	inc r15

.elif:
	cmp byte [r13], OP_LOOP_END
	jnz .else
	dec r15

.else:

	cmp r15, 0
	ja find_matching_end

	jmp run

; loop to find matching '['
find_matching_start:
	dec r13

	; check if we went out of bounds
	cmp r13, bf_src
	jb error_matching_brackets

	cmp byte [r13], OP_LOOP_END
	jnz .elif
	inc r15

.elif:
	cmp byte [r13], OP_LOOP_START
	jnz .else
	dec r15

.else:

	cmp r15, 0
	ja find_matching_start

	jmp run
