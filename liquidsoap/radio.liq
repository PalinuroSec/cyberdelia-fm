# Cyberdelia Radio playout.
#
# Live DJ source (connect to :8005 on mount /live) takes priority;
# otherwise the MP3s in /music are shuffled and looped forever.
# ID3 artist/title tags follow the audio to listeners automatically.

radio = fallback(
    track_sensitive = false,
    [
        input.harbor(
            "/live",
            port = 8005,
            password = environment.get("ICECAST_SOURCE_PASSWORD")
        ),
        mksafe(playlist("/music")),
    ]
)

output.icecast(
    %mp3(bitrate = 128, samplerate = 44100, stereo = true),
    host = "icecast",
    port = 8000,
    password = environment.get("ICECAST_SOURCE_PASSWORD"),
    mount = "stream.mp3",
    public = false,
    name = "Cyberdelia Radio",
    radio
)
