; vim: set filetype=fasm commentstring=;\ %s:

format ELF64

include 'bf.inc'

public bf_src
public src_len
public tape

public err_matching_brackets
public err_matching_brackets_len
public err_bounds
public err_bounds_len
public err_read
public err_read_len

section '.data' writeable
	bf_src file 'main.bf'
	src_len = $ - bf_src
	tape db TAPE_SIZE dup 0 ; TAPE_SIZE copies of 0

	; error messages
	err_matching_brackets db "error: unmatched brackets", 10
	err_matching_brackets_len = $ - err_matching_brackets

	err_bounds db "error: tried to go out of bounds", 10
	err_bounds_len = $ - err_bounds

	err_read db "error: read failed", 10
	err_read_len = $ - err_read
