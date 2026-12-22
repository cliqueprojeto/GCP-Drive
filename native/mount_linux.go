package main

import (
	"os"
	"os/exec"
	"strings"
)

const fuseError = "Não foi possível montar a unidade. Verifique se o FUSE 3 está instalado."

func forceUnmount(path string) { _ = exec.Command("fusermount3", "-u", "-z", path).Run() }
func mounted(path string) bool {
	data, _ := os.ReadFile("/proc/self/mountinfo")
	escaped := strings.NewReplacer(" ", `\040`, "\t", `\011`, "\n", `\012`, `\`, `\134`).Replace(path)
	for _, line := range strings.Split(string(data), "\n") {
		if fields := strings.Fields(line); len(fields) > 4 && fields[4] == escaped {
			return true
		}
	}
	return false
}
