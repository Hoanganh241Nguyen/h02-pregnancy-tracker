import 'ads.dart';
import 'firebase_setup.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'state.dart';
import 'theme.dart';
import 'screens/home.dart';
import 'screens/calendar.dart';
import 'screens/tools.dart';
import 'screens/profile.dart';
import 'screens/splash.dart';
import 'screens/insights.dart';
import 'screens/first_run.dart';
import 'onboarding_ads.dart';
import 'screens/postpartum.dart';
import 'screens/security.dart';
import 'app_lock.dart';
import 'engagement_bridge.dart';
import 'daily_engagement.dart';
import 'screens/engagement_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Rounded M+ (MamaRounded font)'],
        await rootBundle.loadString('assets/fonts/mplus_rounded/OFL.txt'));
  });
  AdsService.registerRemoteDefaults();
  await AppFirebase.init();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );
  final prefs = await SharedPreferences.getInstance();
  final state = MamaState(prefs);
  MamaState.syncSplashTheme();
  if (!prefs.containsKey(MamaState.storageKey)) {
    state.language = AppLanguage.fromCode(
          WidgetsBinding.instance.platformDispatcher.locale.languageCode,
        ) ??
        AppLanguage.en;
  }
  if (!state.storageError) {
    try {
      await state.photoStore.collectOrphans(
        state.photos.map((p) => p.fileName).toSet(),
      );
    } catch (_) {
      state.storageError = true;
    }
  }
  final lock = AppLock(prefs);
  AppLock.current = lock;
  WidgetsBinding.instance.addObserver(lock);
  final ads = OnboardingAdSlots();
  AdsService.attachSlots(ads, firstRun: () => !state.ready);
  var released = false;
  state.addListener(() {
    if (!released && state.ready) {
      released = true;
      AdsService.releaseOnboarding(ads);
    }
  });
  runApp(MamaApp(state: state, lock: lock, onboardingAds: ads));
  unawaited(AdsService.init());
}

class MamaApp extends StatelessWidget {
  final MamaState state;
  final OnboardingAdSlots? onboardingAds;
  final AppLock? lock;
  const MamaApp(
      {super.key, required this.state, this.onboardingAds, this.lock});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: state,
        builder: (context, _) => MaterialApp(
          title: 'Mamá Journey',
          debugShowCheckedModeBanner: false,
          theme: mamaTheme(),
          locale: state.language.locale,
          supportedLocales: AppLanguage.values.map((l) => l.locale).toList(),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => PaletteScope(
            child: lock == null
                ? child!
                : AppLockGate(lock: lock!, state: state, child: child),
          ),
          home: LaunchGate(state: state, onboardingAds: onboardingAds),
        ),
      );
}

/// Holds the one-shot launch animation independently of profile/locale rebuilds.
class LaunchGate extends StatefulWidget {
  final MamaState state;
  final OnboardingAdSlots? onboardingAds;
  const LaunchGate({super.key, required this.state, this.onboardingAds});
  @override
  State<LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<LaunchGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;
  bool done = false;
  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: AnimatedSplash.duration,
    );
    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted)
        setState(() => done = true);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    if (!done) {
      return ValueListenableBuilder<bool>(
        valueListenable: AdsService.adsRemoved,
        builder: (context, removed, _) => AnimatedSplash(
          controller: controller,
          adsNote: removed || !AppFirebase.remoteBool('ads_enabled')
              ? null
              : widget.state.t('Thao tác này có thể chứa quảng cáo.',
                  'This action may contain ads.'),
        ),
      );
    }
    final state = widget.state;
    return state.ready
        ? Shell(state: state, notificationAds: widget.onboardingAds)
        : FirstRunFlow(state: state, ads: widget.onboardingAds);
  }
}

class Shell extends StatefulWidget {
  final MamaState state;
  final OnboardingAdSlots? notificationAds;
  const Shell({super.key, required this.state, this.notificationAds});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int tab = 0;
  Timer? refresh;
  bool checkingMilestone = false;
  bool checkingArrival = false, arrivalQueued = false, arrivalAgain = false;
  bool activeJourneyRoute = false;
  JourneyDestination? deferredDestination;

  void queueArrival() {
    if (checkingArrival) {
      arrivalAgain = true;
      return;
    }
    if (arrivalQueued) return;
    arrivalQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      arrivalQueued = false;
      if (mounted) unawaited(checkArrival());
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> checkArrival() async {
    if (checkingArrival || !mounted) return;
    checkingArrival = true;
    try {
      final target =
          deferredDestination ?? await EngagementBridge.takeDestination();
      deferredDestination = null;
      if (!mounted) return;
      if (target != null && widget.state.ready) {
        if (checkingMilestone) {
          deferredDestination = target;
          return;
        }
        activeJourneyRoute = true;
        // Keep an unfinished editor in its existing route instead of popping it.
        // The new destination is pushed above it and can be dismissed normally.
        setState(() => tab = 0);
        await openJourneyDestination(context, widget.state, target);
      }
    } finally {
      activeJourneyRoute = false;
      checkingArrival = false;
      if (mounted) {
        if (arrivalAgain) {
          arrivalAgain = false;
          queueArrival();
        }
      }
    }
  }

  void queueMilestoneCheck() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(checkDueMilestone());
      });
  Future<void> checkDueMilestone() async {
    final s = widget.state;
    if (activeJourneyRoute ||
        checkingMilestone ||
        tab != 0 ||
        ModalRoute.of(context)?.isCurrent != true ||
        !s.shouldCelebrateDueDate(DateTime.now())) return;
    checkingMilestone = true;
    try {
      if (!await s.markDueMilestone() || !mounted || s.isPostpartum) return;
      final birth = await showDueMilestone(context, s);
      if (birth == true && mounted && !s.isPostpartum) {
        await showBirthConfirmation(context, s);
      }
    } finally {
      checkingMilestone = false;
      if (mounted && deferredDestination != null) queueArrival();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(widget.state.syncNotifications(appointmentsToo: true));
    EngagementBridge.listen(queueArrival);
    queueMilestoneCheck();
    queueArrival();
    refresh = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) {
        setState(() {});
        queueMilestoneCheck();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(() {});
      unawaited(widget.state.syncNotifications(appointmentsToo: true));
      queueMilestoneCheck();
      queueArrival();
    }
  }

  @override
  void dispose() {
    refresh?.cancel();
    EngagementBridge.listen(null);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    return Scaffold(
      body: PaletteMotifBackground(
          child: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tab,
          // Hidden tabs stay built but their animations stay paused.
          children: [
            for (final (i, page) in [
              if (s.isPostpartum)
                PostpartumHome(
                  state: s,
                  notificationAds: widget.notificationAds,
                  onCalendar: () => setState(() => tab = 1),
                  onTools: () => setState(() => tab = 2),
                  onInsights: () => setState(() => tab = 3),
                )
              else
                HomeScreen(
                  state: s,
                  notificationAds: widget.notificationAds,
                  onCalendar: () => setState(() => tab = 1),
                  onTools: () => setState(() => tab = 2),
                  onInsights: () => setState(() => tab = 3),
                ),
              CalendarScreen(state: s),
              if (s.isPostpartum)
                PostpartumTools(state: s)
              else
                ToolsScreen(state: s),
              if (s.isPostpartum)
                PostpartumLearn(state: s)
              else
                InsightsScreen(state: s),
              SettingsScreen(state: s, notificationAds: widget.notificationAds),
            ].indexed)
              TickerMode(enabled: i == tab, child: page),
          ],
        ),
      )),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: surface,
          border: Border(top: BorderSide(color: lilacBorder)),
          boxShadow: [
            BoxShadow(
              color: Color(0x165D317C),
              blurRadius: 12,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) {
            setState(() => tab = i);
            if (i == 0) queueMilestoneCheck();
          },
          destinations: [
            NavigationDestination(
              icon: Icon(MamaIcons.today),
              selectedIcon: MamaNavGlyph(MamaIcons.todaySelected),
              label: s.t('Hôm nay', 'Today'),
            ),
            NavigationDestination(
              icon: Icon(MamaIcons.calendar),
              selectedIcon: MamaNavGlyph(MamaIcons.calendarSelected),
              label: s.t('Lịch', 'Calendar'),
            ),
            NavigationDestination(
              icon: Icon(MamaIcons.tools),
              selectedIcon: MamaNavGlyph(MamaIcons.toolsSelected),
              label: s.t('Công cụ', 'Tools'),
            ),
            NavigationDestination(
              icon: Icon(MamaIcons.learn),
              selectedIcon: MamaNavGlyph(MamaIcons.learnSelected),
              label: s.t('Kiến thức', 'Learn'),
            ),
            NavigationDestination(
              icon: Icon(MamaIcons.profile),
              selectedIcon: MamaNavGlyph(MamaIcons.profileSelected),
              label: s.t('Cá nhân', 'Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
