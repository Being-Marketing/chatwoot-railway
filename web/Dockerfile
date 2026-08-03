FROM chatwoot/chatwoot:v4.15.1

# NOTE: The custom "remove-branding.sh" entrypoint previously used here ran a
# recursive grep/sed across the entire /app directory on every container
# startup. This took several minutes and blocked the Rails server from
# accepting requests, causing 502 Bad Gateway errors. It has been removed so
# the upstream image's default entrypoint is used instead.

# Compatibility shim: some vendored gems (e.g. acts-as-taggable-on) call
# `.accessor` on the ActiveRecord attribute cast type when configuring
# `store_accessor`. On Rails 6.1+ that method no longer exists on
# ActiveModel::Type::Value, which raises "undefined method `accessor'" on
# first boot and blocks the setup/onboarding screen. Loading this initializer
# restores the method so store_accessor keeps working.
COPY ../patches/00_store_accessor_compat.rb /app/config/initializers/00_store_accessor_compat.rb

CMD ["bundle", "exec", "rails", "s", "-p", "3000", "-b", "::"]
