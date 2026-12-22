package main

import (
	"errors"
	"golang.org/x/sys/unix"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"
)

func installMac(path string) error {
	exe, err := os.Executable()
	if err != nil {
		return err
	}
	app := filepath.Clean(filepath.Join(filepath.Dir(exe), "../.."))
	if app != "/Applications/GCP-Drive.app" && app != home("Applications", "GCP-Drive.app") {
		return errors.New("Mova o GCP-Drive para Aplicativos antes de atualizar.")
	}
	mount := filepath.Join(filepath.Dir(path), "image")
	if err = exec.Command("/usr/bin/hdiutil", "attach", "-readonly", "-nobrowse", "-mountpoint", mount, path).Run(); err != nil {
		return err
	}
	defer exec.Command("/usr/bin/hdiutil", "detach", mount).Run()
	stage, err := os.MkdirTemp(filepath.Dir(app), ".gcp-drive-")
	if err != nil {
		return errors.New("Sem permissão de escrita em Aplicativos. Use a pasta Aplicativos do usuário.")
	}
	defer os.RemoveAll(stage)
	next := filepath.Join(stage, "GCP-Drive.app")
	if err = exec.Command("/usr/bin/ditto", filepath.Join(mount, "GCP-Drive.app"), next).Run(); err != nil {
		return err
	}
	// Internal builds use ad-hoc code signatures and the authenticated release digest.
	// Require matching bundle identity. A Developer ID installation must retain its signed requirement.
	req, err := exec.Command("/usr/bin/codesign", "-d", "-r-", app).CombinedOutput()
	_, rule, ok := strings.Cut(string(req), "designated => ")
	if err != nil || !ok {
		return errors.New("Não foi possível conferir a assinatura instalada.")
	}
	if !strings.Contains(rule, "anchor apple generic") {
		current, e := exec.Command("/usr/bin/codesign", "-dv", app).CombinedOutput()
		if e != nil || !strings.Contains(string(current), "Signature=adhoc") {
			return errors.New("Assinatura local inesperada.")
		}
		rule = `identifier "com.gestaoculturalpro.gcpdrive"`
	}
	if exec.Command("/usr/bin/codesign", "--verify", "--strict", "--deep", "-R", strings.TrimSpace(rule), next).Run() != nil {
		return errors.New("A assinatura da atualização não foi confirmada.")
	}
	if _, err = call([]string{"quit"}); err != nil {
		return err
	}
	for i := 0; i < 100; i++ {
		unlock, held, e := lockFile(lockPath())
		if e != nil {
			return e
		}
		if !held {
			defer unlock()
			if e = unix.RenamexNp(app, next, unix.RENAME_SWAP); e != nil {
				return e
			}
			if e = exec.Command("/usr/bin/open", "-n", app).Start(); e != nil {
				if swapErr := unix.RenamexNp(app, next, unix.RENAME_SWAP); swapErr != nil {
					return swapErr
				}
				return e
			}
			return nil
		}
		time.Sleep(100 * time.Millisecond)
	}
	return errors.New("Aguarde o encerramento do serviço e tente novamente.")
}
