# Source this in an rb-sys-dock container to load a RubyGems that can build
# content-addressable gems (4.1 or later), the images ship an older one. It goes
# through RUBYLIB because the build user can't write to the image's Ruby, where
# `gem update --system` fails, but still exits with 0.
version=4.1.4
gem install rubygems-update --version "$version" --install-dir /tmp/rubygems --no-document &&
  export RUBYLIB="/tmp/rubygems/gems/rubygems-update-$version/lib"
