# KDE6 Touch Start

タッチ操作でスクロールできる、KDE Plasma 6 用のフルスクリーンのアプリケーションランチャーです。
KDE Plasma 6.6 の「アプリケーションダッシュボード」（Kicker）をもとにしています。

- ウィジェット ID: `xyz.enoki.kde6touchstart`
- 製作: エノキ電気 ENOKI ELECTRONICS（https://enoki.xyz）
- Motivnavi OS に標準で入っています。

## 標準のダッシュボードとの違い

標準のアプリケーションダッシュボードでは、アイコンの一覧を指でなぞるとスクロールせず、
アイコンをドラッグしてしまいます（アイコンの上でマウス操作を受け取る領域が、タッチ由来の操作まで受け取るため）。

| 操作       | 標準                         | KDE6 Touch Start                          |
| ---------- | ---------------------------- | ----------------------------------------- |
| 指でなぞる | アイコンをドラッグしてしまう | 一覧がスクロールする                      |
| タップ     | 起動                         | 起動                                      |
| 長押し     | （何もしない）               | 右クリックメニュー（お気に入りに追加など）|
| マウス操作 | 標準どおり                   | 標準どおり（ドラッグで並べ替えも可）      |

タッチでのお気に入りの並べ替え（ドラッグ）はできません。並べ替えはマウスで行ってください。

## ビルド

```sh
./build-deb.sh
# → ./dist/kde6-touch-start.deb
```

## インストール

```sh
sudo apt install ./dist/kde6-touch-start.deb
systemctl --user restart plasma-plasmashell   # またはログインし直す
```

## 使い方

1. パネルのランチャー（スタートボタン）を右クリック →「代替を表示」
2. 「KDE6 Touch Start」を選ぶ

新しいユーザーの既定にするには、切り替えた後の `~/.config/plasma-org.kde.plasma.desktop-appletsrc` を `/etc/skel` に入れてください。
ランチャーを切り替えるとお気に入りは初期状態に戻るので、必要ならお気に入りを登録し直してから入れてください。

## 変更点（元のソースとの差分）

元のソース: [plasma-desktop](https://invent.kde.org/plasma/plasma-desktop) の `Plasma/6.6` ブランチ `applets/kicker`
（コミット `4f0699c91def32a5e1b365f9eae228c2f5deb48e`）

- `contents/ui/ItemGridView.qml`: グリッド全体を覆う `hoverArea`（MouseArea）が、タッチスクリーン由来の
  合成マウスイベント（`mouse.source` が `Qt.MouseEventNotSynthesized` 以外）を受け取らないようにした。
  タッチの操作は下のアイコン（ItemDelegate）に届き、タップで起動、なぞるとスクロールになる。
- `contents/ui/ItemAbstractDelegate.qml`: 長押し（`pressAndHold`）で右クリックメニューを開くようにした。
- `main.qml`・`CompactRepresentation.qml`・`ConfigGeneral.qml`: ウィジェット ID が変わっても
  常にフルスクリーン（ダッシュボード）として動くようにした（`isDash: true`）。
- 翻訳: 標準の Kicker の翻訳（`plasma_applet_org.kde.plasma.kicker`）をそのまま使うよう、
  `i18n()` などを `i18nd()` などに置き換えた。
- `metadata.json`: ID・名前を変更。`org.kde.plasma.launchermenu` を提供するので「代替を表示」に出る。

コード中の変更箇所には `// KDE6 Touch Start:` のコメントを付けています。

## 注意

- Plasma 6.6 用です。Plasma を大きく更新した場合は、新しい `applets/kicker` を取り込み直してください。
- ライセンスは元のソースと同じ GPL-2.0-or-later です（`LICENSE`）。
