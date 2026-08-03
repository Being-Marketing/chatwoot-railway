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
COPY patches/00_store_accessor_compat.rb /app/config/initializers/00_store_accessor_compat.rb

# Compatibility shim: migration 20231211010807 (AddCachedLabelsList),
# bundled with this base image, references
# `ActsAsTaggableOn::Taggable::Cache`, which the gem doesn't reliably
# define/initialize in time on this image. That raises "uninitialized
# constant ActsAsTaggableOn::Taggable::Cache" and blocks `rails db:migrate`
# outright. This initializer stubs the constant so the migration can run
# to completion without modifying the vendored migration file.
COPY patches/01_acts_as_taggable_compat.rb /app/config/initializers/01_acts_as_taggable_compat.rb

# Migrations are run separately via Railway's `deploy.preDeployCommand`
# (`bundle exec rails db:migrate`), not here. Running `db:chatwoot_prepare`
# as part of the boot CMD caused a crash loop: migration 20231211010807
# references `ActsAsTaggableOn::Taggable::Cache`, which isn't available yet
# because the gem isn't fully initialized when migrations run inline with
# `rails s` from this CMD. preDeployCommand runs migrations in a proper,
# fully-initialized environment before Puma boots, avoiding the race.
CMD ["/bin/sh", "-c", "bundle exec rails s -p 3000 -b ::"]
