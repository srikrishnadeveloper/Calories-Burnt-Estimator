import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:connectivity_plus/connectivity_plus.dart';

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

  InputDecoration _dec(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }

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

  @override
  Widget build(BuildContext context) {
    final title = widget.isEditing ? 'Edit Profile' : 'Create Your Profile';
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameCtrl,
                  textInputAction: TextInputAction.next,
                  decoration: _dec('Name', icon: Icons.person_outline),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _ageCtrl,
                      decoration: _dec('Age', icon: Icons.cake_outlined),
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          (int.tryParse(v ?? '') ?? 0) > 0 ? null : 'Invalid',
                    ),
                  ),
                  const SizedBox(width: 16),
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
                ]),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    child: TextFormField(
                      controller: _weightCtrl,
                      decoration: _dec('Weight (kg)',
                          icon: Icons.monitor_weight_outlined),
                      textInputAction: TextInputAction.next,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => (double.tryParse(v ?? '') ?? 0) > 0
                          ? null
                          : 'Invalid',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _heightCtrl,
                      decoration:
                          _dec('Height (cm)', icon: Icons.height_outlined),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) => (double.tryParse(v ?? '') ?? 0) > 0
                          ? null
                          : 'Invalid',
                    ),
                  ),
                ]),
                const SizedBox(height: 16),
                DropdownButtonFormField<ActivityLevel>(
                  isExpanded: true,
                  value: _level,
                  decoration: _dec('Activity level',
                      icon: Icons.fitness_center_outlined),
                  items: ActivityLevel.values
                      .map((l) => DropdownMenuItem(
                            value: l,
                            child: Text(l.displayName),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _level = v ?? _level),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Goal>(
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
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 52,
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
                            if (_formKey.currentState?.validate() != true)
                              return;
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SummaryCard(user: user),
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
              const _ElapsedTimerBlock(),
              const SizedBox(height: 12),
              const _LiveMapCard(),
              const SizedBox(height: 16),
              Text('Activities', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (activities.isEmpty)
                const Text('No activities yet.')
              else
                ...activities
                    .map((a) => Card(
                          child: ListTile(
                            leading: Text(a.icon,
                                style: const TextStyle(fontSize: 22)),
                            title: Text(a.name),
                            subtitle:
                                Text('${a.duration} min • MET ${a.metValue}'),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('${a.caloriesBurnt.toStringAsFixed(0)} cal',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600)),
                                Text(
                                    '${a.date.month}/${a.date.day}/${a.date.year}'),
                              ],
                            ),
                            onLongPress: () =>
                                context.read<ActivityProvider>().remove(a.id),
                          ),
                        ))
                    .toList(),
            ],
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
    final today = context.watch<ActivityProvider>().totalCaloriesToday;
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
              _chip('Daily goal', goal.toStringAsFixed(0)),
              _chip('Today', '${today.toStringAsFixed(0)} cal'),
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
            : (isCounting ? Icons.hourglass_bottom : Icons.play_circle_outline)),
        label: Text(isOn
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
            // Stop
            await context.read<ActivityProvider>().stopAutoTracking();
          }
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
                initialCenter: center ?? const latlng.LatLng(20.5937, 78.9629),
                initialZoom: center == null ? 3.5 : 15,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.calories_burnt_estimator',
                ),
                if (positions.length >= 2)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: positions
                            .map((e) => latlng.LatLng(e.latitude, e.longitude))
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
