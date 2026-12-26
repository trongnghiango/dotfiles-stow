#include "main.h"

#include <errno.h>
#include <fcntl.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <signal.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/wait.h>

static char g_pid_path[256] = {0};

static void remove_pid_file(void) {
    if (g_pid_path[0]) {
        unlink(g_pid_path);
    }
}

/* mkdir -p: create every missing parent (XDG_STATE_HOME may not exist). */
static int mkdir_p(const char *path) {
    char tmp[256];
    size_t len = strlen(path);

    if (len == 0 || len >= sizeof(tmp)) {
        return -1;
    }
    memcpy(tmp, path, len + 1);

    for (char *p = tmp + 1; *p; ++p) {
        if (*p != '/') {
            continue;
        }
        *p = '\0';
        if (mkdir(tmp, 0700) != 0 && errno != EEXIST) {
            return -1;
        }
        *p = '/';
    }

    if (mkdir(tmp, 0700) != 0 && errno != EEXIST) {
        return -1;
    }

    return 0;
}

/* State directory shared with dwm (bar_dwmblocks) and ka-pop: never /tmp. */
static int resolve_state_dir(char *out, size_t len) {
    const char *runtime_dir = getenv("XDG_RUNTIME_DIR");
    const char *state_home = getenv("XDG_STATE_HOME");
    const char *home = getenv("HOME");
    int n;

    if (runtime_dir && runtime_dir[0]) {
        n = snprintf(out, len, "%s/dwmblocks", runtime_dir);
    } else if (state_home && state_home[0]) {
        n = snprintf(out, len, "%s/ka", state_home);
    } else if (home && home[0]) {
        n = snprintf(out, len, "%s/.local/state/ka", home);
    } else {
        return -1;
    }
    if (n < 0 || (size_t)n >= len) {
        return -1;
    }

    if (mkdir_p(out) != 0) {
        return -1;
    }

    return 0;
}

static void create_pid_file(void) {
    char dir[224];

    if (resolve_state_dir(dir, sizeof(dir)) != 0) {
        return;
    }
    if (snprintf(g_pid_path, sizeof(g_pid_path), "%s/dwmblocks.pid", dir)
        >= (int)sizeof(g_pid_path)) {
        g_pid_path[0] = '\0';
        return;
    }

    int fd = open(g_pid_path, O_WRONLY | O_CREAT | O_TRUNC | O_NOFOLLOW, 0600);
    if (fd < 0) {
        g_pid_path[0] = '\0';
        return;
    }

    FILE *f = fdopen(fd, "w");
    if (f) {
        fprintf(f, "%d\n", getpid());
        fclose(f);
        atexit(remove_pid_file);
    } else {
        close(fd);
        unlink(g_pid_path);
        g_pid_path[0] = '\0';
    }
}

#include "block.h"
#include "cli.h"
#include "config.h"
#include "signal-handler.h"
#include "status.h"
#include "timer.h"
#include "util.h"
#include "watcher.h"
#include "x11.h"

static int init_blocks(block *const blocks, const unsigned short block_count) {
    for (unsigned short i = 0; i < block_count; ++i) {
        block *const block = &blocks[i];
        if (block_init(block) != 0) {
            return 1;
        }
    }

    return 0;
}

static int deinit_blocks(block *const blocks,
                         const unsigned short block_count) {
    for (unsigned short i = 0; i < block_count; ++i) {
        block *const block = &blocks[i];
        if (block_deinit(block) != 0) {
            return 1;
        }
    }

    return 0;
}

static int execute_blocks(block *const blocks,
                          const unsigned short block_count,
                          const timer *const timer) {
    for (unsigned short i = 0; i < block_count; ++i) {
        block *const block = &blocks[i];
        if (!timer_must_run_block(timer, block)) {
            continue;
        }

        if (block_execute(&blocks[i], 0) != 0) {
            return 1;
        }
    }

    return 0;
}

static int trigger_event(block *const blocks, const unsigned short block_count,
                         timer *const timer) {
    if (execute_blocks(blocks, block_count, timer) != 0) {
        return 1;
    }

    if (timer_arm(timer) != 0) {
        return 1;
    }

    return 0;
}

static int refresh_callback(block *const blocks,
                            const unsigned short block_count) {
    if (execute_blocks(blocks, block_count, NULL) != 0) {
        return 1;
    }

    return 0;
}

static int event_loop(block *const blocks, const unsigned short block_count,
                      const bool is_debug_mode,
                      x11_connection *const connection,
                      signal_handler *const signal_handler) {
    timer timer = timer_new(blocks, block_count);

    // Kickstart the event loop with an initial execution.
    if (trigger_event(blocks, block_count, &timer) != 0) {
        return 1;
    }

    watcher watcher;
    if (watcher_init(&watcher, blocks, block_count, signal_handler->fd) != 0) {
        return 1;
    }

    status status = status_new(blocks, block_count);
    // Write initial status immediately at startup without waiting for an event
    (void)status_update(&status);
    (void)status_write(&status, is_debug_mode, connection);

    bool is_alive = true;
    while (is_alive) {
        if (watcher_poll(&watcher, -1) != 0) {
            return 1;
        }

        if (watcher.got_signal) {
            is_alive = signal_handler_process(signal_handler, &timer) == 0;
        }

        for (unsigned short i = 0; i < watcher.active_block_count; ++i) {
            (void)block_update(&blocks[watcher.active_blocks[i]]);
        }

        const bool has_status_changed = status_update(&status);
        if (has_status_changed &&
            status_write(&status, is_debug_mode, connection) != 0) {
            return 1;
        }
    }

    return 0;
}

static void sigchld_handler(int sig) {
    (void)sig;
    int saved_errno = errno;
    while (waitpid(-1, NULL, WNOHANG) > 0);
    errno = saved_errno;
}

int main(const int argc, const char *const argv[]) {
    // Non-blocking SIGCHLD handler to reap background jobs without breaking pclose()
    struct sigaction sa;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_RESTART | SA_NOCLDSTOP;
    sa.sa_handler = sigchld_handler;
    sigaction(SIGCHLD, &sa, NULL);

    create_pid_file();

    const cli_arguments cli_args = cli_parse_arguments(argv, argc);
    if (errno != 0) {
        return 1;
    }

    x11_connection *const connection = x11_connection_open();
    if (connection == NULL) {
        return 1;
    }

#define BLOCK(icon, command, interval, signal) \
    block_new(icon, command, interval, signal),
    block blocks[BLOCK_COUNT] = {BLOCKS(BLOCK)};
#undef BLOCK
    const unsigned short block_count = LEN(blocks);

    int status = 0;
    if (init_blocks(blocks, block_count) != 0) {
        status = 1;
        goto x11_close;
    }

    signal_handler signal_handler = signal_handler_new(
        blocks, block_count, refresh_callback, trigger_event);
    if (signal_handler_init(&signal_handler) != 0) {
        status = 1;
        goto deinit_blocks;
    }

    if (event_loop(blocks, block_count, cli_args.is_debug_mode, connection,
                   &signal_handler) != 0) {
        status = 1;
    }

    if (signal_handler_deinit(&signal_handler) != 0) {
        status = 1;
    }

deinit_blocks:
    if (deinit_blocks(blocks, block_count) != 0) {
        status = 1;
    }

x11_close:
    x11_connection_close(connection);

    return status;
}
