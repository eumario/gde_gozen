extends DataStream
class_name HttpDataStream

var _client: HTTPClient
var _host: String
var _port: int
var _path: String
var _buffer: PackedByteArray = []
var _use_http: bool = false
var _sceneTree: SceneTree



func open_stream(url: String) -> Error:
	var uri: Dictionary = URI.parse_url(url)

	_host = uri.host
	_port = uri.port if uri.port != 0 else 443 if uri.proto == "https" else 80
	_path = uri.path

	_client = HTTPClient.new()
	_client.blocking_mode_enabled = false

	_sceneTree = Engine.get_main_loop()

	print("Connecting to host %s on port %d" % [_host, _port])

	var tls_options: TLSOptions = TLSOptions.client() if uri.proto == "https" else null
	var res: Error = _client.connect_to_host(_host, _port, tls_options)

	assert(res == OK)
	
	var status: HTTPClient.Status = _client.get_status()

	while status == HTTPClient.STATUS_CONNECTING or status == HTTPClient.STATUS_RESOLVING:
		res = _client.poll()
		await _sceneTree.process_frame
		status = _client.get_status()
	
	assert(_client.get_status() == HTTPClient.STATUS_CONNECTED)
	print("Connected to server, sending request for %s" % _path)
	
	var headers = ["User-Agent: Godot/1.0 (Godot)", "Accept: */*"]
	
	res = _client.request(HTTPClient.METHOD_GET, _path, headers)
	assert(res == OK)
	
	status = _client.get_status()

	while status == HTTPClient.STATUS_REQUESTING:
		res = _client.poll()
		await _sceneTree.process_frame
		status = _client.get_status()
	
	print("Received response...")
	assert(status == HTTPClient.STATUS_BODY or status == HTTPClient.STATUS_CONNECTED)
	
	if not _client.has_response():
		_client.close()
		return ERR_CANT_OPEN
		
	headers = _client.get_response_headers_as_dictionary()
	print(JSON.stringify(headers,"\t"))

	if _client.is_response_chunked():
		_use_http = true
		print("Response chunked, using http methods...")
	elif _client.get_response_body_length() > 0:
		_use_http = true
		print("Response normal, using http methods...")
	
	if !_use_http:
		print("Response is Streamed, using stream methods...")
	
	is_ready = true
	
	print("Returning OK....")
	return OK


func close_stream() -> void:
	_client.close()


func _read_http(size: int) -> bool:
	if _buffer.size() > size:
		return true
	if _client.get_status() == HTTPClient.STATUS_DISCONNECTED:
		return false
	var res: Error = _client.poll()
	if res != OK:
		return true
	var chunk: PackedByteArray = _client.read_response_body_chunk()
	_buffer.append_array(chunk)
	return true


func _read_stream(size: int) -> bool:
	if _buffer.size() > size:
		return true
	if _client.get_status() == HTTPClient.STATUS_DISCONNECTED:
		return false
	var res: Error = _client.poll()
	if res != OK:
		return true
	
	var avail_bytes: int = _client.connection.get_available_bytes()
	if avail_bytes > 0:
		var data: Array = _client.connection.get_data(avail_bytes)
		if data[0] == OK:
			var chunk: PackedByteArray = data[1]
			_buffer.append_array(chunk)
	return true


func _read_data(size: int) -> PackedByteArray:
	while _buffer.size() < size:
		var status = _client.get_status()

		if status in [HTTPClient.STATUS_DISCONNECTED, HTTPClient.STATUS_CONNECTION_ERROR]:
			break
		elif _client.poll() != OK:
			break
		elif _use_http:
			var chunk: PackedByteArray = _client.read_response_body_chunk()

			if chunk.size() > 0:
				_buffer.append_array(chunk)
		else:
			var available_byte_size: int = _client.connection.get_available_bytes()

			if available_byte_size > 0:
				var data_arr = _client.connection.get_data(available_byte_size)

				if data_arr[0] == OK:
					_buffer.append_array(data_arr[1])
		
		OS.delay_msec(1) 
	
	print("Size: ", size)
	size = mini(size, _buffer.size())
	print("Min Size: ", size)

	var data = _buffer.slice(0, size)

	_buffer = _buffer.slice(size)
	print("Returning %d bytes, with a left over buffer size of %d" % [data.size(), _buffer.size()])
	
	return data
