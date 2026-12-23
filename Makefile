# Copyright 2026 Paul Maddern (paul@arcadegeek.co.uk)
SNAPSHOT = Wheelie.z80
T2S = wheelie.t2s

MK = $(SKOOLKIT_HOME)/tools/disassembly.mk
ifeq ($(wildcard $(MK)),)
	$(error $(MK): file not found)
endif
include $(MK)

# Prerequisite-only: make merges this with disassembly.mk's html recipe
# without an override warning. map runs first and leaves its pictures in place.
# skool2html does not delete existing files under images/.
html: map

.PHONY: map
map: snapshot
	mkdir -p $(BUILD)/html/wheelie/images \
	  $(BUILD)/html/wheelie/dec/images
	python3 utils/render_wheelie_map.py $(SNAPSHOT) \
	  $(BUILD)/html/wheelie/images \
	  $(BUILD)/html/wheelie/dec/images
