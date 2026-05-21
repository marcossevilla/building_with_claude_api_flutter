/// {@template demo_image}
/// A fixed set of demo images available for vision interactions.
///
/// Each value carries the Flutter asset path and a suggested prompt
/// that is pre-filled in the text field when the image is selected.
/// {@endtemplate}
enum DemoImage {
  /// First demo image.
  prop1('assets/images/prop1.png', 'What do you see in this image?'),

  /// Second demo image.
  prop2(
    'assets/images/prop2.png',
    'Describe the main subjects and colors in this image.',
  ),

  /// Third demo image.
  prop3(
    'assets/images/prop3.png',
    'What style or aesthetic does this image have?',
  ),

  /// Fourth demo image.
  prop4(
    'assets/images/prop4.png',
    'What story could this image be telling?',
  ),

  /// Fifth demo image.
  prop5(
    'assets/images/prop5.png',
    'What mood or atmosphere does this image convey?',
  ),

  /// Sixth demo image.
  prop6(
    'assets/images/prop6.png',
    'Describe all the details you notice in this image.',
  ),

  /// Seventh demo image.
  prop7(
    'assets/images/prop7.png',
    'How would you use this image in a design project?',
  )
  ;

  /// {@macro demo_image}
  const DemoImage(this.assetPath, this.suggestedPrompt);

  /// The Flutter asset path for this image.
  final String assetPath;

  /// A suggested prompt that is pre-filled when this image is selected.
  final String suggestedPrompt;
}
