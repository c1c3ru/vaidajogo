# Google Play com GitHub Actions e OIDC

O [workflow Android](../../.github/workflows/deploy-android.yml) é manual. Tags, merges e pushes não enviam versões ao Google Play. O único canal disponível é o de testes internos.

## Identidade autorizada

| Item | Configuração |
|---|---|
| Repositório | `c1c3ru/vaidajogo` (ID `918353424`, proprietário `35180539`) |
| App Android | `com.c1c3ru.vaidarjogo` |
| Projeto | `vaidajogo` (número `342448731028`) |
| Conta de serviço | `play-publisher@vaidajogo.iam.gserviceaccount.com` |
| Provedor | `projects/342448731028/locations/global/workloadIdentityPools/github-actions/providers/github-oidc` |
| Flutter | `3.32.8` em `mobile` |

O GitHub emite uma identidade OIDC para o job `play`. O provedor aceita somente o evento `workflow_dispatch` da branch `main` deste repositório no arquivo `.github/workflows/deploy-android.yml`. A condição também confere os IDs numéricos do repositório e do proprietário. Proteja a main e revise alterações no workflow e no script de envio.

O emissor é `https://token.actions.githubusercontent.com`. Os atributos são `google.subject=assertion.sub` e `attribute.repository_id=assertion.repository_id`. Apenas o conjunto do repositório com ID `918353424` recebe `roles/iam.workloadIdentityUser` nesta conta. O job pede um token temporário com escopo `https://www.googleapis.com/auth/androidpublisher`. As APIs usadas são IAM, IAM Service Account Credentials, Security Token Service e Google Play Android Developer.

## Validação sem publicação

Em Actions → Google Play - Android → Run workflow, escolha `main` e mantenha `validar`. Pela CLI autenticada do GitHub, execute o comando abaixo.

```sh
gh workflow run deploy-android.yml --repo c1c3ru/vaidajogo --ref main -f operation=validar
```

O job de build deve ser ignorado e o job `play` deve confirmar a emissão do token. Em seguida, o job consulta a [API de configurações de dispositivos](https://developers.google.com/android-publisher/api-ref/rest/v3/applications.deviceTierConfigs/list) do pacote. HTTP 200 indica uma resposta JSON e HTTP 204 indica que a consulta foi aceita sem conteúdo. A operação não cria edições nem versões e não testa assinatura ou permissão para publicar. Em caso de HTTP 404, confira o pacote e o cadastro do app na Play.

A opção manual `verificar-edicao` abre e descarta uma edição vazia para testar o acesso de escrita. Use somente sem outra edição em andamento pela mesma conta de serviço, pois a Play invalida a edição anterior. Nenhum AAB é enviado nessa operação.

## Antes do primeiro envio

1. Em [Play Console](https://play.google.com/console/) → Usuários e permissões, convide `play-publisher@vaidajogo.iam.gserviceaccount.com`. Limite o acesso a `com.c1c3ru.vaidarjogo` e conceda a permissão de lançar em faixas de teste. Mantenha a produção desabilitada.
2. Confirme o cadastro do aplicativo e a configuração inicial da assinatura no Console. Confira se a chave de upload corresponde à registrada para o app e ao SHA-1 em [`upload-certificate.sha1`](upload-certificate.sha1) (veja [Chave de upload](#chave-de-upload)).
3. Em Settings → Secrets and variables → Actions, confira `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS`. Eles assinam o AAB. A autenticação com Google Cloud dispensa chaves JSON. Mantenha chaves e senhas fora do Git.
4. Confira a [release do commit atual](RELEASE.md) e as notas em `distribution/whatsnew`. A opção `ficha` consulta a loja sem publicar.

## Envio intencional

Somente com autorização de lançamento, selecione `interno` na execução manual da main. A execução verifica o AAB da release. O [script](../../.github/scripts/play-internal.sh) envia o pacote e confirma uma edição na faixa `internal` com status `completed`. Isso pode disponibilizar a versão aos testadores. Confira o resultado no Console antes de repetir um envio interrompido.

## Chave de upload

A Play só aceita AABs assinados com a chave de upload registrada para o app. O SHA-1 esperado fica em [`upload-certificate.sha1`](upload-certificate.sha1). Na opção `interno`, o [script de conferência](../../.github/scripts/check-upload-key.sh) compara o certificado do AAB com esse valor antes de abrir qualquer edição. Se não conferir, o job para com o erro "Chave de upload divergente" e nada é enviado.

Em 18/12/2026 a Play recusou a release v1.0.4+100001: o AAB estava assinado com SHA-1 `20:78:14:20:1C:85:5A:27:94:52:BD:AC:5F:9C:75:04:B8:F1:81:56`, e a Play espera `89:C7:28:36:8B:01:5D:28:35:F4:57:D3:99:88:CF:56:DE:7C:53:5E`. Há dois caminhos:

1. **Recuperar o keystore original** (o de SHA-1 `89:C7…`). Atualize `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD` e `ANDROID_KEY_ALIAS` com ele e gere uma nova release (as releases já publicadas no GitHub foram assinadas com a chave errada). O arquivo `upload-certificate.sha1` não muda.
2. **Redefinir a chave de upload no Play Console** (exige assinatura de apps pelo Google Play ativa). Em Integridade do app → Assinatura de apps, peça a redefinição e envie o certificado público do keystore que está nos segredos, exportado com `keytool -export -rfc -keystore upload-keystore.jks -alias <alias> -file upload_certificate.pem`. Depois que a Play confirmar a nova chave, troque o valor de `upload-certificate.sha1` pelo SHA-1 `20:78…` em um PR e rode `interno` de novo.

Em 19/12/2026 foi pedida a redefinição (caminho 2) com o certificado `20:78…`. A Play informou que a nova chave vale a partir de 21/12/2026 às 20:41 UTC, e `upload-certificate.sha1` já traz esse valor.

Nunca coloque o keystore nem senhas no Git. O certificado público e o SHA-1 podem ficar no repositório.

## Diagnóstico e suspensão

- Falha no OIDC indica que é preciso conferir evento, branch, caminho do workflow, IDs e vínculo IAM. Mudanças no provedor podem demorar alguns minutos para propagar.
- Se o token for emitido e a Play responder 403, confira a API ativada e o convite para o app correto.
- Para interromper novos envios, desative o workflow em Actions. Para bloquear novas autenticações, desative o provedor `github-oidc` deste projeto. Tokens já emitidos podem continuar válidos até expirar.

[Guia de federação do Google](https://cloud.google.com/iam/docs/workload-identity-federation-with-deployment-pipelines) · [Google Play Developer API](https://developers.google.com/android-publisher/getting_started)
