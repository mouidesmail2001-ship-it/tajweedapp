import 'package:flutter/material.dart';

Widget buildYouTubeEmbed(String id) {
  return SelectableText('Video: https://www.youtube.com/watch?v=$id');
}

Widget buildDirectVideoEmbed(String url) {
  return SelectableText(url);
}
