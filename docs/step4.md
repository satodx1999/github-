# STEP4: OIDC 認証を使用したデプロイ補足資料

## デプロイ先のAzure Functionsの作成
以下のボタンをクリックして、Azure Functionsのリソースを作成します。

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2Fyuma-722%2Fdemo%2Frefs%2Fheads%2Fmain%2Fgithub-fundamentals-training-template%2Ffunctions.json)

## OIDC（OpenID Connect）とは

OIDC（OpenID Connect）は、認証のためのオープンスタンダードであり、GitHub Actions から Azure へのデプロイ時にシークレットを使わずに認証できる仕組みです。
従来の方法ではサービスプリンシパルのシークレット（クライアント シークレット）をリポジトリに保存する必要がありました。
OIDC を使うと、ログインする度に短期の有効期限付きトークンを取得して認証するのでシークレットの期限切れによる管理コストがなくなります。

---
## OIDCの設定
### Azure 側での設定
1. Entra IDでアプリケーション登録をしてサービス プリンシパルを作成します。
2. 作成したEntra ID アプリケーションのフェデレーション認証情報を追加します。
3. デプロイ先のAzure リソースに対して、デプロイに必要なロールを割り当てます。

### GitHub側での設定
1. Azure側の情報を格納するための GitHub Environment Variablesを設定します。
    - 以下の3つを設定します。
        - `AZURE_CLIENT_ID`: Azure ポータルのアプリ登録で取得したクライアント ID
        - `AZURE_TENANT_ID`: Azure テナント ID
        - `AZURE_SUBSCRIPTION_ID`: Azure サブスクリプション ID
2. GitHub ActionsのワークフローでOIDCを使用するように設定します。
