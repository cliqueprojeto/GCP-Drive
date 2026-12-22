package main

import (
	"crypto/sha256"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestUpdateSelection(t *testing.T) {
	for _, row := range []struct{ kind, arch, name string }{
		{"windows", "amd64", "GCP-Drive-1.10.0-instalador.exe"},
		{"deb", "amd64", "gcp-drive_1.10.0-1_amd64.deb"},
		{"rpm", "amd64", "gcp-drive-1.10.0-1.x86_64.rpm"},
		{"arch", "amd64", "gcp-drive-1.10.0-1-x86_64.pkg.tar.zst"},
		{"darwin", "amd64", "GCP-Drive-1.10.0-x86_64.dmg"},
		{"darwin", "arm64", "GCP-Drive-1.10.0-arm64.dmg"},
	} {
		a := updateAsset{row.name, "sha256:" + strings.Repeat("a", 64), 123}
		r := githubRelease{Tag: "v1.10.0", Assets: []updateAsset{a}}
		if got, err := r.selectAsset(row.kind, row.arch); err != nil || got != a {
			t.Fatal(row, err)
		}
		r.Prerelease = true
		if got, _ := r.selectAsset(row.kind, row.arch); got.Name != "" {
			t.Fatal("preview")
		}
		r.Prerelease = false
		r.Assets = append(r.Assets, a)
		if _, err := r.selectAsset(row.kind, row.arch); err == nil {
			t.Fatal("duplicate")
		}
	}
	if !newer("v1.10.0", "v1.9.9") {
		t.Fatal("numeric comparison")
	}
	for _, tag := range []string{"v1.0.0", "v1.9.9", "v2.0.0-beta", "v2.1.0/other", "v02.0.0"} {
		if newer(tag, "v1.9.9") {
			t.Fatal(tag)
		}
	}
}
func TestUpdateIntegrity(t *testing.T) {
	a := updateAsset{"test", fmt.Sprintf("sha256:%x", sha256.Sum256([]byte("abc"))), 3}
	path := filepath.Join(t.TempDir(), "test")
	for _, input := range []string{"ab", "abd", "abcd"} {
		if a.save(strings.NewReader(input), path) == nil {
			t.Fatal("accepted", input)
		}
		if _, err := os.Stat(path); !os.IsNotExist(err) {
			t.Fatal("partial file")
		}
	}
	if err := a.save(strings.NewReader("abc"), path); err != nil {
		t.Fatal(err)
	}
}
