; vim: set filetype=fasm commentstring=;\ %s:

format ELF64

include 'bf.inc'

public _start

public exit
public error_matching_brackets
public error_bounds
public error_read

extrn run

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
	cmp byte [rsp], 2
	jnz exit_err

	; open the bf source file
	mov rax, SYS_OPEN
	mov rdi, [rsp + 16] ; argv[1]
	xor rsi, rsi ; O_RDONLY (read only)
	syscall

	mov r12, rax ; store fd in r12 since we need rax for syscalls

	sub rsp, STAT_SIZE ; allocate memory for struct stat in the stack since we only need it for some time

	mov rax, SYS_FSTAT
	mov rdi, r12 ; fd returned by open
	mov rsi, rsp ; rsp now points to the start of the stat buffer
	syscall
	
	mov r14, [rsp + 48] ; length is at offset 48
	add rsp, STAT_SIZE ; free the struct memory

	; map the source file onto memory
	mov rax, SYS_MMAP
	xor rdi, rdi ; addr = NULL
	mov rsi, r14 ; len = the one from stat buffer
	mov rdx, 1 ; PROT_READ
	mov r10, 2 ; MAP_PRIVATE
	mov r8, r12 ; the file descriptor
	xor r9, r9 ; offset = 0
	syscall

	mov rbx, rax ; rbx holds the ptr to the start of the buffer containing instructions
	mov r13, rbx ; r13 holds the ptr to the current instruction

	mov r12, tape ; r12 holds the data pointer
	add r14, r13 ; r14 holds end address of the instr buffer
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
