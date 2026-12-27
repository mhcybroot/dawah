FROM --platform=$BUILDPLATFORM ghcr.io/cirruslabs/flutter:stable AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
ARG APPWRITE_ENDPOINT=https://console.appwrite.mhr.bd/v1
ARG APPWRITE_PROJECT_ID=6b30d4b7002ac5e7022f
RUN flutter build web --release \
  --dart-define=APPWRITE_ENDPOINT=${APPWRITE_ENDPOINT} \
  --dart-define=APPWRITE_PROJECT_ID=${APPWRITE_PROJECT_ID} \
  --dart-define=APPWRITE_DATABASE_ID=dawah_db \
  --dart-define=APPWRITE_AYAT_COLLECTION_ID=ayat_entries \
  --dart-define=APPWRITE_TAFSIR_COLLECTION_ID=tafsir_citations \
  --dart-define=APPWRITE_TOPICS_COLLECTION_ID=topics \
  --dart-define=APPWRITE_QUESTIONS_COLLECTION_ID=questions_inbox \
  --dart-define=APPWRITE_ERROR_REPORTS_COLLECTION_ID=error_reports \
  --dart-define=APPWRITE_AUDIT_LOGS_COLLECTION_ID=audit_logs \
  --dart-define=APPWRITE_MEDIA_COLLECTION_ID=media_assets \
  --dart-define=APPWRITE_READER_SYNC_COLLECTION_ID=reader_sync \
  --dart-define=APPWRITE_BUCKET_ID=ayat_photos \
  --dart-define=APPWRITE_ADMIN_LABEL=admin

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
