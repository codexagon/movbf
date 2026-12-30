# $@: target, $<: first arg, $^: all args

build/bf: build/main.o build/interpreter.o build/data.o
	ld -o $@ $^
	# ld -o build/bf build/main.o build/interpreter.o build/data.o

build/main.o: src/main.asm src/bf.inc
	fasm $< $@
	# fasm src/main.asm build/main.o

build/interpreter.o: src/interpreter.asm src/bf.inc
	fasm $< $@
	# fasm src/interpreter.asm build/interpreter.o

build/data.o: src/data.asm src/bf.inc main.bf
	fasm $< $@
	# fasm src/data.asm build/data.o


run: build/bf
	build/bf

clean:
	rm build/*

.PHONY: run clean
