FROM chatwoot/chatwoot:v4.15.1

# This image wraps the upstream chatwoot image and removes the "Powered by Chatwoot"
# strings at container startup so the widget is shipped without that branding.
# The removal runs before the Rails server starts to avoid any flashes of original
# text or visual glitches.

COPY remove-branding.sh /usr/local/bin/remove-branding.sh
RUN chmod +x /usr/local/bin/remove-branding.sh

ENTRYPOINT ["/usr/local/bin/remove-branding.sh"]
CMD ["bundle", "exec", "rails", "s", "-p", "3000", "-b", "::"]
