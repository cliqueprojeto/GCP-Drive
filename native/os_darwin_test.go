package main

import (
	"encoding/xml"
	"io"
	"strings"
	"testing"
)

func TestFinderLink(t *testing.T) {
	if !localOnly(".DS_Store") || !localOnly("._notas") {
		t.Fatal("Finder metadata would upload")
	}
	u := "https://docs.google.com/example?a=1&b=2"
	d := xml.NewDecoder(strings.NewReader(string(linkContent(&Item{Link: u}))))
	found := false
	for {
		tok, err := d.Token()
		if err == io.EOF {
			break
		}
		if err != nil {
			t.Fatal(err)
		}
		if v, ok := tok.(xml.CharData); ok && string(v) == u {
			found = true
		}
	}
	if !found || linkSuffix != ".webloc" {
		t.Fatal("invalid Finder link")
	}
}
