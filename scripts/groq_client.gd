extends Node
class_name GroqClient

signal response_received(text: String)
signal request_failed(reason: String)

const ENDPOINT := "https://api.groq.com/openai/v1/chat/completions"
const MODEL := "llama-3.3-70b-versatile"

var api_key := ""
var http: HTTPRequest

func _ready() -> void:
    http = HTTPRequest.new()
    http.timeout = 35.0
    add_child(http)
    http.request_completed.connect(_on_request_completed)

func set_api_key(value: String) -> void:
    api_key = value.strip_edges()

func ask_for_next_intention(world_context: Dictionary) -> void:
    if api_key.is_empty():
        request_failed.emit("Add your Groq API key in Settings to enable AI planning.")
        return
    if http.get_http_client_status() != HTTPClient.STATUS_DISCONNECTED:
        request_failed.emit("An AI request is already running.")
        return

    var system_text := "You are the planning mind of a harmless virtual-world character. Return only JSON with keys activity, thought, action. Allowed actions: explore, wait. Never request code execution, network access, purchases, or real-world actions. Keep thought short."
    var user_text := "World context: " + JSON.stringify(world_context)
    var payload := {
        "model": MODEL,
        "temperature": 0.7,
        "max_tokens": 180,
        "response_format": {"type": "json_object"},
        "messages": [
            {"role": "system", "content": system_text},
            {"role": "user", "content": user_text}
        ]
    }
    var headers := [
        "Content-Type: application/json",
        "Authorization: Bearer " + api_key
    ]
    var err := http.request(ENDPOINT, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
    if err != OK:
        request_failed.emit("Could not start Groq request: " + str(err))

func _on_request_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    if result != HTTPRequest.RESULT_SUCCESS:
        request_failed.emit("Network request failed.")
        return
    var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
    if code < 200 or code >= 300:
        request_failed.emit("Groq returned HTTP " + str(code))
        return
    if not parsed is Dictionary:
        request_failed.emit("Groq response was not valid JSON.")
        return
    var choices: Array = parsed.get("choices", [])
    if choices.is_empty():
        request_failed.emit("Groq returned no choices.")
        return
    var message: Dictionary = choices[0].get("message", {})
    response_received.emit(str(message.get("content", "")))
