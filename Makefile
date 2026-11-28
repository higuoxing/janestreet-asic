.PHONY: rtl board-rtl bitstream flash test fmt clean

BOARD ?=

rtl:
	$(MAKE) -C boards/tinytapeout rtl

test:
	dune runtest

fmt:
	dune fmt || dune fmt
	verible-verilog-format --inplace boards/tinytapeout/project.v boards/tangnano20k/top.v
	$(MAKE) -C boards/tinytapeout export

board-rtl bitstream flash:
	$(if $(strip $(BOARD)),,$(error Set BOARD, for example: make BOARD=tangnano20k flash))
	$(if $(wildcard boards/$(BOARD)/Makefile),,$(error Unknown BOARD '$(BOARD)'))
	$(MAKE) -C boards/$(BOARD) $@

clean:
	dune clean
	rm -f src/uart_tx.v.tmp
	$(MAKE) -C boards/tinytapeout clean
	$(MAKE) -C boards/tangnano20k clean
