import 'package:flutter/widgets.dart';
import 'dart:html' as html;

Widget buildYouTubeEmbed(String id) {
  final url = 'https://www.youtube.com/watch?v=$id';
  return SizedBox(
    height: 44,
    child: GestureDetector(
      onTap: () => html.window.open(url, '_blank'),
      child: const Text('Open Video'),
    ),
  );
}
Widget buildDirectVideoEmbed(String url) {
  return SizedBox(
    height: 44,
    child: GestureDetector(
      onTap: () => html.window.open(url, '_blank'),
      child: const Text('Open Video'),
    ),
  );


}
