import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/kanso_dyes.dart';
import '../../domain/idea_card.dart';

/// Icon and dye for each ticket stage.
extension IdeaStageStyle on IdeaStage {
  IconData get icon => switch (this) {
    IdeaStage.seed => Icons.grain_rounded,
    IdeaStage.sprout => Icons.eco_outlined,
    IdeaStage.bloom => Icons.local_florist_outlined,
    IdeaStage.letGo => Icons.air_rounded,
  };

  /// Raw dye; pass it through `context.kanso.resolveAccent`.
  Color get dye => switch (this) {
    IdeaStage.seed => KansoDyes.teaGreen,
    IdeaStage.sprout => KansoDyes.indigo,
    IdeaStage.bloom => KansoDyes.blossom,
    IdeaStage.letGo => KansoDyes.nightBlue,
  };
}

/// Icon and dye for "where was your head?".
extension IdeaHeadspaceStyle on IdeaHeadspace {
  IconData get icon => switch (this) {
    IdeaHeadspace.none => Icons.place_outlined,
    IdeaHeadspace.walk => Icons.directions_walk_rounded,
    IdeaHeadspace.work => Icons.work_outline_rounded,
    IdeaHeadspace.commute => Icons.directions_bus_outlined,
    IdeaHeadspace.shower => Icons.shower_outlined,
    IdeaHeadspace.bed => Icons.bed_outlined,
  };

  Color get dye => switch (this) {
    IdeaHeadspace.none => KansoDyes.celadon,
    IdeaHeadspace.walk => KansoDyes.persimmon,
    IdeaHeadspace.work => KansoDyes.indigo,
    IdeaHeadspace.commute => KansoDyes.plum,
    IdeaHeadspace.shower => KansoDyes.celadon,
    IdeaHeadspace.bed => KansoDyes.nightBlue,
  };
}
