// note: build flags that decide what a given build can do. The GitHub build
// keeps the self-updater; a build for a store that forbids one is compiled with
// `--dart-define=SELF_UPDATER=false` and the feature is not in it at all, not
// merely hidden.
const bool kSelfUpdaterEnabled =
    bool.fromEnvironment('SELF_UPDATER', defaultValue: true);
