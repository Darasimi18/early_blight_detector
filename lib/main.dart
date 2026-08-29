import 'package:flutter/material.dart';
import 'fuzzy_engine.dart';

void main() {
  runApp(const EarlyBlightApp());
}

class EarlyBlightApp extends StatelessWidget {
  const EarlyBlightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tomato Early Blight Detector',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const MainInputScreen(),
    );
  }
}

class MainInputScreen extends StatefulWidget {
  const MainInputScreen({super.key});

  @override
  State<MainInputScreen> createState() => _MainInputScreenState();
}

class _MainInputScreenState extends State<MainInputScreen> {
  int spotColourVal = 1;
  int yellowingVal = 1;
  int ringsVal = 1;
  int positionVal = 1;
  double humidityVal = 50.0;

  double crispScore = 0.0;
  String riskLabel = '';
  String recommendationText = '';
  Color riskColor = Colors.green;
  bool showResult = false;

  void _runDiagnosis() {
    final ruleOutputs = FuzzyEngine.evaluateRules(
      spot: spotColourVal,
      yellow: yellowingVal,
      rings: ringsVal,
      pos: positionVal,
      humidity: humidityVal,
    );

    double score = FuzzyEngine.computeCentroid(ruleOutputs);

    String label;
    String rec;
    Color color;

    if (score < 35.0) {
      label = 'LOW RISK';
      color = Colors.green.shade700;
      rec = 'Routine monitoring advised. Ensure proper ventilation and avoid overhead irrigation.';
    } else if (score < 68.0) {
      label = 'MEDIUM RISK';
      color = Colors.orange.shade800;
      rec = 'Prune infected lower leaves immediately. Consider applying preventative copper-based fungicide and reduce plant moisture.';
    } else {
      label = 'HIGH RISK';
      color = Colors.red.shade700;
      rec = 'High risk of Early Blight outbreak! Apply recommended fungicides (e.g., Mancozeb or Chlorothalonil) promptly and isolate affected field sectors.';
    }

    setState(() {
      showResult = true;
      crispScore = score;
      riskLabel = label;
      riskColor = color;
      recommendationText = rec;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍅 Early Blight Detector'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select Symptom & Environmental Variables',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            _buildDropdown(
              label: 'Leaf Spot Colour',
              value: spotColourVal,
              items: const [
                DropdownMenuItem(value: 1, child: Text('Light Brown')),
                DropdownMenuItem(value: 2, child: Text('Dark Brown')),
                DropdownMenuItem(value: 3, child: Text('Blackish')),
              ],
              onChanged: (val) => setState(() => spotColourVal = val!),
            ),

            _buildDropdown(
              label: 'Leaf Yellowing',
              value: yellowingVal,
              items: const [
                DropdownMenuItem(value: 1, child: Text('Slight')),
                DropdownMenuItem(value: 2, child: Text('Moderate')),
                DropdownMenuItem(value: 3, child: Text('Severe')),
              ],
              onChanged: (val) => setState(() => yellowingVal = val!),
            ),

            _buildDropdown(
              label: 'Concentric Rings',
              value: ringsVal,
              items: const [
                DropdownMenuItem(value: 1, child: Text('Absent')),
                DropdownMenuItem(value: 2, child: Text('Partial')),
                DropdownMenuItem(value: 3, child: Text('Obvious')),
              ],
              onChanged: (val) => setState(() => ringsVal = val!),
            ),

            _buildDropdown(
              label: 'Leaf Position',
              value: positionVal,
              items: const [
                DropdownMenuItem(value: 1, child: Text('Upper Leaves')),
                DropdownMenuItem(value: 2, child: Text('Middle Leaves')),
                DropdownMenuItem(value: 3, child: Text('Lower Leaves')),
              ],
              onChanged: (val) => setState(() => positionVal = val!),
            ),

            const SizedBox(height: 8),

            Text(
              'Humidity: ${humidityVal.round()}%',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            Slider(
              value: humidityVal,
              min: 0,
              max: 100,
              divisions: 100,
              label: '${humidityVal.round()}%',
              activeColor: Colors.green.shade700,
              onChanged: (val) => setState(() => humidityVal = val),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _runDiagnosis,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('DIAGNOSE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),

            const SizedBox(height: 20),

            if (showResult)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Risk Score: ${crispScore.toStringAsFixed(1)} / 100',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: riskColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          riskLabel,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Recommendation:',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recommendationText,
                        style: const TextStyle(fontSize: 14, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required int value,
    required List<DropdownMenuItem<int>> items,
    required ValueChanged<int?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownButtonFormField<int>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}