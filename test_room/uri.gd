extends Object
class_name URI

static var _re: RegEx = RegEx.new()

static func _static_init() -> void:
	_re.compile("^(?<proto>.+?)://(?<host>[^:/]+)(?::(?<port>\\d+))?(?<path>/\\S*)?$")

static func parse_url(url: String) -> Dictionary:
	var re: RegEx = _re
	var rematch: RegExMatch = _re.search(url)
	if rematch:
		return {
			"proto": rematch.get_string("proto"),
			"host": rematch.get_string("host"),
			"port": int(rematch.get_string("port")),
			"path": rematch.get_string("path")
		}
	else:
		push_warning("Malformed URL given, ", url)
		return {}
