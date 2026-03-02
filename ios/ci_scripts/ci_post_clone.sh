#!/bin/sh

# Fail this script if any subcommand fails.
set -e

# The default execution directory of this script is the ci_scripts directory.
cd $CI_PRIMARY_REPOSITORY_PATH # change working directory to the root of your cloned repo.

# Install Flutter using git.
git clone https://github.com/flutter/flutter.git -b stable $HOME/flutter
cd $HOME/flutter

cd $CI_PRIMARY_REPOSITORY_PATH
export PATH="$PATH:$HOME/flutter/bin"

# Install Flutter dependencies.
flutter pub get

# Write .env BEFORE Flutter build so it gets bundled into the app.
# Xcode Cloud env vars (SUPABASE_URL, SUPABASE_ANON_KEY) must be set in the workflow.
if [ -n "$SUPABASE_URL" ] && [ -n "$SUPABASE_ANON_KEY" ]; then
  printf "SUPABASE_URL=%s\n" "$SUPABASE_URL" > .env
  printf "SUPABASE_ANON_KEY=%s\n" "$SUPABASE_ANON_KEY" >> .env
  echo "Wrote .env with Supabase credentials."
else
  echo "Warning: SUPABASE_URL or SUPABASE_ANON_KEY not set. App may show blank screen on launch."
  touch .env
fi

flutter build ios --config-only --release

# Install CocoaPods using Homebrew.
HOMEBREW_NO_AUTO_UPDATE=1 # disable homebrew's automatic updates.
brew install cocoapods

ruby -v
which ruby
pod --version
which pod

cd ios
rm -rf Pods
rm -rf Podfile.lock
pod repo update

# 5) Install FlutterFire helper deps with THIS Ruby, into the user gem dir
export GEM_HOME="$(ruby -e 'print Gem.user_dir')"
export PATH="$GEM_HOME/bin:$PATH"
gem install --no-document 'rexml:3.3.9' xcodeproj

# Optional: silence the ffi warning (not required for success)
gem pristine ffi --version 1.17.0 || true

# cd ios
# rm -f Podfile.lock && rm -rf Pods
# pod repo update
pod install --repo-update

exit 0
