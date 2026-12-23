import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/notifications/data/notification_logo_renderer.dart';
import '../../features/notifications/domain/monthly_summary_reminder.dart';
import '../../features/notifications/domain/reminder_schedule.dart';
import '../../features/notifications/domain/trial_reminder.dart';
import '../../features/subscriptions/domain/billing_period.dart';
import '../../features/subscriptions/domain/subscription.dart';
import '../../l10n/l10n.dart';
import '../utils/latest_only_queue.dart';

class NotificationService {
  NotificationService([
    FlutterLocalNotificationsPlugin? plugin,
    NotificationLogoRenderer? logos,
  ])  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _logos = logos ??
            NotificationLogoRenderer(getApplicationSupportDirectory);

  final FlutterLocalNotificationsPlugin _plugin;
  final NotificationLogoRenderer _logos;
  bool _initialized = false;
  // Liste art arda değişince planlamalar üst üste binmesin; araya girenler
  // eskidiği için yalnızca sonuncusu yapılır.
  final _queue = LatestOnlyQueue();

  // Android bir kanalın sesini sonradan değiştirtmez; ses değişirse kanal
  // kimliği de yenilenmeli ve eskisi [_oldChannelId] olarak silinmeli.
  static const _channelId = 'payment_reminders_v2';
  static const _oldChannelId = 'payment_reminders';
// static const _daysBefore = 1;
  // Uygulama açılmadığı sürece bildirimler yenilenemediği için ufku geniş tutuyoruz:
  // haftalıkta ~3 ay, aylıkta 1 yıl, yıllıkta 3 yıl.
  static const _maxScheduled = 150;
  // Deneme hatırlatma id'leri ödeme id'leriyle çakışmasın diye bu kadar kaydırılır.
  static const _trialIdOffset = 50;
  // Aylık özet bildirim id'leri ödeme ve test id'leriyle çakışmaz.
  static const _monthlySummaryBaseId = 900000;

  // Durum çubuğu ikonu yalnızca saydamlığıyla çizilir; renkli bir görsel düz
  // beyaz kareye döner. android/app/src/main/res/drawable-*/ic_notification.png
  static const _smallIcon = 'ic_notification';
  static const _accentColor = Color(0xFF1E40AF);

  static int _countFor(BillingPeriod period) {
    switch (period) {
      case BillingPeriod.weekly:
        return 12;
      case BillingPeriod.monthly:
        return 12;
      case BillingPeriod.yearly:
        return 3;
    }
  }

  @visibleForTesting
  static NotificationDetails get details => detailsFor(null);

  /// [logoPath] verilirse görsel bildirimin sağında gösterilir.
  @visibleForTesting
  static NotificationDetails detailsFor(String? logoPath) =>
      NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      currentL10n.notifChannel,
      channelDescription: currentL10n.notifChannelHint,
      importance: Importance.high,
      priority: Priority.high,
      icon: _smallIcon,
      color: _accentColor,
      largeIcon: logoPath == null ? null : FilePathAndroidBitmap(logoPath),
      // android/app/src/main/res/raw/whenapp_bildirim.wav
      sound: const RawResourceAndroidNotificationSound('whenapp_bildirim'),
    ),
  );

  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_smallIcon),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.deleteNotificationChannel(channelId: _oldChannelId);
    _initialized = true;
  }

  /// Android 13+ için bildirim iznini ister.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.requestNotificationsPermission() ?? false;
  }

  /// Tüm planlı bildirimleri silip abonelik listesine göre yeniden kurar.
  /// Önceki planlama sürüyorsa onun bitmesini bekler.
  Future<void> rescheduleAll(
    List<Subscription> subscriptions, {
    DateTime? now,
    int daysBefore = 1,
    bool monthlySummary = true,
  }) {
    return _queue.run(
      () => _reschedule(
        subscriptions,
        now: now,
        daysBefore: daysBefore,
        monthlySummary: monthlySummary,
      ),
    );
  }

  Future<void> _reschedule(
    List<Subscription> subscriptions, {
    DateTime? now,
    required int daysBefore,
    required bool monthlySummary,
  }) async {
    try {
      await init();
      await _plugin.cancelAll();

      final current = now ?? DateTime.now();
      // Ödeme ve deneme hatırlatmaları aynı listede toplanır.
      final entries =
          <({
        int id,
        DateTime remindAt,
        String title,
        String body,
        String? logo,
      })>[];
      final logos = <String>{};

      for (final s in subscriptions) {
        if (!s.isActive || s.id == null) continue;
        final logo = await _logos.render(s);
        if (logo != null) logos.add(logo);
        final reminders = upcomingReminders(
          startDate: s.startDate,
          period: s.period,
          now: current,
          daysBefore: daysBefore,
          count: _countFor(s.period),
          trialEnd: s.trialEndDate,
        );
        for (var i = 0; i < reminders.length; i++) {
          entries.add((
            id: s.id! * 100 + i,
            remindAt: reminders[i].remindAt,
            title: reminderTitle(daysBefore, s.name),
            body: paymentReminderBody(s, reminders[i].paymentDate),
            logo: logo,
          ));
        }

        final trialEnd = s.trialEndDate;
        if (trialEnd == null) continue;
        final trials = upcomingTrialReminders(trialEnd: trialEnd, now: current);
        for (var k = 0; k < trials.length; k++) {
          entries.add((
            id: s.id! * 100 + _trialIdOffset + k,
            remindAt: trials[k].remindAt,
            title: trialReminderTitle(trials[k].daysLeft, s.name),
            body: trialReminderBody(s),
            logo: logo,
          ));
        }
      }

      if (monthlySummary) {
        final summaries = upcomingMonthlySummaries(
          subscriptions,
          now: current,
        );
        for (var i = 0; i < summaries.length; i++) {
          entries.add((
            id: _monthlySummaryBaseId + i,
            remindAt: summaries[i].remindAt,
            title: summaries[i].title,
            body: summaries[i].body,
            logo: null,
          ));
        }
      }

      entries.sort((a, b) => a.remindAt.compareTo(b.remindAt));

      for (final e in entries.take(_maxScheduled)) {
        await _plugin.zonedSchedule(
          id: e.id,
          title: e.title,
          body: e.body,
          // Tek seferlik bir an olduğu için UTC olarak vermek yeterli.
          scheduledDate: tz.TZDateTime.from(e.remindAt, tz.UTC),
          notificationDetails: detailsFor(e.logo),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
      await _logos.deleteUnused(logos);
    } catch (error) {
      // Bildirim hatası uygulamayı bozmamalı.
      debugPrint('Hatırlatmalar planlanamadı: $error');
    }
  }

  /// Sadece debug için: hemen bir bildirim gösterir ve 1 dk sonrasına bir tane planlar.
  Future<void> sendTest() async {
    await init();
    final logo = await _logos.render(
      Subscription(
        name: 'Netflix',
        amount: 0,
        period: BillingPeriod.monthly,
        startDate: DateTime.now(),
      ),
    );
    await _plugin.show(
      id: 999999,
      title: 'WhenApp test',
      body: 'Bildirimler çalışıyor',
      notificationDetails: detailsFor(logo),
    );
    await _plugin.zonedSchedule(
      id: 999998,
      title: 'WhenApp planlı test',
      body: 'Planlı bildirimler de çalışıyor',
      scheduledDate: tz.TZDateTime.from(
        DateTime.now().add(const Duration(minutes: 1)),
        tz.UTC,
      ),
      notificationDetails: detailsFor(logo),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    final pending = await _plugin.pendingNotificationRequests();
    debugPrint('Planlı bildirim sayısı: ${pending.length}');
  }
}