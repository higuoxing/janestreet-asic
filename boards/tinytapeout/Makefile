.PHONY: rtl board-rtl export clean

ROOT := ../..
RTL := uart_tx.v

rtl board-rtl: export

$(RTL): $(ROOT)/lib/uart_tx.ml $(ROOT)/bin/generate.ml
	cd $(ROOT) && dune exec bin/generate.exe > boards/tinytapeout/$@.tmp
	mv $@.tmp $@

export: $(RTL) project.v info.yaml config.json
	cp project.v $(ROOT)/src/project.v
	cp $(RTL) $(ROOT)/src/uart_tx.v
	cp config.json $(ROOT)/src/config.json
	cp info.yaml $(ROOT)/info.yaml

clean:
	rm -f $(RTL) $(RTL).tmp
