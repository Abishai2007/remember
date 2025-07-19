#!/usr/bin/env bash
# fail if any commands fails
set -e
# make pipelines' return status equal the last command to exit with a non-zero status, or zero if all commands exit successfully
set -o pipefail
# debug log
set -x

# echo "$SSH_KNOWN_HOSTS" >> ~/.ssh/known_hosts
if [ "$TARGET" = "web-test" ]; then
  flutter build web --profile --source-maps -t lib/config/${MAIN}  # canvaskit is default
else
  flutter build web -t lib/config/${MAIN}
fi
# see https://docs.flutter.dev/platform-integration/web/renderers#default-build-mode
mkdir -p build/web/assets/download
echo "Options +Indexes" > build/web/assets/download/.htaccess
VERSION=$(sed -n 's/version: \(.*\)/\1/p' pubspec.yaml | tr -d "'" )
# VERSION_SAFE=$(echo "$VERSION" | tr '.+' '_')
mv $BITRISE_APK_PATH build/web/assets/download/remember-me-${VERSION}.apk
#mv $BITRISE_APK_PATH build/web/assets/download/remember_me.apk
rsync -rtz --del --progress build/web/ remem-me@ssh-remem-me.alwaysdata.net:/home/remem-me/${TARGET}/
#curl --basic --user "$DEPLOY_API_KEY account=remem-me:" --data '' --request POST --silent --output /dev/null --write-out '%{http_code}' "https://api.alwaysdata.com/v1/site/${SITE_ID}/restart/"
curl -X POST --basic --user "$DEPLOY_API_KEY:" "https://api.alwaysdata.com/v1/site/${SITE_ID}/restart/"