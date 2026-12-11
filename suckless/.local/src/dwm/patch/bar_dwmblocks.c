#include <fcntl.h>
#include <signal.h>
#include <unistd.h>
#include <stdlib.h>
#include <stdio.h>
#include <string.h>

static int statussig;
pid_t statuspid = -1;

static int
pid_is_dwmblocks(pid_t pid)
{
	char path[64], comm[32];
	ssize_t n;

	snprintf(path, sizeof(path), "/proc/%ld/comm", (long)pid);
	int fd = open(path, O_RDONLY);
	if (fd < 0)
		return 0;
	n = read(fd, comm, sizeof(comm) - 1);
	close(fd);
	if (n <= 0)
		return 0;
	comm[n] = '\0';
	comm[strcspn(comm, "\n")] = '\0';

	return strcmp(comm, "dwmblocks") == 0;
}

static int
state_pid_path(char *out, size_t len)
{
	const char *runtime_dir = getenv("XDG_RUNTIME_DIR");
	const char *state_home = getenv("XDG_STATE_HOME");
	const char *home = getenv("HOME");
	int n;

	if (runtime_dir && runtime_dir[0])
		n = snprintf(out, len, "%s/dwmblocks/dwmblocks.pid", runtime_dir);
	else if (state_home && state_home[0])
		n = snprintf(out, len, "%s/ka/dwmblocks.pid", state_home);
	else if (home && home[0])
		n = snprintf(out, len, "%s/.local/state/ka/dwmblocks.pid", home);
	else
		return -1;

	return (n < 0 || (size_t)n >= len) ? -1 : 0;
}

pid_t
getstatusbarpid(void)
{
	char buf[256];

	if (statuspid > 0) {
		if (pid_is_dwmblocks(statuspid) && kill(statuspid, 0) == 0)
			return statuspid;
		statuspid = -1;
	}

	/* Fast path: read PID file from $XDG_RUNTIME_DIR or the user state dir. */
	if (state_pid_path(buf, sizeof(buf)) != 0)
		return -1;

	int fd = open(buf, O_RDONLY);
	if (fd >= 0) {
		ssize_t n = read(fd, buf, sizeof(buf) - 1);
		close(fd);
		if (n > 0) {
			buf[n] = 0;
			pid_t pid = (pid_t)strtol(buf, NULL, 10);
			if (pid > 0 && pid_is_dwmblocks(pid) && kill(pid, 0) == 0) {
				statuspid = pid;
				return statuspid;
			}
		}
	}

	return -1;
}

void
sigstatusbar(const Arg *arg)
{
	union sigval sv;

	if (!statussig)
		return;
	if ((statuspid = getstatusbarpid()) <= 0)
		return;

	sv.sival_int = arg->i;
	sigqueue(statuspid, SIGRTMIN+statussig, sv);
}

void
volume_change(const Arg *arg)
{
	pid_t pid = fork();
	if (pid == 0) {
		if (dpy)
			close(ConnectionNumber(dpy));
		setsid();
		int devnull = open("/dev/null", O_RDWR);
		if (devnull >= 0) {
			dup2(devnull, STDIN_FILENO);
			dup2(devnull, STDOUT_FILENO);
			dup2(devnull, STDERR_FILENO);
			close(devnull);
		}

		const char *backend = getenv("AUDIO_BACKEND");
		int use_alsa = (backend && !strcmp(backend, "alsa")) || (access("/usr/bin/wpctl", X_OK) != 0);

		if (use_alsa) {
			if (arg->i == 0) {
				execlp("amixer", "amixer", "sset", "Master", "toggle", (char *)NULL);
			} else if (arg->i > 0) {
				char step[16];
				snprintf(step, sizeof(step), "%d%%+", arg->i);
				execlp("amixer", "amixer", "sset", "Master", step, (char *)NULL);
			} else {
				char step[16];
				snprintf(step, sizeof(step), "%d%%-", -arg->i);
				execlp("amixer", "amixer", "sset", "Master", step, (char *)NULL);
			}
		} else {
			if (arg->i == 0) {
				execlp("wpctl", "wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle", (char *)NULL);
			} else if (arg->i > 0) {
				char step[16];
				snprintf(step, sizeof(step), "%d%%+", arg->i);
				execlp("wpctl", "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", step, (char *)NULL);
			} else {
				char step[16];
				snprintf(step, sizeof(step), "%d%%-", -arg->i);
				execlp("wpctl", "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", step, (char *)NULL);
			}
		}
		_exit(127);
	}

	/* Direct statusbar signaling: 0 pkill, 0 /proc scan */
	pid_t sb_pid = getstatusbarpid();
	if (sb_pid > 0) {
		sigqueue(sb_pid, SIGRTMIN + 11, (union sigval){.sival_int = 0});
	}
}

void
mic_toggle(const Arg *arg)
{
	pid_t pid = fork();
	if (pid == 0) {
		if (dpy)
			close(ConnectionNumber(dpy));
		setsid();
		int devnull = open("/dev/null", O_RDWR);
		if (devnull >= 0) {
			dup2(devnull, STDIN_FILENO);
			dup2(devnull, STDOUT_FILENO);
			dup2(devnull, STDERR_FILENO);
			close(devnull);
		}

		const char *backend = getenv("AUDIO_BACKEND");
		int use_alsa = (backend && !strcmp(backend, "alsa")) || (access("/usr/bin/wpctl", X_OK) != 0);

		if (use_alsa) {
			execlp("amixer", "amixer", "sset", "Capture", "toggle", (char *)NULL);
		} else {
			execlp("wpctl", "wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle", (char *)NULL);
		}
		_exit(127);
	}
}
