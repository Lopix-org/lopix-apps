# New recordings of vim, htop, less, tmux and shells. Only when they have to
# change: make -j -f records.mk records TMUX=/path/of/tmux
include Makefile
NAMES ?= vim htop less bash fish tmux nano
.PHONY: records $(NAMES:%=record/%)
records: $(NAMES:%=record/%)
$(NAMES:%=record/%): record/%: $(BUILD)/tests/larp/record
	$(ISOLATE) --unshare-user --uid 1000 --gid 1000 --hostname lopix --ro-bind tests/larp/records/passwd /etc/passwd \
		--bind $(abspath tests/larp/records) /records --ro-bind $(TMUX) /tmux --setenv LANG C.UTF-8 \
		--chdir /tmp/home /usr/bin/timeout 60 /suite/tests/larp/record $*
