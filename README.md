# Kindle Window Capture to PDF

macOS上のKindleアプリのウィンドウを連続スクリーンショットし、撮影したPNG画像をPDFKitで1つのPDFにまとめるAppleScriptです。

> **注意**  
> このツールは、著作権・利用規約を守り、自分に権利のあるコンテンツ、または私的利用の範囲でのみ使用してください。生成したPDFの配布・共有・販売はしないでください。

## できること

- Kindleアプリのウィンドウ範囲を自動取得
- ページを自動でめくりながらスクリーンショット保存
- 同じページが続いた場合に最終ページとして検知
- 撮影画像をPDFに自動変換
- 画像の一時フォルダ削除または保存先フォルダを開く

## 動作環境

- macOS
- Kindle for Mac
- Script Editor（スクリプトエディタ）
- アクセシビリティ権限
- 画面収録権限

## インストール

このリポジトリをダウンロードまたはcloneします。

```bash
git clone https://github.com/totetote1/kindle-window-capture-to-pdf.git
cd kindle-window-capture-to-pdf
```

`kindle-window-capture-to-pdf.applescript` をmacOSの「スクリプトエディタ」で開いて実行します。

## 使い方

1. Kindleアプリを起動する
2. 読みたい本を開く
3. Kindleウィンドウのサイズを調整する
4. このAppleScriptを実行する
5. 開始ページ番号を入力する
6. 最大撮影枚数を入力する
7. ページめくり後の待機秒数を入力する
8. 縦書き・横書きに合わせてめくり方向を選ぶ
9. 撮影完了後、PDFが `Downloads` フォルダに保存されます

## 権限設定

初回実行時にmacOSの権限許可が必要になることがあります。

### アクセシビリティ

`システム設定` → `プライバシーとセキュリティ` → `アクセシビリティ`

以下を許可してください。

- スクリプトエディタ
- ターミナル
- Kindle

### 画面収録

`システム設定` → `プライバシーとセキュリティ` → `画面収録`

以下を許可してください。

- スクリプトエディタ
- ターミナル

## 出力先

PDF:

```text
~/Downloads/Kindle_Book_YYYYMMDD_HHMMSS.pdf
```

一時画像フォルダ:

```text
~/Downloads/kindle_temp_YYYYMMDD_HHMMSS/
```

## 設定項目

| 項目 | 説明 |
|---|---|
| 開始ページ番号 | 保存ファイル名の連番開始番号 |
| 最大撮影枚数 | 撮影する最大ページ数 |
| 待機秒数 | ページめくり後の描画待ち時間 |
| めくり方向 | 縦書きなら左、横書きなら右 |

## よくあるトラブル

### Kindleアプリが見つからない

Kindleアプリを起動してから再実行してください。

### ページがうまくめくれない

Kindleウィンドウを前面に出してから実行してください。  
また、アクセシビリティ権限を確認してください。

### 画像が黒くなる・撮影できない

画面収録権限を確認してください。  
権限を変更した後は、スクリプトエディタやターミナルの再起動が必要な場合があります。

### 最終ページ検知が早すぎる

ページめくり後の待機秒数を長めにしてください。

例:

```text
2.0
```

## GitHubへアップする手順

新しいprivateリポジトリとしてアップする例です。

```bash
git init
git add .
git commit -m "Initial commit"
git branch -M main
gh repo create kindle-window-capture-to-pdf --private --source=. --remote=origin --push
```

公開リポジトリにする場合は `--private` を `--public` に変更してください。

```bash
gh repo create kindle-window-capture-to-pdf --public --source=. --remote=origin --push
```

## Codexに依頼するプロンプト例

```text
このフォルダをGitHubにアップしてください。
リポジトリ名は kindle-window-capture-to-pdf にしてください。
README.md、LICENSE、.gitignoreを確認し、mainブランチで初回commitしてpushしてください。
GitHub CLIが使える場合は gh repo create を使ってください。
公開設定は public にしてください。
```

## 免責事項

このソフトウェアは現状のまま提供されます。  
利用者は、著作権法、各サービスの利用規約、所属地域の法律を確認したうえで自己責任で使用してください。

## License

MIT
