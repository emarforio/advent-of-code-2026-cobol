COBFLAGS := -x -std=ibm -debug

# Keep binaries that were created in an intermediate step (build) when running
.SECONDARY:
.PHONY: clean

build/%: src/%.cbl | build
	cobc $(COBFLAGS) -o build/$* src/$*.cbl

# Alias for building source
build-%: build/% ;

run-%: build/%
	DD_INFILE=./inputs/$*.txt ./build/$*

test-%: build/%
	DD_INFILE=./src/$*/test.input ./build/$*

build:
	mkdir -p build

clean:
	rm -r build
