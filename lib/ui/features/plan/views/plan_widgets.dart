import '../../../../l10n/app_localizations.dart';
import '../view_models/plan_view_model.dart';
import 'plan_palette.dart';

/// The name of [feature] and one line about it.
(String, String) featureTexts(AppLocalizations l10n, PlanFeature feature) =>
    switch (feature) {
      PlanFeature.block => (l10n.tourScroll, l10n.tourScrollBody),
      PlanFeature.day => (l10n.tourDay, l10n.tourDayBody),
      PlanFeature.money => (l10n.tourMoney, l10n.tourMoneyBody),
      PlanFeature.chat => (l10n.tourChat, l10n.tourChatBody),
    };

/// What went wrong with a purchase, in words.
String planMessageText(AppLocalizations l10n, PlanMessage message) =>
    switch (message) {
      PlanMessage.storeUnavailable => l10n.planStoreUnavailable,
      PlanMessage.failed => l10n.planFailed,
      PlanMessage.pending => l10n.planPending,
      PlanMessage.nothingToRestore => l10n.planRestoreNone,
    };
