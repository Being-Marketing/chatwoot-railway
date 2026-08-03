FROM chatwoot/chatwoot:v4.15.1

# Compatibility shim: some vendored gems (e.g. acts-as-taggable-on) call
# `.accessor` on the ActiveRecord attribute cast type when configuring
# `store_accessor`. On Rails 6.1+ that method no longer exists on
# ActiveModel::Type::Value, which raises "undefined method `accessor'" during
# Rails boot. Loading this initializer restores the method so store_accessor
# keeps working. See web/Dockerfile for the same fix on the web process.
COPY patches/00_store_accessor_compat.rb /app/config/initializers/00_store_accessor_compat.rb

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

# Safety net: the `web` service is the one responsible for running
# migrations (via its preDeployCommand / Dockerfile CMD), but Sidekiq jobs
# such as Account::ConversationsResolutionSchedulerJob query columns like
# `accounts.settings` as soon as this worker boots. If the worker starts
# before the web service has migrated the database (e.g. first deploy, or
# both services starting concurrently against a fresh Postgres volume),
# jobs fail with `PG::UndefinedColumn`. Running the idempotent
# `db:chatwoot_prepare` task here first ensures the schema exists before
# Sidekiq starts pulling jobs, regardless of deploy ordering.
CMD ["/bin/sh", "-c", "bundle exec rails db:chatwoot_prepare && bundle exec sidekiq -C config/sidekiq.yml"]
