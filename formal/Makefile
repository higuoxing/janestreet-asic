.PHONY: prove clean

SBY ?= sby
SBY_JOBS ?= 4

prove:
	$(SBY) -j $(SBY_JOBS) -f --prefix build/uart_tx uart_tx.sby

clean:
	rm -rf build
