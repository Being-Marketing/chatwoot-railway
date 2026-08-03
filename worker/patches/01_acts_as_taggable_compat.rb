# Compatibility shim for acts-as-taggable-on's caching module.
#
# Migration 20231211010807 (AddCachedLabelsList), bundled with the Chatwoot
# v4.15.1 base image, calls:
#
#   ActsAsTaggableOn::Taggable::Cache.included(Conversation)
#
# to check whether the `Conversation` model has already had the tag cache
# concern mixed in before adding the cached labels list column. On this
# image, the acts-as-taggable-on gem doesn't define/initialize
# `ActsAsTaggableOn::Taggable::Cache` early enough (or at all, depending on
# load order) for the migration to reference it, which raises:
#
#   NameError: uninitialized constant ActsAsTaggableOn::Taggable::Cache
#
# and blocks `rails db:migrate` entirely.
#
# This initializer runs during Rails boot -- before any migration task is
# invoked -- and defines an empty `ActsAsTaggableOn::Taggable::Cache` module
# if the gem hasn't already provided one. This is enough to satisfy the
# `.included(Conversation)` check in the migration (which will simply
# return false / nil, matching the "not yet included" case) and lets the
# migration complete without requiring any change to the vendored
# migration file itself.
#
# Copied into config/initializers/ so Rails loads it automatically on boot;
# see web/Dockerfile and worker/Dockerfile (migrations only run from the
# web process, but the worker loads the same codebase and boots the app,
# so it needs the same fix to avoid failing at boot).

module ActsAsTaggableOn
  module Taggable
    module Cache
    end unless defined?(Cache)
  end
end
