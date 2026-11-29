.PHONY: rtl board-rtl export clean

ROOT := ../..

rtl board-rtl: export

export: $(ROOT)/rtl/uart_tx.v project.v info.yaml config.json
	cp project.v $(ROOT)/src/project.v
	cp $(ROOT)/rtl/uart_tx.v $(ROOT)/src/uart_tx.v
	cp config.json $(ROOT)/src/config.json
	cp info.yaml $(ROOT)/info.yaml

clean:
	@:
