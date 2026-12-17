# EiKana

[![Xcode - Build and Analyze](https://github.com/kuniyoshi/EiKana/actions/workflows/objective-c-xcode.yml/badge.svg)](https://github.com/kuniyoshi/EiKana/actions/workflows/objective-c-xcode.yml)

「英数」と「かな」とを切り替えます

# 対応 OS

- macOS 27.2.1

# インストール手順

1. `EiKana.app` を「アプリケーション」フォルダにコピーします。
2. 「システム設定」→「プライバシーとセキュリティ」→「デバイスの制御とデータアクセス」を開きます。
3. 「＋」をクリックして `/Applications/EiKana.app` を追加し、EiKana のスイッチをオンにしてアクセスを許可します。
4. 「アプリケーション」フォルダから EiKana を起動します。

# Usage

1. 左コマンドキーを空打ちして英数にします
2. 右コマンドキーを空打ちしてかなにします

それぞれのコマンドキーはモディファイアとしてではなく、
単体で空打ちします。

# Specification

- IME の状態を「英数」にしたり「かな」にしたりします
- 通常、コマンドキーはモディファイアですが、このアプリでは
  コマンドキー単体で機能します。もちろん通常のモディファイア
  としての機能を制限しません
- アプリアイコンはドックに表示しません。上段のメニーにだけ表示します
