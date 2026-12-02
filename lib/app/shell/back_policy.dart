/// What the shell does when Android Back reaches it (NAV-04).
///
/// Back first pops the current tab's own stack; that is handled by the tab's
/// nested navigator before the shell is asked. Only when the tab is already at
/// its root does the shell decide, using [resolveRootBack].
enum RootBackAction { switchToHome, confirmExit }

/// Index of the Home tab: the tab Back returns to and the only one that exits.
const homeTabIndex = 0;

/// Decides what Back does on the root screen of tab [currentTab].
RootBackAction resolveRootBack(int currentTab) =>
    currentTab == homeTabIndex ? RootBackAction.confirmExit : RootBackAction.switchToHome;
