# main.rb
# ジンベエザメの群れを Ruby で作り、空に円を描いて泳がせる。
require "aframe"

# 毎秒 speed 度ずつ、半径 radius の円を描いて泳ぐ部品
class Swim < AFrame::Component
  register "swim"
  schema radius: 8, speed: 15, offset: 0

  def tick(time, delta)
    angle = deg_to_rad(data.offset + data.speed * time / 1000)
    el.position.x = Math.cos(angle) * data.radius
    el.position.z = Math.sin(angle) * data.radius
    el.rotation.y = -angle # 進む向きを向く（モデルの向きに合わせて調整）
  end
end

AFrame::Scene.ready

# 6匹を、円の上で 60 度ずつずらして作る
6.times do |i|
  AFrame::Entity.create(
    "a-entity", 
    parent: "#whale-sharks", 
    gltf_model: "#whale-shark",
    position: [0, 2 + i * 0.3, 0], 
    swim: { offset: i * 60 }
  )
end
