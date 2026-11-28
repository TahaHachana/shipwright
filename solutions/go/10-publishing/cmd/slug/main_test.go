package main

import (
	"bytes"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"runtime"
	"strings"
	"testing"
)

// runSlug calls run in-process: fast, and no binary needed.
func runSlug(t *testing.T, stdin string, args ...string) (code int, stdout, stderr string) {
	t.Helper()
	var out, errOut bytes.Buffer
	code = run(args, strings.NewReader(stdin), &out, &errOut)
	return code, out.String(), errOut.String()
}

func TestCLI(t *testing.T) {
	tests := []struct {
		name       string
		stdin      string
		args       []string
		wantCode   int
		wantStdout string
		wantStderr string // substring
	}{
		{"argument", "", []string{"Hello, World!"}, 0, "hello-world\n", ""},
		{"several arguments", "", []string{"Hello", "big", "World"}, 0, "hello-big-world\n", ""},
		{"stdin lines", "First Post\nCrème Brûlée\n\n", nil, 0, "first-post\ncreme-brulee\n\n", ""},
		{"options", "", []string{"--sep", "_", "--max", "9", "--keep-case", "One Two Three"}, 0, "One_Two\n", ""},
		{"short options", "", []string{"-s", ".", "-m", "7", "one two three"}, 0, "one.two\n", ""},
		{"invalid separator", "", []string{"--sep", "x", "text"}, 2, "", "invalid separator"},
		{"multi-character separator", "", []string{"--sep=ab", "text"}, 2, "", "exactly one character"},
		{"negative max", "", []string{"--max", "-1", "text"}, 2, "", "must not be negative"},
		{"unknown flag", "", []string{"--nope"}, 2, "", "flag provided but not defined"},
		{"help", "", []string{"--help"}, 0, "", "Usage: slug"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			code, stdout, stderr := runSlug(t, tt.stdin, tt.args...)
			if code != tt.wantCode {
				t.Errorf("exit code = %d, want %d (stderr: %q)", code, tt.wantCode, stderr)
			}
			if stdout != tt.wantStdout {
				t.Errorf("stdout = %q, want %q", stdout, tt.wantStdout)
			}
			if !strings.Contains(stderr, tt.wantStderr) {
				t.Errorf("stderr = %q, want it to contain %q", stderr, tt.wantStderr)
			}
		})
	}
}

func TestVersion(t *testing.T) {
	code, stdout, _ := runSlug(t, "", "--version")
	if code != 0 || !strings.HasPrefix(stdout, "slug ") {
		t.Errorf("--version: code %d, stdout %q", code, stdout)
	}
}

// TestBinary builds the real executable and runs it once, to check what
// in-process tests can't: that main wires run to os.Exit and the real streams.
func TestBinary(t *testing.T) {
	if testing.Short() {
		t.Skip("builds a binary")
	}
	bin := filepath.Join(t.TempDir(), "slug")
	if runtime.GOOS == "windows" {
		bin += ".exe"
	}
	if out, err := exec.Command("go", "build", "-o", bin, ".").CombinedOutput(); err != nil {
		t.Fatalf("go build: %v\n%s", err, out)
	}

	cmd := exec.Command(bin, "--sep", "x", "text")
	cmd.Env = os.Environ()
	err := cmd.Run()
	var exitErr *exec.ExitError
	if !errors.As(err, &exitErr) || exitErr.ExitCode() != 2 {
		t.Fatalf("invalid separator: err = %v, want exit code 2", err)
	}

	out, err := exec.Command(bin, "--version").Output()
	if err != nil || strings.TrimSpace(string(out)) == "slug" {
		t.Fatalf("--version printed %q, %v", out, err)
	}

	cmd = exec.Command(bin)
	cmd.Stdin = strings.NewReader("Hello World\n")
	out, err = cmd.Output()
	if err != nil || string(out) != "hello-world\n" {
		t.Fatalf("stdin: got %q, %v", out, err)
	}
}
