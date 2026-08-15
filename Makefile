CFLAGS ?= -Os -Wall -Wno-unused-parameter -Wextra -Wwrite-strings -Wno-string-plus-int
PREFIX ?= /usr
DESTDIR ?=

ALL = initialization initctl

all: $(ALL)

initialization: initialization.c initialization.h
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -o $@ $<

initctl: initctl.c initialization.h
	$(CC) $(CPPFLAGS) $(CFLAGS) $(LDFLAGS) -o $@ $< -lm

# A static build is the useful one for pid 1: it has to run before any
# filesystem holding a shared library is necessarily mounted.
static:
	$(MAKE) all CFLAGS="$(CFLAGS) -ffunction-sections -fdata-sections \
		-Wl,--gc-sections -fno-stack-protector" LDFLAGS="-static"

install: all
	install -Dm755 initialization $(DESTDIR)$(PREFIX)/bin/initialization
	install -Dm755 initctl        $(DESTDIR)$(PREFIX)/bin/initctl
	install -Dm755 service        $(DESTDIR)$(PREFIX)/bin/service
	install -Dm644 initialization.8 $(DESTDIR)$(PREFIX)/share/man/man8/initialization.8
	install -Dm644 initctl.1        $(DESTDIR)$(PREFIX)/share/man/man1/initctl.1
	install -dm755 $(DESTDIR)/etc/initialization
	# initctl acts as each of these when invoked under the name, so they
	# are links rather than four more programs that each reimplement
	# talking to pid 1.
	for l in poweroff reboot halt shutdown; do \
		ln -sf initctl $(DESTDIR)$(PREFIX)/bin/$$l; \
	done

clean:
	rm -f $(ALL)

.PHONY: all static install clean
