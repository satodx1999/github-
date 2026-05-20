# STEP 1: GitHubにおけるコード管理 Codespaces ＆ プルリクエスト 補足
##  GitHub Codespaces

GitHubが提供する「クラウド開発環境」です。  
パソコンにソフトをインストールしなくても、ブラウザ上ですぐにコードを書いたり動作確認ができます。

![codespaces](images/codespaces.png)

参考：[GitHub Codespaces とは - GitHub Docs](https://docs.github.com/ja/codespaces/about-codespaces/what-are-codespaces)

---

## GitHub Flow

GitHub Flowは、主にクラウド開発や継続的なデリバリーを意識した、シンプルな開発フローです。  
主に「mainブランチ」と「一時的な作業ブランチ（featureブランチ等）」だけを使います。

### 主なブランチ

| ブランチ名           | 役割                              |
|----------------------|-----------------------------------|
| main（またはmaster） | 常にデプロイ可能な安定版           |
| feature/xxx          | 新機能・修正などの作業用ブランチ   |

### ブランチの流れ

```mermaid
gitGraph
   commit id: "プロジェクト作成"
   branch feature/1
   branch feature/2
   checkout feature/1
   commit id: "新機能1の開発"
   checkout main
   merge feature/1 tag: "v1.0.0"
   checkout feature/2
   commit id: "新機能2の開発"
   checkout main
   merge feature/2 tag: "v1.1.0"
```

### 開発の流れ

1. **mainブランチから作業用ブランチ（feature/xxx）を作成**
2. **作業用ブランチで開発・修正を行う**
3. **コミットを積み重ねる**
4. **作業が終わったら、mainブランチに向けてプルリクエストを作成**
5. **プルリクエストのレビュー・テストが完了したらmainブランチにマージ**
6. **mainブランチは常にデプロイ可能な状態を保つ**

---


## Git Flow

Git Flowは、複数の役割別ブランチを使い分けることで大規模開発やリリース管理をしやすくするブランチ戦略です。
developブランチを中心に新機能開発を進め、リリース準備や緊急修正もブランチで整理して進めます。

### 主なブランチ

| ブランチ名       | 役割                               |
|------------------|------------------------------------|
| main（またはmaster）   | リリース済みの安定バージョン       |
| develop          | 開発中の最新の状態         |
| feature/xxx      | 新機能の開発用                     |
| release/xxx      | リリース準備用（小さなバグ修正のみ）                 |
| hotfix/xxx       | 緊急修正用                         |

### ブランチの流れ

```mermaid
gitGraph
   commit id: "プロジェクト作成"
   branch develop order: 3
   checkout develop
   commit id: "開発開始"
   branch feature1 order: 4
   branch feature2 order: 5
   checkout feature1
   commit id: "新機能1実装"
   checkout develop
   merge feature1
   checkout feature2
   commit id: "新機能2実装"
   checkout develop
   merge feature2
   branch release order: 2
   checkout release
   commit id: "軽微な修正"
   checkout main
   merge release tag: "v1.0.0"
   checkout develop
   merge release
   checkout main
   branch hotfix order: 1
   checkout hotfix
   commit id: "緊急修正"
   checkout main
   merge hotfix tag: "v1.0.1"
   checkout develop
   merge hotfix
```

### 開発の流れ

1. **mainブランチからdevelopブランチを作成**
2. **developブランチから作業用ブランチ（feature/xxx）を作成**
3. **作業用ブランチで開発・修正を行う**
4. **コミットを積み重ねる**
5. **作業が終わったらdevelopブランチに向けてプルリクエストを作成**
6. **プルリクエストのレビュー・テストが完了したらdevelopブランチにマージ**
7. **リリース準備ができたらreleaseブランチ（release/xxx）を作成**
8. **releaseブランチでテストや最終調整を行う**
9. **releaseブランチをmainとdevelopにマージ(mainで本番リリース)**
10. **本番環境でバグが見つかったらmainブランチからhotfixブランチ（hotfix/xxx）を作成**
11. **hotfixブランチで修正し、mainとdevelopにマージ**
