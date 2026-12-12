#!/bin/bash
set -euo pipefail

# Key repeat: no press-and-hold accent menu, short delay, fast repeat.
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g InitialKeyRepeat -int 13
defaults write -g KeyRepeat -int 1
echo "macOS key repeat settings take effect on next login."
