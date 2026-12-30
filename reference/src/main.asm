; vim: set filetype=fasm commentstring=;\ %s:

format ELF64

include 'bf.inc'

public _start

public exit
public error_matching_brackets
public error_bounds
public error_read

extrn run

extrn bf_src
extrn src_len
extrn tape

extrn err_matching_brackets
extrn err_matching_brackets_len
extrn err_bounds
extrn err_bounds_len
extrn err_read
extrn err_read_len

; r12 = data ptr, r13 = instr ptr
; r14 = instr end, r15 = temp values
section '.text' executable
_start:
	mov r12, tape
	mov r13, bf_src
	mov r14, bf_src
	add r14, src_len
	jmp run

error_read:
	write_str STDERR, err_read, err_read_len
	jmp exit_err

error_bounds:
	write_str STDERR, err_bounds, err_bounds_len
	jmp exit_err

error_matching_brackets:
	write_str STDERR, err_matching_brackets, err_matching_brackets_len
	jmp exit_err

exit:
	mov rax, SYS_EXIT
	xor rdi, rdi
	syscall

exit_err:
	mov rax, SYS_EXIT
	mov rdi, 1
	syscall
