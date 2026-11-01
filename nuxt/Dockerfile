# Build Stage 1

FROM node:26.13.0
RUN mkdir -p /app
WORKDIR /app

# Install dependencies first
COPY package.json package-lock.json /app/
RUN cd /app && npm install

# Copy rest of the app
COPY . .

# Expose Nuxt dev port
EXPOSE 3000

COPY docker/start-app /usr/local/bin/start-app
RUN chmod +x /usr/local/bin/start-app

CMD ["start-app"]