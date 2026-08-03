FROM chatwoot/chatwoot:v4.15.1

# Compatibility shim: some vendored gems (e.g. acts-as-taggable-on) call
# `.accessor` on the ActiveRecord attribute cast type when configuring
# `store_accessor`. On Rails 6.1+ that method no longer exists on
# ActiveModel::Type::Value, which raises "undefined method `accessor'" during
# Rails boot. Loading this initializer restores the method so store_accessor
# keeps working. See web/Dockerfile for the same fix on the web process.
COPY patches/00_store_accessor_compat.rb /app/config/initializers/00_store_accessor_compat.rb

# Compatibility shim: migration 20231211010807 (AddCachedLabelsList),
# bundled with this base image, references
# `ActsAsTaggableOn::Taggable::Cache`, which the gem doesn't reliably
# define/initialize in time on this image. This initializer stubs the
# constant so the app (and any migrations triggered from this codebase)
# don't fail on boot. See web/Dockerfile for the matching fix on the web
# process, which is where migrations actually run.
COPY patches/01_acts_as_taggable_compat.rb /app/config/initializers/01_acts_as_taggable_compat.rb

# Sidekiq: emails, automations, campaign sends, webhook delivery.
ENV RAILS_ENV=production \
    NODE_ENV=production \
    INSTALLATION_ENV=docker \
    RAILS_LOG_TO_STDOUT=true \
    ACTIVE_STORAGE_SERVICE=s3_compatible \
    STORAGE_FORCE_PATH_STYLE=false \
    POSTGRES_USERNAME=postgres \
    POSTGRES_DATABASE=chatwoot \
    ENABLE_ACCOUNT_SIGNUP=true \
    STORAGE_REGION=auto

# The `web` service is responsible for running migrations (via its
# preDeployCommand / Dockerfile CMD). The worker trusts that the database
# has already been migrated by the time it boots and simply pulls jobs
# from the queue and executes them.
CMD ["bundle", "exec", "sidekiq", "-C", "config/sidekiq.yml"]
