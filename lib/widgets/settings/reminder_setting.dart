import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/services/notification_service.dart';
import 'package:repository/repository.dart';

class ReminderSetting extends StatefulWidget {

  @override
  State<StatefulWidget> createState() {
    return _ReminderSettingState();
  }
}

class _ReminderSettingState extends State<ReminderSetting> {
  bool _isOn = Settings().getBool(Settings.REMINDER_ON) ?? false;

  @override
  Widget build(BuildContext ctx) {
    print('ReminderSetting.build: isOn = $_isOn');
    return _isOn ? ListTile(
      leading: Icon(Icons.alarm_on_rounded),
      title: Text(L10n.of(ctx)!.t8('Reminder.title')),
      onTap: () => disable(),
    ) : ListTile(
      leading: Icon(Icons.alarm_off_rounded),
      title: Text(L10n.of(ctx)!.t8('Reminder.title')),
      onTap: () => enable(ctx),
    );
  }

  Future<String?> enable(BuildContext ctx) async {
    print('ReminderSetting.enable');
    // todo: retrieve current reminder from Setting
    var time = await showTimePicker(context: ctx, initialTime: TimeOfDay.now());
    if(time != null) {
      NotificationService().showZonedSchedule();
      Settings().putBool(Settings.REMINDER_ON, true);
      setState(() {
        _isOn = true;
      });
    }
  }

  void disable() {
    print('ReminderSetting.disable');
    Settings().putBool(Settings.REMINDER_ON, false);
    setState(() {
      _isOn = false;
    });
  }
}


