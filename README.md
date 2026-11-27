# aframe-picoruby-demo

沖縄の浜辺にシーサーが並び、空をジンベエザメが泳ぐ WebXR の空間です。
ブラウザで開くだけで見られます：https://itojum.github.io/aframe-picoruby-demo/
空・砂浜・シーサーは HTML に置き、ジンベエザメを作って動かす部分だけを Ruby（[main.rb](main.rb)）で書いています。

Ruby は [PicoRuby.wasm](https://github.com/picoruby/picoruby/tree/master/mrbgems/picoruby-wasm) でブラウザ上で動き、[aframe_picoruby](https://github.com/itojum/aframe-picoruby) を通して [A-Frame](https://aframe.io/) のシーンを操作します。

## 見方

- PC：マウスのドラッグで見回し、WASD キーで移動します
- VR ヘッドセット（Meta Quest など）：ブラウザで開き、右下の VR ボタンで中に入れます

手元で動かすときは `ruby script/server` を実行し、http://localhost:3000 を開きます。

## ファイル

| ファイル | 内容 |
| --- | --- |
| `index.html` | シーン。空・砂浜・シーサーを置く |
| `main.rb` | 泳ぐ部品（`Swim`）を Ruby で定義し、ジンベエザメの群れを作る |
| `models/` | 3D モデル（GLB） |

## クレジット

3D モデルはすべて [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) で公開されているものを使っています。
どのモデルも、ポリゴン数を減らし、テクスチャを縮小して WebP にしています。

- "Shisa_male" by KEN_JP — https://sketchfab.com/3d-models/shisa-male-489a539bc55e46c989dffe112bc5dc88
- "Shisa_female" by KEN_JP — https://sketchfab.com/3d-models/shisa-female-d0109b6ce4c44b4aa747ef7859fd1693
- "Whale Shark | Game Ready" by Michael Janes-Villiard — https://sketchfab.com/3d-models/whale-shark-game-ready-9cdd9a151ff04a3b9228f66a2e00b1f4

## License

コードは MIT License です（[LICENSE](LICENSE)）。`models/` の 3D モデルは上のクレジットにあるとおり、それぞれの作者による CC BY 4.0 です。
