// An NDJSON line crosses fhir_bulk as JSON text, so a decimal keeps its
// exact text. https://hl7.org/fhir/R4B/datatypes.html#decimal (read
// 2026-11-29), verbatim: "Implementations SHALL handle decimal values in
// ways that preserve and respect the precision of the value as represented
// for presentation purposes". End-to-end checks with a real model are in
// the fhir_r4/r5/r6_bulk bindings.
import 'package:fhir_bulk/fhir_bulk.dart';
import 'package:test/test.dart';

import 'support/json_node.dart';

/// Keeps each resource's text: what it was read from is what it writes.
class _TextModel extends TestModel {
  const _TextModel();

  static final Map<JsonNode, String> _texts = Map.identity();

  @override
  JsonNode fromJsonText(String json) {
    final node = super.fromJsonText(json);
    _texts[node] = json;
    return node;
  }

  @override
  String toJsonText(JsonNode resource) => _texts[resource]!;
}

const _lines = [
  '{"resourceType":"Observation","valueQuantity":{"value":1.50}}',
  '{"resourceType":"Observation","valueQuantity":{"value":0.010}}',
];

void main() {
  const model = _TextModel();

  test('fromNdJson and toNdJson keep each line as text', () {
    const bulk = FhirBulk(model);
    expect(
      bulk.toNdJson(bulk.fromNdJson(_lines.join('\n'))),
      _lines.join('\n'),
    );
  });

  test('NdjsonStream reads and writes each line as text', () async {
    const stream = NdjsonStream(model);
    final read = await stream.resources(Stream.fromIterable(_lines)).toList();
    expect(await stream.encode(Stream.fromIterable(read)).toList(), _lines);
  });
}
