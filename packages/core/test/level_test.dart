import 'package:riverpod/riverpod.dart';
import 'package:supernova_core/supernova_core.dart';
import 'package:test/test.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer.test());

  test('starts at Level Basic', () {
    expect(container.read(currentLevelProvider), Level.basic);
  });

  test('changes the Level', () {
    container.read(currentLevelProvider.notifier).change(Level.expert);

    expect(container.read(currentLevelProvider), Level.expert);
  });

  test('each Level includes the ones below', () {
    expect(Level.expert.includes(Level.advanced), isTrue);
    expect(Level.advanced.includes(Level.advanced), isTrue);
    expect(Level.basic.includes(Level.advanced), isFalse);
  });
}
