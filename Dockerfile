# Alpine ships only FreeRADIUS 3.0: the upstream image brings 3.2 (built on Alpine 3.24, keep that base).
FROM freeradius/freeradius-server:3.2.11-alpine@sha256:3573f5701d8e47d88016f2e306444f4e0b2860a09720a4f17f4cc068fe85c316
LABEL maintainer="Andrea Cuneo <andrea.cuneo@ark-energy.eu>" version="1.0.0"

ENV PATH=/opt/sbin:/opt/bin:$PATH \
    AzureAdDomain=\
    AzureAdClientId=\
    AzureAdSecret=\
    NASName=\
    NASNetwork=\
    NASSecret=

COPY docker-entrypoint.sh /

RUN apk update && apk upgrade && \ 
   apk add --no-cache --update perl ca-certificates perl-json perl-libwww perl-lwp-protocol-https && \
   chmod +x /docker-entrypoint.sh

COPY freeradius-oauth2-perl /opt/freeradius-oauth2-perl
COPY inner-tunnel default /etc/raddb/sites-available/

# EAP stays off as before: the upstream image ships the same build-time test keys to everyone.
# As in FreeRADIUS 3.0, NAS that send no Message-Authenticator (pfSense) are answered, not dropped.
RUN printf '\n$INCLUDE /opt/freeradius-oauth2-perl/dictionary\n' >> /etc/raddb/dictionary && \
   ln -s /opt/freeradius-oauth2-perl/module /etc/raddb/mods-enabled/oauth2 && \
   ln -s /opt/freeradius-oauth2-perl/policy /etc/raddb/policy.d/oauth2 && \
   rm /etc/raddb/mods-enabled/eap && \
   addgroup -S radius && adduser -S -D -H -h /opt/var -s /sbin/nologin -G radius radius && \
   sed -i -E 's/^#\s*(user|group) = radius/\t\1 = radius/' /etc/raddb/radiusd.conf && \
   grep -qE '^\s*user = radius' /etc/raddb/radiusd.conf && \
   sed -i -E 's/^(\s*require_message_authenticator = )yes/\1auto/' /etc/raddb/radiusd.conf && \
   grep -qE '^\s*require_message_authenticator = auto' /etc/raddb/radiusd.conf && \
   chown -R root:radius /opt/etc/raddb && chmod -R g+rX /opt/etc/raddb && \
   mkdir -p /opt/var/run/radiusd /opt/var/log/radius && chown -R radius:radius /opt/var/run/radiusd /opt/var/log/radius

EXPOSE 1812/udp 1813/udp
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["radiusd"]

