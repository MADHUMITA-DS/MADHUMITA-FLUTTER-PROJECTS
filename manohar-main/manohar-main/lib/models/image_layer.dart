class ImageLayer {
  final String type; // 'filter', 'doodle', 'text'
  final dynamic data;
  bool visible;

  ImageLayer({required this.type, required this.data, this.visible = true});
}
