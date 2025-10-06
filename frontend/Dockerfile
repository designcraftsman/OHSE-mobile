# Stage 1: Build Flutter App
# Use a standard Debian image and install dependencies manually for stability.
FROM debian:bullseye-slim AS build-env

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    curl \
    unzip \
    xz-utils \
    zip

# Set up Flutter environment variables
ENV FLUTTER_VERSION="3.32.8"
ENV FLUTTER_HOME="/opt/flutter"
ENV PATH="${FLUTTER_HOME}/bin:${FLUTTER_HOME}/bin/cache/dart-sdk/bin:${PATH}"

# Install Flutter from the official tarball (stable and fast)
RUN curl -fSLo flutter.tar.xz "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    && tar -xJf flutter.tar.xz -C /opt/ \
    && rm flutter.tar.xz

# Warm up SDK and fix Git ownership warning for tarball install
RUN git config --global --add safe.directory /opt/flutter \
    && flutter --version \
    && flutter precache --web

# Set the working directory
WORKDIR /app

# Copy pubspec files first to leverage Docker layer caching
COPY pubspec.* ./

# Get Flutter dependencies
RUN flutter pub get

# Copy the rest of the application source code
COPY . .

# Build the Flutter web application
RUN flutter build web --release

# Stage 2: Serve the web app using Nginx
FROM nginx:alpine

# Copy the built web app from the build stage
COPY --from=build-env /app/build/web /usr/share/nginx/html

# Copy the custom Nginx configuration
COPY nginx.conf /etc/nginx/nginx.conf

# Expose port 3000 for Nginx
EXPOSE 3000

# Start Nginx in the foreground
CMD ["nginx", "-g", "daemon off;"]