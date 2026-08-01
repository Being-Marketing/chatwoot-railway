FROM chatwoot/chatwoot:v4.15.1

# NOTE: The custom "remove-branding.sh" entrypoint previously used here ran a
# recursive grep/sed across the entire /app directory on every container
# startup. This took several minutes and blocked the Rails server from
# accepting requests, causing 502 Bad Gateway errors. It has been removed so
# the upstream image's default entrypoint is used instead.

CMD ["bundle", "exec", "rails", "s", "-p", "3000", "-b", "::"]
