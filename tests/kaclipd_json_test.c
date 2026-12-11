/* Unit tests for ka-clipd's history.json writer and its JSON helpers.
 *
 * The daemon source is included directly (main renamed) and only the storage
 * path is exercised, so no X server and no clipboard are involved.
 * Built with ASan/UBSan by tests/run.sh.
 */
#define main ka_clipd_main
#include "ka-clipd.c"
#undef main

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

static int failures;

static void
check(int cond, const char *msg)
{
	if (!cond) {
		fprintf(stderr, "clipd-json: FAIL %s\n", msg);
		failures++;
	}
}

static char *
read_file(const char *path)
{
	FILE *f = fopen(path, "rb");
	long sz;
	char *buf;

	if (!f)
		return NULL;
	fseek(f, 0, SEEK_END);
	sz = ftell(f);
	rewind(f);
	if (sz < 0) {
		fclose(f);
		return NULL;
	}
	buf = malloc((size_t)sz + 1);
	if (!buf) {
		fclose(f);
		return NULL;
	}
	buf[fread(buf, 1, (size_t)sz, f)] = '\0';
	fclose(f);
	return buf;
}

/* Count entries by walking the array with the production brace matcher. */
static int
entry_count(const char *json)
{
	const char *p = strchr(json, '{');
	int count = 0;

	while (p) {
		const char *end = find_matching_brace(p);
		if (!end)
			return -1;
		count++;
		p = strchr(end + 1, '{');
	}
	return count;
}

static int
looks_valid(const char *json)
{
	size_t len;

	if (!json || json[0] != '[')
		return 0;
	len = strlen(json);
	if (len < 4 || json[len - 2] != ']')
		return 0;
	return entry_count(json) >= 0;
}

static void
append_entry(const char *hash, const char *type, const char *summary,
             const char *path)
{
	snprintf(g_last_hash, sizeof(g_last_hash), "%s", hash);
	add_clip_entry(type, summary, path, "10x10", "1KB");
}

int
main(int argc, char **argv)
{
	char dir[PATH_MAX];
	char *json;
	char *esc;
	struct stat st;
	size_t i;
	char long_summary[501];
	char long_path[801];

	if (argc != 2) {
		fprintf(stderr, "usage: %s <scratch-dir>\n", argv[0]);
		return 2;
	}
	snprintf(dir, sizeof(dir), "%s", argv[1]);
	snprintf(g_history_file, sizeof(g_history_file), "%s/history.json", dir);
	snprintf(g_entries_dir, sizeof(g_entries_dir), "%s/entries", dir);
	mkdir(g_entries_dir, 0700);

	/* 1. Write into an empty/missing history file. */
	append_entry("hashA", "text", "hello", NULL);
	json = read_file(g_history_file);
	check(json != NULL, "history.json not created");
	check(looks_valid(json), "single entry is not valid JSON");
	check(json && entry_count(json) == 1, "expected exactly one entry");
	check(stat(g_history_file, &st) == 0 && (st.st_mode & 0777) == 0600,
	      "history.json is not mode 0600");
	free(json);

	/* 2. Append an entry whose strings contain } and " (newest first). */
	append_entry("hashB", "text", "a}b\"c", "/home/user/like/path/'quote");
	json = read_file(g_history_file);
	check(looks_valid(json), "two entries are not valid JSON");
	check(json && entry_count(json) == 2, "expected two entries");
	if (json) {
		char *first = strstr(json, "a}b");
		char *second = strstr(json, "hello");
		check(first && second && first < second, "newest entry is not first");
	}
	free(json);

	/* 3. Existing file is truncated: rewrite must stay valid. */
	{
		FILE *f = fopen(g_history_file, "wb");
		check(f != NULL, "cannot truncate history.json");
		if (f) {
			fputs("[{\"id\":\"broken\"", f);
			fclose(f);
		}
	}
	append_entry("hashC", "text", "after-truncated", NULL);
	json = read_file(g_history_file);
	check(looks_valid(json), "truncated history produced invalid JSON");
	check(json && entry_count(json) == 1, "truncated history should yield one entry");
	free(json);

	/* 4. Strings longer than the internal buffers stay valid JSON. */
	memset(long_summary, 's', sizeof(long_summary) - 1);
	long_summary[sizeof(long_summary) - 1] = '\0';
	memset(long_path, 'f', sizeof(long_path) - 1);
	long_path[sizeof(long_path) - 1] = '\0';
	append_entry("hashD", "image", long_summary, long_path);
	json = read_file(g_history_file);
	check(looks_valid(json), "long strings produced invalid JSON");
	check(json && entry_count(json) >= 1, "long entry missing");
	free(json);

	/* 4b. Escape-heavy long strings must not truncate the JSON object. */
	{
		char quoted_summary[201];
		char quoted_path[501];
		memset(quoted_summary, '"', sizeof(quoted_summary) - 1);
		quoted_summary[sizeof(quoted_summary) - 1] = '\0';
		memset(quoted_path, '"', sizeof(quoted_path) - 1);
		quoted_path[sizeof(quoted_path) - 1] = '\0';
		append_entry("hashE", "image", quoted_summary, quoted_path);
		json = read_file(g_history_file);
		check(looks_valid(json), "escape-heavy entry produced invalid JSON");
		free(json);
	}

	/* 5. escape_json: quotes, backslashes, newlines; CR dropped. */
	esc = escape_json("a\"b\\c\n\r\t", 0);
	check(esc != NULL && strcmp(esc, "a\\\"b\\\\c\\n\\t") == 0,
	      "escape_json output mismatch");
	free(esc);

	/* 6. find_matching_brace handles strings and escapes. */
	{
		const char *obj = "{\"a\":\"}\"}", *end = find_matching_brace(obj);
		check(end != NULL && end == obj + strlen(obj) - 1,
		      "brace inside a string confused the matcher");
	}
	check(find_matching_brace("{\"a\":1") == NULL,
	      "unterminated object should return NULL");
	check(find_matching_brace("not-an-object") == NULL,
	      "non-object should return NULL");
	check(find_matching_brace("{\"a\":\"\\\"}\"}") != NULL,
	      "escaped quote before a brace confused the matcher");

	/* 7. Every entry written so far must be parseable. */
	json = read_file(g_history_file);
	check(looks_valid(json), "final history is not valid JSON");
	free(json);

	if (failures == 0)
		printf("clipd-json: 8 groups passed\n");
	return failures == 0 ? 0 : 1;
}
