# The applications on a private desktop with a real window manager:
#   make -j2 -f desktop.mk larp-lopix larp-sonic
#   make -j2 -f desktop.mk explorer-lopix explorer-sonic
#   make -j2 -f desktop.mk lopad-lopix lopad-sonic
# Pictures are in build/desktop.
include Makefile
SERVER ?= ../lopix-server/build/lopix-server
WM ?= ../lopix-desktop/build/lopix-wm
# Another drive. The helper of administrator mode is in /stage, and pkexec is a pretended one.
# Nothing there belongs to root, so Explorer is tests/explorer/pretend.fsc.
DRIVES := --tmpfs /other --size 4194304 --tmpfs /small
system = $(lastword $(subst -, ,$@))
program = $(firstword $(subst -, ,$@))

ALL := larp-lopix larp-sonic explorer-lopix explorer-sonic lopad-lopix lopad-sonic
.PHONY: $(ALL)
larp-lopix larp-sonic: $(BUILD)/tests/larp/desktop
explorer-lopix explorer-sonic: $(BUILD)/tests/explorer/desktop
lopad-lopix lopad-sonic: $(BUILD)/tests/lopad/desktop
# All are installed there, and two copies of make must not build the same one.
$(ALL): larp explorer lopad explorer-admin $(BUILD)/tests/explorer/pkexec $(BUILD)/tests/explorer/pretend
$(ALL):
	mkdir -p build/desktop/$@
	$(MAKE) -s install install-explorer-admin DESTDIR=$(abspath build/stage-$@) PREFIX=
	install -m755 $(BUILD)/tests/explorer/pretend build/stage-$@/bin/explorer
	timeout -k 3s 100s $(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv QT_QPA_PLATFORM xcb --setenv LIBGL_ALWAYS_SOFTWARE 1 \
		--perms 1777 --dir /tmp/.X11-unix --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind $(abspath build/stage-$@/share) /tmp/home/.local/share --ro-bind $(abspath build/stage-$@/bin) /apps --ro-bind $(abspath build/stage-$@) /stage --ro-bind $(abspath $(BUILD)/tests/explorer/pkexec) /usr/bin/pkexec --setenv PATH /apps:/usr/bin --ro-bind $(abspath tests) /tests --ro-bind $(abspath $(SERVER)) /server --ro-bind $(abspath $(WM)) /wm $(DRIVES) \
		--bind $(abspath build/desktop/$@) /output /suite/tests/$(program)/desktop $(system)
