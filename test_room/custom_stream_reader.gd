extends Control
@onready var web_address: LineEdit = %WebAddress
@onready var connect_server: Button = %Connect
@onready var disconnect_server: Button = %Disconnect
@onready var packet_size: Label = %PacketSize
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

var stream: HttpDataStream

func _ready() -> void:
	connect_server.pressed.connect(_connect_to_server)
	disconnect_server.pressed.connect(_disconnect_from_server)

func _connect_to_server() -> void:
	var url = web_address.text
	if url == "":
		return
	stream = HttpDataStream.new()
	
	var res: Error = await stream.open_stream(url)
	print("Open Stream completed.")
	if res != OK:
		return
	print("Response OK, attempting to load up AudioStreamFFmpeg.")
	var asff = AudioStreamFFmpeg.new()
	asff.open_stream(stream)
	print("We finished open_stream()")
	audio_stream_player.stream = asff
	audio_stream_player.play()
	print("We started AudioStreamPlayer play()")

func _disconnect_from_server() -> void:
	audio_stream_player.stop()
	stream.close_stream()
