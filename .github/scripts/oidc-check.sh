#!/usr/bin/env bash
set +e
echo "event=${GITHUB_EVENT_NAME} ref=${GITHUB_REF} sha=${GITHUB_SHA}"
echo "token_url_set=$([ -n "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ] && echo yes || echo no)"
if [ -n "${ACTIONS_ID_TOKEN_REQUEST_URL:-}" ]; then
  RESP=$(curl -sS -H "Authorization: Bearer ${ACTIONS_ID_TOKEN_REQUEST_TOKEN}" "${ACTIONS_ID_TOKEN_REQUEST_URL}&audience=oidc-test")
  echo "$RESP" | python3 -c '
import sys,json,base64
d=json.load(sys.stdin)
t=d.get("value","")
if not t:
    print("no token:", str(d)[:200]); sys.exit(0)
p=t.split(".")[1]; p+="="*(-len(p)%4)
c=json.loads(base64.urlsafe_b64decode(p))
print(json.dumps({k:c.get(k) for k in ["sub","repository","repository_owner","ref","event_name","head_ref","base_ref","workflow","job_workflow_ref"]}))
'
else
  echo "NO_OIDC_TOKEN_REQUEST_URL"
fi
