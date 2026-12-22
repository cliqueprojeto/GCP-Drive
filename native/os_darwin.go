package main

import (
	"bytes"
	"encoding/xml"
	"errors"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"syscall"
)

func home(parts ...string) string {
	h, _ := os.UserHomeDir()
	return filepath.Join(h, filepath.Join(parts...))
}
func configDir() string         { return home("Library", "Application Support", "GCP-Drive") }
func defaultDataDir() string    { return configDir() }
func defaultCacheDir() string   { return home("Library", "Caches", "GCP-Drive") }
func defaultSocketPath() string { return filepath.Join(configDir(), "control.sock") }

var installedOAuthPaths = []string{}

const linkSuffix = ".webloc"

func localName(s string) string {
	return strings.NewReplacer("/", "∕", "\x00", "", ":", "꞉").Replace(s)
}
func nameKey(s string) string { return s }
func linkContent(it *Item) []byte {
	var b bytes.Buffer
	b.WriteString(`<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>URL</key><string>`)
	xml.EscapeText(&b, []byte(it.Link))
	b.WriteString("</string></dict></plist>")
	return b.Bytes()
}
func openExternal(s string) error { return exec.Command("/usr/bin/open", "--", s).Start() }
func launchPanel() error {
	exe, err := os.Executable()
	if err != nil {
		return err
	}
	return openExternal(filepath.Dir(filepath.Dir(filepath.Dir(exe))))
}

const fuseError = "Verifique a instalação e a autorização do macFUSE em Ajustes do Sistema."

func mounted(path string) bool {
	var st, parent syscall.Stat_t
	return syscall.Stat(path, &st) == nil && syscall.Stat(filepath.Dir(path), &parent) == nil && st.Dev != parent.Dev
}
func forceUnmount(path string) {} // Never force-eject a volume we cannot identify.
// lockFile takes the lock that keeps one service per session. held reports that another process has it.
func lockFile(path string) (unlock func(), held bool, err error) {
	lock, err := os.OpenFile(path, os.O_CREATE|os.O_RDWR, 0o600)
	if err != nil {
		return nil, false, err
	}
	if syscall.Flock(int(lock.Fd()), syscall.LOCK_EX|syscall.LOCK_NB) != nil {
		lock.Close()
		return nil, true, nil
	}
	return func() { lock.Close() }, false, nil
}

// The panel is a program of its own here; the service has nothing to show on the desktop.
func (d *Daemon) startDesktop() func() { return func() {} }

func (d *Daemon) showPanel(string) error {
	return errors.New("Abra o painel pelo menu de aplicativos.")
}

// autostartState: the panel manages the session's autostart entry itself here.
func autostartState([]string) (any, error) {
	return nil, errors.New("Use as Preferências do painel.")
}

// desktopNotify: the panel and the file manager actions show their own messages here.
func desktopNotify(string, string) {}

// localCommand runs commands that do not go through the service; packages handle setup here.
func localCommand([]string) (bool, error) { return false, nil }

// diskFree reports the bytes available to the user on the disk that holds path.
func diskFree(path string) (int64, bool) {
	var st syscall.Statfs_t
	if syscall.Statfs(path, &st) != nil {
		return 0, false
	}
	return int64(st.Bavail) * int64(st.Bsize), true
}
