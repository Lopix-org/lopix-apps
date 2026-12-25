# Every test that needs no window, in one run: make -f quick.mk quick
# One line in tests/quick.tsv is one test: tests/NAME.fsc, whose main returns 0.
include Makefile
QUICK_TESTS := $(shell sed '/^[^a-z]/d' tests/quick.tsv)
# ONLY=larp/screen runs that one.
ONLY ?= $(QUICK_TESTS)
QUICK_CHOSEN := $(filter $(ONLY),$(QUICK_TESTS))
ifeq ($(QUICK_CHOSEN),)
$(error ONLY=$(ONLY) names no line of tests/quick.tsv)
endif

PATIENCE ?= 30
# Another drive, and one that is full after 4 MiB.
DRIVES := --tmpfs /other --size 4194304 --tmpfs /small

.PHONY: quick $(QUICK_TESTS:%=quick-run/%)
quick: $(QUICK_CHOSEN:%=quick-run/%)
	@echo "quick: $(words $(QUICK_CHOSEN)) tests passed"
$(QUICK_TESTS:%=quick-run/%): quick-run/%: $(BUILD)/tests/%
	@$(ISOLATE) $(DRIVES) --chdir /tmp/home --ro-bind $(abspath tests) /tests /usr/bin/timeout $(PATIENCE) /suite/tests/$*
	@echo "PASS $*"

# They start the helper of administrator mode, with a pretended pkexec.
$(BUILD)/tests/explorer/admin $(BUILD)/tests/explorer/window: | $(BUILD)/tests/explorer/pkexec $(BUILD)/src/explorer_admin/main

# Many more jobs by chance than in quick, eight at a time.
MANY := 1 2 3 4 5 6 7 8
.PHONY: chances $(MANY:%=chances/%)
chances: $(MANY:%=chances/%)
$(MANY:%=chances/%): chances/%: $(BUILD)/tests/explorer/chances
	$(ISOLATE) $(DRIVES) /usr/bin/timeout 60 /suite/tests/explorer/chances $*00

# Numbers for docs. /work is on a real drive, below build.
.PHONY: speed speed/larp speed/explorer
speed: speed/larp speed/explorer
speed/larp speed/explorer: speed/%: $(BUILD)/tests/%/speed
	mkdir -p build/speed-$*/2
	$(ISOLATE) $(DRIVES) --bind $(abspath build/speed-$*) /work --bind $(abspath build/speed-$*/2) /work2 --chdir /tmp/home \
		--ro-bind $(abspath tests) /tests /usr/bin/timeout 120 /suite/tests/$*/speed

# The windows without a display, in both themes and at two sizes. WINDOWS=larp for one.
LOOKS := 100-dark 100-light 200-dark
WINDOWS ?= larp explorer lopad
PICTURES := $(foreach w,$(WINDOWS),$(LOOKS:%=pictures/$(w)/%))
.PHONY: pictures $(PICTURES)
pictures: $(PICTURES)
$(foreach w,$(WINDOWS),$(eval $(LOOKS:%=pictures/$(w)/%): $(BUILD)/tests/$(w)/window))
$(PICTURES): pictures/%:
	mkdir -p build/pictures/$*
	$(ISOLATE) $(DRIVES) --bind $(abspath build/pictures/$*) /work --ro-bind $(abspath tests) /tests --chdir /tmp/home \
		/usr/bin/timeout 60 /suite/tests/$(*D)/window /work $(subst -, ,$(*F))
