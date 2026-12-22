import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/activity.dart';
import '../models/user.dart';
import '../providers/user_provider.dart';
import '../providers/activity_provider.dart';
import '../services/local_storage_service.dart';
import '../utils/health_theme.dart';
import '../utils/health_validation.dart';

const _demoMode = String.fromEnvironment('CALORIES_DEMO') == 'true';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            healthEyebrow('training log'),
            Text(
              userProv.hasUser ? userProv.user!.name : 'Welcome',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
          ],
        ),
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
          validator: HealthInputValidation.age,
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
          validator: HealthInputValidation.weightKg,
        ),
      ),
      SizedBox(width: compactLandscape ? 10 : 16),
      Expanded(
        child: TextFormField(
          controller: _heightCtrl,
          decoration: _dec('Height (cm)', icon: Icons.height_outlined),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: HealthInputValidation.heightCm,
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

  Widget _buildProfileHero(bool compactHeight, bool wide) {
    return healthPanel(
      padding: EdgeInsets.all(compactHeight ? 12 : 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: compactHeight ? 36 : 44,
                height: compactHeight ? 36 : 44,
                decoration: BoxDecoration(
                  color: HealthColors.track.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                  border:
                      Border.all(color: HealthColors.track.withOpacity(0.18)),
                ),
                child: const Icon(Icons.favorite_outline,
                    color: HealthColors.track),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    healthEyebrow('device-local training log'),
                    const SizedBox(height: 4),
                    Text(
                      'Private health tracking, ready when you are.',
                      style: TextStyle(
                        color: HealthColors.ink,
                        fontSize: compactHeight ? 17 : (wide ? 23 : 20),
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.45,
                        height: 1.08,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!compactHeight) ...[
            const SizedBox(height: 12),
            const Text(
              'Your profile, step goal, GPS path and workout history stay on this device. No account, cloud sync or backend is required.',
              style: TextStyle(
                color: HealthColors.muted,
                fontSize: 13.5,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          SizedBox(height: compactHeight ? 8 : 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              healthProofChip('offline profile', HealthColors.track),
              healthProofChip('MET estimates', HealthColors.ember),
              healthProofChip('GPS path', HealthColors.cyan),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isEditing ? 'Edit Profile' : 'Create Your Profile';
    final size = MediaQuery.sizeOf(context);
    final compactLandscape = size.height < 520 && size.width >= 620;
    final wide = size.width >= 900 && !compactLandscape;
    final gap = compactLandscape ? 10.0 : 16.0;
    final nameField = _buildNameField();
    final ageGenderRow = _buildAgeGenderRow(compactLandscape);
    final weightHeightRow = _buildWeightHeightRow(compactLandscape);
    final activityField = _buildActivityField();
    final goalField = _buildGoalField();
    final saveButton = _buildSaveButton(compactLandscape);
    final hero = _buildProfileHero(compactLandscape, wide);

    final formPanel = healthPanel(
      padding: EdgeInsets.symmetric(
        horizontal: compactLandscape ? 14 : 18,
        vertical: compactLandscape ? 10 : 20,
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            healthEyebrow(
                widget.isEditing ? 'profile details' : 'profile setup'),
            const SizedBox(height: 7),
            Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: compactLandscape ? 19 : 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            SizedBox(height: compactLandscape ? 10 : 18),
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
              const SizedBox(height: 22),
              saveButton,
            ],
          ],
        ),
      ),
    );

    return SingleChildScrollView(
      padding: EdgeInsets.all(compactLandscape ? 8 : 18),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: compactLandscape ? 1080 : 980),
          child: compactLandscape
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 276, child: hero),
                    const SizedBox(width: 12),
                    Expanded(child: formPanel),
                  ],
                )
              : wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 7, child: formPanel),
                        const SizedBox(width: 16),
                        Expanded(flex: 5, child: hero),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        formPanel,
                        const SizedBox(height: 14),
                        hero,
                      ],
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

String compactKcal(double value) => value > 0 && value < 10
    ? value.toStringAsFixed(1)
    : value.toStringAsFixed(0);

class _Dashboard extends StatelessWidget {
  const _Dashboard();

  Future<void> _confirmDelete(BuildContext context, Activity activity) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete activity?'),
        content: Text(
            '${activity.name} will be removed from this device\'s local history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!context.mounted) return;
    await context.read<ActivityProvider>().remove(activity.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${activity.name} deleted')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user!;
    final activityProv = context.watch<ActivityProvider>();
    final activities = activityProv.activities;
    final dashboardGrid = LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 740;
        final liveColumn = healthPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _LiveStatsRow(),
              const SizedBox(height: 13),
              LayoutBuilder(
                builder: (context, buttonConstraints) {
                  final sideBySide = buttonConstraints.maxWidth >= 390;
                  if (sideBySide) {
                    return Row(
                      children: [
                        Expanded(child: _TrackingControlButton()),
                        const SizedBox(width: 8),
                        const Expanded(child: _LogActivityButton()),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TrackingControlButton(),
                      const SizedBox(height: 8),
                      const _LogActivityButton(),
                    ],
                  );
                },
              ),
              const SizedBox(height: 8),
              const _ElapsedTimerBlock(),
            ],
          ),
        );
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: liveColumn),
              const SizedBox(width: 12),
              const Expanded(flex: 5, child: _WeeklyActivityCard()),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            liveColumn,
            const SizedBox(height: 12),
            const _WeeklyActivityCard(),
          ],
        );
      },
    );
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
                  dashboardGrid,
                  const SizedBox(height: 12),
                  healthPanel(
                    padding: const EdgeInsets.all(6),
                    child: const _LiveMapCard(),
                  ),
                  const SizedBox(height: 16),
                  healthEyebrow('activity history'),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text('Activities',
                          style: TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w800)),
                      Spacer(),
                      Text(
                        'Long press to delete',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: HealthColors.muted,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (activities.isEmpty)
                    healthPanel(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Icon(Icons.directions_walk_outlined,
                              color: HealthColors.track),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'No activities yet. Start tracking a walk or log a manual workout to build your local history.',
                              style: TextStyle(
                                color: HealthColors.muted,
                                fontSize: 13,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...activities.reversed
                        .map((a) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: GestureDetector(
                                onLongPress: () => _confirmDelete(context, a),
                                child: healthPanel(
                                  padding: const EdgeInsets.all(13),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: HealthColors.track
                                              .withOpacity(0.10),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: HealthColors.track
                                                .withOpacity(0.18),
                                          ),
                                        ),
                                        child: Icon(
                                          _activityIconFor(a),
                                          color: HealthColors.track,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              a.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${a.duration} min • MET ${a.metValue}${a.notes == null ? '' : '\n${a.notes}'}',
                                              style: const TextStyle(
                                                color: HealthColors.muted,
                                                fontSize: 12.5,
                                                height: 1.3,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '${compactKcal(a.caloriesBurnt)} cal',
                                            style: GoogleFonts.ibmPlexMono(
                                              color: HealthColors.ember,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${a.date.month}/${a.date.day}/${a.date.year}',
                                            style: const TextStyle(
                                              color: HealthColors.muted,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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
    final today = activityProv.totalCaloriesToday + activityProv.liveCalories;
    final week = activityProv.totalCaloriesWeek;
    final bmr = user.calculateBMR();
    final tdee = user.calculateTDEE();
    final bmi = user.calculateBMI();
    final calorieProgress = goal <= 0 ? 0.0 : (today / goal).clamp(0.0, 1.0);
    final caloriePercent = calorieProgress > 0 && calorieProgress < 0.01
        ? '<1%'
        : '${(calorieProgress * 100).toStringAsFixed(0)}%';

    Widget contextMetric(String label, String value, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.075),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.16)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: HealthColors.muted,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: GoogleFonts.ibmPlexMono(
                color: HealthColors.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    final ring = SizedBox(
      width: 112,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 112,
            height: 112,
            child: CircularProgressIndicator(
              value: calorieProgress,
              strokeWidth: 10,
              color: HealthColors.ember,
              backgroundColor: HealthColors.faint,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                caloriePercent,
                style: GoogleFonts.ibmPlexMono(
                  color: HealthColors.ink,
                  fontWeight: FontWeight.w900,
                  fontSize: 19,
                ),
              ),
              const Text(
                'of calorie goal',
                style: TextStyle(
                  color: HealthColors.muted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return healthPanel(
      padding: const EdgeInsets.all(18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 620;
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  healthEyebrow('today'),
                  const Spacer(),
                  const Icon(Icons.lock_outline,
                      size: 15, color: HealthColors.muted),
                  const SizedBox(width: 5),
                  const Flexible(
                    child: Text(
                      'on-device',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: HealthColors.muted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    compactKcal(today),
                    style: GoogleFonts.ibmPlexMono(
                      color: HealthColors.ink,
                      fontSize: compact ? 42 : 50,
                      fontWeight: FontWeight.w900,
                      height: 0.95,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      'kcal today',
                      style: TextStyle(
                        color: HealthColors.muted,
                        fontSize: compact ? 13 : 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${(goal - today).clamp(0, goal).toStringAsFixed(0)} kcal remaining today · ${week.toStringAsFixed(0)} kcal across 7 days',
                style: const TextStyle(
                  color: HealthColors.muted,
                  fontSize: 12.5,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 13),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: [
                  contextMetric(
                      'BMR', bmr.toStringAsFixed(0), HealthColors.track),
                  contextMetric(
                      'TDEE', tdee.toStringAsFixed(0), HealthColors.cyan),
                  contextMetric(
                      'BMI',
                      '${bmi.toStringAsFixed(1)} · ${user.getBMICategory()}',
                      HealthColors.ember),
                ],
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(child: content),
                    const SizedBox(width: 10),
                    ring,
                  ],
                ),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: content),
              const SizedBox(width: 24),
              ring,
            ],
          );
        },
      ),
    );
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

    return healthPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    healthEyebrow('weekly output'),
                    const SizedBox(height: 6),
                    const Text(
                      'Seven days of activity',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: HealthColors.ember.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(999),
                  border:
                      Border.all(color: HealthColors.ember.withOpacity(0.24)),
                ),
                child: Text(
                  '${compactKcal(weekTotal)} kcal',
                  style: GoogleFonts.ibmPlexMono(
                    color: HealthColors.ember,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 136,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var index = 0; index < days.length; index++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          totals[index] >= 1 ? compactKcal(totals[index]) : '',
                          style: GoogleFonts.ibmPlexMono(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: HealthColors.muted,
                          ),
                        ),
                        const SizedBox(height: 5),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 26,
                          height: 4 + (82 * totals[index] / maxCalories),
                          decoration: BoxDecoration(
                            color: totals[index] >= 1
                                ? (index == days.length - 1
                                    ? HealthColors.ember
                                    : HealthColors.track)
                                : HealthColors.faint,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10),
                              bottom: Radius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          _weekdayLabel(days[index].weekday),
                          style: TextStyle(
                            fontSize: 11.5,
                            color: index == days.length - 1
                                ? HealthColors.ember
                                : HealthColors.muted,
                            fontWeight: FontWeight.w900,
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
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen();

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    Widget actionRow({
      required IconData icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
      Color color = HealthColors.track,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(color: HealthColors.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: HealthColors.muted),
            ],
          ),
        ),
      );
    }

    Future<void> confirmEraseLocalData() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Erase local data?'),
          content: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 520),
            child: Text(
              _demoMode
                  ? 'This removes your profile and body measurements, saved activities, daily step goal and stored GPS paths from this device. Only a small non-health erase preference remains so demo examples do not reappear.'
                  : 'This removes your profile and body measurements, saved activities, daily step goal and stored GPS paths from this device.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep data'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: HealthColors.ember,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Erase data'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;

      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final activityProvider = context.read<ActivityProvider>();
      final userProvider = context.read<UserProvider>();
      await activityProvider.eraseAllData();
      userProvider.clearUser();
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Local health data erased')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              healthPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    healthEyebrow('privacy and settings'),
                    const SizedBox(height: 8),
                    const Text(
                      'Your health data stays on this device.',
                      style: TextStyle(
                        color: HealthColors.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.55,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Profile, activities, goals and GPS traces are stored locally for the offline demo.',
                      style: TextStyle(color: HealthColors.muted, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              healthPanel(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    actionRow(
                      icon: Icons.tune_outlined,
                      title: 'Edit Profile',
                      subtitle: userProv.user?.name ?? 'Not set',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                _EditProfileScreen(initial: userProv.user),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 8),
                    actionRow(
                      icon: Icons.delete_outline,
                      title: 'Erase local data',
                      subtitle:
                          'Remove health and GPS evidence from this device',
                      color: HealthColors.ember,
                      onTap: confirmEraseLocalData,
                    ),
                    const Divider(height: 8),
                    actionRow(
                      icon: Icons.inventory_2_outlined,
                      title: 'About',
                      subtitle: 'Calories Burnt Estimator',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const _AboutScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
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
    Widget stat(String label, String value, Color color) {
      return Container(
        width: 168,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.15,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.ibmPlexMono(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: HealthColors.ink,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    healthPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          healthEyebrow('offline storage'),
                          const SizedBox(height: 8),
                          const Text(
                            'Your training evidence stays inspectable.',
                            style: TextStyle(
                              color: HealthColors.ink,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.55,
                            ),
                          ),
                          const SizedBox(height: 7),
                          const Text(
                            'A lightweight fitness tracker with live steps, calorie estimates, manual MET evidence and GPS path tracking — stored locally on this device.',
                            style: TextStyle(
                                color: HealthColors.muted, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    healthPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          healthEyebrow('local storage'),
                          const SizedBox(height: 6),
                          const Text(
                            'Stored on this device',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              stat(
                                'profile',
                                _stats?['hasUserProfile'] == true
                                    ? 'saved'
                                    : 'missing',
                                HealthColors.track,
                              ),
                              stat(
                                'activities',
                                '${_stats?['activityCount'] ?? 0}',
                                HealthColors.ember,
                              ),
                              stat(
                                'keys',
                                '${_stats?['totalKeys'] ?? 0}',
                                HealthColors.cyan,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    healthPanel(
                      padding: const EdgeInsets.all(8),
                      child: ListTile(
                        leading: const Icon(Icons.book_outlined,
                            color: HealthColors.track),
                        title: const Text(
                          'Open source licenses',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        subtitle:
                            const Text('Inspect the libraries behind the demo'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => showLicensePage(
                          context: context,
                          applicationName: 'Calories Burnt Estimator',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
    final progressLabel = progress > 0 && progress < 0.01
        ? '<1%'
        : '${(progress * 100).toStringAsFixed(0)}%';

    Widget metric(String label, String value, Color color) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: GoogleFonts.ibmPlexMono(
                color: HealthColors.ink,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    final goalButton = TextButton.icon(
      icon: const Icon(Icons.flag_outlined, size: 16),
      label: const Text(
        'Edit goal',
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
      ),
      style: TextButton.styleFrom(
        foregroundColor: HealthColors.track,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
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
    );

    final dial = SizedBox(
      width: 94,
      height: 94,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 94,
            height: 94,
            child: ExcludeSemantics(
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 10,
                color: HealthColors.track,
                backgroundColor: HealthColors.faint,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                progressLabel,
                style: GoogleFonts.ibmPlexMono(
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const Text(
                'of goal',
                style: TextStyle(
                  color: HealthColors.muted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          )
        ],
      ),
    );

    final metrics = Expanded(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          metric('steps', '$steps', HealthColors.track),
          metric('burn', '${p.liveCalories.toStringAsFixed(1)} kcal',
              HealthColors.ember),
          metric(
              'pace', '${paceKmh.toStringAsFixed(1)} km/h', HealthColors.cyan),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            healthEyebrow('live movement'),
            const Spacer(),
            goalButton,
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 500) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [dial, const SizedBox(width: 12), metrics],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [dial, const SizedBox(width: 16), metrics],
            );
          },
        ),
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
      height: 48,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: isOn ? HealthColors.ember : HealthColors.track,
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
            style:
                const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700)),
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
      height: 46,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.add_task_outlined),
        label: const Text(
          'Log manual activity',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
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
    final minutes =
        HealthInputValidation.manualDurationMinutes(_durationCtrl.text) ?? 0;
    final durationError =
        HealthInputValidation.manualDuration(_durationCtrl.text);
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
                healthEyebrow('manual workout'),
                const SizedBox(height: 5),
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
                  decoration: InputDecoration(
                    labelText: 'Duration (minutes)',
                    border: const OutlineInputBorder(),
                    errorText: durationError,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: HealthColors.faint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department_outlined,
                          color: HealthColors.ember),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          minutes <= 0
                              ? 'Enter a duration to preview the estimate'
                              : 'Estimated burn: ${compactKcal(estimate)} kcal · MET ${_selected.metValue}',
                          style: GoogleFonts.ibmPlexMono(
                              fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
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
      height: 42,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'Elapsed $t',
            style: GoogleFonts.ibmPlexMono(
                fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 0.3),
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
      duration: const Duration(milliseconds: 220),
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
          color: Colors.black.withOpacity(0.28),
          child: Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (_, __) => Transform.scale(
                scale: _scale.value,
                child: Opacity(
                  opacity: _opacity.value,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: HealthColors.panel,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                          color: HealthColors.track.withOpacity(0.28),
                          width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 18,
                          offset: Offset(0, 8),
                        )
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${p.countdownValue}',
                      style: const TextStyle(
                        color: HealthColors.track,
                        fontSize: 46,
                        fontWeight: FontWeight.w800,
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

    if (positions.isEmpty && center == null) {
      return Container(
        height: 72,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: HealthColors.faint.withOpacity(0.42),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            Icon(Icons.route_outlined, color: HealthColors.cyan, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Start tracking to record a GPS path on this device.',
                style: TextStyle(
                  color: HealthColors.muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      height: 190,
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
                          color: HealthColors.cyan,
                          strokeWidth: 5,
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
                            color: HealthColors.cyan,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: HealthColors.cyan.withOpacity(0.42),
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
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: HealthColors.pine.withOpacity(0.86),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'GPS path',
                  style: TextStyle(
                    color: HealthColors.pulse,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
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
