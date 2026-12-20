import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/contracts/open_with_receiver.dart';
import '../domain/entities/opened_path_entity.dart';
import 'opened_path_model.dart';

/// The plugin's runners: Linux, Windows and macOS. Where there is none (the
/// web, phones) nothing is ever opened with the app.
class MethodChannelOpenWithReceiver implements OpenWithReceiver {
  const MethodChannelOpenWithReceiver({
    this.channel = const MethodChannel('feature_open_with'),
  });

  final MethodChannel channel;

  @override
  Future<List<OpenedPathEntity>> launchPaths() async {
    try {
      return OpenedPathModel.listOf(await channel.invokeMethod('launchPaths'));
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Stream<OpenedPathEntity> openedPaths() {
    late final StreamController<OpenedPathEntity> controller;

    Future<void> listenToRunner() async {
      channel.setMethodCallHandler((call) async {
        if (call.method == 'openPaths') {
          OpenedPathModel.listOf(call.arguments).forEach(controller.add);
        }
      });

      try {
        await channel.invokeMethod<void>('watch');
      } on MissingPluginException {
        channel.setMethodCallHandler(null);
        await controller.close();
      } catch (e, s) {
        controller.addError(e, s);
      }
    }

    controller = StreamController<OpenedPathEntity>(
      onListen: listenToRunner,
      onCancel: () => channel.setMethodCallHandler(null),
    );

    return controller.stream;
  }
}
