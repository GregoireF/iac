# Authorize the App to act as the owner

The `gregoiref-iac` App applies the plans with one-hour installation tokens. An installation token cannot
create a repository in a personal account, so the apply also takes a user access token: the App acting as
the owner, with no more than the App's own permissions ([ADR 0005](../adr/0005-identity.md)).

The apply exchanges a refresh token for that eight-hour access token, and writes the new refresh token back
to its secret: GitHub rotates it on every use. The monthly `app-token-keepalive` workflow keeps it alive
when no apply runs. This page sets it up once, and again only if the workflow reports that the refresh
token was refused.

## 1. Prepare the App

In the App settings (`https://github.com/settings/apps/gregoiref-iac`):

1. **General**: tick **Enable Device Flow**, then **Save changes**.
2. **Optional features**: **User-to-server token expiration** must be on, so access tokens last eight hours.
3. **Credentials**, **Client secrets**: generate a secret and store it without showing it anywhere else:

   ```sh
   gh secret set IAC_APP_CLIENT_SECRET -R GregoireF/iac   # paste the secret at the prompt
   ```

   Delete any older client secret.

## 2. Authorize with the device flow

Nothing below prints a token: the refresh token goes straight into its secret.

```sh
client_id="$(gh variable get IAC_APP_CLIENT_ID -R GregoireF/iac)"
response="$(curl -fsS -X POST https://github.com/login/device/code \
  -H 'Accept: application/json' -d "client_id=${client_id}")"
jq -r '"Open \(.verification_uri) and enter \(.user_code)"' <<<"${response}"
device_code="$(jq -r .device_code <<<"${response}")"
```

Open the page, enter the code and approve. Then, within fifteen minutes:

```sh
curl -fsS -X POST https://github.com/login/oauth/access_token -H 'Accept: application/json' \
  -d "client_id=${client_id}" -d "device_code=${device_code}" \
  -d grant_type=urn:ietf:params:oauth:grant-type:device_code |
  jq -je '.refresh_token' | gh secret set IAC_APP_REFRESH_TOKEN -R GregoireF/iac
```

## 3. Check

```sh
gh workflow run app-token-keepalive.yml -R GregoireF/iac
```

The run must succeed: it spends the refresh token and stores the next one.
