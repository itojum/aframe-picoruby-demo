require "aframe"

AFrame::Scene.ready

shark = AFrame::Entity.create(
  "a-entity",
  class: "grabbable",
  grab_target: { grab_color: "none" },
  gltf_model: "#whale-shark",
  position: [0.3, 2.4, -2.5],
  scale: [0.5, 0.5, 0.5]
)

# 「持てるよ」の札。a-text の標準フォントには日本語がないので、
# canvas に文字を描いて板（a-plane）に貼る。
label = JS.document.createElement("canvas")
label[:id] = "grab-label"
label[:width] = 512
label[:height] = 160
label[:style][:display] = "none"
ctx = label.getContext("2d")
ctx[:fillStyle] = "rgba(0, 0, 0, 0.55)"
ctx.beginPath
ctx.roundRect(0, 0, 512, 160, 48)
ctx.fill
ctx[:fillStyle] = "#ffffff"
ctx[:font] = "bold 96px sans-serif"
ctx[:textAlign] = "center"
ctx[:textBaseline] = "middle"
ctx.fillText("持てます！", 256, 84)
JS.document[:body].appendChild(label)

# ジンベエザメの子にして、持って動かしても頭の上についてくるようにする。
# 位置と大きさはジンベエザメの中の座標（0.5 倍される）。
AFrame::Entity.create(
  "a-plane",
  parent: shark,
  position: [-0.7, 2.8, -1.3],
  width: 4,
  height: 1.25,
  material: { src: "#grab-label", shader: "flat", transparent: true }
)
