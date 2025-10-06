List<double> colorAdjustMatrix({
  double saturation = 1.0,
  double contrast = 1.0,
  double luminance = 0.0, // perceptual brightness, normalized -1 to +1
  double brightness = 0.0, // direct RGB shift, normalized -1 to +1
}) {
  const double r = 0.2126;
  const double g = 0.7152;
  const double b = 0.0722;

  final s = saturation;
  final List<double> saturationMatrix = [
    r * (1 - s) + s,
    g * (1 - s),
    b * (1 - s),
    0,
    0,
    r * (1 - s),
    g * (1 - s) + s,
    b * (1 - s),
    0,
    0,
    r * (1 - s),
    g * (1 - s),
    b * (1 - s) + s,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];

  final c = contrast;
  final t = 0.5 * (1.0 - c) * 255.0;
  final List<double> contrastMatrix = [
    c,
    0,
    0,
    0,
    t,
    0,
    c,
    0,
    0,
    t,
    0,
    0,
    c,
    0,
    t,
    0,
    0,
    0,
    1,
    0,
  ];

  // Combine saturation and contrast
  final matrix = _matrixMultiply(saturationMatrix, contrastMatrix);

  // Convert both brightness and luminance into 0–255 bias
  final lumBias = (luminance * 255).clamp(-255.0, 255.0);
  final brightBias = (brightness * 255).clamp(-255.0, 255.0);

  matrix[4] += lumBias + brightBias; // Red bias
  matrix[9] += lumBias + brightBias; // Green bias
  matrix[14] += lumBias + brightBias; // Blue bias

  return matrix;
}

List<double> _matrixMultiply(List<double> a, List<double> b) {
  final result = List<double>.filled(20, 0);
  for (int row = 0; row < 4; row++) {
    for (int col = 0; col < 5; col++) {
      result[row * 5 + col] =
          a[row * 5 + 0] * b[0 + col] +
          a[row * 5 + 1] * b[5 + col] +
          a[row * 5 + 2] * b[10 + col] +
          a[row * 5 + 3] * b[15 + col];
      if (col == 4) result[row * 5 + col] += a[row * 5 + 4];
    }
  }
  return result;
}
