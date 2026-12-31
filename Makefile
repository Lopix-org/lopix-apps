# Lopix apps. Quick tests: make -f quick.mk quick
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
SOURCES := $(wildcard src/*/*.fsc) VERSION
unexport DISPLAY XAUTHORITY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS
ISOLATE = bwrap --die-with-parent --unshare-all --clearenv --ro-bind /usr /usr --ro-bind /etc /etc \
	--ro-bind /lib /lib --ro-bind /lib64 /lib64 --symlink usr/bin /bin --dev /dev --proc /proc --tmpfs /tmp \
	--dir /tmp/home --setenv HOME /tmp/home --setenv XDG_CONFIG_HOME /tmp/home --setenv PATH /usr/bin \
	--setenv XDG_CACHE_HOME /tmp/home --setenv LOPIX_ISOLATED 1 --ro-bind $(abspath $(BUILD)) /suite

PREFIX ?= /usr/local
SHARE := $(DESTDIR)$(PREFIX)/share

APPS := larp explorer lopad crisp helix taskmanager
.PHONY: all clean $(APPS) run $(APPS:%=run-%) install $(APPS:%=install-%)
all: $(APPS)
$(APPS): %: $(BUILD)/src/%/main
# Opens it on your desktop: make run-explorer
run: run-larp
# Only the interactive program inherits the invoking X11 session.
$(APPS:%=run-%): private export DISPLAY := $(DISPLAY)
$(APPS:%=run-%): private export XAUTHORITY := $(XAUTHORITY)
$(APPS:%=run-%): private export DBUS_SESSION_BUS_ADDRESS := $(DBUS_SESSION_BUS_ADDRESS)
$(APPS:%=run-%): run-%: %
	$(BUILD)/src/$*/main
install: $(APPS:%=install-%)
.PHONY: install-licenses
install-licenses: $(LIBS)/.ready
	install -Dm644 -t "$(SHARE)/licenses/lopix-apps" LICENSE NOTICE
	install -Dm644 -t "$(SHARE)/licenses/lopix-apps/lopix-libs" $(LIBS)/LICENSE $(LIBS)/NOTICE
NAME_larp := Larp
NAME_explorer := Explorer
NAME_lopad := Lopad
NAME_crisp := Crisp
NAME_helix := Helix
NAME_taskmanager := TaskManager
$(APPS:%=install-%): install-%: % install-licenses
	install -Dm755 $(BUILD)/src/$*/main $(DESTDIR)$(PREFIX)/bin/lopix-$*
	install -Dm644 data/org.lopix.$(NAME_$*).desktop $(SHARE)/applications/org.lopix.$(NAME_$*).desktop
	install -Dm644 data/org.lopix.$(NAME_$*).svg $(SHARE)/icons/hicolor/scalable/apps/org.lopix.$(NAME_$*).svg
# Administrator mode of Explorer: a helper that runs as root after a password. It is not
# part of install. Without it Explorer says that the mode is not installed.
HELPER := $(PREFIX)/lib/lopix/explorer-admin
.PHONY: explorer-admin install-explorer-admin safe-prefix
explorer-admin: $(BUILD)/src/explorer_admin/main
# Whoever can write to a folder above the helper could become root with it, and Explorer
# refuses such a helper. A package is only collected in DESTDIR, so that is not asked.
folders = $(if $(patsubst %/,%,$1),$1 $(call folders,$(patsubst %/,%,$(dir $1))),/)
UNSAFE = $(shell find $(wildcard $(call folders,$(PREFIX)/lib/lopix) $(call folders,$(PREFIX)/share/polkit-1/actions)) \
	-maxdepth 0 \( ! -type d -o ! -uid 0 -o -perm /022 \))
safe-prefix:
ifeq ($(filter-out /,$(DESTDIR)),)
	$(if $(filter-out 0 1,$(words $(PREFIX)))$(filter-out /%,$(PREFIX)),$(error Not installed: PREFIX must be one path that begins with /))
	$(if $(UNSAFE),$(error Not installed: $(firstword $(UNSAFE)) must be a folder of root that nobody else can write to. Choose another PREFIX, such as /usr))
endif
install-explorer-admin: safe-prefix explorer-admin install-licenses
	install -Dm755 $(BUILD)/src/explorer_admin/main $(DESTDIR)$(HELPER)
	install -d $(SHARE)/polkit-1/actions
	sed 's|@HELPER@|$(HELPER)|' data/org.lopix.Explorer.policy > $(SHARE)/polkit-1/actions/org.lopix.Explorer.policy
	chmod 644 $(SHARE)/polkit-1/actions/org.lopix.Explorer.policy
# The libraries of the commit in dependencies.lock, never of a working copy.
$(LIBS)/.ready: dependencies.lock
	mkdir -p $(LIBS)
	git -C $(LOPIX_LIBS_REPO) archive --format=tar --output=$(abspath $(LIBS)).tar $(LOPIX_LIBS_REV) src LICENSE NOTICE
	tar -xf $(LIBS).tar -C $(LIBS)
	rm $(LIBS).tar
	touch $@
$(BUILD)/src/crisp/main $(BUILD)/tests/crisp/window $(BUILD)/tests/crisp/desktop: data/org.lopix.Crisp.svg
$(BUILD)/src/helix/main $(BUILD)/tests/helix/window $(BUILD)/tests/helix/desktop: data/org.lopix.Helix.svg
$(BUILD)/tests/crisp/window $(BUILD)/tests/crisp/desktop: tests/crisp/fixtures.fsc tests/crisp/shore.svg
$(APPS:%=$(BUILD)/tests/%/desktop): tests/help/desk.fsc
$(BUILD)/%: %.fsc $(SOURCES) $(LIBS)/.ready Makefile
	mkdir -p $(@D)
	$(COMPILE) $< -o $@.tmp
	mv $@.tmp $@
clean:
	rm -rf build
