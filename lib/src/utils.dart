import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'interop/js.dart';

/// Returns Dart representation from JS Object.
dynamic dartify(JSAny? jsObject) {
  if (jsObject == null) {
    return null;
  }
  if (jsObject.isA<JSNumber>()) {
    return (jsObject as JSNumber).toDartDouble;
  }
  if (jsObject.isA<JSBoolean>()) {
    return (jsObject as JSBoolean).toDart;
  }
  if (jsObject.isA<JSString>()) {
    return (jsObject as JSString).toDart;
  }
  if (jsObject.isA<JSArray>()) {
    return (jsObject as JSArray)
        .toDart
        .map((e) => dartify(e))
        .toList();
  }
  // Assume a map then...
  return dartifyMap(jsObject as JSObject);
}

Map<String, dynamic> dartifyMap(JSObject? jsObject) {
  if (jsObject == null) {
    return <String, dynamic>{};
  }
  var keys = objectKeys(jsObject);
  var map = <String, dynamic>{};
  for (var key in keys) {
    map[key] = dartify(jsObject[key]);
  }
  return map;
}

/// Converts a Dart Map to a JS Object
JSObject jsifyMap(Map<String, dynamic> map) {
  final jsObject = JSObject();
  for (final entry in map.entries) {
    jsObject[entry.key] = _jsifyValue(entry.value);
  }
  return jsObject;
}

JSAny? _jsifyValue(dynamic value) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    return value.toJS;
  }
  if (value is num) {
    return value.toJS;
  }
  if (value is bool) {
    return value.toJS;
  }
  if (value is List) {
    return value.map((e) => _jsifyValue(e)).toList().toJS;
  }
  if (value is Map<String, dynamic>) {
    return jsifyMap(value);
  }
  // Pass-through for values that are already JS interop types.
  final Object? obj = value;
  final JSAny? js = obj.jsify();
  return js;
}

/// Alias for jsifyMap for backward compatibility
JSObject jsify(dynamic value) {
  if (value is Map<String, dynamic>) {
    return jsifyMap(value);
  }
  if (value is Map) {
    return jsifyMap(Map<String, dynamic>.from(value));
  }
  final Object? obj = value;
  final JSAny? js = obj.jsify();
  if (js.isA<JSObject>()) {
    return js as JSObject;
  }
  throw ArgumentError('Cannot jsify value of type ${value.runtimeType}');
}
