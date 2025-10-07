#!/bin/bash

# Include credentials from file
source $(dirname $0)/dinahosting_vars.sh

api_user_url_encoded=$(echo -n "$API_USER" | jq -sRr @uri)
api_pass_url_encoded=$(echo -n "$API_PASS" | jq -sRr @uri)
validation_url_encoded=$(echo -n "$CERTBOT_VALIDATION" | jq -sRr @uri)

case "$CERTBOT_DOMAIN" in
  *.co.uk|*.org.uk|*.gov.uk) base_domain=$(echo "$CERTBOT_DOMAIN" | awk -F. '{print $(NF-2)"."$(NF-1)"."$NF}') ;;
  *.gov.es|*.edu.es|*.nom.es|*.com.es) base_domain=$(echo "$CERTBOT_DOMAIN" | awk -F. '{print $(NF-2)"."$(NF-1)"."$NF}') ;;
  *) base_domain=$(echo "$CERTBOT_DOMAIN" | awk -F. '{print $(NF-1)"."$NF}') ;;
esac

remaining=${CERTBOT_DOMAIN%."$base_domain"}
if [[ "$remaining" == "$CERTBOT_DOMAIN" ]]; then
  hostname_rel="_acme-challenge"
else
  hostname_rel="_acme-challenge.${remaining}"
fi

# Create TXT record
responseCode=$( curl -s "https://dinahosting.com/special/api.php?AUTH_USER=$api_user_url_encoded&AUTH_PWD=$api_pass_url_encoded&command=Domain_Zone_AddTypeTXT&domain=$base_domain&hostname=$hostname_rel&text=$validation_url_encoded&responseType=json&SIMULATE=false" | jq -r '.responseCode' )
echo "Creating TXT-Entry to $CERTBOT_DOMAIN: $responseCode"
[[ "$responseCode" = "1000" ]] || exit 1

# Sleep to make sure the change has time to propagate over to DNS (Dinahosting TXT TTL: 5 min)
sleep 6m

exit 0
