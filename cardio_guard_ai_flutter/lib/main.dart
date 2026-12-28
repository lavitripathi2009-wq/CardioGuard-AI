
import 'package:material_ui/material_ui.dart';
import 'screens/assessment_screen.dart';
import 'services/assessment_history_store.dart';
import 'client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(const CardioGuardApp());
}

const Color navy = Color(0xFF10243A);
const Color teal = Color(0xFF13A89E);
const Color background = Color(0xFFF4F7FA);
const Color muted = Color(0xFF647786);

class CardioGuardApp extends StatelessWidget {
  const CardioGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CardioGuard AI',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<String> titles = [
    'Home',
    'Assessment',
    'History',
    'Learn',
    'My Account',
  ];

  final List<IconData> navIcons = [
    Icons.home_outlined,
    Icons.monitor_heart_outlined,
    Icons.history_rounded,
    Icons.menu_book_outlined,
  ];

  void navigateTo(int index) {
    setState(() => selectedIndex = index);
  }

  Widget currentPage() {
    switch (selectedIndex) {
      case 0:
        return DashboardPage(
          onStartAssessment: () => navigateTo(1),
          onOpenHistory: () => navigateTo(2),
          onOpenLearn: () => navigateTo(3),
          onOpenAccount: () => navigateTo(4),
        );
      case 1:
        return const AssessmentScreen();
      case 2:
        return const HistoryPage();
      case 3:
        return const LearnPage();
      case 4:
        return const AccountPage();
      default:
  return DashboardPage(
    onStartAssessment: () => navigateTo(1),
    onOpenHistory: () => navigateTo(2),
    onOpenLearn: () => navigateTo(3),
    onOpenAccount: () => navigateTo(4),
  );
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            if (wide) _buildSidebar(),
            Expanded(
              child: Column(
                children: [
                  _buildTopBar(wide),
                  Expanded(child: currentPage()),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: !wide
          ? NavigationBar(
              selectedIndex: selectedIndex > 3 ? 0 : selectedIndex,
              onDestinationSelected: navigateTo,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.monitor_heart_outlined),
                  label: 'Assess',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_rounded),
                  label: 'History',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  label: 'Learn',
                ),
              ],
            )
          : null,
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 245,
      color: navy,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.favorite_rounded, color: teal, size: 30),
              SizedBox(width: 10),
              Text(
                'CardioGuard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.only(left: 40),
            child: Text(
              'Understand your heart better',
              style: TextStyle(color: Colors.white54, fontSize: 10),
            ),
          ),
          const SizedBox(height: 42),
          ...List.generate(4, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                selected: selectedIndex == index,
                selectedTileColor: Colors.white.withValues(alpha: 0.13),
                leading: Icon(
                  navIcons[index],
                  color: selectedIndex == index ? teal : Colors.white70,
                ),
                title: Text(
                  titles[index],
                  style: TextStyle(
                    color: selectedIndex == index
                        ? Colors.white
                        : Colors.white70,
                    fontWeight: selectedIndex == index
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                onTap: () => navigateTo(index),
              ),
            );
          }),
          const Spacer(),
          const Divider(color: Colors.white24),
          ListTile(
            leading: const Icon(
              Icons.account_circle_outlined,
              color: teal,
            ),
            title: const Text(
              'Create Account / Sign In',
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            onTap: () => navigateTo(4),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Your health matters.\nLearn. Understand. Prepare.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool wide) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE8EDF2)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titles[selectedIndex],
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
          ),
          if (wide)
            TextButton.icon(
              onPressed: () => navigateTo(4),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: const Text('Create Account'),
              style: TextButton.styleFrom(foregroundColor: navy),
            ),
          IconButton(
            tooltip: 'My Account',
            onPressed: () => navigateTo(4),
            icon: const CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFDDF3F0),
              child: Icon(
                Icons.person_outline,
                color: teal,
                size: 21,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// HOME PAGE
// ------------------------------------------------------------

class DashboardPage extends StatelessWidget {
  final VoidCallback onStartAssessment;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenLearn;
  final VoidCallback onOpenAccount;

  const DashboardPage({
    super.key,
    required this.onStartAssessment,
    required this.onOpenHistory,
    required this.onOpenLearn,
    required this.onOpenAccount,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 850;

    return SingleChildScrollView(
      padding: EdgeInsets.all(wide ? 32 : 18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1150),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your heart health,\nunderstood better.',
                style: TextStyle(
                  fontSize: 32,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Understand health information, organise what you know, '
                'and prepare for more informed conversations with '
                'your healthcare professional.',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: muted,
                ),
              ),
              const SizedBox(height: 28),
              _buildHero(context),
              const SizedBox(height: 30),
              const Text(
                'What would you like to do?',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 15),
              Wrap(
                spacing: 15,
                runSpacing: 15,
                children: [
                  ActionCard(
                    icon: Icons.monitor_heart_outlined,
                    title: 'Assessment',
                    subtitle: 'Explore an experimental model output.',
                    onTap: onStartAssessment,
                  ),
                  ActionCard(
                    icon: Icons.history_rounded,
                    title: 'My History',
                    subtitle: 'View your saved reports and records.',
                    onTap: onOpenHistory,
                  ),
                  ActionCard(
                    icon: Icons.menu_book_rounded,
                    title: 'Learn',
                    subtitle: 'Explore cardiovascular health basics.',
                    onTap: onOpenLearn,
                  ),
                  ActionCard(
                    icon: Icons.person_add_alt_1_rounded,
                    title: 'My Account',
                    subtitle: 'Create an account or sign in.',
                    onTap: onOpenAccount,
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _buildInformationCard(),
              const SizedBox(height: 22),
              const Center(
                child: Text(
                  'CardioGuard AI  •  Understand. Monitor. Learn.',
                  style: TextStyle(color: muted, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, Color(0xFF174B60)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Text(
              'YOUR CARDIOVASCULAR HEALTH COMPANION',
              style: TextStyle(
                color: Color(0xFF8DE2D6),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Take a more informed\napproach to your health.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              height: 1.25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Explore health information and prepare useful '
            'questions for your next healthcare consultation.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: onStartAssessment,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Start Assessment'),
            style: FilledButton.styleFrom(
              backgroundColor: teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5F3),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD0EAE6)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: teal, size: 25),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Important health information',
                  style: TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'CardioGuard AI is an educational research prototype, '
                  'not a medical diagnostic tool. Its experimental model '
                  'output cannot establish or exclude disease and must '
                  'not guide medical decisions. Consult a qualified '
                  'healthcare professional for medical concerns.',
                  style: TextStyle(
                    color: Color(0xFF49616C),
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// REUSABLE HOME ACTION CARD
// ------------------------------------------------------------

class ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          borderRadius: BorderRadius.circular(17),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 145),
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFFE5EBEF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: teal, size: 29),
                const SizedBox(height: 13),
                Text(
                  title,
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// HISTORY PAGE
// ------------------------------------------------------------


class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> records = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    final savedRecords = await AssessmentHistoryStore.getRecords();

    if (!mounted) return;

    setState(() {
      records = savedRecords;
      isLoading = false;
    });
  }

  String formatDate(dynamic value) {
    try {
      final date = DateTime.parse(value.toString()).toLocal();
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year;

      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day/$month/$year  $hour:$minute';
    } catch (_) {
      return 'Date unavailable';
    }
  }

  Future<void> openReport(Map<String, dynamic> record) async {
    final payload = Map<String, dynamic>.from(record['payload'] as Map);

    final selectedValues = Map<String, String>.from(
      (record['selectedValues'] as Map).map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      ),
    );

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AssessmentReportScreen(
          payload: payload,
          prediction: record['prediction'] as int,
          selectedValues: selectedValues,
        ),
      ),
    );

    loadHistory();
  }

  Future<void> clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text(
          'This will permanently remove all locally saved demo reports.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AssessmentHistoryStore.clearHistory();
      await loadHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Your saved reports',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Refresh history',
                    onPressed: loadHistory,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  if (records.isNotEmpty)
                    IconButton(
                      tooltip: 'Clear history',
                      onPressed: clearHistory,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.redAccent,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Reopen assessment summaries saved on this device.',
                style: TextStyle(color: muted, height: 1.6),
              ),
              const SizedBox(height: 24),

              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(35),
                    child: CircularProgressIndicator(color: teal),
                  ),
                )
              else if (records.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE5EBEF)),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.folder_open_rounded,
                        color: teal,
                        size: 55,
                      ),
                      SizedBox(height: 18),
                      Text(
                        'No saved records yet',
                        style: TextStyle(
                          color: navy,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 9),
                      Text(
                        'Complete a demonstration assessment and '
                        'its report will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, height: 1.6),
                      ),
                    ],
                  ),
                )
              else
                ...records.asMap().entries.map((entry) {
                  final index = entry.key;
                  final record = entry.value;
                  final prediction = record['prediction'];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: const Color(0xFFE5EBEF)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFFE8F5F3),
                        child: Icon(
                          Icons.description_outlined,
                          color: teal,
                        ),
                      ),
                      title: Text(
                        'Assessment Report ${records.length - index}',
                        style: const TextStyle(
                          color: navy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Text(
                          'Saved: ${formatDate(record['createdAt'])}\n'
                          'Experimental model output: '
                          '${prediction == 1 ? 'Further Review Suggested' : 'No Model Flag Generated'}',
                          style: const TextStyle(
                            color: muted,
                            height: 1.6,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: teal,
                        size: 17,
                      ),
                      onTap: () => openReport(record),
                    ),
                  );
                }),

              const SizedBox(height: 15),
              const Text(
                'Privacy notice',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Records are stored locally on this device/browser. '
                'This prototype is not designed for actual patient '
                'records. Model outputs are experimental and are '
                'not medical diagnoses.',
                style: TextStyle(color: muted, height: 1.6),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



// ------------------------------------------------------------
// LEARN PAGE
// ------------------------------------------------------------


class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  static const List<Map<String, dynamic>> topics = [
    {
      'title': 'Understanding Blood Pressure',
      'subtitle': 'What do systolic and diastolic numbers mean?',
      'icon': Icons.speed_rounded,
      'sections': [
        {
          'heading': 'What is blood pressure?',
          'body': 'Blood pressure describes the force of blood against the walls of your arteries as the heart pumps and relaxes.'
        },
        {
          'heading': 'Systolic pressure',
          'body': 'The first or upper number measures pressure when the heart contracts and pumps blood.'
        },
        {
          'heading': 'Diastolic pressure',
          'body': 'The second or lower number measures pressure when the heart relaxes between beats.'
        },
        {
          'heading': 'What should you know?',
          'body': 'Blood pressure readings can vary. A healthcare professional considers repeated measurements and the overall clinical context.'
        },
      ],
    },
    {
      'title': 'Understanding Cholesterol',
      'subtitle': 'Learn about LDL, HDL and triglycerides.',
      'icon': Icons.science_outlined,
      'sections': [
        {
          'heading': 'What is cholesterol?',
          'body': 'Cholesterol is a waxy substance that the body uses to build cells and produce certain hormones.'
        },
        {
          'heading': 'LDL cholesterol',
          'body': 'Low-density lipoprotein (LDL) carries cholesterol through the bloodstream. Higher LDL levels can contribute to plaque buildup in arteries.'
        },
        {
          'heading': 'HDL cholesterol',
          'body': 'High-density lipoprotein (HDL) helps carry cholesterol back towards the liver.'
        },
        {
          'heading': 'Triglycerides',
          'body': 'Triglycerides are another type of fat found in the blood. They are measured as part of many lipid profiles.'
        },
      ],
    },
    {
      'title': 'Heart Rate Basics',
      'subtitle': 'Understand beats per minute and heart rhythm.',
      'icon': Icons.favorite_outline_rounded,
      'sections': [
        {
          'heading': 'What is heart rate?',
          'body': 'Heart rate is the number of times your heart beats in one minute, commonly expressed as BPM.'
        },
        {
          'heading': 'What can affect it?',
          'body': 'Physical activity, emotions, sleep, illness, medicines and other factors can influence heart rate.'
        },
        {
          'heading': 'Heart rhythm',
          'body': 'Heart rhythm describes the timing and pattern of heartbeats. Heart rate and heart rhythm are related but are not the same thing.'
        },
        {
          'heading': 'Remember',
          'body': 'A single heart-rate reading does not provide a complete picture of cardiovascular health.'
        },
      ],
    },
    {
      'title': 'Preparing for a Doctor Consultation',
      'subtitle': 'Make your next healthcare conversation more organised.',
      'icon': Icons.medical_information_outlined,
      'sections': [
        {
          'heading': 'Organise your information',
          'body': 'Keep relevant medical reports, test results, prescribed medicines and previous measurements available for your appointment.'
        },
        {
          'heading': 'Describe your concerns',
          'body': 'Write down what you have noticed, when it started and any questions you want to discuss.'
        },
        {
          'heading': 'Questions you can ask',
          'body': '• What do my test results mean?\n\n• Are any additional tests needed?\n\n• What should I understand about my measurements?\n\n• When should I arrange a follow-up?'
        },
        {
          'heading': 'After the consultation',
          'body': 'Note the explanations and follow-up instructions provided by your healthcare professional. Ask for clarification if something is unclear.'
        },
      ],
    },
    {
      'title': 'Understanding ECG Reports',
      'subtitle': 'An introduction to electrocardiograms.',
      'icon': Icons.monitor_heart_outlined,
      'sections': [
        {
          'heading': 'What is an ECG?',
          'body': 'An electrocardiogram (ECG or EKG) records the electrical activity of the heart over a period of time.'
        },
        {
          'heading': 'What does it record?',
          'body': 'It records patterns associated with heart rate, rhythm and electrical activity.'
        },
        {
          'heading': 'Can you interpret it yourself?',
          'body': 'ECG interpretation requires clinical training and context. An ECG report should be reviewed by a qualified healthcare professional.'
        },
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Knowledge is your first step.',
                style: TextStyle(
                  color: navy,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Explore simple explanations of cardiovascular '
                'health concepts and learn how to prepare for '
                'healthcare consultations.',
                style: TextStyle(color: muted, height: 1.6),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5F3),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.menu_book_rounded, color: teal, size: 28),
                    SizedBox(width: 13),
                    Expanded(
                      child: Text(
                        'Choose a topic below to explore its '
                        'explanation and important points.',
                        style: TextStyle(
                          color: navy,
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              ...topics.map((topic) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: const Color(0xFFE5EBEF),
                    ),
                  ),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 8,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      18, 0, 18, 18,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE8F5F3),
                      child: Icon(topic['icon'], color: teal),
                    ),
                    title: Text(
                      topic['title'],
                      style: const TextStyle(
                        color: navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        topic['subtitle'],
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    children: [
                      const Divider(color: Color(0xFFE8EDF2)),
                      ...(topic['sections'] as List<Map<String, String>>)
                          .map((section) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                section['heading']!,
                                style: const TextStyle(
                                  color: navy,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                section['body']!,
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 13,
                                  height: 1.7,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 12),
              const Text(
                'Disclaimer: This section provides general educational '
                'information, not personalised medical advice or diagnosis.',
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// ------------------------------------------------------------
// ACCOUNT PAGE
// ------------------------------------------------------------

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool isSignUp = true;
  bool obscurePassword = true;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showBackendNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Account interface is ready. Authentication backend '
          'connection is still required.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5EBEF)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Color(0xFFE8F5F3),
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: teal,
                      size: 34,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Center(
                  child: Text(
                    isSignUp ? 'Create your account' : 'Welcome back',
                    style: const TextStyle(
                      color: navy,
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    isSignUp
                        ? 'Create an account to get started.'
                        : 'Sign in to your CardioGuard account.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: muted),
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(
                      child: _accountTab(
                        'Create Account',
                        isSignUp,
                        () => setState(() => isSignUp = true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _accountTab(
                        'Sign In',
                        !isSignUp,
                        () => setState(() => isSignUp = false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (isSignUp) ...[
                  _fieldLabel('Full name'),
                  TextField(
                    controller: nameController,
                    decoration: _inputDecoration(
                      'Enter your name',
                      Icons.person_outline,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _fieldLabel('Email address'),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration(
                    'Enter your email',
                    Icons.email_outlined,
                  ),
                ),
                const SizedBox(height: 16),
                _fieldLabel('Password'),
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: _inputDecoration(
                    'Enter your password',
                    Icons.lock_outline_rounded,
                  ).copyWith(
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() => obscurePassword = !obscurePassword);
                      },
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 23),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: showBackendNotice,
                    style: FilledButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      isSignUp ? 'Create Account' : 'Sign In',
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Account creation and sign-in are currently interface '
                  'previews. Authentication must be connected before '
                  'these actions can create or access real accounts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _accountTab(String text, bool selected, VoidCallback onTap) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? const Color(0xFFE8F5F3) : Colors.white,
        foregroundColor: selected ? teal : muted,
        side: BorderSide(
          color: selected ? teal : const Color(0xFFE5EBEF),
        ),
        padding: const EdgeInsets.symmetric(vertical: 13),
      ),
      child: Text(text),
    );
  }

  Widget _fieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: navy,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: muted, size: 20),
      filled: true,
      fillColor: const Color(0xFFF8FAFB),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5EBEF)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5EBEF)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: teal, width: 1.5),
      ),
    );
  }
}
