> O procedimento atual de autenticação e envio está no [guia de Google Play com OIDC](GOOGLE-PLAY-OIDC.md). As referências abaixo a tags e chaves JSON são históricas.

# TASK-SDD — Vai Dar Jogo: publicação 1.0.3 na Google Play

**Repo:** `c1c3ru/vaidajogo` (público) · **Branch da task:** `play-store/vaidajogo`
**Base:** `main` @ `ff1d0876` (merge PR #22, 23/09/2026) · **Data:** 16/12/2026
**Método:** SDD spec-first, loop engineering, Reflexion, Clean Code, SOLID, TDD quando
aplicável, Security by Design, DevSecOps, CI/CD. UI em português simples, sem jargão
técnico para o usuário final. Nenhuma credencial no código.

> Fonte de verdade: `readiness.md` + `release-checklist.md` em
> `~/workspace/play-store/vaidajogo/` (auditoria de 16/12/2026, HEAD `ff1d0876`).
> Nada neste documento inventa build, teste ou resultado de pipeline — tudo o que
> ainda não foi executado está marcado como **não validado**.

---

## 1. Contexto

O repo tem **duas implementações**:

| Implementação | Estado |
|---|---|
| **Web React+Vite na raiz** | Espelho, último commit 23/09/2026 (PR #22). Não é PWA (sem manifest, sem service worker), usa `BrowserRouter`, `package.json` `version: 0.0.0`, `private: true`. **Não é a rota de publicação.** |
| **App Flutter em `mobile/`** | Original / referência. Versão `1.0.3+5`, `applicationId com.c1c3ru.vaidarjogo`, label `Vai Dar Jogo`. Último commit em `mobile/` em 23/07/2026. **É a rota de publicação.** |

Dados **100% locais em Hive** (`Hive.initFlutter()`, `HivePlayerRepository`) — sem
backend, sem conta, sem rede, sem analytics, sem ads. O `AndroidManifest.xml` de
release **não declara `INTERNET`** (só os manifests `debug`/`profile` têm). O campo
`Player.paid` é só um `bool` manual ("pagou a mensalidade/pelada") — **não há Play
Billing, gateway, Pix, Stripe ou checkout** no código (busca por
`pix/stripe/checkout/MercadoPago` retornou 0).

Pipeline existente: `.github/workflows/deploy-android.yml` (desde 02/07/2026) — gatilho
em tag `v*` → Java 17 (Temurin), Flutter `3.32.x`, `flutter build appbundle --release`
→ upload do AAB (retenção 7 dias) → `r0adkll/upload-google-play@v1` para a faixa
`internal`, `packageName: com.c1c3ru.vaidarjogo`, `whatsNewDirectory: distribution/whatsnew`.
**O pipeline nunca foi validado por nós** (check-runs retornam 403 via conector; nenhuma
execução verificada). A primeira tag `v1.0.3` é o teste de fogo.

Toolchain Android: AGP `8.7.3`, Kotlin `2.1.0`, NDK `27.0.12077973`. `targetSdk`/
`compileSdk` são herdados do Flutter (`flutter.compileSdkVersion` /
`flutter.targetSdkVersion`) — com Flutter 3.32.x o esperado é **35** (exigido pela Play
para apps novos), a **confirmar no log do build / App Bundle Explorer**, não afirmado
só pelo repo.

## 2. Objetivo

Publicar o app Flutter `mobile/` (**Vai Dar Jogo, 1.0.3+5**) na Google Play Store,
começando por teste interno → teste fechado → produção, com a ficha da loja completa,
política de privacidade pública e o pipeline de AAB validado pela tag `v1.0.3`.

## 3. Escopo

1. **Docs da task** — este arquivo (`docs/play-store/TASK-SDD.md`) no repo, via PR draft.
2. **`mobile/pubspec.yaml`** — só a `description`: `"A new Flutter project."` →
   `"Vai Dar Jogo — gerenciamento de jogadores, times e campeonatos amadores."`
   Versão (`1.0.3+5`), dependências e configurações de ícones/splash **inalteradas**.
3. **`public/privacidade.html`** — política de privacidade (novo arquivo, para o site
   web/Netlify). Conteúdo: dados só no aparelho, nada coletado/enviado/compartilhado,
   sem conta/login, sem pagamento dentro do app. **§8 tem placeholder
   `[PENDENTE — e-mail de contato do desenvolvedor]` — preencher antes de publicar
   (ver §8, pendência P3).**
4. **Validação do pipeline** — tag `v1.0.3` na `main` (após merge desta task) →
   acompanhar a Action `Deploy Android to Google Play` (aba Actions, com login) →
   baixar o AAB → conferir `versionCode 5`, `targetSdk 35`,
   `applicationId com.c1c3ru.vaidarjogo` → subir o AAB **manualmente no Play Console**
   (faixa de teste interno) na primeira vez.
5. **Ficha da loja** — a partir dos rascunhos locais (`store-listing-pt-BR.md`,
   `privacy-policy-pt-BR.md`, `data-safety.md`): ícone 512×512 PNG, destaque
   1024×500, ≥ 2 capturas de celular, questionário de classificação, Data Safety,
   público-alvo e declarações.
6. **Testes** — teste interno (fluxo completo, sem internet) e, se a conta Play for
   pessoal e nova, teste fechado com **no mínimo 12 testadores por 14 dias** antes
   da produção.

## 4. Não-escopo

- Publicar a **web** (TWA/Capacitor) como app — rota alternativa descartada como
  principal (ver `alternative-twa-capacitor.md`); a web continua como versão
  navegador/Netlify.
- Qualquer mudança de código de funcionalidade no Flutter ou na web.
- Reescrever o workflow `deploy-android.yml` via API (bloqueado 403 — ver §9).
- Trocar o ícone do app, o `versionCode`, o `targetSdk` ou o `applicationId`.
- Marcar o app como "voltado para crianças" (não é; ver §7, R12).

## 5. Requisitos

| ID | Requisito | Verificação |
|---|---|---|
| R1 | Branch `play-store/vaidajogo` criada a partir de `main` @ `ff1d0876`, sem commit direto na `main` | `list_commits` na branch |
| R2 | `docs/play-store/TASK-SDD.md` no repo = este documento | Diff do PR |
| R3 | `mobile/pubspec.yaml` difere do original **só** na `description` | Diff do PR (1 linha) |
| R4 | `public/privacidade.html` novo, com o placeholder de e-mail da §8 intacto até P3 ser respondida | Diff do PR + leitura do arquivo |
| R5 | PR **draft** da branch para a `main`, sem merge | Estado do PR |
| R6 | Issue `[Play Store] Vai Dar Jogo — publicação 1.0.3 (SDD)` criada, ligada à branch/PR | Link da Issue |
| R7 | Tag `v1.0.3` dispara o workflow e gera o AAB `1.0.3+5` | Log da Action + artefato `app-release-aab` |
| R8 | AAB conferido: `versionCode 5`, `targetSdk 35`, `applicationId com.c1c3ru.vaidarjogo` | App Bundle Explorer / `bundletool` |
| R9 | AAB subido manualmente no Play Console (teste interno) na 1ª vez | Console |
| R10 | Política de privacidade publicada numa URL pública e informada no Console | URL acessível |
| R11 | Ficha da loja completa (ícone 512, destaque 1024×500, ≥ 2 prints, classificação, Data Safety) | Console |
| R12 | Data Safety declara "nenhum dado coletado/compartilhado" (dados só no aparelho); app **não** marcado como voltado para crianças | Console |

## 6. Critérios de aceitação (verificáveis, sem inventar resultado)

- [ ] AC1 — PR draft aberto de `play-store/vaidajogo` para `main` com **exatamente 3
  arquivos** (R2, R3, R4) e diff conferido linha a linha.
- [ ] AC2 — `flutter analyze` em `mobile/` sem erros (rodar localmente; resultado a
  registrar, não presumido).
- [ ] AC3 — `flutter test` em `mobile/` executado; resultado registrado como está
  (passou/falhou, com o log).
- [ ] AC4 — `flutter build appbundle --release` local **ou** via workflow (tag
  `v1.0.3`) gera AAB com `versionCode 5` e `targetSdk 35` (R8).
- [ ] AC5 — AAB na faixa de teste interno do Play Console (R9).
- [ ] AC6 — URL pública da política de privacidade respondendo 200 e informada no
  Console (R10).
- [ ] AC7 — Ficha da loja completa e teste interno com o fluxo completo executado
  sem pedir internet (R11, §3.6).
- [ ] AC8 — Nenhum segredo commitado: sem `key.properties`, `*.jks`, senhas ou
  keystore no repo (verificar com `git status` + busca antes do push).

## 7. Plano em loops (especificar → implementar → testar → revisar → refletir)

| Loop | Fazer | Gate |
|---|---|---|
| **L0 — Especificar** | Esta TASK-SDD + `readiness.md` + `release-checklist.md` | Documento revisado; pendências P1–P6 listadas com perguntas exatas |
| **L1 — Enviar docs** | Branch `play-store/vaidajogo` + 3 arquivos + PR draft + Issue | AC1; diff de 3 arquivos conferido; nada além disso no push |
| **L2 — Workflow (via web)** | Fixar Flutter `3.32.x` → `3.32.8` em `deploy-android.yml` **pela interface web** (arquivo `.github/workflows/*` é bloqueado 403 via API) | Arquivo no repo com a versão fixada; mudança registrada |
| **L3 — Ficha e privacidade** | Resolver P2–P5 (URL, e-mail, ícone PNG 1024, grafia); publicar `privacidade.html`; montar assets da loja | R10, R11; placeholder da §8 substituído pelo e-mail real |
| **L4 — Validar pipeline** | Merge do PR (só com autorização) → tag `v1.0.3` → acompanhar Action → baixar AAB → conferir R8 | AC4; se a Play rejeitar por `versionCode` já usado, subir para `1.0.4+6` e repetir |
| **L5 — Testar e publicar** | Upload manual (teste interno) → fluxo completo → teste fechado (12 testadores / 14 dias, se conta pessoal nova) → produção | AC5, AC7 |
| **L6 — Reflexão** | Registrar o que falhou no L4/L5 (secrets? Flutter × Dart? `versionCode`?), atualizar este documento e a checklist; a partir da 2ª versão, só subir a versão no `pubspec.yaml` + tag | Documento atualizado com o aprendizado real |

## 8. Testes a rodar (sem inventar resultados)

| Teste | Onde | Status |
|---|---|---|
| `flutter analyze` em `mobile/` | Local / CI | **Não rodado** — registrar o resultado quando rodar |
| `flutter test` em `mobile/` | Local / CI | **Não rodado** — registrar o resultado quando rodar |
| `flutter build appbundle --release` | Local (validação) ou workflow (tag `v1.0.3`) | **Não rodado** — o gate é o AAB com R8 |
| Validação do pipeline pela tag `v1.0.3` | GitHub Actions (aba Actions, com login — check-runs não são legíveis via API) | **Não executada** — acompanhar o log do passo que ficar vermelho; suspeitos conhecidos: secrets (P1), Flutter 3.32.x × Dart `^3.8.1` (ver §9), `distribution/whatsnew` (existe) |
| Teste interno — fluxo completo | Aparelhos de teste | **Não executado** — cadastrar jogador → check-in → marcar pago → sortear times → campeonato → PDF/estatísticas; conferir que nada pede internet |
| Ícone/launcher | Primeiro build | **Não validado** — `mobile/assets/images/app_icon.png` é JPEG com nome `.png`; `launcher_icon` em todas as densidades não foi verificado (busca não indexa PNGs). O build falha ou o app abre com ícone padrão se faltar |

## 9. Riscos

- **Flutter `3.32.x` × Dart `^3.8.1` (limítrofe).** O workflow fixa
  `flutter-version: '3.32.x'` e o `pubspec.yaml` exige Dart `^3.8.1`. O `3.32.x`
  mais recente traz Dart 3.8.1, então deve resolver — mas se o resolvedor pegar um
  patch antigo (Dart 3.8.0), o `flutter pub get` falha. Proposta: fixar `3.32.8`
  (ou afrouxar o SDK para `^3.8.0`). Confirmar no log da primeira execução.
  **O arquivo é `.github/workflows/*` e está BLOQUEADO 403 via API — a mudança vai
  pela interface web, separadamente, e NÃO faz parte deste push.**
- **Ícone JPEG com nome `.png`.** `mobile/assets/images/app_icon.png` (SHA
  `8fa02f9b…`) começa com os bytes mágicos JPEG (`/9j/`); dimensões desconhecidas.
  `flutter_launcher_icons` pode rejeitar ou converter errado.
- **`versionCode` 5 já usado?** Se um AAB `1.0.3+5` já tiver sido enviado alguma vez,
  a Play rejeita o reenvio com o mesmo `versionCode`. Fallback: `1.0.4+6`.
- **Grafia inconsistente.** Manifest e app Flutter: **"Vai Dar Jogo"**. Web/README:
  **"Vai da Jogo"**. A ficha proposta usa "Vai Dar Jogo" (a do app) — confirmar (P5).
- **Data de nascimento de jogadores.** O app guarda `birthDate` (opcional), só no
  aparelho. Se o público incluir menores organizando peladas, declarar com precisão
  no Console; não marcar o app como voltado para crianças.

## 10. Pendências — perguntas exatas

- **P1 — 5 secrets do workflow.** Os 5 secrets
  (`ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`,
  `ANDROID_KEY_ALIAS`, `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`) já estão cadastrados em
  `Settings → Secrets → Actions` do repo? E a service account já tem acesso à conta
  Play e à API (Play Console → Configuração → Acesso à API)?
  **Status: DIVERGÊNCIA — verificado via API em 16/12 (`gh secret list`,
  `gh variable list`, `gh api .../environments`): nenhum secret e nenhum
  environment cadastrados no repo no momento desta checagem, apesar da
  confirmação anterior do usuário. Bloqueia R7/L4 — precisa ser corrigido
  (cadastrar os 5 secrets) antes de criar a tag `v1.0.3`.**
- **P2 — App no Play Console.** O app `com.c1c3ru.vaidarjogo` já foi criado no Play
  Console? A conta é pessoal ou organizacional?
  **Status: respondido pelo usuário em 16/12 — app já criado; conta **pessoal**.
  Implica teste fechado obrigatório com ≥ 12 testadores por 14 dias antes da
  produção (§3.6, R6).**
- **P3 — URL pública do site e e-mail de contato.** Qual é a URL pública do site
  (Netlify) para hospedar a política de privacidade? E qual e-mail de contato vai
  na política (§8 de `public/privacidade.html`) e na ficha?
  **Status: resolvido — e-mail respondido pelo usuário em 16/12
  (`cicerosilva.ifce@gmail.com`) e já preenchido na §8 de `privacidade.html`.
  URL pública confirmada pelo usuário em 16/12: `https://vaidarjogo.netlify.app`
  (deploy automático a partir da `main` — site conectado ao `siteId
  de74f409-0eee-4a48-981e-f0b5d41c7e51`). Verificado por `curl`: a política já
  responde 200 em `https://vaidarjogo.netlify.app/privacidade.html` — hoje
  ainda com o placeholder de e-mail antigo, porque reflete a `main` sem este
  PR; passa a mostrar o e-mail real assim que este PR for mesclado. URL a
  informar no Play Console: `https://vaidarjogo.netlify.app/privacidade.html`.**
- **P4 — Ícone.** A arte original do ícone existe em PNG 1024×1024 (o arquivo no
  repo é JPEG com nome `.png`)? Rodar `dart run flutter_launcher_icons` e criar o
  ícone da loja 512×512 PNG a partir da mesma arte.
  **Status: confirmado via `file(1)` em 16/12 — era JPEG 640×640 com nome
  `.png`. Usuário optou por reencodar o mesmo desenho como PNG real (sem
  redesenhar) em vez de esperar arte original maior; `app_icon.png` convertido
  para PNG verdadeiro 640×640 RGBA. Resolução segue abaixo do 1024×1024 ideal —
  acima do mínimo de 512×512 da Play. Os ícones Android e iOS foram
  regenerados com flutter_launcher_icons 0.14.4 em ambiente isolado.
  A arte da loja está em `docs/play-store/assets/icon-512.png`.**
- **P5 — Grafia oficial na loja.** "Vai Dar Jogo" (app) ou "Vai da Jogo" (web)?
  **Status: resolvido — o código já mesclado (`pubspec.yaml`, `privacidade.html`,
  manifest do app) usa "Vai Dar Jogo" de forma consistente. Adotado como grafia
  oficial da ficha.**
- **P6 — Tag/AAB anterior.** Alguma tag `v*` já foi enviada antes / algum AAB
  `1.0.3+5` já subiu para a Play?
  **Status: resolvido via API em 16/12 (`git tag`, `gh release list`,
  `gh run list`) — só existe a tag `v1.0.2` (02/07/2026, anterior e sem relação
  com esta release). O workflow "Deploy Android to Google Play" nunca executou
  nenhuma vez. Nenhum AAB `1.0.3+5` foi enviado à Play.**
- **P7 — `distribution/whatsnew/whatsnew-pt-BR`.** Já existe na `main` com o texto
  "Correção de bugs e melhorias de desempenho". O texto proposto localmente é
  outro. **Sem confirmação explícita do usuário, NÃO sobrescrever — fora deste
  push, registrado como pendente.**

## 11. O que NÃO fazer

- ❌ Não tentar enviar `.github/workflows/deploy-android.yml` (nem nenhum arquivo
  `.github/workflows/*`) via API — retorna 403. A fixação do Flutter em `3.32.8`
  vai pela interface web, separadamente.
- ❌ Não sobrescrever `distribution/whatsnew/whatsnew-pt-BR` sem confirmação
  explícita do usuário (o arquivo já existe na `main` com outro texto).
- ❌ Não commitar `mobile/android/key.properties`, `*.jks`, keystore ou senhas —
  o keystore vive só como secret (`ANDROID_KEYSTORE_BASE64`).
- ❌ Não commitar direto na `main` — todo o trabalho vai pela branch
  `play-store/vaidajogo` + PR.
- ❌ Não fazer merge, não criar tag `v1.0.3`, não publicar nada na Play sem
  autorização explícita do usuário.
- ❌ Não inventar resultado de build, teste ou execução de workflow — registrar
  "não rodado / não validado" até haver evidência.
- ❌ Não alterar nenhum outro arquivo além dos 3 do §3 (itens 2–4).
