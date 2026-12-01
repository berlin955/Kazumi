import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kazumi/services/logging/logger.dart';

/// Sends playback state to the native iOS Live Activity / Dynamic Island.
///
/// The service is deliberately a no-op on other platforms. iOS renders the
/// Live Activity in the bundled Widget Extension; Flutter only provides state.
class PlaybackLiveActivityService {
  PlaybackLiveActivityService._();

  static final PlaybackLiveActivityService instance =
      PlaybackLiveActivityService._();

  static const MethodChannel _channel =
      MethodChannel('com.predidit.kazumi/live_activity');

  bool _isActive = false;

  Future<void> startOrUpdate({
    required String animeTitle,
    required String episodeTitle,
    required bool isPlaying,
    required Duration position,
    required Duration duration,
    required double speed,
    String? coverUrl,
  }) async {
    if (!Platform.isIOS) {
      return;
    }

    final arguments = <String, Object>{
      'animeTitle': animeTitle,
      'episodeTitle': episodeTitle,
      'isPlaying': isPlaying,
      'positionSeconds': _seconds(position),
      'durationSeconds': _seconds(duration),
      'speed': speed,
      'coverUrl': coverUrl ?? '',
    };

    try {
      if (_isActive) {
        final updated = await _channel.invokeMethod<bool>(
          'updatePlaybackActivity',
          arguments,
        );
        _isActive = updated ?? false;
      } else {
        final started = await _channel.invokeMethod<bool>(
          'startPlaybackActivity',
          arguments,
        );
        _isActive = started ?? false;
      }
    } on MissingPluginException {
      _isActive = false;
    } catch (error, stackTrace) {
      KazumiLogger().w(
        'LiveActivity: failed to sync playback state',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> end() async {
    if (!Platform.isIOS || !_isActive) {
      return;
    }
    _isActive = false;
    try {
      await _channel.invokeMethod<void>('endPlaybackActivity');
    } on MissingPluginException {
      // The extension is optional during development.
    } catch (error, stackTrace) {
      KazumiLogger().w(
        'LiveActivity: failed to end playback activity',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  double _seconds(Duration duration) => duration.inMilliseconds / 1000;
}
