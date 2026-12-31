-- Extra autostart processes.
-- o.launch_on_start("my-service")

-- ここから下は、旧 autostart.conf から移行した個人用の自動起動です。
hl.on("hyprland.start", function()
  -- Spotify をワークスペース8で、フォーカスを奪わずに起動します。
  hl.exec_cmd("spotify", { workspace = "8 silent" })

  -- keyd のアプリケーションごとのキーマップを、デーモンとして起動します。
  hl.exec_cmd("keyd-application-mapper -d")

  -- OpenRGB をトレイに常駐させ、全デバイスを消灯します。
  hl.exec_cmd("openrgb --startminimized --mode direct --color 000000")
end)
