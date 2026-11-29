import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_editor/image_editor.dart';

void main() {
  test('EditorText serializes the background color', () {
    final text = EditorText(
      text: 'HELLO',
      transform: Matrix4.identity(),
      backgroundColor: const Color(0xFF000000),
    );
    expect(text.toJson()['background'], 0xFF000000);
  });
}
