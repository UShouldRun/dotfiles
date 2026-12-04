# ~/.bash_profile: login bash (the csh hand-off uses --login) reads only
# this file, so pull in .bashrc like a non-login shell would.
if [ -f "$HOME/.bashrc" ]; then
  . "$HOME/.bashrc"
fi
