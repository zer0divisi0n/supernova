/// Command catalog, logic and queue. Pure Dart: uses `riverpod`, but no
/// Flutter, no forui and no `flutter_riverpod` (#47).
library;

// Errors and Captures the UI shows; the app imports only core (#47).
export 'package:supernova_protocol/supernova_protocol.dart'
    show
        Capture,
        CaptureEntry,
        FrameError,
        FrameException,
        RequestRejected,
        Superseded,
        TransportClosed,
        TransportTimeout;

export 'src/level.dart';
export 'src/catalog.dart';
export 'src/command.dart';
export 'src/connection_state.dart';
export 'src/controller_model.dart';
export 'src/connection.dart';
export 'src/demo.dart';
export 'src/frames.dart';
export 'src/live.dart';
export 'src/log.dart';
export 'src/model.dart';
export 'src/registers.dart';
export 'src/screen_layout.dart';
export 'src/project_file.dart';
export 'src/project_store.dart';
export 'src/integrity.dart';
export 'src/secrets.dart';
export 'src/update_check.dart';
