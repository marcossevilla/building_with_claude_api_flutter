enum DemoImage {
  prop1('assets/images/prop1.png', 'What do you see in this image?'),

  prop2(
    'assets/images/prop2.png',
    'Describe the main subjects and colors in this image.',
  ),

  prop3(
    'assets/images/prop3.png',
    'What style or aesthetic does this image have?',
  ),

  prop4(
    'assets/images/prop4.png',
    'What story could this image be telling?',
  ),

  prop5(
    'assets/images/prop5.png',
    'What mood or atmosphere does this image convey?',
  ),

  prop6(
    'assets/images/prop6.png',
    'Describe all the details you notice in this image.',
  ),

  prop7(
    'assets/images/prop7.png',
    'How would you use this image in a design project?',
  )
  ;

  const DemoImage(this.assetPath, this.suggestedPrompt);

  final String assetPath;
  final String suggestedPrompt;
}
