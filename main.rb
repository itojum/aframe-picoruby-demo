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

# 浜辺のヤシの木を、AFrame.scene の中で box や sphere と同じように書ける部品にする。
# ブロックは instance_eval で動くので、部品はトップレベルの def ではなく Builder に足す
class AFrame::Builder
  TRUNK_COLORS = ["#8b5a2b", "#7a4b22"]
  FROND_COLORS = ["#2e8b57", "#3a9d5d", "#277a4b"]

  # 幹を少しずつ曲げながら積み、てっぺんに葉と実を付ける
  def palm_tree(position:, height: 4.0, bend: 3, turn: 0, fronds: 7)
    entity position: position, rotation: [0, turn, 0] do
      palm_trunk(10, height / 10.0, 0.2, bend) do
        palm_crown(fronds)
      end
    end
  end

  private

  # 幹のひと節。次の節はこの節の先に子として付けるので、曲がりが積み重なって弓なりになる
  def palm_trunk(count, length, radius, bend, &crown)
    entity rotation: [0, 0, bend] do
      cone position: [0, length / 2, 0], height: length * 1.05,
           radius_bottom: radius, radius_top: radius * 0.92,
           color: TRUNK_COLORS[count % 2]
      entity position: [0, length, 0] do
        if count > 1
          palm_trunk(count - 1, length, radius * 0.92, bend, &crown)
        else
          instance_eval(&crown)
        end
      end
    end
  end

  # 葉を放射状に広げ、風でゆっくり揺らす。根もとに実を3つ付ける
  def palm_crown(fronds)
    sway = { property: "rotation", to: [3, 0, -4], dir: "alternate", loop: true,
             dur: (AFrame.random(2.5, 4) * 1000).to_i, easing: "easeInOutSine" }
    entity animation: sway do
      fronds.times do |i|
        entity rotation: [0, 360.0 * i / fronds + AFrame.random(-10, 10), AFrame.random(-5, 10)] do
          palm_frond(FROND_COLORS[i % FROND_COLORS.size])
        end
      end
      3.times do |i|
        angle = Math::PI * 2 * i / 3
        sphere position: [Math.cos(angle) * 0.18, -0.12, Math.sin(angle) * 0.18],
               radius: 0.12, color: "#6b4423"
      end
    end
  end

  # 葉1枚。根もと・なか・先の3枚の板を、それぞれ前の板の先に子として付け、先ほど垂れ下がる
  def palm_frond(color)
    entity rotation: [0, 0, 20] do
      box position: [0.4, 0, 0], width: 0.8, height: 0.03, depth: 0.45, color: color
      entity position: [0.8, 0, 0], rotation: [0, 0, -30] do
        box position: [0.35, 0, 0], width: 0.7, height: 0.03, depth: 0.38, color: color
        entity position: [0.7, 0, 0], rotation: [0, 0, -35] do
          box position: [0.25, 0, 0], width: 0.5, height: 0.03, depth: 0.25, color: color
        end
      end
    end
  end
end

AFrame::Scene.ready

# 浜辺にヤシの木を並べる（波打ち際は z = -4。シーサーの台座は x = ±1.42）
AFrame.scene do
  palm_tree position: [-5, 0, -1.5], height: 4.5, bend: 3, turn: 160
  palm_tree position: [-7.5, 0, 1], height: 3.6, bend: 2, turn: 200
  palm_tree position: [5.5, 0, -2], height: 5.0, bend: 3, turn: 10
  palm_tree position: [8.5, 0, 0.5], height: 3.8, bend: 4, turn: -20
end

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
