import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../routing/routes.dart';
import 'view_models/plan_view_model.dart';

/// Whether something new may be made right now. With the free days over
/// and no plan it may not: the plans open instead, and what is already
/// there stays to be read.
bool mayAdd(BuildContext context) {
  final plan = context.read<PlanViewModel?>();
  if (plan == null || !plan.isLocked) return true;
  context.push(Routes.plan);
  return false;
}
