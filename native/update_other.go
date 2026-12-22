//go:build !darwin

package main

import "errors"

func installMac(string) error { return errors.New("Plataforma incompatível.") }
