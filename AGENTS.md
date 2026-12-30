# Tsuzuriの開発ガイド

## リポジトリの構成

- `Sources/ScanToShelf.swift` はSwiftUI画面、SANEとの連携、画像処理、VisionによるOCR、PDF出力、Foundation Modelsによる提案を実装しています。
- `Sources/` のスキャナーボタン監視コードはHomebrew版のlibsaneを使います。
- `Resources/Info.plist` にアプリのバージョンと動作要件を設定します。
- `scripts/build.zsh` はアプリのビルド、署名、ZIP作成を行います。

## 開発と検証

- Finder、Dock、ウィンドウ、配布ZIPには英語表記の `Tsuzuri` を使います。画面の案内とREADMEは日本語で記述します。
- スキャナーの識別は接続中の機器から行い、個別のシリアル番号をコードに固定しないでください。
- Apple Intelligenceを利用できない場合に備え、スキャン、VisionのOCR、手動編集、PDF保存への経路を維持してください。
- OCRや画像処理を変更するときは、複数ページのPDF、手動回転、自動切り出しのオン・オフ、文字検索への影響を確認してください。個人の書類をテスト用にコミットせず、合成データを使ってください。
- 変更後は `git diff --check` と `./scripts/build.zsh` を実行してください。スキャナーやApple Intelligenceを使う実機確認を行えなかった場合は、その範囲を明記してください。

## リリース

1. `Resources/Info.plist` のバージョンを確認し、公開対象のコミットから `./scripts/build.zsh` でZIPを生成します。
2. GitHub Releasesで `v<version>` を公開し、`Tsuzuri-<version>.zip` を添付します。リリース名は `Tsuzuri <version>` とします。
3. `shasum -a 256` で添付ZIPのチェックサムを取得し、`legnoh/homebrew-etc` の `Casks/tsuzuri.rb` にあるバージョンとSHA-256を更新します。
4. `brew fetch --force --cask legnoh/etc/tsuzuri` で公開ZIPの取得とチェックサムを検証します。
