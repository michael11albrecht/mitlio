// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'mitlio';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get errorMessage => 'Give it another try in a moment.';

  @override
  String get errorNotFound =>
      'That no longer exists. Go back a step and reload.';

  @override
  String get errorConflict =>
      'That is not possible right now because something changed. Check the current state and try again.';

  @override
  String get errorLocked =>
      'That is already settled and can no longer be changed.';

  @override
  String get errorInvalidData =>
      'That input does not fit. Check it and try again.';

  @override
  String get errorStorage =>
      'That did not work. Check your device\'s free storage and try again.';

  @override
  String get shareFailed => 'Sharing did not work. Try again.';

  @override
  String get errorRateLimited =>
      'Too many requests. Try again in a few minutes.';

  @override
  String errorRateLimitedIn(int minutes) {
    return 'Too many requests. Try again in $minutes min.';
  }

  @override
  String get remoteErrorOffline =>
      'No connection. Your changes are saved and will go out as soon as you are online.';

  @override
  String get remoteErrorRateLimited =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String remoteErrorRateLimitedIn(int minutes) {
    return 'Too many attempts. Try again in $minutes min.';
  }

  @override
  String get remoteErrorInviteInvalid =>
      'This link is no longer valid. Ask for a new link.';

  @override
  String remoteErrorMemberAlreadyClaimed(String name) {
    return '$name is already connected to another phone. Pick a different person.';
  }

  @override
  String get remoteErrorMemberAlreadyClaimedNoName =>
      'This person is already connected to another phone. Pick a different person.';

  @override
  String remoteErrorAlreadyConnected(String name) {
    return 'You are already connected to this group as $name.';
  }

  @override
  String get remoteErrorAlreadyConnectedNoName =>
      'You are already connected to this group.';

  @override
  String get remoteErrorMemberGone =>
      'This person is no longer in the group. Pick a different one.';

  @override
  String get remoteErrorNotOwner =>
      'Only the person who created the group can do this.';

  @override
  String get remoteErrorNotMember =>
      'You are no longer in this group. Your data stays on this phone.';

  @override
  String get remoteErrorCannotRemoveSelf => 'You cannot remove yourself here.';

  @override
  String get remoteErrorVersionTooOld =>
      'This version can no longer share. Update mitlio.';

  @override
  String get remoteErrorServerDown =>
      'The server is not responding right now. We will try again shortly.';

  @override
  String remoteErrorRejected(String title) {
    return '“$title” could not be shared. It is only on this phone.';
  }

  @override
  String get remoteErrorRejectedNoTitle =>
      'This could not be shared. It is only on this phone.';

  @override
  String get remoteErrorPullFailed =>
      'New changes from the group could not be applied. Your own data is safe. Try again later or update mitlio.';

  @override
  String get errorSettingNotSaved =>
      'The setting could not be saved. Try again.';

  @override
  String get errorUndoFailed =>
      'Undo did not work. Check the current state and try again.';

  @override
  String get retry => 'Try again';

  @override
  String get keyboardDone => 'Done';

  @override
  String get amountInvalid => 'That is not a valid amount';

  @override
  String currencyName(String code) {
    String _temp0 = intl.Intl.selectLogic(
      code,
      {
        'EUR': 'euros',
        'USD': 'US dollars',
        'GBP': 'pounds',
        'CHF': 'Swiss francs',
        'other': '$code',
      },
    );
    return '$_temp0';
  }

  @override
  String moneySpoken(int whole, String currency) {
    final intl.NumberFormat wholeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String wholeString = wholeNumberFormat.format(whole);

    return '$wholeString $currency';
  }

  @override
  String moneySpokenWithFraction(int whole, String currency, String fraction) {
    final intl.NumberFormat wholeNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String wholeString = wholeNumberFormat.format(whole);

    return '$wholeString $currency $fraction';
  }

  @override
  String moneySpokenNegative(String amount) {
    return 'minus $amount';
  }

  @override
  String get undo => 'Undo';

  @override
  String get dismiss => 'Dismiss';

  @override
  String get hideSnackBar => 'Dismiss';

  @override
  String get groupNew => 'New group';

  @override
  String get groupCreate => 'Create group';

  @override
  String get groupEditTitle => 'Edit group';

  @override
  String get groupNameLabel => 'Name';

  @override
  String get groupNameHint => 'e.g. Weekend trip';

  @override
  String get groupNameRequired => 'Give the group a name';

  @override
  String get groupCurrencyLabel => 'Currency';

  @override
  String get groupCurrencyLocked =>
      'The currency can\'t be changed once there are expenses.';

  @override
  String get groupSave => 'Save';

  @override
  String get groupMenu => 'More';

  @override
  String get groupArchive => 'Archive group';

  @override
  String groupArchived(String name) {
    return '“$name” archived';
  }

  @override
  String groupsArchivedEntry(int count) {
    return 'Archived ($count)';
  }

  @override
  String get groupsArchivedTitle => 'Archived groups';

  @override
  String get groupRestore => 'Restore';

  @override
  String groupRestoreLabel(String name) {
    return 'Restore $name';
  }

  @override
  String groupRestored(String name) {
    return '“$name” restored';
  }

  @override
  String get membersEmptyTitle => 'Nobody here yet';

  @override
  String get membersEmptyMessage => 'Add the people you share with.';

  @override
  String get memberAddLabel => 'Add a name';

  @override
  String memberNameTaken(String name) {
    return '“$name” is already in this group. Pick another name.';
  }

  @override
  String get memberAdd => 'Add';

  @override
  String get memberNameLabel => 'Name';

  @override
  String get memberRenameSave => 'Save name';

  @override
  String memberRemove(String name) {
    return 'Remove $name';
  }

  @override
  String memberRemoved(String name) {
    return '“$name” removed';
  }

  @override
  String get memberOrderHint =>
      'Drag to reorder. When a split leaves spare cents, people higher up pay the extra cent first.';

  @override
  String memberInUse(String name) {
    return '$name has expenses or payments, so they stay in the group.';
  }

  @override
  String get memberDisconnect => 'Disconnect';

  @override
  String memberDisconnectFor(String name) {
    return 'Disconnect, $name';
  }

  @override
  String memberDisconnected(String name) {
    return '$name is no longer connected';
  }

  @override
  String memberDisconnectOffline(String name) {
    return 'No connection. Nothing changed: $name stays connected. Try again once you are online.';
  }

  @override
  String memberDisconnectServerDown(String name) {
    return 'The server is not answering right now. Nothing changed: $name stays connected. Try again in a few minutes.';
  }

  @override
  String get memberDisconnectNothingChanged => 'Nothing changed.';

  @override
  String get memberThatsMe => 'That\'s me';

  @override
  String memberThatsMeFor(String name) {
    return 'That\'s me, $name';
  }

  @override
  String get paymentSectionTitle => 'Payment details';

  @override
  String paymentOpen(String name) {
    return 'Payment details of $name';
  }

  @override
  String get paymentPaypalLabel => 'PayPal.Me name';

  @override
  String get paymentIbanLabel => 'IBAN';

  @override
  String get paymentBicLabel => 'BIC (optional)';

  @override
  String get paymentAccountNameLabel => 'Account holder';

  @override
  String get paymentPrivacyHint =>
      'IBAN, BIC and account holder stay on this device only.';

  @override
  String get paymentSave => 'Save';

  @override
  String get paymentErrorPaypal => 'That is not a valid PayPal.Me name.';

  @override
  String get paymentErrorIban => 'That is not a valid IBAN.';

  @override
  String get paymentErrorIbanChecksum =>
      'The IBAN check digits do not match. A typo?';

  @override
  String get paymentErrorIbanMissing => 'We need an IBAN first.';

  @override
  String get paymentErrorBic => 'That is not a valid BIC.';

  @override
  String get paymentErrorAccountName =>
      'The name can be 70 characters at most.';

  @override
  String get paymentLinkCopied => 'Link copied';

  @override
  String get balancesTitle => 'Balances';

  @override
  String get balancesOpen => 'Who gets what';

  @override
  String balanceGets(String name) {
    return '$name gets';
  }

  @override
  String balanceOwes(String name) {
    return '$name owes';
  }

  @override
  String balanceEven(String name) {
    return '$name is all square';
  }

  @override
  String get balancesSettledTitle => 'All square';

  @override
  String get balancesSettledMessage => 'Nobody owes anybody anything.';

  @override
  String balancesOpenRides(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open rides',
      one: '1 open ride',
    );
    return 'incl. $_temp0 ($amount)';
  }

  @override
  String get balancesEmptyTitle => 'Nothing to settle yet';

  @override
  String get balancesEmptyMessage =>
      'Once there are expenses, you will see here who owes whom.';

  @override
  String get balancesTransfersTitle => 'Who pays whom';

  @override
  String get balancesModeSimplified => 'Simple';

  @override
  String get balancesModeDirect => 'Direct';

  @override
  String get balancesModeSimplifiedHint => 'As few payments as possible.';

  @override
  String get balancesModeDirectHint =>
      'Every debt on its own, between the people involved.';

  @override
  String balancesTransfer(String from, String to) {
    return '$from pays $to';
  }

  @override
  String get statsMenu => 'Statistics';

  @override
  String get statsTitle => 'Statistics';

  @override
  String get statsPeriodLabel => 'Period';

  @override
  String get statsPeriodMonth => 'Month';

  @override
  String get statsPeriod3Months => '3 months';

  @override
  String get statsPeriodYear => 'Year';

  @override
  String get statsPeriodAll => 'All';

  @override
  String get statsHeadlineMonth => 'This month';

  @override
  String get statsHeadline3Months => 'Last 3 months';

  @override
  String get statsHeadlineYear => 'This year';

  @override
  String get statsHeadlineAll => 'In total';

  @override
  String statsTopCategory(String category, int percent) {
    return 'mostly $category ($percent %)';
  }

  @override
  String statsExpenseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String get statsEmptyTitle => 'Nothing in this period';

  @override
  String get statsEmptyMessage => 'Pick another period or add an expense.';

  @override
  String get statsByCategory => 'By category';

  @override
  String get statsCategoryNone => 'No category';

  @override
  String statsPercent(int percent) {
    return '$percent %';
  }

  @override
  String statsCategorySpoken(String category, String amount, int percent) {
    return '$category: $amount, $percent percent';
  }

  @override
  String get statsByMember => 'By person';

  @override
  String get statsPaid => 'Paid';

  @override
  String get statsConsumed => 'Consumed';

  @override
  String statsMemberSpoken(String name, String paid, String consumed) {
    return '$name: paid $paid, consumed $consumed';
  }

  @override
  String get statsOverTime => 'Last 6 months';

  @override
  String statsMonthSpoken(String month, String amount) {
    return '$month: $amount';
  }

  @override
  String get statsRides => 'Rides';

  @override
  String statsKm(String km) {
    return '$km km';
  }

  @override
  String statsRideSpoken(String month, String km, String amount) {
    return '$month: $km kilometres, $amount';
  }

  @override
  String get tabMembers => 'Members';

  @override
  String get tabExpenses => 'Expenses';

  @override
  String get expensesEmptyTitle => 'No expenses yet';

  @override
  String get expensesEmptyMessage => 'Add the first one.';

  @override
  String get expenseAdd => 'Add expense';

  @override
  String get expensesNoMembersMessage =>
      'First add the people who share costs.';

  @override
  String get expensesNoMembersAction => 'Add members';

  @override
  String get expenseToday => 'Today';

  @override
  String get expenseYesterday => 'Yesterday';

  @override
  String expensePaidBy(String name) {
    return '$name paid';
  }

  @override
  String expensePaidByMore(String name, int count) {
    return '$name +$count paid';
  }

  @override
  String expenseDeleted(String title) {
    return '“$title” deleted';
  }

  @override
  String get expenseDelete => 'Delete';

  @override
  String get expenseFilterPerson => 'Person';

  @override
  String get expenseFilterCategory => 'Category';

  @override
  String get expenseFilterAll => 'All';

  @override
  String get expenseFilterEmptyTitle => 'Nothing found';

  @override
  String get expenseFilterReset => 'Reset filters';

  @override
  String get expenseCategoryFood => 'Food & drinks';

  @override
  String get expenseCategoryStay => 'Accommodation';

  @override
  String get expenseCategoryTransport => 'Transport';

  @override
  String get expenseCategoryFun => 'Leisure';

  @override
  String get expenseCategoryOther => 'Other';

  @override
  String get expenseHistory => 'History';

  @override
  String get expenseHistoryEmpty => 'No changes yet';

  @override
  String get expenseHistoryRestore => 'Restore this version';

  @override
  String get expenseHistoryRestored => 'Version restored';

  @override
  String get expenseHistoryNoVisibleChange => 'No visible change';

  @override
  String expenseHistoryByAuthor(String when, String name) {
    return '$when · $name';
  }

  @override
  String expenseHistoryTitle(String from, String to) {
    return 'Title “$from” → “$to”';
  }

  @override
  String expenseHistoryAmount(String from, String to) {
    return 'Amount $from → $to';
  }

  @override
  String expenseHistoryRate(String from, String to) {
    return 'Rate $from → $to';
  }

  @override
  String expenseHistoryDate(String from, String to) {
    return 'Date $from → $to';
  }

  @override
  String expenseHistoryCategory(String from, String to) {
    return 'Category $from → $to';
  }

  @override
  String expenseHistorySplit(String from, String to) {
    return 'Split $from → $to';
  }

  @override
  String get expenseHistoryTrip => 'Trip details changed';

  @override
  String expenseHistoryPayerAdded(String name) {
    return '$name now paid too';
  }

  @override
  String expenseHistoryPayerRemoved(String name) {
    return '$name no longer paid';
  }

  @override
  String expenseHistoryPaid(String name, String from, String to) {
    return '$name paid $to instead of $from';
  }

  @override
  String expenseHistoryParticipantAdded(String name) {
    return '$name now takes part';
  }

  @override
  String expenseHistoryParticipantRemoved(String name) {
    return '$name no longer takes part';
  }

  @override
  String expenseHistoryShare(String name, String from, String to) {
    return '$name’s share: $from → $to';
  }

  @override
  String get expenseHistoryUnknownMember => 'Unknown';

  @override
  String get expenseFormNew => 'New expense';

  @override
  String get expenseFormEdit => 'Edit expense';

  @override
  String get expenseAmountLabel => 'Amount';

  @override
  String get expenseTitleLabel => 'What for?';

  @override
  String get expenseTitleHint => 'e.g. Pizza';

  @override
  String get expenseDateChange => 'Change date';

  @override
  String get expensePayerSection => 'Who paid?';

  @override
  String get expensePayerMulti => 'Several people paid';

  @override
  String get expensePayerSingle => 'Only one person paid';

  @override
  String get expenseSplitSection => 'Split';

  @override
  String get expenseSplitEqual => 'Equal';

  @override
  String get expenseSplitShares => 'Shares';

  @override
  String get expenseSplitPercent => 'Percent';

  @override
  String get expenseSplitExact => 'Exact';

  @override
  String get expenseCategorySection => 'Category (optional)';

  @override
  String get expenseSave => 'Save';

  @override
  String get expenseErrorTitle => 'Give the expense a title';

  @override
  String get expenseErrorAmount => 'Enter an amount';

  @override
  String get expenseErrorNoParticipants => 'Pick at least one person';

  @override
  String get expenseErrorNoPayer => 'Pick who paid';

  @override
  String get expenseErrorGeneric => 'That doesn\'t add up yet';

  @override
  String expenseLeftOver(String amount) {
    return '$amount left to assign';
  }

  @override
  String expenseOver(String amount) {
    return '$amount too much';
  }

  @override
  String expensePercentSum(String sum) {
    return 'Total $sum, it must be 100 %';
  }

  @override
  String expenseSharesFewer(String name) {
    return 'Fewer shares for $name';
  }

  @override
  String expenseSharesMore(String name) {
    return 'More shares for $name';
  }

  @override
  String get expenseExcluded => 'Not included';

  @override
  String get expenseCurrencyLabel => 'Currency';

  @override
  String get expenseRateLabel => 'Rate';

  @override
  String get expenseErrorRate => 'Enter the exchange rate';

  @override
  String get rateInvalid => 'That is not a valid rate';

  @override
  String expenseRateSuggestion(
    String from,
    String rate,
    String symbol,
    String date,
  ) {
    return '1 $from = $rate $symbol · ECB, $date';
  }

  @override
  String get expenseRateUse => 'Use';

  @override
  String expenseConverted(String amount) {
    return '= $amount (group currency)';
  }

  @override
  String get tripAdd => 'Add a trip';

  @override
  String get tripFormTitle => 'Trip';

  @override
  String get tripDefaultTitle => 'Trip';

  @override
  String get tripResultCaption => 'Everyone pays';

  @override
  String get tripResultCaptionRounded => 'Everyone pays about';

  @override
  String tripResultDriverGets(String name, String amount) {
    return '$name gets $amount';
  }

  @override
  String get tripHintFuel =>
      'Enter distance, consumption and price. You see the result right away.';

  @override
  String get tripHintKmRate =>
      'Enter distance and km rate. You see the result right away.';

  @override
  String get tripNoParticipants => 'Pick at least one person who rides along.';

  @override
  String get tripTooLarge =>
      'That is too large to calculate. Check the numbers.';

  @override
  String get tripNumberInvalid => 'That is not a valid number';

  @override
  String tripTooFar(String max) {
    return 'That is further than you can drive in one trip. Max $max km.';
  }

  @override
  String tripTooHigh(String max) {
    return 'That seems too high. Max $max.';
  }

  @override
  String get tripDistanceLabel => 'Distance (one way)';

  @override
  String get tripUnitKm => 'km';

  @override
  String get tripRoundTrip => 'Round trip';

  @override
  String get tripEnergyFuel => 'Petrol / diesel';

  @override
  String get tripEnergyElectric => 'Electric';

  @override
  String get tripConsumptionLabel => 'Consumption';

  @override
  String get tripUnitLitersPer100 => 'l/100 km';

  @override
  String get tripUnitKwhPer100 => 'kWh/100 km';

  @override
  String get tripPriceFuelLabel => 'Price per litre';

  @override
  String get tripPriceElectricLabel => 'Price per kWh';

  @override
  String tripUnitPerLiter(String symbol) {
    return '$symbol/l';
  }

  @override
  String tripUnitPerKwh(String symbol) {
    return '$symbol/kWh';
  }

  @override
  String tripUnitPerKm(String symbol) {
    return '$symbol/km';
  }

  @override
  String get tripWearLabel => 'Wear and tear (optional)';

  @override
  String get tripKmRateToggle => 'Flat rate per km';

  @override
  String get tripKmRateHint => 'Replaces fuel and wear';

  @override
  String get tripKmRateLabel => 'Rate per km';

  @override
  String get tripTollsLabel => 'Tolls (optional)';

  @override
  String get tripFerryLabel => 'Ferry (optional)';

  @override
  String get tripDriverLabel => 'Who drives?';

  @override
  String get tripPassengersLabel => 'Who rides along?';

  @override
  String get tripDriverPays => 'Driver pays too';

  @override
  String get tripTitleLabel => 'Where to? (optional)';

  @override
  String get tripSave => 'Save trip';

  @override
  String get tripSaved => 'Trip saved';

  @override
  String get tripBreakdown => 'Details';

  @override
  String get tripBreakdownFuel => 'Fuel';

  @override
  String get tripBreakdownElectric => 'Electricity';

  @override
  String get tripBreakdownWear => 'Wear and tear';

  @override
  String get tripBreakdownKmRate => 'Flat rate per km';

  @override
  String get tripBreakdownTolls => 'Tolls';

  @override
  String get tripBreakdownFerry => 'Ferry';

  @override
  String get tripBreakdownTotal => 'Total';

  @override
  String get tripBreakdownPerPerson => 'Per person';

  @override
  String get tabRides => 'Rides';

  @override
  String get ridesEmptyTitle => 'No route yet';

  @override
  String get ridesEmptyMessage =>
      'Add your car and your route, then two taps log a ride.';

  @override
  String get ridesEmptyActionVehicle => 'Add car and route';

  @override
  String get ridesEmptyActionTemplate => 'Add a route';

  @override
  String get ridesNoMembersMessage => 'Add the people who ride along first.';

  @override
  String get ridesSettings => 'Cars and routes';

  @override
  String get quickLogTitleToday => 'Drove today';

  @override
  String quickLogTitleDate(String date) {
    return 'Drove on $date';
  }

  @override
  String get quickLogPickRoute => 'Pick your route.';

  @override
  String get quickLogDriver => 'Who drives?';

  @override
  String get quickLogPassengers => 'Who rides along?';

  @override
  String get quickLogSave => 'Save';

  @override
  String get quickLogAnother => 'Another ride';

  @override
  String quickLogDone(String name) {
    return '$name drove';
  }

  @override
  String quickLogPrice(String price, String unit) {
    return 'Fuel $price per $unit';
  }

  @override
  String quickLogPriceLabel(String unit) {
    return 'Price per $unit';
  }

  @override
  String get quickLogPriceSet => 'Apply';

  @override
  String get quickLogBackToToday => 'Back to today';

  @override
  String get ridesUnitLitre => 'l';

  @override
  String get ridesUnitKwh => 'kWh';

  @override
  String ridesDistanceOneWay(String km) {
    return '$km km';
  }

  @override
  String ridesDistanceRoundTrip(String km) {
    return '2 × $km km';
  }

  @override
  String ridesRouteLine(String name, String distance) {
    return '$name · $distance';
  }

  @override
  String ridesOwes(String name, String amount) {
    return '$name pays $amount';
  }

  @override
  String get ridesNobodyOwes => 'No passengers, nothing to split';

  @override
  String ridesSaved(String summary) {
    return 'Saved · $summary';
  }

  @override
  String get ridesRideDeleted => 'Ride deleted';

  @override
  String get ridesLocked => 'Settled, locked';

  @override
  String get ridesMonthPrev => 'Previous month';

  @override
  String get ridesMonthNext => 'Next month';

  @override
  String get ridesMonthEmpty => 'No ride this month yet';

  @override
  String ridesDayDrivers(int count, String date, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date, $names drove',
      one: '$date, $names drove',
    );
    return '$_temp0';
  }

  @override
  String get ridesDayNoRides => 'No ride on this day';

  @override
  String get ridesDayLog => 'Log a ride for this day';

  @override
  String ridesRideTitle(String name, String distance) {
    return '$name drove · $distance';
  }

  @override
  String ridesRidePassengers(String names) {
    return 'with $names';
  }

  @override
  String get ridesRideDelete => 'Delete ride';

  @override
  String get ridesSettingsTitle => 'Cars and routes';

  @override
  String get ridesVehicles => 'Cars';

  @override
  String get ridesTemplates => 'Routes';

  @override
  String get ridesVehiclesEmpty => 'No car yet';

  @override
  String get ridesTemplatesEmpty => 'No route yet';

  @override
  String get ridesVehicleAdd => 'Add a car';

  @override
  String get ridesTemplateAdd => 'Add a route';

  @override
  String ridesVehicleDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String ridesTemplateDeleted(String name) {
    return '“$name” deleted';
  }

  @override
  String get ridesVehicleInUse => 'A route still uses this car.';

  @override
  String ridesVehicleLine(String fuel, String consumption, String unit) {
    return '$fuel · $consumption $unit/100 km';
  }

  @override
  String get ridesDelete => 'Delete';

  @override
  String get fuelPetrol => 'Petrol';

  @override
  String get fuelDiesel => 'Diesel';

  @override
  String get fuelElectric => 'Electric';

  @override
  String get fuelOther => 'Other';

  @override
  String get vehicleFormNew => 'New car';

  @override
  String get vehicleFormEdit => 'Edit car';

  @override
  String get vehicleNameLabel => 'Name';

  @override
  String get vehicleNameHint => 'e.g. Golf';

  @override
  String get vehicleFuelSection => 'Fuel';

  @override
  String get vehicleConsumptionLitre => 'Consumption (l/100 km)';

  @override
  String get vehicleConsumptionKwh => 'Consumption (kWh/100 km)';

  @override
  String get vehicleWearLabel => 'Wear per km (optional)';

  @override
  String get vehicleKmRateLabel => 'Rate per km (optional)';

  @override
  String get vehicleKmRateHelper =>
      'With a rate, the amount per km replaces fuel and wear.';

  @override
  String get vehicleErrorName => 'Enter a name';

  @override
  String get vehicleErrorConsumption => 'Enter the consumption';

  @override
  String get vehicleSave => 'Save';

  @override
  String vehicleCatalogEngine(String litres) {
    return '$litres l';
  }

  @override
  String vehicleCatalogPower(int kw) {
    return '$kw kW';
  }

  @override
  String vehicleCatalogHybrid(String fuel) {
    return '$fuel hybrid';
  }

  @override
  String vehicleCatalogConsumptionLitre(String value) {
    return '$value l/100 km';
  }

  @override
  String vehicleCatalogConsumptionKwh(String value) {
    return '$value kWh/100 km';
  }

  @override
  String get vehicleCatalogSuggestions => 'Vehicle suggestions';

  @override
  String get vehicleCatalogSource => 'Data: EEA, CC BY 4.0';

  @override
  String get vehicleCatalogNoMatch =>
      'Not listed? Enter the consumption yourself, e.g. from your trip computer.';

  @override
  String get vehicleCatalogUnavailable =>
      'The vehicle list could not be loaded. Enter the consumption yourself, e.g. from your trip computer.';

  @override
  String get vehicleCatalogWltpNote =>
      'Manufacturer figure (WLTP). In daily use you usually consume about 20 % more.';

  @override
  String get vehicleCatalogWltpNoteElectric =>
      'Manufacturer figure (WLTP). In daily use you usually need somewhat more.';

  @override
  String get vehicleCatalogRealisticNote =>
      'Estimated everyday value: manufacturer figure (WLTP) plus about 20 %. This is an estimate, not an official value.';

  @override
  String vehicleCatalogUseRealistic(String value) {
    return 'Use the realistic value: $value l/100 km';
  }

  @override
  String vehicleCatalogPicked(String name) {
    return '\"$name\" applied. Your consumption was replaced.';
  }

  @override
  String get templateFormNew => 'New route';

  @override
  String get templateFormEdit => 'Edit route';

  @override
  String get templateNameLabel => 'Name';

  @override
  String get templateNameHint => 'e.g. Work';

  @override
  String get templateDistanceLabel => 'One-way distance (km)';

  @override
  String get templateRoundTrip => 'Round trip';

  @override
  String get templateVehicleSection => 'Car';

  @override
  String get templateDriverSection => 'Driver';

  @override
  String get templateDriverNone => 'Alternates';

  @override
  String get templatePassengersSection => 'Rides along';

  @override
  String get templateTollsLabel => 'Tolls (optional)';

  @override
  String get commuteNameTitle => 'What is the route called?';

  @override
  String get commuteRouteTitle => 'How far is it?';

  @override
  String get commuteVehicleTitle => 'Which car?';

  @override
  String get commutePeopleTitle => 'Who drives, who rides along?';

  @override
  String get commuteTollsTitle => 'Are there tolls?';

  @override
  String commuteFinishTitle(String name) {
    return 'Your route “$name”';
  }

  @override
  String commuteSummaryRoundTrip(String km) {
    return '$km km, there and back';
  }

  @override
  String commuteSummaryOneWay(String km) {
    return '$km km, one way';
  }

  @override
  String commuteSummaryVehicle(String name) {
    return 'Car: $name';
  }

  @override
  String commuteSummaryDriver(String name) {
    return 'Usually drives: $name';
  }

  @override
  String commuteSummaryPassengers(String names) {
    return 'Rides along: $names';
  }

  @override
  String commuteSummaryTolls(String amount) {
    return 'Tolls: $amount';
  }

  @override
  String get commuteSave => 'Save route';

  @override
  String get templateErrorName => 'Enter a name';

  @override
  String get templateErrorDistance => 'Enter the distance';

  @override
  String get templateNoVehicle => 'Add a car first.';

  @override
  String get templateNoVehicleAction => 'Add a car';

  @override
  String get templateSave => 'Save';

  @override
  String ridesSettleCardTitle(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rides',
      one: '1 ride',
    );
    return 'Settle $month · $_temp0';
  }

  @override
  String get ridesSettleCardAction => 'Review';

  @override
  String get ridesSettleMenu => 'Settle month';

  @override
  String get ridesMonthMenu => 'Month menu';

  @override
  String get ridesSettleNothing =>
      'This month is already settled or has no rides.';

  @override
  String ridesSettleTitle(String month) {
    return 'Settle $month';
  }

  @override
  String ridesSettleDriverLine(String name, String amount, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rides',
      one: '1 ride',
    );
    return '$name gets $amount for $_temp0';
  }

  @override
  String get ridesSettleNote =>
      'The rides already count in the balances. Settling locks them and creates one expense per driver. You can undo it right away.';

  @override
  String get ridesSettleAction => 'Settle';

  @override
  String monthSettleRidesTitle(String month) {
    return 'What happened in $month';
  }

  @override
  String get monthSettleAmountsTitle => 'Who gets what?';

  @override
  String monthSettleSummaryRides(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rides get locked',
      one: '1 ride gets locked',
    );
    return '$_temp0';
  }

  @override
  String monthSettleSummaryExpenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It becomes $count expenses',
      one: 'It becomes 1 expense',
    );
    return '$_temp0';
  }

  @override
  String ridesSettleDone(String month) {
    return '$month settled';
  }

  @override
  String ridesSettleExpenseTitle(String period, String name) {
    return 'Rides $period · $name';
  }

  @override
  String get ridesFairnessTitle => 'Fairness';

  @override
  String ridesFairnessNext(String name) {
    return 'Up next: $name';
  }

  @override
  String ridesFairnessKm(String driven, String ridden) {
    return '$driven km driven · $ridden km ridden';
  }

  @override
  String get ridesDriversTitle => 'Who drives?';

  @override
  String get ridesDriversHelp => 'Only drivers are suggested as next.';

  @override
  String get ridesDriverSwitch => 'Drives';

  @override
  String ridesDriverNowDrives(String name) {
    return '$name is suggested again';
  }

  @override
  String ridesDriverNotSuggested(String name) {
    return '$name is no longer suggested';
  }

  @override
  String get ridesFairnessNotDriving => 'Doesn\'t drive · not suggested';

  @override
  String get ridesFairnessChangeDrivers => 'Change drivers';

  @override
  String get ridesFairnessHow => 'How is this calculated?';

  @override
  String get ridesFairnessHowText =>
      'The person who has driven the least is suggested: km driven minus km ridden since the last settlement. On a tie, whoever drove longest ago is next. Only members marked as drivers are suggested.';

  @override
  String ridesDriverPromptTitle(String name) {
    return 'Doesn\'t $name drive?';
  }

  @override
  String ridesDriverPromptBody(String name, int n) {
    return '$name rode along on $n rides but has never driven. As a non-driver, $name is no longer suggested as next.';
  }

  @override
  String get ridesDriverPromptMark => 'Mark as non-driver';

  @override
  String ridesDriverPromptKeep(String name) {
    return '$name drives too';
  }

  @override
  String get ridesDriverPromptManage => 'Manage drivers';

  @override
  String get settleOpen => 'Settle up';

  @override
  String get settleTitle => 'Settle up';

  @override
  String get settleOpenTitle => 'Still to pay';

  @override
  String settleTransfer(String from, String to) {
    return '$from → $to';
  }

  @override
  String get settleSettledTitle => 'All square';

  @override
  String get settleSettledMessage => 'Nobody has anything left to pay.';

  @override
  String get settleHistoryTitle => 'Settlements';

  @override
  String get settleHistoryEmpty =>
      'Nothing paid yet. Once someone pays, you will see it here.';

  @override
  String get settleHistoryDelete => 'Delete settlement';

  @override
  String get settleHistoryDeleted => 'Settlement deleted';

  @override
  String get settleShare => 'Share summary';

  @override
  String settlePaidDone(String from, String to) {
    return '$from → $to marked as paid';
  }

  @override
  String get settleAmountLabel => 'Amount';

  @override
  String settleAmountTooHigh(String amount) {
    return 'That is more than the $amount still open.';
  }

  @override
  String get settlePartialHint => 'Partial payment: the rest stays open.';

  @override
  String get settlePayPal => 'Pay with PayPal';

  @override
  String get settleBankTitle => 'Bank transfer';

  @override
  String get settleQrHint => 'Scan with your banking app';

  @override
  String settleQrLabel(String name) {
    return 'QR code for the bank transfer to $name';
  }

  @override
  String get settleCopyIban => 'Copy IBAN';

  @override
  String get settleIbanCopied => 'IBAN copied';

  @override
  String settleNoDetails(String name) {
    return '$name has no payment details yet — mark as paid anyway?';
  }

  @override
  String get settleMarkPaid => 'Mark as paid';

  @override
  String get settleActionFailed => 'That did not work. Please try again.';

  @override
  String get exportMenu => 'Export';

  @override
  String get exportTitle => 'Export';

  @override
  String get exportCsv => 'Spreadsheet (CSV)';

  @override
  String get exportCsvHint => 'All expenses and balances';

  @override
  String get exportPdf => 'Settlement report (PDF)';

  @override
  String get exportPdfHint => 'Who pays whom, with the expense list';

  @override
  String get exportFailed => 'That did not work. Please try again.';

  @override
  String get exportColDate => 'Date';

  @override
  String get exportColTitle => 'Title';

  @override
  String get exportColCategory => 'Category';

  @override
  String get exportColAmount => 'Amount';

  @override
  String get exportColCurrency => 'Currency';

  @override
  String get exportColPaidBy => 'Paid by';

  @override
  String get exportColMember => 'Person';

  @override
  String get exportColBalance => 'Balance';

  @override
  String get exportColPaid => 'Paid';

  @override
  String get exportColShare => 'Share';

  @override
  String get exportBalances => 'Balances';

  @override
  String get exportReportTitle => 'Settlement report';

  @override
  String exportPeriod(String from, String to) {
    return 'Period: $from – $to';
  }

  @override
  String get exportPeriodNone => 'No expenses yet';

  @override
  String get exportMembers => 'People';

  @override
  String get exportTotals => 'Totals per person';

  @override
  String get exportTransfers => 'Settle up';

  @override
  String get exportAllSettled => 'All settled';

  @override
  String get exportExpenses => 'Expenses';

  @override
  String exportPaypal(String handle) {
    return 'PayPal: $handle';
  }

  @override
  String exportIbanHint(String hint) {
    return 'IBAN $hint';
  }

  @override
  String get exportCategoryFood => 'Food';

  @override
  String get exportCategoryStay => 'Stay';

  @override
  String get exportCategoryTransport => 'Transport';

  @override
  String get exportCategoryFun => 'Fun';

  @override
  String get exportCategoryOther => 'Other';

  @override
  String get onboardingTitle => 'Welcome to mitlio';

  @override
  String get onboardingValue =>
      'Split ride costs and expenses fairly — no sign-up, no ads.';

  @override
  String get onboardingCommute => 'Start a carpool';

  @override
  String get onboardingCommuteHint =>
      'Set up the car and route once, then 2 taps per ride.';

  @override
  String get onboardingCommuteGroupName => 'Carpool';

  @override
  String get onboardingGroup => 'Create a group for expenses';

  @override
  String get onboardingGroupHint =>
      'For trips, your flat or a night out together.';

  @override
  String get firstGroupNameTitle => 'What is your group called?';

  @override
  String get firstGroupPeopleTitle => 'Who is in?';

  @override
  String get firstGroupPeopleLabel => 'Name';

  @override
  String get firstGroupPeopleAdd => 'Add';

  @override
  String get firstGroupPeopleHint =>
      'Add the others. You can add more at any time.';

  @override
  String firstGroupPeopleRemove(String name) {
    return 'Remove $name';
  }

  @override
  String get firstGroupCurrencyTitle => 'Which currency?';

  @override
  String firstGroupFinishTitle(String name) {
    return '“$name” is ready';
  }

  @override
  String firstGroupSummaryPeople(String people) {
    return 'In: $people';
  }

  @override
  String get firstGroupSummaryAlone => 'Just you for now';

  @override
  String firstGroupSummaryCurrency(String currency) {
    return 'Currency: $currency';
  }

  @override
  String get firstGroupCreate => 'Let’s go';

  @override
  String get onboardingTripOnly => 'Just calculate one trip';

  @override
  String tripSeatName(int number) {
    return 'Person $number';
  }

  @override
  String get tripShare => 'Share result';

  @override
  String tripShareText(
    String distance,
    String total,
    String amount,
    String name,
  ) {
    return 'Trip $distance km: $total total\nEach pays $amount to $name';
  }

  @override
  String get balancesEmptyAction => 'Add an expense';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get privacySection => 'Privacy';

  @override
  String get privacySummary =>
      'Your data stays on this device. The app only asks our server for fuel prices and exchange rates; your location only if you tap \"Near me\". Crash reports are off until you turn them on.';

  @override
  String get privacyPolicyEntry => 'Privacy policy';

  @override
  String get imprintEntry => 'Imprint';

  @override
  String get crashReportsLabel => 'Send crash reports';

  @override
  String get crashReportsHint =>
      'Only on a crash: technical error data without names, amounts, notes or IBAN. Off by default.';

  @override
  String get crashReportsUnavailable => 'Not available in this version.';

  @override
  String get deleteMyDataEntry => 'Delete all my data';

  @override
  String get deleteMyDataEntryHint =>
      'Remove groups, expenses and rides from this device';

  @override
  String get licensesEntry => 'Sources and licences';

  @override
  String get licensesEntryHint => 'Data and fonts mitlio uses';

  @override
  String get creditLead => 'Made with';

  @override
  String get creditMid => 'by';

  @override
  String get creditName => 'Michael Albrecht';

  @override
  String get creditOpenFailed =>
      'The link could not be opened. We copied it, so you can paste it into your browser.';

  @override
  String get supportEntry => 'Support mitlio';

  @override
  String get supportEntryHint => 'A voluntary tip if you like mitlio';

  @override
  String get supportPromptText =>
      'Like mitlio? You can support its development, entirely optional.';

  @override
  String get supportPromptAction => 'Support';

  @override
  String get supportPromptNever => 'Don\'t show again';

  @override
  String get supportSheetTitle => 'Support mitlio';

  @override
  String get supportSheetIntro =>
      'mitlio has no ads and no tracking. A tip helps pay for running it. It is voluntary and has nothing to do with your settlements.';

  @override
  String supportTipLabel(String size) {
    String _temp0 = intl.Intl.selectLogic(
      size,
      {
        'small': 'Small tip',
        'medium': 'Medium tip',
        'large': 'Large tip',
        'other': 'Tip',
      },
    );
    return '$_temp0';
  }

  @override
  String get supportThanksTitle => 'Thank you!';

  @override
  String get supportThanksBody => 'Your tip helps keep mitlio running.';

  @override
  String get supportClose => 'Close';

  @override
  String get supportErrorStore =>
      'The store cannot be reached right now. Check your connection and try again in a few minutes.';

  @override
  String get supportErrorProducts =>
      'The tips are not available in the store right now. Try again later.';

  @override
  String get supportErrorPurchase =>
      'The tip did not go through. Check your connection and try again in a few minutes.';

  @override
  String get licensesTitle => 'Sources and licences';

  @override
  String get licensesEeaTitle => 'Vehicle list';

  @override
  String get licensesEea =>
      'Data: European Environment Agency (EEA), monitoring of CO2 emissions from new passenger cars (Regulation (EU) 2019/631), CC BY 4.0. The values are manufacturer figures (WLTP). mitlio only summarised them and did not change them.';

  @override
  String get licensesFontTitle => 'PDF font';

  @override
  String get licensesFont => 'Roboto, Apache License 2.0.';

  @override
  String get deleteMyDataTitle => 'Delete all my data';

  @override
  String get deleteMyDataWhatTitle => 'What gets deleted';

  @override
  String get deleteMyDataWhat =>
      'On this device: all groups, members, expenses, rides, settlements, payment details (including IBAN and its key) and your settings. Afterwards the app starts as if new.';

  @override
  String get deleteMyDataServer =>
      'On the server: your links to groups and your account, if you have one.';

  @override
  String get deleteMyDataStaysTitle => 'What stays';

  @override
  String get deleteMyDataStays =>
      'Shared group data that other members have on their devices stays with them. It belongs to the group, not to you alone.';

  @override
  String get deleteMyDataIrreversible => 'This cannot be undone.';

  @override
  String get deleteMyDataConfirmWord => 'DELETE';

  @override
  String get deleteMyDataConfirmLabel => 'Type DELETE to confirm';

  @override
  String get deleteMyDataAction => 'Delete everything for good';

  @override
  String get deleteMyDataFailed =>
      'Deleting did not work. Nothing was deleted. Please try again.';

  @override
  String get fuelChipsLabel => 'Use a fuel price';

  @override
  String get fuelGradeE5 => 'E5';

  @override
  String get fuelGradeE10 => 'E10';

  @override
  String get fuelGradeDiesel => 'Diesel';

  @override
  String get fuelScopeNational => 'Ø Germany';

  @override
  String fuelScopePlz(String plz) {
    return 'Ø postcode $plz';
  }

  @override
  String get fuelScopeNearby => 'Ø near you';

  @override
  String get fuelAgeNow => 'just now';

  @override
  String fuelAgeMinutes(int count) {
    return '$count min ago';
  }

  @override
  String fuelAgeHours(int count) {
    return '$count h ago';
  }

  @override
  String fuelAgeDays(int count) {
    return '$count days ago';
  }

  @override
  String fuelAgeSince(String date) {
    return 'as of $date';
  }

  @override
  String get fuelOfflineNote => 'offline, last known';

  @override
  String get fuelStaleRateLimited => 'too many requests, last known';

  @override
  String fuelStaleRateLimitedIn(int minutes) {
    return 'too many requests, retry in $minutes min, last known';
  }

  @override
  String get fuelStaleServer => 'price service unreachable, last known';

  @override
  String get fuelRateLimited =>
      'Too many price requests – try again in a few minutes.';

  @override
  String fuelRateLimitedIn(int minutes) {
    return 'Too many price requests – try again in $minutes min.';
  }

  @override
  String get fuelOffline =>
      'No connection. Check your network or enter the price yourself.';

  @override
  String get fuelServerDown =>
      'The price service is unreachable right now. Try again later or enter the price yourself.';

  @override
  String get fuelAreasUnavailable =>
      'Postcode and “Near me” prices are not available on this server. The national average applies, or enter the price yourself.';

  @override
  String get fuelNoPrice =>
      'No current price available right now. Just enter it yourself.';

  @override
  String get fuelNearby => 'Near me';

  @override
  String get fuelNearbyDenied =>
      'Location not shared, the national average applies.';

  @override
  String get fuelNearbyBlocked =>
      'Location is blocked in the system settings, the national average applies.';

  @override
  String get fuelNearbyUnavailable => 'Location not available right now.';

  @override
  String get fuelPlzAction => 'Enter postcode';

  @override
  String get fuelPlzLabel => 'Postcode';

  @override
  String get fuelPlzInvalid => 'Please enter five digits';

  @override
  String get fuelPlzApply => 'Apply';

  @override
  String get fuelNationalAction => 'Nationwide';

  @override
  String get fuelAttributionFallback => 'Fuel price data';

  @override
  String get routeToggle =>
      'Enter start and destination to calculate the distance';

  @override
  String get routeStartLabel => 'Start';

  @override
  String get routeEndLabel => 'Destination';

  @override
  String routeResult(String km) {
    return '$km km by road';
  }

  @override
  String get routeRecalculate => 'Recalculate';

  @override
  String get routeSearching => 'Searching …';

  @override
  String get routeCalculating => 'Calculating the distance …';

  @override
  String get routeNoMatches =>
      'No matches. Try another place or enter the kilometres yourself.';

  @override
  String get routeSavedHome => 'Home';

  @override
  String get routeSavedWork => 'Work';

  @override
  String get routeSaveAsHome => 'Save as home';

  @override
  String get routeSaveAsWork => 'Save as work';

  @override
  String get routeSavedAsHome => 'Saved as home';

  @override
  String get routeSavedAsWork => 'Saved as work';

  @override
  String get routeOffline =>
      'No connection. Just enter the kilometres yourself.';

  @override
  String get routeRateLimited =>
      'Too many route requests. Try again later or enter the kilometres yourself.';

  @override
  String routeRateLimitedIn(int minutes) {
    return 'Too many route requests. Try again in $minutes min or enter the kilometres yourself.';
  }

  @override
  String get routeNoRoute =>
      'There is no road connection between these places. Check start and destination or enter the kilometres yourself.';

  @override
  String get routeServerDown =>
      'The route service is unreachable right now. Try again later or enter the kilometres yourself.';

  @override
  String get routeUnconfigured =>
      'Route calculation is not available on this server. Just enter the kilometres yourself.';

  @override
  String get routeInvalid =>
      'Start and destination do not fit together. Pick two different places or enter the kilometres yourself.';

  @override
  String get routeAttributionFallback =>
      'Map and route data © OpenStreetMap contributors';

  @override
  String shareUploadPartial(int uploaded, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'entries',
      one: 'entry',
    );
    return '$uploaded of $total $_temp0 uploaded. Everything on this phone is unchanged. We will keep trying.';
  }

  @override
  String get shareGroupMissing =>
      'This group is no longer on this phone. Reload the group list.';

  @override
  String get syncStatusUpToDate => 'Up to date';

  @override
  String get syncStatusSending => 'Sending …';

  @override
  String syncStatusPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting',
      one: '1 change waiting',
    );
    return '$_temp0';
  }

  @override
  String get syncRejectedLine => 'A change could not be shared.';

  @override
  String get syncRejectedShow => 'Show';

  @override
  String get syncRejectedSheetTitle => 'Not shared';

  @override
  String get syncRejectedOk => 'OK';

  @override
  String get syncUpdateAction => 'Update';

  @override
  String get syncUpdateOpenFailed =>
      'Could not open the store. Open it yourself and update mitlio.';

  @override
  String get syncStatusUploading => 'Uploading …';

  @override
  String syncStatusUploadingLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uploading … $count entries left',
      one: 'Uploading … 1 entry left',
    );
    return '$_temp0';
  }

  @override
  String get shareMenu => 'Share group';

  @override
  String get shareSheetTitle => 'Share group';

  @override
  String get sharePreparing => 'Preparing the link …';

  @override
  String get shareLinkButton => 'Share link';

  @override
  String shareQrLabel(String name) {
    return 'QR code to join the group $name';
  }

  @override
  String inviteShareText(String name, String link) {
    return 'Join the group $name on mitlio: $link';
  }

  @override
  String get inviteRotate => 'Create a new link';

  @override
  String get inviteRotateWarning => 'The old link will stop working.';

  @override
  String get inviteRotateCancel => 'Cancel';

  @override
  String get inviteLinkRotated =>
      'This link no longer works. Ask whoever created the group for the new one.';

  @override
  String get inviteNoLinkMember =>
      'No link is saved on this phone. Ask whoever created the group for the link.';

  @override
  String get inviteStoreUnreadable =>
      'The saved link could not be read. Restart mitlio and try again.';

  @override
  String get inviteNotSaved =>
      'The link could not be saved on this phone. Share it now; later you will need a new link.';

  @override
  String get joinTitle => 'Who are you?';

  @override
  String get joinJoining => 'Joining the group …';

  @override
  String get joinConnected => 'connected';

  @override
  String get joinNewHere => 'I am new here';

  @override
  String get joinNameLabel => 'Your name';

  @override
  String get joinNameRequired => 'What is your name? Enter it first.';

  @override
  String get joinNameConfirm => 'Join';

  @override
  String get joinSkip => 'Skip';

  @override
  String get joinConnecting => 'One moment …';

  @override
  String get joinOffline =>
      'No connection. You have not joined the group yet and nothing was created on this phone. Connect to the internet and open the link again.';

  @override
  String get joinLocalFailed =>
      'The group could not be saved on this phone. Check your free storage and open the link again.';

  @override
  String get joinOpenGroup => 'Open group';

  @override
  String get joinClose => 'Close';

  @override
  String get joinConnectOffline =>
      'No connection. You are in the group but not connected to anyone yet. Try again as soon as you are online.';

  @override
  String setupStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get setupNext => 'Continue';

  @override
  String get setupSkip => 'Skip';

  @override
  String get setupBack => 'Back';

  @override
  String get setupYes => 'Yes';

  @override
  String get setupNo => 'No';

  @override
  String get setupFinishDone => 'Done';

  @override
  String get setupCelebration => 'All set';

  @override
  String get carsEntry => 'My cars';

  @override
  String get carsEntryHint => 'Your cars and what a kilometre costs';

  @override
  String get carsTitle => 'My cars';

  @override
  String get carsEmptyTitle => 'No car yet';

  @override
  String get carsEmptyMessage =>
      'Set up your car once and see what every kilometre costs.';

  @override
  String get carsAdd => 'Add a car';

  @override
  String get carsAnother => 'Another car?';

  @override
  String carRemoved(String name) {
    return '$name removed';
  }

  @override
  String carRemoveLabel(String name) {
    return 'Remove $name';
  }

  @override
  String carRowSubtitle(String fuel, String consumption) {
    return '$fuel, $consumption';
  }

  @override
  String get carFuelPetrol => 'Petrol';

  @override
  String get carFuelDiesel => 'Diesel';

  @override
  String get carFuelElectric => 'Electric';

  @override
  String get carFuelOther => 'Other';

  @override
  String get carUnitLitres => 'l/100 km';

  @override
  String get carUnitKwh => 'kWh/100 km';

  @override
  String get carHasCarTitle => 'Do you have a car?';

  @override
  String get carNameTitle => 'What is your car called?';

  @override
  String get carNameLabel => 'Name, e.g. Golf';

  @override
  String get carTypeSmall => 'Small';

  @override
  String get carTypeCompact => 'Compact';

  @override
  String get carTypeSuv => 'SUV';

  @override
  String get carTypeVan => 'Van';

  @override
  String get carFuelTitle => 'What does it run on?';

  @override
  String get carConsumptionTitle => 'How much does it use?';

  @override
  String get carConsumptionLabel => 'Consumption';

  @override
  String get carConsumptionDontKnow => 'I don’t know';

  @override
  String carConsumptionTypical(String value, String unit) {
    return 'Typical for your car: $value $unit';
  }

  @override
  String get carConsumptionInvalid => 'Please enter a number like 6.5.';

  @override
  String get carExtraTitle => 'What else does a kilometre cost you?';

  @override
  String carExtraFlat(String value) {
    return 'Flat rate (≈ $value ct/km)';
  }

  @override
  String get carExtraFlatHint => 'Quick: just a wear surcharge';

  @override
  String get carExtraExact => 'Work it out (2 min)';

  @override
  String get carExtraExactHint => 'Enter insurance, tax, repairs and more once';

  @override
  String carPerKm(String value) {
    return '≈ $value ct/km';
  }

  @override
  String carFinishTitle(String value) {
    return 'Your car costs ≈ $value ct/km';
  }

  @override
  String carSummaryCar(String name, String fuel) {
    return '$name, $fuel';
  }

  @override
  String carSummaryConsumption(String value, String unit) {
    return 'Consumption: $value $unit';
  }

  @override
  String carSummaryExtraFlat(String value) {
    return 'Flat rate: $value ct/km';
  }

  @override
  String carSummaryExtraExact(String value) {
    return 'Your own costs: $value ct/km';
  }

  @override
  String get carSave => 'Save car';

  @override
  String get carChartLabel => 'Cost per kilometre by kind';

  @override
  String carPartValue(String label, String value) {
    return '$label: $value ct/km';
  }

  @override
  String get carPartFuel => 'Fuel';

  @override
  String get carPartFlat => 'Flat rate';

  @override
  String get carPartInsurance => 'Insurance';

  @override
  String get carPartVehicleTax => 'Vehicle tax';

  @override
  String get carPartMaintenance => 'Maintenance and inspection';

  @override
  String get carPartTyres => 'Tyres';

  @override
  String get carPartRepairs => 'Repairs';

  @override
  String get carPartLoan => 'Loan or leasing';

  @override
  String get carPartDepreciation => 'Depreciation';

  @override
  String get carPartParking => 'Parking';

  @override
  String get carPartOther => 'Other';

  @override
  String get carCostKmTitle => 'How many kilometres do you drive a year?';

  @override
  String get carCostKmLabel => 'Kilometres per year';

  @override
  String get carCostKmInvalid => 'Please enter whole kilometres, e.g. 15000.';

  @override
  String carCostKmPreset(int count) {
    return '${count}k km';
  }

  @override
  String get carCostAmountLabel => 'Amount';

  @override
  String get carCostAmountInvalid => 'Please enter an amount like 45 or 45.50.';

  @override
  String get carCostMonth => 'per month';

  @override
  String get carCostYear => 'per year';

  @override
  String get carCostInsuranceTitle => 'What do you pay for insurance?';

  @override
  String get carCostTaxTitle => 'What do you pay for vehicle tax?';

  @override
  String get carCostMaintenanceTitle =>
      'What do maintenance and inspection cost?';

  @override
  String get carCostTyresTitle => 'What do tyres cost?';

  @override
  String get carCostRepairsTitle => 'What do repairs cost?';

  @override
  String get carCostLoanTitle => 'Do you pay a loan or leasing?';

  @override
  String get carCostPurchaseTitle => 'What did the car cost?';

  @override
  String get carCostResaleTitle => 'What will it be worth later?';

  @override
  String get carCostYearsTitle => 'How many years will you keep it?';

  @override
  String get carCostYearsLabel => 'Years';

  @override
  String get carCostYearsInvalid => 'Please enter whole years, e.g. 5.';

  @override
  String get carCostParkingTitle => 'What does parking cost?';

  @override
  String get carCostOtherTitle => 'Any other costs?';

  @override
  String carCostSoFar(String value) {
    return 'So far ≈ $value ct/km extra';
  }

  @override
  String get carCostBasisTitle => 'Which costs should passengers share?';

  @override
  String carCostBasisRunning(String value) {
    return 'Running costs only (≈ $value ct/km)';
  }

  @override
  String get carCostBasisRunningHint =>
      'Maintenance, tyres, repairs, depreciation. Recommended.';

  @override
  String carCostBasisFull(String value) {
    return 'All costs (≈ $value ct/km)';
  }

  @override
  String get carCostBasisFullHint => 'Plus insurance, tax, loan, parking.';

  @override
  String carCostResultTitle(String value) {
    return 'Your car costs ≈ $value ct/km extra';
  }

  @override
  String get carCostResultAccept => 'Use this';

  @override
  String get carHintOperatingCost =>
      'Note: if passengers together pay more than fuel and running costs, this can count as commercial passenger transport under German law (PBefG). Not legal advice.';

  @override
  String get carHintCheck =>
      'Please check: this value is unusually high. Is it a typo?';

  @override
  String get carNameRequired => 'Give your car a name';

  @override
  String get profileSettingsEntry => 'My profile';

  @override
  String get profileSettingsEntryHint =>
      'Name, picture, PayPal.Me and IBAN, only on your device';

  @override
  String get myQrEntry => 'Share my QR code';

  @override
  String get myQrEntryHint => 'For bank transfers to you, no amount';

  @override
  String get feedbackEntry => 'Feedback';

  @override
  String get feedbackEntryHint => 'Report a problem or suggest something';

  @override
  String get feedbackTitle => 'Feedback';

  @override
  String get feedbackTypeProblem => 'Problem';

  @override
  String get feedbackTypeIdea => 'Idea';

  @override
  String get feedbackTypeQuestion => 'Question';

  @override
  String get feedbackMessageLabel => 'What would you like to tell us?';

  @override
  String get feedbackMessageHelper => 'At least 10 characters.';

  @override
  String get feedbackPublicNote =>
      'Your text is saved as a public issue. Do not put private details in it.';

  @override
  String get feedbackScreenshotsLabel => 'Screenshots (optional, up to 3)';

  @override
  String get feedbackScreenshotsNote =>
      'Only we can see screenshots, they are not public. Check whether names or amounts of other people show.';

  @override
  String get feedbackAddScreenshot => 'Add screenshot';

  @override
  String get feedbackRemoveScreenshot => 'Remove screenshot';

  @override
  String get feedbackEmailLabel => 'Email (only if you want a reply)';

  @override
  String get feedbackEmailInvalid =>
      'That does not look like an email address.';

  @override
  String get feedbackDiagnosticsLabel => 'Include app info';

  @override
  String feedbackDiagnosticsPreview(String info) {
    return 'Version, system and language: $info';
  }

  @override
  String get feedbackSend => 'Send';

  @override
  String get feedbackSending => 'Sending …';

  @override
  String get feedbackThanksTitle => 'Thank you, we read every message.';

  @override
  String get feedbackThanksReply =>
      'If you gave an email address, we will get back to you if needed.';

  @override
  String get feedbackDone => 'Done';

  @override
  String get feedbackErrorOffline =>
      'No connection. Your text is kept. Check your connection and send it again.';

  @override
  String get feedbackErrorRateLimited =>
      'You just sent several messages. Try again in a few minutes. Your text is kept.';

  @override
  String feedbackErrorRateLimitedIn(int minutes) {
    return 'You just sent several messages. Try again in $minutes min. Your text is kept.';
  }

  @override
  String get feedbackErrorBusy =>
      'A lot of messages are coming in right now. Try again later. Your text is kept.';

  @override
  String get feedbackErrorUnavailable =>
      'Feedback is not switched on yet. Try again later. Your text is kept.';

  @override
  String get feedbackErrorServer =>
      'The server is not responding right now. Your text is kept, try again in a few minutes.';

  @override
  String get feedbackErrorTooLarge =>
      'A picture is too large (5 MB at most). Remove it or pick a smaller one.';

  @override
  String get feedbackErrorBadScreenshot =>
      'That picture does not work. Use photos or screenshots (PNG, JPEG or WebP).';

  @override
  String get feedbackErrorRejected =>
      'The message was not accepted. Check the text and the email address and send it again.';

  @override
  String get feedbackErrorPick =>
      'The picture could not be loaded. Pick another one.';

  @override
  String get myQrTitle => 'My QR code';

  @override
  String get myQrHint =>
      'Anyone who scans this code with their banking app can send you money. It contains your IBAN: only share it with people you trust.';

  @override
  String get myQrShare => 'Share';

  @override
  String get myQrNoIbanTitle => 'No IBAN yet';

  @override
  String get myQrNoIbanMessage =>
      'Add your IBAN in “My profile” and you can share your QR code here.';

  @override
  String myQrSemantics(String name) {
    return 'QR code for bank transfers to $name';
  }

  @override
  String get profileNameTitle => 'What is your name?';

  @override
  String get profileNameLabel => 'Your name';

  @override
  String get profileNameRequired => 'What is your name? Enter it to continue.';

  @override
  String get profileAvatarTitle => 'Pick your picture';

  @override
  String profileAvatarColor(int number) {
    return 'Colour $number';
  }

  @override
  String get profilePhotoCamera => 'Take a photo';

  @override
  String get profilePhotoGallery => 'From gallery';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get profilePhotoLocalOnly => 'Your photo stays on this device only.';

  @override
  String get profilePhotoDenied =>
      'mitlio is not allowed to use the camera or your photos. Allow it in your device settings, then try again.';

  @override
  String get profilePhotoUnusable =>
      'This picture did not work. Pick another photo or take a new one.';

  @override
  String get profileAvatarInitials => 'Initials only';

  @override
  String profileAvatarEmoji(String emoji) {
    return 'Symbol $emoji';
  }

  @override
  String get profilePaypalAskTitle => 'Do you want to get money via PayPal?';

  @override
  String get profilePaypalTitle => 'What is your PayPal.Me link?';

  @override
  String get profilePaypalLabel => 'PayPal.Me link or name';

  @override
  String get profilePaypalHint => 'e.g. paypal.me/anna';

  @override
  String profilePaypalResult(String link) {
    return 'Your link: $link';
  }

  @override
  String get profilePaypalInvalid =>
      'That is not a PayPal.Me name. Letters and digits only, up to 20 characters.';

  @override
  String get profilePaypalTest => 'Test link';

  @override
  String get profilePaypalCreate => 'No PayPal.Me yet? Create one now';

  @override
  String get profilePaypalLinkCopied =>
      'The link would not open. We copied it, paste it into your browser.';

  @override
  String get profilePaypalHelpTitle => 'How to find your link';

  @override
  String get profilePaypalHelp1 => 'Open the PayPal app and tap your profile.';

  @override
  String get profilePaypalHelp2 => 'Choose “PayPal.Me” or “Receive money”.';

  @override
  String get profilePaypalHelp3 =>
      'Your link looks like this: paypal.me/yourname';

  @override
  String get profilePaypalHelp4 => 'Copy it and paste it above.';

  @override
  String get profileBankAskTitle => 'Prefer a bank transfer (QR code)?';

  @override
  String get profileIbanTitle => 'Your IBAN';

  @override
  String get profileIbanLabel => 'IBAN';

  @override
  String get profileIbanHolderLabel => 'Account holder';

  @override
  String get profileIbanHolderRequired =>
      'Who is the account holder? Enter the name.';

  @override
  String get profileIbanPaste => 'Paste';

  @override
  String get profileIbanPasteEmpty =>
      'There is no text on the clipboard. Copy your IBAN and tap Paste again.';

  @override
  String get profileIbanLocalOnly =>
      'Your IBAN stays on your device only. It is never uploaded.';

  @override
  String get profileIbanTyping => 'Keep typing, it is checked as you go.';

  @override
  String get profileIbanValid => 'IBAN is valid';

  @override
  String get profileIbanBadFormat =>
      'That is not an IBAN. It starts with two letters and two digits, e.g. DE89.';

  @override
  String get profileIbanBadChecksum =>
      'The check digits do not match. Compare the IBAN with your bank card or app.';

  @override
  String get profileIbanQrPreview =>
      'This is the QR code your friends scan (example: €10.00)';

  @override
  String get profileIbanQrSemantics => 'Example QR code for a transfer to you';

  @override
  String get profileIbanQrFailed =>
      'No QR code can be made from these details. Check that the account holder is shorter than 70 characters.';

  @override
  String get profileFinishTitle => 'Your profile is ready';

  @override
  String profileCardPaypal(String handle) {
    return 'PayPal.Me: $handle';
  }

  @override
  String profileCardIban(String tail) {
    return 'IBAN ···· $tail, only on this device';
  }

  @override
  String get profileCardNoPayment => 'No payment details yet';

  @override
  String get pushPromptText =>
      'Should mitlio let you know when someone adds something?';

  @override
  String get pushPromptAction => 'Yes, please';

  @override
  String get pushPermissionDenied =>
      'Notifications are off. Turn them on in the system settings if you change your mind.';

  @override
  String get pushUnavailable => 'This version cannot send notifications yet.';

  @override
  String get pushErrorPlatform =>
      'Notifications could not be set up. Try again in a moment.';

  @override
  String get pushIncomingGeneric => 'There is news in your group.';

  @override
  String get pushIncomingOpen => 'Open';

  @override
  String get pushOpenFailed =>
      'This notification could not be opened. Open the group from the list.';

  @override
  String get notifSettingsTitle => 'Notifications';

  @override
  String get notifLevelLabel => 'What should I tell you about?';

  @override
  String get notifLevelAll => 'Everything';

  @override
  String get notifLevelMine => 'Only what involves me';

  @override
  String get notifLevelNone => 'Nothing';

  @override
  String get notifQuietHoursLabel => 'Quiet hours';

  @override
  String get notifQuietHoursHint =>
      'You get no notifications during this time.';

  @override
  String get notifQuietHoursFrom => 'From';

  @override
  String get notifQuietHoursTo => 'To';

  @override
  String get notifHideAmountsLabel => 'Hide amounts';

  @override
  String get notifHideAmountsHint =>
      'The lock screen only says that there is news.';

  @override
  String get notifReminderLabel => 'Payment reminder';

  @override
  String get notifReminderHint =>
      'Reminds you if you still owe money after a while. At most once per period, three times in a row.';

  @override
  String notifReminderAfterDays(int days) {
    return 'After $days days';
  }

  @override
  String get notifDigestLabel => 'Weekly summary';

  @override
  String get notifDigestHint =>
      'A short summary of the week, on Sundays. Only if there were new expenses.';

  @override
  String get notifNotShared =>
      'Notifications exist only for shared groups. Share the group first.';

  @override
  String get notifEnable => 'Turn on notifications';

  @override
  String get notifLoading => 'Loading settings';

  @override
  String pushLocExpenseAdded(String actor, String title, String amount) {
    return '$actor added “$title” · $amount';
  }

  @override
  String pushLocExpenseChanged(String actor, String title, String amount) {
    return '$actor changed “$title” · $amount';
  }

  @override
  String pushLocExpenseDeleted(String actor, String title) {
    return '$actor deleted “$title”';
  }

  @override
  String pushLocSettlementAdded(String actor, String amount) {
    return '$actor recorded a payment · $amount';
  }

  @override
  String pushLocMemberJoined(String name, String group) {
    return '$name joined “$group”';
  }

  @override
  String pushLocPaymentReminder(String amount, String group) {
    return 'You still owe $amount in “$group”.';
  }

  @override
  String pushLocWeeklyDigest(String count, String amount, String group) {
    return 'This week in “$group”: $count expenses · $amount';
  }

  @override
  String pushLocExpensesAdded(String actor, String count, String group) {
    return '$actor added $count expenses in “$group”';
  }

  @override
  String pushLocGroupUpdates(String count, String group) {
    return '$count changes in “$group”';
  }

  @override
  String pushLocGeneric(String group) {
    return 'News in “$group”';
  }

  @override
  String get cardDismiss => 'Don\'t show again';

  @override
  String get cardSettlePaymentTitle => 'Set up your payment details once';

  @override
  String get cardSettlePaymentMessage =>
      'Save PayPal.Me or IBAN once. Friends can pay you with it in every group, and the IBAN stays on your device.';

  @override
  String get cardSettlePaymentAction => 'Set up';

  @override
  String get cardGroupCarTitle => 'Set up your car once';

  @override
  String get cardGroupCarMessage =>
      'Use it in all groups. Changes to the car then apply everywhere.';

  @override
  String get cardGroupCarAction => 'Set up car';

  @override
  String get cardNewGroupProfileTitle => 'Set up your profile once';

  @override
  String get cardNewGroupProfileMessage =>
      'Then you are in every new group with your name and PayPal.Me.';

  @override
  String get cardNewGroupProfileAction => 'Set up profile';

  @override
  String get groupCarPickerTitle => 'From My cars';

  @override
  String get groupCarUse => 'Use';

  @override
  String get groupCarPickerFailed =>
      'My cars could not be loaded. Tap \"Try again\".';

  @override
  String get carLinkedNote =>
      'This car comes from My cars. Changes there apply here too.';

  @override
  String get carUnlink => 'Unlink';

  @override
  String get carUnlinked => 'No longer linked to My cars. The values stay.';

  @override
  String get carLinkFailed =>
      'Could not check whether this car comes from My cars. Tap \"Try again\".';

  @override
  String get carEditTitle => 'Edit car';

  @override
  String carUpdatedInGroups(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Updated in $count groups',
      one: 'Updated in 1 group',
    );
    return '$_temp0';
  }

  @override
  String profileEntrySaved(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'paypal': 'PayPal.Me saved',
        'iban': 'IBAN saved',
        'both': 'PayPal.Me and IBAN saved',
        'other': 'No payment details yet',
      },
    );
    return '$_temp0';
  }

  @override
  String get recurringChip => 'Recurring';

  @override
  String recurringEveryDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Daily',
    );
    return '$_temp0';
  }

  @override
  String recurringEveryWeeks(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count weeks',
      one: 'Weekly',
    );
    return '$_temp0';
  }

  @override
  String recurringEveryMonths(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count months',
      one: 'Monthly',
    );
    return '$_temp0';
  }

  @override
  String recurringEveryYears(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count years',
      one: 'Yearly',
    );
    return '$_temp0';
  }

  @override
  String recurringFormHint(String date) {
    return 'From $date, mitlio then adds this expense automatically.';
  }

  @override
  String get recurringTitle => 'Recurring expenses';

  @override
  String get recurringEmpty =>
      'Nothing recurring yet. Tap \"Recurring\" when you add an expense.';

  @override
  String recurringNext(String date) {
    return 'Next: $date';
  }

  @override
  String get recurringEnded => 'Ended';

  @override
  String get recurringPaused => 'Paused';

  @override
  String get recurringPause => 'Pause';

  @override
  String get recurringResume => 'Resume';

  @override
  String get recurringDelete => 'Delete';

  @override
  String recurringPausedDone(String title) {
    return '\"$title\" paused';
  }

  @override
  String recurringResumedDone(String title) {
    return '\"$title\" is running again';
  }

  @override
  String recurringDeletedDone(String title) {
    return '\"$title\" deleted. Expenses already added stay.';
  }

  @override
  String recurringCreated(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recurring expenses added.',
      one: '1 recurring expense added.',
    );
    return '$_temp0';
  }

  @override
  String recurringSkipped(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count older dates were skipped.',
      one: 'One older date was skipped.',
    );
    return '$_temp0';
  }

  @override
  String recurringFailed(String title, String reason) {
    return '\"$title\" could not be added. $reason';
  }

  @override
  String recurringFailedMore(String title, int more, String reason) {
    return '\"$title\" and $more more could not be added. $reason';
  }

  @override
  String recurringCheckFailed(String reason) {
    return 'Recurring expenses could not be checked. $reason';
  }

  @override
  String get screenshotSharePrompt =>
      'Share as text instead? Everyone can read it right away.';

  @override
  String get screenshotShareAction => 'Share';

  @override
  String get screenshotFeedbackPrompt => 'Something off? Tell us.';

  @override
  String get screenshotFeedbackAction => 'Feedback';

  @override
  String get routeMyLocation => 'My location';

  @override
  String get routeMyLocationLabel => 'My location';

  @override
  String get routeLocating => 'Finding your location …';

  @override
  String get routeLocationDenied =>
      'That needs permission for your location. You can also type the place.';

  @override
  String get routeLocationBlocked =>
      'Location is blocked for mitlio. Allow it in your phone\'s settings or type the place.';

  @override
  String get routeLocationUnavailable =>
      'Your location could not be found. Check that location is on, or type the place.';
}
