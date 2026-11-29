.PHONY: rtl board-rtl bitstream flash test formal fmt clean

BOARD ?=
RTL_SRCS := $(wildcard rtl/*.v boards/*/*.v tb/*.v formal/*.v)

rtl:
	$(MAKE) -C boards/tinytapeout rtl

test:
	$(MAKE) -C tb test

formal:
	$(MAKE) -C formal prove

fmt:
	verible-verilog-format --inplace $(RTL_SRCS)
	$(MAKE) -C boards/tinytapeout export

board-rtl bitstream flash:
	$(if $(strip $(BOARD)),,$(error Set BOARD, for example: make BOARD=tangnano20k flash))
	$(if $(wildcard boards/$(BOARD)/Makefile),,$(error Unknown BOARD '$(BOARD)'))
	$(MAKE) -C boards/$(BOARD) $@

clean:
	$(MAKE) -C tb clean
	$(MAKE) -C formal clean
	$(MAKE) -C boards/tinytapeout clean
	$(MAKE) -C boards/tangnano20k clean
