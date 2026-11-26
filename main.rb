# main.rb
require "aframe"

AFrame::Scene.ready                            # a-scene の読み込みを待つ
AFrame::CameraLock.install                     # 図形を掴んでいる間は視点を固定する
AFrame::Grabbable.attach_all(".my-grabbable")  # 図形をマウスで掴めるようにする
AFrame::Scene.run                              # フレームループ（戻ってこない）
