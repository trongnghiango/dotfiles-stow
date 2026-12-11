/* Regression + libFuzzer harness for the status2d parser (drawstatusbar).
 *
 * The drawing layer is stubbed, so only parsing and colour handling run and no
 * X server is needed. Built with ASan/UBSan by tests/run.sh; never installed.
 *
 *   cc ... -Dmain=dwm_main status2d_test.c   -> regression suite
 *   cc ... -DSTATUS2D_FUZZ -fsanitize=fuzzer -> fuzz target
 */
#define main dwm_main
#include "dwm.c"
#undef main

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ---- drawing layer stubs (kept in sync with drw.h) ---- */
int
drw_text(Drw *d, int x, int y, unsigned int w, unsigned int h,
         unsigned int lpad, const char *text, int invert, Bool markup)
{
	(void)d; (void)x; (void)y; (void)w; (void)h;
	(void)lpad; (void)text; (void)invert; (void)markup;
	return 0;
}

void
drw_rect(Drw *d, int x, int y, unsigned int w, unsigned int h, int filled, int invert)
{
	(void)d; (void)x; (void)y; (void)w; (void)h; (void)filled; (void)invert;
}

void
drw_setscheme(Drw *d, Clr *sc)
{
	if (d)
		d->scheme = sc;
}

unsigned int
drw_fontset_getwidth(Drw *d, const char *text, Bool markup)
{
	(void)d; (void)text; (void)markup;
	return 0;
}

void
drw_clr_create(Drw *d, Clr *dest, const char *clrname)
{
	(void)d; (void)clrname;
	if (dest)
		memset(dest, 0, sizeof(*dest));
}

static Clr scheme_data[LENGTH(colors) + 1][3];
static Clr *scheme_ptrs[LENGTH(colors) + 1];
static Drw fake_drw;

static void
harness_init(void)
{
	static int ready = 0;

	if (ready)
		return;
	for (int i = 0; i <= LENGTH(colors); i++)
		scheme_ptrs[i] = scheme_data[i];
	scheme = scheme_ptrs;
	memset(&fake_drw, 0, sizeof(fake_drw));
	fake_drw.scheme = scheme_data[0];
	drw = &fake_drw;
	bh = 20;
	lrpad = 4;
	ready = 1;
}

/* Our drw_clr_create stub never allocates real X resources, so reset the hex
 * cache per input instead of letting it hit XftColorFree(NULL). The parser
 * behaviour under test is unaffected by the cache contents. */
static void
harness_reset(void)
{
	for (int i = 0; i < HEX_CACHE_SIZE; i++)
		hex_cache[i].used = 0;
}

static void
run_status(const char *text)
{
	BarArg arg;

	memset(&arg, 0, sizeof(arg));
	harness_init();
	harness_reset();
	drawstatusbar(&arg, (char *)text);
}

#ifdef STATUS2D_FUZZ
int
LLVMFuzzerTestOneInput(const uint8_t *data, size_t size)
{
	char *buf;

	if (size == 0 || size > 8192)
		return 0;
	buf = malloc(size + 1);
	if (!buf)
		return 0;
	memcpy(buf, data, size);
	buf[size] = '\0';
	run_status(buf);
	free(buf);
	return 0;
}
#else
int
main(void)
{
	static char long_text[4096];
	const char *cases[] = {
		"^r",
		"^r1,2",
		"^r1,2,3,4",
		"^r1,2,3,4,5,6^",
		"^c#ff",
		"^c#ff0000^abc",
		"^C-1^",
		"^B-99^",
		"^C99^",
		"^B-200^",
		"^t^",
		"^",
		"^^",
		"plain text",
		"^r1,2,3,4^after",
	};

	memset(long_text, 'a', sizeof(long_text) - 2);
	long_text[sizeof(long_text) - 2] = '^';
	long_text[sizeof(long_text) - 1] = '\0';

	for (size_t i = 0; i < LENGTH(cases); i++)
		run_status(cases[i]);
	run_status(long_text);

	printf("status2d: %zu regression cases + 1 long buffer\n", LENGTH(cases));
	return 0;
}
#endif
