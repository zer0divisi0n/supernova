// The command catalog's data model: each Command is described exactly once,
// without bytes, serial number or connection. The codec builds the frames.
import 'package:supernova_protocol/supernova_protocol.dart';

import 'level.dart';

/// Real-time goes first; a pending real-time value of the same Command is
/// replaced (#29).
enum Priority { realtime, normal }

/// Decides confirmation and Snapshot (#11, #33).
enum Risk { none, read, ram, flash }

/// How a Device Command reaches the LED Controller.
enum CommandPath {
  /// Register frames via codec and transport.
  register,

  /// VX Pro web API on port 19999 (#27); bypasses the codec.
  web,
}

/// Translation key: [prefix] followed by [name] with a capital first letter,
/// e.g. `commandSetBrightness`. ARB keys must be identifiers.
String translationKey(String prefix, String name) {
  assert(
    RegExp(r'^[a-z][A-Za-z0-9]*$').hasMatch(name),
    'Name "$name" does not give an identifier',
  );
  return '$prefix${name[0].toUpperCase()}${name.substring(1)}';
}

/// An input the UI asks for before running a Command.
sealed class Parameter {
  const Parameter(this.name);

  final String name;

  /// Translation key of the shown name.
  String get label => translationKey('parameter', name);

  /// Returns [value] if it is valid for this parameter, else throws
  /// [InvalidInput].
  Object check(Object? value);
}

final class IntegerParameter extends Parameter {
  const IntegerParameter(
    super.name, {
    required this.min,
    required this.max,
    this.unit,
  }) : assert(min < max, 'An integer parameter needs a range');

  final int min;
  final int max;
  final String? unit;

  @override
  Object check(Object? value) => switch (value) {
    final int v when v >= min && v <= max => v,
    _ => throw InvalidInput(name, value, 'an integer from $min to $max'),
  };
}

final class BoolParameter extends Parameter {
  const BoolParameter(super.name);

  @override
  Object check(Object? value) => switch (value) {
    final bool v => v,
    _ => throw InvalidInput(name, value, 'true or false'),
  };
}

/// One option of a [ChoiceParameter]; `label` is a translation key.
typedef Choice = ({String label, Object value});

final class ChoiceParameter extends Parameter {
  const ChoiceParameter(super.name, this.choices);

  final List<Choice> choices;

  @override
  Object check(Object? value) => choices.any((c) => c.value == value)
      ? value!
      : throw InvalidInput(name, value, 'one of the offered choices');
}

/// Where to connect: host and port, or a serial device path (#3, #6).
final class EndpointParameter extends Parameter {
  const EndpointParameter(super.name);

  @override
  Object check(Object? value) => switch (value) {
    final String v when v.isNotEmpty => v,
    _ => throw InvalidInput(name, value, 'an endpoint'),
  };
}

final class InvalidInput implements Exception {
  const InvalidInput(this.parameter, this.value, this.expected);

  final String parameter;
  final Object? value;
  final String expected;

  /// Translation key of the parameter's shown name.
  String get label => translationKey('parameter', parameter);

  @override
  String toString() => 'InvalidInput: $parameter = $value, expected $expected';
}

/// How an input becomes the data bytes of a write.
enum Conversion {
  /// Percent 0–100 → 0–255, rounded down.
  percentToByte,

  /// Preset number 1–10 → slot index 0–9.
  presetIndex,

  /// true → FF, false → 00.
  onOff,

  /// The chosen value is the byte.
  byte;

  List<int> apply(Object value) => switch (this) {
    percentToByte => [(value as int) * 255 ~/ 100],
    presetIndex => [(value as int) - 1],
    onOff => [(value as bool) ? 0xFF : 0x00],
    byte => [value as int],
  };
}

/// Data bytes of a write step: fixed, or taken from an input.
sealed class StepData {
  const StepData();
}

final class FixedData extends StepData {
  const FixedData(this.bytes);

  final List<int> bytes;
}

final class InputData extends StepData {
  const InputData(this.parameter, this.conversion);

  final String parameter;
  final Conversion conversion;
}

/// One register access of a Device Command.
sealed class Step {
  const Step(this.target, this.register, {this.wait});

  final RegisterTarget target;
  final int register;

  /// Pause after the step.
  final Duration? wait;
}

final class ReadStep extends Step {
  const ReadStep(
    super.target,
    super.register, {
    required this.length,
    super.wait,
  });

  final int length;
}

final class WriteStep extends Step {
  const WriteStep(super.target, super.register, this.data, {super.wait});

  final StepData data;
}

/// A step with its inputs applied, ready for the codec.
typedef ResolvedStep = ({
  RegisterTarget target,
  RegisterAccess access,
  Duration? wait,
});

/// An action of the app described in the command catalog.
sealed class Command {
  const Command({
    required this.id,
    required this.priority,
    required this.level,
    required this.risk,
    this.parameters = const [],
  });

  final String id;

  /// Translation key of the shown name.
  String get label => translationKey('command', id);

  final Priority priority;

  /// From which Level the UI shows the Command.
  final Level level;
  final Risk risk;
  final List<Parameter> parameters;

  /// Checks [inputs] against [parameters]; throws [InvalidInput].
  Map<String, Object> checkInputs(Map<String, Object?> inputs) => {
    for (final parameter in parameters)
      parameter.name: parameter.check(inputs[parameter.name]),
  };
}

/// A Command sent to an LED Controller or to Receiving Cards.
final class DeviceCommand extends Command {
  const DeviceCommand({
    required super.id,
    required super.priority,
    required super.level,
    required super.risk,
    super.parameters,
    required this.steps,
    this.path = CommandPath.register,
    this.confirmed = false,
  });

  /// Sent in order; execution stops at the first error.
  final List<Step> steps;
  final CommandPath path;

  /// Whether the registers are confirmed on an LED Controller (#2, #49).
  final bool confirmed;

  /// Applies [inputs] to the steps; throws [InvalidInput].
  List<ResolvedStep> resolve(Map<String, Object?> inputs) {
    final checked = checkInputs(inputs);
    return [
      for (final step in steps)
        (
          target: step.target,
          wait: step.wait,
          access: switch (step) {
            ReadStep(:final register, :final length) => RegisterRead(
              register,
              length,
            ),
            WriteStep(:final register, data: FixedData(:final bytes)) =>
              RegisterWrite(register, bytes),
            WriteStep(
              :final register,
              data: InputData(:final parameter, :final conversion),
            ) =>
              RegisterWrite(register, conversion.apply(checked[parameter]!)),
          },
        ),
    ];
  }
}

/// What an App Command does inside the app.
enum AppAction {
  discoverLedControllers,
  connect,
  disconnect,
  chooseTransport,
  updateScreenLayout,
  changeLevel,
  arm,
  endLive,
  updateCabinetLibrary,
}

/// A Command that only acts inside the app.
final class AppCommand extends Command {
  const AppCommand({
    required super.id,
    required super.level,
    required this.action,
    super.parameters,
    super.risk = Risk.none,
  }) : super(priority: Priority.normal);

  final AppAction action;
}
