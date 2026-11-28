require "aframe"

# ジンベエザメが沖を横切る。渡りきったら姿を消して何秒か休み、また反対側から出てくる
class Swim < AFrame::Component
  register # "swim"
  schema speed: 1.2, width: 25

  SURFACE = -0.95
  DEPTH = 0.8
  GLIDE_SECONDS = 12.0
  CLIMB_SECONDS = 6.0
  CYCLE_SECONDS = GLIDE_SECONDS + CLIMB_SECONDS

  def init
    rest
  end

  def tick(time, delta)
    return if @resting

    @time += delta_seconds
    el.position.x += @direction * data.speed * delta_seconds
    dive
    rest if el.position.x.abs > data.width
  end

  private

  def rest
    @resting = true
    el.visible = false
    after(random(3, 11)) { start_crossing }
  end

  def start_crossing
    @resting = false
    @time = random(0, CYCLE_SECONDS)
    @direction = rand(2) == 0 ? 1 : -1
    el.position = [-@direction * data.width, SURFACE, -random(7, 15)]
    el.visible = true
  end

  # ゆっくり潜り（GLIDE）、尾を振りながら浮かび上がる（CLIMB）をくり返す
  def dive
    phase = @time % CYCLE_SECONDS
    heading = @direction * Math::PI / 2

    if phase < GLIDE_SECONDS
      el.position.y = SURFACE - DEPTH * AFrame::Easing.ease_in_out_sine(phase / GLIDE_SECONDS)
      el.rotation.y = heading
    else
      el.position.y = SURFACE - DEPTH + DEPTH * AFrame::Easing.ease_in_out_sine((phase - GLIDE_SECONDS) / CLIMB_SECONDS)
      el.rotation.y = heading + Math.sin(@time * 4) * 0.08
    end
  end
end

# 掴んだとき・離したときに、札（label）の文字を変える。札はこのコンポーネントが子として作る
class GrabHint < AFrame::Component
  register # "grab-hint"
  schema idle: "もてます！", grabbed: "つかんだ！"

  on(:grab) { @hint.set_attribute(:label, value: data.grabbed) }
  on(:release) { @hint.set_attribute(:label, value: data.idle) }

  def init
    @hint = AFrame::Entity.create(
      "a-entity",
      parent: el,
      label: { value: data.idle, height: 1.25 },
      position: [-0.7, 2.8, -1.3]
    )
  end

  def remove
    @hint.remove
  end
end

AFrame::Scene.ready

AFrame::Entity.create(
  "a-entity",
  :grab_hint,
  class: "grabbable",
  grab_target: { grab_color: "none" },
  gltf_model: "#whale-shark",
  position: [0.3, 2.4, -2.5],
  scale: 0.5
)

3.times do
  AFrame::Entity.create("a-entity", :swim, gltf_model: "#whale-shark")
end
