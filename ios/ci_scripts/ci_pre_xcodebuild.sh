#!/bin/sh

# .env is written in ci_post_clone (before Flutter build) so it is bundled.
# This script runs after the app is built; no need to write .env here.
# Kept for any future pre-xcodebuild steps.

cd $CI_PRIMARY_REPOSITORY_PATH
echo "ci_pre_xcodebuild done."

exit 0