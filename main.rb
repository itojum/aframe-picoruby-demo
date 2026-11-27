require "aframe"

class Swim < AFrame::Component
  register "swim"
  schema speed: 1.2, width: 25

  SURFACE = -0.95
  DEPTH = 0.8
  GLIDE_SECONDS = 12.0
  CLIMB_SECONDS = 6.0

  def init
    rest
  end

  def tick(time, delta)
    seconds = delta / 1000.0

    if @resting
      @rest_left -= seconds
      start_crossing if @rest_left <= 0
      return
    end

    @time += seconds
    el.position.x += @direction * data.speed * seconds
    dive
    rest if el.position.x.abs > data.width
  end

  private

  def rest
    @resting = true
    @rest_left = between(3, 11)
    el.object3D.visible = false
  end

  def start_crossing
    @resting = false
    @time = between(0, GLIDE_SECONDS + CLIMB_SECONDS)
    @direction = rand(2) == 0 ? 1 : -1
    el.set_position(-@direction * data.width, SURFACE, -between(7, 15))
    el.object3D.visible = true
  end

  def dive
    phase = @time % (GLIDE_SECONDS + CLIMB_SECONDS)
    heading = @direction * Math::PI / 2

    if phase < GLIDE_SECONDS
      el.position.y = SURFACE - DEPTH * ease(phase / GLIDE_SECONDS)
      el.rotation.y = heading
    else
      el.position.y = SURFACE - DEPTH + DEPTH * ease((phase - GLIDE_SECONDS) / CLIMB_SECONDS)
      el.rotation.y = heading + Math.sin(@time * 4) * 0.08
    end
  end

  def ease(t)
    (1 - Math.cos(Math::PI * t)) / 2
  end

  def between(min, max)
    min + (max - min) * rand(1001) / 1000.0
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

3.times do
  AFrame::Entity.create(
    "a-entity",
    gltf_model: "#whale-shark",
    swim: {}
  )
end
