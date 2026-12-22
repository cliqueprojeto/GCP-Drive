package main

import (
	"context"
	"golang.org/x/sys/windows"
	"time"
)

func watchUpdates(ctx context.Context) {
	for {
		select {
		case <-ctx.Done():
			return
		case <-time.After(45 * time.Second):
		}
		tag, err := update("")
		if err == nil && tag != "" && ctx.Err() == nil {
			title, _ := windows.UTF16PtrFromString("GCP-Drive")
			question, _ := windows.UTF16PtrFromString("A versão " + tag + " está disponível. Deseja baixar e abrir o instalador agora? Salve seus arquivos antes de continuar.")
			answer, _ := windows.MessageBox(0, question, title, windows.MB_YESNO|windows.MB_DEFBUTTON2|windows.MB_ICONINFORMATION)
			if answer == 6 /* IDYES */ {
				if _, err = update(tag); err != nil {
					notify("Falha ao atualizar: " + err.Error())
				}
			}
		}
		select {
		case <-ctx.Done():
			return
		case <-time.After(24 * time.Hour):
		}
	}
}
