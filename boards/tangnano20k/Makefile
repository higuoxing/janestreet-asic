.PHONY: board-rtl bitstream flash clean

BOARD_RTL_FILE := uart_tx_27mhz.v
BOARD_GENERATOR_ARG := tangnano20k
BOARD_TOP := tangnano20k_top
BOARD_DEVICE := GW2AR-LV18QN88C8/I7
BOARD_YOSYS_FAMILY := gw2a
BOARD_NEXTPNR_FAMILY := GW2A-18C
BOARD_PACK_DEVICE := GW2A-18C
BOARD_CLOCK_MHZ := 27
BOARD_LOADER_NAME := tangnano20k

ROOT := ../..
BUILD := build
RTL := $(BOARD_RTL_FILE)
BITSTREAM := $(BUILD)/$(BOARD_LOADER_NAME).fs

board-rtl: $(RTL)

$(RTL): $(ROOT)/lib/uart_tx.ml $(ROOT)/bin/generate.ml Makefile
	cd $(ROOT) && dune exec bin/generate.exe -- $(BOARD_GENERATOR_ARG) > boards/$(BOARD_LOADER_NAME)/$@.tmp
	mv $@.tmp $@

$(BUILD)/synth.json: top.v $(RTL) Makefile
	mkdir -p $(BUILD)
	yosys -Q -T -l $(BUILD)/yosys.log -p "read_verilog top.v $(RTL); synth_gowin -top $(BOARD_TOP) -family $(BOARD_YOSYS_FAMILY) -json $@"

$(BUILD)/pnr.json: $(BUILD)/synth.json pins.cst Makefile
	nextpnr-himbaechel --json $< --write $@ --device $(BOARD_DEVICE) --vopt family=$(BOARD_NEXTPNR_FAMILY) --vopt cst=pins.cst --freq $(BOARD_CLOCK_MHZ) --log $(BUILD)/nextpnr.log

$(BITSTREAM): $(BUILD)/pnr.json
	gowin_pack -d $(BOARD_PACK_DEVICE) -o $@ $<

bitstream: $(BITSTREAM)

flash: bitstream
	openFPGALoader -b $(BOARD_LOADER_NAME) $(BITSTREAM)

clean:
	rm -f $(RTL) $(RTL).tmp
	rm -rf $(BUILD)
