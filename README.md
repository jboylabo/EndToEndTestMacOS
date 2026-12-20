# EndToEndTestMacOS

e2e の macOS デスクトップ対応を試すためのサンプルリポジトリです。テスト対象として、画面に常駐する出発時刻カウントダウンアプリ「でかけどき」(SwiftUI) を同梱しています。

## e2e とは

[e2e](https://github.com/e2e-inc/e2e) は、Web・モバイル・デスクトップアプリ向けのオープンソース E2E(エンドツーエンド)テストフレームワークです(Apache-2.0)。

- テストは「自然言語のエージェントステップ」と「厳密なロケーター＋アサーション」を1つのテスト内で混ぜて書けます
- `agent.act('upgrade the workspace to the Pro plan')` のように日本語・英語の指示でアプリを操作させたり、`screen.getByRole('button', 'Sign in')` のような確定的なロケーターで検証したりできます
- CI では `agent.act` の操作を録画・リプレイするキャッシュ(`--strict-cache`)により、モデル呼び出しなしで毎回同じ結果を再現できます
- Claude Code・Codex・GitHub Copilot など既存のコーディングエージェントのサブスクリプションをモデルとして使え、API キーは必須ではありません

公式 GitHub: <https://github.com/e2e-inc/e2e>

## インストール手順

```sh
npx e2e init
```

```sh
npm install --save-dev e2e @e2e-dev/desktop
```

- npm がマシンに合わせたネイティブドライバ(`@e2e-dev/desktop-darwin-arm64` / `-darwin-x64`)を同梱するため、Rust や Xcode は不要です
- 必要な Node.js は `^22.22.3` または `>=24.8.0`

### Node.js のサポート状況(2026年12月時点)

エンジン要件を満たすバージョンのうち、サポート中なのは次の3系統です。**推奨は Active LTS の 26.x** です。

| バージョン | ステータス | サポート終了日(EOL) | エンジン要件 |
| --- | --- | --- | --- |
| 26.x (Lithium) | **Active LTS(推奨)** | 2029年4月30日 | ○ |
| 24.x (Krypton) | Maintenance LTS | 2028年4月30日 | ○ |
| 22.x (Jod) | Maintenance LTS | 2027年4月30日(残り約4か月) | ○ |
| 27.x | Alpha(2027年4月に Current 化予定) | 2030年4月予定 | 動くが Alpha のため非推奨 |
| 25.x / 23.x / 20.x / 18.x | EOL済み | 終了済み | × |

22.x も要件は満たしますが EOL が近いため、新規セットアップは 26.x にしてください。なお Node.js は 27 以降リリースサイクルが年1回になり、各メジャー版は Alpha → Current → LTS と進みます。
- 設定を新規作成するなら `npx e2e init --yes --engine desktop`、SwiftUI の完成例から始めるなら `npx e2e init my-app --example with-swiftui`
- セットアップ確認は `npx e2e doctor`

`e2e.config.ts` の例:

```ts
import type { E2EConfig } from 'e2e';
import { desktop } from '@e2e-dev/desktop';

export default {
  targets: [{ name: 'mac', engine: desktop(), app: { appPath: 'build/MyApp.app' } }],
} satisfies E2EConfig;
```

`app.appPath` にビルド済みの `.app` を指定するか、`app.bundleId` で `com.apple.calculator` のようなインストール済みアプリを指定します。

## macOS 対応について(公式ドキュメントの要約)

[`@e2e-dev/desktop`](https://www.npmjs.com/package/@e2e-dev/desktop) は、ネイティブ macOS アプリを **アクセシビリティツリー経由で読み取り・操作**するデスクトップエンジンです。Rust 製ドライバが NAPI-RS 経由でテストプロセス内に読み込まれ、ブラウザ・モバイル用エンジンと同じ `screen` / `expect` / `app` / `agent` の API でテストを書けます。

主なポイント:

- **動作環境**: macOS 13 以降(Windows 10 x64 以降のサポートもパッケージ README に記載)
- **権限**: e2e を起動する側(ターミナル・IDE・CI エージェント)に「システム設定 > プライバシーとセキュリティ」の **アクセシビリティ** と **画面収録**(スクリーンショット用)の許可が必要
- **バックグラウンド実行**: 操作は Accessibility API 経由なので、テスト中も自分のマウス・キーボードは使い放題。最前面に出す必要があるアプリは `--headed` または `desktop({ physicalInput: true })`
- **ロケーター**: `textbox`・`checkbox`・`combobox`・`button` など Web と同じロール名。`getByTestId` は `AXIdentifier`(AppKit/SwiftUI の `accessibilityIdentifier`)を参照
- **起動したアプリだけを触る**: 自分で開いたアプリには触れず、テスト終了時にエンジンが起動したコピーは終了される。起動プロセスには最小限の環境変数しか渡さず、秘密情報が漏れない設計
- **メニューバー対応**: ステータス項目はウィンドウと一緒に読み取られ、Dock アイコンを持たないアプリも対象にできます
- **未対応**: アプリのメニュー(File/Edit など)、ブラウザ・Electron・WebView 内のコンテンツ、`getByPlaceholder` など一部 API。対象ごとに 1 ワーカーまで

```ts
import { test } from '@e2e-dev/desktop';
import { credentials, expect } from 'e2e';

test('signs in', async ({ app, screen }) => {
  await app.open();
  await screen.getByRole('textbox', 'Username').fill(credentials.user('ada').username);
  await screen.getByRole('button', 'Sign in').tap();
  await expect(screen.getByTestId('status')).toContainText('Signed in');
});
```

## 注意:まだ実験段階です

> 2026年12月20日時点で、デスクトップ対応は **experimental(実験的)** のままです。

公式が明記している通り、安定版になるまでエンジンの API と挙動はパッチリリースを含めいつでも変わり得ます。

- `package.json` では `@e2e-dev/desktop` を **`^` なしの完全一致でピン留め** する
- アップグレード前に [リリースノート](https://github.com/e2e-inc/e2e/releases) を読む
- 執筆時点の最新版は `0.1.1`(nightly は `0.2.0-nightly` 系)

## このリポジトリのアプリ

`EndToEndTestMacOS/` は `@e2e-dev/desktop` のテスト対象に使える SwiftUI 製の常駐アプリです。

```bash
xcodebuild -scheme EndToEndTestMacOS -destination 'platform=macOS' \
  -configuration Debug -derivedDataPath build CODE_SIGN_IDENTITY=- build
```

ビルド後、`app.appPath` に `build/Build/Products/Debug/EndToEndTestMacOS.app` を指定すると、e2e の desktop ターゲットとして起動・操作できます。

## E2Eテスト

`tests/departure.e2e.ts` は「起動 → 出発時刻を22:00にセット → 開始 → 停止」のシナリオを実行します。

```bash
npm run test:e2e
```

- 実行前に上記の xcodebuild で `build/` 以下に `.app` をビルドしておく
- アクセシビリティ権限が必要(初回は `npx e2e doctor` で確認)
- 日付ピッカーは `physicalInput`(実ポインタ/キーボード)で操作しているため、テスト中はカーソルが実際に動きます

## リンク

- GitHub: <https://github.com/e2e-inc/e2e>
- npm(`@e2e-dev/desktop`): <https://www.npmjs.com/package/@e2e-dev/desktop>
- ドキュメント: <https://e2e.com/docs/desktop>
- リリースノート: <https://github.com/e2e-inc/e2e/releases>
