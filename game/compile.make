OUTDIR := .compiled
SRC := $(wildcard $(shell cat compile.flist))
OUT := $(foreach src,$(SRC),$(OUTDIR)/$(src))

all: $(OUT)

$(OUTDIR)/%.lua : %.lua
	mkdir -p $(shell dirname $@)
	prometheus-lua --preset Minify --out $@ $<

clean:
	rm -rf $(OUTDIR)
