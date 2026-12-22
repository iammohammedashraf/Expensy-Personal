// note: The single source of the bottom-navigation tab list. The shell draws
// these ids and AppProvider resolves them to indices. A second copy of the list
// is how a tab insert sends goToTab('more') to the wrong screen without a
// compile error, so both read this file and nothing else declares it.

/// The ids of the bottom-navigation tabs, in bar order.
const List<String> kMainTabs = ['home', 'transactions', 'position', 'more'];

/// Index of [id] in the bar, or null when [id] is not a tab.
///
/// Null is the signal callers use to push a screen instead of switching tabs.
int? mainTabIndex(String id) {
  final i = kMainTabs.indexOf(id);
  return i < 0 ? null : i;
}
