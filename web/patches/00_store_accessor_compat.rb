# Compatibility shim for Rails 6.1+ / 7.x
#
# Some gems bundled with Chatwoot (notably acts-as-taggable-on, which backs
# tag "contexts" with a jsonb/hstore column) call `.accessor` on the column's
# cast type when wiring up ActiveRecord's `store_accessor`. In modern Rails
# that cast type is a plain `ActiveModel::Type::Value` (or a subclass that
# doesn't implement `#accessor`), which raises:
#
#   NoMethodError: undefined method `accessor' for an instance of
#   ActiveModel::Type::Value
#
# This surfaces on first boot (setup / onboarding) because that's when
# ActiveRecord first attempts to define the store accessors for the
# relevant models.
#
# This initializer restores a compatible `#accessor` method on
# ActiveModel::Type::Value (and, transitively, any ActiveRecord type that
# inherits from it) so `store_accessor` keeps working the way it did prior
# to the Rails 6.1 changes, without requiring changes to vendored gem code.
#
# Copied into config/initializers/ so Rails loads it automatically on boot;
# see web/Dockerfile and worker/Dockerfile.

require "active_model/type/value"
require "active_record/store"

module StoreAccessorCompat
  # Mirrors the accessor Rails historically returned for Hash-backed store
  # columns (jsonb/hstore/serialized hash). Gems that call `.accessor`
  # expect an object responding to `read`/`write`/`prepare` for the
  # attribute's raw value.
  def accessor
    defined?(super) ? super : ActiveRecord::Store::HashAccessor
  end
end

unless ActiveModel::Type::Value.method_defined?(:accessor)
  ActiveModel::Type::Value.prepend(StoreAccessorCompat)
end
