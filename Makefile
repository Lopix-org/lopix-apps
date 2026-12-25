# Lopix apps: Larp, Explorer and Lopad. Quick tests: make -f quick.mk quick
include dependencies.lock
FICSH_ROOT ?= $(HOME)/Desktop/FicshScript
FICSHC ?= $(if $(wildcard $(FICSH_ROOT)/build/ficshc),$(FICSH_ROOT)/build/ficshc,ficshc)
LOPIX_LIBS_REPO ?= ../lopix-libs
MEMORY ?= fast
BUILD := build/$(MEMORY)
LIBS := build/lopix-libs-$(LOPIX_LIBS_REV)
AUDIT := --mem-warnings-as-errors --mem-strict-static -Wmem-unchecked-alloc
FLAGS ?= -O2 --memory=$(MEMORY)
COMPILE = $(FICSHC) -I src -I tests -I $(LIBS)/src -I $(FICSH_ROOT) $(FLAGS) $(AUDIT)
SOURCES := $(wildcard src/*/*.fsc)
unexport DISPLAY XAUTHORITY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
ISOLATE = bwrap --die-with-parent --unshare-all --clearenv --ro-bind /usr /usr --ro-bind /etc /etc \
	--ro-bind /lib /lib --ro-bind /lib64 /lib64 --symlink usr/bin /bin --dev /dev --proc /proc --tmpfs /tmp \
	--dir /tmp/home --setenv HOME /tmp/home --setenv XDG_CONFIG_HOME /tmp/home --setenv PATH /usr/bin \
	--setenv XDG_CACHE_HOME /tmp/home --setenv LOPIX_ISOLATED 1 --ro-bind $(abspath $(BUILD)) /suite

PREFIX ?= /usr/local
SHARE := $(DESTDIR)$(PREFIX)/share

.PHONY: all clean larp run install
all: larp
larp: $(BUILD)/src/larp/main
# Opens it on your desktop: make run
run: larp
	$(BUILD)/src/larp/main
install: larp
	install -Dm755 $(BUILD)/src/larp/main $(DESTDIR)$(PREFIX)/bin/larp
	install -Dm644 data/org.lopix.Larp.desktop $(SHARE)/applications/org.lopix.Larp.desktop
	install -Dm644 data/org.lopix.Larp.svg $(SHARE)/icons/hicolor/scalable/apps/org.lopix.Larp.svg
# The libraries of the commit in dependencies.lock, never of a working copy.
$(LIBS)/.ready: dependencies.lock
	mkdir -p $(LIBS)
	git -C $(LOPIX_LIBS_REPO) archive --format=tar --output=$(abspath $(LIBS)).tar $(LOPIX_LIBS_REV) src
	tar -xf $(LIBS).tar -C $(LIBS)
	rm $(LIBS).tar
	touch $@
$(BUILD)/%: %.fsc $(SOURCES) $(LIBS)/.ready Makefile
	mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp
	mv $@.tmp $@
clean:
	rm -rf build
