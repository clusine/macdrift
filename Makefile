SHELL := /bin/zsh

PREFIX ?= /usr/local
DESTDIR ?=

BINDIR := $(PREFIX)/bin
LIBEXECDIR := $(PREFIX)/libexec/macdrift
COMMAND_LINK := ../libexec/macdrift/macdrift

.PHONY: build app install uninstall clean

build:
	./build-helper.sh

app:
	./build-app.sh

install:
	@set -e; \
	command_path="$(DESTDIR)$(BINDIR)/macdrift"; \
	if [[ -e "$$command_path" || -L "$$command_path" ]]; then \
		existing_link="$$(/usr/bin/readlink "$$command_path" 2>/dev/null || true)"; \
		if [[ "$$existing_link" != "$(COMMAND_LINK)" ]]; then \
			print -u2 -- "Error: $$command_path already exists and is not managed by MacDrift."; \
			exit 1; \
		fi; \
	fi; \
	temp_dir="$$(/usr/bin/mktemp -d /private/tmp/macdrift-build.XXXXXX)"; \
	trap 'case "$$temp_dir" in /private/tmp/macdrift-build.*) /bin/rm -rf -- "$$temp_dir" ;; esac' EXIT; \
	./build-helper.sh "$$temp_dir/wifi-disconnect"; \
	/usr/bin/install -d "$(DESTDIR)$(BINDIR)" "$(DESTDIR)$(LIBEXECDIR)"; \
	/usr/bin/install -m 755 ./macdrift "$(DESTDIR)$(LIBEXECDIR)/macdrift"; \
	/usr/bin/install -m 755 "$$temp_dir/wifi-disconnect" "$(DESTDIR)$(LIBEXECDIR)/wifi-disconnect"; \
	/bin/ln -sfn "$(COMMAND_LINK)" "$$command_path"; \
	print -- "Installed: $(BINDIR)/macdrift"

uninstall:
	@set -e; \
	command_path="$(DESTDIR)$(BINDIR)/macdrift"; \
	if [[ -L "$$command_path" ]]; then \
		existing_link="$$(/usr/bin/readlink "$$command_path")"; \
		if [[ "$$existing_link" != "$(COMMAND_LINK)" ]]; then \
			print -u2 -- "Error: $$command_path is not managed by MacDrift."; \
			exit 1; \
		fi; \
		/bin/rm -f -- "$$command_path"; \
	elif [[ -e "$$command_path" ]]; then \
		print -u2 -- "Error: $$command_path is not managed by MacDrift."; \
		exit 1; \
	fi; \
	/bin/rm -f -- "$(DESTDIR)$(LIBEXECDIR)/macdrift" "$(DESTDIR)$(LIBEXECDIR)/wifi-disconnect"; \
	/bin/rmdir "$(DESTDIR)$(LIBEXECDIR)" 2>/dev/null || true; \
	print -- "Uninstalled: $(BINDIR)/macdrift"

clean:
	/bin/rm -f -- ./.build/wifi-disconnect
	/bin/rmdir ./.build 2>/dev/null || true
