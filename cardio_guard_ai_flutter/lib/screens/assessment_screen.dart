
import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../client.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/assessment_history_store.dart';

const Color assessmentNavy = Color(0xFF10243A);
const Color assessmentTeal = Color(0xFF13A89E);
const Color assessmentBackground = Color(0xFFF3F6FA);
const Color assessmentMuted = Color(0xFF718096);
const Color assessmentBorder = Color(0xFFE5EBF1);

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final _formKey = GlobalKey<FormState>();

  final ageController = TextEditingController();
  final bpController = TextEditingController();
  final cholesterolController = TextEditingController();
  final heartRateController = TextEditingController();
  final oldpeakController = TextEditingController();
  final caController = TextEditingController();

  String? sex;
  String? chestPain;
  String? fastingSugar;
  String? exerciseAngina;
  String? restingECG;
  String? stSlope;
  String? thal;

  bool isLoading = false;
  bool consent = false;

  @override
  void dispose() {
    ageController.dispose();
    bpController.dispose();
    cholesterolController.dispose();
    heartRateController.dispose();
    oldpeakController.dispose();
    caController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // FORM COMPONENTS
  // --------------------------------------------------

  Widget _sectionHeader(
    String number,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 16),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: assessmentTeal.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: assessmentTeal,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$number  $title',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: assessmentNavy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: assessmentMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _numberField(
    String label,
    String hint,
    TextEditingController controller,
    String unit, {
    required double min,
    required double max,
    bool decimal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(
          decimal: decimal,
        ),
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: assessmentNavy,
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          suffixText: unit.isEmpty ? null : unit,
          filled: true,
          fillColor: const Color(0xFFFAFBFD),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          labelStyle: const TextStyle(
            color: assessmentMuted,
            fontSize: 13,
          ),
          hintStyle: const TextStyle(
            color: Color(0xFFADB8C4),
            fontSize: 13,
          ),
          suffixStyle: const TextStyle(
            color: assessmentTeal,
            fontWeight: FontWeight.bold,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: assessmentBorder,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: assessmentTeal,
              width: 1.6,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: Colors.redAccent,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: Colors.redAccent,
            ),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }

          final number = double.tryParse(value.trim());

          if (number == null ||
              !number.isFinite ||
              number < min ||
              number > max) {
            return 'Enter a value between $min and $max';
          }

          if (!decimal && number != number.truncateToDouble()) {
            return 'Enter a whole number';
          }

          return null;
        },
      ),
    );
  }

  Widget _dropdownField(
    String label,
    String? value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: assessmentTeal,
        ),
        style: const TextStyle(
          fontSize: 14,
          color: assessmentNavy,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: const Color(0xFFFAFBFD),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
          labelStyle: const TextStyle(
            color: assessmentMuted,
            fontSize: 13,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: assessmentBorder,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(
              color: assessmentTeal,
              width: 1.6,
            ),
          ),
        ),
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(
              option,
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) =>
            value == null ? 'Please select $label' : null,
      ),
    );
  }

  Widget _formCard({
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: assessmentBorder),
        boxShadow: [
          BoxShadow(
            color: assessmentNavy.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  // --------------------------------------------------
  // SUBMIT ASSESSMENT
  // --------------------------------------------------

  Future<void> submitAssessment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!consent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please acknowledge the educational-use notice.',
          ),
        ),
      );
      return;
    }

    final payload = <String, dynamic>{
      'age': int.parse(ageController.text.trim()),
      'sex': sex == 'Male' ? 1 : 0,
      'cp': {
        'Typical angina': 1,
        'Atypical angina': 2,
        'Non-anginal pain': 3,
        'Asymptomatic': 4,
      }[chestPain],
      'trestbps': double.parse(bpController.text.trim()),
      'chol': double.parse(cholesterolController.text.trim()),
      'fbs': fastingSugar == 'Yes' ? 1 : 0,
      'restecg': {
        'Normal': 0,
        'ST-T wave abnormality': 1,
        'Left ventricular hypertrophy': 2,
      }[restingECG],
      'thalach': double.parse(heartRateController.text.trim()),
      'exang': exerciseAngina == 'Yes' ? 1 : 0,
      'oldpeak': double.parse(oldpeakController.text.trim()),
      'slope': {
        'Upsloping': 1,
        'Flat': 2,
        'Downsloping': 3,
      }[stSlope],
      'ca': double.parse(caController.text.trim()),
      'thal': {
        'Normal': 3,
        'Fixed defect': 6,
        'Reversible defect': 7,
      }[thal],
    };

    setState(() {
      isLoading = true;
    });

    try {
      final response = await client.cardioGuard.assess(
        jsonEncode(payload),
      );

      final result = jsonDecode(response) as Map<String, dynamic>;

      if (!mounted) return;

      final prediction = result['prediction_class'];

      if (prediction != 0 && prediction != 1) {
        throw Exception('Unexpected prediction response.');
      }
      final reportValues = <String, String>{
  'sex': sex!,
  'chestPain': chestPain!,
  'fastingSugar': fastingSugar!,
  'exerciseAngina': exerciseAngina!,
  'restingECG': restingECG!,
  'stSlope': stSlope!,
  'thal': thal!,
};

await AssessmentHistoryStore.saveRecord(
  payload: Map<String, dynamic>.from(payload),
  prediction: prediction as int,
  selectedValues: Map<String, dynamic>.from(reportValues),
);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AssessmentReportScreen(
            payload: payload,
            prediction: prediction as int,
            selectedValues: reportValues,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Unable to generate the report. Please try again.',
          ),
          backgroundColor: assessmentNavy,
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: 'OK',
            textColor: assessmentTeal,
            onPressed: () {},
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: assessmentBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Assessment',
          style: TextStyle(
            color: assessmentNavy,
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        iconTheme: const IconThemeData(
          color: assessmentNavy,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: assessmentBorder,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 35),
                children: [
                  // HERO CARD

                  Container(
                    padding: const EdgeInsets.all(23),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF10243A),
                          Color(0xFF1A4055),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(23),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 45,
                              width: 45,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(
                                  alpha: 0.10,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: assessmentTeal,
                                size: 25,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: assessmentTeal.withValues(
                                  alpha: 0.16,
                                ),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: const Text(
                                'ML POWERED',
                                style: TextStyle(
                                  color: Color(0xFF70DED0),
                                  fontSize: 10,
                                  letterSpacing: 1.1,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 23),
                        const Text(
                          'CardioGuard AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Explore how machine learning processes '
                          'cardiovascular dataset features.',
                          style: TextStyle(
                            color: Colors.white70,
                            height: 1.6,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: Color(0xFF70DED0),
                                size: 19,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Use synthetic or public dataset '
                                  'demonstration records only.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 23),

                  // FORM INTRO

                  const Text(
                    'Assessment details',
                    style: TextStyle(
                      color: assessmentNavy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Complete the following sections to generate '
                    'your machine-learning demonstration report.',
                    style: TextStyle(
                      color: assessmentMuted,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),

                  // BASIC INFORMATION

                  _sectionHeader(
                    '01',
                    'Basic information',
                    'Demographic dataset features',
                    Icons.person_outline_rounded,
                  ),

                  _formCard(
                    child: Column(
                      children: [
                        _numberField(
                          'Age',
                          'Enter age',
                          ageController,
                          'years',
                          min: 18,
                          max: 120,
                        ),
                        _dropdownField(
                          'Sex category used by dataset',
                          sex,
                          ['Female', 'Male'],
                          (value) => setState(() => sex = value),
                        ),
                      ],
                    ),
                  ),

                  // MEASUREMENTS

                  _sectionHeader(
                    '02',
                    'Clinical measurements',
                    'Demonstration measurement inputs',
                    Icons.monitor_heart_outlined,
                  ),

                  _formCard(
                    child: Column(
                      children: [
                        _numberField(
                          'Resting blood pressure',
                          'Enter value',
                          bpController,
                          'mmHg',
                          min: 1,
                          max: 300,
                        ),
                        _numberField(
                          'Serum cholesterol',
                          'Enter value',
                          cholesterolController,
                          'mg/dL',
                          min: 0,
                          max: 700,
                        ),
                        _numberField(
                          'Maximum heart rate',
                          'Enter value',
                          heartRateController,
                          'bpm',
                          min: 1,
                          max: 300,
                        ),
                        _numberField(
                          'ST depression (oldpeak)',
                          'Enter value',
                          oldpeakController,
                          '',
                          min: 0,
                          max: 15,
                          decimal: true,
                        ),
                        _numberField(
                          'Number of major vessels (ca)',
                          'Enter value',
                          caController,
                          '',
                          min: 0,
                          max: 3,
                        ),
                      ],
                    ),
                  ),

                  // HEALTH INDICATORS

                  _sectionHeader(
                    '03',
                    'Health indicators',
                    'Categories mapped to the original dataset',
                    Icons.monitor_heart_outlined,
                  ),

                  _formCard(
                    child: Column(
                      children: [
                        _dropdownField(
                          'Chest pain category',
                          chestPain,
                          [
                            'Typical angina',
                            'Atypical angina',
                            'Non-anginal pain',
                            'Asymptomatic',
                          ],
                          (value) => setState(() => chestPain = value),
                        ),
                        _dropdownField(
                          'Fasting blood sugar above 120 mg/dL?',
                          fastingSugar,
                          ['Yes', 'No'],
                          (value) =>
                              setState(() => fastingSugar = value),
                        ),
                        _dropdownField(
                          'Exercise-induced angina',
                          exerciseAngina,
                          ['Yes', 'No'],
                          (value) =>
                              setState(() => exerciseAngina = value),
                        ),
                        _dropdownField(
                          'Resting ECG category',
                          restingECG,
                          [
                            'Normal',
                            'ST-T wave abnormality',
                            'Left ventricular hypertrophy',
                          ],
                          (value) => setState(() => restingECG = value),
                        ),
                        _dropdownField(
                          'ST segment slope',
                          stSlope,
                          [
                            'Upsloping',
                            'Flat',
                            'Downsloping',
                          ],
                          (value) => setState(() => stSlope = value),
                        ),
                        _dropdownField(
                          'Thalassemia category (thal)',
                          thal,
                          [
                            'Normal',
                            'Fixed defect',
                            'Reversible defect',
                          ],
                          (value) => setState(() => thal = value),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // CONSENT

                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: assessmentBorder,
                      ),
                    ),
                    child: CheckboxListTile(
                      value: consent,
                      activeColor: assessmentTeal,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'I understand that this is an educational '
                        'machine-learning prototype, not a medical '
                        'diagnosis.',
                        style: TextStyle(
                          color: assessmentNavy,
                          fontSize: 12,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          consent = value ?? false;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // SUBMIT BUTTON

                  SizedBox(
                    height: 57,
                    child: FilledButton(
                      onPressed: isLoading ? null : submitAssessment,
                      style: FilledButton.styleFrom(
                        backgroundColor: assessmentTeal,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: assessmentTeal.withValues(
                          alpha: 0.6,
                        ),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: isLoading
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Generating report...',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.analytics_outlined),
                                SizedBox(width: 10),
                                Text(
                                  'Generate Assessment Report',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 7),
                                Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 19,
                                ),
                              ],
                            ),
                    ),
                  ),

                  const SizedBox(height: 19),

                  const Text(
                    'EDUCATIONAL PROTOTYPE • NOT CLINICALLY VALIDATED',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: assessmentMuted,
                      fontSize: 10,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// FULL SCREEN REPORT
// ==================================================

class AssessmentReportScreen extends StatelessWidget {
  final Map<String, dynamic> payload;
  final int prediction;
  final Map<String, String> selectedValues;

  const AssessmentReportScreen({
    super.key,
    required this.payload,
    required this.prediction,
    required this.selectedValues,
  });

  Widget _heading(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 25, bottom: 14),
      child: Row(
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: assessmentTeal.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: assessmentTeal,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: assessmentNavy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _notice(String title, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: assessmentBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: assessmentNavy,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            style: const TextStyle(
              color: assessmentMuted,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _parameterCard(
    String title,
    String value,
    String description,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: assessmentBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: assessmentBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              size: 19,
              color: assessmentTeal,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: assessmentMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: assessmentNavy,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  description,
                  style: const TextStyle(
                    color: assessmentMuted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _modelMetric(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: assessmentBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: assessmentMuted,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: assessmentNavy,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _modelDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: assessmentMuted,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: assessmentNavy,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final positivePattern = prediction == 1;

    final observations = <Map<String, dynamic>>[
      {
        'name': 'Age',
        'value': '${payload['age']} years',
        'description': 'Demographic feature used by the model.',
        'icon': Icons.person_outline,
      },
      {
        'name': 'Sex category',
        'value': selectedValues['sex']!,
        'description': 'Category encoded according to the dataset.',
        'icon': Icons.people_outline,
      },
      {
        'name': 'Chest pain category',
        'value': selectedValues['chestPain']!,
        'description': 'Recorded chest pain dataset category.',
        'icon': Icons.monitor_heart_outlined,
      },
      {
        'name': 'Resting blood pressure',
        'value': '${payload['trestbps']} mmHg',
        'description': 'Recorded resting blood pressure measurement.',
        'icon': Icons.speed_outlined,
      },
      {
        'name': 'Serum cholesterol',
        'value': '${payload['chol']} mg/dL',
        'description': 'Recorded serum cholesterol measurement.',
        'icon': Icons.science_outlined,
      },
      {
        'name': 'Fasting blood sugar',
        'value': selectedValues['fastingSugar']!,
        'description': 'Dataset threshold category.',
        'icon': Icons.water_drop_outlined,
      },
      {
        'name': 'Resting ECG',
        'value': selectedValues['restingECG']!,
        'description': 'Selected electrocardiogram dataset category.',
        'icon': Icons.monitor_heart_outlined,
      },
      {
        'name': 'Maximum heart rate',
        'value': '${payload['thalach']} bpm',
        'description': 'Recorded maximum heart rate value.',
        'icon': Icons.favorite_border,
      },
      {
        'name': 'Exercise-induced angina',
        'value': selectedValues['exerciseAngina']!,
        'description': 'Selected exercise-related dataset category.',
        'icon': Icons.directions_run_outlined,
      },
      {
        'name': 'ST depression (oldpeak)',
        'value': '${payload['oldpeak']}',
        'description': 'ST depression feature supplied to the model.',
        'icon': Icons.show_chart,
      },
      {
        'name': 'ST segment slope',
        'value': selectedValues['stSlope']!,
        'description': 'Selected ST segment slope category.',
        'icon': Icons.trending_up,
      },
      {
        'name': 'Major vessels (ca)',
        'value': '${payload['ca']}',
        'description': 'Major vessel feature in the dataset.',
        'icon': Icons.account_tree_outlined,
      },
      {
        'name': 'Thalassemia category',
        'value': selectedValues['thal']!,
        'description': 'Selected thalassemia-related dataset category.',
        'icon': Icons.category_outlined,
      },
    ];

    return Scaffold(
      backgroundColor: assessmentBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Assessment Report',
          style: TextStyle(
            color: assessmentNavy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: const IconThemeData(
          color: assessmentNavy,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: assessmentBorder,
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 35),
            children: [
              // REPORT HERO

              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      assessmentNavy,
                      Color(0xFF1B4357),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          color: assessmentTeal,
                          size: 27,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'CARDIOGUARD AI',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 23),
                    const Text(
                      'Assessment complete',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your machine-learning demonstration report '
                      'has been generated.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.09),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'MODEL OBSERVATION',
                            style: TextStyle(
                              color: Color(0xFF70DED0),
                              fontSize: 10,
                              letterSpacing: 1.2,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            positivePattern
                                ? 'Pattern associated with the '
                                    'disease-labelled dataset group'
                                : 'Pattern associated with the '
                                    'non-disease-labelled dataset group',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            positivePattern
                                ? 'The model assigned this record to the '
                                    'group labelled with heart disease in '
                                    'the training dataset.'
                                : 'The model assigned this record to the '
                                    'group labelled without heart disease '
                                    'in the training dataset.',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              _notice(
                'Important interpretation',
                'This is a statistical classification based on patterns '
                    'learned from a limited dataset. It cannot confirm or '
                    'exclude cardiovascular disease in an individual.',
              ),

              // PARAMETERS

              _heading(
                'Submitted parameters',
                Icons.monitor_heart_outlined,
              ),

              const Text(
                'The following values were supplied to the machine-learning '
                'model during this demonstration.',
                style: TextStyle(
                  color: assessmentMuted,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 14),

              ...observations.map(
                (item) => _parameterCard(
                  item['name'] as String,
                  item['value'] as String,
                  item['description'] as String,
                  item['icon'] as IconData,
                ),
              ),

              // MODEL PERFORMANCE

              _heading(
                'Model performance',
                Icons.analytics_outlined,
              ),

              const Text(
                'Evaluation metrics from the model test split.',
                style: TextStyle(
                  color: assessmentMuted,
                  fontSize: 12,
                ),
              ),

              const SizedBox(height: 14),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.8,
                children: [
                  _modelMetric('Accuracy', '88.5%'),
                  _modelMetric('Precision', '81.8%'),
                  _modelMetric('Recall', '96.4%'),
                  _modelMetric('F1 score', '88.5%'),
                ],
              ),

              const SizedBox(height: 17),

              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: assessmentBorder),
                ),
                child: Column(
                  children: [
                    _modelDetail(
                      'Algorithm',
                      'Random Forest Classifier',
                    ),
                    const Divider(color: assessmentBorder),
                    _modelDetail(
                      'Dataset',
                      'UCI Cleveland Heart Disease',
                    ),
                    const Divider(color: assessmentBorder),
                    _modelDetail(
                      'Input features',
                      '13',
                    ),
                    const Divider(color: assessmentBorder),
                    _modelDetail(
                      'Test split accuracy',
                      '88.5%',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'These metrics describe model performance on its test '
                'split. They are not an individual probability of disease.',
                style: TextStyle(
                  color: assessmentMuted,
                  fontSize: 11,
                  height: 1.6,
                ),
              ),

              // DISCLAIMER

              _heading(
                'Important information',
                Icons.shield_outlined,
              ),

              _notice(
                'About this report',
                'The report reproduces values entered into the form. '
                    'It does not independently verify measurements or '
                    'determine whether they are medically normal or abnormal.',
              ),

              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E8),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: const Color(0xFFF5D9C1),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.health_and_safety_outlined,
                          color: Color(0xFFB66B2D),
                          size: 20,
                        ),
                        SizedBox(width: 9),
                        Text(
                          'Medical disclaimer',
                          style: TextStyle(
                            color: assessmentNavy,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    Text(
                      'CardioGuard AI is an educational machine-learning '
                      'prototype and has not been clinically validated. '
                      'It is not a medical device, cannot provide a '
                      'diagnosis, and cannot establish or rule out '
                      'individual cardiovascular risk. Do not use this '
                      'report to make medical decisions.',
                      style: TextStyle(
                        color: assessmentNavy,
                        fontSize: 11,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: assessmentNavy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text(
                    'Back to Assessment',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 19),

              const Text(
                'CARDIOGUARD AI • EDUCATIONAL PROTOTYPE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: assessmentMuted,
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
