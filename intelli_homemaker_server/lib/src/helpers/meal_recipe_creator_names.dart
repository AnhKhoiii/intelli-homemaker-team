import 'package:intelli_homemaker_server/src/generated/protocol.dart';
import 'package:intelli_homemaker_server/src/helpers/user_profile_lookup.dart';
import 'package:serverpod/serverpod.dart';

/// Điền `creatorName` cho [recipes], tra tên một lần cho cả danh sách.
Future<List<MealRecipe>> attachCreatorNames(
  Session session,
  List<MealRecipe> recipes,
) async {
  final creatorIds = recipes.map((r) => r.creatorId).whereType<int>().toSet();
  if (creatorIds.isEmpty) return recipes;
  final infoByUser = await UserProfileLookupHelper.resolveByAppUserIds(
    session,
    creatorIds,
  );
  return [
    for (final r in recipes)
      if (r.creatorId != null && infoByUser[r.creatorId!]?.displayName != null)
        r.copyWith(creatorName: infoByUser[r.creatorId!]!.displayName)
      else
        r,
  ];
}
