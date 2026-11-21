package tofu

import (
	"bytes"
	"fmt"
	"io"
	"os"
	"os/exec"
)

func Init() ([]byte, error) {
	printHeader("Init")
	return run("tofu", "init", "-upgrade")
}

func Plan() ([]byte, error) {
	printHeader("Plan")
	return run("tofu", "plan")
}

func Apply() ([]byte, error) {
	printHeader("Apply")
	return run("tofu", "apply", "-auto-approve")
}

func printHeader(header string) {
	fmt.Printf("\x1b[34m%s\x1b[0m\n", header)
	fmt.Printf("\x1b[34m%s\x1b[0m\n", "────────────────────────────────────────────────────────────────────────────")
}

func run(command string, args ...string) ([]byte, error) {
	cmd := exec.Command(command, args...)

	var buf bytes.Buffer
	w := io.MultiWriter(os.Stdout, &buf)
	cmd.Stdout = w
	cmd.Stderr = w

	err := cmd.Run()
	return buf.Bytes(), err
}
