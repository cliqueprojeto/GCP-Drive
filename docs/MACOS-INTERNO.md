# GCP-Drive para Mac · validação interna

O painel em SwiftUI usa o mesmo motor Go de metadados, cache, filas de envio e autenticação do Linux. A montagem usa macFUSE. Documentos Google aparecem como atalhos do Finder. Os dados do usuário ficam em `~/Library/Application Support/GCP-Drive` e o cache em `~/Library/Caches/GCP-Drive`.

## Gerar e testar

Em um Mac com Xcode, ferramentas de linha de comando e Go 1.27, execute em `native/`:

```sh
go mod verify
go vet ./...
go test -count=1 -v ./...
bash macos/package.sh
```

A imagem em `.local/installers/0.6.0/` leva uma assinatura local. O script verifica o motor, a assinatura do pacote, a integridade da imagem e, na arquitetura do computador, abre o painel com um perfil vazio, consulta as contas e preferências e encerra o serviço. A compilação cruzada por `bash macos/package.sh arm64` em Intel verifica a arquitetura dos dois executáveis sem inicializá-los.

## Testar em equipamentos da equipe

Registre o modelo, a arquitetura, a versão exata do macOS e a versão do macFUSE. Repita nos sistemas compatíveis com o equipamento, desde Ventura 13 até Sonoma 14, Sequoia 15 e Tahoe 26.

1. Abra o DMG com um usuário de testes e confira as orientações na ausência do macFUSE. Confirme que cancelar não cria conta nem instala uma extensão. Se o Mac exigir redução da política de segurança, pare e registre a limitação.
2. Com o macFUSE disponível, importe o cadastro de teste e conecte duas contas autorizadas. Confira o retorno do navegador, a montagem no Finder e a separação dos dados.
3. Abra um documento do Google, leia um arquivo grande sob demanda, edite um arquivo de teste, aguarde o fim da fila e compare o conteúdo na nuvem. Observe nomes com acentos e diretórios compartilhados.
4. Desconecte a rede durante uma edição. Restaure a conexão e verifique que os envios pendentes continuam após reiniciar o serviço. Teste a recusa de desconexão quando houver dados pendentes.
5. Em uma atualização posterior, confirme o aviso, cancele uma vez, repita e confira a versão, as contas e as filas após reabrir. Teste também com uma cópia corrompida em ambiente isolado. O aplicativo deve recusar o pacote.

O teste de inicialização sem contas não comprova a montagem, a autorização do Google ou a atualização entre versões. As imagens internas não são notarizadas.
