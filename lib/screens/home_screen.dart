import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/activity.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../providers/activity_provider.dart';
import '../services/local_storage_service.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    return Scaffold(
      appBar: AppBar(
        title:
            Text(userProv.hasUser ? 'Hi, ${userProv.user!.name}' : 'Welcome'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const _SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: userProv.hasUser ? const _Dashboard() : const _ProfileSetup(),
    );
  }
}

class _ProfileSetup extends StatefulWidget {
  const _ProfileSetup({this.initial, this.isEditing = false});

  final User? initial;
  final bool isEditing;

  @override
  State<_ProfileSetup> createState() => _ProfileSetupState();
}

class _ProfileSetupState extends State<_ProfileSetup> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController(text: '30');
  final _weightCtrl = TextEditingController(text: '70');
  final _heightCtrl = TextEditingController(text: '175');
  Gender _gender = Gender.male;
  ActivityLevel _level = ActivityLevel.moderatelyActive;
  Goal _goal = Goal.maintainWeight;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.initial;
    if (u != null) {
      _nameCtrl.text = u.name;
      _ageCtrl.text = u.age.toString();
      _weightCtrl.text = u.weight.toStringAsFixed(u.weight % 1 == 0 ? 0 : 1);
      _heightCtrl.text = u.height.toStringAsFixed(u.height % 1 == 0 ? 0 : 1);
      _gender = u.gender;
      _level = u.activityLevel;
      _goal = u.goal;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, {IconData? icon}) {
    final compactLandscape = MediaQuery.sizeOf(context).height < 520 &&
        MediaQuery.sizeOf(context).width >= 620;
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(
          horizontal: 14, vertical: compactLandscape ? 10 : 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameCtrl,
      textInputAction: TextInputAction.next,
      decoration: _dec('Name', icon: Icons.person_outline),
      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
    );
  }

  Widget _buildAgeGenderRow(bool compactLandscape) {
    return Row(children: [
      Expanded(
        child: TextFormField(
          controller: _ageCtrl,
          decoration: _dec('Age', icon: Icons.cake_outlined),
          textInputAction: TextInputAction.next,
          keyboardType: TextInputType.number,
          validator: (v) => (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Invalid',
        ),
      ),
      SizedBox(width: compactLandscape ? 10 : 16),
      Expanded(
        child: DropdownButtonFormField<Gender>(
          isExpanded: true,
          value: _gender,
          decoration: _dec('Gender', icon: Icons.wc_outlined),
          items: Gender.values
              .map((g) => DropdownMenuItem(
                    value: g,
                    child: Text(g.displayName),
                  ))
              .toList(),
          onChanged: (v) => setState(() => _gender = v ?? _gender),
        ),
      ),
    ]);
  }

  Widget _buildWeightHeightRow(bool compactLandscape) {
    return Row(children: [
      Expanded(
        child: TextFormField(
          controller: _weightCtrl,
          decoration: _dec('Weight (kg)', icon: Icons.monitor_weight_outlined),
          textInputAction: TextInputAction.next,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) =>
              (double.tryParse(v ?? '') ?? 0) > 0 ? null : 'Invalid',
        ),
      ),
      SizedBox(width: compactLandscape ? 10 : 16),
      Expanded(
        child: TextFormField(
          controller: _heightCtrl,
          decoration: _dec('Height (cm)', icon: Icons.height_outlined),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) =>
              (double.tryParse(v ?? '') ?? 0) > 0 ? null : 'Invalid',
        ),
      ),
    ]);
  }

  Widget _buildActivityField() {
    return DropdownButtonFormField<ActivityLevel>(
      isExpanded: true,
      value: _level,
      decoration: _dec('Activity level', icon: Icons.fitness_center_outlined),
      items: ActivityLevel.values
          .map((l) => DropdownMenuItem(
                value: l,
                child: Text(l.displayName),
              ))
          .toList(),
      onChanged: (v) => setState(() => _level = v ?? _level),
    );
  }

  Widget _buildGoalField() {
    return DropdownButtonFormField<Goal>(
      isExpanded: true,
      value: _goal,
      decoration: _dec('Goal', icon: Icons.flag_outlined),
      items: Goal.values
          .map((g) => DropdownMenuItem(
                value: g,
                child: Text(g.displayName),
              ))
          .toList(),
      onChanged: (v) => setState(() => _goal = v ?? _goal),
    );
  }

  Widget _buildSaveButton(bool compactLandscape) {
    return SizedBox(
      height: compactLandscape ? 44 : 52,
      child: FilledButton.icon(
        icon: _saving
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : const Icon(Icons.save_outlined),
        label: Text(_saving ? 'Saving…' : 'Save Profile'),
        onPressed: _saving
            ? null
            : () async {
                if (_formKey.currentState?.validate() != true) return;
                setState(() => _saving = true);
                final user = User.create(
                  name: _nameCtrl.text.trim(),
                  age: int.parse(_ageCtrl.text),
                  gender: _gender,
                  weight: double.parse(_weightCtrl.text),
                  height: double.parse(_heightCtrl.text),
                  activityLevel: _level,
                  goal: _goal,
                );
                await context.read<UserProvider>().setUser(user);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile saved')),
                );
                setState(() => _saving = false);
                if (widget.isEditing) Navigator.of(context).pop();
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEditing ? 'Edit Profile' : 'Create Your Profile';
    final compactLandscape = MediaQuery.sizeOf(context).height < 520 &&
        MediaQuery.sizeOf(context).width >= 620;
    final gap = compactLandscape ? 10.0 : 16.0;
    final nameField = _buildNameField();
    final ageGenderRow = _buildAgeGenderRow(compactLandscape);
    final weightHeightRow = _buildWeightHeightRow(compactLandscape);
    final activityField = _buildActivityField();
    final goalField = _buildGoalField();
    final saveButton = _buildSaveButton(compactLandscape);

    return SingleChildScrollView(
      padding: EdgeInsets.all(compactLandscape ? 8 : 16),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: compactLandscape ? 680 : 620),
          child: Card(
            elevation: 1,
            child: Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: compactLandscape ? 14 : 16,
                  vertical: compactLandscape ? 10 : 20),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                          fontSize: compactLandscape ? 19 : 22,
                          fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: compactLandscape ? 10 : 20),
                    if (compactLandscape)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(children: [
                              nameField,
                              SizedBox(height: gap),
                              ageGenderRow,
                              SizedBox(height: gap),
                              weightHeightRow,
                            ]),
                          ),
                          SizedBox(width: gap + 4),
                          Expanded(
                            child: Column(children: [
                              activityField,
                              SizedBox(height: gap),
                              goalField,
                              SizedBox(height: gap + 2),
                              saveButton,
                            ]),
                          ),
                        ],
                      )
                    else ...[
                      nameField,
                      SizedBox(height: gap),
                      ageGenderRow,
                      SizedBox(height: gap),
                      weightHeightRow,
                      SizedBox(height: gap),
                      activityField,
                      SizedBox(height: gap),
                      goalField,
                      const SizedBox(height: 24),
                      saveButton,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _activityIconFor(Activity activity) {
  switch (activity.name) {
    case 'Walking':
    case 'Tracked walk':
      return Icons.directions_walk_outlined;
    case 'Running':
      return Icons.directions_run_outlined;
    case 'Cycling':
      return Icons.directions_bike_outlined;
    case 'Yoga':
      return Icons.self_improvement_outlined;
    case 'Hiking':
      return Icons.hiking_outlined;
    default:
      return Icons.fitness_center_outlined;
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user!;
    final activityProv = context.watch<ActivityProvider>();
    final activities = activityProv.activities;
    return RefreshIndicator(
      onRefresh: () async {
        await context.read<ActivityProvider>().init();
      },
      child: Stack(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _SummaryCard(user: user),
                  const SizedBox(height: 12),
                  const _WeeklyActivityCard(),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: const _LiveStatsRow(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _TrackingControlButton(),
                  const SizedBox(height: 8),
                  const _LogActivityButton(),
                  const SizedBox(height: 8),
                  const _ElapsedTimerBlock(),
                  const SizedBox(height: 12),
                  const _LiveMapCard(),
                  const SizedBox(height: 16),
                  Text('Activities',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (activities.isEmpty)
                    const Text('No activities yet.')
                  else
                    ...activities.reversed
                        .map((a) => Card(
                              child: ListTile(
                                leading: Icon(
                                  _activityIconFor(a),
                                  color: Theme.of(context).colorScheme.primary,
                                  size: 28,
                                ),
                                title: Text(a.name),
                                subtitle: Text(
                                    '${a.duration} min • MET ${a.metValue}${a.notes == null ? '' : '\n${a.notes}'}'),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                        '${a.caloriesBurnt.toStringAsFixed(0)} cal',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text(
                                        '${a.date.month}/${a.date.day}/${a.date.year}'),
                                  ],
                                ),
                                onLongPress: () => context
                                    .read<ActivityProvider>()
                                    .remove(a.id),
                              ),
                            ))
                        .toList(),
                ],
              ),
            ),
          ),
          const _CountdownOverlay(),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final User user;
  const _SummaryCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final goal = user.calculateDailyCalorieGoal();
    final activityProv = context.watch<ActivityProvider>();
    final today = activityProv.totalCaloriesToday;
    final week = activityProv.totalCaloriesWeek;
    final bmr = user.calculateBMR();
    final tdee = user.calculateTDEE();
    final bmi = user.calculateBMI();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Today overview',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(spacing: 12, runSpacing: 8, children: [
              _chip('Daily goal', '${goal.toStringAsFixed(0)} cal'),
              _chip('Today', '${today.toStringAsFixed(0)} cal'),
              _chip('7 days', '${week.toStringAsFixed(0)} cal'),
              _chip('BMR', bmr.toStringAsFixed(0)),
              _chip('TDEE', tdee.toStringAsFixed(0)),
              _chip('BMI',
                  '${bmi.toStringAsFixed(1)} · ${user.getBMICategory()}'),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Chip(label: Text('$label: $value'));
  }
}

class _WeeklyActivityCard extends StatelessWidget {
  const _WeeklyActivityCard();

  String _weekdayLabel(int weekday) =>
      const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][weekday - 1];

  @override
  Widget build(BuildContext context) {
    final activities = context.watch<ActivityProvider>().activities;
    final today = DateUtils.dateOnly(DateTime.now());
    final days = List.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );
    final totals = days
        .map(
          (day) => activities
              .where(
                (activity) =>
                    activity.date.year == day.year &&
                    activity.date.month == day.month &&
                    activity.date.day == day.day,
              )
              .fold(0.0, (sum, activity) => sum + activity.caloriesBurnt),
        )
        .toList();
    final maxCalories = totals.fold<double>(
      1,
      (maxSoFar, value) => value > maxSoFar ? value : maxSoFar,
    );
    final weekTotal = totals.fold(0.0, (sum, value) => sum + value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '7-day activity trend',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                Text(
                  '${weekTotal.toStringAsFixed(0)} kcal',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 126,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var index = 0; index < days.length; index++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            totals[index] >= 1
                                ? totals[index].toStringAsFixed(0)
                                : '',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            width: 24,
                            height: 8 + (72 * totals[index] / maxCalories),
                            decoration: BoxDecoration(
                              color: totals[index] >= 1
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .surfaceVariant,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _weekdayLabel(days[index].weekday),
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).hintColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Edit Profile'),
            subtitle: Text(userProv.user?.name ?? 'Not set'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => _EditProfileScreen(initial: userProv.user),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('About'),
            subtitle: const Text('Calories Burnt Estimator'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const _AboutScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EditProfileScreen extends StatelessWidget {
  const _EditProfileScreen({required this.initial});
  final User? initial;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        automaticallyImplyLeading: true,
      ),
      body: SafeArea(
        child: _ProfileSetup(initial: initial, isEditing: true),
      ),
    );
  }
}

class _AboutScreen extends StatefulWidget {
  const _AboutScreen();

  @override
  State<_AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<_AboutScreen> {
  Map<String, dynamic>? _stats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stats = await LocalStorageService().getStorageStats();
    if (!mounted) return;
    setState(() {
      _stats = stats;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Calories Burnt Estimator',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text(
                            'A lightweight fitness tracker with live steps, calories, and path tracking.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Storage',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(
                            'Profile saved: ${_stats?['hasUserProfile'] == true ? 'Yes' : 'No'}'),
                        Text('Activities: ${_stats?['activityCount'] ?? 0}'),
                        Text('Total keys: ${_stats?['totalKeys'] ?? 0}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.book_outlined),
                  title: const Text('Open source licenses'),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Calories Burnt Estimator',
                  ),
                ),
              ],
            ),
    );
  }
}

class _LiveStatsRow extends StatelessWidget {
  const _LiveStatsRow();

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ActivityProvider>();
    final goal = p.dailyGoal;
    final steps = p.liveSteps;
    final progress = (goal == 0) ? 0.0 : (steps / goal).clamp(0.0, 1.0);
    final paceMs = p.livePace; // meters/second
    final paceKmh = (paceMs * 3.6);
    return Row(
      children: [
        SizedBox(
          width: 88,
          height: 88,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 10,
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${(progress * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const Text('of goal'),
                ],
              )
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Steps: $steps',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            Text('Calories: ${p.liveCalories.toStringAsFixed(1)} kcal'),
            Text('Pace: ${paceKmh.toStringAsFixed(1)} km/h'),
          ]),
        ),
        IconButton(
          tooltip: 'Set daily steps goal',
          onPressed: () async {
            final controller = TextEditingController(text: '${p.dailyGoal}');
            final v = await showDialog<int>(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Daily steps goal'),
                content: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Steps'),
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel')),
                  FilledButton(
                      onPressed: () {
                        Navigator.pop(context, int.tryParse(controller.text));
                      },
                      child: const Text('Save')),
                ],
              ),
            );
            if (v != null && v > 0) {
              if (!context.mounted) return;
              await context.read<ActivityProvider>().setDailyGoal(v);
            }
          },
          icon: const Icon(Icons.flag_circle_outlined),
        )
      ],
    );
  }
}

class _TrackingControlButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final p = context.watch<ActivityProvider>();
    final isOn = p.isTracking;
    final isCounting = p.isCountingDown;
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor:
              isOn ? Colors.redAccent : Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
        ),
        icon: Icon(isOn
            ? Icons.stop_circle_outlined
            : (isCounting
                ? Icons.hourglass_bottom
                : Icons.play_circle_outline)),
        label: Text(
            isOn
                ? 'Stop tracking'
                : (isCounting ? 'Starting…' : 'Start tracking'),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        onPressed: () async {
          if (!isOn) {
            if (!isCounting) {
              await context
                  .read<ActivityProvider>()
                  .beginStartCountdown(userProv, seconds: 5);
            }
          } else {
            final saved = await context
                .read<ActivityProvider>()
                .stopAutoTracking(user: userProv.user);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(saved == null
                    ? 'Tracking stopped'
                    : 'Tracked walk saved to activity history'),
              ),
            );
          }
        },
      ),
    );
  }
}

class _LogActivityButton extends StatelessWidget {
  const _LogActivityButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.add_task_outlined),
        label: const Text(
          'Log manual activity',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        onPressed: () async {
          final activity = await showModalBottomSheet<Activity>(
            context: context,
            isScrollControlled: true,
            builder: (sheetContext) => Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: const _ActivityLogSheet(),
            ),
          );
          if (activity == null) return;
          if (!context.mounted) return;
          await context.read<ActivityProvider>().add(activity);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('${activity.name} saved to activity history')),
          );
        },
      ),
    );
  }
}

class _ActivityLogSheet extends StatefulWidget {
  const _ActivityLogSheet();

  @override
  State<_ActivityLogSheet> createState() => _ActivityLogSheetState();
}

class _ActivityLogSheetState extends State<_ActivityLogSheet> {
  final _activities = PredefinedActivities.getAllActivities();
  final _durationCtrl = TextEditingController(text: '30');
  late Activity _selected;

  @override
  void initState() {
    super.initState();
    _selected = _activities.firstWhere((a) => a.name == 'Cycling');
  }

  @override
  void dispose() {
    _durationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user!;
    final minutes = int.tryParse(_durationCtrl.text) ?? 0;
    final estimate = minutes <= 0
        ? 0.0
        : Activity.calculateCaloriesBurned(
            _selected.metValue,
            user.weight,
            minutes,
          );

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal = constraints.maxWidth > 560
              ? (constraints.maxWidth - 520) / 2
              : 20.0;
          return Padding(
            padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Log manual activity',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'MET estimate uses your saved ${user.weight.toStringAsFixed(0)} kg profile weight.',
                  style: TextStyle(color: Theme.of(context).hintColor),
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<Activity>(
                  value: _selected,
                  decoration: const InputDecoration(
                    labelText: 'Activity',
                    border: OutlineInputBorder(),
                  ),
                  items: _activities
                      .map(
                        (activity) => DropdownMenuItem(
                          value: activity,
                          child: Row(
                            children: [
                              Icon(_activityIconFor(activity), size: 20),
                              const SizedBox(width: 8),
                              Text(activity.name),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _selected = value);
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _durationCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Duration (minutes)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    minutes <= 0
                        ? 'Enter a duration to preview the estimate'
                        : 'Estimated burn: ${estimate.toStringAsFixed(0)} kcal · MET ${_selected.metValue}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Save activity'),
                  onPressed: minutes <= 0
                      ? null
                      : () {
                          final activity = Activity.create(
                            name: _selected.name,
                            metValue: _selected.metValue,
                            type: _selected.type,
                            icon: _selected.icon,
                            date: DateTime.now(),
                            duration: minutes,
                            userWeight: user.weight,
                            notes: 'Manual MET entry',
                          );
                          Navigator.of(context).pop(activity);
                        },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ElapsedTimerBlock extends StatelessWidget {
  const _ElapsedTimerBlock();

  String _format(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    final hh = h.toString().padLeft(2, '0');
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ActivityProvider>();
    final isOn = p.isTracking;
    if (!isOn) return const SizedBox.shrink();
    final t = _format(p.elapsedSeconds);
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Time: $t',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _CountdownOverlay extends StatefulWidget {
  const _CountdownOverlay();

  @override
  State<_CountdownOverlay> createState() => _CountdownOverlayState();
}

class _CountdownOverlayState extends State<_CountdownOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _opacity;
  int _lastValue = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = Tween(begin: 0.6, end: 1.0)
        .chain(CurveTween(curve: Curves.easeOutBack))
        .animate(_controller);
    _opacity = Tween(begin: 0.0, end: 1.0)
        .chain(CurveTween(curve: Curves.easeOut))
        .animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ActivityProvider>();
    if (!p.isCountingDown) return const SizedBox.shrink();
    // Restart small pop animation when value changes
    if (_lastValue != p.countdownValue) {
      _lastValue = p.countdownValue;
      _controller
        ..reset()
        ..forward();
    }
    return Positioned.fill(
      child: AbsorbPointer(
        absorbing: true,
        child: Container(
          color: Colors.black.withOpacity(0.45),
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => Transform.scale(
                scale: _scale.value,
                child: Opacity(
                  opacity: _opacity.value,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 4,
                        )
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${p.countdownValue}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiveMapCard extends StatefulWidget {
  const _LiveMapCard();

  @override
  State<_LiveMapCard> createState() => _LiveMapCardState();
}

class _LiveMapCardState extends State<_LiveMapCard> {
  final MapController _mapController = MapController();
  latlng.LatLng? _lastCenter;
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  bool? _isOnline;

  void _maybeRecenter(latlng.LatLng? center) {
    if (center == null) return;
    final shouldMove = _lastCenter == null ||
        _lastCenter!.latitude != center.latitude ||
        _lastCenter!.longitude != center.longitude;
    if (shouldMove) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _mapController.move(center, 15);
      });
      _lastCenter = center;
    }
  }

  @override
  void initState() {
    super.initState();
    // Determine initial connectivity
    Connectivity().checkConnectivity().then((results) {
      if (!mounted) return;
      final online = results.any((r) => r != ConnectivityResult.none);
      setState(() => _isOnline = online);
    });
    // Listen for changes
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (mounted) setState(() => _isOnline = online);
    });
  }

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ActivityProvider>();
    final positions = p.path;
    // Prefer last recorded path point; otherwise fall back to live current position
    latlng.LatLng? center;
    if (positions.isNotEmpty) {
      final last = positions.last;
      center = latlng.LatLng(last.latitude, last.longitude);
    } else if (p.currentPosition != null) {
      center = latlng.LatLng(
          p.currentPosition!.latitude, p.currentPosition!.longitude);
    }

    _maybeRecenter(center);

    return SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            if (_isOnline != true)
              Container(
                color: Theme.of(context).colorScheme.surfaceVariant,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.wifi_off, size: 40, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'Please turn on the internet to access the map feature.',
                      style: TextStyle(fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter:
                      center ?? const latlng.LatLng(20.5937, 78.9629),
                  initialZoom: center == null ? 3.5 : 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName:
                        'com.example.calories_burnt_estimator',
                  ),
                  if (positions.length >= 2)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: positions
                              .map(
                                  (e) => latlng.LatLng(e.latitude, e.longitude))
                              .toList(),
                          color: Theme.of(context).colorScheme.primary,
                          strokeWidth: 4,
                        ),
                      ],
                    ),
                  if (center != null)
                    MarkerLayer(markers: [
                      // Blue dot for current location
                      Marker(
                        point: center,
                        width: 18,
                        height: 18,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blueAccent,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blueAccent.withOpacity(0.4),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      )
                    ]),
                ],
              ),
            if (positions.isNotEmpty)
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      await context.read<ActivityProvider>().clearPath();
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(Icons.delete_sweep, color: Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
