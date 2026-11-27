require "aframe"

class Swim < AFrame::Component
  register "swim"
  schema radius: 8, speed: 4, offset: 0

  def init
    @center = el.position.clone
  end

  def tick(time, delta)
    angle = deg_to_rad(data.offset + data.speed * time / 1000)
    el.position.x = @center.x + Math.cos(angle) * data.radius
    el.position.z = @center.z + Math.sin(angle) * data.radius
    el.rotation.y = -angle
  end
end

AFrame::Scene.ready

shark = AFrame::Entity.create(
  "a-entity",
  class: "grabbable",
  grab_target: { grab_color: "none" },
  gltf_model: "#whale-shark",
  position: [0.3, 2.4, -2.5],
  scale: [0.5, 0.5, 0.5]
)

hint = AFrame::Entity.create(
  "a-entity",
  parent: shark,
  label: { value: "持てます！", height: 1.25 },
  position: [-0.7, 2.8, -1.3]
)

shark.addEventListener("grab") { |_event| hint.set_attribute(:label, :value, "つかんだ！") }
shark.addEventListener("release") { |_event| hint.set_attribute(:label, :value, "持てます！") }

4.times do |i|
  AFrame::Entity.create(
    "a-entity",
    gltf_model: "#whale-shark",
    position: [0, 0.8 + i * 0.5, -28],
    scale: [0.3, 0.3, 0.3],
    swim: { offset: i * 90 }
  )
end
