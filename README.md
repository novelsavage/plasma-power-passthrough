# Plasma Power Passthrough

KDE Plasma 6の通知領域に、外部電源で動作していてバッテリーの充放電が止まっている間だけ、緑のプラグを表示するウィジェットです。

![KDE Plasmaの通知領域。矢印で示した緑のプラグがパススルー給電の表示](docs/system-tray.png)

## インストール

1. [Releases](https://github.com/novelsavage/plasma-power-passthrough/releases/latest) から `plasma-power-passthrough.plasmoid` をダウンロードします。
2. ダウンロード先で以下を実行します。管理者権限は不要です。

   ```sh
   kpackagetool6 --type Plasma/Applet --install plasma-power-passthrough.plasmoid
   ```

3. パネルの通知領域を右クリックして設定を開き、「項目」で「パススルー給電」を有効にします。表示方法は「必要なときに表示」を選びます。複数の画面で表示する場合は、それぞれの画面の通知領域で有効にします。

項目が一覧に出ない場合は、一度ログアウトしてからログインし直します。更新には同じコマンドの `--upgrade` を使います。更新後に登録が外れた場合は、各通知領域で有効にし直してください。

削除する場合は以下を実行します。

```sh
kpackagetool6 --type Plasma/Applet --remove org.novelsavage.plasma.powerindicator
```

## 表示条件と対応環境

3秒ごとに Linux の `/sys/class/power_supply/AC/uevent` と `BAT0/uevent` を読み取ります。次の条件がすべて成立すると表示します。

- 外部電源がオンライン
- バッテリーの状態が `Not charging` または `Full`
- バッテリーの充放電電力が `0 W`

マウスを重ねるとバッテリー残量を確認できます。「パススルー」はLinuxの報告値からの判定です。ウィジェットによる操作は電源情報の読み取りのみです。

ThinkPad X1 Carbon Gen 9、Kubuntu、Plasma 6.6.7で内蔵画面と外部ディスプレイへの表示を確認しました。上記のデバイス名と項目を提供するLinux環境が対象です。Plasma5Supportの `executable` データエンジンが必要です。

## ビルド

```sh
(cd package && zip -r ../plasma-power-passthrough.plasmoid metadata.json contents)
zip plasma-power-passthrough.plasmoid LICENSE
```

ライセンスは [MIT](LICENSE) です。
