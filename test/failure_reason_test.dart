import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:klippa_identity_verification_sdk/klippa_identity_verification_sdk.dart';

void main() {
  test('FailureReason.fromMap', () {
    final r = FailureReason.fromMap({
      'step': 'nfc',
      'reason': 'ChipError:6982',
      'attempt': 2,
      'timestamp': 1765360000000,
    });
    expect(r!.step, 'nfc');
    expect(r.reason, 'ChipError:6982');
    expect(r.attempt, 2);
    expect(r.timestamp, 1765360000000);
  });

  test('result with failure reasons', () {
    final Map result = {
      'failureReasons': [
        {'step': 'selfie', 'reason': 'CaptureFailed', 'attempt': 1, 'timestamp': 1},
        {'step': 'mrz', 'reason': 'InvalidMRZ', 'attempt': 1, 'timestamp': 2},
      ]
    };
    expect(result.failureReasons.length, 2);
    expect(result.failureReasons[1].step, 'mrz');
  });

  test('empty list, missing key and null', () {
    expect(<String, dynamic>{'failureReasons': []}.failureReasons, isEmpty);
    expect(<String, dynamic>{}.failureReasons, isEmpty);
    expect(<String, dynamic>{'failureReasons': null}.failureReasons, isEmpty);
  });

  test('PlatformException details', () {
    final e = PlatformException(code: 'E_CANCELED', message: 'm', details: {
      'failureReasons': [
        {'step': 'session', 'reason': 'NetworkError', 'attempt': 1, 'timestamp': 5}
      ]
    });
    expect(e.failureReasons.single.reason, 'NetworkError');
    expect(PlatformException(code: 'x').failureReasons, isEmpty);
    expect(PlatformException(code: 'x', details: 'str').failureReasons, isEmpty);
    expect(PlatformException(code: 'x', details: {'failureReasons': []}).failureReasons, isEmpty);
  });

  test('debug off error has null details', () {
    final e = PlatformException(code: 'E_CANCELED', message: 'm');
    expect(e.details, isNull);
    expect(e.failureReasons, isEmpty);
  });

  test('malformed entries are skipped', () {
    final Map result = {
      'failureReasons': [
        {'step': 'nfc', 'reason': 'TimeOutError', 'attempt': 1, 'timestamp': 1},
        {'step': 'nfc'},
        {'step': 1, 'reason': 'x', 'attempt': 1, 'timestamp': 1},
        {'step': 'mrz', 'reason': 'x', 'attempt': '1', 'timestamp': 1},
        'junk',
        null,
      ]
    };
    expect(result.failureReasons.length, 1);
    expect(result.failureReasons.single.reason, 'TimeOutError');
    expect(FailureReason.fromMap({}), isNull);
  });
}
