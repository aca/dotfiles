.PHONY: all build_init_lua build_lazy_lua format

all: build_init_lua build_lazy_lua

build_init_lua:
	./init/build.sh

build_lazy_lua:
	./lazy/build.sh

format:
	./scripts/format.sh

.PHONY: bench
bench: all
	python3 scripts/bench.py
