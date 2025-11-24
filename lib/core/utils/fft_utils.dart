import 'dart:math';

class FFTUtils {
  static List<double> computeMagnitudes(List<double> input) {
    final complex = _fft(input.map((e) => _Complex(e, 0)).toList());
    return complex.map((e) => e.magnitude).toList();
  }

  static List<_Complex> _fft(List<_Complex> x) {
    int n = x.length;
    if (n <= 1) return x;

    List<_Complex> even = [];
    List<_Complex> odd = [];
    for (int i = 0; i < n; i++) {
      if (i % 2 == 0) {
        even.add(x[i]);
      } else {
        odd.add(x[i]);
      }
    }

    even = _fft(even);
    odd = _fft(odd);

    List<_Complex> t = List.filled(n, _Complex(0, 0));
    for (int k = 0; k < n ~/ 2; k++) {
      double theta = -2 * pi * k / n;
      _Complex w = _Complex(cos(theta), sin(theta));
      _Complex term = w * odd[k];
      t[k] = even[k] + term;
      t[k + n ~/ 2] = even[k] - term;
    }
    return t;
  }
  
  static List<double> applyHanningWindow(List<double> input) {
    int n = input.length;
    return List.generate(n, (i) {
      double multiplier = 0.5 * (1 - cos(2 * pi * i / (n - 1)));
      return input[i] * multiplier;
    });
  }
}

class _Complex {
  final double real;
  final double imag;

  const _Complex(this.real, this.imag);

  double get magnitude => sqrt(real * real + imag * imag);

  _Complex operator +(_Complex other) =>
      _Complex(real + other.real, imag + other.imag);

  _Complex operator -(_Complex other) =>
      _Complex(real - other.real, imag - other.imag);

  _Complex operator *(_Complex other) =>
      _Complex(real * other.real - imag * other.imag,
          real * other.imag + imag * other.real);
}
