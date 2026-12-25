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

.PHONY: quick $(QUICK_TESTS:%=quick-run/%)
quick: $(QUICK_CHOSEN:%=quick-run/%)
	@echo "quick: $(words $(QUICK_CHOSEN)) tests passed"
$(QUICK_TESTS:%=quick-run/%): quick-run/%: $(BUILD)/tests/%
	@$(ISOLATE) --chdir /tmp/home --ro-bind $(abspath tests) /tests /usr/bin/timeout 30 /suite/tests/$*
	@echo "PASS $*"

.PHONY: speed
speed: $(BUILD)/tests/larp/speed
	$(ISOLATE) --chdir /tmp/home --ro-bind $(abspath tests) /tests /usr/bin/timeout 120 /suite/tests/larp/speed
