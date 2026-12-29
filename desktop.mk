# The applications on a private desktop with a real window manager:
#   make -j2 -f desktop.mk larp-lopix larp-sonic
#   make -j2 -f desktop.mk explorer-lopix explorer-sonic
#   make -j2 -f desktop.mk lopad-lopix lopad-sonic
#   make -j2 -f desktop.mk crisp-lopix crisp-sonic helix-lopix helix-sonic
#   make -j2 -f desktop.mk taskmanager-lopix taskmanager-sonic
# Pictures are in build/desktop.
include Makefile
SERVER ?= ../lopix-server/build/lopix-server
WM ?= ../lopix-desktop/build/lopix-wm
RECORDER ?= ../lopix-desktop/build/lopix-recorder
# Another drive. The helper of administrator mode is in /stage, and pkexec is a pretended one.
# Only the administrator walk of Explorer needs tests/explorer/pretend.fsc.
DRIVES := --tmpfs /other --size 4194304 --tmpfs /small
system = $(lastword $(subst -, ,$@))
program = $(firstword $(subst -, ,$@))

ALL := $(APPS:%=%-lopix) $(APPS:%=%-sonic)
.PHONY: $(ALL)
$(foreach app,$(APPS),$(eval $(app)-lopix $(app)-sonic: $(BUILD)/tests/$(app)/desktop))
# All are installed there, and two copies of make must not build the same one.
$(ALL): $(APPS) explorer-admin $(BUILD)/tests/explorer/pkexec
explorer-lopix explorer-sonic: $(BUILD)/tests/explorer/pretend
explorer-lopix explorer-sonic: ADMIN_TEST = install -m755 $(BUILD)/tests/explorer/pretend build/stage-$@/bin/lopix-explorer
$(ALL):
	mkdir -p build/desktop/$@
	$(MAKE) -s install install-explorer-admin DESTDIR=$(abspath build/stage-$@) PREFIX=
	update-desktop-database build/stage-$@/share/applications
	$(ADMIN_TEST)
	timeout -k 3s 100s $(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv QT_QPA_PLATFORM xcb --setenv LIBGL_ALWAYS_SOFTWARE 1 \
		--perms 1777 --dir /tmp/.X11-unix --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--setenv XDG_DATA_DIRS /stage/share:/usr/local/share:/usr/share --ro-bind $(abspath build/stage-$@/bin) /apps --ro-bind $(abspath build/stage-$@) /stage --ro-bind $(abspath $(BUILD)/tests/explorer/pkexec) /usr/bin/pkexec --setenv PATH /apps:/usr/bin --ro-bind $(abspath tests) /tests --ro-bind $(abspath $(SERVER)) /server --ro-bind $(abspath $(WM)) /wm $(DRIVES) \
		--bind $(abspath build/desktop/$@) /output /suite/tests/$(program)/desktop $(system)

# The private capture and virtual audio device disappear with the sandbox.
.PHONY: crisp-recording
$(BUILD)/tests/crisp/recording: tests/help/desk.fsc
crisp-recording: $(BUILD)/tests/crisp/recording crisp
	mkdir -p build/desktop/$@
	$(MAKE) -s install-crisp DESTDIR=$(abspath build/stage-$@) PREFIX=
	update-desktop-database build/stage-$@/share/applications
	$(ISOLATE) --chdir /tmp/home --setenv LANG C.UTF-8 --setenv LIBGL_ALWAYS_SOFTWARE 1 \
		--ro-bind $(abspath build/stage-$@/share) /tmp/home/.local/share --ro-bind $(abspath build/stage-$@/bin) /apps \
		--setenv PATH /apps:/usr/bin --bind $(abspath build/desktop/$@) /output \
		--perms 1777 --dir /tmp/.X11-unix --perms 0700 --dir /tmp/runtime --setenv XDG_RUNTIME_DIR /tmp/runtime \
		--ro-bind $(abspath $(SERVER)) /server --ro-bind $(abspath $(WM)) /wm --ro-bind $(abspath $(RECORDER)) /recorder \
		/usr/bin/timeout 30 /usr/bin/dbus-run-session -- /suite/tests/crisp/recording
