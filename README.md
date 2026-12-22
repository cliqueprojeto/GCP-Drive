<div align="center">

<img src="assets/icon.png" width="128" alt="GCP-Drive" />

# GCP-Drive

**O seu Google Drive como uma pasta do computador: várias contas, arquivos sob demanda que só são baixados quando você abre, edição direta e modo off-line — no Linux, no Windows e no macOS.**

Livre · Gratuito · Sem servidores intermediários · Linux, Windows e macOS

[![Última versão](https://img.shields.io/github/v/release/cliqueprojeto/GCP-Drive?label=vers%C3%A3o&color=8b5cf6)](https://github.com/cliqueprojeto/GCP-Drive/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/cliqueprojeto/GCP-Drive/total?color=4cc3f5)](https://github.com/cliqueprojeto/GCP-Drive/releases)
[![Licença](https://img.shields.io/badge/licen%C3%A7a-GPL--3.0-34d399)](LICENSE)
![Plataformas](https://img.shields.io/badge/Linux%20%C2%B7%20Windows%20%C2%B7%20macOS-ec4899)

**[⬇️ Baixar](#️-download-e-instalação)** · **[✨ Recursos](#-recursos)** · **[🔑 Conectar conta](#-conectar-a-sua-conta-do-google)** · **[🖼️ Telas](#️-telas)** · **[🔐 Segurança](#-segurança-e-privacidade)** · **[📜 Versões](https://github.com/cliqueprojeto/GCP-Drive/releases)** · **[❤️ Apoie](#️-apoie-o-projeto)**

🇧🇷 Português · [🇺🇸 English](#-english) · [🇪🇸 Español](#-español)

<img src="docs/images/painel-windows-inicio.png" width="900" alt="Painel do GCP-Drive, página Início, com dados de exemplo" />

</div>

---

## Sobre

O **GCP-Drive** faz parte da série de aplicativos **GCP** da [Gestão Cultural Pro](https://www.gestaoculturalpro.com.br). Ele coloca o Google Drive dentro do seu gerenciador de arquivos, como uma pasta comum:

- **Várias contas do Google** ao mesmo tempo, cada uma numa pasta, com **Meu Drive**, **Compartilhados comigo** e **drives compartilhados**.
- **Arquivos sob demanda**: tudo aparece na hora, sem ocupar espaço; o arquivo só é baixado quando você abre — e vídeos grandes começam a tocar antes do fim do download.
- **Edição direta** em qualquer programa (LibreOffice, Word, editores de imagem), com envio automático como nova versão no Drive, e pastas **sempre off-line** quando você precisar.

O aplicativo conversa **só com o Google**: os seus arquivos e logins não passam por nenhum outro servidor.

## 🆕 Novidades recentes

| Versão | Destaques |
|---|---|
| **0.6.0** | GCP-Drive para **macOS** com painel nativo, integração ao Finder via macFUSE e instaladores para Intel e Apple Silicon. O aplicativo avisa quando há uma atualização e verifica o arquivo antes de instalar. |
| **0.5.2** | No Linux, o painel percebe que o serviço ainda é o antigo depois de atualizar e oferece reiniciá-lo |
| **0.5.1** | Menu **GCP-Drive** do Explorador limitado aos itens dentro da pasta GCP-Drive; instalador aplicado por cima da versão anterior |

[Histórico de versões](https://github.com/cliqueprojeto/GCP-Drive/releases)

## ✨ Recursos

### ☁️ No Linux e no Windows

| | Recurso | Detalhes |
|---|---|---|
| 👥 | **Várias contas** | Cada conta vira uma pasta dentro de `GCP-Drive`, na sua pasta pessoal; pausar e retomar por conta |
| ⚡ | **Sob demanda** | Só as partes necessárias são baixadas; vídeos e arquivos grandes abrem sem esperar o download inteiro |
| 🗺️ | **Mapa da conta** | Mapeia as pastas uma vez e depois acompanha só as alterações — as pastas abrem sem esperar a internet |
| 💾 | **Cache de leitura** | O que já foi aberto abre na hora da segunda vez; tamanho ajustável e limpeza pelo painel |
| ✏️ | **Edição direta** | Salve pelo aplicativo que quiser; a alteração é enviada segundos depois como nova versão do mesmo arquivo |
| 🛟 | **Sem perda de edições** | Se o arquivo mudou no Drive enquanto você editava, a sua versão vira uma cópia em vez de apagar a outra; o que é excluído vai para a lixeira do Drive |
| 📴 | **Off-line** | Escolha arquivos e pastas para ficarem sempre disponíveis sem internet e libere o espaço quando quiser |
| 🖱️ | **Menu GCP-Drive** | No botão direito: pedir ao Gemini, abrir na nuvem, copiar link, **compartilhar**, adicionar atalho a Meu Drive, manter off-line e enviar arquivo |
| 🏷️ | **Marcas de estado** | Só na nuvem, neste computador, mantido off-line ou enviando — ao lado de cada arquivo e pasta |
| 📊 | **Painel** | Velocidades, fila de envio, progresso do mapa, cache, espaço usado no Google, atividade, busca, envio de arquivos e limites de velocidade |

Documentos, Planilhas e Apresentações Google aparecem como atalhos que abrem no navegador.

### 🐧 Só no Linux

- Pasta montada em `~/GCP-Drive/<e-mail>`, usável por qualquer programa e pelo terminal.
- Menu e marcas de estado no **Dolphin** (KDE Plasma 6), **Nautilus** e **Nemo**.

### 🪟 Só no Windows

- A conta aparece no painel de navegação do **Explorador de Arquivos**, com os ícones de estado do Windows.
- **Sempre manter neste dispositivo** e **Liberar espaço** no botão direito, como no OneDrive.
- Instalação só para o seu usuário, sem senha de administrador, e desinstalação limpa em **Aplicativos instalados**.

## ⬇️ Download e instalação

Para **Windows e Linux**, baixe o instalador na [página de versões públicas](https://github.com/cliqueprojeto/GCP-Drive/releases/latest). Para **macOS**, entre no GitHub com uma conta autorizada e acesse os [instaladores da versão 0.6.0](https://github.com/cliqueprojeto/GCP-Drive-Releases/releases/tag/v0.6.0).

| Sistema | Arquivo | Como instalar |
|---|---|---|
| **macOS · Apple Silicon (série M)** | `GCP-Drive-0.6.0-arm64.dmg` | Abra o DMG e arraste o GCP-Drive para **Aplicativos**. |
| **macOS · Intel** | `GCP-Drive-0.6.0-x86_64.dmg` | Abra o DMG e arraste o GCP-Drive para **Aplicativos**. |
| **Windows 10 e 11 (64 bits)** | `GCP-Drive-x.y.z-instalador.exe` | Dê dois cliques e avance; o GCP-Drive abre sozinho e passa a iniciar com o Windows. |
| **Arch, Manjaro, BigLinux** | `gcp-drive-x.y.z-1-x86_64.pkg.tar.zst` | Abra pelo Pamac ou use o terminal (abaixo). |
| **Debian, Ubuntu, Mint** | `gcp-drive_x.y.z-1_amd64.deb` | Dê dois cliques e escolha **Instalar**. |
| **Fedora** | `gcp-drive-x.y.z-1.x86_64.rpm` | Dê dois cliques e escolha **Instalar**. |

### Como instalar no Mac

Em ** → Sobre Este Mac**, procure **Chip** ou **Processador**. Para chips Apple da série M, escolha **arm64**. Para processadores Intel, escolha **x86_64**.

O aplicativo requer **macOS Ventura 13 ou posterior**, incluindo Sonoma 14, Sequoia 15 e Tahoe 26, em modelos compatíveis. A abertura foi verificada no Sequoia em Intel e Apple Silicon e no Tahoe em Apple Silicon.

Abra o GCP-Drive pela pasta **Aplicativos**. O painel orienta a instalação do [macFUSE](https://macfuse.github.io/) para exibir as pastas no Finder e a conexão da conta Google. A versão 0.6.0 tem assinatura local e não é notarizada pela Apple. Se o macOS bloquear a abertura, consulte o [guia de instalação e permissões](https://github.com/cliqueprojeto/GCP-Drive-Releases#readme).

### Linux

Após a instalação, abra **GCP-Drive** no menu de aplicativos, categoria Internet.

<details>
<summary><b>Instalar pelo terminal (Linux)</b></summary>

```bash
# Arch / Manjaro / BigLinux
sudo pacman -U ./gcp-drive-*-x86_64.pkg.tar.zst

# Debian / Ubuntu / Mint
sudo apt install ./gcp-drive_*_amd64.deb

# Fedora
sudo dnf install ./gcp-drive-*.x86_64.rpm
```
</details>

<details>
<summary><b>Avisos no primeiro uso (Windows)</b></summary>

O navegador pode avisar que o arquivo "não é baixado com frequência" — escolha **Manter**. Ao abrir, o Windows pode mostrar **"O Windows protegeu o computador"**: clique em **Mais informações → Executar assim mesmo**. O aviso aparece porque o instalador não tem um certificado pago de assinatura; o código está neste repositório e o instalador é gerado a partir dele, automaticamente, pelo GitHub.
</details>

<details>
<summary><b>Atualizar</b></summary>

- **Windows:** rode o instalador novo por cima; ele fecha o GCP-Drive, troca os arquivos e o abre de novo.
- **Linux:** instale o pacote novo por cima. A partir da 0.5.2, o painel percebe que o serviço ainda é o antigo e oferece reiniciá-lo (salve e feche antes os arquivos abertos). Quem vem da 0.5.0 ou da 0.5.1 precisa, só desta vez, sair da sessão e entrar de novo.
</details>

<details>
<summary><b>Verificar a integridade do download</b></summary>

Cada versão traz os códigos SHA-256 dos arquivos. Para conferir:

```bash
sha256sum gcp-drive_*_amd64.deb
```
</details>

## 🔑 Conectar a sua conta do Google

O Google exige que todo aplicativo que acessa o Drive tenha um cadastro. O GCP-Drive **não traz um cadastro pronto**: cada pessoa cria o seu, de graça, na própria Conta do Google. Leva cerca de 10 minutos, é feito uma vez só e o arquivo do cadastro fica apenas no seu computador.

**[Passo a passo ilustrado para criar o cadastro →](docs/CADASTRO-GOOGLE.md)**

<details>
<summary><b>O aviso "O Google não verificou este app"</b></summary>

No primeiro login, o Google mostra esse aviso. **Ele é esperado e não indica problema**: aparece porque o cadastro é seu e não passou pela verificação do Google (um processo pago, voltado a empresas). Para continuar:

1. Clique em **Avançado**.
2. Clique em **Acessar GCP-Drive (não seguro)**.
3. Confira a conta e clique em **Continuar**.
4. **Marque a caixa** de acesso aos arquivos do Google Drive e clique em **Continuar**.

O "desenvolvedor" citado no aviso é o e-mail de quem criou o cadastro, ou seja, o seu.
</details>

## 🖼️ Telas

> As telas foram geradas a partir do painel, com contas e arquivos de exemplo.

| Compartilhar pelo menu GCP-Drive | Preferências |
|---|---|
| <img src="docs/images/janela-compartilhar.png" alt="Janela de compartilhamento com pessoas de exemplo" /> | <img src="docs/images/painel-windows-preferencias.png" alt="Preferências do painel" /> |
| **Guia do cadastro no Google** | |
| <img src="docs/images/guia-cadastro.png" alt="Guia ilustrado do cadastro no Google" /> | |

## 🔐 Segurança e privacidade

- **Código aberto**: todo o código do aplicativo está neste repositório, em [`native/`](native/), para quem quiser auditar.
- **Sem chaves no repositório**: nem o repositório nem os instaladores contêm cadastros do Google, senhas ou logins de ninguém.
- **Logins só no seu computador**: as autorizações ficam em arquivos privados do seu usuário e são usadas apenas para falar com o Google.
- **Sem coleta de dados**: sem servidor próprio, telemetria ou anúncios.
- O cache de leitura fica na sua pasta de usuário, sem criptografia adicional; use a criptografia de disco do sistema em computadores compartilhados.

<details>
<summary><b>O que foi testado</b></summary>

O registro completo está em [docs/VALIDACAO.md](docs/VALIDACAO.md). Em resumo: no **Linux**, uso real no BigLinux/KDE com contas reais (os pacotes `.deb` e `.rpm` foram conferidos por dentro, mas ainda não instalados no Debian/Ubuntu e no Fedora); no **Windows**, testes automáticos no GitHub contra um Drive simulado (instalar, atualizar e desinstalar) e verificações num Windows 11 em português com contas reais. É uma versão nova: comece com arquivos que tenham cópia e [relate problemas](https://github.com/cliqueprojeto/GCP-Drive/issues), sem enviar dados pessoais.
</details>

## 🛠️ Desenvolvimento

```bash
git clone https://github.com/cliqueprojeto/GCP-Drive.git
cd GCP-Drive/native
go vet ./... && go test -race ./...
./package.sh
```

O aplicativo atual é o motor em Go da pasta [`native/`](native/README.md), com FUSE no Linux e a API de Arquivos na Nuvem no Windows. A raiz do repositório guarda também o cliente anterior, em Electron, que não é mais distribuído. Veja [CONTRIBUTING.md](CONTRIBUTING.md), [SECURITY.md](SECURITY.md) e os [componentes de terceiros](THIRD_PARTY_NOTICES.md).

**Tecnologias:** Go · FUSE (Linux) · Cloud Files API (Windows) · Google Drive API · plugins KDE Frameworks 6, Nautilus e Nemo.

## ❤️ Apoie o projeto

O GCP-Drive é gratuito e sem anúncios. Se ele ajuda no seu trabalho, considere apoiar o desenvolvimento — também pelo painel do aplicativo:

| PIX (Brasil) | Stripe (internacional) |
|---|---|
| <img src="docs/pix-qrcode.png" width="200" alt="QR Code PIX" /> | [**Contribuir via Stripe →**](https://donate.stripe.com/fZu4gzeBSfhbd7451F6Ri00) |
| <details><summary>Código PIX copia e cola</summary><code>00020126850014br.gov.bcb.pix0136e474b71b-7491-4eac-992f-632652e5a4eb0223DEV GESTAO CULTURAL PRO5204000053039865802BR5915BRUNO ALBERTINI6006BRASIL62200516ChromeExtensions63042B27</code></details> | Qualquer valor, checkout seguro. |

O apoio é voluntário: todas as funções estão disponíveis sem contribuição.

## 📄 Licença

**Software livre** sob a [GNU General Public License v3.0](LICENSE): você pode redistribuí-lo e modificá-lo nesses termos. Ele é distribuído na esperança de ser útil, mas **sem nenhuma garantia**. Os componentes de terceiros mantêm suas próprias licenças, listadas em [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Desenvolvido por **Bruno Albertini** · [Gestão Cultural Pro](https://www.gestaoculturalpro.com.br).

---

## 🇺🇸 English

**GCP-Drive** turns your Google Drive into a regular folder on your computer, on Linux, Windows and macOS (Intel and Apple Silicon). Files show up instantly and are only downloaded when you open them.

- **Multiple Google accounts**, each in its own folder, with My Drive, Shared with me and shared drives.
- **Files on demand:** only the needed parts are downloaded; large videos start playing before the download ends.
- **Account map and read cache:** folders open without waiting for the internet; files you already opened reopen instantly.
- **Edit in place** with any app; changes are uploaded seconds later as a new version. Concurrent edits are kept as copies instead of being overwritten.
- **Offline:** pin files and folders to keep them available without internet.
- **Right-click menu:** ask Gemini, open in the cloud, copy link, share, add shortcut, keep offline. Status badges in Dolphin, Nautilus, Nemo and Windows Explorer.
- **Dashboard** with speeds, upload queue, cache, storage used, activity, search and speed limits.
- **Privacy:** the app talks only to Google — no GCP-Drive servers, telemetry or ads. You create your own free Google Cloud credentials ([step-by-step guide, in Portuguese](docs/CADASTRO-GOOGLE.md)).

Download the installer for your system from the [latest release](https://github.com/cliqueprojeto/GCP-Drive/releases/latest). Interface in Portuguese. Free software under the [GPL-3.0](LICENSE). Developed by **Bruno Albertini** · [Gestão Cultural Pro](https://www.gestaoculturalpro.com.br).

## 🇪🇸 Español

**GCP-Drive** convierte tu Google Drive en una carpeta normal del ordenador, en Linux, Windows y macOS (Intel y Apple Silicon). Los archivos aparecen al instante y solo se descargan cuando los abres.

- **Varias cuentas de Google**, cada una en su carpeta, con Mi unidad, Compartidos conmigo y unidades compartidas.
- **Archivos bajo demanda:** solo se descargan las partes necesarias; los vídeos grandes empiezan a reproducirse antes de terminar la descarga.
- **Mapa de la cuenta y caché de lectura:** las carpetas abren sin esperar a internet y los archivos ya abiertos se reabren al instante.
- **Edición directa** con cualquier aplicación; los cambios se suben como nueva versión. Las ediciones simultáneas se guardan como copia.
- **Sin conexión:** fija archivos y carpetas para tenerlos disponibles sin internet.
- **Menú del botón derecho:** preguntar a Gemini, abrir en la nube, copiar enlace, compartir y mantener sin conexión, con marcas de estado en Dolphin, Nautilus, Nemo y el Explorador de Windows.
- **Privacidad:** la aplicación habla solo con Google — sin servidores propios, telemetría ni anuncios. Creas tus propias credenciales gratuitas de Google Cloud.

Descarga el instalador de tu sistema en la [última versión](https://github.com/cliqueprojeto/GCP-Drive/releases/latest). Interfaz en portugués. Software libre bajo la [GPL-3.0](LICENSE). Desarrollado por **Bruno Albertini** · [Gestão Cultural Pro](https://www.gestaoculturalpro.com.br).

---

<div align="center">

Desenvolvido por **[Bruno Albertini | Gestão Cultural Pro](https://www.gestaoculturalpro.com.br)**

<sub>Série GCP · <a href="https://github.com/cliqueprojeto">github.com/cliqueprojeto</a></sub>

</div>
