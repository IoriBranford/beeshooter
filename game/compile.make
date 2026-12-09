OUTDIR := .compiled
SRC := $(shell find `cat .flist` -name '*.lua')
OUT := $(foreach src,$(SRC),$(OUTDIR)/$(src))

all: $(OUT)

$(OUTDIR)/%.lua : %.lua
	mkdir -p $(shell dirname $@)
	prometheus-lua --preset Minify --out $@ $<

clean:
	rm -rf $(OUTDIR)
