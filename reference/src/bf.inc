; vim: set filetype=fasm commentstring=;\ %s:

TAPE_SIZE = 30000

SYS_READ = 0
SYS_WRITE = 1
SYS_EXIT = 60

STDIN = 0
STDOUT = 1
STDERR = 2

OP_INC = '+'
OP_DEC = '-'
OP_NEXT = '>'
OP_PREV = '<'
OP_IN = ','
OP_OUT = '.'
OP_LOOP_START = '['
OP_LOOP_END = ']'

macro write_str fd, string, len
{
	mov rax, SYS_WRITE
	mov rdi, fd
	mov rsi, string
	mov rdx, len
	syscall
}
