# Festive FX 0.1.0 development checkpoint

Build a standalone MIT Flutter package without third-party runtime dependencies. Keep the overlay non-interactive, isolate painting, respect reduced motion and use one animation clock. The host application owns campaign scheduling. Remote configuration, session limits and custom effects are future possibilities.

Use the original Brazilian banking demo (docs/index.html) as the primary visual for pub.dev and GitHub. Keep docs/europe.html as an alternative.

The six-campaign Canvas reference and a native Flutter implementation are available. The Flutter example cycles through the six effects. Compare the two renderers before release, especially wing motion, particle density, contrast and fade boundaries. Add golden tests and measure frame times on a low-end device in profile mode.

After demo review, create the public repository, set the repository URL in pubspec.yaml, verify CI and run dart pub publish --dry-run. Obtain approval before the first manual release.
