// Every Command of the app. Registers come from the official VX Pro docs or
// from NovaMac (MIT, see THIRD_PARTY_NOTICES.md); none is confirmed on an
// LED Controller yet (#2), so every DeviceCommand keeps `confirmed: false`.
import 'package:supernova_protocol/supernova_protocol.dart';

import 'command.dart';
import 'level.dart';
import 'registers.dart';

const _receivingCards = RegisterTarget.allReceivingCards;
const _ledController = RegisterTarget.ledController;

const catalog = <Command>[
  DeviceCommand(
    id: 'setBrightness',
    priority: Priority.realtime,
    level: Level.basic,
    risk: Risk.ram,
    parameters: [IntegerParameter('percent', min: 0, max: 100, unit: '%')],
    steps: [
      WriteStep(
        _receivingCards,
        brightnessRegister,
        InputData('percent', Conversion.percentToByte),
      ),
    ],
  ),
  DeviceCommand(
    id: 'loadPreset',
    priority: Priority.realtime,
    level: Level.basic,
    risk: Risk.ram,
    parameters: [IntegerParameter('number', min: 1, max: 10)],
    steps: [
      WriteStep(
        _ledController,
        presetRegister,
        InputData('number', Conversion.presetIndex),
      ),
    ],
  ),
  DeviceCommand(
    id: 'blackScreen',
    priority: Priority.realtime,
    level: Level.basic,
    risk: Risk.ram,
    parameters: [BoolParameter('on')],
    steps: [
      WriteStep(
        _receivingCards,
        blackScreenRegister,
        InputData('on', Conversion.onOff),
      ),
    ],
  ),
  DeviceCommand(
    id: 'freeze',
    priority: Priority.realtime,
    level: Level.basic,
    risk: Risk.ram,
    parameters: [BoolParameter('on')],
    steps: [
      WriteStep(
        _receivingCards,
        freezeRegister,
        InputData('on', Conversion.onOff),
      ),
    ],
  ),
  DeviceCommand(
    id: 'testPattern',
    priority: Priority.normal,
    level: Level.advanced,
    risk: Risk.ram,
    parameters: [
      ChoiceParameter('pattern', [
        (label: 'testPattern.red', value: 0x02),
        (label: 'testPattern.green', value: 0x03),
        (label: 'testPattern.blue', value: 0x04),
        (label: 'testPattern.white', value: 0x05),
        (label: 'testPattern.horizontal', value: 0x06),
        (label: 'testPattern.vertical', value: 0x07),
        (label: 'testPattern.diagonal', value: 0x08),
        (label: 'testPattern.grayscale', value: 0x09),
        (label: 'testPattern.ageing', value: 0x0A),
      ]),
    ],
    steps: [
      WriteStep(
        _receivingCards,
        testPatternRegister,
        InputData('pattern', Conversion.byte),
      ),
    ],
  ),
  // NovaMac's sequence back to the normal picture.
  DeviceCommand(
    id: 'endTestPattern',
    priority: Priority.normal,
    level: Level.advanced,
    risk: Risk.ram,
    steps: [
      WriteStep(_receivingCards, freezeRegister, FixedData([0x00])),
      WriteStep(_receivingCards, testPatternRegister, FixedData([0x01])),
      WriteStep(_receivingCards, testPatternRegister, FixedData([0x00])),
      WriteStep(_receivingCards, blackScreenRegister, FixedData([0x00])),
    ],
  ),
  DeviceCommand(
    id: 'readDeviceId',
    priority: Priority.normal,
    level: Level.basic,
    risk: Risk.read,
    steps: [ReadStep(_ledController, deviceIdRegister, length: 2)],
  ),
  // shortcut: saveReceivingCards (flash) waits for the complete sequence.
  AppCommand(
    id: 'discoverLedControllers',
    level: Level.basic,
    action: AppAction.discoverLedControllers,
  ),
  AppCommand(
    id: 'connect',
    level: Level.basic,
    action: AppAction.connect,
    parameters: [EndpointParameter('endpoint')],
  ),
  AppCommand(
    id: 'disconnect',
    level: Level.basic,
    action: AppAction.disconnect,
  ),
  AppCommand(
    id: 'chooseTransport',
    level: Level.advanced,
    action: AppAction.chooseTransport,
    parameters: [
      ChoiceParameter('transport', [
        (label: 'transport.tcp', value: 'tcp'),
        (label: 'transport.serial', value: 'serial'),
        (label: 'transport.web', value: 'web'),
      ]),
    ],
  ),
  AppCommand(
    id: 'updateScreenLayout',
    level: Level.basic,
    action: AppAction.updateScreenLayout,
    risk: Risk.read,
  ),
  AppCommand(
    id: 'changeLevel',
    level: Level.basic,
    action: AppAction.changeLevel,
    parameters: [
      ChoiceParameter('level', [
        (label: 'level.basic', value: Level.basic),
        (label: 'level.advanced', value: Level.advanced),
        (label: 'level.expert', value: Level.expert),
      ]),
    ],
  ),
  AppCommand(id: 'arm', level: Level.basic, action: AppAction.arm),
  AppCommand(id: 'endLive', level: Level.basic, action: AppAction.endLive),
  AppCommand(
    id: 'updateCabinetLibrary',
    level: Level.advanced,
    action: AppAction.updateCabinetLibrary,
  ),
];

/// The Device Command with [id]; throws if there is none.
DeviceCommand deviceCommand(String id) =>
    catalog.whereType<DeviceCommand>().firstWhere((c) => c.id == id);
