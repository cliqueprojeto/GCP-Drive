//go:build linux || darwin

package main

import (
	"errors"
	"os"
	"time"

	"github.com/hanwen/go-fuse/v2/fs"
	"github.com/hanwen/go-fuse/v2/fuse"
)

// offlineInCache: offline copies are kept as blocks of the cache, which is the only place content lives here.
const offlineInCache = true

// platform is the FUSE mount of one account.
type platform struct {
	server   *fuse.Server
	uid, gid uint32
}

// attach mounts the account at m.path.
func (m *Mount) attach() error {
	if mounted(m.path) {
		// A mount left behind by a process that ended without unmounting.
		if _, err := os.Stat(m.path); err == nil {
			return errors.New("A pasta desta conta ainda está em uso pela versão anterior. O GCP-Drive tentará de novo em instantes.")
		}
		forceUnmount(m.path)
	}
	if err := os.MkdirAll(m.path, 0o700); err != nil {
		return err
	}
	if entries, err := os.ReadDir(m.path); err == nil && len(entries) > 0 {
		return errors.New("A pasta de montagem desta conta contém arquivos. Mova-os para outro lugar e reinicie o GCP-Drive.")
	}
	m.mu.Lock()
	m.plat.uid, m.plat.gid = uint32(os.Getuid()), uint32(os.Getgid())
	uid, gid := m.plat.uid, m.plat.gid
	m.mu.Unlock()
	root := newNode(m, vRoot, vRoot, kindDir)
	entry, attr := 2*time.Second, 2*time.Second
	server, err := fs.Mount(m.path, root, &fs.Options{
		EntryTimeout: &entry, AttrTimeout: &attr, UID: uid, GID: gid,
		MountOptions: fuse.MountOptions{FsName: "OpenGdrive:" + m.a.ID, Name: "opengdrive", MaxReadAhead: 1 << 20, MaxWrite: 1 << 20,
			MaxBackground: 64, DisableXAttrs: true, IgnoreSecurityLabels: true, Options: []string{"default_permissions"}},
	})
	if err != nil {
		return errors.New(fuseError)
	}
	m.mu.Lock()
	m.plat.server = server
	m.mu.Unlock()
	return nil
}

// detach unmounts the account's folder.
func (m *Mount) detach() {
	m.mu.Lock()
	server := m.plat.server
	m.plat.server = nil
	m.mu.Unlock()
	if server != nil {
		if err := server.Unmount(); err != nil {
			forceUnmount(m.path)
		}
	}
}

// forget removes the folder of a disconnected account.
func (m *Mount) forget() { os.Remove(m.path) }

// superseded has nothing to do here: once the conflict copy is in the Drive the mount shows the Drive's version.
func (m *Mount) superseded(string, os.FileInfo) {}
