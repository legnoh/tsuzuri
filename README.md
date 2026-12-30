# Tsuzuri

Tsuzuriは、USB接続したScanSnap iX110で連続スキャンし、原稿の傾きと文字の向きを自動補正して検索可能なPDFにまとめるmacOSアプリです。OCRで読み取った日付や件名をファイル名に使い、iCloud Driveの「書類」から保存先を提案します。Apple Intelligenceが利用できるMacでは、オンデバイスモデルも提案に使います。

## インストール

```sh
brew install --cask legnoh/etc/tsuzuri
```

Apple Silicon搭載MacとmacOS 26 Tahoe以降が必要です。Homebrewはスキャンに必要な `sane-backends` もインストールします。Apple Intelligenceによる提案には、システム設定でApple Intelligenceを有効にし、オンデバイスモデルが利用できる状態にしてください。PDFのOCRにはmacOSのVisionを使います。

GitHub ReleasesからZIPを取得して手動でもインストールできます。その場合は `brew install sane-backends` を別途実行してください。

## 使い方

1. ScanSnap Homeを終了し、iX110をUSBでつないで給紙カバーを開けます。
2. Tsuzuriを開いた状態で、iX110本体のScanボタンかアプリの「スキャン開始」を押し、原稿を1枚ずつ差し込みます。
3. プレビューでページを選び、必要に応じて削除や左右90度の回転を行います。手動で回転したページは、その向きで保存します。
4. 「スキャン停止」を押し、「保存(PDF)」からファイル名と保存先を確認します。

## ビルド

Apple Silicon搭載Mac、macOS 26以降のSDKを提供するXcodeまたはCommand Line Tools、Python 3、Homebrew版の `sane-backends` が必要です。

```sh
./scripts/build.zsh
```

`dist/` にアドホック署名付きのZIPを生成します。スキャンにはHomebrew版SANEを使います。

## ライセンス

Tsuzuriは [MIT License](LICENSE) で公開しています。Homebrewで別途導入する [SANE](https://sane-project.org/license.html) には、SANE自身のライセンスが適用されます。
