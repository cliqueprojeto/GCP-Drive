package main

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"

	"context"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"regexp"
	"runtime"
	"strconv"

	"time"
)

const internalRepo = "cliqueprojeto/GCP-Drive-Releases"

// GUI applications on macOS do not inherit the login shell's Homebrew PATH.
func github(ctx context.Context, args ...string) *exec.Cmd {
	bin := "gh"
	if runtime.GOOS == "darwin" {
		for _, file := range []string{"/opt/homebrew/bin/gh", "/usr/local/bin/gh"} {
			if info, e := os.Stat(file); e == nil && info.Mode().IsRegular() {
				bin = file
				break
			}
		}
	}
	cmd := exec.CommandContext(ctx, bin, args...)
	cmd.Env = append(os.Environ(), "GH_HOST=github.com", "GH_PROMPT_DISABLED=1", "GH_NO_UPDATE_NOTIFIER=1")
	return cmd
}

var stableTag = regexp.MustCompile(`^v(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})$`)

type updateAsset struct {
	Name, Digest string
	Size         int64
}
type githubRelease struct {
	Tag               string `json:"tag_name"`
	Draft, Prerelease bool
	Assets            []updateAsset
}

func packageType() string {
	if runtime.GOOS != "linux" {
		return runtime.GOOS
	}
	for _, p := range []struct {
		exe, kind string
		args      []string
	}{
		{"/usr/bin/dpkg-query", "deb", []string{"-S", "/usr/bin/gcp-drive"}},
		{"/usr/bin/rpm", "rpm", []string{"-qf", "/usr/bin/gcp-drive"}},
		{"/usr/bin/pacman", "arch", []string{"-Qo", "/usr/bin/gcp-drive"}},
	} {
		if exec.Command(p.exe, p.args...).Run() == nil {
			return p.kind
		}
	}
	return ""
}
func (r githubRelease) selectAsset(kind, arch string) (updateAsset, error) {
	if r.Draft || r.Prerelease || !stableTag.MatchString(r.Tag) || !newer(r.Tag, "v"+version) {
		return updateAsset{}, nil
	}
	v := r.Tag[1:]
	names := map[string]string{
		"windows/amd64": "GCP-Drive-" + v + "-instalador.exe",
		"darwin/amd64":  "GCP-Drive-" + v + "-x86_64.dmg",
		"darwin/arm64":  "GCP-Drive-" + v + "-arm64.dmg",
		"deb/amd64":     "gcp-drive_" + v + "-1_amd64.deb",
		"rpm/amd64":     "gcp-drive-" + v + "-1.x86_64.rpm",
		"arch/amd64":    "gcp-drive-" + v + "-1-x86_64.pkg.tar.zst",
	}
	name := names[kind+"/"+arch]
	var result updateAsset
	for _, a := range r.Assets {
		if name == "" || a.Name != name {
			continue
		}
		if result.Name != "" || a.Size <= 0 || a.Size > 512<<20 || !regexp.MustCompile(`^sha256:[0-9a-f]{64}$`).MatchString(a.Digest) {
			return updateAsset{}, errors.New("Metadados do instalador inválidos.")
		}
		result = a
	}
	return result, nil
}
func (a updateAsset) save(body io.Reader, dest string) error {
	f, err := os.OpenFile(dest, os.O_CREATE|os.O_EXCL|os.O_WRONLY, 0700)
	if err != nil {
		return err
	}
	h := sha256.New()
	n, err := io.Copy(io.MultiWriter(f, h), io.LimitReader(body, a.Size+1))
	closeErr := f.Close()
	if err != nil || closeErr != nil || n != a.Size || "sha256:"+hex.EncodeToString(h.Sum(nil)) != a.Digest {
		os.Remove(dest)
		return errors.New("Não foi possível verificar o instalador.")
	}
	return nil
}

// Only install the exact stable release confirmed by the user. No download URL or local command comes from the caller.
func update(confirmed string) (string, error) {
	ctx, cancel := context.WithTimeout(context.Background(), 30*time.Second)
	defer cancel()
	data, err := github(ctx, "api", "--hostname", "github.com", "repos/"+internalRepo+"/releases/latest").Output()
	if err != nil {
		return "", errors.New("Para receber atualizações internas, conecte o GitHub CLI à conta que tem acesso ao GCP-Drive-Releases.")
	}
	var r githubRelease
	if err = json.Unmarshal(data, &r); err != nil {
		return "", err
	}
	kind := packageType()
	a, err := r.selectAsset(kind, runtime.GOARCH)
	if err != nil {
		return "", err
	}
	if confirmed == "" {
		if a.Name == "" {
			return "", nil
		}
		return r.Tag, nil
	}
	if a.Name == "" || confirmed != r.Tag {
		return "", errors.New("A versão disponível mudou. Verifique novamente.")
	}
	downloadCtx, stop := context.WithTimeout(context.Background(), 10*time.Minute)
	defer stop()
	cmd := github(downloadCtx, "release", "download", r.Tag, "--repo", "github.com/"+internalRepo, "--pattern", a.Name, "--output", "-")
	stream, err := cmd.StdoutPipe()
	if err != nil {
		return "", err
	}
	dir, err := os.MkdirTemp("", "gcp-drive-update-")
	if err != nil {
		return "", err
	}
	path := filepath.Join(dir, a.Name)
	if err = cmd.Start(); err != nil {
		os.Remove(dir)
		return "", err
	}
	saveErr := a.save(stream, path)
	stream.Close()
	waitErr := cmd.Wait()
	if saveErr != nil || waitErr != nil {
		os.Remove(path)
		os.Remove(dir)
		return "", errors.New("Falha ao baixar ou verificar o instalador interno.")
	}
	if kind == "windows" {
		return "", exec.Command(path).Start()
	}
	defer os.Remove(dir)
	defer os.Remove(path)
	if kind == "darwin" {
		return "", installMac(path)
	}
	args := map[string][]string{"deb": {"/usr/bin/dpkg", "-i", path}, "rpm": {"/usr/bin/rpm", "-U", path}, "arch": {"/usr/bin/pacman", "-U", "--noconfirm", path}}
	if err = exec.Command("/usr/bin/pkexec", args[kind]...).Run(); err != nil {
		return "", errors.New("Instalação cancelada ou sem autorização. Confira o PolicyKit e o gerenciador de pacotes.")
	}
	return r.Tag, nil
}
func newer(tag, base string) bool {
	a, b := stableTag.FindStringSubmatch(tag), stableTag.FindStringSubmatch(base)
	if a == nil || b == nil {
		return false
	}
	for i := 1; i <= 3; i++ {
		x, _ := strconv.Atoi(a[i])
		y, _ := strconv.Atoi(b[i])
		if x != y {
			return x > y
		}
	}
	return false
}
