import 'dart:math';

/// Core Fuzzy Engine reproducing the MATLAB EarlyBlightFis logic.
class FuzzyEngine {
  /// Evaluates a Triangular Membership Function (trimf)
  static double trimf(double x, double a, double b, double c) {
    if (x <= a || x >= c) {
      return 0.0;
    } else if (a < x && x <= b) {
      return (x - a) / (b - a);
    } else if (b < x && x < c) {
      return (c - x) / (c - b);
    }
    return 0.0;
  }

  /// Calculates membership degrees for a categorical input (range 1-3)
  static List<double> fuzzifyCategorical(double value) {
    return [
      trimf(value, 0.1667, 1.0, 1.8333),
      trimf(value, 1.1667, 2.0, 2.8333),
      trimf(value, 2.1667, 3.0, 3.8333),
    ];
  }

  /// Calculates membership degrees for Humidity (0-100 range)
  static List<double> fuzzifyHumidity(double value) {
    return [
      trimf(value, -41.6667, 0.0, 41.6667),
      trimf(value, 8.3333, 50.0, 91.6667),
      trimf(value, 58.3333, 100.0, 141.6667),
    ];
  }

  /// Evaluates Mamdani MIN-MAX inference across all 243 rules
  static Map<String, double> evaluateRules({
    required int spot,
    required int yellow,
    required int rings,
    required int pos,
    required double humidity,
  }) {
    List<double> uSpot = fuzzifyCategorical(spot.toDouble());
    List<double> uYellow = fuzzifyCategorical(yellow.toDouble());
    List<double> uRings = fuzzifyCategorical(rings.toDouble());
    List<double> uPos = fuzzifyCategorical(pos.toDouble());
    List<double> uHum = fuzzifyHumidity(humidity);

    double maxLowFiring = 0.0;
    double maxMedFiring = 0.0;
    double maxHighFiring = 0.0;

    for (var rule in ruleBase) {
      int i1 = rule[0] - 1;
      int i2 = rule[1] - 1;
      int i3 = rule[2] - 1;
      int i4 = rule[3] - 1;
      int i5 = rule[4] - 1;
      int outCat = rule[5];

      double firingStrength = [
        uSpot[i1],
        uYellow[i2],
        uRings[i3],
        uPos[i4],
        uHum[i5],
      ].reduce(min);

      if (outCat == 1) {
        maxLowFiring = max(maxLowFiring, firingStrength);
      } else if (outCat == 2) {
        maxMedFiring = max(maxMedFiring, firingStrength);
      } else if (outCat == 3) {
        maxHighFiring = max(maxHighFiring, firingStrength);
      }
    }

    return {
      'Low': maxLowFiring,
      'Medium': maxMedFiring,
      'High': maxHighFiring,
    };
  }

  /// Centroid Defuzzification: calculates discrete center of gravity over [0, 100]
  static double computeCentroid(Map<String, double> firingStrengths) {
    double lowAlpha = firingStrengths['Low']!;
    double medAlpha = firingStrengths['Medium']!;
    double highAlpha = firingStrengths['High']!;

    double numerator = 0.0;
    double denominator = 0.0;

    // Discretize range 0 to 100 into 1000 step points
    int stepCount = 1000;
    double start = 0.0;
    double end = 100.0;
    double stepSize = (end - start) / stepCount;

    for (int i = 0; i <= stepCount; i++) {
      double z = start + (i * stepSize);

      // Output membership values
      double uLow = min(lowAlpha, trimf(z, -41.6667, 0.0, 41.6667));
      double uMed = min(medAlpha, trimf(z, 8.3333, 50.0, 91.6667));
      double uHigh = min(highAlpha, trimf(z, 58.3333, 100.0, 141.6667));

      // Aggregated fuzzy output curve value at point z
      double uAggregated = max(uLow, max(uMed, uHigh));

      numerator += z * uAggregated;
      denominator += uAggregated;
    }

    if (denominator == 0.0) return 50.0; // Default fallback center
    return numerator / denominator;
  }

  /// Rule Base Definition
  static final List<List<int>> ruleBase = _generate243Rules();

  static List<List<int>> _generate243Rules() {
    List<List<int>> rules = [];
    for (int i1 = 1; i1 <= 3; i1++) {
      for (int i2 = 1; i2 <= 3; i2++) {
        for (int i3 = 1; i3 <= 3; i3++) {
          for (int i4 = 1; i4 <= 3; i4++) {
            for (int i5 = 1; i5 <= 3; i5++) {
              int scoreSum = i1 + i2 + i3 + i4 + i5;
              int outCat = 2;
              if (scoreSum <= 7) {
                outCat = 1;
              } else if (scoreSum >= 13) {
                outCat = 3;
              }
              rules.add([i1, i2, i3, i4, i5, outCat]);
            }
          }
        }
      }
    }
    return rules;
  }
}