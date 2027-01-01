import '../../../domain/entities/path_world.dart';
import 'garden_world.dart';
import 'sea_world.dart';
import 'stars_world.dart';
import 'summit_world.dart';
import 'valley_world.dart';
import 'world_scene.dart';

export 'world_scene.dart';

WorldScene sceneFor(PathWorld world) => switch (world) {
  PathWorld.valley => const ValleyWorld(),
  PathWorld.stars => const StarsWorld(),
  PathWorld.garden => const GardenWorld(),
  PathWorld.sea => const SeaWorld(),
  PathWorld.summit => const SummitWorld(),
};
