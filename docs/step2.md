# STEP 2: CI/CD の概要補足資料

## CI/CDとは何か

- **CI（継続的インテグレーション）**  
  ソフトウェアのコードを頻繁に共有リポジトリに統合（マージ）する手法で、自動でビルドやテストを実行する仕組みです。  
  → バグの早期発見や品質向上が期待できます。

- **CD（継続的デリバリー／継続的デプロイ）**  
  テストに合格したコードを、自動で本番や検証環境にリリース（デプロイ）する仕組みです。  
  → 作業効率アップやリリースの安定化につながります。

- GitHubでCI/CDを実現するための仕組みが**GitHub Actions**です。


![CI/CDパイプライン](images/cicd.png)

参考：[What is CI/CD?](https://github.com/resources/articles/devops/ci-cd)

---

## GitHub ActionsによるCI/CDの流れ

### **GitHub Actions**とは 
  GitHub上でビルド、テスト、デプロイのCI/CDパイプラインを自動化できる仕組みです。

![GitHub Actionsのコンポーネント](images/github-actions-components.png)

参考：[GitHub Actions を理解する - GitHub Docs](https://docs.github.com/ja/actions/about-github-actions/understanding-github-actions)

- **主なトリガー**
  - `push`: コードがプッシュされた時
  - `pull_request`: プルリクエストが作成・更新された時など
  - `release`: リリースが作成された時

- **GitHub上でのCI/CDの流れの一例**

```mermaid
flowchart TD
    style A fill:#b3d1ff,stroke:#333,stroke-width:2,color:#222
    style C fill:#b3d1ff,stroke:#333,stroke-width:2,color:#222
    style B fill:#ffe0b2,stroke:#333,stroke-width:2,color:#222
    style D fill:#ffe0b2,stroke:#333,stroke-width:2,color:#222

    A[プルリクエスト作成（pull_request:openトリガー）]
    B[【Actions】CIワークフロー実行<br>（ビルド・テスト）]
    C[レビュー・マージ（pushトリガー）]
    D[【Actions】CDワークフロー実行<br>（デプロイ）]

    A --> B
    B --> C
    C --> D
```

### ワークフローファイルの構成
- ワークフロー（workflow）
  - YAMLファイル全体のこと。.github/workflows/に配置。


- **YAMLファイルの構成要素**
  - `on`: イベント（トリガー）。ワークフローが実行される「トリガー」を指定。
  - `jobs`: ジョブ。複数の作業単位を定義。並列や順序指定も可能。
  - `steps`: ステップ。ジョブ内で実行する具体的な「手順」。
  - `uses`: アクション。GitHub公式やOSSのアクションを使う場合に指定。
  - `run`: シェルコマンドを直接実行。

#### CIワークフローの例
```yaml
# ワークフローの名前。GitHubのActionsタブでこの名前が表示される
name: Node.js/Test-Build

# ワークフローが実行されるタイミング（トリガー）を定義
on:
  push: # コードがリポジトリにプッシュされたときに実行
    branches: [ main ] # mainブランチにプッシュされた場合のみ
  pull_request: # プルリクエストが作成または更新されたときに実行
    branches: [ main ] # mainブランチに対するプルリクエストのみ

# 実行するジョブ（タスクの集合）を定義
jobs:
  build-and-test: # ジョブの名前。任意でわかりやすい名前をつける
    runs-on: ubuntu-latest # ジョブを実行する環境。GitHubが提供する仮想マシン（ここでは最新のUbuntu）

    # ジョブ内で実行するステップ（手順）を定義
    steps:
      # 1. リポジトリのコードを仮想マシンにチェックアウト（取得）する
      - name: Checkout code
        uses: actions/checkout@v3 # GitHubが提供する公式アクションを使用。v3はバージョン

      # 2. Node.js環境をセットアップする（例：JavaScriptプロジェクトの場合）
      - name: Setup Node.js
        uses: actions/setup-node@v3 # Node.jsをインストールする公式アクション
        with:
          node-version: '16' # 使用するNode.jsのバージョン
          cache: 'npm' # npmのキャッシュを有効にして高速化

      # 3. 依存関係をインストールする
      - name: Install dependencies
        run: npm install # プロジェクトのpackage.jsonに基づいて依存関係をインストール

      # 4. テストを実行する
      - name: Run tests
        run: npm test # テストスクリプトを実行（package.jsonに定義されている必要あり）

      # 5. ビルドを実行する（必要であれば）
      - name: Build project
        run: npm run build # ビルドスクリプトを実行（package.jsonに定義されている必要あり）
```
