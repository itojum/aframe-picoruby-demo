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

hint = AFrame::Entity.create(
  "a-entity",
  parent: shark,
  label: { value: "持てます！", height: 1.25 },
  position: [-0.7, 2.8, -1.3]
)

shark.addEventListener("grab") { |_event| hint.set_attribute(:label, :value, "つかんだ！") }
shark.addEventListener("release") { |_event| hint.set_attribute(:label, :value, "持てます！") }
